extends "res://field_kit.gd"

const CLIMB:Array[String]=["climb_axis","climb_start","climb_height","climb_angle","climbing","clamber","tree","ground","shown_high"]
var pin_view:Dictionary={}
var veil:=ColorRect.new()
var refraction:=ShaderMaterial.new()

func setup_time(canvas:CanvasLayer) -> void:
    # Only refract the landscape. The HUD and the pointer stay pin sharp.
    refraction.shader=preload("res://render_3d/time_glass.gdshader")
    veil.material=refraction
    veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
    veil.visible=false
    canvas.add_child(veil)
    veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func time_view(dt:float) -> void:
    veil.visible=clock.testing
    if hud.following:
        if not cam.movement.is_zero_approx() or dragging in ["move","right","tilt","paint"] or not cam.overhead():
            hud.following=false
        elif not clock.testing and state.orders.is_empty():hud.following=false
        else:
            var target:=state.player if state.live_actor==1 and not clock.testing else state.helper
            cam.focus=cam.focus.lerp(target,1.-exp(-dt*6.))
    if not clock.testing:return
    refraction.set_shader_parameter("future",not clock.at_pin())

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

func view_state() -> Dictionary:
    return {"kind":cam.kind,"first":cam.first,"yaw":cam.yaw,"pitch":cam.pitch,"mag":cam.mag,"optic":cam.optic,
        "focus":cam.focus,"angle":cam.angle,"altitude":cam.altitude,"no_dig":hud.no_dig,"packet":hud.packet,"distance":cam.distance,
        "layer":hud.layer,"brush":hud.brush,"stage":hud.start_stage,"free":cam.free_pointer,
        "visits":clock.preview_count,"previous":previous_mode,"plain":hud.plain,"follow":hud.following,"facing":farmer.rotation.y}

func begin_time() -> void:
    dragging=""
    previous_tip=Vector2.INF
    # A lens reading can lead straight into a forecast for that bed.
    var track_roots:=cam.kind==Cam.Kind.LENS and cam.optic==Cam.Optic.NITROGEN and cam.sample_hit
    if track_roots:hud.watch_cell=hud.nutrient_cell()
    elif not cam.overhead() or hud.brush!=hud.G.SPREAD:hud.watch_cell=-1
    prev_kind=cam.kind
    pin_view=view_state()
    hud.hop_error=""
    if state.live_actor:state.end_work()
    clock.begin(posture())
    clock.rate=clock.RATES.find(240)
    cam.hud_hold=false
    cam.change(Cam.Kind.PLAN,state)
    if prev_kind<Cam.Kind.PLAN:
        cam.focus=hud.aim_point if hud.packet>=0 and hud.site_valid else state.player+cam.forward()*1.8
        cam.altitude=12.
        cam.angle=1.05
        hud.brush=state.held if state.learned(state.held) else 0
        if hud.packet>=0:hud.brush=hud.G.job(hud.packet,hud.start_stage)
    hud.packet=-1
    hud.readout=false
    hud.kit=false
    hud.layer=2 if hud.brush>=6 else 0
    hud.plain=hud.brush!=hud.G.SPREAD
    if track_roots and state.known_plot(hud.watch_cell,hud.G.SPREAD):
        hud.layer=2
        hud.brush=0
        hud.plain=false
        cam.focus=V.position_of(hud.watch_cell)
    if prev_kind==Cam.Kind.WALK and state.player.distance_to(state.holding.BIN)<4.:
        cam.focus=state.holding.BIN
        cam.altitude=6.8
        cam.angle=1.33
        cam.yaw=0.
        hud.brush=0
        hud.plain=true
    hud.following=false
    hud.hits.clear()
    hud.clean=false
    hud.toast("Drag to choose a date   ·   Hold Shift and drag to move the sun")
    sound.play("brass")

func exit_trial(apply:bool) -> void:
    var reset:=not apply or clock.at_pin()
    if not pin_view.is_empty():
        place_actor(clock.poses[0])
        cam.change(prev_kind,state)
        for key:String in ["first","yaw","pitch","mag","optic","focus","angle","altitude"]:
            cam.set(key,pin_view[key])
        cam.free_pointer=pin_view.free
        hud.no_dig=pin_view.no_dig
        hud.packet=pin_view.packet
        hud.brush=pin_view.brush
        hud.layer=pin_view.layer
        hud.start_stage=pin_view.stage
    hud.following=false
    hud.plain=false
    hud.watch_cell=-1
    hud.hits.clear()
    veil.visible=false
    clock.leave(apply)
    pin_view.clear()
    selecting=false
    changed=true
    dragging=""
    previous_tip=Vector2.INF
    hold=0.
    equipment.swing=0.
    survey.direction=Vector3.INF
    hud.toast("Back at the pin   ·   "+clock.stamp() if reset else "New present   ·   "+clock.stamp())
    if not reset and hud.files:hud.toast("New present   ·   "+clock.stamp()+"   ·   Both moments saved")
    sound.play("leaf")

func walk_frame(dt:float) -> void:
    if not clock.testing:
        var cart:=state.holding.barrow
        # Keep the wheel and feet planted through the stroke. Looking
        # around still works, but cannot drag the barrow along with it.
        if cart.pushing and yard_rig.gesture!="":
            state.pace=Vector2.ZERO
            return
        var before:=cart.fallen.size()
        cam.step(state,grove,dt)
        if cart.fallen.size()>before:
            hud.toast("There goes a cabbage!   ·   Look down and pick it up")
            changed=true
        return
    var keep:=state.pace
    cam.step(state,grove,dt)
    state.pace=keep

func after_seek() -> void:
    if not clock.events.relocated:return
    clock.events.relocated=false
    place_actor(clock.events.pose)
    hold=0.
    previous_tip=Vector2.INF
    equipment.swing=0.
    survey.covered=false
    changed=true
