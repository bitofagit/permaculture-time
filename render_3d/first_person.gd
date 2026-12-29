extends Node3D
## The eye ray, gameplay capsule and shoe contact all stay in world space.
## Reuse the walking model's meshes. Looking down rolls the shoulders back
## behind the eye, so the rim of the coat frames the boots. No camera bob
## is added here. The visible head is omitted but the shadow keeps its hat.
const Mount:=preload("res://render_3d/goggle_mount.gd")
var coat:MeshInstance3D
var hat:MeshInstance3D
var arms:Array[MeshInstance3D]=[]
var legs:Array[MeshInstance3D]=[]
var phase:=0.
var step:=Vector2.ZERO
var breath:=0.
var trained:=0.
var tired:=0.

func condition(strength:float,energy:int)->void:
    trained=strength
    tired=1.-smoothstep(6.,49.,float(energy))
    coat.scale=Vector3(1.+.104*trained,1.,1.+.035*trained)
    for leg:MeshInstance3D in legs:leg.scale=Vector3(1.+.09*trained,1.,1.+.10*trained)

func borrow(rig:Node3D,id:String)->MeshInstance3D:
    var original:=rig.find_child(id,true,false) as MeshInstance3D
    var m:=MeshInstance3D.new()
    m.mesh=original.mesh
    m.name=id
    m.transform=original.transform
    m.material_override=original.material_override
    add_child(m)
    return m

func setup(rig:Node3D)->void:
    hide()
    coat=borrow(rig,"Coat")
    hat=borrow(rig,"Head")
    hat.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
    for i:int in 2:
        arms.append(borrow(rig,"Arm"+str(i)))
        legs.append(borrow(rig,"Leg"+str(i)))

func pose(at:Vector3,facing:float,pitch:float,velocity:Vector2,dt:float,tool:int=0,air:bool=false,reach:float=0.)->void:
    if not visible:step=Vector2.ZERO
    visible=true
    position=at
    rotation.y=facing
    var local:=velocity.rotated(facing)
    var pace:=local.length()
    step=step.lerp(local.limit_length(2.4)/2.4,1.-exp(-dt*14.))
    var travel:=step.length()
    var bow:=smoothstep(.56,1.47,-pitch)
    phase=fposmod(phase+dt*minf(13.,pace*3.35),TAU)
    breath=fposmod(breath+dt*2.55,TAU)
    if has_meta("field_glasses"):
        var glasses:Mount=get_meta("field_glasses")
        glasses.stride(phase,travel)
    var beat:=sin(phase)
    var sway:=.014*travel*cos(phase)
    var up:=.009+.031*absf(beat)*travel
    # Shift backwards within the footprint rather than pushing the camera
    # through walls or changing which seedbed the player is pointing at.
    var hips:=.13+.18*bow
    coat.position=Vector3(sway,up+(.005+tired*.013)*sin(breath),hips+.031*bow)
    coat.rotation=Vector3(.045*bow,-.051*beat*step.y,-.036*step.x)
    hat.position=Vector3(sway,1.29+up,hips-.048)
    hat.rotation.x=pitch*.46
    for i:int in 2:
        var side:=-1. if i==0 else 1.
        var swing:=beat*side
        var leg:=legs[i]
        leg.position=Vector3(.121*side+sway,.665+up,hips-.062*bow)
        leg.rotation=Vector3(-.44*step.y*swing,.075*-side,.11*step.x*swing)
        if air:leg.rotation.x=.17+.19*side
        var arm:=arms[i]
        arm.scale=Vector3(1.+.235*trained,1.,1.+.19*trained)
        arm.position=Vector3((.26+.021*trained)*side+sway,1.156+up,hips-.034)
        arm.rotation=Vector3(.21+.3*step.y*swing+.019*sin(breath+side),0.,.089*side)
        if air:arm.rotation.x=.52+.12*side
        if tool==4 or (tool>0 and i==1):arm.rotation.x=1.04 if tool==4 else .77+reach*.67
        if reach>.0 and not tool:arm.rotation.x+=.68*reach

# Grip the visible handle even over an uneven surface. The tool stays
# authoritative for the interaction ray. Only the sleeve follows it.
func grip(lever:Node3D,tool:int,handles:Array[Vector3]=[])->void:
    for i:int in 2:
        if i==0 and tool!=4 and handles.is_empty():continue
        var side:=1. if i else -1.
        var hold:=Vector3(side*.255,1.5,0.) if tool==4 else Vector3.ZERO
        if tool==5:hold=Vector3(.11,.21,0.)
        if not handles.is_empty():hold=handles[i]
        var target:=to_local(lever.to_global(hold))
        var arm:=arms[i]
        var offset:=target-arm.position
        arm.position+=offset-offset.limit_length(.59)
        offset=target-arm.position
        var scale_y:=clampf(sqrt(maxf(.01,offset.length_squared()-.018))/.407,.6,1.42)
        var cuff:=Vector3(side*.06,-.407*scale_y,-.12)
        var turn:=Quaternion(cuff.normalized(),offset.normalized())
        arm.basis=Basis(turn)*Basis.from_scale(Vector3(1.+.235*trained,scale_y,1.+.19*trained))
