extends Node3D
## The six existing gates open on to a second run of fields. Keep the
## middle of every paddock open to a walker and the nine arches clear.
const V:=preload("res://sim/valley.gd")
const W:=preload("res://sim/walk.gd")
const P:=W.Pasture
const N:=W.Parish
const J:=preload("res://render_3d/joinery.gd")
const Animal:=preload("res://render_3d/stock_animal.gd")
const X:=Vector3.RIGHT
const Z:=Vector3.BACK
const UP:=Vector3.UP
const OAK:="896444"
const WOOD:="644831"
const SHEET:="48574F"
const MOSS:=Vector2(-1108,-340)
const HIDE:=Vector2(-1108,-370)
const POOL:=Vector2(-1108,-408)
const SMALL:=Vector2(-1146,-337)
const SIGNS:Array[String]=["Spindle Dairy    •    Hay close","Pear Tree    •    Fruit alleys","Rooting End    •    Pig arks","Whin Fold    •    Grazing cells","Bare Bank    •    Open furrows","Last Acre    •    Fallow"]
const LEAVES:Array[String]=["789C51","55844B","9BAC57","678B47","739954"]
var m:=J.new()
var flock:Array[Animal]=[]
var homes:Array[Vector2]=[]
var elapsed:=0.
var barrier:Callable

func finish(title:String)->void:
    var node:=MeshInstance3D.new()
    node.mesh=m.bake()
    node.name=title
    node.visibility_range_end=188.
    node.visibility_range_end_margin=9.
    add_child(node)
    m=J.new()

func ray(t:float)->Vector3:
    return Vector3(cos(t),0.,sin(t))

func sign_at(where:Vector2,title:String,caption:String="")->void:
    var p:=V.point(where)
    for s:float in [-1.,1.]:
        m.box(p+UP*.77+X*1.69*s,Vector3(.127,1.85,.127),WOOD)
    m.box(p+UP*1.47,Vector3(4.18,.83,.146),"D0AB6B")
    m.box(p+UP*1.47,Vector3(4.08,.75,.16),"214538")
    for s:float in [-1.,1.]:
        var label:=Label3D.new()
        label.text=title if caption.is_empty() else title+"\n"+caption
        label.position=p+UP*1.47+Z*.091*s
        label.rotation.y=0. if s>0. else PI
        label.font=preload("res://art/DMSans.ttf")
        label.font_size=40
        label.pixel_size=.0051
        label.modulate=Color("FFF1CB")
        label.outline_size=1
        label.visibility_range_end=35.
        add_child(label)

func strip(a:Vector2,b:Vector2,w:float,tone:String,h:=.065)->void:
    var wing:=a.direction_to(b).orthogonal()*w*.5
    var n:=ceili(a.distance_to(b)/1.58)
    var l:=V.point(a-wing,h)
    var r:=V.point(a+wing,h)
    for i:int in range(1,n+1):
        var q:=a.lerp(b,float(i)/n)
        var u:=V.point(q-wing,h)
        var v:=V.point(q+wing,h)
        m.tri(l,r,v,tone)
        m.tri(l,v,u,tone)
        l=u
        r=v

func fence(a:Vector2,b:Vector2)->void:
    var n:=ceili(a.distance_to(b)/3.36)
    var last:=V.point(a)
    for j:int in n+1:
        var p:=V.point(a.lerp(b,float(j)/n))
        m.box(p+UP*.53,Vector3(.15,1.45,.15),WOOD)
        if j>0:
            m.beam(last+UP*.52,p+UP*.52,.071,OAK)
            m.beam(last+UP*1.04,p+UP*1.04,.091,"A78359")
        last=p

func foliage(p:Vector3,r:float,h:float,i:int)->void:
    m.cone(p-UP*h*.69,p,.53*r,r,"466742",6)
    m.cone(p,p+UP*h,r,.34*r,LEAVES[i%5],6)

func tree(where:Vector2,i:int,willow:=false)->void:
    var p:=V.point(where)
    var h:=(3.16 if willow else 1.68)+.42*sin(i)
    var trunk:=p+UP*h
    m.cone(p-UP*.23,trunk,.38 if willow else .19,.12,WOOD,6)
    for j:int in 5:
        var v:=ray(j*2.4+i)
        var q:=trunk+v*(1.86 if willow else 1.12)+UP*(.82+j*.35)
        m.cone(trunk-UP*.39,q,.137,.057,OAK,5)
        foliage(q,2.12 if willow else 1.46,1.85 if willow else 1.23,i+j)
        for k:int in 3:
            var tip:=q+v.rotated(UP,.62*(k-1))*(1.98 if willow else 1.32)
            if willow:
                m.cone(tip,tip-UP*(1.74+.76*sin(k+q.z)),.53,.013,"799853",5)
            else:
                m.cone(tip-UP*.136,tip,.058,.092,"D95136" if i%2 else "E6B843",5)

func trough(where:Vector2)->void:
    var q:=V.point(where)
    m.box(q+UP*.32,Vector3(2.96,.73,1.16),"7F8D86")
    m.box(q+UP*.689,Vector3(2.74,.055,.94),"6399A2")
    m.beam(q-X*1.36,q-X*1.36+UP*1.14,.089,"516157")
    m.beam(q-X*1.36+UP*1.14,q-X*.85+UP*1.14,.089,"516157")

func ark(where:Vector2)->void:
    var a:=V.point(where)
    for k:int in 8:
        var t:=k*PI/8.
        var u:=(k+1)*PI/8.
        var p:=a+X*1.92*cos(t)+UP*1.64*sin(t)
        var q:=a+X*1.92*cos(u)+UP*1.64*sin(u)
        m.prism(p,q,Z*1.76,(q-p).cross(Z).normalized()*.041,"879484")
        m.tri(a-Z*1.72,p-Z*1.72,q-Z*1.72,WOOD)
        for s:float in [-1.,1.]:m.beam(p+Z*1.76*s,q+Z*1.76*s,.105,SHEET)
    m.box(a+UP*.075,Vector3(3.12,.18,3.6),"D7AA58")
    barrier.call(where,Vector2(3.79,3.49))

func turnout(q:Vector2,kind:int,count:int)->void:
    for j:int in count:
        var a:=Animal.new()
        add_child(a)
        a.make(kind,j)
        a.hide()
        flock.append(a)
        homes.append(q+Vector2((-7. if j%2==0 else 7.)+1.37*sin(j*4.3),-16.-floorf(j*.5)*9.44))

func update(p:Vector2,dt:float)->void:
    elapsed+=dt
    for i:int in flock.size():
        var a:=flock[i]
        a.visible=p.distance_squared_to(homes[i])<111.*111.
        if not a.visible:continue
        var phase:=elapsed*(.156+.034*(i%4))+i*2.36
        var q:=homes[i]+Vector2(2.17*sin(phase),2.05*cos(phase*.84))
        if not a.initialized:a.heading=phase
        a.animate(V.point(q),dt,cos(phase*1.31)>.1,sin(phase)<-.81,false)
        a.position.y=V.height(a.position.x,a.position.z)

func field(i:int)->void:
    var x:=N.AT[i].x
    var near_z:=-460. if i==N.FALLOW else -466.
    var far_z:=-490. if i==N.FALLOW else -543.
    var q:=Vector2(x,near_z)
    strip(q+Vector2(0,8),Vector2(x,far_z),2.48,"B3996B")
    for s:float in [-1.,1.]:
        var a:=Vector2(x+s*15.,near_z)
        var b:=Vector2(a.x,far_z)
        fence(a,b)
        fence(a,q+Vector2(s*2.5,0))
        fence(b,Vector2(x+s*2.5,far_z))
    sign_at(q+Vector2(-5.64,1.46),SIGNS[i])
    match i:
        N.DAIRY:
            turnout(q,P.CATTLE,6)
            trough(q+Vector2(11.,-7.))
            for j:int in 10:
                var c:=V.point(q+Vector2(7.+3.*cos(j*2.4),-43.-j*3.3),.93)
                m.rod(c-X*.79,c+X*.79,.99,"C59F56",11)
                for s:float in [-1.,1.]:
                    m.rod(c+X*s*.46,c+X*s*.51,1.012,"92744F",11)
                    m.rod(c+X*s*.79,c+X*s*.809,.65,"D3B274",11)
            for j:int in 5:tree(q+Vector2(-11.,-43.-j*6.9),j)
        N.ORCHARD:
            for j:int in 9:
                for s:float in [-1.,1.]:
                    var u:=q+Vector2(s*(6.+1.2*(j%2)),-6.-8.*j)
                    tree(u,j+int(s)+1)
                    for k:int in 4:
                        var t:=V.point(u+Vector2(5.6*s,k*1.8-2.),.6)
                        foliage(t,1.11,.98,j+k)
                        for r:int in 5:
                            var fruit:=t+ray(r*1.25)*1.07
                            m.cone(fruit,fruit-UP*.16,.105,.035,"9B3447",4)
        N.PIGS:
            turnout(q,P.PIG,6)
            trough(q+Vector2(-10.,-7.))
            for s:float in [-1.,1.]:
                for j:int in 3:
                    var a:=q+Vector2(s*8.,-46.-11.*j)
                    ark(a)
                    strip(a+Vector2(-4.5,4.1),a+Vector2(4.5,4.1),3.3,"795438")
                for j:int in 6:
                    var b:=q+Vector2(s*(4.65+j*1.41),-12.+sin(j))
                    strip(b,b+Vector2(.56*cos(j),-24.),1.32,"896347" if j%2 else "77563B")
        N.FOLD:
            turnout(q,P.SHEEP,10)
            for z:float in [-20.6,-39.2,-58.]:
                for s:float in [-1.,1.]:
                    fence(q+Vector2(s*2.55,z),q+Vector2(s*15.,z))
                trough(q+Vector2(11.75,z-2.42))
            for j:int in 5:
                var b:=q+Vector2(-11.,-65.-j*2.)
                fence(b,b+Vector2(7.,0.))
        N.BANK:
            for s:float in [-1.,1.]:
                for j:int in 10:
                    var a:=q+Vector2(s*(3.14+j*1.16),-3.)
                    strip(a,a+Vector2(0,-69.),1.12,"81593E" if j%2==0 else "996D4D")
                    if j%3==0:
                        for k:int in 17:
                            var p:=V.point(a+Vector2(.35*sin(k),-k*4.),.1)
                            m.cone(p,p+UP*.32,.18,.022,"AAA34A",5)
        N.FALLOW:
            for s:float in [-1.,1.]:
                for j:int in 51:
                    var b:=V.point(q+Vector2(s*(3.32+10.*fposmod(.618*j,1.)),-3.-24.*fposmod(j*.414,1.)))
                    if j%9==0:foliage(b+UP*.61,1.65,1.12,j)
                    for k:int in 5:
                        var p:=b+ray(k*2.4)*.55
                        var top:=p+UP*(.74+.39*sin(k*3.+j))
                        m.beam(p,top,.038,"909948")
                        m.cone(top,top+UP*.12,.155,.07,"B499D9" if j%3 else "F5D390",5)
    finish(N.PLACES[i]+" back field")

func pool(c:Vector2,r:Vector2)->void:
    var core:=V.point(c,.041)
    var last:=core+X*r.x
    var mud:=core+X*(r.x+1.52)-UP*.014
    for j:int in range(1,73):
        var angle:=TAU*j/72.
        var d:=ray(angle)
        var rim:=core+Vector3(d.x*r.x,0.,d.z*r.y)*(1.+.076*sin(angle*5.)+.05*sin(angle*11.))
        var edge:=rim+d*(1.52+.5*sin(angle*7.))-UP*.014
        m.tri(core,last,rim,"4C8791")
        m.tri(last,mud,rim,"877651")
        m.tri(mud,edge,rim,"877651")
        # Leave an unbroken sightline out of the hide and clear the planks.
        if absf(rim.z-SMALL.y)>2.05 and absf(rim.x-HIDE.x)>4.1:
            for k:int in 9:
                var base:=last.lerp(rim,k/9.)+d*sin(k*2.9)*.48
                var tip:=base+UP*(.64+.41*sin(j*1.82+k))+d*.18
                m.tri(base-X*.076,base+X*.076,tip,"96A052")
                m.tri(base-Z*.08,base+Z*.08,tip+X*.17,"647A42")
                if k%3==0:
                    m.beam(base,tip+UP*.18,.026,"7C8238")
                    m.rod(tip+UP*.07,tip+UP*.26,.046,"69432A",5)
        var ripple:=core.lerp(rim,.21+.67*fposmod(.72*j,1.))+UP*.016
        m.tri(ripple-X*.65,ripple+Z*.16,ripple+X*1.17,"83B6B6")
        last=rim
        mud=edge
    for j:int in 3:
        var q:=core+X*(j-1)*r.x*.55+Z*(5.+sin(4.*j)*4.)
        var tip:=q+UP*(2.08+.34*j)
        m.cone(q-UP*.13,tip,.16,.098,WOOD,7)
        m.beam(tip-X*1.68,tip+X*1.68,.146,OAK)
        m.beam(tip-UP*.85,tip+X*.94,.115,WOOD)
        for k:int in 3:
            var twig:=q-X*(.92+.76*k)
            m.beam(twig,twig+UP*(.6+.27*sin(k)),.186,"645238")

func boardwalk(a:Vector2,b:Vector2)->void:
    var n:=ceili(a.distance_to(b)/.39)
    var delta:=(b-a)/n
    var side:=Vector3(delta.y,0,-delta.x).normalized()
    for j:int in n:
        var p:=V.point(a+delta*(j+.5))
        m.prism(p+UP*.061,p+UP*.114,side*1.33,Vector3(delta.x,0,delta.y)*.463,"AE8358" if j%3 else "BF9464")
        if j%7==2:
            for s:float in [-1.,1.]:
                m.box(p+side*1.34*s+UP*.135,Vector3(.165,.47,.165),WOOD)
    for s:float in [-1.,1.]:
        var offset:=side*1.313*s+UP*.178
        m.beam(V.point(a)+offset,V.point(b)+offset,.136,"856441")

func hide_frame()->void:
    var p:=V.point(HIDE)
    m.box(p+UP*.055,Vector3(8.04,.124,5.38),OAK)
    var roof:=p+UP*2.82
    m.prism(roof-Z*3.33-UP*.22,roof+Z*3.33+UP*.22,X*4.68,UP*.114,SHEET)
    for j:int in 19:
        var x:=X*(j-9)*.498
        m.beam(roof-Z*3.33-UP*.103+x,roof+Z*3.33+UP*.337+x,.042,"798074")
    for s:float in [-1.,1.]:
        for z:float in [-2.55,2.55]:
            m.box(p+X*3.89*s+UP*1.36+Z*z,Vector3(.189,3.32,.189),WOOD)
        for i:int in 12:
            var h:=UP*(.19+i*.209)
            var tone:=OAK if i%2 else "9A7045"
            m.box(p+X*3.9*s+h,Vector3(.16,.205,5.19),tone)
            m.box(p+X*2.66*s+h+Z*2.56,Vector3(2.51,.205,.18),tone)
            if i<5 or i>=10:m.box(p+X*1.92*s+h-Z*2.56,Vector3(3.88,.205,.18),tone)
        m.box(p+X*2.91*s+UP*.594+Z*1.43,Vector3(1.63,.116,.58),"AC835D")
        for k:float in [-.61,.61]:
            m.box(p+X*(2.91*s+k)+UP*.33+Z*1.43,Vector3(.141,.48,.46),WOOD)
        barrier.call(HIDE+Vector2(3.9*s,0.),Vector2(.16,5.2))
        barrier.call(HIDE+Vector2(2.66*s,2.56),Vector2(2.5,.18))
    m.box(p+UP*1.17-Z*2.51,Vector3(7.83,.116,.44),"B28755")
    m.box(p+UP*1.68-Z*2.56,Vector3(.123,1.25,.17),WOOD)
    barrier.call(HIDE-Vector2(0,2.56),Vector2(7.81,.18))

func reserve()->void:
    pool(POOL,Vector2(43,27))
    pool(SMALL,Vector2(21,17))
    finish("Curlew Moss pools and roosts")
    boardwalk(Vector2(-1175,-337),Vector2(-1108,-337))
    boardwalk(Vector2(-1108,-338.36),Vector2(-1108,-367.31))
    hide_frame()
    strip(Vector2(-1175,-337),Vector2(-1175,-362),2.35,"B09D74")
    strip(Vector2(-1175,-362),Vector2(-1162,-362),2.35,"B09D74")
    strip(Vector2(-1162,-362),Vector2(-1162,-445),2.35,"B09D74")
    strip(Vector2(-1162,-445),Vector2(-1052,-445),2.35,"AC9870",.076)
    strip(Vector2(-1052,-445),Vector2(-1052,-337),2.35,"B09D74")
    strip(Vector2(-1052,-337),Vector2(-1108,-337),2.35,"AC9870",.076)
    strip(Vector2(-1162,-362),Vector2(-1052,-362),2.04,"BDA67B",.055)
    sign_at(MOSS+Vector2(4.,-3.),"CURLEW MOSS","Starlings gather here at dusk")
    sign_at(Vector2(-1112,-365),"THE HIDE","Watch through the long window")
    sign_at(Vector2(-1172,-342),"WILLOW FRINGE","Look for fresh shoots on old stools")
    sign_at(Vector2(-1056,-397),"THE POOL","Count the roosts above the water")
    finish("Curlew Moss boardwalk and hide")
    for j:int in 36:
        var t:=TAU*j/36.
        var q:=Vector2(-1108+72.*cos(t),-378+84.*sin(t))
        if absf(q.x+1175.)<4. or absf(q.x+1052.)<3.:continue
        tree(q,j,true)
    for j:int in 7:tree(Vector2(-1159.+6.1*j,-314.+2.4*sin(j)),j,true)
    finish("Willow fringe")

func build(solid:Callable)->void:
    name="Outer fields and Curlew Moss"
    barrier=solid
    for i:int in 6:field(i)
    reserve()
    barrier=Callable()
