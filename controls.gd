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
var clock:=preload("res://sim/timeline.gd").new(state)
var survey:=preload("res://render_3d/survey.gd").new()
var equipment:=preload("res://render_3d/equipment.gd").new()
var dragging:=""
var captured:=false
var test_move:=Vector2.ZERO
var changed:=true
var selecting:=false
var wake:=-1
var prev_kind:=0
var last_tile:=-1
var hold:=.0
var previous_tip:=Vector2.INF
var previous_mode:=Walk.Mode.FARM

func select_lens(index:int) -> void:
    if cam.kind!=Cam.Kind.LENS:return
    var count:=Cam.OPTICS.size() if state.mode==Walk.Mode.DEV else 2
    cam.choose_optic(posmod(index,count))
    survey.direction=Vector3.INF
    survey.last=-1.
    sound.play("brass")

func finish(_code:int=0) -> void:pass
func action(key:Key) -> void:
    if clock.confirm:
        if key==KEY_ESCAPE:command("no")
        elif key==KEY_ENTER:command("yes")
        return
    if key==KEY_ESCAPE or key==KEY_J:
        command("menu" if hud.menu=="" else "close")
        return
    if key==KEY_M:command("sound")
    if key==KEY_L:command("quality")
    if key==KEY_F11:command("screen")
    if hud.menu!="":
        if key==KEY_Q:finish()
        return
    if key>=KEY_0 and key<=KEY_5:command("tool"+str(key-KEY_0))
    match key:
        KEY_H:hud.clean=!hud.clean
        KEY_G:command("lens")
        KEY_P:command("plan")
        KEY_B:command("bird")
        KEY_T:command("trial")
        KEY_I:command("gear")
        KEY_F:command("speed")
        KEY_C:command("digital")
        KEY_N:command("north")
        KEY_Y:command("back")
        KEY_Z:command("undo")
        KEY_X:select_lens(cam.optic+1)
        KEY_TAB:
            if cam.kind==Cam.Kind.LENS or (cam.kind==Cam.Kind.WALK and state.held):
                cam.free_pointer=!cam.free_pointer
                dragging=""
                if not cam.free_pointer:hud.kit=false
        KEY_EQUAL,KEY_PLUS,KEY_KP_ADD:cam.zoom(-1.)
        KEY_MINUS,KEY_KP_SUBTRACT:cam.zoom(1.)
        KEY_V:
            if not clock.testing:
                cam.first=!cam.first
                cam.change(Cam.Kind.WALK,state)
        KEY_HOME:travel(V.SPAWN)
        KEY_F6,KEY_F7,KEY_F8:
            if state.mode==Walk.Mode.DEV:
                travel(V.SHED if key==KEY_F6 else (V.BARN if key==KEY_F7 else V.HOLLOW))
        KEY_SPACE:
            if cam.overhead():command("play")
            else:cam.jump(state,grove)
        KEY_R:
            if hud.resting:command("wake")
            elif hud.context=="house" and not cam.overhead():
                wake=state.minute+1440-posmod(state.minute-385,1440)
                hud.resting=true
                clock.rate=3
                clock.paused=false
        KEY_E,KEY_ENTER:interact()
func travel(p:Vector2) -> void:
    if clock.testing:return
    cam.change(Cam.Kind.WALK,state)
    state.player=p
    state.pace=Vector2.ZERO
    cam.clamber=0.
    cam.climbing=false
    cam.up=0.
    cam.yaw=0.
    cam.pitch=-.33
    farmer.rotation.y=0.
func choose(t:int) -> void:
    if cam.kind==Cam.Kind.PLAN:
        if not state.learned(t):
            hud.toast("Practise with this tool three times first")
            return
        hud.brush=t
        return
    if clock.testing:return
    if hud.context=="shed" and t>0:state.kit|=1<<t
    if not state.can_use(t):
        hud.toast("Collect this tool from the shed first")
        return
    dragging=""
    cam.free_pointer=false
    cam.end_glance()
    hud.kit=false
    state.held=t
    sound.play("brass")
func interact() -> void:
    if cam.kind==Cam.Kind.PLAN:
        paint(cam.focus)
        return
    if cam.overhead() or cam.clamber>0.:return
    if hud.context=="shed":command("collect")
    elif hud.context=="water":command("water")
    elif hud.context=="house":
        if not state.home_read:hud.toast("Field atlas studied   ·   +2 hours")
        state.home_read=true
        hud.menu="Water"
    elif state.held and cam.kind==Cam.Kind.WALK:work()
    elif cam.kind==Cam.Kind.WALK:
        state.mark(cam.aim)
        hud.toast("Measuring here   ·   Rain follows the weather")
        sound.play("stake")
func work() -> void:
    var tool:=state.held
    if tool==0 or cam.clamber>0. or cam.kind!=Cam.Kind.WALK or hud.context!="":
        previous_tip=Vector2.INF
        return
    var tip:=cam.target(state)
    var continuous:=dragging=="work" and tool==4
    var start:=previous_tip if continuous else Vector2.INF
    var practice:=hold<=0.
    if not practice and (not continuous or not start.is_finite() or tip.distance_to(start)<.15):return
    if not grove.tool_clear(state.player,tip,tool==4) or not state.apply(V.cell(tip),tool,true,tip,start,practice):
        previous_tip=Vector2.INF
        hud.toast("Water stores empty" if tool==5 and state.water.butt+state.water.aquifer==0 else "Aim at open ground")
        return
    previous_tip=tip if continuous else Vector2.INF
    changed=true
    if not practice:return
    hold=.46
    equipment.swing=1.
    sound.play("stake")
    if state.experience[tool]==Walk.USES:
        hud.toast(Walk.TOOLS[tool]+" brush unlocked   ·   P to plan")
        sound.play("bloom")
func paint(q:Vector2) -> void:
    if not q.is_finite() or hud.brush<=0:return
    var id:=V.cell(q)
    if id==last_tile and dragging=="paint":return
    last_tile=id
    if not clock.paint(id,hud.brush):
        if state.survey[id]==0 and state.mode==Walk.Mode.FARM:hud.toast("Survey that ground through the goggles first")
        return
    sound.play("stake")
func scrub(x:float) -> void:
    var r:=hud.track
    if r.size.x>0.:clock.seek(roundi((x-r.position.x)/r.size.x*clock.limit))
func command(id:String) -> void:
    if id=="block" or id=="":return
    if id in ["plan","lens","bird","menu"]:hud.tip_left=0.
    if clock.confirm and id not in ["yes","no"]:return
    if id.begins_with("page"):hud.menu=hud.PAGES[id.trim_prefix("page").to_int()]
    if id.begins_with("map"):
        hud.layer=id.trim_prefix("map").to_int()
        if hud.layer==3:
            cam.angle=.82
            cam.altitude=22.
    if id.begins_with("tool"):choose(id.trim_prefix("tool").to_int())
    if id.begins_with("optic"):select_lens(id.trim_prefix("optic").to_int())
    if id=="dev":
        command("mode"+str(previous_mode if state.mode==Walk.Mode.DEV else Walk.Mode.DEV))
        return
    if id.begins_with("mode") and not clock.testing:
        if state.mode!=Walk.Mode.DEV:previous_mode=state.mode
        state.mode=id.trim_prefix("mode").to_int() as Walk.Mode
        if state.mode!=Walk.Mode.DEV and cam.optic>Cam.Optic.CLOSE:
            cam.choose_optic(Cam.Optic.DISTANCE)
            survey.direction=Vector3.INF
        if not state.can_use(state.held):state.held=0
        hud.brush=0
        changed=true
    match id:
        "yes","no":
            if id=="yes":exit_trial(true)
            clock.confirm=false
        "wake":
            wake=-1
            hud.resting=false
            clock.rate=0
        "trial":
            dragging=""
            if clock.testing:exit_trial(false)
            else:
                if hud.resting:command("wake")
                prev_kind=cam.kind
                clock.begin()
                cam.change(Cam.Kind.PLAN,state)
                hud.clean=false
                hud.toast("Time trial   ·   Paint a plan, then press Play")
        "back":
            if clock.testing and not clock.waiting:
                clock.reverse=!clock.reverse
                clock.paused=false
        "accept":
            if clock.testing and not clock.waiting:clock.confirm=true
        "play":
            if clock.waiting:return
            clock.paused=!clock.paused
            if clock.cursor==0:clock.reverse=false
        "speed":clock.cycle()
        "menu":
            dragging=""
            hud.menu="Walk"
        "zoom_in":cam.zoom(-1.)
        "zoom_out":cam.zoom(1.)
        "invert":hud.invert_scroll=!hud.invert_scroll
        "zoom_gain":hud.zoom_gain=(hud.zoom_gain+1)%3
        "gain":
            hud.gain=(hud.gain+1)%3
            cam.look_gain=hud.GAINS[hud.gain]
        "accounts":
            hud.readout=false
            hud.menu="Water"
        "close":hud.menu=""
        "quit":finish()
        "sound":
            sound.mute()
            hud.muted=sound.muted
        "quality":
            hud.high=!hud.high
            weather.set_quality(hud.high)
        "screen":
            var full:=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
            DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
        "clock","digital":hud.analogue=!hud.analogue
        "collect":
            if hud.context=="shed" and not clock.testing:
                state.kit=62
                choose(1)
                hud.toast("Five tools collected   ·   1–5 to equip")
        "gear":
            if cam.kind==Cam.Kind.PLAN:hud.collapsed=!hud.collapsed
            else:
                hud.kit=!hud.kit
                if cam.kind==Cam.Kind.WALK and state.held:cam.free_pointer=hud.kit
        "undo":clock.undo()
        "north":cam.yaw=0.
        "water":hud.readout=!hud.readout
        "storm":
            if state.mode!=Walk.Mode.FARM and not clock.testing:
                state.forced=state.minute
                hud.menu=""
                clock.paused=false
        "lens","plan","bird":
            if id=="lens" and clock.testing:
                hud.toast("Discard or confirm this trial to return to the farm")
                return
            var next:=Cam.Kind.LENS if id=="lens" else (Cam.Kind.PLAN if id=="plan" else Cam.Kind.BIRD)
            if cam.kind==next and not clock.testing:next=Cam.Kind.WALK
            dragging=""
            cam.change(next,state)
            sound.play("brass")
            hud.readout=false
func exit_trial(apply:bool) -> void:
    clock.leave(apply)
    selecting=false
    changed=true
    cam.change(prev_kind,state)
    hud.toast("New present   ·   "+Walk.stamp(state.minute) if apply else "Returned to the original present")
    sound.play("leaf")
