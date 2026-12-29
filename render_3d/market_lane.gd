extends Node3D
## A short journey along the real lane. The trip uses wall time, even if the
## field clock is paused. The farmer stays at the hitching point on return.
const V:=preload("res://sim/valley.gd")
const Walk:=preload("res://sim/walk.gd")
const Grove:=preload("res://render_3d/orchard.gd")
const Walker:=preload("res://render_3d/walker.gd")
const Trade:=preload("res://sim/trade.gd")
const TRIP:=4.4
const ROUTE:=15.5
const STRIDE:=2.73

func beat() -> int:
    return floori(2.*ROUTE*elapsed/(STRIDE*TRIP))

var bunting:Node3D
var cloth:=ShaderMaterial.new()
var people:Array[Node3D]=[]
var faces:Array[Node3D]=[]
var waves:Array[Node3D]=[]
var call_in:=preload("res://render_3d/doorstep.gd").new()
var slate:=preload("res://render_3d/door_slate.gd").new()
var rack:=preload("res://render_3d/stock_rack.gd").new()
var loads:Array[Node3D]=[]
var cart:Node3D
var nose:Node3D
var tail:Node3D
var wheels:Array[Node3D]=[]
var legs:Array[Node3D]=[]
var socks:Array[Node3D]=[]
var driver:=Walker.new()
var shot:=Camera3D.new()
var time:=0.
var who:=-1
var elapsed:=0.
var direction:=0

func lettering(parent:Node3D,at:Vector3,title:String,scale_px:float) -> void:
    var label:=Label3D.new()
    label.font=preload("res://art/DMSans.ttf")
    label.font_size=72
    label.pixel_size=scale_px
    label.text=title
    label.modulate=Color("ffe4a3")
    label.outline_size=0
    label.position=at
    label.rotation.y=PI
    parent.add_child(label)

func piece(model:Node3D,id:String) -> Node3D:
    return model.find_child(id,true,false) as Node3D

func setup(g:Grove) -> void:
    for i:int in 2:
        var npc:=g.place("mabel" if i==0 else "kit_smith",V.MABEL if i==0 else V.KIT)
        people.append(npc)
        faces.append(piece(npc,"Face"))
        waves.append(piece(npc,"Sleeve1"))
        var bay:=g.place("produce_barn" if i==0 else "cart_house",V.STORE if i==0 else V.GARAGE)
        # Set the loading sill relative to the doorway on this sloping site.
        bay.position.y=V.height(bay.position.x,bay.position.z-2.4)
        lettering(bay,Vector3(0,3.75,-2.46),"PRODUCE" if i==0 else "GARAGE",.0056)
        if i==0:
            bay.add_child(slate)
            slate.setup()
            bay.add_child(rack)
            rack.setup()
    add_child(call_in)
    call_in.setup(people)
    bunting=g.place("bunting",Vector2(0,V.GATE))
    cloth.shader=preload("res://render_3d/bunting.gdshader")
    var pennants:=piece(bunting,"Pennants") as MeshInstance3D
    pennants.material_override=cloth
    var sign:=g.place("fingerpost",V.POST)
    lettering(sign,Vector3(0,1.953,-.112),"MARKET",.00425)
    cart=Grove.obj("cob_cart")
    add_child(cart)
    nose=piece(cart,"Nose")
    tail=piece(cart,"Tail")
    for i:int in 4:
        legs.append(piece(cart,"Haunch"+str(i)))
        socks.append(piece(cart,"Sock"+str(i)))
    for i:int in 2:
        wheels.append(piece(cart,"Spokes"+str(i)))
        var load_box:=Grove.obj("full_crate")
        cart.add_child(load_box)
        load_box.position=Vector3(-.362,.79+i*.391,0)
        loads.append(load_box)
    cart.add_child(driver)
    driver.setup(false)
    driver.rotation.y=-PI*.5
    driver.position=Vector3(.72,.365,0)
    for i:int in 2:
        driver.legs[i].rotation.x=1.08
        driver.arms[i].rotation.x=1.14
    driver.hide()
    add_child(shot)
    shot.fov=46.
    parked()

## Turn neighbours towards the player and update the shelves. Skip the person
## currently visiting Nell because doorstep.gd is already animating their head and
## hands.
func idle(dt:float,s:Walk) -> void:
    slate.sync(s)
    time+=dt
    for i:int in 2:
        if call_in.former==i:continue
        var npc:=people[i]
        var d:=s.player-(V.MABEL if i==0 else V.KIT)
        var facing:=atan2(-d.x,-d.y) if d.length()<6. else (-2.31 if i==0 else 2.31)
        npc.rotation.y=lerp_angle(npc.rotation.y,facing,1.-exp(-dt*8.) if dt else 1.)
        faces[i].rotation.x=.061*sin(time*2.9+i)
        faces[i].rotation.y=.093*cos(time*1.6+i)
        var wave:=smoothstep(0.,.36,sin(time*1.55+i*2.)) if d.length()<8. and who<0 else 0.
        waves[i].rotation.z=wave*(2.29+.22*sin(10.*time))
        waves[i].rotation.x=.34*wave+.11*sin(time*3.)
    bunting.visible=s.trade.decorated
    if not rack.lamp.visible:rack.update(s.trade.barn)
    var packed:=Trade.total(s.trade.cart)
    for i:int in loads.size():loads[i].visible=packed>i*24
    if direction==0:
        nose.rotation.z=-.13+.12*sin(time*1.7)
        tail.rotation.x=.27*sin(time*2.)

func portrait(person:int) -> void:
    who=person
    var npc:=people[person]
    var face:=npc.position+Vector3.UP*1.41
    if call_in.visit.person==person and call_in.visit.together:
        shot.position=face+Vector3(-.72,.16,-1.18)
    else:shot.position=face+npc.basis*Vector3(-.26,.21,-1.31)
    shot.look_at(face-Vector3.UP*.02)
    shot.make_current()

func parked() -> void:
    direction=0
    elapsed=0.
    driver.hide()
    trot(V.WAGON.x,0.)

func trot(x:float,travelled:float) -> void:
    var side:=-1. if direction<0 else 1.
    var pos:=V.point(Vector2(x,V.lane(x)))
    var ahead:=V.point(Vector2(x+2.3*side,V.lane(x+2.3*side)))
    var slope:=(ahead-pos).normalized()
    cart.position=pos
    var axle:=slope.cross(Vector3.UP).normalized()
    cart.basis=Basis(slope,axle.cross(slope),axle)
    # Arc length = radius * angle. Opposite diagonals strike together.
    var phase:=travelled*TAU/STRIDE
    for wheel:Node3D in wheels:wheel.rotation.z=-travelled/.56
    for i:int in 4:
        var a:=phase+(PI if i in [0,3] else 0.)
        var stride:=.38*sin(a) if direction else 0.
        var hock:=.61*maxf(0.,cos(a)) if direction else 0.
        var leg:=legs[i]
        leg.rotation.z=stride
        socks[i].position=leg.position+leg.basis*Vector3(-.118 if i<2 else .039,-.669,0.)
        socks[i].rotation.z=stride-hock
    nose.rotation.z=.083*sin(phase*2.)
    tail.rotation.x=.32*sin(phase)
    driver.rig.position.y=.047*absf(sin(phase))

func ride(dt:float) -> bool:
    elapsed=minf(TRIP,elapsed+dt)
    var t:=elapsed/TRIP
    var u:=t if direction>0 else 1.-t
    var x:=V.WAGON.x+ROUTE*u
    trot(x,ROUTE*t)
    var target:=cart.position+cart.basis*Vector3(1.23,1.21,0.)
    shot.position=target+Vector3(2.61-3.62*t,1.42+.84*t,-6.31)
    shot.look_at(target)
    return elapsed>=TRIP
