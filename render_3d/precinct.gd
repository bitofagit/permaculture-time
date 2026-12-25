extends Node3D
## One survey for street furniture, roofs and ledges. Slabs are given an
## absolute top so the camera, hands and tyres agree on sloping streets.
const V:=preload("res://sim/valley.gd")
const I:=preload("res://sim/ings.gd")
const J:=preload("res://render_3d/joinery.gd")
const Actor:=preload("res://render_3d/walker.gd")
const PAINT:Array[String]=["295C59","A14D3F","405876","B47F33","577047","735065"]
const SHOP:Array[String]=["READING ROOM","PYE & SON","THE SHUTTLE","SEED EXCHANGE","THE SCHOOL","WEST RIDING","BRASS BAND","THE POST","MILL STORES","TEA ROOMS","THE LOOM","THE STATION"]
const STONE:Array[String]=["A48C74","877C68","AE987A","978777","9A836A"]
const WALKERS:Array[Vector2]=[I.GROUP,Vector2(-204,-317),Vector2(-237,-354),Vector2(-194,-382),Vector2(-251,-424),Vector2(-210,-410),Vector2(-217,-371)]
var spans:Array[Rect2]=[]
var tops:PackedFloat32Array=[]
var bins:Dictionary={}
var roofs:Array[Node3D]=[]
var beds:Array[Node3D]=[]
var villagers:Array[Actor]=[]
var t:=0.
var last_plots:=-1
var caps:Node3D=Node3D.new()
var chapel:=preload("res://render_3d/chapel.gd").new()
var crop:=preload("res://render_3d/wheat.gd").new()
var rng:=RandomNumberGenerator.new()
var number:=0

func mesh_for(m:J,parent:Node3D,at:Vector3=Vector3.ZERO)->MeshInstance3D:
    var piece:=MeshInstance3D.new()
    piece.mesh=m.bake()
    piece.position=at
    parent.add_child(piece)
    return piece

func add_slab(p:Vector2,span:Vector2,top:float)->void:
    var r:=Rect2(p-span*.5,span)
    var id:=spans.size()
    spans.append(r)
    tops.append(top)
    var a:=Vector2i(((r.position-Vector2.ONE*3.5)/12.).floor())
    var b:=Vector2i(((r.end+Vector2.ONE*3.5)/12.).floor())
    for z:int in range(a.y,b.y+1):
        for x:int in range(a.x,b.x+1):
            var key:=Vector2i(x,z)
            if not bins.has(key):bins[key]=[]
            var indices:Array=bins[key]
            indices.append(id)

func ledge(p:Vector2)->Vector3:
    var key:=Vector2i((p/12.).floor())
    if not bins.has(key):return Vector3.INF
    var indices:Array=bins[key]
    var top:=-INF
    var winner:=-1
    for i:int in indices:
        if tops[i]>top and spans[i].grow(.275).has_point(p):
            top=tops[i]
            winner=i
    if winner<0:return Vector3.INF
    var r:=spans[winner].grow(-.08)
    var q:=p.clamp(r.position,r.end)
    return Vector3(q.x,top,q.y)

func clear_at(p:Vector2,gap:float,h:float=0.)->bool:
    var key:=Vector2i((p/12.).floor())
    if not bins.has(key):return true
    var indices:Array=bins[key]
    for i:int in indices:
        if spans[i].grow(gap).has_point(p) and V.height(p.x,p.y)+h<tops[i]+.1:return false
    return true

func lettering(parent:Node3D,where:Vector3,title:String,scale_m:float=.012)->void:
    var text:=Label3D.new()
    text.font=preload("res://art/DMSans.ttf")
    text.text=title
    text.font_size=38
    text.pixel_size=scale_m
    text.modulate=Color("FFEDC0")
    text.outline_size=3
    text.visibility_range_end=76.
    text.position=where
    parent.add_child(text)

func terrace(p:Vector2,n:int,reverse:bool=false)->void:
    var root:=Node3D.new()
    root.name="Terrace "+str(number)
    add_child(root)
    root.position=V.point(p)
    root.rotation.y=PI if reverse else 0.
    var m:=J.new()
    for i:int in n:
        var x:=(i-(n-1)*.5)*8.
        var spot:=p+Vector2(-x if reverse else x,0)
        var h:=5.6+.38*(number%3)
        var front:=PAINT[number%PAINT.size()]
        var wall:=STONE[number%STONE.size()]
        var o:=Vector3.RIGHT*x
        add_slab(spot,Vector2(7.96,7.4),root.position.y+h+.2)
        m.box(o+Vector3.UP*(h*.5-1.),Vector3(7.99,h+2.,7.4),wall)
        for sign_z:float in [-1.,1.]:
            for y:float in [0.,2.93,h-.19]:
                m.box(o+Vector3(0,y,3.71*sign_z),Vector3(7.98,.18,.18),"CEB697")
            for k:int in 3:
                var c:=o+Vector3((k-1)*2.41,4.19,sign_z*3.73)
                m.box(c,Vector3(1.53,1.83,.14),"DEC9A6")
                m.box(c+Vector3(0,0,.072*sign_z),Vector3(1.27,1.58,.08),"38505A")
                m.box(c+Vector3(0,.03,.14*sign_z),Vector3(1.32,.089,.075),"FFE6BC")
                m.box(c+Vector3(0,.03,.14*sign_z),Vector3(.079,1.63,.08),"E9D9AD")
                m.box(c+Vector3(0,-.94,.08*sign_z),Vector3(1.86,.14,.41),"B1987C")
        m.box(o+Vector3(0,1.3,3.74),Vector3(7.78,2.69,.19),front)
        for side:float in [-1.,1.]:
            var c:=o+Vector3(2.26*side,1.37,3.88)
            m.box(c,Vector3(2.63,1.59,.08),"233F42")
            for j:int in 5:
                m.box(c+Vector3(.48*(j-2),-.47,.062),Vector3(.34,.29+.1*(j%3),.1),PAINT[(number+j)%6])
            m.box(c+Vector3(0,.0,.13),Vector3(.07,1.68,.11),"E8C68A")
        m.box(o+Vector3(0,1.,3.88),Vector3(1.21,2.11,.1),"4B3426")
        m.box(o+Vector3(0,1.51,3.96),Vector3(.93,.84,.08),"627E7E")
        m.box(o+Vector3(0,2.62,3.95),Vector3(7.91,.65,.23),front)
        lettering(root,o+Vector3(0,2.62,4.08),SHOP[number%SHOP.size()])
        if number%3!=1:
            for j:int in 15:
                var a:=o+Vector3(-3.5+j*.5,2.27,4.)
                m.prism(a,a+Vector3(0,-.32,1.18),Vector3.RIGHT*.25,Vector3.UP*.047,front if j%2 else "EDD193")
            add_slab(spot+Vector2(0,-4.56 if reverse else 4.56),Vector2(7.48,1.08),root.position.y+2.13)
        m.box(o+Vector3.UP*(h+.02),Vector3(8.,.38,7.98),"484955")
        for side:float in [-1.,1.]:
            m.box(o+Vector3(0,h+.2,side*3.9),Vector3(7.96,.33,.25),"6B6760")
        m.box(o+Vector3(2.8,h+.66,-1.79),Vector3(1.19,1.32,.82),"86695A")
        for j:int in 2:m.rod(o+Vector3(2.5+j*.58,h+1.21,-1.79),o+Vector3(2.5+j*.58,h+1.86,-1.79),.19,"9E5941",7)
        # Delivery crates, canopy and stepped stone returns form a climb
        # from the pavement to the roof at every end of a terrace.
        if i==0:
            for step:int in 5:
                var at:=Vector3(x-5.33,0.,4.2-step*1.65)
                var top:=(h+.18)*(step+1)/5.6
                var world:=root.to_global(at)
                add_slab(Vector2(world.x,world.z),Vector2(2.29,1.56),root.position.y+top)
                m.box(at+Vector3.UP*(top*.5-.3),Vector3(2.29,top+.6,1.56),"856747" if step<2 else wall)
                m.box(at+Vector3.UP*(top-.08),Vector3(2.34,.16,1.62),"CFAC78")
        number+=1
    mesh_for(m,root)

func bed(p:Vector2,i:int)->void:
    var pot:=J.new()
    pot.box(Vector3.UP*.28,Vector3(3.15,.66,1.52),"906348")
    pot.box(Vector3.UP*.64,Vector3(2.96,.1,1.36),"503626")
    for j:int in 3:
        pot.box(Vector3(0,.14+j*.22,.77),Vector3(3.2,.052,.07),"CAA36E")
    for side:float in [-1.,1.]:pot.box(Vector3(side*1.47,.39,.76),Vector3(.13,.84,.16),"57472E")
    var post:=Vector3(1.25,1.,0.)
    pot.box(post,Vector3(.1,1.3,.12),"665237")
    pot.box(post+Vector3.UP*.54,Vector3(.64,.47,.09),"296457")
    pot.rod(post+Vector3(0,.42,.06),post+Vector3(-.14,.63,.06),.043,"B9CA76",5)
    pot.rod(post+Vector3(0,.44,.06),post+Vector3(.13,.56,.06),.061,"B9CA76",5)
    var base:=mesh_for(pot,self,V.point(p))
    add_slab(p,Vector2(3.15,1.52),base.position.y+.69)
    var leaves:=J.new()
    for k:int in 36:
        var a:=Vector3(rng.randf_range(-1.28,1.28),.68,rng.randf_range(-.49,.49))
        var h:=rng.randf_range(.27,.67)*(1.5 if i in [3,6] else .86)
        var b:=a+Vector3(.13*sin(k),h,.12*cos(k))
        leaves.cone(a,b,.104,.035,"538241" if k%2 else "93B449",5)
        if k%3==1:leaves.cone(b,b+Vector3.UP*.115,.095,.02,"E26045" if i%2 else "F2CE73",5)
    beds.append(mesh_for(leaves,base))

func ramp(i:int)->void:
    var pos:=I.FEET[i]
    var d:=I.DIR[i]
    var right:=-d.orthogonal()
    var w:=I.WIDTH[i]
    var m:=J.new()
    var a:=V.point(pos)
    var b:=V.point(pos+d*I.LENGTH[i])
    var len_m:=I.LENGTH[i]
    var along:=(b-a).normalized()
    var across:=Vector3(right.x,0,right.y)
    # All angles are derived from the same survey the physics uses.
    for j:int in 7:
        var off:=across*((j-3)*w*2./7.)
        m.prism(a+off,b+off,across*w*.14,Vector3.UP*.068,"936542" if j%2 else "C39258")
    for j:int in 4:
        var p:=a.lerp(b,.24+j*.23)
        m.prism(p-across*w,p+across*w,along*.12,Vector3.UP*.115,"60412A")
        for k:int in 3:
            var foot:=p+across*(k-1)*w*.58
            var floor_at:=V.ground(foot.x,foot.z)
            var depth:=maxf(.18,foot.y-floor_at-.12)
            if i%2:
                m.cone(foot-Vector3.UP*(depth+.28),foot-Vector3.UP*.14,w*.51,w*.28,"797268" if k%2 else "6F695F",7)
            else:
                m.box(foot-Vector3.UP*(.14+depth*.5),Vector3(w*.58,depth,1.83),"D2A045")
                for sign_x:float in [-1.,1.]:m.box(foot+Vector3(.42*sign_x,-.14-depth*.5,0),Vector3(.075,depth+.01,1.86),"856438")
    for side:float in [-1.,1.]:
        for j:int in 4:
            var q:=pos+d*(len_m-2.-j*7.)+right*side*(w+.45)
            var foot:=V.point(q)
            m.rod(foot,foot+Vector3.UP*2.9,.047,"8A643E",6)
            var top:=foot+Vector3.UP*2.85
            m.tri(top,top-Vector3.UP*.62,top+across*side*.85-Vector3.UP*.3,"E1592F")
    mesh_for(m,self).name=I.RUNS[i]

func crossing()->void:
    var m:=J.new()
    for j:int in 40:
        var p:=Vector3(-81.,-1.98,-271.8+j*.4)
        m.box(p,Vector3(7.52,.25,.377),"926E49" if j%3 else "BB9265")
    for side:float in [-1.,1.]:
        var p:=Vector3(-81.+side*3.75,-1.44,-264.)
        m.box(p,Vector3(.2,.18,16.),"6E553C")
        for j:int in 9:m.box(p+Vector3(0,-.95,j*1.96-7.84),Vector3(.26,3.4,.28),"5B4837")
        add_slab(Vector2(p.x,p.z),Vector2(.28,16.),-1.34)
    mesh_for(m,self).name="Harvest bridge"

func arches()->void:
    var m:=J.new()
    for i:int in 10:
        var z:=-436.+(i-4.5)*18.
        var p:=Vector3(234.,0,z)
        m.box(p+Vector3.UP*7.,Vector3(6.3,24.,3.4),"897663")
        add_slab(Vector2(234,z),Vector2(6.3,3.4),20.)
        if i==9:continue
        for k:int in 17:
            var a:=k*PI/17.
            var b:=(k+1)*PI/17.
            var q:=p+Vector3(0,10.1,9.)
            var a1:=q+Vector3(0,sin(a),cos(a))*7.47
            var b1:=q+Vector3(0,sin(b),cos(b))*7.47
            m.prism(a1,b1,Vector3.RIGHT*3.25,(a1-q).normalized()*.64,STONE[k%5])
            var from:=(a1+b1)*.5
            m.box(Vector3(234.,(from.y+19.)*.5,from.z),Vector3(6.2,19.-from.y,absf(a1.z-b1.z)+.15),"867362")
    m.box(Vector3(234,19,-436),Vector3(7.,1.2,166.),"64594D")
    mesh_for(m,self).name="Nine Arches"

func build()->void:
    name="Mossbeck and the Ings"
    rng.seed=461
    add_child(caps)
    add_child(crop)
    crop.build()
    add_child(chapel)
    chapel.build(add_slab)
    green()
    crossing()
    arches()
    for i:int in I.FEET.size():ramp(i)
    terrace(Vector2(-207,-365),3)
    terrace(Vector2(-250,-362),3)
    terrace(Vector2(-189,-407),2)
    terrace(Vector2(-248,-403),3,true)
    terrace(Vector2(-202,-436),4)
    terrace(Vector2(-247,-436),3)
    terrace(Vector2(-193,-337),2,true)
    terrace(Vector2(-248,-339),2,true)
    terrace(Vector2(-188,-377),2,true)
    for i:int in I.PATCHES.size():bed(I.PATCHES[i],i)
    for i:int in WALKERS.size():
        var person:=Actor.new()
        add_child(person)
        person.setup(i%2==0)
        var guest:int=[6,1,2,5,0,4,2][i]
        chapel.dress(person,guest)
        villagers.append(person)
    var marker:=J.new()
    for side:float in [-1.,1.]:marker.box(Vector3(side*2.25,1.8,0.),Vector3(.16,3.6,.16),"665037")
    marker.box(Vector3(0,3.47,0),Vector3(4.9,.69,.21),"225B47")
    var sign_node:=mesh_for(marker,self,V.point(I.GROUP+Vector2(0,-1.4)))
    lettering(sign_node,Vector3(0,3.48,.15),"INCREDIBLE EDIBLE",.0103)
    var street:=J.new()
    for j:int in 6:
        for x:float in [-267.,-224.,-174.]:
            var base:=V.point(Vector2(x,-342.-j*15.))
            street.rod(base,base+Vector3.UP*3.19,.087,"364947",7)
            street.box(base+Vector3.UP*3.31,Vector3(.4,.57,.4),"FAD692")
            street.cone(base+Vector3.UP*3.6,base+Vector3.UP*3.94,.42,.065,"33504C",5)
    var tower:=V.point(Vector2(-261,-389))
    street.box(tower+Vector3.UP*6.89,Vector3(6.2,14.,6.2),"986B4C")
    street.cone(tower+Vector3.UP*14.,tower+Vector3.UP*18.8,4.92,.31,"46505A",4)
    add_slab(Vector2(-261,-389),Vector2(6.2,6.2),14.+tower.y)
    for j:int in 4:
        var normal:=Vector3.BACK.rotated(Vector3.UP,j*PI*.5)
        var face:=tower+normal*3.19+Vector3.UP*11.4
        street.rod(face,face+normal*.13,1.74,"F8E3B3",20)
        street.beam(face+normal*.19,face+normal*.19+Vector3.UP*1.28,.16,"323639")
        street.beam(face+normal*.19,face+normal*.19+normal.cross(Vector3.UP)*.82,.18,"323639")
    mesh_for(street,self).name="Clock square"

func refresh(book:I,day:int,dt:float)->void:
    t+=dt
    if last_plots!=book.plots:
        last_plots=book.plots
        for i:int in beds.size():beds[i].visible=bool(last_plots&(1<<i))
    for i:int in villagers.size():
        var p:=WALKERS[i]
        var v:=Vector2.ZERO
        if i:
            p.x+=3.4*sin(t*.43+i)
            v.x=1.46*cos(t*.43+i)
        villagers[i].move_to(p,v,dt)
        if not i:villagers[i].rotation.y=PI
    crop.restate(book,day)

func green()->void:
    # Leave the middle and the mill jump's run-out open for play.
    var m:=J.new()
    for i:int in 5:
        var centre:=I.ORCHARD+Vector2.from_angle(i*1.28)*8.1
        var a:=V.point(centre)
        if i in [0,3]:
            m.box(a+Vector3.UP*.52,Vector3(2.85,.16,.76),"9C653E")
            for s:float in [-1.,1.]:
                m.box(a+Vector3(.92*s,.28,0),Vector3(.16,.56,.6),"325045")
                m.beam(a+Vector3(.92*s,.28,-.19),a+Vector3(.92*s,1.31,-.4),.14,"325045")
            m.box(a+Vector3(0,1.07,-.32),Vector3(2.85,.33,.11),"865B32")
            add_slab(centre,Vector2(2.85,.83),a.y+.63)
        else:
            m.cone(a,a+Vector3(.24,2.1,0),.35,.22,"5A4433")
            add_slab(centre,Vector2(.58,.58),a.y+2.27)
            for j:int in 5:
                var u:=j*2.4
                var b:=a+Vector3(sin(u)*1.39,2.73+.31*j,cos(u)*1.31)
                m.cone(a+Vector3(.15,1.23,0),b,.201,.07,"5A4433")
                var hue:String=["657843","798138","889348","687A39","879F51"][j]
                m.cone(b-Vector3.UP*.52,b+Vector3.UP*.66,1.53,.89,hue,8)
                m.cone(b+Vector3.UP*.66,b+Vector3.UP*1.16,.89,.056,hue,8)
                for k:int in 6:
                    var pos:=b+Vector3(sin(k*1.7),-.54,cos(k*1.7))*1.14
                    m.rod(pos,pos+Vector3.UP*.15,.115,"BC5630",6)
    mesh_for(m,self).name="Orchard green"
