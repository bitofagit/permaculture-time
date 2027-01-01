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

## Capture how the farmer is standing separately from what is growing. Loading a field
## and putting the camera back are different jobs.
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

## Start the T experiment. This file handles the view and the farmer. The clock in
## sim/timeline.gd is responsible for which version of the farm we see.
func begin_time() -> void:
    if not Walk.Ings.owns(state.player):
        hud.toast("Time planning belongs on your land. Visit the group on foot.")
        return
    dragging=""
    previous_tip=Vector2.INF
    # A lens reading can lead straight into a forecast for that bed.
    var track_roots:=cam.kind==Cam.Kind.LENS and cam.optic==Cam.Optic.NITROGEN and cam.sample_hit and V.Reach.plot(cam.aim)
    if track_roots:hud.watch_cell=hud.nutrient_cell()
    elif not cam.overhead() or hud.brush!=hud.G.SPREAD:hud.watch_cell=-1
    var soil_target:=cam.aim if cam.kind==Cam.Kind.LENS and cam.sample_hit else state.player+cam.forward()*2.15
    var from_soil:=cam.kind==Cam.Kind.LENS and cam.sample_hit and cam.optic in [Cam.Optic.SOIL,Cam.Optic.CLOSE,Cam.Optic.LIFE]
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
    hud.show_life=from_soil or state.outer.at(cam.focus)>=0 or (state.held==1 and not state.water.life.recent(soil_target,state.minute,.34).is_empty())
    if hud.show_life:
        if prev_kind<Cam.Kind.PLAN:cam.focus=Walk.Ings.within(soil_target)
        hud.brush=0
        hud.plain=true
        cam.altitude=clampf(cam.altitude,18.,66.)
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
        if cabbage_lift.busy() or (cart.pushing and yard_rig.gesture!=""):
            state.pace=Vector2.ZERO
            return
        var before:=cart.fallen.size()
        var was:=state.player
        var grounded:=cam.on_field() and not cam.overhead()
        cam.step(state,grove,dt)
        var here:=state.player
        var earth:=state.water.earth
        if grounded and cam.on_field() and V.river_depth(here)<.08 and here.distance_squared_to(was)>.000001:
            var push:=minf(1.,state.pace.length()/6.)
            earth.roll(was,here,earth.BOOT,was.direction_to(here),state.water.damp(here),push)
            if cart.pushing:
                var wheel:=cart.location
                if earth.rolling<=0.:
                    earth.imprint(wheel,cam.forward(),earth.BARROW,state.water.damp(wheel),.53,earth.soles)
                    earth.rolling=.18
                earth.rolling-=was.distance_to(here)
        elif not grounded:earth.reset_stride()
        if cart.fallen.size()>before:
            hud.toast("There goes a cabbage!   ·   Look down and pick it up")
            changed=true
        return
    var keep:=state.pace
    cam.step(state,grove,dt)
    state.pace=keep

## A seek moves the clock to a chosen moment. Update the visible actor after replay
## has restored the world.
func after_seek() -> void:
    if not clock.events.relocated:return
    clock.events.relocated=false
    place_actor(clock.events.pose)
    hold=0.
    previous_tip=Vector2.INF
    equipment.swing=0.
    survey.covered=false
    changed=true

# Keep errands out of snapshots. A tea break cannot displace an order,
# change any needs or spend the player's time points. A forecast can
# advance months per frame, so compress the gait much less than the clock.
var errand:=PackedVector2Array()
var stroll:=0.
var excursion:=0
var errand_home:=Vector2.INF
var away_for:=0.
var tea_pause:=1.45
var returning:=false

func choose_errand()->void:
    errand_home=state.player
    var start:=Vector2i(errand_home.round())
    if not state.net.region.has_point(start):
        # Beyond the detailed garden, pick a clear verge. Use actual
        # terrain rather than indexing an out-of-bounds garden cell.
        for j:int in 8:
            var dir:=Vector2.from_angle((excursion+j)*PI*.25)
            var stretch:=PackedVector2Array([errand_home])
            for k:int in range(1,39):
                var p:=errand_home+dir*k
                if not grove.can_walk(p) or rides.water(p) or not Walk.Ings.owns(p):break
                stretch.append(p)
            if stretch.size()>11:
                errand=stretch
                excursion+=1
                break
        return
    if state.net.is_point_solid(start):return
    # The doorstep, shed and upper lane share the workers' navigation grid.
    var stops:Array[Vector2i]=[Vector2i(-14,23),Vector2i(0,37),Vector2i(-6,14),Vector2i(0,35)]
    for j:int in stops.size():
        var goal:=stops[(j+excursion)%stops.size()]
        if state.net.is_point_solid(goal) or start.distance_to(goal)<6.:continue
        var path:=state.net.get_point_path(start,goal)
        if path.size()<5:continue
        errand=path
        errand[0]=errand_home
        excursion+=1
        return

## Give the farmer something to do during long waits. Keep these passing movements
## separate from real orders, which must still take effect when the player skips
## ahead.
func forecast_errands(dt:float)->void:
    if not clock.testing or clock.reverse or clock.confirm or not state.orders.is_empty() or state.live_actor or not cam.on_field() or (errand.size() and not errand_home.is_equal_approx(state.player)):
        errand.clear()
        tea_pause=1.45
        returning=false
        stroll=0.
        away_for=0.
        return
    var tick:=0. if clock.paused or clock.waiting or hud.menu!="" else dt
    if errand.is_empty():
        tea_pause-=tick
        if tea_pause>0.:return
        choose_errand()
        tea_pause=2.6
        if errand.is_empty():return
    if away_for>0.:
        away_for-=tick
        farmer.hide()
        return
    var hurry:=clampf(5.3+log(float(clock.speed()))*1.08,5.3,17.)
    stroll+=tick*hurry*(-1. if returning else 1.)
    var end:=errand.size()-1
    if stroll>=end:
        stroll=float(end)
        returning=true
        away_for=2.65+fmod(excursion*1.37,3.8)
        farmer.hide()
        return
    if returning and stroll<=0.:
        errand.clear()
        returning=false
        stroll=0.
        return
    var a:=mini(end-1,floori(stroll))
    var point:=errand[a].lerp(errand[a+1],stroll-a)
    var facing:=errand[a].direction_to(errand[a+1])*(-1. if returning else 1.)
    farmer.move_to(point,facing*5.3,tick*1.37)
    farmer.rotation.y=atan2(-facing.x,-facing.y)
    if returning and excursion%2==1:farmer.arms[0].rotation.x=1.17
