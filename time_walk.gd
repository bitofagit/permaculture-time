extends "res://field_kit.gd"

const CLIMB:Array[String]=["climb_axis","climb_start","climb_height","climb_angle","climbing","clamber","tree","ground","shown_high"]
var pin_view:Dictionary={}
var walk_delay:=0.
var walking_trial:=false

func posture() -> PackedByteArray:
    var tree:Dictionary={}
    for key:String in CLIMB:tree[key]=cam.get(key)
    return var_to_bytes([state.values(cam.feet),tree])

func place_actor(data:PackedByteArray) -> void:
    if data.is_empty():return
    var saved:Array=bytes_to_var(data)
    for key:String in saved[0]:cam.feet.set(key,saved[0][key])
    for key:String in CLIMB:cam.set(key,saved[1][key])
    cam.doorway=-1.
    survey.direction=Vector3.INF
    walking_trial=false

func begin_time() -> void:
    dragging=""
    previous_tip=Vector2.INF
    prev_kind=cam.kind
    walking_trial=false
    pin_view={"first":cam.first,"yaw":cam.yaw,"pitch":cam.pitch,"mag":cam.mag,"optic":cam.optic,
        "focus":cam.focus,"angle":cam.angle,"altitude":cam.altitude,"packet":hud.packet,
        "layer":hud.layer,"brush":hud.brush,"stage":hud.start_stage,"free":cam.free_pointer}
    clock.begin(posture())
    clock.paused=cam.overhead() or clock.was_paused
    hud.clean=false
    hud.toast("Time pinned   ·   Paint jobs and press Play" if cam.overhead() else "Time pinned   ·   Hold Ctrl for the timeline")
    sound.play("brass")

func exit_trial(apply:bool) -> void:
    var reset:=not apply or clock.at_pin()
    if reset and not pin_view.is_empty():
        place_actor(clock.poses[0])
        cam.change(prev_kind,state)
        for key:String in ["first","yaw","pitch","mag","optic","focus","angle","altitude"]:
            cam.set(key,pin_view[key])
        cam.free_pointer=pin_view.free
        hud.packet=pin_view.packet
        hud.brush=pin_view.brush
        hud.layer=pin_view.layer
        hud.start_stage=pin_view.stage
    clock.leave(apply)
    pin_view.clear()
    selecting=false
    changed=true
    walking_trial=false
    dragging=""
    previous_tip=Vector2.INF
    hold=0.
    equipment.swing=0.
    survey.direction=Vector3.INF
    hud.toast("Back at the pin   ·   "+clock.stamp() if reset else "New present   ·   "+clock.stamp())
    sound.play("leaf")

func walk_frame(dt:float) -> void:
    if not clock.testing:
        cam.step(state,grove,dt)
        return
    if cam.overhead():
        var keep:=state.pace
        cam.step(state,grove,dt)
        state.pace=keep
        return
    if not clock.editable():return
    var idle:=cam.movement.is_zero_approx() and not walking_trial
    if idle and (clock.waiting or clock.position()<clock.end or clock.at_pin() and clock.paused):return
    var start:=state.player
    var height:=cam.up
    var pace:=state.pace
    cam.step(state,grove,dt)
    var moving:=start!=state.player or height!=cam.up or pace!=state.pace
    walk_delay-=dt
    if (moving and (walk_delay<=0. or not walking_trial)) or (walking_trial and not moving):
        clock.remember(["walk",state.player,state.pace,posture(),state.observer])
        walk_delay=.10
    walking_trial=moving

func after_seek() -> void:
    if not clock.events.relocated:return
    clock.events.relocated=false
    place_actor(clock.events.pose)
    hold=0.
    previous_tip=Vector2.INF
    equipment.swing=0.
    survey.covered=false
    changed=true
