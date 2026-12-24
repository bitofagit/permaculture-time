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
    head.rotation.y=.15*sin(.64*breath)*(1.-gait)
    for i:int in 2:
        var s:=1. if i==0 else -1.
        legs[i].rotation.x=s*sin(phase)*.61*gait
        arms[i].rotation.x=-s*sin(phase)*.48*gait+.07+.035*sin(breath)
