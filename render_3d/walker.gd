class_name FellWalker
extends Node3D
const Models := preload("res://render_3d/orchard.gd")
const V := preload("res://sim/valley.gd")
const Mount:=preload("res://render_3d/goggle_mount.gd")
var rig: Node3D
var legs: Array[Node3D]=[]
var arms: Array[Node3D]=[]
var head:Node3D
var phase:=.0
var gait:=.0
var breath:=.0

func setup(helper:bool) -> void:
    rig=Models.obj("helper" if helper else "farmer")
    add_child(rig)
    head=rig.find_child("Head",true,false) as Node3D
    for i:int in 2:
        legs.append(rig.find_child("Leg"+str(i),true,false) as Node3D)
        arms.append(rig.find_child("Arm"+str(i),true,false) as Node3D)

func move_to(p:Vector2,velocity:Vector2,dt:float) -> void:
    position=V.point(p)
    if stroking:
        rig.position=Vector3.ZERO
        for arm:Node3D in arms:arm.rotation.z=0.
        stroking=false
    rig.rotation.x=0.
    gait=move_toward(gait,minf(velocity.length()/2.4,1.),dt*5.8)
    if velocity.length()>.03:
        rotation.y=lerp_angle(rotation.y,atan2(-velocity.x,-velocity.y),1.-exp(-dt*12.))
    phase+=dt*(5.3+velocity.length()*1.14)
    breath+=dt*2.71
    if rig.has_meta("field_glasses"):
        var glasses:Mount=rig.get_meta("field_glasses")
        glasses.stride(phase,gait)
    rig.position.y=.017+.052*absf(sin(phase))*gait+.009*sin(breath)
    head.rotation.x=.025*sin(breath)+.048*gait
    head.rotation.z=0.
    head.rotation.y=.15*sin(.64*breath)*(1.-gait)
    for i:int in 2:
        var s:=1. if i==0 else -1.
        legs[i].rotation.x=s*sin(phase)*.61*gait
        arms[i].rotation.x=-s*sin(phase)*.48*gait+.07+.035*sin(breath)

# The shoulder and head pivot together. Place the chest at the surface,
# then turn the face back up and reach alternately through each stroke.
var stroking:=false
func swim(line:float,pace:float)->void:
    stroking=true
    var kick:=clampf(pace*.57,0.,1.)
    var beat:=phase*.83
    rig.rotation.x=-.33-.76*kick
    var neck:=rig.basis*Vector3.UP*1.29
    rig.position=Vector3(0.,line-position.y+.041+sin(beat*2.)*.035,0.)-neck
    head.rotation.x=-rig.rotation.x*.81
    for i:int in 2:
        var side:=-1. if i==0 else 1.
        var t:=beat+PI*i
        arms[i].rotation=Vector3(1.15+kick*1.65*cos(t),0.,side*(.92+.55*sin(t)))
        legs[i].rotation.x=.39*sin(t*2.+i*PI)*kick

# Never bake the player's fitness into a wardrobe slot. These are absolute
# scales around the original pivots. Keeping length constant keeps soles
# planted, hand sockets in reach and the head, glasses and hat unchanged.
var shoulder:=0.
var coat:Node3D
var trained:=-1.
## Use the longer-term training amount for body proportions. The second part affects
## the resting pose, where tiredness can change from one shift to the next.
func condition(amount:float,vigour:int,rest_pose:bool)->void:
    if not coat:
        coat=rig.find_child("Coat",true,false) as Node3D
        shoulder=absf(arms[0].position.x)
    if trained!=amount:
        trained=amount
        coat.scale=Vector3(1.+.104*amount,1.,1.+.035*amount)
        for j:int in 2:
            arms[j].position.x=shoulder*(1.+.103*amount)*(-1. if j==0 else 1.)
            arms[j].scale=Vector3(1.+.235*amount,1.,1.+.19*amount)
            legs[j].scale=Vector3(1.+.09*amount,1.,1.+.10*amount)
    if not rest_pose:return
    var tired:=(1.-smoothstep(6.,49.,float(vigour)))*(1.-gait)
    var inhale:=.5+.5*sin(breath*1.26)
    # move_to resets the pose each frame. Fatigue is temporary, unlike build.
    head.rotation.x+=.055*amount-tired*(.20+.12*inhale)
    rig.rotation.x-=tired*(.115+.04*inhale)
    rig.position.y-=tired*(.033+.013*inhale)
    for j:int in 2:
        arms[j].rotation.x+=.14*amount*gait*sin(phase)*(-1. if j==0 else 1.)+.32*tired
        legs[j].rotation.x+=tired*.16
