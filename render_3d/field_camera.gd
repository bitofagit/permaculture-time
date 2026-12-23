class_name FieldCamera
extends Camera3D
const V:=preload("res://sim/valley.gd")
const Walk:=preload("res://sim/walk.gd")
const Grove:=preload("res://render_3d/orchard.gd")
var yaw:=0.
var pitch:=-.33
var first:=false
var goggles:=false
var lift:=0.
var view:=0.
var focus:=Vector2()
var altitude:=37.
var aim:=Vector2()
var stride:=0.
var lateral:=1.72
var follow_distance:=4.8
var movement:=Vector2.ZERO
var distance:=4.8

func _ready() -> void:
    far=560
    near=.065
    fov=61.

func forward() -> Vector2:
    return Vector2(-sin(yaw),-cos(yaw))

func turn(d:Vector2) -> void:
    yaw=wrapf(yaw-d.x*.0038,-PI,PI)
    if !goggles:pitch=clampf(pitch-d.y*.0031,-1.06,.68 if first else .285)

func toggle(p:Vector2) -> void:
    goggles=!goggles
    if goggles:
        focus=(p+forward()*9.).clamp(Vector2(-34,-34),Vector2(34,34))

func ground_walk(walk:Walk,grove:Grove,dt:float) -> void:
    var override:=Input.is_key_pressed(KEY_SHIFT)
    var d:=movement.rotated(-yaw)
    if goggles:
        walk.pace=Vector2.ZERO
        focus=(focus+d*(20. if override else 11.)*dt).clamp(Vector2(-36,-36),Vector2(36,36))
        return
    var start:=walk.player
    var slow:=1.-clampf(walk.volume_at(start)*1.5,0.,.56)
    var vel:=d*(6.2 if override else 3.42)*slow
    walk.pace=walk.pace.move_toward(vel,dt*17.)
    for tick:int in 2:
        for axis:int in 2:
            var q:=walk.player
            q[axis]+=walk.pace[axis]*dt*.5
            if grove.clear_position(q):walk.player=q
            else:walk.pace[axis]=0.
    stride+=walk.player.distance_to(start)*3.5

func refresh(walk:Walk,grove:Grove,dt:float) -> void:
    lift=move_toward(lift,1. if goggles else 0.,dt*1.17)
    view=smoothstep(0.,1.,lift)
    var p:=walk.player
    var front:=forward()
    var near_pos:=V.point(p,1.69)
    var fall:=sin(pitch)
    var angle:=yaw
    var reach:=3.8 if first else 4.3
    if not first:
        var right:=front.orthogonal()*-1.
        var shoulder:=1.72*clampf(follow_distance*.22,0.,1.)
        var centre:=V.point(p,1.26)
        var offset:=Vector3(front.x*cos(pitch),fall,front.y*cos(pitch))
        var side:=Vector3(right.x,0,right.y)
        var goal:=centre-offset*follow_distance+side*shoulder
        var ratio:=1.
        for i:int in range(1,17):
            var t:=i/16.
            var probe:=centre.lerp(goal,t)
            if grove.obstructed(probe):
                ratio=maxf(.09,t-.08)
                break
        distance=minf(ratio*follow_distance,move_toward(distance,follow_distance,6.*dt))
        lateral=shoulder*distance/follow_distance
        near_pos=centre-offset*distance+side*lateral
        near_pos.y=maxf(near_pos.y,V.height(near_pos.x,near_pos.z)+.42)
        angle+=atan2(lateral,reach+cos(pitch)*distance)
    else:
        near_pos.y+=sin(stride)*.022+maxf(0.,walk.volume_at(p)-.90)*.32
    var far_pos:=V.point(focus-front*(altitude*.31),0.)
    far_pos.y=V.height(focus.x,focus.y)+altitude
    position=near_pos.lerp(far_pos,view)
    rotation=Vector3(lerpf(pitch,-1.27,view),lerp_angle(angle,yaw,view),0.)
    fov=lerpf(61. if not first else 71.,54.,view)+sin(view*PI)*8.
    aim=focus if goggles else (p+front*reach).clamp(Vector2(-37,-37),Vector2(37,37))
