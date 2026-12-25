extends Node3D
## The Methodist hall has lost its pews. The old roof, organ pipes,
## gallery and tall arched lights give away what this room used to be.
const J:=preload("res://render_3d/joinery.gd")
const Actor:=preload("res://render_3d/walker.gd")
const I:=preload("res://sim/ings.gd")
const V:=Actor.V
const Wardrobe:=preload("res://sim/farmers.gd")
const Tailor:=preload("res://render_3d/tailor.gd")
const PAINT:Array[String]=["B74B37","396F73","E3AE49"]
const SEATS:Array[Vector2]=[Vector2(-4,-2.7),Vector2(-5.9,-1.55),Vector2(-.33,-2.7),Vector2(.88,-2.45),Vector2(4.27,-2.65),Vector2(5.83,-1.36),Vector2(1.74,1.43),Vector2(2.57,1.9)]
var guests:Array[Actor]=[]
var dishes:Array[MeshInstance3D]=[]
var tops:Array[MeshInstance3D]=[]
var tags:Array[Label3D]=[]
var lamps:Array[OmniLight3D]=[]
var board:Label3D
var age:=0.
var roof:MeshInstance3D

func make(m:J,at:=Vector3.ZERO)->MeshInstance3D:
    var obj:=MeshInstance3D.new()
    obj.mesh=m.bake()
    obj.position=at
    add_child(obj)
    return obj

func label(at:Vector3,words:String,scale_m:float)->Label3D:
    var n:=Label3D.new()
    add_child(n)
    n.font=preload("res://art/DMSans.ttf")
    n.pixel_size=scale_m
    n.text=words
    n.font_size=41
    n.modulate=Color("FFF1CD")
    n.outline_size=5
    n.position=at
    n.visibility_range_end=61.
    return n

func window(m:J,centre:Vector3,along:Vector3)->void:
    var normal:=along.cross(Vector3.UP)
    var colours:Array[String]=["B5663F","77A4A0","E8BE69","56828B"]
    for j:int in 4:
        var p:=centre+along*((j-1.5)*.35)
        m.prism(p,p+Vector3.UP*(3.75 if j in [1,2] else 3.44),along*.165,normal*.023,colours[j])
    for j:int in 14:
        var a:=PI*j/14.
        var b:=PI*(j+1)/14.
        var p:=centre+Vector3.UP*3.07
        m.beam(p+(along*cos(a)+Vector3.UP*sin(a))*.79,p+(along*cos(b)+Vector3.UP*sin(b))*.79,.17,"DEC699")
    for j:int in 3:
        var base:=centre+along*(j-1)*.77
        m.beam(base,base+Vector3.UP*3.23,.11,"574835")
    for j:int in 5:
        var base:=centre+Vector3.UP*j*.74
        m.beam(base-along*.85,base+along*.85,.074,"51402E")

func build(slab:Callable)->void:
    name="Old Chapel Community Hall"
    position=V.point(I.CHAPEL)
    var m:=J.new()
    var cap:=J.new()
    for j:int in 27:
        m.box(Vector3(0,-.03,-6.5+.5*j),Vector3(15.65,.091,.49),"946A47" if j%3 else "886446")
    m.box(Vector3(0,3.12,-6.48),Vector3(16.,6.3,.52),"AD9377")
    slab.call(I.CHAPEL+Vector2(0,-6.48),Vector2(16,.52),position.y+6.26)
    for s:float in [-1.,1.]:
        m.box(Vector3(s*7.72,3.12,0),Vector3(.55,6.3,13.),"A58868")
        m.box(Vector3(s*4.8,3.12,6.48),Vector3(6.4,6.3,.52),"9F8368")
        slab.call(I.CHAPEL+Vector2(s*7.72,0),Vector2(.55,13.),position.y+6.26)
        slab.call(I.CHAPEL+Vector2(s*4.8,6.48),Vector2(6.4,.52),position.y+6.26)
        m.box(Vector3(s*1.56,1.83,6.42),Vector3(.32,3.67,.91),"DFC99E")
        m.box(Vector3(s*1.91,1.61,6.99),Vector3(.17,3.22,1.65),"245146")
        m.box(Vector3(s*7.64,3.18,6.48),Vector3(.81,6.42,.82),"CBB38B")
        cap.prism(Vector3(0,9.,0),Vector3(8.56*s,6.12,0),Vector3.BACK*7.1,Vector3.UP*.18,"44505B")
        cap.tri(Vector3(0,9.,6.48),Vector3(8.*s,6.19,6.48),Vector3(0,6.19,6.48),"A58868")
        for x:float in [3.26,5.95]:window(m,Vector3(x*s,1.32,6.82),Vector3.RIGHT)
        for z:float in [-4.,0.,4.]:
            window(m,Vector3(s*7.34,1.3,z),Vector3.BACK)
            window(m,Vector3(s*8.11,1.3,z),Vector3.BACK)
            cap.beam(Vector3(0,8.77,z),Vector3(s*7.86,5.92,z),.24,"4B3026")
            cap.beam(Vector3(0,5.99,z),Vector3(s*7.86,5.99,z),.25,"4B3026")
        for i:int in 6:
            var a:=Vector3(s*(3.7+i*.37),.55,-5.68)
            m.rod(a,a+Vector3.UP*(4.4-i*.54),.15,"CFAD75",9)
        m.box(Vector3(s*4.7,.5,-5.6),Vector3(2.51,1.05,1.05),"5D3F32")
        var bulb:=OmniLight3D.new()
        add_child(bulb)
        bulb.position=Vector3(s*3,3.65,.0)
        bulb.light_color=Color("FFE7BD")
        bulb.omni_range=8.9
        bulb.light_energy=1.44
        lamps.append(bulb)
        m.rod(Vector3(s*3,5.99,0),Vector3(s*3,4.1,0),.034,"422C28")
        m.cone(Vector3(s*3,4.,0),Vector3(s*3,4.54,0),.59,.11,"B97B38")
    m.box(Vector3(0,4.93,6.47),Vector3(3.46,2.88,.55),"B59774")
    m.box(Vector3(0,4.67,6.86),Vector3(4.29,1.72,.27),"214D49")
    label(Vector3(0,4.92,7.03),"OLD CHAPEL",.011)
    label(Vector3(0,4.34,7.03),"COMMUNITY CENTRE",.0082)
    m.box(Vector3(0,3.61,-6.07),Vector3(7.02,1.76,.34),"20514C")
    board=label(Vector3(0,3.64,-5.87),"PAN LID SWAP",.016)
    for i:int in 23:
        var x:=.61*(i-11)
        var a:=Vector3(x,4.7+.022*x*x,-3.5)
        m.tri(a-Vector3.RIGHT*.28,a+Vector3.RIGHT*.28,a-Vector3.UP*.49,PAINT[i%3])
    for i:int in 3:
        var loc:=Vector3((i-1)*4.,0.,-1.4)
        slab.call(I.CHAPEL+Vector2(loc.x,loc.z),Vector2(2.93,1.23),position.y+1.03)
        m.box(loc+Vector3.UP*.82,Vector3(2.93,.13,1.23),PAINT[i])
        for s:float in [-1.,1.]:
            m.box(loc+Vector3(1.16*s,.39,0),Vector3(.23,.82,.85),"72563C")
        var r:=I.PANS[i]*.012
        var hub:=loc+Vector3(-.38,.89,0)
        var dish:=J.new()
        dish.rod(hub,hub+Vector3.UP*.31,r,"9DADB0",16)
        dish.rod(hub+Vector3.UP*.312,hub+Vector3.UP*.318,r*.91,"283C42",16)
        dish.beam(hub+Vector3(-r*.75,.26,0),hub+Vector3(-r-.35,.29,0),.075,"353731")
        dishes.append(make(dish))
        tags.append(label(loc+Vector3(0,.61,.645),"",.0062))
        var lid:=J.new()
        lid.cone(Vector3.ZERO,Vector3.UP*.074,.29,.16,"D8DECE",16)
        lid.rod(Vector3.UP*.073,Vector3.UP*.134,.064,"372827",9)
        tops.append(make(lid))
    make(m)
    roof=make(cap)
    for i:int in SEATS.size():
        var a:=Actor.new()
        add_child(a)
        a.setup(i%2==0)
        var child:=i in [3,7]
        a.scale=Vector3.ONE*(.61 if child else (.87 if i in [0,4,5] else 1.))
        guests.append(a)
        dress(a,i)
        if i in [0,2,4]:
            var load:=J.new()
            load.rod(Vector3.ZERO,Vector3.UP*.24,.237,"A4B7BB",14)
            load.cone(Vector3.UP*.24,Vector3.UP*.31,.254,.078,"E8E4CE")
            load.rod(Vector3.UP*.31,Vector3.UP*.36,.05,"483831")
            load.beam(Vector3(.17,.19,0),Vector3(.48,.23,0),.054,"483831")
            var pan:=make(load)
            pan.reparent(a,false)
            pan.position=Vector3(.02,.81,-.48)
            pan.name="Supper"
            pan.hide()

# Clothes are sewn once, never borrowed from a player's saved farmer.
static func dress(a:Actor,i:int)->void:
    var look:=PackedInt32Array(Wardrobe.START)
    look[Wardrobe.STYLE]=[5,1,3,4,6,2,2,1][i]
    look[Wardrobe.HAIR]=[6,5,1,1,6,5,3,2][i]
    look[Wardrobe.SPECS]=[3,0,2,0,1,0,0,0][i]
    look[Wardrobe.BEARD]=[0,1,2,0,3,0,0,0][i]
    look[Wardrobe.HAT]=[5,1,5,4,5,5,12,2][i]
    look[Wardrobe.COAT]=[5,8,4,6,2,9,1,0][i]
    look[Wardrobe.HAT_DYE]=[5,10,6,0,15,4,5,2][i]
    look[Wardrobe.SKIN]=[1,0,6,4,2,3,4,3][i]
    look[Wardrobe.CUT]=[6,8,9,7,8,17,15,2][i]
    look[Wardrobe.PACK]=2
    look[Wardrobe.HAND]=1
    look[Wardrobe.NECK]=1
    look[Wardrobe.SHOE]=[8,3,6,7,8,2,6,1][i]
    var pieces:=Tailor.sew(look)
    pieces.erase("FieldGoggles")
    Tailor.wear(a.rig,pieces)

func update(book:I,p:Vector2,t:float,dt:float)->void:
    var close:=p.distance_to(I.CHAPEL)<40.
    for light:OmniLight3D in lamps:light.visible=close
    if not close:return
    var done:=book.all_fit()
    age=age+dt if done else 0.
    board.text="EVERY POT A LID" if done else "PAN LID SWAP"
    for i:int in 3:
        var n:=book.lids[i]
        var fit:=n==I.PANS[i]
        var item:=tops[i]
        item.visible=n>0 and age<1.2+i*1.28
        var comparing:=smoothstep(.43,.86,sin(t*1.31+2.*i))
        item.scale=Vector3.ONE*maxf(.1,n/24.)
        item.position=Vector3((i-1)*4.+(-.38 if fit else lerpf(.69,-.38,comparing)),1.21 if fit else .94+.49*comparing+.21*sin(comparing*PI),-1.4)
        dishes[i].visible=item.visible or not done
        item.rotation.z=0. if fit else .22*comparing
        tags[i].text=("Fits!   " if fit else "")+str(I.PANS[i])+" cm"
    for i:int in guests.size():
        var actor:=guests[i]
        var at:=SEATS[i]
        var goal:=Vector2(0,4.) if i>=6 else Vector2(4.*(floori(i/2.)-1),-1.4)
        var v:=Vector2.ZERO
        if done:
            # Each pair files down an aisle, then out through the porch.
            var lane:=Vector2(-2. if i<2 else 2.,-2.9)
            if i>=4 and i<6:lane.x=6.45
            var points:Array[Vector2]=[at,lane,Vector2(lane.x,2.7),Vector2(0,4.5),Vector2(0,9.),Vector2(9.-i*2.,15.)]
            if i>=6:points=[at,Vector2(0,4.5),Vector2(0,9.),Vector2(-9.,15.)]
            var d:=maxf(0.,age-.64*i-1.2)*1.48
            for j:int in range(1,points.size()):
                if d<=0.:break
                var step:=at.move_toward(points[j],d)
                d-=at.distance_to(step)
                v=at.direction_to(step)*1.48
                at=step
            actor.visible=d<=0.
        else:actor.show()
        actor.move_to(I.CHAPEL+at,v,dt)
        actor.position-=position
        if actor.has_node("Supper"):
            var supper:=actor.get_node("Supper") as Node3D
            supper.visible=age>1.2+i*.64
            if supper.visible:
                for arm:Node3D in actor.arms:arm.rotation.x=1.02
        if v.is_zero_approx():
            actor.rotation.y=atan2(at.x-goal.x,at.y-goal.y)
            actor.head.rotation.y=.43*sin(t*1.27+i)
            actor.arms[i%2].rotation.x=.65+.52*sin(t*1.31+i)
