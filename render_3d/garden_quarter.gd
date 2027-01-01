extends Node3D
## Beyond the society gardens, the old orchard lane runs down between two
## groups of plots. The public paths, front gates and side passages stay open.
const V:=preload("res://sim/valley.gd")
const J:=preload("res://render_3d/joinery.gd")
const SOUTH:=Vector2(-230,-500)
const LANE:=Vector2(-230,-543)
const UP:=Vector3.UP
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const OAK:="835437"
const DARK:="4F382D"
const HONEY:="BC8652"
const PAINT:Array[String]=["356758","943E35","41687A","BD8138","5F524C","426B74"]
const STONE:Array[String]=["B79972","E4CCA1","AA6C50","B5A58F","D9B77D"]
const LEAF:Array[String]=["487847","759644","417856","91A64F","4F7742"]
const FLOWER:Array[String]=["E85656","F5B537","F6E6B6","B7A0D6","ED8891"]
const PLOTS:Array[float]=[-263.5,-255.,-246.5,-238.,-222.,-213.7,-205.4,-197.1,-188.8,-180.5]
const HOMES:Array[float]=[-262.,-251.,-240.,-220.,-208.,-196.,-184.]
var block:=J.new()
var detail:=J.new()
var solid:Callable

func surface(m:J,limit:float)->void:
    var part:=MeshInstance3D.new()
    part.mesh=m.bake()
    part.visibility_range_end=limit
    part.visibility_range_end_margin=7.
    add_child(part)

func section()->void:
    surface(block,187.)
    if not detail.tones.is_empty():surface(detail,72.)
    block=J.new()
    detail=J.new()

func strip(a:Vector2,b:Vector2,width:float,tone:String,h:float)->void:
    var wing:=a.direction_to(b).orthogonal()*width*.5
    var count:=maxi(1,ceili(a.distance_to(b)/1.5))
    var l:=V.point(a-wing,h)
    var r:=V.point(a+wing,h)
    for i:int in range(1,count+1):
        var q:=a.lerp(b,float(i)/count)
        var u:=V.point(q-wing,h)
        var v:=V.point(q+wing,h)
        block.tri(l,r,v,tone)
        block.tri(v,u,l,tone)
        l=u
        r=v

func signboard(at:Vector2,words:String)->void:
    var a:=V.point(at)
    for s:float in [-1.,1.]:
        block.box(a+X*s*1.36+UP*.88,Vector3(.14,2.01,.14),DARK)
    block.box(a+UP*1.56,Vector3(3.04,.61,.132),"E3C186")
    block.box(a+UP*1.56,Vector3(2.96,.53,.156),"20473C")
    for s:float in [-1.,1.]:
        var label:=Label3D.new()
        label.text=words
        label.font=preload("res://art/DMSans.ttf")
        label.font_size=42
        label.outline_size=2
        label.pixel_size=.0051
        label.modulate=Color("FFF0CF")
        label.position=a+UP*1.56+Z*.084*s
        label.rotation.y=PI if s<0. else 0.
        label.visibility_range_end=36.
        add_child(label)

func hedge(a:Vector3,b:Vector3,h:float)->void:
    var count:=ceili(a.distance_to(b)/1.38)
    var axis:=(b-a)/count
    for j:int in count:
        var p:=a+axis*(j+.5)
        var height:=h*(.95+.103*sin(p.x*2.4+p.z))
        var w:=Vector3(absf(axis.x)+.28,height,absf(axis.z)+.28)
        block.box(p+UP*(height*.44),w,LEAF[2*(j%2)])
        block.box(p+UP*(height*.92),w*Vector3(.91,.28,.91),LEAF[1+j%4])

func gate(p:Vector3,dir:float,paint:String)->void:
    for s:float in [-1.,1.]:
        block.box(p+X*s*.95+UP*.5,Vector3(.16,1.11,.16),DARK)
        block.box(p+X*s*.95+UP*1.09,Vector3(.22,.086,.22),"D3BB95")
    # Hung open against the path, exposing the entry between the posts.
    var a:=p+X*.95
    for j:int in 8:
        detail.box(a+Z*dir*(.17+.216*j)+UP*.51,Vector3(.055,.83,.159),paint)
    for h:float in [.25,.78]:
        detail.box(a+X*.04+Z*dir*.89+UP*h,Vector3(.055,.088,1.66),HONEY)
    detail.beam(a+X*.07+UP*.22,a+X*.07+UP*.78+Z*dir*1.69,.052,OAK)

func tree(p:Vector3,kind:int)->void:
    var tall:=1.6+.34*cos(kind)
    var fork:=p+UP*tall
    block.cone(p-UP*.12,fork,.19,.128,DARK,6)
    for j:int in 4:
        var v:=Vector3(cos(2.4*j+kind),0,sin(2.4*j+kind))
        var q:=fork+v*.84+UP*(.74+.45*j)
        block.cone(fork-UP*.18,q,.09,.045,OAK,5)
        block.cone(q-UP*.55,q+UP*.26,.43,1.32,LEAF[(kind+j)%5],7)
        block.cone(q+UP*.26,q+UP*1.24,1.32,.37,LEAF[1+(kind+j)%3],7)
        for k:int in 4:
            var angle:=k*1.57+j*.87
            var fruit:=q+Vector3(cos(angle)*1.22,.088+.14*sin(angle*2.),sin(angle)*1.22)
            detail.cone(fruit-UP*.09,fruit+UP*.063,.068,.098,"EEBA4A" if kind%2 else "C84437",5)

func bloom(p:Vector3,species:int)->void:
    var top:=p+UP*(.65+.33*sin(p.z*3.+p.x*1.7))
    detail.beam(p,top,.025,"4F733C")
    detail.tri(p+UP*.13,p+X*.23+UP*.36,p+UP*.23,"7FA550")
    var c:=FLOWER[species%5]
    for i:int in 5:
        var l:=Vector3(cos(i*1.257-.51),.37,sin(i*1.257-.51))
        var r:=Vector3(cos(i*1.257+.51),.37,sin(i*1.257+.51))
        detail.tri(top,top+l*.136,top+r*.136,c)
    detail.cone(top,top+UP*.05,.047,.044,"D28528",5)

func bed(p:Vector3,n:int)->void:
    block.box(p+UP*.097,Vector3(1.44,.215,3.52),HONEY if n%2 else OAK)
    block.box(p+UP*.197,Vector3(1.31,.046,3.38),"5C4032")
    if n%4==0:
        for x:float in [-.56,.56]:
            for j:int in 4:
                var a:=p+X*x+Z*(j-.15-1.35)
                block.beam(a,a-X*x+UP*2.34,.047,HONEY)
                for i:int in 5:
                    var q:=a+UP*(.39+i*.348)-X*x*(.17+.149*i)
                    detail.tri(q,q+X*.31+UP*.1,q+Z*.27+UP*.21,LEAF[i])
                    detail.cone(q,q-UP*.18,.055,.025,"CA5947",4)
        block.beam(p+UP*2.23-Z*1.7,p+UP*2.23+Z*1.7,.061,OAK)
    for i:int in 6:
        for side:float in [-1.,1.]:
            var q:=p+UP*.22+Z*(i-2.5)*.55+X*side*.317
            if n%4==3:
                bloom(q,n+i)
            else:
                var h:=.18 if n%4==0 else (.36 if n%4==1 else .26)
                for k:int in 5:
                    var t:=k*1.257+i
                    var tip:=q+Vector3(.27*cos(t),h+.059*sin(i+k),.27*sin(t))
                    var across:=Vector3(.137*sin(t),0.,-.137*cos(t))
                    detail.tri(q,tip+across,tip-across,LEAF[(k+n)%5])
                if n%4==2:
                    detail.cone(q,q+UP*.28,.166,.115,"DA852D" if i%2 else "B2CA67",6)

func roof(p:Vector3,w:float,d:float,rise:float,tone:String)->void:
    for side:float in [-1.,1.]:
        var a:=p+Z*side*d*.5
        var b:=p+UP*rise
        var across:=X*w*.5
        block.tri(p+X*side*(w*.5-.24)-Z*d*.5,p+X*side*(w*.5-.24)+Z*d*.5,b+X*side*(w*.5-.24),"A68968")
        block.tri(a-across,b-across,b+across,tone)
        block.tri(a-across,b+across,a+across,tone)
        block.beam(a-across,a+across,.132,DARK)
        for end:float in [-1.,1.]:
            block.beam(a+across*end,b+across*end,.128,tone)
        for k:int in range(1,6):
            var q:=a.lerp(b,k/6.)
            detail.beam(q-across,q+across,.042,tone)
    block.box(p+UP*rise,Vector3(w+.05,.149,.187),"955F46")

func shed(p:Vector3,n:int)->void:
    var paint:=PAINT[n%6]
    block.box(p+UP*.928,Vector3(2.38,1.95,2.44),paint)
    roof(p+UP*1.9,2.86,2.75,.65,"494B46")
    for side:float in [-1.,1.]:
        var face:=p+Z*side*1.232
        block.box(face+UP*.85-X*.47,Vector3(.82,1.7,.06),OAK)
        detail.beam(face+UP*.28-X*.84+Z*side*.06,face+UP*1.50-X*.10+Z*side*.06,.08,HONEY)
        block.box(face+X*.55+UP*1.15,Vector3(.80,.79,.073),"D9C1A7")
        block.box(face+X*.55+UP*1.15,Vector3(.68,.67,.09),"729297")
    solid.call(Vector2(p.x,p.z),Vector2(2.38,2.44))

func butt(p:Vector3)->void:
    block.cone(p,p+UP*1.19,.375,.42,"2E5D55",9)
    for h:float in [.13,.82,1.18]:
        block.cone(p+UP*h,p+UP*(h+.048),.437,.437,"26413C",9)
    detail.beam(p+UP*.285,p+UP*.28+X*.525,.065,"C89546")

func window(p:Vector3,face:float,warm:bool)->void:
    block.box(p,Vector3(1.49,1.53,.114),"E5D7B9")
    block.box(p+Z*face*.064,Vector3(1.25,1.34,.056),"DAB775" if warm else "445E6B")
    detail.box(p+Z*face*.101,Vector3(.064,1.4,.047),"F3E3BD")
    detail.box(p+Z*face*.101+UP*.14,Vector3(1.3,.059,.047),"F3E3BD")
    block.box(p-UP*.78+Z*face*.081,Vector3(1.68,.125,.26),"80735E")

func cottage(q:Vector2,face:float,n:int)->void:
    var a:=V.point(q)
    var paint:=PAINT[n%6]
    var eaves:=3.03 if n%4==0 else 5.39
    var w:=6.9+.27*(n%3)
    block.box(a+UP*(eaves*.5-.08),Vector3(w,eaves+.16,6.3),STONE[n%5])
    solid.call(q,Vector2(w,6.3))
    block.box(a+UP*.223,Vector3(w+.09,.542,6.39),"786858")
    roof(a+UP*eaves,w+.48,6.91,1.86,"444F59" if n%3 else "834938")
    var stack:=a+UP*(eaves+1.48)+X*(w*.5-.89)
    block.box(stack,Vector3(.79,2.22,.83),"96543F")
    block.box(stack+UP*1.13,Vector3(.97,.16,.99),"5B4E47")
    for s:float in [-1.,1.]:
        block.rod(stack+UP*1.17+X*s*.209,stack+UP*1.69+X*s*.209,.14,"CA754B")
        var wall:=a+Z*s*3.16
        for k:float in [-1.,1.]:
            window(wall+X*k*2.04+UP*1.52,s,(n+int(k))%3==0)
            if eaves>4.:window(wall+X*k*2.04+UP*4.,s,n%4==2)
        block.box(wall+UP*1.17,Vector3(1.4,2.34,.164),"DACAAC")
        block.box(wall+UP*1.11+Z*s*.13,Vector3(1.085,2.19,.142),paint)
        detail.box(wall+UP*1.76+Z*s*.21,Vector3(.74,.48,.041),"738D8F")
        detail.box(wall+UP*.92+Z*s*.22,Vector3(.41,.074,.055),"CC9D56")
        block.box(wall+Z*s*.36+UP*.09,Vector3(1.56,.184,.67),"928A79")
        block.box(wall+Z*s*.30+UP*2.42,Vector3(1.90,.13,.95),"5A554A")
    var pipe:=a+X*(w*.5-.44)-Z*face*3.41
    block.beam(pipe+UP*eaves,pipe+UP*1.23,.132,"38454A")
    butt(pipe-Z*face*.39)
    var front:=a+Z*face*6.55
    gate(front,-face,paint)
    block.box(front-Z*face*1.51+UP*.039,Vector3(1.42,.068,3.28),"C7AD85")
    for s:float in [-1.,1.]:
        hedge(front+X*s,front+X*s*5.08,.85)
        for i:int in 6:
            bloom(front+X*s*(1.57+i*.51)-Z*face*(1.+.36*sin(i)),n+i)
    # Side alley to the kitchen garden, with a fruit tree or a potting shed.
    var back:=a-Z*face*6.88
    bed(back-X*2.,n)
    bed(back+X*1.,n+1)
    if n%3==0:shed(back+X*3.58-Z*face*3.72,n)
    else:tree(back+X*3.31-Z*face*3.53,n)
    if n%2==0:
        var line:=back-X*2.-Z*face*4.3
        for s:float in [-1.,1.]:block.beam(line+X*s*2.,line+X*s*2.+UP*2.13,.084,OAK)
        block.beam(line-X*2.+UP*2.,line+X*2.+UP*2.,.029,DARK)
        for i:int in 3:
            detail.box(line+X*(i-1)*1.12+UP*1.56,Vector3(.90,.883,.037),"F6EEDE" if i!=1 else paint)
    else:tree(back-X*3.47-Z*face*4.,n+2)
    hedge(a-X*5.34+Z*face*6.4,a-X*5.34-Z*face*12.6,1.03)

func allotment(x:float,side:float,n:int)->void:
    var entry:=V.point(Vector2(x,SOUTH.y+side*2.71))
    gate(entry,side,PAINT[n%6])
    for s:float in [-1.,1.]:
        hedge(entry+X*s,entry+X*s*3.97,.73)
        bed(entry+X*s*2.17+Z*side*2.57,n+int(s)+2)
        bed(entry+X*s*2.17+Z*side*6.95,n+3+int(s))
    hedge(entry-X*4.+Z*side*.5,entry-X*4.+Z*side*12.37,.79)
    var far:=entry+Z*side*10.58
    if n%3==0:shed(far-X*2.11,n)
    else:tree(far-X*2.01,n)
    if n%2==0:butt(far+X*2.97)
    else:
        for j:int in 5:
            block.box(far+X*2.28+UP*(.102+j*.215),Vector3(1.63,.179,1.25),OAK if j%2 else HONEY)
        block.box(far+X*2.28+UP*1.045,Vector3(1.5,.11,1.17),"514130")
    block.box(entry+Z*side*6.02+UP*.021,Vector3(1.35,.052,12.04),"BFA269")

func build(obstacle:Callable)->void:
    solid=obstacle
    name="Windfall Lane and Thimble End South"
    strip(Vector2(-227,-466),Vector2(-227,-471),2.12,"AA8D65",.056)
    strip(Vector2(-227,-471),Vector2(-230,-480),2.12,"AA8D65",.055)
    strip(Vector2(-230,-480),Vector2(-230,-569),4.55,"BDA37B",.045)
    strip(Vector2(-268,-500),Vector2(-176,-500),3.74,"BA9863",.059)
    strip(Vector2(-268,-543),Vector2(-176,-543),5.77,"938879",.064)
    for side:float in [-1.,1.]:
        # Back lanes connect both sides without entering a private garden.
        strip(Vector2(-268,-543+side*24.),Vector2(-176,-543+side*24.),1.77,"B19670",.061)
    for edge:float in [-268.,-176.]:
        strip(Vector2(edge,-500),Vector2(edge,-567),1.34,"AD8E65",.074)
    signboard(Vector2(-233.62,-484.13),"THIMBLE END SOUTH")
    signboard(Vector2(-226.12,-538.44),"WINDFALL LANE")
    section()
    for side:float in [-1.,1.]:
        for i:int in PLOTS.size():
            allotment(PLOTS[i],side,i+(10 if side<0. else 0))
            if i==3 or i==9:section()
        for i:int in HOMES.size():
            cottage(Vector2(HOMES[i],LANE.y-9.98*side),side,i+(7 if side<0. else 0))
            if i==2 or i==6:section()
    solid=Callable()
