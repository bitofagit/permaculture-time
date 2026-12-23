extends Node3D
const V:=preload("res://sim/valley.gd")
const Walk:=preload("res://sim/walk.gd")
const Cam:=preload("res://render_3d/field_camera.gd")
const Marks:=preload("res://render_3d/markers.gd")
const Weather:=preload("res://physics_juice/weather.gd")
const Rills:=preload("res://physics_juice/rills.gd")
const Wildlife:=preload("res://physics_juice/wildlife.gd")
const Land:=preload("res://render_3d/surface.gd")
const Grove:=preload("res://render_3d/orchard.gd")
const Walker:=preload("res://render_3d/walker.gd")
const Sound:=preload("res://audio/soundscape.gd")
const HUD:=preload("res://ui/hud.gd")
var state:=Walk.new()
var weather:=Weather.new()
var rills:=Rills.new()
var wildlife:=Wildlife.new()
var land:=Land.new()
var grove:=Grove.new()
var farmer:=Walker.new()
var mate:=Walker.new()
var cam:=Cam.new()
var marks:=Marks.new()
var hud:=HUD.new()
var sound:=Sound.new()
var cloud:=0.
var flow_time:=.0
var checking:=false
var closing:=false
var dragging:=false
var test_move:=Vector2.ZERO
var capturing:=false

func assets(files:Array[String]) -> String:
    var folder:=OS.get_executable_path().get_base_dir()
    if OS.get_name()=="macOS":folder=folder.path_join("../../..").simplify_path()
    folder=folder.path_join("overrides")
    if not OS.has_feature("editor"):
        for filename:String in files:
            if FileAccess.file_exists(folder.path_join(filename)):return folder
    return "user://overrides"

func _ready() -> void:
    get_tree().auto_accept_quit=false
    for node:Node in [weather,land,grove,wildlife,rills,farmer,mate,cam,marks,sound]:add_child(node)
    weather.setup()
    land.build()
    land.horizon()
    grove.setup(assets(["apple.glb"]))
    wildlife.setup(grove)
    farmer.setup(false)
    mate.setup(true)
    sound.setup(assets(["rain.wav","rain.ogg"]))
    var canvas:=CanvasLayer.new()
    add_child(canvas)
    hud.state=state
    hud.cam=cam
    canvas.add_child(hud)
    present(0.)
    print("READY | Mossbeck | ",OS.get_name()," | ",DisplayServer.get_name())
    capturing=OS.has_feature("editor") and "--capture" in OS.get_cmdline_user_args() and OS.get_environment("SHOT")!=""
    checking="--verify" in OS.get_cmdline_user_args()
    if checking:verify_release()
    elif capturing:
        var route:=load("res://tests/tour.gd") as Script
        var runner:=Node.new()
        runner.set_script(route)
        add_child(runner)

func _notification(what:int) -> void:
    if what==NOTIFICATION_WM_CLOSE_REQUEST:finish()
    if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not capturing and not checking:
        dragging=false
        hud.menu=true

func _unhandled_input(event:InputEvent) -> void:
    var keyboard:=event as InputEventKey
    if keyboard and keyboard.pressed and not keyboard.echo:
        action(keyboard.keycode)
    var button:=event as InputEventMouseButton
    if button:
        if button.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
            dragging=button.pressed
            if button.pressed and button.button_index==MOUSE_BUTTON_LEFT:
                var key:=hud.clicked(button.position)
                if key!=KEY_NONE:
                    dragging=false
                    action(key)
        if not hud.menu and button.pressed:
            if button.button_index==MOUSE_BUTTON_WHEEL_UP:zoom(-1.)
            if button.button_index==MOUSE_BUTTON_WHEEL_DOWN:zoom(1.)
    if event is InputEventMouseMotion and dragging and not hud.menu:cam.turn((event as InputEventMouseMotion).relative)
    if event is InputEventPanGesture and not hud.menu:cam.turn((event as InputEventPanGesture).delta*6.)
    if event is InputEventMagnifyGesture and not hud.menu:zoom((1.-(event as InputEventMagnifyGesture).factor)*8.)

func zoom(direction:float) -> void:
    if cam.goggles:cam.altitude=clampf(cam.altitude+direction*3.,17.,69.)
    elif not cam.first:cam.follow_distance=clampf(cam.follow_distance+direction*.5,2.9,7.4)

func action(key:Key) -> void:
    match key:
        KEY_ESCAPE,KEY_J:
            hud.menu=!hud.menu
            dragging=false
            return
        KEY_M:
            sound.mute()
            hud.muted=sound.muted
            hud.toast("Sound off" if sound.muted else "Sound on")
        KEY_L:
            hud.high=!hud.high
            weather.set_quality(hud.high)
        KEY_F11:
            var full:=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
            DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
        KEY_Q:
            if hud.menu:finish()
    if hud.menu:return
    match key:
        KEY_H:hud.clean=!hud.clean
        KEY_G,KEY_TAB:
            cam.toggle(state.player)
            sound.play("brass")
            if cam.goggles and state.flag>=0:
                cam.focus=V.position_of(state.flag)
        KEY_V:
            if cam.goggles:cam.toggle(state.player)
            cam.first=!cam.first
            cam.pitch=clampf(cam.pitch,-.84,.27)
        KEY_HOME:
            state.player=V.SPAWN
            state.pace=Vector2.ZERO
            cam.yaw=0.
            cam.pitch=-.33
            cam.goggles=false
            farmer.rotation.y=0.
        KEY_E,KEY_ENTER:
            if state.phase==Walk.Phase.SCOUT:
                state.plant(cam.aim)
                hud.tip_left=0.
                sound.play("stake")
            elif state.phase==Walk.Phase.RESULT:action(KEY_N)
        KEY_N:
            state.scout()
            cloud=0.
            sound.play("leaf")
        KEY_R:
            if state.flag>=0:
                state.plant(V.position_of(state.flag))
                cloud=0.
                sound.play("stake")
        KEY_F:
            if state.phase==Walk.Phase.RAIN:
                state.speed=1 if state.speed==16 else state.speed*4
        KEY_SPACE:
            if state.phase==Walk.Phase.RAIN:state.paused=!state.paused

func axis(left:Key,right:Key) -> float:
    return float(Input.is_physical_key_pressed(right))-float(Input.is_physical_key_pressed(left))

func finish(result:int=0) -> void:
    if closing:return
    closing=true
    set_process(false)
    weather.drops.emitting=false
    weather.drops.process_material=null
    sound.rill.stop()
    for player:AudioStreamPlayer in sound.players.values():player.stop()
    await get_tree().create_timer(.22).timeout
    get_tree().quit(result)

func _process(delta:float) -> void:
    var dt:=minf(delta,.12)
    if not hud.menu:
        hud.tip_left-=dt
        cam.movement=Vector2(axis(KEY_A,KEY_D),axis(KEY_W,KEY_S)).limit_length()
        if capturing:cam.movement=test_move
        cam.turn(Vector2(axis(KEY_LEFT,KEY_RIGHT),axis(KEY_UP,KEY_DOWN))*dt*435.)
        cam.ground_walk(state,grove,dt)
        if state.run_time(dt):
            sound.play("bloom")
            hud.tip_left=0.
            if state.found_new:
                if state.count()==3:hud.toast("Field notes complete   ·   Soak, runoff and pool")
                else:hud.toast("New stamp   ·   "+state.sample_names[state.outcome()])
        if state.phase==Walk.Phase.SCOUT and not cam.goggles:observe()
        present(dt)
    sound.flow(dt,rills.centre,rills.strength,1. if hud.menu else cam.view)
    sound.sync(dt,cloud,cam.view,state.pace.length(),state.speed,hud.menu)
    hud.queue_redraw()

func observe() -> void:
    var p:=state.player
    if p.distance_to(V.TREE)<4.4 and not (state.notes&1):
        hint(1,"Apple tree   ·   Look for the bare strip where rain runs downhill.")
    elif p.distance_to(state.helper)<3. and not (state.notes&2):
        hint(2,"Nell   “I’d follow the water where two slopes meet.”")
    elif p.distance_to(V.HOLLOW)<4. and not (state.notes&4):
        hint(4,"Look around you. Does the ground rise on every side?")

func hint(bit:int,msg:String) -> void:
    state.notes|=bit
    hud.toast(msg)
    sound.play("leaf")

func present(dt:float) -> void:
    cloud=move_toward(cloud,minf(1.,state.rain()*1.5),dt*state.speed*.48)
    cam.refresh(state,grove,dt)
    farmer.visible=(not cam.first and cam.distance>1.1) or cam.view>.12
    farmer.move_to(state.player,state.pace,dt)
    mate.move_to(state.helper,state.pace_helper,dt if not state.paused else 0.)
    weather.sync(state.rain(),cloud,cam.position,cam.view)
    wildlife.sync(state.elapsed,cloud,cam.view)
    grove.meadow_mat.set_shader_parameter("aerial",cam.view)
    grove.meadow_mat.set_shader_parameter("storm",cloud)
    marks.sync(state,cam.aim,cam.view,not hud.clean)
    flow_time-=dt
    if flow_time<=0.:
        flow_time=.09
        marks.draw_streams(state)
        rills.measure(state)
    land.lens(cam.view)
    land.water.set_shader_parameter("storm",state.rain())
    if state.water.tick!=state.last_tick:
        land.sync(state.water)
        rills.measure(state)
        state.last_tick=state.water.tick
    rills.animate(state,cam.view)

func verify_release() -> void:
    # Exercise imported assets, storm, view change and normal shutdown in an export.
    await get_tree().process_frame
    state.player=Vector2(2.,-.6)
    present(.01)
    action(KEY_E)
    action(KEY_F)
    action(KEY_F)
    var checked_lens:=false
    while state.phase==Walk.Phase.RAIN:
        if state.water.tick>=30 and not checked_lens:
            action(KEY_G)
            checked_lens=true
        await get_tree().process_frame
    action(KEY_G)
    var ok:=state.outcome()==2 and state.water.balance_error()==0 and state.water.exported_ml==33412592
    print("CHECK ", "PASS" if ok else "FAIL", " peak ", state.marked_mm(), " mm, runoff ",state.water.exported_ml," mL")
    finish(0 if ok else 2)
