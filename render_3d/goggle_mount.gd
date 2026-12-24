extends MeshInstance3D
## One pair per farmer. The coat or the head supplies the pivot. No
## simulation state changes when the physical model hands off to the HUD.
var neck:=false
var rest:=Vector3.ZERO
var swing:=0.
var roll:=0.

func fit(rig:Node3D,frame:Mesh)->void:
    mesh=frame
    neck=frame.get_meta("neck",false)
    rest=frame.get_meta("rest",Vector3.ZERO)
    var anchor:=rig.find_child("Coat" if neck else "Head",true,false) as MeshInstance3D
    if not get_parent():anchor.add_child(self)
    elif get_parent()!=anchor:reparent(anchor,false)
    rig.set_meta("field_glasses",self)
    cast_shadow=anchor.cast_shadow
    stride(0.,0.)
    raise_to_eyes(0.)

func stride(phase:float,gait:float)->void:
    if not neck:return
    swing=gait*(.025+.019*sin(phase*2.-.7))
    roll=.086*sin(phase-.5)*gait
    position=rest+Vector3(.14*roll,.16*swing,-swing)
    rotation=Vector3(.09+1.2*swing,0.,roll-.062)

func raise_to_eyes(lift:float)->void:
    var t:=smoothstep(.03,.72,lift)
    visible=lift<.72
    if neck:
        var offset:=Vector3(.14*roll,.16*swing,-swing)
        position=rest+offset*(1.-t)+Vector3(0,.40*t,-.14*sin(t*PI))
        rotation.z=(roll-.062)*(1.-t)
    else:
        position=rest+Vector3(0,-.19*t,-.16*sin(t*PI))
