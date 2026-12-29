extends Node3D
## A pair of local journeys. Like the 6, these move in real seconds.
## Never write the cars into the garden grid or the player's parking slots.
const J:=preload("res://render_3d/joinery.gd")
const V:=preload("res://sim/valley.gd")
const Bus:=preload("res://render_3d/moor_bus.gd")
const W:=preload("res://sim/walk.gd")

class Driver:
    var road:=Curve2D.new()
    var body:=Node3D.new()
    var wheels:Array[MeshInstance3D]=[]
    var lights:=MeshInstance3D.new()
    var along:=0.
    var speed:=0.
    var limit:=0.
    var offset:=Vector2.ZERO
    var push:=Vector2.ZERO
    var pause:=0.
    var rock:=0.
    var centre:=Vector2.ZERO
    var forward:=Vector2.UP

    func at(m:float)->Vector2:
        return road.sample_baked(fposmod(m,road.get_baked_length()),true)

    func direction(m:float)->Vector2:
        return at(m-.43).direction_to(at(m+.43))

    func pose(dt:float)->void:
        centre=at(along)+offset
        forward=direction(along)
        var side:=forward.orthogonal()
        var tilt:=atan((V.point(centre+forward).y-V.point(centre-forward).y)*.5)
        var bank:=atan((V.point(centre-side*.7).y-V.point(centre+side*.7).y)/1.4)
        body.position=V.point(centre)
        body.rotation=Vector3(tilt+.035*rock,atan2(-forward.x,-forward.y),bank+.059*rock)
        for wheel:MeshInstance3D in wheels:wheel.rotation.x-=dt*speed/.34

    func run(dt:float,w:W,rider:int,people:Array[Vector2])->void:
        var goal:=limit
        # Look round the bend before reaching it. Use the same points
        # to leave the farmer room to cross, even at a blind corner.
        for j:int in range(0,13,2):
            var q:=at(along+j)
            if j>0 and forward.dot(direction(along+j))<.89:
                goal=minf(goal,sqrt(5.+8.*maxf(0.,j-3.)))
            if w.player.distance_squared_to(centre)<256. and q.distance_squared_to(w.player)<(3.1 if rider>=2 else 2.05)**2:
                goal=minf(goal,sqrt(10.*maxf(0.,j-4.)))
            for person:Vector2 in people:
                if q.distance_squared_to(person)<1.35*1.35:
                    goal=minf(goal,sqrt(10.*maxf(0.,j-3.)))
            for i:int in w.ings.parks.size():
                if i!=rider and q.distance_squared_to(w.ings.parks[i])<4.84:
                    goal=minf(goal,sqrt(10.*maxf(0.,j-4.)))
        pause=maxf(0.,pause-dt)
        if pause>0.:goal=0.
        lights.visible=goal<speed-.1 or goal==0.
        speed=move_toward(speed,goal,dt*(8. if goal<speed else 2.75))
        var travel:=speed*dt
        # A last few centimetres of clearance stop a sudden step into
        # the road from letting the bonnet pass through a pedestrian.
        var step:=at(along+travel)+offset
        if step.distance_squared_to(w.player)<centre.distance_squared_to(w.player):
            var delta:=w.player-step
            if absf(delta.dot(forward))<2.42 and absf(delta.cross(forward))<1.47:
                travel=0.
                speed=0.
        along=fposmod(along+travel,road.get_baked_length())
        # A damped spring pulls a bumped car back into lane. Cap its
        # excursion so a combine cannot punt it up onto the pavement.
        push=(push-offset*dt*22.)*exp(-dt*6.)
        offset=(offset+push*dt).limit_length(.93)
        rock=move_toward(rock,0.,dt*3.4)
        pose(dt)

var drivers:Array[Driver]=[]
var bus:Bus
var recoil:=Vector2.ZERO
var thump:=0.

func build(coach:Bus)->void:
    bus=coach
    # Out to the links and back, turning in the two wide verges.
    var pickup:=Driver.new()
    var lane:=pickup.road
    lane.bake_interval=.22
    for x:int in range(16,97,2):
        lane.add_point(Vector2(x,V.Reach.east_lane(x)-1.1))
    for i:int in range(1,19):
        var a:=PI*i/18.
        lane.add_point(Vector2(96.+2.42*sin(a),V.Reach.east_lane(96.)-1.1*cos(a)))
    for x:int in range(94,15,-2):
        lane.add_point(Vector2(x,V.Reach.east_lane(x)+1.1))
    for i:int in range(1,19):
        var a:=PI*i/18.
        lane.add_point(Vector2(16.-2.42*sin(a),V.Reach.east_lane(16.)+1.1*cos(a)))
    pickup.along=lane.get_baked_length()-43.
    pickup.limit=8.4
    drivers.append(pickup)
    # Post round. Round off street corners with short quadratic bends,
    # leaving the lay-by to the bus and the mill jump to the player.
    var post:=Driver.new()
    var corners:=PackedVector2Array(V.Reach.Vale.Streets.POST)
    for i:int in corners.size():
        var q:=corners[i]
        var a:=q.move_toward(corners[i-1],5.)
        var b:=q.move_toward(corners[(i+1)%corners.size()],5.)
        for j:int in 13:
            var t:=j/12.
            post.road.add_point(a.lerp(q,t).lerp(q.lerp(b,t),t))
    post.road.add_point(post.road.get_point_position(0))
    post.limit=6.8
    post.along=12.
    drivers.append(post)
    for driver:Driver in drivers:
        add_child(driver.body)
        model(driver,driver==post)
        driver.pose(0.)

func run(dt:float,w:W,id:int,people:Array[Vector2]=[])->void:
    var count:=maxi(1,ceili(dt*30.))
    for car:Driver in drivers:
        for j:int in count:car.run(dt/count,w,id,people)
        car.body.visible=car.centre.distance_squared_to(w.player)<210.*210.

# Measure to the closest point on the bumper or door, in the car's
# own axes. Give points already inside a way out via the nearest face.
static func separate(delta:Vector2,f:Vector2,width:float,length:float,r:float)->Vector2:
    var side:=f.orthogonal()
    var a:=delta.dot(side)
    var b:=delta.dot(f)
    var gap:=delta-side*clampf(a,-width,width)-f*clampf(b,-length,length)
    var d:=gap.length()
    if d>=r:return Vector2.ZERO
    if d>.0001:return gap*((r-d)/d)
    if width-absf(a)<length-absf(b):
        return side*(1. if a>=0. else -1.)*(r+width-absf(a))
    return f*(1. if b>=0. else -1.)*(r+length-absf(b))

func contact(p:Vector2,v:Vector2,r:float,walk:bool=false)->Vector2:
    if not walk:
        recoil=Vector2.ZERO
        thump=0.
    for i:int in drivers.size()+1:
        var coach:=i==drivers.size()
        var car:Driver=null if coach else drivers[i]
        var centre:=Vector2(bus.coach.position.x,bus.coach.position.z) if coach else car.centre
        if p.distance_squared_to(centre)>36.:continue
        var f:=Vector2.UP.rotated(-bus.coach.rotation.y) if coach else car.forward
        var correction:=separate(p-centre,f,1.16 if coach else .87,3.05 if coach else 1.93,r)
        if correction==Vector2.ZERO:continue
        if walk:return correction
        # Exchange only the closing speed along the contact normal.
        # Tangential momentum survives so a glancing bump feels light.
        var n:=correction.normalized()
        var other:=f*bus.speed if coach else f*car.speed+car.push
        var closing:=maxf(0.,(other-v).dot(n))
        recoil=n*(maxf(0.,-v.dot(n))+minf(3.1,.26*closing))
        thump=minf(1.,closing*.1)
        if coach:bus.speed=0.
        else:
            car.push=(car.push-n*minf(8.,.61*closing)).limit_length(8.)
            car.pause=.78
            car.speed*=.34
            car.rock=thump*signf(n.dot(f.orthogonal())+.001)
        return correction
    return Vector2.ZERO

func clear_at(p:Vector2)->bool:
    return contact(p,Vector2.ZERO,.34,true)==Vector2.ZERO

func model(car:Driver,van:bool)->void:
    car.body.name="Post round" if van else "Market pickup"
    var paint:="B63C31" if van else "446A59"
    var m:=J.new()
    var lamps:=J.new()
    m.box(Vector3(0,.67,0),Vector3(1.68,.69,3.66),paint)
    m.box(Vector3(0,.36,0),Vector3(1.53,.19,3.62),"2B302F")
    m.box(Vector3(0,1.32,-.47),Vector3(1.55,.74,1.38),"34515A")
    m.box(Vector3(0,1.724,-.47),Vector3(1.68,.115,1.53),"E4D7AD")
    m.box(Vector3(0,.76,-1.831),Vector3(.81,.366,.09),"242C2A")
    m.box(Vector3(0,.409,-1.938),Vector3(.47,.124,.02),"F2EEDA")
    m.box(Vector3(0,.655,1.846),Vector3(.49,.137,.05),"EDB947")
    for k:int in 4:m.box(Vector3(0,.633+.082*k,-1.894),Vector3(.77,.024,.025),"878378")
    if van:
        m.box(Vector3(0,1.36,1.),Vector3(1.66,.877,1.66),paint)
        m.box(Vector3(0,1.814,1.),Vector3(1.72,.072,1.66),"E5D8BB")
        m.box(Vector3(0,1.26,1.844),Vector3(.027,.921,.023),"702824")
    else:
        m.box(Vector3(0,1.01,.99),Vector3(1.53,.052,1.44),"342F27")
        m.box(Vector3(0,1.103,1.771),Vector3(1.68,.276,.12),paint)
        for k:int in 4:
            var crate:=Vector3(.68*(k%2-.5),1.22,.63+.62*floorf(k*.5))
            m.box(crate,Vector3(.62,.37,.57),"AE793D")
            for j:int in 4:
                var cabbage:=crate+Vector3(.268*(j%2-.5),.18,.26*(floorf(j*.5)-.5))
                m.cone(cabbage,cabbage+Vector3.UP*.157,.146,.087,"91AF55",8)
    for s:float in [-1.,1.]:
        m.box(Vector3(0,.438,1.86*s),Vector3(1.735,.163,.16),"373837")
        m.rod(Vector3(.612*s,.816,-1.816),Vector3(.612*s,.816,-1.89),.131,"FFEDAD",12)
        m.box(Vector3(.716*s,.76,1.84),Vector3(.127,.333,.052),"81251E")
        lamps.box(Vector3(.716*s,.775,1.875),Vector3(.127,.23,.05),"FF5430")
        for j:int in 2:m.box(Vector3(.746*s,1.34,-1.14+1.336*j),Vector3(.107,.738,.1),paint)
        m.box(Vector3(.916*s,1.32,-1.044),Vector3(.173,.198,.081),"2A3030")
        m.box(Vector3(.853*s,.911,.036),Vector3(.046,.049,.224),"282627")
        m.box(Vector3(.806*s,1.106,1.),Vector3(.084,.278,1.57),paint)
        if van:
            m.box(Vector3(.843*s,1.238,.08),Vector3(.019,.099,3.434),"EBBB5C")
            var badge:=Vector3(.846*s,1.511,.973)
            m.box(badge,Vector3(.02,.323,.53),"FCECC5")
            for j:float in [-1.,1.]:m.beam(badge+Vector3(.015*s,.14,.246*j),badge+Vector3(.015*s,-.04,0),.025,"A03532")
        for z:float in [-1.17,1.17]:
            var tyre:=J.new()
            tyre.rod(Vector3.LEFT*.132,Vector3.RIGHT*.132,.343,"262928",15)
            tyre.rod(Vector3.ZERO,Vector3.RIGHT*.146*s,.199,"C2B595",12)
            for k:int in 5:
                var stud:=Vector3(0,.12,0).rotated(Vector3.RIGHT,TAU*k/5.)
                tyre.rod(stud,stud+Vector3.RIGHT*.156*s,.026,"393A31",6)
            var wheel:=MeshInstance3D.new()
            wheel.mesh=tyre.bake()
            car.body.add_child(wheel)
            wheel.position=Vector3(.777*s,.34,z)
            car.wheels.append(wheel)
    var shell:=MeshInstance3D.new()
    shell.mesh=m.bake()
    car.body.add_child(shell)
    car.lights.mesh=lamps.bake()
    car.body.add_child(car.lights)
