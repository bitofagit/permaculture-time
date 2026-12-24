extends "res://render_3d/inspection_garden.gd"
## The visit never advances the farm clock. The same camera flies with the
## harness, comes to rest at eye level and supplies the survey ray.
const Walker:=preload("res://render_3d/walker.gd")
const FLIGHT:=7.5
const EXPOSURE:=1.30
const FOCUS:Array[int]=[1,2,5,7,8]
const OPTICS:=["","Survey","Hydration","","","Root zone","","Sun & shade","Wildlife"]
enum { FIELD, NOTES, TIME, CAUSE, PLAN, VERDICT }
var screen:=FIELD
var eye:=Camera3D.new()
var pilot:=Walker.new()
var silk:=Node3D.new()
var silk_mesh:MeshInstance3D
var cords:MeshInstance3D
var feet:=Vector2(0.,10.7)
var speed:=Vector2.ZERO
var yaw:=0.
var pitch:=-.29
var drift:=Vector2.ZERO
var altitude:=0.
var elapsed:=0.
var remaining:=60.
var relaxed:=false
var airborne:=true
var worn:=true
var glass:=0.
var magnify:=1.
var optic:=1
var held:=false
var focus:=-1
var distant:=-1
var filling:=-1
var progress:=0.
var contact:=false
var found:=0
var last:=-1
var flash:=0.
var diagnosis:=-1
var remedy:=-1
var hint:=-1
var gait:=0.
var time_over:=false
var cues:Array[bool]=[false,false,false,false]

func open(which:int,full:bool,easy:bool)->void:
    relaxed=easy
    position=Vector3(2400.,0.,0.)
    build_site(which,full)
    add_child(eye)
    eye.near=.045
    eye.far=177.
    eye.make_current()
    add_child(pilot)
    pilot.setup(false)
    add_child(silk)
    parachute()
    fly(0.,Vector2.ZERO)

func gore(j:int,r:float,edge:float=0.)->Vector3:
    # The skirt droops at the attachment seams. Each raised centre line
    # gives the canopy its scalloped profile even in silhouette.
    var a:=j*TAU/32.
    var radius:=2.84*r
    return Vector3(radius*sin(a),6.65-1.29*r*r-(.137 if j%2==0 else 0.)*r-edge,radius*cos(a))

func parachute()->void:
    var fabric:=J.new()
    var ropes:=J.new()
    var strap:=J.new()
    for side:float in [-1.,1.]:
        strap.beam(Vector3(side*.17,.84,.19),Vector3(side*.23,1.39,.12),.07,"503B2D")
        strap.beam(Vector3(side*.22,1.38,.12),Vector3(side*.36,1.76,-.13),.046,"54402B")
        strap.box(Vector3(side*.36,1.76,-.133),Vector3(.095,.067,.06),"E2B16B")
    strap.box(Vector3(0,1.09,.208),Vector3(.39,.56,.16),"824735")
    strap.box(Vector3(0,1.17,.294),Vector3(.34,.07,.028),"D8943F")
    attach(pilot,strap.bake())
    for j:int in 32:
        var colour:="BA4925" if j%4<2 else "FFF0BA"
        for i:int in 7:
            var r:=.061+i*.939/7.
            var t:=.061+(i+1)*.939/7.
            fabric.tri(gore(j,r),gore(j+1,r),gore(j,t),colour)
            fabric.tri(gore(j+1,r),gore(j+1,t),gore(j,t),colour)
            if j%2==0:fabric.rod(gore(j,r),gore(j,t),.012,"DB983F",4)
        var a:=gore(j,1.)
        var b:=gore(j+1,1.)
        fabric.rod(a,b,.032,"21483E",6)
        fabric.rod(gore(j,.061),gore(j+1,.061),.022,"73372A",5)
        if j%2==0:
            var s:=-1. if j>=16 else 1.
            ropes.rod(Vector3(s*.36,1.76,-.13),a,.009,"EDD39B",4)
    silk_mesh=attach(silk,fabric.bake())
    cords=attach(silk,ropes.bake())

func fly(dt:float,steer:Vector2)->void:
    # The canopy is already open. Horizontal drag damps steering and the
    # last two seconds flare into a soft landing. Keep the approach inside
    # the clear lawn so steering can never put the player into a wall.
    drift=drift.lerp(steer.rotated(-yaw)*2.76,1.-exp(-dt*2.4))
    var left:=maxf(0.,FLIGHT-elapsed)
    feet+=dt*(drift+Vector2(0,-.53))*smoothstep(.02,1.4,left)
    feet=feet.clamp(Vector2(-4.53,4.34),Vector2(4.53,10.83))
    altitude=2.88*(left-1.) if left>2. else .72*left*left
    var anchor:=Vector3(feet.x,altitude,feet.y)
    var weight:=smoothstep(0.,1.4,left)
    var bank:=weight*(sin(elapsed*2.36)*.04-drift.x*.063)
    var landing:=smoothstep(.0,.89,left)
    silk.position=anchor
    silk.rotation=Vector3(.021*cos(elapsed*2.4)*weight,yaw,bank)
    pilot.position=anchor
    pilot.rotation=Vector3(-.11*weight,yaw,bank)
    for i:int in 2:
        var s:=-1. if not i else 1.
        pilot.arms[i].rotation.x=landing*(2.84+s*bank*1.1)
        pilot.arms[i].rotation.z=s*landing*.11
        pilot.legs[i].rotation.x=weight*(.28+s*.145*sin(elapsed*2.91))
    var follow:=smoothstep(0.,1.46,left)
    pilot.visible=left>.37
    silk.visible=left>.38
    var orbit:=Vector3(1.42+1.14*weight,5.08+clampf(-pitch-.29,-.5,.93)*2.1,8.44)
    var chase:=anchor+orbit.rotated(Vector3.UP,yaw)
    var eye_level:=anchor+Vector3.UP*1.61
    eye.position=chase.lerp(eye_level,1.-follow)
    var sight:=Vector3.FORWARD.rotated(Vector3.RIGHT,pitch).rotated(Vector3.UP,yaw)
    var forward:=(anchor+Vector3.UP*2.58-chase).normalized()
    eye.look_at(global_position+eye.position+forward.lerp(sight,1.-follow))
    eye.fov=lerpf(68.,57.,follow)
    if left<=0.:
        airborne=false
        speed=Vector2.ZERO
        glass=0.
        pilot.hide()
        silk.hide()

func turn(input_delta:Vector2)->void:
    if screen!=FIELD:return
    var gain:=.00285/(magnify if worn and not airborne else 1.)
    yaw=wrapf(yaw-input_delta.x*gain,-PI,PI)
    pitch=clampf(pitch-input_delta.y*gain,-1.39,.28 if airborne else 1.28)

func zoom(amount:float)->void:
    if screen==FIELD and worn and not airborne:
        magnify=clampf(magnify*pow(1.197,amount),1.,5.)

func stop_scan()->void:
    held=false
    progress=0.
    filling=-1

func select(n:int)->void:
    if n not in FOCUS or airborne:return
    worn=true
    optic=n
    stop_scan()

func cycle(step:int)->void:
    select(FOCUS[posmod(FOCUS.find(optic)+step,FOCUS.size())])

func toggle()->void:
    if airborne:return
    worn=not worn
    magnify=1.
    stop_scan()

func required(i:int)->int:return LENSES[assignment*4+i]
func name_of(i:int)->String:return str(SITE_NAMES[assignment][i])
func clue(i:int)->String:return str(FOUND[assignment][i])
func owner_name()->String:return str(OWNER[assignment])
func done(i:int)->bool:return (found&(1<<i))!=0
func total()->int:
    var n:=0
    for i:int in 4:n+=int(done(i))
    return n
func strong()->bool:return done(0) and done(3)
func solved()->bool:return strong() and diagnosis==assignment and remedy==assignment+1

func locate()->void:
    # Use a small aspect-independent aiming cone around each real
    # specimen. The camera has to see that point past every other bed.
    var origin:=eye.position
    var axis:=-eye.basis.z
    var best:=INF
    var host:=resident.position+Vector3.UP*1.18-origin
    contact=host.length()<3.4 and host.normalized().dot(axis)>.82 and clear_line(origin,origin+host*.63)
    distant=-1
    focus=-1
    var far_best:=INF
    for i:int in sites.size():
        var ray:=sites[i]-origin
        var d:=ray.length()
        var radius:=.75 if i==0 else (.63 if i==1 else .90)
        var visible:=d<12. and axis.dot(ray)>0. and clear_line(origin,sites[i])
        cues[i]=visible
        if not visible or not worn or glass<.93:continue
        var off_axis:=axis.cross(ray).length()
        if off_axis>radius+d*.041/magnify:continue
        if d>4.8+minf(4.,(magnify-1.)*2.):
            if not done(i) and off_axis/d<far_best:
                distant=i
                far_best=off_axis/d
            continue
        if off_axis/d<best:
            focus=i
            best=off_axis/d
    if focus>=0:contact=false

func scan(dt:float)->bool:
    if not held or focus<0 or done(focus) or (optic!=1 and required(focus)!=optic):
        filling=-1
        progress=0.
        return false
    if filling!=focus:
        filling=focus
        progress=0.
    progress+=dt
    if progress<EXPOSURE:return false
    last=focus
    found|=1<<last
    if hint==focus:hint=-1
    flash=4.55
    stop_scan()
    return true

func change(to:int)->void:
    stop_scan()
    screen=to
    speed=Vector2.ZERO

func notes()->void:
    if screen==FIELD:change(NOTES)
    elif screen==NOTES:change(FIELD)

func begin_report()->void:
    if airborne:return
    diagnosis=-1
    remedy=-1
    change(CAUSE)

func interact(down:bool)->void:
    if not down:
        stop_scan()
        return
    if screen!=FIELD or airborne:return
    if contact:
        begin_report()
        return
    held=true

func tick(dt:float,move:Vector2,run:bool)->bool:
    if screen!=FIELD:return false
    elapsed+=dt
    idle_site(elapsed,feet)
    if airborne:
        fly(dt,move)
        return false
    flash=maxf(0.,flash-dt)
    glass=move_toward(glass,1. if worn else 0.,dt*3.2)
    var stride:=5.45 if run else 3.38
    if held:stride*=.39
    speed=speed.lerp(move.rotated(-yaw)*stride,1.-exp(-dt*18.))
    feet=walk_step(feet,speed*dt)
    gait+=speed.length()*dt*2.85
    eye.position=Vector3(feet.x,1.61+sin(gait)*minf(.026,speed.length()*.007),feet.y)
    eye.rotation=Vector3(pitch,yaw,0.)
    eye.fov=rad_to_deg(2.*atan(tan(deg_to_rad(34.))/lerpf(1.,magnify,glass)))
    locate()
    var result:=scan(dt)
    if not relaxed:
        remaining=maxf(0.,remaining-dt)
        if remaining==0.:
            time_over=true
            change(TIME)
    return result
