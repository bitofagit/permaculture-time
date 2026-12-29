extends Node3D
## All six gates lead off the same valley road. One static mesh per
## holding, plus the moving stock. Sleep whole groups outside the view.
const V:=preload("res://sim/valley.gd")
const W:=preload("res://sim/walk.gd")
const N:=W.Parish
const P:=W.Pasture
const J:=preload("res://render_3d/joinery.gd")
const Animal:=preload("res://render_3d/stock_animal.gd")
const Actor:=preload("res://render_3d/walker.gd")
const Dress:=preload("res://render_3d/chapel.gd")
const PAINT:=["435C60","476748","813E2B","31504B","856B4B","75614F"]
var cottage:=preload("res://render_3d/red_shawl.gd").new()
var wood:=preload("res://render_3d/birch_wood.gd").new()
var people:Dictionary[int,Actor]={}
var animals:Array[Animal]=[]
var fields:PackedInt32Array=[]
var slots:PackedInt32Array=[]
var cages:MeshInstance3D
var second_rail:MeshInstance3D
var new_crop:MeshInstance3D
var team:MeshInstance3D
var t:=0.
var slab:Callable

func mesh(m:J,where:=Vector3.ZERO)->MeshInstance3D:
    var item:=MeshInstance3D.new()
    item.mesh=m.bake()
    item.position=where
    add_child(item)
    return item

func farm_sign(q:Vector2,words:String,reverse:bool)->void:
    var m:=J.new()
    var p:=V.point(q)
    for x:float in [-1.25,1.25]:m.box(Vector3(x,.83,0),Vector3(.12,2.33,.12),"644934")
    m.box(Vector3.UP*1.62,Vector3(3.74,.79,.14),"264A43")
    for y:float in [1.28,1.96]:m.box(Vector3.UP*y,Vector3(3.78,.046,.155),"C69750")
    var board:=mesh(m,p)
    board.rotation.y=PI if reverse else 0.
    var text:=Label3D.new()
    text.text=words.to_upper()
    text.font=preload("res://art/DMSans.ttf")
    text.font_size=38
    text.outline_size=3
    text.pixel_size=.009
    text.modulate=Color("FFF1C5")
    text.position=Vector3(0,1.63,.082)
    text.visibility_range_end=42.
    board.add_child(text)

func pen(m:J,a:Vector2,b:Vector2)->void:
    var count:=ceili(a.distance_to(b)/2.56)
    var last:=V.point(a)
    for i:int in count+1:
        var q:=a.lerp(b,float(i)/count)
        var d:=V.point(q)
        m.box(d+Vector3.UP*.52,Vector3(.141,1.41,.141),"614E33")
        if i:
            for y:float in [.32,.7,1.075]:m.beam(last+Vector3.UP*y,d+Vector3.UP*y,.099,"8B6A45")
            # Each panel climbs with the ground. A single box at the
            # highest post would block a clear view over the lower rails.
            var prev:=Vector2(last.x,last.z)
            var size:=(q-prev).abs()+Vector2.ONE*.16
            slab.call((prev+q)*.5,size,(last.y+d.y)*.5+1.13)
        last=d

func shed(m:J,i:int,where:Vector2)->void:
    var q:=V.point(where)
    var paint:String=PAINT[i]
    var width:=3.42 if i!=N.DAIRY else 4.27
    var h:=3.1 if i!=N.DAIRY else 4.56
    var depth:=3.23
    m.box(q+Vector3.UP*(h*.5-.55),Vector3(width*2.,h+1.1,depth*2.),"96816A")
    slab.call(where,Vector2(width*2.,depth*2.),q.y+h+.12)
    for side:float in [-1.,1.]:
        var ridge:=q+Vector3.UP*(h+1.75)
        var eave:=q+Vector3((width+.41)*side,h,0)
        m.prism(ridge,eave,Vector3.BACK*(depth+.43),Vector3.UP*.109,paint if i!=N.FALLOW else "554E42")
        for j:int in 13:
            var shift:=Vector3.BACK*((j-6)*.58)
            m.beam(ridge+shift+Vector3.UP*.122,eave+shift+Vector3.UP*.122,.053,"676B62")
        var gable:=q+Vector3(0,h,side*depth)
        m.tri(gable-Vector3.RIGHT*width,gable+Vector3.RIGHT*width,gable+Vector3.UP*1.75,"AD926D")
        for j:int in 8:
            var p:=q+Vector3(side*(width-.32),.23+j*.37,-depth-.05)
            m.box(p,Vector3(.6,.284,.2),"CBB696")
        var door:=q+Vector3(side*.91,1.25,-depth-.093)
        m.box(door,Vector3(1.79,2.61,.179),paint)
        for top:float in [-1.,1.]:m.box(door+Vector3(0,top,-.13),Vector3(1.8,.144,.11),"CBAC7D")
        m.beam(door+Vector3(-side*.85,-1.,-.15),door+Vector3(side*.85,1.,-.15),.124,"CBAC7D")
    if i==N.DAIRY:
        for j:int in 2:
            var a:=V.point(where+Vector2(-6.08,1.54-j*3.1))
            m.rod(a-Vector3.UP*.51,a+Vector3.UP*7.25,1.45,"A5B2A9",14)
            m.cone(a+Vector3.UP*7.25,a+Vector3.UP*8.3,1.49,.21,"53636A",14)
            for k:int in 8:m.rod(a+Vector3.UP*(.34+k*.88),a+Vector3.UP*(.41+k*.88),1.48,"6C7979",14)
            slab.call(Vector2(a.x,a.z),Vector2.ONE*2.8,a.y+7.25)
    elif i==N.FALLOW:
        for j:int in 4:
            var a:=q+Vector3(-1.95,-.2+j*.47,-depth-.36)
            m.beam(a,a+Vector3(3.9,.051*j,.028),.17,"86643E")

func orchard(m:J,p:Vector2)->void:
    for j:int in 6:
        var a:=V.point(p+Vector2(4.+(j%3)*3.5,5.+floorf(j/3.)*4.5))
        m.cone(a-Vector3.UP*.21,a+Vector3.UP*2.8,.172,.093,"604130")
        for n:int in 6:
            var q:=a+Vector3(1.1*sin(n*2.4),2.24+.26*n,1.13*cos(n*2.4))
            m.beam(a+Vector3.UP*1.7,q,.114,"604130")
            m.cone(q-Vector3.UP*.61,q+Vector3.UP*.52,.917,.643,"557535" if n%2 else "789135")
            for k:int in 4:
                var pear:=q+Vector3(.738*sin(k*2.),-.42,.75*cos(k*2.))
                m.cone(pear,pear+Vector3.UP*.195,.091,.033,"D7B94F")
        for n:int in 5:
            var fruit:=a+Vector3(.85*sin(n),.026,.75*cos(n))
            m.cone(fruit,fruit+Vector3.UP*.156,.089,.021,"DBAA3C")

func farm(i:int)->void:
    var q:=N.AT[i]
    var m:=J.new()
    shed(m,i,q+Vector2(-5.,8.5 if i%2 else 9.9))
    farm_sign(q-Vector2(3.57,.32),N.PLACES[i],true)
    # The path widens at the mouth of the lane. Short boards flank it.
    for side:float in [-1.,1.]:
        pen(m,q+Vector2(side*2.58,.73),q+Vector2(side*10.82,.73))
    if i in [N.DAIRY,N.PIGS,N.FOLD]:
        pen(m,q+Vector2(10.82,.73),q+Vector2(10.82,13.))
        pen(m,q+Vector2(10.82,13.),q+Vector2(1.8,13.))
        pen(m,q+Vector2(1.8,13.),q+Vector2(1.8,.73))
        pen(m,q+Vector2(1.8,.73),q+Vector2(2.58,.73))
    if i==N.DAIRY:
        var metal:="6E7773"
        for z:float in [2.1,8.05,12.1]:
            for x:float in [2.2,6.2,10.4]:
                var a:=V.point(q+Vector2(x,z))
                m.rod(a-Vector3.UP*.15,a+Vector3.UP*3.97,.074,metal)
        var ridge:=V.point(q+Vector2(6.22,8.05),4.8)
        m.prism(ridge,V.point(q+Vector2(6.22,1.8),3.78),Vector3.RIGHT*4.92,Vector3.UP*.143,"3D5156")
        m.prism(ridge,V.point(q+Vector2(6.22,12.6),3.78),Vector3.RIGHT*4.92,Vector3.UP*.143,"526367")
        var extra:=J.new()
        for j:int in 2:
            var rail:=extra if j else m
            var start:=q+Vector2(2.4,2.6+j*8.77)
            for n:int in 8:
                var a:=V.point(start+Vector2(n,0))
                rail.rod(a,a+Vector3.UP*1.36,.046,metal)
                rail.box(a+Vector3.UP*.23,Vector3(.992,.48,.64),"8A704A")
                rail.box(a+Vector3.UP*.49,Vector3(.952,.15,.53),"CCAD60")
            rail.beam(V.point(start,1.27),V.point(start+Vector2(7,0),1.27),.087,metal)
        second_rail=mesh(extra)
        var cage:=J.new()
        for j:int in 2:
            var a:=V.point(q+Vector2(-1.75,2.62+j*1.28))
            for n:int in 10:
                var b:=a+Vector3((n-4.5)*.125,0,0)
                for s:float in [-.259,.259]:cage.rod(b+Vector3.BACK*s,b+Vector3(0,.54,s),.016,metal,5)
                cage.beam(b+Vector3(0,.54,-.259),b+Vector3(0,.54,.259),.018,metal)
            for s:float in [-.259,.259]:
                for y:float in [.05,.31,.51]:cage.beam(a+Vector3(-.565,y,s),a+Vector3(.565,y,s),.026,metal)
        cages=mesh(cage)
        var kits:=J.new()
        for i2:int in 2:
            var a:=V.point(q+Vector2(-1.64,2.84+i2*1.1))
            kits.box(a+Vector3.UP*.32,Vector3(.82,.65,.62),"22685E")
            kits.box(a+Vector3.UP*.69,Vector3(.88,.132,.66),"F7EBD3")
        team=mesh(kits)
    elif i==N.ORCHARD:orchard(m,q)
    elif i in [N.PIGS,N.BANK,N.FALLOW]:
        var cover:=J.new()
        for j:int in 18:
            var x:=2.37+j*.437
            for k:int in 9:
                var a:=V.point(q+Vector2(x,2.+k))
                var b:=V.point(q+Vector2(x,3.+k))
                m.prism(a,b,Vector3.RIGHT*.22,Vector3.UP*.047,"6E4F37" if (j+k)%3 else "805A3D")
                if i==N.BANK:
                    for r:int in 3:
                        var tip:=a.lerp(b,r*.33)+Vector3.UP*.056
                        cover.cone(tip,tip+Vector3(.04,.33+.16*sin(j+k+r),0),.226,.02,"62943E" if (j+r)%2 else "8FAD55",6)
        if i==N.BANK:new_crop=mesh(cover)
        if i==N.FALLOW:
            for j:int in 10:
                var a:=V.point(q+Vector2(2.4+j*.87,3.+sin(j)))
                m.cone(a-Vector3.UP*.3,a+Vector3.UP*(1.36+.58*sin(j*1.23)),.67,.23,"6F773B",8)
    mesh(m).name=N.PLACES[i]

func group(field:int,kind:int,count:int)->void:
    for j:int in count:
        var a:=Animal.new()
        add_child(a)
        a.make(kind,j)
        animals.append(a)
        fields.append(field)
        slots.append(j)
        a.heading=PI
        a.hide()

func build(add_slab:Callable)->void:
    slab=add_slab
    add_child(cottage)
    cottage.build(slab)
    farm_sign(N.AT[N.GRAN]+Vector2(-3.96,6.72),"Red Shawl",false)
    add_child(wood)
    wood.build()
    for i:int in 6:farm(i)
    group(N.DAIRY,P.CATTLE,8)
    group(N.PIGS,P.PIG,3)
    group(N.FOLD,P.SHEEP,5)
    group(N.HOME,P.CATTLE,3)
    group(N.HOME,P.SHEEP,5)
    group(N.HOME,P.PIG,2)
    farm_sign(N.AT[N.HOME]+Vector2(-3.47,.16),"Whin Fold stock",false)
    for i:int in N.AT.size():
        if i in [N.LINT,N.HOME]:continue
        var a:=Actor.new()
        add_child(a)
        a.setup(i%2==0)
        var style:int=[2,6,1,4,7,3,5,0,0,0,6,7][i]
        Dress.dress(a,style)
        a.position=V.point(N.AT[i])
        a.name=N.PLACES[i]
        a.hide()
        people[i]=a
        if i==N.GRAN:
            var scarf:=J.new()
            scarf.cone(Vector3.UP*1.08,Vector3.UP*1.39,.393,.187,"A42E33",12)
            scarf.cone(Vector3.UP*1.36,Vector3.UP*1.48,.205,.183,"C44636",12)
            var shawl:=mesh(scarf)
            shawl.reparent(a,false)

## The same animal always has the same berth. Every wander ellipse is
## smaller than its stone close, including space for horns and a tail.
## Never steer stock along a player's ramp or through an opening gate.
func grazing(field:int,kind:int,j:int,u:float,opened:bool)->Vector2:
    var wave:=Vector2(sin(u),cos(u*.79))
    if field==N.HOME:
        if kind==P.CATTLE:return Vector2(-120.+j*5.,-2.16+sin(j*3.8)*1.11)+wave*Vector2(1.42,2.7)
        if kind==P.PIG:return Vector2(-102.+j*6.,14.)+wave*1.38
        return Vector2(-100.+(j%3)*4.8,2.1-floorf(j/3.)*6.3)+wave*1.46
    var centre:=N.AT[field]
    if field==N.DAIRY:
        var x:=3.25+(j%4)*1.72
        var z:=4.+floorf(j/4.)*(5.8 if opened else 2.24)
        return centre+Vector2(x,z)+wave*(.29 if opened else .082)
    return centre+Vector2(3.56+(j%3)*2.83,4.44+floorf(j/3.)*4.25)+wave*.85

# If the reticle is on a live cow, the ground beyond her feet is
# irrelevant. Intersect a small volume around each visible body. The
# usual survey then checks range, intervening walls and terrain.
func sight(eye:Vector3,ray:Vector3)->Vector2:
    var best:=56.
    var spot:=Vector2.INF
    for i:int in animals.size():
        if fields[i]!=N.DAIRY or not animals[i].visible:continue
        var a:=animals[i]
        var chest:=a.position+Vector3.UP*1.02
        for l:float in [-.36,.04,.48]:
            var offset:=chest+a.basis.z.normalized()*l-eye
            var along:=offset.dot(ray)
            if along<.01 or along>=best:continue
            if (ray*along-offset).length_squared()>.49*.49:continue
            best=along
            spot=Vector2(a.position.x,a.position.z)
    return spot

func update(w:W,p:Vector2,dt:float)->void:
    var day:=w.day()
    var book:=w.parish
    var open:=book.badgers>0
    t+=dt
    cages.visible=not open
    second_rail.visible=open
    team.visible=book.badgers==2
    new_crop.visible=book.helped>0
    cottage.update(p,book.meals)
    wood.update(book,p,day,w.minute,dt)
    for i:int in people:
        var a:=people[i]
        var point:=N.AT[i]
        var delta:=p-point
        a.visible=delta.length_squared()<56.*56.
        if not a.visible:continue
        a.move_to(point,Vector2.ZERO,dt)
        if delta.length_squared()<81.:a.rotation.y=atan2(-delta.x,-delta.y)
        elif i<6:a.rotation.y=0.
        if delta.length_squared()<19.:a.arms[0].rotation.x=.74+.29*sin(t*3.5+i)
    for i:int in animals.size():
        var field:=fields[i]
        var a:=animals[i]
        var close:=p.distance_squared_to(N.AT[field])<83.*83.
        if not close:
            a.visible=false
            a.initialized=false
            continue
        var u:=t*.265+i*2.13+day*.083
        var point:=grazing(field,a.k,slots[i],u,open)
        var goal:=V.point(point)
        var turnout:=open and slots[i]>=4
        var feed_heading:=(0. if turnout else PI)+.08*sin(u)
        if field==N.DAIRY:a.heading=feed_heading
        elif not a.initialized:a.heading=1.01+1.38*slots[i]
        a.visible=true
        a.animate(goal,dt,cos(u*1.13)>.036,sin(u)<-.82,false)
        if field==N.DAIRY and a.position.distance_squared_to(goal)<.16:
            a.rotation.y=feed_heading
        a.position.y=V.height(a.position.x,a.position.z)
