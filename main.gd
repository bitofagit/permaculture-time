# New to the farm? Open CONTRIBUTING.md for a first edit. The Mossbeck node in
# main.tscn runs this script. Follow _ready() to see the farm built, _process() to see
# it move, then present() to see what the player sees. The extends chain supplies more
# functions on this same node. The shared variables live in field_kit.gd.

extends "res://ui/controller.gd"
var stock_sight:=preload("res://render_3d/stock_sight.gd").new()
var last_tick:=-1
var pip:=preload("res://render_3d/yard_cat.gd").new()
var frame_elapsed:=0.
var motion:=preload("res://render_3d/farm_motion.gd").new()
var last_mode:=-1
var sky_direction:=Vector3.ZERO
var sky_rain:=0.
func assets(files:Array[String]) -> String:
    var folder:=OS.get_executable_path().get_base_dir()
    if OS.get_name()=="macOS":folder=folder.path_join("../../..").simplify_path()
    folder=folder.path_join("overrides")
    if not OS.has_feature("editor"):
        for filename:String in files:
            if FileAccess.file_exists(folder.path_join(filename)) or DirAccess.dir_exists_absolute(folder.path_join(filename)):return folder
    return "user://overrides"

static func launch_size(usable:Vector2i,scale:float) -> Vector2i:
    var units:=112 if scale>=1.5 else 100
    units=mini(units,floori(minf(usable.x*.94/16.,usable.y*.91/10.)))
    return Vector2i(16,10)*maxi(1,units)

func fit_window() -> void:
    var window:=get_window()
    var args:=OS.get_cmdline_args()
    if DisplayServer.get_name()=="headless" or window.is_embedded() or window.mode!=Window.MODE_WINDOWED:return
    if "--resolution" in args or "--position" in args or "--capture" in OS.get_cmdline_user_args():return
    var screen:=window.current_screen
    var area:=DisplayServer.screen_get_usable_rect(screen)
    if area.size.x<=0 or area.size.y<=0:return
    var target:=launch_size(area.size,DisplayServer.screen_get_scale(screen))
    window.size=target
    window.position=area.position+Vector2i((area.size-target)*.5)
    print("Launch window ",window.size," in ",area.size)


## Godot calls this once when the game node enters the scene and its children are
## ready. We build most of the valley here. Run the project and inspect the Remote
## scene tree to find those objects in the editor.
var tape_pass:=ColorRect.new()
var tracking:=ShaderMaterial.new()

func _ready() -> void:
    fit_window()
    get_tree().auto_accept_quit=false
    # Creating a node with .new() gives us an object. Adding it as a child puts it in
    # the live scene so Godot can display it and send it events.
    for node:Node in [weather,land,grove,crops,bedding,wildlife,rills,farmer,mate,extra_hand,cam,marks,sound,equipment,lane,picking]:add_child(node)
    weather.setup()
    # Pick the graphics profile before constructing the valley. All four
    # desktop exports use the same simulation, native UI and save format.
    if hud.edition!="":get_window().title="Permaculture Time · "+hud.edition
    if OS.has_feature("low_res"):
        hud.high=false
        clock.replay_budget_usec=clock.LIGHT_BUDGET_USEC
        weather.set_quality(false)
        get_window().size_changed.connect(weather.fit_scene)
    if hud.edition!="":
        print("Edition | ",hud.edition," | 3D scale ",get_viewport().scaling_3d_scale,
            " | shadow map ",ProjectSettings.get_setting_with_override("rendering/lights_and_shadows/directional_shadow/size"))
    land.build()
    land.horizon(climbing_rig.foliage)
    grove.setup(assets(["apple.glb"]),state)
    lane.setup(grove)
    hud.lane_visit=lane.call_in.visit
    hud.lane_orchard=grove
    add_child(estate)
    estate.pasture=land.fells
    estate.setup(state,climbing_rig.foliage,grove.meadow_mat,hud.high)
    grove.outer_clear=estate.passable
    cam.stock_ray=estate.neighbours.sight
    grove.outer_lip=estate.hold_at
    add_child(rides)
    rides.build()
    rides.world=estate
    rides.orchard=grove
    grove.traffic_clear=rides.traffic.clear_at
    hud.rides=rides
    add_child(kennel)
    kennel.build()
    hud.kennel=kennel
    cam.make_current()
    state.water.patch.trees(grove.trees)
    state.water.patch.root_map(state.garden)
    contact.setup(land.ground,land.fells,grove.meadow_mat)
    add_child(spadeful)
    spadeful.setup()
    add_child(field_cover)
    field_cover.setup(land.fells)
    add_child(spray)
    spray.setup(state.water)
    for i:int in V.COUNT:
        if not grove.clear_position(V.position_of(i),true):state.set_solid(i)
    wildlife.setup(grove)
    estate.add_child(estate.hedges)
    estate.hedges.setup(grove)
    estate.hedges.rustle.connect(sound.play_take)
    estate.nature(state,state.player,0.,0.)
    add_child(stock)
    add_child(trimmer)
    trimmer.timber.cue.connect(sound.timber)
    hud.cut_kit=trimmer.cutting
    add_child(yard_rig)
    add_child(cabbage_lift)
    add_child(pip)
    add_child(ranch)
    farmer.setup(false)
    add_child(boots_view)
    boots_view.setup(farmer.rig)
    add_child(climbing_rig)
    climbing_rig.setup(farmer,grove)
    weather.surfaces.assign([crops.nursery,lane.cloth,land.ground,land.fells,grove.powder,grove.meadow_mat,climbing_rig.apple_mat,climbing_rig.foliage,preload("res://render_3d/botanical.tres")])
    mate.setup(true)
    # The optional local sampler creates its own voices outside players.
    # Only a live game should start those voices or read custom scores.
    var interactive:=DisplayServer.get_name()!="headless" and not "--capture" in OS.get_cmdline_user_args() and not "--verify" in OS.get_cmdline_user_args()
    # Restore the master bus before starting the first ambient loop.
    if interactive:
        sound.restore_mute("user://sound.cfg")
        hud.muted=sound.muted
    sound.setup(assets(["rain.wav","rain.ogg"]))
    sound.effects_folder=assets(["sfx"]).path_join("sfx")
    if interactive:sound.load_steps()
    hud.step_level=sound.step_level
    hud.rain_level=sound.rain_level
    hud.mix_levels=sound.mix_levels
    hud.mix_percent=sound.mix_percent
    hud.yard_cue.connect(sound.play_take)
    sound.add_child(sound.sampler)
    if interactive:sound.external_score=sound.sampler.setup(assets(["garden.mid"]))
    sound.start_parlour()
    if "--verify" in OS.get_cmdline_user_args():
        print("Parlour scores loaded ",sound.parlour.files.size()," ready=",sound.parlour.available)
    var canvas:=CanvasLayer.new()
    add_child(canvas)
    # The HUD (on-screen controls and readings) gets a reference to the same farm. A
    # change to the barn can now appear on screen without copying its contents.
    hud.state=state
    hud.book=equipment.rack.book
    if interactive:
        state.water.weather_seed=randi() & 0x7fffffff
        state.garden.web=state.garden.Web.new()
        state.garden.census(state.water,state.minute)
        hud.bindings.load_profile("user://controls.cfg")
        hud.load_seeds()
        hud.book.load_preferences(hud.book.FILE)
    hud.clock=clock
    hud.cam=cam
    setup_time(canvas)
    tracking.shader=preload("res://render_3d/backspin.gdshader")
    tape_pass.material=tracking
    tape_pass.mouse_filter=Control.MOUSE_FILTER_IGNORE
    canvas.add_child(tape_pass)
    tape_pass.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    tape_pass.hide()
    canvas.add_child(hud)
    canvas.add_child(survey_map)
    survey_map.bindings=hud.bindings
    setup_pad()
    present(0.)
    print("READY | Permaculture Time | ",OS.get_name()," | ",DisplayServer.get_name())
    captured=OS.has_feature("editor") and "--capture" in OS.get_cmdline_user_args() and OS.get_environment("SHOT")!=""
    checking="--verify" in OS.get_cmdline_user_args()
    if not checking and not captured and DisplayServer.get_name()!="headless" and not "--capture" in OS.get_cmdline_user_args():
        start_files(Files.location())
        front_open()
    var trial_id:=OS.get_environment("MOSSBECK_SAVE_TEST").to_int()
    if checking and trial_id>0:verify_files(trial_id,"--read-saves" in OS.get_cmdline_user_args())
    elif checking:verify_release()
    elif captured:
        var test:="optics" if "--optics" in OS.get_cmdline_user_args() else "tour"
        if "--climb" in OS.get_cmdline_user_args():test="climb"
        if "--garden" in OS.get_cmdline_user_args():test="garden"
        if "--pace" in OS.get_cmdline_user_args():test="pace"
        if "--dig" in OS.get_cmdline_user_args():test="dig"
        if "--sun" in OS.get_cmdline_user_args():test="sun"
        if "--daylight" in OS.get_cmdline_user_args():test="daylight"
        if "--saves" in OS.get_cmdline_user_args():test="saves"
        if "--market" in OS.get_cmdline_user_args():test="market"
        if "--branches" in OS.get_cmdline_user_args():test="branches"
        if "--woods" in OS.get_cmdline_user_args():test="woods"
        if "--fell" in OS.get_cmdline_user_args():test="fell"
        if "--weather" in OS.get_cmdline_user_args():test="weather"
        if "--patch" in OS.get_cmdline_user_args():test="patch"
        if "--study" in OS.get_cmdline_user_args():test="study"
        if "--seed" in OS.get_cmdline_user_args():test="seed"
        if "--pin" in OS.get_cmdline_user_args():test="pin"
        if "--sky" in OS.get_cmdline_user_args():test="sky"
        if "--surfaces" in OS.get_cmdline_user_args():test="surfaces"
        if "--focus" in OS.get_cmdline_user_args():test="focus"
        if "--shed" in OS.get_cmdline_user_args():test="shed"
        if "--rotavator" in OS.get_cmdline_user_args():test="rotavator"
        var route:=load("res://tests/"+test+".gd") as Script
        var runner:=Node.new()
        runner.set_script(route)
        add_child(runner)

func _notification(what:int) -> void:
    if what==NOTIFICATION_WM_CLOSE_REQUEST:finish()
    if not is_node_ready():return
    if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
        last_play_usec=0
        pad_reset()
        leave_window()
    elif what==NOTIFICATION_WM_WINDOW_FOCUS_IN or (what==NOTIFICATION_APPLICATION_FOCUS_IN and get_window().has_focus()):
        return_to_window()

func _exit_tree() -> void:
    release_pointer()

func axis(left:Key,right:Key) -> float:
    return float(hud.bindings.pressed(right))-float(hud.bindings.pressed(left))

func finish(result:int=0) -> void:
    if closing:return
    end_mix_drag()
    if not captured and not checking and not safe_to_finish():
        release_pointer()
        return
    closing=true
    release_pointer()
    set_process(false)
    weather.drops.emitting=false
    weather.drops.process_material=null
    sound.rill.stop()
    sound.parlour.silence()
    for player:AudioStreamPlayer in sound.players.values():player.stop()
    for voice:AudioStreamPlayer in sound.sampler.voices:voice.stop()
    # The mixer drains in real time, even during fixed-frame captures.
    if DisplayServer.get_name()!="headless":
        var until:=Time.get_ticks_msec()+220
        while Time.get_ticks_msec()<until:
            await get_tree().process_frame
    get_tree().quit(result)

## Godot supplies delta in seconds since the previous frame. A special activity such
## as riding can finish its frame early with return. For ordinary farming, start
## reading at the freeze check below.
func _process(delta:float) -> void:
    var dt:=minf(delta,.10)
    # Once per frame, including the title screen, horse rides and interludes.
    if sound.parlour.available:
        if not captured and not checking and DisplayServer.get_name()!="headless":
            sound.score_tick(dt,hud.menu!="",away)
        hud.current_piece=sound.parlour.titles[sound.parlour.current]
    # Every activity, including riding and the Inspector timer, pauses
    # on the sheet. Discard wall time here to avoid a jump on return.
    if survey_map.visible:
        last_play_usec=0
        if not away:survey_map.tick(dt)
        return
    if courtship:
        last_play_usec=0
        if not away and courtship.step(dt):end_visit()
        return
    if hud.return_to_desk and hud.menu=="":
        # Watching construction, placing a pen or following an animal
        # hands control back to the map. Closing the sheet returns home.
        if hud.resting or clock.testing or hud.clean or hud.table or hud.kit or hud.packet>=0:
            district_end()
        else:
            hud.return_to_desk=false
            hud.menu="Estate"
            hud.hits.clear()
            if hud.trip:hud.trip.eye.make_current()
    sync_pointer()
    pad_frame(dt)
    spray.permitted=not clock.testing and hud.menu in ["","Riding","District"] and not away
    if not spray.permitted and spray.active:spray.clear()
    if hud.menu=="Chase":
        last_play_usec=0
        if not away:
            var run:=kennel.track
            var was_done:=run.finish
            kennel.chase(dt,(Vector2(axis(KEY_A,KEY_D),axis(KEY_W,KEY_S))+pad_move).limit_length())
            if not was_done and run.finish and not run.missed:
                state.ings.wins+=1
                changed=true
                sound.play("bloom")
        hud.queue_redraw()
        return
    if hud.menu=="Riding":
        last_play_usec=0
        if not away:
            var drive_input:=Vector2(axis(KEY_A,KEY_D),axis(KEY_W,KEY_S))+pad_move
            # A digital steering tap should not lift the throttle at
            # every bend. Keep the two pedals independent during a heat.
            if rides.cup.running:drive_input=drive_input.clamp(-Vector2.ONE,Vector2.ONE)
            else:drive_input=drive_input.limit_length()
            rides.handbrake=rides.id==Walk.Ings.QUAD and (hud.bindings.pressed(KEY_SHIFT) or rides.pad_brake)
            rides.tick(state,estate,grove,dt,drive_input)
            if rides.pay_signal:
                rides.pay_signal=false
                changed=true
                sound.play("bloom")
            if rides.ride_out:ride_end()
            present(dt)
            autosave(delta)
        hud.queue_redraw()
        return
    if hud.menu=="District":
        last_play_usec=0
        if not away:
            hud.trip.turn(Vector2(axis(KEY_LEFT,KEY_RIGHT),axis(KEY_UP,KEY_DOWN))*dt*540.)
            district_tick(dt,(Vector2(axis(KEY_A,KEY_D),axis(KEY_W,KEY_S))+pad_move).limit_length())
            autosave(delta)
        hud.queue_redraw()
        return
    if hud.table:
        last_play_usec=0
        if not away:
            var input:=Vector2(axis(KEY_A,KEY_D),axis(KEY_W,KEY_S))+pad_move
            var paid_before:=hud.drive!=null and hud.drive.paid
            hud.table_tick(dt,input.limit_length())
            if hud.drive and hud.drive.paid and not paid_before:changed=true
            if hud.roundup and hud.roundup.back_inside>1.24:finish_table()
        hud.queue_redraw()
        return
    if hud.dial>=0:
        last_play_usec=0
        hud.queue_redraw()
        return
    if hud.sky_site:
        cam.refresh(state,grove,0.)
        ranch.preview(state,grove,crops,hud.stock_kind,hud.plan_pin,hud.fence_choice,hud.site_turn,hud.site_roof,dt)
        hud.queue_redraw()
        last_play_usec=0
        return
    # The save-slot welcome screen can open before the title camera exists.
    if hud.welcome and vista and not away:front_tick(dt)
    if not away:hud.update_drill(dt)
    if hud.visit:
        last_play_usec=0
        var v:=hud.visit
        if not away and v.talking():v.tutor_tick(dt)
        if not away and hud.surveying():
            var walk:=(Vector2(axis(KEY_A,KEY_D),axis(KEY_W,KEY_S))+pad_move).limit_length()
            v.turn(Vector2(axis(KEY_LEFT,KEY_RIGHT),axis(KEY_UP,KEY_DOWN))*dt*585.)
            if v.tick(dt,walk,cam.pad_sprint or hud.bindings.pressed(KEY_SHIFT)):
                sound.play("bloom")
            if v.obstruction:cam.pad_sprint=false
        sound.sync(dt,0.,0.,0. if v.airborne else v.speed.length(),1,away or not hud.surveying(),false,0.)
        hud.queue_redraw()
        return
    if hud.menu=="Valley":
        last_play_usec=0
        if not away:
            var motion_input:=(Vector2(axis(KEY_A,KEY_D),axis(KEY_W,KEY_S))+pad_move).limit_length()
            var running:=cam.pad_sprint or hud.bindings.pressed(KEY_SHIFT)
            hud.ramble.loudness=0.
            hud.ramble.stop_animals=clock.paused
            hud.ramble.update(dt,motion_input,running)
            if not hud.ramble.journal and not clock.paused:
                var footfall:=motion_input.length()*(.68 if running else .25)
                var observer:=hud.ramble.pos+V.Reach.ORIGIN
                if hud.ramble.seated:footfall=0.
                estate.neighbours.wood.noise=footfall
                estate.neighbours.wood.update(state.parish,observer,state.day(),state.minute,dt)
                estate.nature(state,observer,dt,footfall)
            if hud.ramble.edge_contact:cam.pad_sprint=false
            if V.Reach.apron(hud.ramble.pos+V.Reach.ORIGIN)>=0.:
                ramble_close()
                return
            if not hud.ramble.journal:autosave(delta)
        hud.queue_redraw()
        return
    if fresh_load:
        # Refresh all visible caches before accepting live movement. Time
        # spent in a dialog or with the app closed is never farm time.
        fresh_load=false
        cabbage_lift.reset()
        last_play_usec=0
        motion.last_tick=-1
        last_tick=-1
        sky_direction=Vector3.ZERO
        present(0.)
        hud.queue_redraw()
        return
    var freeze:=away or hud.menu!="" or clock.confirm or hud.growing
    if freeze and dragging=="trim" and trimmer.cutting.tool==trimmer.Cut.SAW:
        dragging=""
        trim_frame(0.)
    if hud.growing:growth_frame(dt)
    # Movement is bounded for collision safety. The clock uses the full
    # interval between active frames, even on a slower display.
    var now:=Time.get_ticks_usec()
    var play_dt:=delta if captured or checking else ((now-last_play_usec)*1e-6 if last_play_usec else 0.)
    last_play_usec=0 if freeze else now
    if hud.menu=="Village" and not away:village_tick(dt)
    if not freeze:
        hud.tip_left-=dt
        hold-=dt
        cam.movement=(Vector2(axis(KEY_A,KEY_D),axis(KEY_W,KEY_S))+pad_move).limit_length()
        if captured or checking:cam.movement=test_move
        if not cam.hud_hold or cam.overhead():
            cam.drag(Vector2(axis(KEY_LEFT,KEY_RIGHT),axis(KEY_UP,KEY_DOWN))*dt*415.,true,false)
        cam.keyboard_sprint=cam.kind!=Cam.Kind.LENS and hud.bindings.pressed(KEY_SHIFT)
        walk_frame(dt)
        if dragging=="work":work()
        trim_frame(dt)
        var last_stamps:=state.stamps
        var previous_notes:=state.garden.journal
        var pending:=state.orders.size()
        var blocked_count:=state.blocked
        # There are two ways to finish an order. Here we watch somebody walk to it.
        # During a time experiment the simulation can complete it in larger steps.
        # Tell the clock which path is active so one job never gets done twice.
        var live:=not clock.testing and cam.overhead() and pending>0
        if live:
            if not clock.paused:
                state.work_frame(dt,cam.on_field() and state.farmer_for_job())
                if pending!=state.orders.size():changed=true
        elif not clock.testing and state.live_actor:state.end_work()
        var escapes:=state.holding.fields.escaped()
        # This is where an ordinary frame hands elapsed time to the farm. Follow
        # update() in sim/timeline.gd to find the rate controls and the path for
        # replaying a forecast.
        clock.dragging_strip=dragging=="scrub"
        clock.update(play_dt,wake if hud.resting else -1,live)
        if state.blocked>blocked_count:hud.toast("Job skipped   ·   Check the path and water supply")
        elif pending>0 and state.orders.is_empty() and not clock.reverse and not clock.waiting:
            hud.toast("Field work complete")
            sound.play("stake")
        after_seek()
        if not clock.testing and state.holding.fields.escaped()>escapes:
            hud.toast("Outside the fence!   ·   F9 → Build → Round up")
        if previous_notes!=state.garden.journal and not clock.waiting and not clock.reverse:celebrate(previous_notes)
        if state.stamps!=last_stamps and not clock.testing:
            sound.play("bloom")
            hud.toast("In the journal   ·   "+state.last_stamp)
        if selecting and not clock.waiting:
            clock.confirm=true
            selecting=false
        if hud.resting and state.minute>=wake:
            if hud.watching_build:hud.toast("Home ready   ·   Check the animals under Build")
            command("wake")
        present(dt)
        autosave(play_dt)
    if hud.quiet_garden and (clock.testing or not hud.clean or hud.menu!=""):
        hud.quiet_garden=false
        hud.clean=false
    sound.hush=lerpf(sound.hush,25. if hud.quiet_garden else 0.,1.-exp(-dt))
    var report:=sound.calendar(dt,state.minute,clock.waiting or dragging=="scrub" or clock.reverse,clock.speed()>16,freeze)
    if report!="":
        hud.turn_text=report
        hud.turn_left=8.
    if freeze:
        hud.scan_down=false
        hud.scan_tick(0.)
    if not freeze:hud.turn_left=maxf(0.,hud.turn_left-dt)
    sound.flow(dt,rills.centre,rills.strength,1. if freeze else cam.view)
    # A running jump keeps its horizontal speed until landing. Only boots
    # touching the ground should make footsteps, including on raised paths.
    var grounded:=V.river_depth(state.player)<.12 and not (cam.feet.airborne or cam.climbing or cam.clamber>0. or cam.overhead())
    sound.sync(dt,sky_rain*(1.-weather.snowing),cam.view,state.pace.length() if grounded else 0.,mini(16,clock.speed()),freeze,cam.indoors,weather.dusk)
    sound.time_music(dt,clock.preview_count,clock.testing,freeze)
    sound.pulse(dt,clock.testing,freeze)
    hud.queue_redraw()

## Bring the camera, tools, characters, light and HUD into line with the current farm.
## A time jump can call this with zero elapsed seconds. Avoid giving out food or
## payment from a drawing or animation callback.
func present(dt:float) -> void:
    var w:=state.water
    var p:=state.player
    time_view(dt)
    if cam.overhead():
        if not Walk.Ings.owns(p):cam.change(Cam.Kind.WALK,state)
        else:cam.focus=Walk.Ings.within(cam.focus)
    grove.age_trees(state,floori(clock.display_time()))
    cam.refresh(state,grove,dt)
    stock_sight.aim(cam,grove.flocks,ranch.groups,ranch.nursery,estate.neighbours.animals,estate.outer_fields.flock)
    survey.fresh=false
    var outdoors:=not V.Reach.plot(p)
    if not clock.testing and (not outdoors or cam.sample_hit):survey.scan(cam,state,grove,dt)
    if survey.covered:cam.sample_hit=false
    if hud.scan_tick(dt):
        changed=true
        sound.play("bloom")
    bedding.sync(state.garden.flora,clock.sprouts.minute(state.minute))
    hud.reader.update(cam,state,crops,bedding,cam.animal_kind<0 and cam.kind==Cam.Kind.LENS and cam.lens>.58 and hud.menu=="" and not hud.visit and not clock.testing,dt)
    update_bed_preview()
    var overhead:=cam.overhead()
    var planning:=cam.kind==Cam.Kind.PLAN
    var lens:=cam.kind==Cam.Kind.LENS
    var cut:=planning and not hud.plain and hud.layer==3
    hud.site_valid=false
    var centre:=cam.focus if overhead else p
    estate.quality(hud.high)
    # The lens, drone and map are not additional observers. Only physical
    # footsteps, engines and working tools disturb a resident animal.
    var live_wildlife:=not away and not clock.testing and not clock.confirm and not clock.waiting and not hud.growing and not rides.reversing and (hud.menu=="Riding" or (hud.menu=="" and not clock.paused))
    var footfall:=clampf(state.pace.length()*.102,0.,.76)
    if rides.id>=0:
        footfall=clampf(.11*absf(rides.speed),.03,.78) if rides.id==Walk.Ings.HORSE else clampf(.55+.042*absf(rides.speed),.55,1.)
    elif dragging=="trim" and trimmer.cutting.tool in [trimmer.Cut.SAW,trimmer.Cut.TRIM,trimmer.Cut.CLIP]:footfall=1.
    elif trimmer.timber.falls.size()>0 and trimmer.timber.falls[-1].clock<1.45:footfall=1.
    elif equipment.swing>.05:footfall=maxf(footfall,.44)
    wildlife.live_dt=dt if live_wildlife else 0.
    estate.trail.loudness=footfall
    estate.wildlife_hold=not live_wildlife
    estate.neighbours.hold_wood=not live_wildlife
    estate.neighbours.wood.noise=footfall
    estate.update(state,centre,cam.forward(),overhead,dt,clock.paused and hud.menu!="Riding")
    estate.nature(state,p,wildlife.live_dt,footfall)
    # The reticle uses the middle of the screen on foot. In Ponder the pointer can
    # move independently. Both paths produce a ground position for the same planting
    # preview.
    var subject:=cam.aim
    if hud.packet>=0 and cam.kind==Cam.Kind.WALK and cam.view<.02:
        var spot:=cam.pick(get_viewport().get_visible_rect().size*.5,state)
        if spot.is_finite() and (spot-p).dot(cam.forward())>.05:
            subject=p+(spot-p).limit_length(2.85)
            cam.aim=subject
            hud.site_valid=true
    if planning and (hud.brush or (hud.layer==2 and not hud.plain)) and cam.view>.98 and hud.clicked(hud.pointer)=="" and hud.get_rect().has_point(hud.pointer):
        var point:=cam.pick(hud.pointer,state,hud.brush==4)
        if point.is_finite():
            subject=point
            hud.site_valid=true
    if planning and hud.brush>=6:subject=V.position_of(V.cell(subject))
    hud.aim_point=subject
    if overhead or not cam.on_field():hud.context=""
    elif V.inside(p):hud.context="house"
    elif V.at_rack(p):hud.context="shed"
    elif p.distance_to(V.WELL)<1.55 or p.distance_to(V.BUTT)<1.32:hud.context="water"
    else:hud.context=""
    garden_view(subject,planning,cut)
    hud.book.edge=trimmer.cutting.tool
    equipment.rack.arrange(state)
    var can_pick:=hud.context=="shed" and cam.kind==Cam.Kind.WALK and cam.view<.02 and cam.clamber==0.
    hud.target=equipment.rack.under_sight(cam,state) if can_pick else 0
    equipment.rack.hover(hud.target)
    hud.climb_hint=""
    if not overhead and cam.kind==Cam.Kind.WALK:
        if cam.climbing:hud.climb_hint="Space    Climb down"
        elif cam.clamber==0. and cam.feet.pull==0.:
            var nearby:=cam.near_tree(state,grove)
            if nearby.is_finite():hud.climb_hint="Space   Climb   ·   "+state.tree_label(nearby)
            else:
                var step:=cam.feet.find_hold(state,grove,cam.heading(),true)
                if step:
                    var key:="Space again" if cam.feet.airborne else "Space twice"
                    hud.climb_hint=key+"    Climb "+cam.feet.Steps.NAMES[step]
    if outdoors and not overhead:hud.climb_hint=estate.hint(state)
    hud.boundary_tick(dt)
    if not overhead and hud.menu=="" and not clock.testing:
        var here:=local_hint()
        if here!="":hud.climb_hint=here
    var swimming:=rides.id<0 and not rides.bus.riding and cam.on_field() and V.river_depth(p)>=V.SWIM
    if not away and not clock.testing and hud.menu=="":rides.grace=maxf(0.,rides.grace-dt)
    if not overhead and hud.menu=="":
        if swimming:hud.climb_hint="Swimming   ·   Steer towards the shallows"
        if rides.grace>0. and state.trailer.lost:hud.climb_hint="Quad underwater   ·   "+("D-pad left" if hud.pad_active else "Z")+"   Rewind"
    farmer.visible=not cam.hidden
    cabbage_lift.restore_pose()
    farmer.move_to(p,state.pace,0. if state.live_actor==1 and clock.paused else dt)
    if (state.held or trimmer.cutting.tool or state.holding.barrow.pushing or state.holding.barrow.carried or cabbage_lift.busy()) and cam.kind==Cam.Kind.WALK and cam.on_field():
        farmer.rotation.y=cam.yaw
    motion.advance(dt,clock)
    motion.helper(mate,clock)
    var resting_pose:=not state.held and not state.holding.barrow.carried and not cabbage_lift.busy() and not state.holding.barrow.pushing and not trimmer.cutting.tool and not cam.climbing and not cam.feet.airborne and cam.kind==Cam.Kind.WALK and rides.id<0
    farmer.condition(state.common.build(Walk.Common.FARMER),state.holding.energy,resting_pose)
    mate.condition(state.common.build(Walk.Common.NELL),state.stamina,true)
    extra_hand.sync(state,absf(motion.step_time),cut)
    frame_elapsed+=dt
    equipment.sync(state,cam,farmer,mate,dt,hud.layer,motion.activity)
    climbing_rig.sync(farmer,cam,grove,state.garden.stage(0)==5,planning and (hud.layer==2 or hud.brush>=6))
    lane.call_in.sync(state,mate,clock.fraction(),cut)
    grove.lane_walkers=lane.call_in.visit.at_gate if state.garden.rules.neighbours() else PackedVector2Array()
    lane.idle(dt,state)
    var place:=destination()
    if place!="" and (not lane.call_in.visit.together or place not in ["Mabel","Kit"]):
        hud.climb_hint="E    "+str(hud.PROMPTS[place])
    for person:Node3D in lane.people:person.visible=state.garden.rules.neighbours()
    picking.update_pick(dt,farmer,cam)
    # Only an eye-level walk has a body. A short chase boom, microscope,
    # tree grip or overhead transition should never sprout a second rig.
    if not swimming and cam.hidden and (cam.first or cam.indoors) and cam.kind==Cam.Kind.WALK and cam.lens<.03 and cam.lift<.02 and not cut and cam.clamber==0. and cam.feet.pull<=0.:
        boots_view.condition(farmer.trained,state.holding.energy)
        boots_view.pose(farmer.position,cam.yaw,cam.pitch,state.pace,dt,state.held,cam.feet.airborne,sin(equipment.swing*PI))
        if equipment.lever.visible and state.held>0:boots_view.grip(equipment.lever,state.held)
    else:boots_view.hide()
    hud.cart_route=Vector2.INF
    hud.cart_blocked=false
    yard_target()
    if hud.crew_open:
        hud.crew_hand=""
        if cabbage_lift.busy():hud.crew_hand=["","Pulling up a cabbage","Lifting a cabbage","Setting a cabbage down","Giving to Mabel"][cabbage_lift.action]
        elif trimmer.cutting.tool:hud.crew_hand=trimmer.cutting.NAMES[trimmer.cutting.tool]
        elif dragging=="work" and state.held:hud.crew_hand=["","Digging","Raking","Hoeing","Rotavating","Watering"][state.held]
    trimmer.visible=not cut
    trimmer.timber.sync(state,trimmer.cutting,dt if hud.menu=="" and not away and not clock.testing else 0.,clock.sprouts)
    trimmer.sync(state,cam,farmer,dt)
    if boots_view.visible and trimmer.handle.visible:
        boots_view.grip(trimmer.handle,0,trimmer.grasps())
    yard_rig.sync(state,cam,farmer,boots_view,dt,cut)
    var hands_free:=not cut and not swimming and rides.id<0 and not rides.bus.riding and not cam.climbing and cam.clamber<=0. and not state.held and not trimmer.cutting.tool and not state.holding.barrow.pushing
    cabbage_lift.sync(farmer,boots_view,cam,state.holding.barrow.carried,state.holding.barrow.fallen,dt if not away and hud.menu=="" else 0.,hands_free,yard_rig)
    # Draw the selected sky even after mouse-up. Rain and soil can take
    # several frames to replay, but the sun must never jump backwards.
    var display_time:=clock.display_time()
    var display_minute:=floori(display_time)
    var wet:=state.rain() if display_minute==state.minute else state.shower_at(display_minute)/315.
    var air:=w.climate.at(display_minute,w.weather_seed)
    var clouds:=maxf(wet,air.cloud*.88)
    for lead:int in [4,12,24]:clouds=maxf(clouds,state.shower_at(display_minute+lead)*.0027)
    # Hold light only for rapid sweeps through many noons and midnights.
    var scrubbing:=dragging=="scrub"
    var live_sky:=(scrubbing and follow_sun_drag()) or (clock.waiting and clock.show_target)
    var catching_up:=clock.waiting and clock.forecast_from>=0
    hud.fixed_light=clock.testing and ((clock.fast>0 and not clock.paused) or (not live_sky and (catching_up or scrubbing)))
    if not hud.fixed_light or sky_direction.is_zero_approx():
        cloud=clampf(clouds,0.,1.)
        sky_rain=wet
        sky_direction=state.sun_at(display_time)
    weather.seasons(air,w.snow,motion.weather,dt,hud.fixed_light)
    var eye_at:=rides.eye.position if hud.menu=="Riding" else cam.position
    weather.sync(sky_rain,cloud,eye_at,cam.view)
    var inside:=cam.indoors or V.Reach.indoors(p) or (p-Walk.Ings.CHAPEL).abs().x<7.65 and absf(p.y-Walk.Ings.CHAPEL.y)<6.47
    weather.shafts(sky_direction,eye_at,cam.view,inside,scrubbing or clock.waiting or clock.reverse,dt)
    spadeful.sync(w,p,state.minute,0. if away or hud.menu!="" else dt,hud.high,
        not overhead and not inside and not cut and rides.id<0 and not clock.testing)
    # At macro magnification a single straw can eclipse the entire cut.
    var close_field:=lens and cam.macro and cam.sample_hit and not V.Reach.plot(cam.aim) and not hud.spade_sample().is_empty()
    field_cover.sync(state.outer,w,centre,close_field)
    estate.precinct.crop.visible=not close_field
    if estate.fields:estate.fields.visible=not close_field
    contact.sync(w.earth,centre,dt,hud.high,clock.testing or dt<=0.)
    weather.flakes.visible=weather.flakes.emitting and not inside and cam.view<.8
    weather.flakes.speed_scale=motion.rain_speed
    weather.daylight(sky_direction)
    grove.lanterns.sync(weather.dusk)
    weather.drops.visible=weather.drops.emitting and not inside and cam.view<.8
    weather.drops.speed_scale=motion.rain_speed
    ranch.visible=not cut
    var pace:=minf(3.,sqrt(float(clock.speed())))
    pip.visible=not cut
    pip.sync(state,grove,maxf(0.,motion.step_time))
    ranch.sync(state,grove,dt*pace if hud.menu=="" and not clock.waiting and not clock.paused else 0.)
    var figure:=1.+.30*cam.view*smoothstep(14.,44.,cam.altitude)
    for man:Walker in ranch.workers:
        if man:man.scale=Vector3.ONE*figure
    for group:Array in ranch.groups:
        for animal:Node3D in group:
            if not animal.has_meta("size"):animal.set_meta("size",animal.scale)
            var original:Vector3=animal.get_meta("size")
            animal.scale=original*figure
    stock.visible=not cut
    stock.in_vehicle=rides.id>=0
    stock.sync(state,dt if hud.menu=="" and not clock.waiting else 0.,cam.overhead())
    wildlife.herding=stock.gather
    wildlife.sync(motion,sky_rain,cam.view,cam.position,state.garden,state.sun_direction().y)
    land.water.set_shader_parameter("beck_pressure",state.story.pressure*.01 if state.story.active else 0.)
    stock.orchard_visit(state,cam.lens)
    grove.meadow_mat.set_shader_parameter("feet",state.player)
    grove.meadow_mat.set_shader_parameter("farm_time",motion.weather)
    land.ground.set_shader_parameter("farm_time",motion.weather)
    land.water.set_shader_parameter("farm_time",motion.weather)
    var filter_layer:=cam.overlay()
    var intensity:=cam.lens*.88 if filter_layer>=0 else 0.
    grove.meadow_mat.set_shader_parameter("aerial",maxf(cam.view,intensity))
    var examining:=lens and cam.macro and cam.sample_hit and not w.life.recent(cam.aim,state.minute,.34).is_empty()
    grove.meadow_mat.set_shader_parameter("spade_focus",cam.aim if examining else Vector2(-999.,-999.))
    grove.meadow_mat.set_shader_parameter("storm",cloud)
    grove.reveal(cut,cam.focus)
    grove.panels.visible=state.home.panels
    grove.wand.visible=state.home.lightning
    mate.visible=true
    if cut:
        if state.helper.distance_to(cam.focus)<10.:
            mate.visible=false
        if state.player.distance_to(cam.focus)<10.:farmer.visible=false
    equipment.visible=not cut
    wildlife.visible=not cut and hud.context!="shed"
    marks.visible=not cut
    rills.visible=not cut
    marks.sync(state,subject,cam.view,frame_elapsed,V.Reach.plot(centre) and not hud.clean and not lens and not cam.indoors and (cam.on_field() or overhead) and cam.kind!=Cam.Kind.BIRD)
    if (trimmer.cutting.tool or state.held==4 or hud.packet>=0 or state.holding.barrow.pushing or state.holding.barrow.carried or cabbage_lift.busy() or barrow_action in ["pull_head","recover"]) and not overhead:marks.cursor.visible=false
    if planning and (hud.brush==4 or hud.brush>=6 or hud.following):marks.cursor.visible=false
    marks.flows.visible=not hud.clean and ((planning and cam.view>.62 and hud.layer<2) or filter_layer==1)
    flow_time-=dt
    var updated:=last_tick!=clock.changed or changed
    if updated or survey.fresh or last_mode!=state.mode:
        land.map_data(w,state.survey,state.mode!=Walk.Mode.FARM)
        last_mode=state.mode
    if updated:
        land.sync(w)
        last_tick=clock.changed
        changed=false
    if flow_time<0. or updated:
        flow_time=.12
        marks.draw_streams(state,motion.weather)
        rills.measure(state)
    rills.animate(state,cam.view,motion.weather)
    land.survey(cam.view if planning and not hud.plain else intensity,hud.layer if planning else filter_layer,cam.focus)
    grove.meadow_mat.set_shader_parameter("tracks",land.traces)
    land.parcel.sync(state,cam.focus,cut and cam.view>.4)
    land.water.set_shader_parameter("storm",sky_rain)
    forecast_errands(0. if away else dt)
    spray.high=hud.high
    spray.permitted=not clock.testing and not away and hud.menu in ["","Riding","District"]
    spray.tick(dt,state.water,weather.breeze)
    if not away and not clock.testing and not rides.reversing and (hud.menu=="Riding" or (hud.menu=="" and not clock.paused)):
        if not rides.bus.riding:rides.bus.run(dt,state.player)
        rides.traffic.run(dt,state,rides.id,estate.precinct.at)
    rides.club.sync(state.player,dt,state.minute,rides.golf.playing)
    var near_links:=p.x>50. and p.x<535. and p.y> -218. and p.y<115.
    if near_links:state.turf.update(state.minute,w.weather_seed,state.forced)
    land.fells.set_shader_parameter("dry_links",state.turf.straw if near_links else 0.)
    rides.club.morning(near_links and state.turf.running)
    if swimming:farmer.swim(V.Reach.waterline(p),state.pace.length())
    rides.display(state,farmer,estate,grove,dt)
    rides.fading=move_toward(rides.fading,0.,dt)
    tape_pass.visible=rides.reversing or rides.fading>0.
    if tape_pass.visible:
        var strength:=minf(1.,.35+rides.rewind_time*6.) if rides.reversing else rides.fading/.26
        tracking.set_shader_parameter("amount",strength)
        tracking.set_shader_parameter("spool",rides.rewind_time+(.26-rides.fading if not rides.reversing else 0.))
    var viewpoint:=rides.eye if hud.menu=="Riding" else cam
    rides.bus.sightline(viewpoint.position,V.point(state.player,1.25))
    kennel.visible=not cut
    kennel.everyday(state,grove,dt if hud.menu in ["","Riding"] else 0.,hud.menu=="Riding")
    # Pip can investigate the soil, but his muzzle should not fill the
    # entire microscope. This changes visibility only, never his path.
    if examining and kennel.at.distance_squared_to(cam.aim)<1.96:kennel.pip.hide()
    if rides.id>=0 or rides.bus.riding or rides.golf.playing:
        boots_view.hide()
        marks.hide()

## The --verify launch option runs a short playthrough in the exported game. The
## separate tests folder is left out of the app.
func verify_release() -> void:
    await get_tree().process_frame
    state.mark(Vector2(2,-5))
    var start:=state.snapshot()
    command("trial")
    var ok:=true
    if DisplayServer.get_name()=="headless":clock.seek(214)
    else:
        await RenderingServer.frame_post_draw
        var strip:=hud.track
        var start_pin:=strip.position+Vector2(0,18)
        var click:=InputEventMouseButton.new()
        click.position=start_pin
        click.shift_pressed=true
        click.button_index=MOUSE_BUTTON_LEFT
        click.pressed=true
        get_window().push_input(click,true)
        var slide:=InputEventMouseMotion.new()
        slide.button_mask=MOUSE_BUTTON_MASK_LEFT
        slide.shift_pressed=true
        slide.relative=Vector2(214.25,0)
        slide.position=start_pin+slide.relative
        get_window().push_input(slide,true)
        ok=clock.track_span()==clock.YEAR and dragging=="scrub" and absf(clock.goal-214.25)<.01 and clock.show_target
        click.position=slide.position
        click.pressed=false
        get_window().push_input(click,true)
        ok=ok and dragging=="" and clock.paused
        print("CHECK ", "PASS" if ok else "FAIL", " fresh pin drag in release")
    while clock.waiting:await get_tree().process_frame
    ok=ok and state.water.balance_error()==0 and state.flag_peak>100000 and state.water.butt==240000
    var prev:=state.snapshot()
    clock.seek(154)
    while clock.waiting:await get_tree().process_frame
    clock.seek(214)
    while clock.waiting:await get_tree().process_frame
    ok=ok and prev==state.snapshot()
    command("pin")
    while clock.waiting:clock.seek_step()
    command("trial")
    ok=ok and clock.confirm
    command("yes")
    ok=ok and start==state.snapshot()
    ok=ok and clock.speed()==1
    var start_minute:=state.minute
    var start_fraction:=clock.fraction()
    clock.update(60.)
    ok=ok and state.minute==start_minute+1 and is_equal_approx(clock.fraction(),start_fraction)
    state.minute=1440
    clock.paused=true
    present(0.)
    ok=ok and weather.moon.visible and not weather.sun.visible and grove.lanterns.level>.99
    ok=ok and Garden.cards.size()==33
    for card:Garden.Card in Garden.cards:
        ok=ok and ResourceLoader.exists("res://art/crops/"+card.id+".glb")
    ok=ok and state.grow(Garden.ids["broad_bean"],V.TREE+Vector2(-1.16,1.79),1,true)
    ok=ok and state.grow(Garden.ids["daikon"],V.TREE+Vector2(.66,1.79),1,true)
    present(0.)
    ok=ok and crops.models.size()==2 and state.garden.harvest(0)==27 and state.garden.basket[0]==27
    var before_outlook:=state.snapshot()
    command("trial")
    clock.days(30)
    while clock.waiting:clock.seek_step()
    ok=ok and clock.estimated() and state.garden.stage(1) in [1,2] and state.water.balance_error()==0
    command("pin")
    while clock.waiting:clock.seek_step()
    command("trial")
    command("yes")
    ok=ok and state.snapshot()==before_outlook and clock.events.entries.is_empty()
    command("bird")
    command("north")
    ok=ok and cam.altitude==56. and cam.forward().y>.999
    command("bird")
    ok=ok and wildlife.heads.size()==13 and wildlife.hooves.size()==52
    for head:Node3D in wildlife.heads:ok=ok and is_instance_valid(head)
    clock.paused=false
    clock.rate=clock.RATES.size()-1
    var start_motion:=motion.activity
    present(.05)
    ok=ok and motion.activity-start_motion>.19 and motion.gain<=4.
    var ctrl:=InputEventKey.new()
    ctrl.keycode=KEY_CTRL
    ctrl.pressed=true
    _unhandled_input(ctrl)
    ok=ok and cam.hud_hold
    ctrl.pressed=false
    _unhandled_input(ctrl)
    ok=ok and not cam.hud_hold
    print("CHECK ", "PASS" if ok else "FAIL", " timeline, water, cancel, real time, moonlight, plant book, orchard harvest, flock, Control, compass and 30-day forecast rollback")
    travel(V.WAGON-Vector2(0,1.83))
    # Settle the overhead transition before testing an on-foot interaction.
    present(1.)
    interact()
    ok=ok and hud.place=="Garage"
    command("load_stack")
    ok=ok and state.trade.cart[0]==27
    command("depart")
    command("skip")
    ok=ok and hud.place=="Market"
    await get_tree().process_frame
    command("sell_one")
    command("close")
    command("skip")
    ok=ok and state.trade.pennies==2 and state.trade.cart[0]==26 and cam.current and hud.menu==""
    print("CHECK ", "PASS" if ok else "FAIL", " load, travel, market, sale and return")
    finish(0 if ok else 2)

# A packaged build can exercise the real save path in two processes. Only
# use a numbered verification subdirectory, never the player's slots.
func verify_files(run:int,reading:bool) -> void:
    var root:=Files.location().path_join(".test-"+str(run))
    print("TEST FARM ",root)
    if not reading and DirAccess.dir_exists_absolute(root):
        finish(2)
        return
    start_files(root)
    clock.paused=true
    var ok:=true
    if not reading:
        state.minute=627
        clock.remainder=.59
        travel(Vector2(1,15.5))
        cam.first=true
        cam.yaw=.35
        state.trade.accept(0)
        # This save fixture needs a harvestable cabbage after a year.
        # Unprepared turf now competes through the seedling stage.
        hud.no_dig=true
        ok=state.grow(20,Vector2(1,12),0,true,true) and state.garden.harvest(0)==25
        ok=ok and state.compost_left()==5
        ok=ok and save_present("one")
        command("trial")
        clock.days(365)
        while clock.waiting:clock.seek_step()
        command("trial")
        command("yes")
        ok=ok and not clock.testing and state.garden.stage(1)==5
        state.trade.move_stock(state.garden,0,1,0,8)
        state.trade.move_stock(state.garden,0,2,0,10)
        state.trade.sell(0,3)
        ok=ok and safe_to_finish()
    else:
        ok=hud.welcome and files.latest=="resume"
        if ok:
            await get_tree().process_frame
            command("continue_farm")
            await get_tree().process_frame
            ok=hud.menu=="" and state.trade.pennies==6 and state.trade.barn[0]==8 and state.trade.cart[0]==7
            ok=ok and state.minute==526227 and clock.seconds()==35 and cam.first and is_equal_approx(cam.yaw,.35)
            ok=ok and state.garden.stage(1)==5 and state.player==Vector2(1,15.5) and state.water.balance_error()==0
    print("FARM DIGEST ",Files.digest(state.snapshot()).hex_encode())
    if reading and ok:
        ok=load_present("before") and state.minute==627 and state.garden.stage(1)==0
        ok=ok and hud.no_dig and state.compost_left()==5 and state.water.treatment[V.cell(Vector2(1,12))]==state.water.patch.MULCH
        ok=ok and load_present("after") and state.minute==526227 and state.trade.pennies==0
        ok=ok and load_present("one") and state.garden.basket[0]==25 and state.minute==627
    print("CHECK ", "PASS" if ok else "FAIL", " farm ", "reload" if reading else "write")
    finish(0 if ok else 2)
