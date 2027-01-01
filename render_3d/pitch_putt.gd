extends Node3D
## An informal nine on the actual hill. Time, camera and input are borrowed
## from rides. There is no new vehicle and no change to the farm save.
const V:=preload("res://sim/valley.gd")
const Course:=preload("res://sim/links.gd")
const J:=preload("res://render_3d/joinery.gd")
const Walker:=preload("res://render_3d/walker.gd")
enum Stage { AIM, POWER, SWING, FLIGHT, HOLED }
var playing:=false
var stage:=Stage.AIM
var hole:=0
var strokes:=0
var total:=0
var completed:=0
var lie:=Vector2.ZERO
var pin:=Vector2.ZERO
var heading:=0.
var elapsed:=0.
var power:=0.
var reach:=0.
var range_mark:=0.
var landing:=Vector2.ZERO
var rest:=Vector2.ZERO
var duration:=0.
var putting:=false
var lost:=false
var ball:=MeshInstance3D.new()
var iron:=MeshInstance3D.new()
var guide:=MeshInstance3D.new()

func build()->void:
    var m:=J.new()
    m.cone(Vector3.DOWN*.094,Vector3.ZERO,.04,.114,"FFFFE5",10)
    m.cone(Vector3.ZERO,Vector3.UP*.094,.114,.04,"FFFFE5",10)
    ball.mesh=m.bake()
    add_child(ball)
    m=J.new()
    m.rod(Vector3.ZERO,Vector3.DOWN*.93,.025,"A7B4BB")
    m.box(Vector3(.065,-.94,0.),Vector3(.21,.085,.08),"273537")
    iron.mesh=m.bake()
    add_child(iron)
    m=J.new()
    for j:int in 14:
        var a:=Vector2.from_angle(TAU*j/14.)*.69
        var b:=Vector2.from_angle(TAU*(j+1)/14.)*.69
        m.beam(Vector3(a.x,0,a.y),Vector3(b.x,0,b.y),.071,"FFD560")
    guide.mesh=m.bake()
    add_child(guide)
    hide()

func start(i:int)->void:
    completed=0
    total=0
    playing=true
    show()
    tee_off(i)

func tee_off(i:int)->void:
    hole=i
    strokes=0
    pin=Course.GREENS[i]
    lie=Course.TEES[i]
    aim()

func aim()->void:
    stage=Stage.AIM
    elapsed=0.
    power=0.
    ball.position=V.point(lie,.115)
    var distance:=lie.distance_to(pin)
    heading=lie.direction_to(pin).angle()
    putting=distance<10. and not Course.bunker(lie)
    # One fairway wood, a wedge and a putter. An uphill approach takes
    # more club. Sand steals carry and checks the bounce at the other end.
    var climb:=V.point(pin).y-V.point(lie).y
    reach=clampf(12.5-.65*climb,10.,15.) if putting else clampf((31. if distance<23. else 55.)-climb*.92,25.,60.)
    if Course.bunker(lie):reach*=.65
    range_mark=clampf(distance/reach,0.,1.)
    lost=false

func turn(amount:float)->void:
    if stage in [Stage.AIM,Stage.POWER]:heading+=amount

func strike()->void:
    if stage==Stage.HOLED:
        if completed<Course.ORDER.size():tee_off(Course.ORDER[(Course.ORDER.find(hole)+1)%Course.ORDER.size()])
        return
    if stage==Stage.AIM:
        stage=Stage.POWER
        elapsed=0.
    elif stage==Stage.POWER:
        stage=Stage.SWING
        elapsed=0.
        strokes+=1
        total+=1
        var length:=reach*maxf(power,.035)
        var direction:=Vector2.from_angle(heading)
        landing=lie+direction*length*(1. if putting else .91)
        rest=lie+direction*length
        if Course.bunker(landing):rest=landing
        # Keep the ball out of the pavilion and the farm. Re-play from
        # the previous lie if a shot runs beyond the boundary.
        lost=not (Course.LOWER.has_point(rest) or Course.RIDGE.has_point(rest))
        duration=clampf(.52+sqrt(length)*.31,.64,2.95)

func step(dt:float,stick:float)->void:
    elapsed+=dt
    turn(stick*dt*.91)
    if stage==Stage.POWER:power=1.-absf(fmod(elapsed/1.3,2.)-1.)
    if stage==Stage.SWING and elapsed>=.29:
        stage=Stage.FLIGHT
        elapsed-=.29
    if stage!=Stage.FLIGHT:return
    var u:=minf(1.,elapsed/duration)
    var flight:=minf(1.,u/.81)
    var pos:=lie.lerp(landing,flight)
    var height:=0.
    if putting:
        pos=lie.lerp(rest,u*(2.-u))
    elif u>.81:
        var roll:=(u-.81)/.19
        pos=landing.lerp(rest,roll*(2.-roll))
        height=absf(sin(roll*TAU))*.56*(1.-roll)
    else:
        # Height of a ballistic arc above the straight line to the landing.
        var high:=V.point(lie).lerp(V.point(landing),flight).y+4.905*pow(duration*.81,2.)*flight*(1.-flight)
        height=maxf(0.,high-V.point(pos).y)
    ball.position=V.point(pos,height+.115)
    if u<1.:return
    if lost:
        aim()
        lost=true
    elif rest.distance_to(pin)<.88:
        completed+=1
        ball.position=V.point(pin,.05)
        stage=Stage.HOLED
        elapsed=0.
    else:
        lie=rest
        aim()

func stance()->Vector2:
    return lie+Vector2.from_angle(heading).orthogonal()*.7

func display(camera:Camera3D,farmer:Walker)->void:
    var d:=Vector2.from_angle(heading)
    var forward:=Vector3(d.x,0,d.y)
    var side:=Vector3(d.y,0,-d.x)
    var centre:=V.point(lie)
    var moving:=stage in [Stage.FLIGHT,Stage.HOLED]
    # Hold at the instant of contact, then fly low behind the ball.
    var follow:=smoothstep(.0,.82,elapsed) if stage==Stage.FLIGHT else (1. if stage==Stage.HOLED else 0.)
    var focus:=centre.lerp(ball.position,follow)
    var eye:=focus-forward*(5.4 if putting else 7.1)+side*1.24
    eye.y=maxf(eye.y+3.26+follow*1.75,V.height(eye.x,eye.z)+1.2)
    camera.position=eye
    camera.look_at(focus+forward*2.6+Vector3.UP*.74)
    camera.fov=55.
    guide.visible=stage in [Stage.AIM,Stage.POWER]
    guide.position=V.point(lie+d*reach*(power if stage==Stage.POWER else range_mark),.19)
    farmer.show()
    farmer.position=V.point(stance())
    farmer.rotation.y=atan2(side.x,side.z)
    farmer.rig.rotation.x=-.17
    var swing:=0.
    if stage==Stage.SWING:swing=smoothstep(.0,.18,elapsed)-smoothstep(.18,.29,elapsed)
    if moving:swing= -1.12*smoothstep(0.,.14,elapsed)*(1.-smoothstep(.17,.86,elapsed))
    for arm:Node3D in farmer.arms:
        arm.rotation.x=.96
        arm.rotation.z=.74*swing-signf(arm.position.x)*.34
    # Grip the club in both hands. Its head reaches the ball at contact.
    iron.position=centre+Vector3.UP*1.02+side*.16
    iron.rotation=Vector3(.17,farmer.rotation.y,swing*1.32)

func finish(farmer:Walker)->void:
    playing=false
    hide()
    farmer.rig.rotation.x=0.
    for arm:Node3D in farmer.arms:arm.rotation.z=0.
