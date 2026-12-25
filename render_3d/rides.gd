extends Node3D
## A ride stays in the active parish. Only the camera changes. Speeds use
## metres per real second, independent of the farm's time multiplier.
const Walker:=preload("res://render_3d/walker.gd")
const V:=preload("res://sim/valley.gd")
const R:=V.Reach
const I:=R.Vale
const W:=preload("res://sim/walk.gd")
const E:=preload("res://render_3d/estate_walk.gd")
const G:=preload("res://render_3d/orchard.gd")
const MAXIMUM:Array[float]=[11.6,21.,7.5,11.]
const TURN:Array[float]=[2.48,2.32,.97,1.47]
const MASS:Array[float]=[.41,.75,1.56,1.04]
const BOOM:Array[float]=[6.6,6.1,10.5,7.9]
var fleet:=preload("res://render_3d/fleet.gd").new()
var eye:=Camera3D.new()
var id:=-1
var yaw:=0.
var look:=0.
var pitch:=-.25
var idle:=0.
var wide:=false
var speed:=0.
var height:=0.
var vertical:=0.
var flying:=false
var lean:=0.
var incline:=0.
var working:=false
var flight_origin:=Vector2.ZERO
var off:= -1
var flash:=""
var delay:=0.
var step:= -1
var elapsed:=0.
var ride_out:=false
var last_safe:=Vector2.ZERO
var landed:=0
var warning:=""
var booked:=0

func build()->void:
    name="Mossbeck rides"
    add_child(fleet)
    fleet.build()
    add_child(eye)
    eye.near=.075
    eye.far=680.
    eye.fov=66.

func tell(msg:String)->void:
    flash=msg
    delay=3.1

func nearest(w:W)->int:
    for i:int in 4:
        var limit:=3.8 if i==I.COMBINE else 2.86
        if w.ings.parks[i].distance_to(w.player)<limit:return i
    return -1

func start(w:W,which:int)->void:
    id=which
    working=false
    wide=false
    step=-1
    booked=0
    ride_out=false
    seat(w,w.ings.parks[id],w.ings.headings[id])
    eye.make_current()
    tell(str(["Space to jump a wall   ·   Take a short run-up","Follow the orange flags   ·   Take the boards at speed","Lower the header to cut   ·   One penny per 20 patches","Lower the drill on stubble to sow a living cover"][id]))

func seat(w:W,p:Vector2,heading:float)->void:
    w.player=p
    w.pace=Vector2.ZERO
    yaw=heading
    speed=0.
    flying=false
    height=V.height(p.x,p.y)
    vertical=0.
    look=0.
    pitch=-.25
    lean=0.
    incline=0.
    last_safe=p
    off=-1
    w.ings.parks[id]=p
    w.ings.headings[id]=heading

func recovery(w:W)->void:
    seat(w,I.START[id],0.)
    step=-1
    ride_out=false
    tell("Back at Lower Ings   ·   Your field work is safe")

func key(w:W,keycode:Key)->void:
    match keycode:
        KEY_Q,KEY_ESCAPE,KEY_E,KEY_ENTER:ride_out=true
        KEY_SPACE:
            if flying:return
            if id==I.HORSE:
                flying=true
                vertical=7.28
                flight_origin=w.player
                if speed>=0.:speed=maxf(5.9,speed)
            elif id in [I.COMBINE,I.TRACTOR]:
                working=not working
                tell(("Header cutting" if id==I.COMBINE else "Sowing cover on stubble") if working else "Implement raised")
            else:
                speed=0.
                tell("Handbrake")
        KEY_R:recovery(w)
        KEY_V:wide=not wide

func turn(delta:Vector2)->void:
    look=wrapf(look-.004*delta.x,-PI,PI)
    pitch=clampf(pitch-.003*delta.y,-.86,.13)
    idle=.85

static func water(p:Vector2)->bool:
    var q:=p-R.ORIGIN
    if absf(q.x-R.T.channel(q.y))<2.14 and absf(q.y)>1.56:return true
    if p.x> -296. and p.x<7. and absf(q.y-R.T.arm_z(q.x))<2.84:
        return absf(p.x+161.)>1.6 and absf(p.x+81.)>3.55
    if p.y< -41. and p.y> -262. and absf(p.x-R.bank_x(p.y))<R.width(p.y)-.33:
        return absf(p.y+64.)>1.72
    return false

func access(p:Vector2,estate:E,g:G,h:float)->bool:
    if R.plot(p):
        if not g.open_air(p):return false
        var obstacle:=g.Steps.at(p)
        if obstacle and h<g.Steps.height_at(p,obstacle)-V.height(p.x,p.y):return false
    if R.indoors(p,1.1):return false
    return estate.passable(p,MASS[id],h)

func dismount(w:W,estate:E,g:G)->bool:
    if flying:return false
    var spot:=Vector2.INF
    var offset:=2.13 if id==I.COMBINE else (1.65 if id==I.TRACTOR else 1.43)
    for n:int in 24:
        var p:=w.player+Vector2.RIGHT.rotated(-yaw+n*PI*.25)*(offset+floorf(n/8.)*.58)
        if not water(p) and g.can_walk(p) and not R.indoors(p) and not estate.hold_at(p).is_finite() and (not R.plot(p) or g.clear_position(p)):
            spot=p
            break
    if not spot.is_finite():
        ride_out=false
        tell("No room to get off   ·   Move to a clear verge")
        return false
    w.player=spot
    w.pace=Vector2.ZERO
    id=-1
    speed=0.
    ride_out=false
    return true

func tick(w:W,estate:E,g:G,dt:float,stick:Vector2)->void:
    delay=maxf(0.,delay-dt)
    idle=maxf(0.,idle-dt)
    if idle<=0. and absf(speed)>1.:look=lerp_angle(look,0.,1.-exp(-3.2*dt))
    var pieces:=maxi(1,ceili(dt*100.))
    for j:int in pieces:integrate(w,estate,g,dt/pieces,stick)
    w.ings.parks[id]=w.player
    w.ings.headings[id]=yaw
    fleet.animate(id,speed,flying,working,dt)
    if id==I.QUAD:lap(w,dt)

func integrate(w:W,estate:E,g:G,dt:float,stick:Vector2)->void:
    var max_speed:=MAXIMUM[id]*(.68 if working else 1.)
    if not flying:
        var request:=-stick.y*max_speed*(.45 if stick.y>0. else 1.)
        var power:=13.2 if id<2 else 5.9
        if request*speed<0.:power*=2.4
        speed=move_toward(speed,request,dt*power)
        var steering:=clampf(absf(speed)*.34,0.,1.)
        if id==I.HORSE:steering=maxf(steering,.58)
        yaw=wrapf(yaw-dt*TURN[id]*steering*stick.x*(-1. if speed<0. else 1.),-PI,PI)
        lean=lerpf(lean,-stick.x*steering*.14,dt*7.)
    var dir:=Vector2.UP.rotated(-yaw)
    var p:=w.player+dir*(speed*dt)
    var y:=V.height(p.x,p.y)
    var ramp:=I.ramp(w.player)
    var next:=I.ramp(p)
    if id==I.QUAD and not flying and ramp>=0 and next<0:
        var alignment:=dir.dot(I.DIR[ramp])
        if speed*alignment>7. and (p-I.FEET[ramp]).dot(I.DIR[ramp])>=I.LENGTH[ramp]:
            off=ramp
            flying=true
            vertical=2.75+speed*I.RISE[ramp]/I.LENGTH[ramp]*.78
            flight_origin=w.player
    if flying:
        height+=vertical*dt-7.*dt*dt
        vertical-=14.*dt
        incline=lerpf(incline,clampf(vertical*.038,-.32,.34),dt*7.)
    else:
        if y-height>.46 and next>=0:speed=0.;return
        var ahead:=p+dir*.45
        var angle:=atan2(V.height(ahead.x,ahead.y)-y,.45)
        incline=lerpf(incline,clampf(angle,-.39,.39),dt*9.)
        height=y
    var gap:=height-y
    if not access(p,estate,g,gap):
        if flying:
            seat(w,last_safe,yaw)
            tell("Short of the landing   ·   Give it a longer run")
        else:
            speed=0.
            height=V.height(w.player.x,w.player.y)
        return
    if water(p) and (not flying or gap<.2):
        seat(w,last_safe,yaw)
        step=-1
        tell("Back on the bank   ·   Try the timber bridge")
        return
    w.player=p
    if flying and vertical<0. and height<=y:
        height=y
        flying=false
        vertical=0.
        var span:=p.distance_to(flight_origin)
        if off>=0:
            w.ings.jumps|=1<<off
            tell("%s    ·    %.1f m in the air"%[I.RUNS[off],span])
            landed+=1
            off=-1
        elif id==I.HORSE:tell("Sorrel   ·   %.1f m leap"%span)
    if flying:return
    if next<0 and not water(p+dir*2.):last_safe=p
    if working and speed>.25 and id>=I.COMBINE:
        var paid:=w.ings.work(id,p,dir,w.day())
        if paid>0:
            w.trade.pennies+=paid
            booked+=paid
            tell("Wheat sold    +%d p    ·    %d p this run"%[paid,booked])

func lap(w:W,dt:float)->void:
    if step<0:
        if w.player.distance_to(I.START[1])<5. and speed>1.:
            step=0
            elapsed=0.
        return
    elapsed+=dt
    if w.player.distance_to(I.LOOP[step])>7.:return
    step+=1
    if step==I.LOOP.size():
        step=-1
        var hundredths:=roundi(elapsed*100.)
        if not w.ings.best or hundredths<w.ings.best:w.ings.best=hundredths
        tell("Miller’s Run   %.2f s    ·    best %.2f s"%[elapsed,w.ings.best*.01])

func display(w:W,f:Walker,estate:E)->void:
    for i:int in 4:
        var body:=fleet.mounts[i]
        var p:=w.ings.parks[i]
        body.position=V.point(p)
        body.rotation=Vector3(0,w.ings.headings[i],0)
    if id<0:return
    var model:=fleet.mounts[id]
    model.position.y=height
    model.rotation=Vector3(incline,yaw,lean)
    fleet.seated(f,id,speed,flying)
    var angle:=yaw+look
    var offset:=Vector3(0.,0.,1.).rotated(Vector3.UP,angle)
    var target:=model.position+Vector3.UP*(2.11 if id==I.COMBINE else 1.38)
    var length:=BOOM[id]
    var aim:=pitch
    if wide:
        length*=1.58
        aim=minf(-.46,pitch)
    var back:=offset*cos(aim)-Vector3.UP*sin(aim)
    var ratio:=1.
    for k:int in range(2,17):
        var sample:=target+back*length*k/16.
        var p:=Vector2(sample.x,sample.z)
        var h:=sample.y-V.height(p.x,p.y)
        if h<.3 or not estate.precinct.clear_at(p,.22,h):
            ratio=(k-1)/16.
            break
    eye.position=target+back*length*ratio
    eye.rotation=Vector3(aim,angle,lean*.22)
    eye.fov=66.+minf(10.,absf(speed)*.51)
