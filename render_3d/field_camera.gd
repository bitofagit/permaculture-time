class_name FieldCamera
extends Camera3D
const V:=preload("res://sim/valley.gd")
const Walk:=preload("res://sim/walk.gd")
const Grove:=preload("res://render_3d/orchard.gd")
enum Kind { WALK, LENS, PLAN, BIRD }
var kind:=Kind.WALK
var yaw:=0.
var pitch:=-.33
var first:=false
var follow_distance:=4.8
var distance:=4.8
var movement:=Vector2.ZERO
var stride:=0.
var aim:=Vector2()
var focus:=Vector2()
var lens:=0.
var mag:=1.
enum Optic { DISTANCE, CLOSE, WATER, SOIL, CONTOURS }
const OPTICS:Array[String]=["Distance","Close","Water","Root zone","Contours"]
var optic:=Optic.DISTANCE
var macro:bool:
    get:return optic==Optic.CLOSE
var free_pointer:=false
var glancing:=false
var look_offset:=0.
var look_gain:=1.
var view:=0.
var altitude:=35.
var angle:=1.21
var lift:=0.
var thought:=0.
var pose:=0
var up:=0.
var vertical:=0.
var climbing:=false
var clamber:=0.
var tree:=Vector2()
var ground:=Vector2()
var hidden:=false
var indoors:=false
var scan_delay:=0.
var specimen:=""
var angle_home:=0.
var facing:=0.
var sample_hit:=false
var sampled_at:=Vector2(99,99)
var shown_high:=false

func _ready() -> void:
    far=620
    near=.038
    fov=61.

func overhead() -> bool:return kind>=Kind.PLAN
func forward() -> Vector2:return Vector2(-sin(yaw),-cos(yaw))
func right() -> Vector2:return -forward().orthogonal()

func end_glance() -> void:
    glancing=false
    look_offset=0.

func reach(w:Walk) -> float:
    if w.held==4:return 1.38
    return 2.15 if w.held else 3.5

func target(w:Walk) -> Vector2:
    return (w.player+forward()*reach(w)).clamp(Vector2(-37,-37),Vector2(37,37))

func change(next:int,w:Walk) -> void:
    end_glance()
    free_pointer=false
    if next>=Kind.PLAN and not overhead():
        focus=(w.player+forward()*6.).clamp(Vector2(-36,-36),Vector2(36,36))
        pose=(pose+1)%3
    if next==Kind.LENS:
        mag=1.
        optic=Optic.DISTANCE
        sample_hit=false
    if kind==Kind.LENS and next==Kind.WALK:pitch=clampf(pitch,-.75,.16)
    kind=next as Kind

func choose_optic(index:int) -> void:
    if index==optic:return
    if index==Optic.CLOSE:
        pitch=-.99
        mag=2.
    elif macro:
        pitch=-.32
        mag=1.
    optic=index as Optic

func overlay() -> int:
    if kind==Kind.LENS:
        match optic:
            Optic.WATER:return 1
            Optic.SOIL:return 2
            Optic.CONTOURS:return 0
    return -1

func zoom(by:float) -> void:
    if overhead():altitude=clampf(altitude*pow(1.13,by),5.5,104.)
    elif kind==Kind.LENS:mag=clampf(mag*pow(1.32,-by),1.,12.)
    else:follow_distance=clampf(follow_distance+by*.46,3.,7.)

func drag(delta:Vector2,rotate:bool,tilting:bool) -> void:
    if overhead():
        if tilting:
            angle=clampf(angle+delta.y*.005,.38,1.557)
            yaw=wrapf(yaw-delta.x*.005,-PI,PI)
        elif rotate:yaw=wrapf(yaw-delta.x*.005,-PI,PI)
        else:
            var units:=altitude/get_viewport().get_visible_rect().size.y
            focus+=(forward()*delta.y/sin(angle)-right()*delta.x)*units
            focus=focus.clamp(Vector2(-38,-38),Vector2(38,38))
        return
    if not rotate:delta*=look_gain
    var damping:=maxf(1.,mag*.71) if kind==Kind.LENS else 1.
    if glancing:look_offset=wrapf(look_offset-delta.x*.0038,-PI,PI)
    else:yaw=wrapf(yaw-delta.x*.0038/damping,-PI,PI)
    var top:=1.49 if kind==Kind.LENS else (.92 if first or indoors else .26)
    pitch=clampf(pitch-delta.y*.0031/damping,-1.51 if kind==Kind.LENS or first or indoors else -1.,top)

func near_tree(w:Walk,g:Grove) -> Vector2:
    var best:=Vector2.INF
    for t:Vector3 in g.solids:
        var q:=Vector2(t.x,t.y)
        if w.player.distance_to(q)<2.12:best=q
    return best

func jump(w:Walk,g:Grove) -> void:
    if overhead() or up>.03:return
    if climbing:
        climbing=false
        pitch=-.35
        return
    var q:=near_tree(w,g)
    if q.is_finite() and clamber==0.:
        climbing=true
        tree=q
        ground=w.player
        pitch=-.46
    elif clamber==0.:
        vertical=5.65

func step(w:Walk,g:Grove,dt:float) -> void:
    var sprint:=Input.is_key_pressed(KEY_SHIFT)
    var d:=movement.rotated(-yaw)
    if overhead():
        w.pace=Vector2.ZERO
        focus=(focus+d*clampf(altitude*.39,4.,32.)*dt).clamp(Vector2(-38,-38),Vector2(38,38))
        return
    if climbing or clamber>0.:
        clamber=move_toward(clamber,1. if climbing else 0.,dt*.64)
        w.pace=Vector2.ZERO
        w.player=ground.lerp(tree,.59*smoothstep(0.,1.,clamber))
        if clamber>=1. and not shown_high:
            shown_high=true
            w.observer=2
        return
    vertical-=dt*14.
    up=maxf(0.,up+vertical*dt)
    if up==0.:vertical=0.
    var start:=w.player
    var slow:=1.-clampf(w.volume_at(start)*1.5,0.,.56)
    var pace:=6.2 if sprint else 3.42
    if kind==Kind.LENS:pace=3.42 if sprint else 1.45
    var vel:=d*pace*slow
    w.pace=w.pace.move_toward(vel,dt*18.)
    for k:int in 3:
        for axis:int in 2:
            var q:=w.player
            q[axis]+=w.pace[axis]*dt/3.
            if g.clear_position(q):w.player=q
            else:w.pace[axis]=0.
    stride+=w.player.distance_to(start)*3.5

func eye_height() -> float:
    return up+clamber*6.93

func refresh(w:Walk,g:Grove,dt:float) -> void:
    var p:=w.player
    if not glancing:look_offset=move_toward(look_offset,0.,dt*8.)
    var view_yaw:=yaw+look_offset
    var front:=Vector2(-sin(view_yaw),-cos(view_yaw))
    var watch:=overhead()
    lens=move_toward(lens,1. if kind==Kind.LENS else 0.,dt*1.92)
    lift=move_toward(lift,1. if watch else 0.,dt*.72)
    view=smoothstep(.35,1.,lift)
    thought=smoothstep(.0,.21,lift)*(1.-smoothstep(.33,.61,lift))
    indoors=V.inside(p) or V.shed(p) or V.at_rack(p)
    var close:=1. if first or indoors or clamber>.0 else smoothstep(.0,1.,lens)
    close*=1.-smoothstep(0.,.19,lift)
    var tilt:=lerpf(pitch,-.28,smoothstep(0.,.31,lift))
    if macro and kind==Kind.LENS:tilt=pitch
    var base:=V.point(p,eye_height()+w.water.offset(p))
    var eye:=base+Vector3.UP*(1.66+sin(stride)*.017)
    var behind:=Vector3(front.x*cos(pitch),sin(pitch),front.y*cos(pitch))
    var side:=Vector3(cos(view_yaw),0,-sin(view_yaw))
    var third:=base+Vector3.UP*1.26
    var lateral:=1.65
    var desired:=third-behind*follow_distance+side*lateral
    var ratio:=1.
    if close<.99 and view<.99 and not indoors:
        for i:int in range(1,17):
            if g.obstructed(third.lerp(desired,i/16.)):
                ratio=maxf(.09,i/16.-.08)
                break
    distance=minf(ratio*follow_distance,move_toward(distance,follow_distance,dt*7.))
    var extra:=atan2(lateral*distance/follow_distance,reach(w)+cos(pitch)*distance)
    var near_pos:=third.lerp(desired,distance/follow_distance).lerp(eye,close)
    near_pos.y=maxf(near_pos.y,V.height(near_pos.x,near_pos.z)+.39)
    hidden=(close>.82 or distance<1.1) and view<.12
    var high:=V.point(focus)+Vector3(-front.x*cos(angle),sin(angle),-front.y*cos(angle))*altitude
    high.y=maxf(high.y,V.height(high.x,high.z)+1.9)
    position=near_pos.lerp(high,view)
    rotation=Vector3(lerpf(tilt,-angle,view),view_yaw+extra*(1.-close)*(1.-view),0.)
    fov=lerpf(lerpf(61.,70.,close),rad_to_deg(2.*atan(.63/mag)),smoothstep(.15,1.,lens))
    fov=lerpf(fov,54.,view)
    aim=focus if watch else target(w)
    if kind==Kind.LENS:
        var hit:=pick(get_viewport().get_visible_rect().size*.5,w)
        sample_hit=hit.is_finite()
        if sample_hit:aim=hit
        specimen=""
        if sample_hit:
            if aim.distance_to(V.MINT)<.61:specimen="Mint"
            if aim.distance_to(V.NETTLE)<.57:specimen="Nettle"

func pick(pixel:Vector2,w:Walk) -> Vector2:
    var eye:=project_ray_origin(pixel)
    var ray:=project_ray_normal(pixel)
    var t:=.04
    for k:int in 230:
        var v:=eye+ray*t
        var p:=Vector2(v.x,v.z)
        var diff:=v.y-V.height(v.x,v.z)-w.water.offset(p)-w.volume_at(p)
        if kind==Kind.LENS:
            for plant:Vector2 in [V.MINT,V.NETTLE]:
                var h:=.51 if plant==V.MINT else .82
                if p.distance_to(plant)<.31 and diff<h and diff>=0.:return plant
        if diff<=.016:
            if absf(p.x)>38. or absf(p.y)>38.:return Vector2.INF
            return p
        t+=clampf(diff*.65,.04,.12 if kind==Kind.LENS and t<3.6 else 2.4)
        if t>190.:break
    return Vector2.INF
