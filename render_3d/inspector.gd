extends "res://render_3d/regional_gardens.gd"
## The visit never advances the farm clock. The same camera flies with the
## harness, comes to rest at eye level and supplies the survey ray.
const Walker:=preload("res://render_3d/walker.gd")
const FLIGHT:=7.5
const EXPOSURE:=1.30
const FOCUS:Array[int]=[1,2,5,7,8]
const OPTICS:=["","Survey","Hydration","","","Root zone","","Sun & shade","Wildlife"]
enum { FIELD, NOTES, TIME, CAUSE, PLAN, VERDICT, COACH, CHART, EVIDENCE, QUERY }
const TRAIL_LIMIT:=96
const ThreadCard:=preload("res://sim/field_thread.gd")
var thread_card:ThreadCard
var trail:=preload("res://render_3d/field_path.gd").new()
var diagram:=false
var experiment:=false
var track:=PackedVector2Array()
var saved_view:Transform3D
var saved_fov:=68.
var speaking_time:=0.
var screen:=FIELD
var eye:=Camera3D.new()
var pilot:=Walker.new()
var boots_view:=preload("res://render_3d/first_person.gd").new()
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
var independent:=false
var proof:Array[int]=[]
var challenge:=-1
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

func open(which:int,full:bool,easy:bool,follow_up:bool=false,choose_evidence:bool=false)->void:
    independent=choose_evidence and not follow_up
    relaxed=easy or follow_up
    if follow_up:trial=ReturnVisit.new(Lesson.new(which).key)
    position=Vector3(2400.,0.,0.)
    build_site(which,full)
    thread_card=ThreadCard.new(lesson.key)
    trail.animation_id=thread_card.order[0]
    trail.setup(self)
    add_child(eye)
    eye.near=.045
    eye.far=177.
    eye.make_current()
    add_child(pilot)
    pilot.setup(false)
    add_child(boots_view)
    boots_view.setup(pilot.rig)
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
    vegetation.focus(eye.position,1.)
    if left<=0.:
        airborne=false
        track.append(feet)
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

func optic_title(n:int)->String:
    if n==7 and lesson.key=="gust":return "Wind & shelter"
    return str(OPTICS[n])

func required(i:int)->int:return lesson.lenses[i]
func name_of(i:int)->String:return lesson.names[i]
func clue(i:int)->String:return lesson.notes[i]
func owner_name()->String:return lesson.owner
func done(i:int)->bool:return (found&(1<<i))!=0
func total()->int:
    var n:=0
    for i:int in 4:n+=int(done(i))
    return n
func active(i:int)->bool:return not trial or i==lesson.pair.x or i==lesson.pair.y
func target_count()->int:return 2 if trial else 4
func strong()->bool:return done(lesson.pair.x) and done(lesson.pair.y)
func presentable()->bool:return total()>=2 if independent else strong()
func solved()->bool:
    if independent and (proof.size()!=2 or challenge>=0 or lesson.pair.x not in proof or lesson.pair.y not in proof):return false
    return strong() and diagnosis==lesson.diagnosis and (trial!=null or remedy==lesson.remedy)

func offer(i:int)->void:
    if screen!=EVIDENCE or i<0 or i>=4 or not done(i):return
    if i in proof:proof.erase(i)
    elif proof.size()<2:proof.append(i)

func present()->void:
    if screen!=EVIDENCE or proof.size()!=2:return
    challenge=-1
    for i:int in proof:
        if lesson.question_for(i)!="":
            challenge=i
            break
    change(CAUSE if challenge<0 else QUERY)

func revise()->void:
    if screen!=QUERY:return
    proof.erase(challenge)
    challenge=-1
    change(EVIDENCE)

func locate()->void:
    # Use a small aspect-independent aiming cone around each real
    # specimen. The camera has to see that point past every other bed.
    var origin:=eye.position
    var axis:=-eye.basis.z
    var best:=INF
    var host:=owl_point-origin
    contact=host.length()<3.4 and host.normalized().dot(axis)>.82 and clear_line(origin,owl_point)
    distant=-1
    focus=-1
    var far_best:=INF
    for i:int in sites.size():
        if not active(i):continue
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
    if focus>=0:
        if contact and host.normalized().dot(axis)>.98:focus=-1
        else:contact=false

# The footprint trail and the evidence are deliberately independent.
# The next question depends only on sightings. Scanning out of order
# cannot deadlock a case. Pins and Lint's bearing always take priority.
func next_step()->int:
    for n:int in 3:
        var site:=thread_card.order[n]
        if active(site) and not done(site):return n
    return -1

func guidance()->int:
    if hint>=0:return hint
    if time_over:return TUTOR
    if independent:return -1
    var step:=next_step()
    return thread_card.order[step] if step>=0 else TUTOR

func question()->String:
    var i:=guidance()
    if i==TUTOR:return "What connects the clues? Bring your theory to Lint."
    if i<0:return "Find another clue and choose your own evidence."
    if trial:return "What changed at the two marked sites?"
    if independent or done(i):return "Follow your pin to "+name_of(i)+"."
    return thread_card.questions[thread_card.order.find(i)]

func can_model()->bool:
    return not trial and strong() and (not independent or course_solved)

var course_solved:=false

func trace_tick()->void:
    var ready:=worn and glass>.93 and not airborne and screen==FIELD
    var show:=ready and (not time_over or hint==TUTOR)
    var evidence:=done(trail.animation_id) and (not independent or course_solved)
    var compatible:=optic==1 or optic==required(trail.animation_id)
    if lesson.key=="hoof":evidence=evidence and done(0)
    if lesson.key in ["return","heap"]:evidence=evidence and done(1)
    if lesson.key=="turn":evidence=evidence and (done(0) or done(1))
    # A return can only show a process that is still present. The
    # repaired waterway is visible here, other trials use fresh readings.
    trail.update(self,feet,guidance(),elapsed,show,ready and evidence and compatible and (not trial or lesson.key=="turn"))

func scan(dt:float)->bool:
    if time_over or not held or focus<0 or done(focus) or (optic!=1 and required(focus)!=optic):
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
    if hint==focus or hint==TUTOR:hint=-1
    if hint==-1 and independent and total()==4:hint=TUTOR
    flash=4.55
    stop_scan()
    return true

const INTERVIEW:=[CAUSE,PLAN,VERDICT,COACH,EVIDENCE,QUERY]
func talking()->bool:return screen in INTERVIEW

func change(to:int)->void:
    stop_scan()
    diagram=false
    if to!=FIELD:
        boots_view.hide()
        trail.tracks.hide()
        trail.traces.hide()
    if talking() and to not in INTERVIEW:
        eye.transform=saved_view
        eye.fov=saved_fov
        resident.rotation.x=0.
        resident.rotation.z=0.
        resident.position.y=1.075
        speaking_time=0.
    screen=to
    speed=Vector2.ZERO

func notes()->void:
    if screen==FIELD:change(NOTES)
    elif screen in [NOTES,CHART]:change(FIELD)

func map_toggle()->void:
    if airborne:return
    if screen in [FIELD,NOTES]:change(CHART)
    elif screen==CHART:change(FIELD)

func find_owl()->void:
    if airborne:return
    if contact and screen!=TIME:
        begin_report()
        return
    hint=TUTOR
    change(FIELD)

func missing()->int:
    if independent:
        for i:int in 4:
            if not done(i):return i
    return lesson.pair.y if done(lesson.pair.x) else lesson.pair.x

func begin_report()->void:
    # Walking up is part of the lesson. The shortcut is only a bearing
    # until the player can actually see Lint from conversational distance.
    if airborne or not contact or talking():return
    saved_view=eye.transform
    saved_fov=eye.fov
    var approach:=Vector3(eye.position.x-owl_point.x,0,eye.position.z-owl_point.z)
    var d:=clampf(approach.length(),1.32,2.32)
    var facing:=approach.normalized()
    eye.position=owl_point+facing*d+Vector3.UP*.065
    # A close wall behind the visitor must never obscure the owl.
    if not clear_line(eye.position,owl_point):
        eye.position=saved_view.origin
        d=approach.length()
    eye.fov=clampf(rad_to_deg(2.*atan(1./maxf(.4,d))),46.,95.)
    eye.look_at(global_position+owl_point)
    eye.rotate_y(-atan(.46*eye.get_viewport().get_visible_rect().size.aspect()*tan(deg_to_rad(eye.fov*.5))))
    diagnosis=-1
    remedy=-1
    proof.clear()
    challenge=-1
    if not presentable():change(COACH)
    else:change(EVIDENCE if independent else CAUSE)

func tutor_tick(dt:float)->void:
    speaking_time+=dt
    eyelids.visible=fposmod(speaking_time+1.,3.79)<.118
    resident.rotation.x=.07*sin(speaking_time*4.5)+.06
    resident.rotation.z=.064*sin(speaking_time*1.7)
    resident.position.y=1.075+.012*cos(speaking_time*3.)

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
    var prior:=feet
    feet=walk_step(feet,speed*dt)
    if glass>.05:boots_view.hide()
    else:boots_view.pose(Vector3(feet.x,0.,feet.y),yaw,pitch,(feet-prior)/maxf(dt,.00001),dt)
    # Sample by actual displacement. Waiting for a hint or leaving the
    # book open does not fill this short, per-visit tail of pencilled steps.
    if track.is_empty() or track[-1].distance_squared_to(feet)>.49:
        if track.size()>=TRAIL_LIMIT:track.remove_at(0)
        track.append(feet)
    gait+=speed.length()*dt*2.85
    eye.position=Vector3(feet.x,1.61+sin(gait)*minf(.026,speed.length()*.007),feet.y)
    eye.rotation=Vector3(pitch,yaw,0.)
    eye.fov=rad_to_deg(2.*atan(tan(deg_to_rad(34.))/lerpf(1.,magnify,glass)))
    vegetation.focus(eye.position,lerpf(1.,magnify,glass))
    locate()
    var result:=scan(dt)
    trace_tick()
    if not relaxed and not time_over:
        remaining=maxf(0.,remaining-dt)
        if remaining==0.:
            time_over=true
            change(TIME)
    return result
