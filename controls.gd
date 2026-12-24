extends "res://front_door.gd"
# The dial is in shortcut order. The stored IDs also index saved scans,
# so advance the dial position and leave the IDs alone.
func cycle_lens(step:int) -> void:
    var slot:=Cam.DIAL.find(cam.optic)
    select_lens(Cam.DIAL[posmod(slot+step,Cam.DIAL.size())])

func select_lens(index:int) -> void:
    if cam.kind!=Cam.Kind.LENS:return
    var count:=Cam.OPTICS.size()
    cam.choose_optic(posmod(index,count))
    survey.direction=Vector3.INF
    survey.last=-1.
    sound.play("brass")

func finish(_code:int=0) -> void:pass
# Back dismisses one layer. Keep destructive decisions (time, saves,
# construction) inside their existing confirmation and cancellation paths.
func step_back() -> void:
    dragging=""
    hud.scan_down=false
    if hud.table:finish_table()
    elif hud.growing:end_growth()
    elif hud.menu=="Valley":
        var trail:=hud.ramble
        if trail.journal or trail.town:
            trail.journal=false
            trail.town=false
            hud.hits.clear()
        elif trail.seated:trail.interact()
        elif trail.binoculars:trail.binoculars=false
        elif trail.kit:trail.equip(0)
        else:ramble_close()
    elif hud.menu=="Plants" and hud.log_open:plant_command("pages")
    elif hud.menu=="Holding" and hud.confirm_clear:hud.confirm_clear=false
    elif hud.menu=="Holding" and hud.yard_tab==7:household("yardtab1")
    elif hud.menu!="" or clock.confirm:action(KEY_ESCAPE)
    elif hud.resting:command("wake")
    elif hud.clean:hud.clean=false
    elif hud.readout:hud.readout=false
    elif hud.kit or cam.free_pointer:
        hud.kit=false
        cam.free_pointer=false
    elif cam.kind==Cam.Kind.LENS:command("lens")
    elif cam.overhead():
        if hud.brush or hud.packet>=0:
            hud.brush=0
            hud.packet=-1
            hud.no_dig=false
            hud.watch_cell=-1
        elif clock.testing:command("accept")
        else:cam.change(Cam.Kind.WALK,state)
    elif state.held or trimmer.cutting.tool or hud.packet>=0 or state.holding.barrow.pushing:choose(0)
    elif cam.climbing:action(KEY_SPACE)

func action(key:Key) -> void:
    if key==KEY_Q:
        step_back()
        return
    if hud.table:
        table_key(key)
        return
    if hud.menu=="Farmers":
        if key==KEY_ESCAPE:command("fit_back")
        elif hud.browsing_rails() and key in [KEY_LEFT,KEY_RIGHT]:
            command("rail_"+str(hud.rail+(-1 if key==KEY_LEFT else 1)))
        elif hud.fitting_dialog=="":
            if key==KEY_LEFT:command("fit_prev")
            if key==KEY_RIGHT:command("fit_next")
            if key==KEY_ENTER:command("fit_save")
        return
    if hud.menu=="Compost":
        if key in [KEY_ESCAPE,KEY_F9]:command("front_back")
        return
    if hud.menu=="Holding":
        if hud.sky_site and key==KEY_R:
            command("pen_right")
            return
        if hud.yard_tab==6 and key in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
            if state.holding.fields.index(hud.stock_kind)<0:
                var shift:=Vector2(int(key==KEY_LEFT)-int(key==KEY_RIGHT),int(key==KEY_UP)-int(key==KEY_DOWN))
                hud.plan_pin=(hud.plan_pin+shift).clamp(Vector2(-37,-37),Vector2(37,37))
                hud.plan_message=""
                hud.confirm_clear=false
                if hud.sky_site:cam.focus=hud.plan_pin
            return
        if key in [KEY_ESCAPE,KEY_F9]:household("front_back")
        return
    if hud.menu=="Bindings":
        if key==KEY_ESCAPE:command("front_back")
        return
    if hud.menu=="Start":
        if key==KEY_ESCAPE:command("front_back")
        elif key==KEY_ENTER:
            if hud.front=="home":command("continue_farm" if files.latest else "quick")
            elif hud.front=="confirm":command("front_yes")
            elif hud.front=="modes":command("enter_mode")
        elif key==KEY_F11:command("screen")
        elif key==KEY_M:command("sound")
        return
    if hud.menu=="Almanac":
        if key in [KEY_ESCAPE,KEY_J,KEY_F1]:command("close")
        elif key in [KEY_LEFT,KEY_RIGHT]:
            if hud.manual:command("page_next" if key==KEY_RIGHT else "page_last")
            else:command("leaf"+str(posmod(hud.leaf+(1 if key==KEY_RIGHT else -1),hud.TABS.size())))
        return
    if hud.menu=="Laptop":
        if key in [KEY_ESCAPE,KEY_J]:network_action("front_back")
        return
    if key==KEY_J and hud.menu=="" and hud.context=="house" and not clock.testing and not cam.overhead():
        hud.menu="Laptop"
        hud.news=""
        hud.hits.clear()
        return
    if hud.menu=="Exit failed":
        if key==KEY_ESCAPE:command("stay")
        elif key==KEY_ENTER:command("retry_exit")
        return
    if hud.menu=="Farms":
        if key==KEY_ESCAPE:
            if hud.file_action!="":command("cancel_file")
            else:command("back_file")
        if key==KEY_ENTER:
            if hud.file_action!="":command("file_ok")
            elif hud.welcome and files.latest!="":command("continue_farm")
        return
    if key==KEY_F5 and hud.menu=="" and not clock.confirm:
        command("farms")
        return
    if hud.menu=="Village":
        if key in [KEY_ESCAPE,KEY_F2]:village_action("close")
        elif key in [KEY_LEFT,KEY_RIGHT]:village_action("previous_goods" if key==KEY_LEFT else "next_goods")
        elif key in [KEY_SPACE,KEY_ENTER] and hud.place=="Ride":village_action("skip")
        return
    if clock.confirm:
        if key==KEY_ESCAPE:command("no")
        elif key==KEY_ENTER:command("yes")
        return
    if hud.menu=="Plants":
        plant_key(key)
        return
    if hud.menu=="Catalogue":
        handle_book_key(key)
        return
    if key==KEY_ESCAPE:
        command("menu" if hud.menu=="" else "close")
        return
    if key==KEY_F3 and hud.menu in ["","Forecast"]:
        command("forecast" if hud.menu=="" else "close")
        return
    if key==KEY_M:command("sound")
    if key==KEY_L:command("quality")
    if key==KEY_F11:command("screen")
    if hud.menu!="":
        if key in [KEY_J,KEY_F1]:command("almanac")
        return
    if cam.kind==Cam.Kind.LENS and key>=KEY_1 and key<=KEY_9:
        select_lens(Cam.DIAL[key-KEY_1])
        return
    if key==KEY_F9:command("yard")
    if key>=KEY_0 and key<=KEY_5:command("tool"+str(key-KEY_0))
    match key:
        KEY_J,KEY_F1:command("almanac")
        KEY_F4:ramble_open()
        KEY_F2:village_open("Neighbours")
        KEY_K:
            if state.holding.barrow.pushing and not clock.testing and cam.kind==Cam.Kind.WALK:pack_cabbages()
            else:plants_open()
        KEY_6:command("bed_method")
        KEY_H:hud.clean=!hud.clean
        KEY_G:command("lens")
        KEY_P:command("plan")
        KEY_B:command("bird")
        KEY_T:command("trial")
        KEY_BACKSPACE:command("pin")
        KEY_O:command("play")
        KEY_U:command("fast")
        KEY_I:command("gear")
        KEY_F:command("speed")
        KEY_C:command("digital")
        KEY_N:command("north")
        KEY_Y:command("back")
        KEY_Z:command("undo")
        KEY_X:cycle_lens(1)
        KEY_TAB:
            if not cam.overhead():
                cam.free_pointer=!cam.free_pointer
                dragging=""
                if not cam.free_pointer:hud.kit=false
        KEY_EQUAL,KEY_PLUS,KEY_KP_ADD:cam.zoom(-1.)
        KEY_MINUS,KEY_KP_SUBTRACT:cam.zoom(1.)
        KEY_V:
            if clock.testing:return
            cam.first=!cam.first
            cam.change(Cam.Kind.WALK,state)
        KEY_HOME:travel(V.SPAWN)
        KEY_F6,KEY_F7,KEY_F8:
            if state.mode==Walk.Mode.DEV:
                travel(V.SHED if key==KEY_F6 else (V.BARN if key==KEY_F7 else V.HOLLOW))
        KEY_SPACE:
            if cam.overhead():command("play")
            else:
                dragging=""
                previous_tip=Vector2.INF
                if clock.editable():
                    if state.holding.barrow.pushing:hud.toast("Park the wheelbarrow before climbing")
                    else:cam.jump(state,grove)
        KEY_R:
            if hud.resting:command("wake")
            elif hud.context=="house" and not cam.overhead() and not clock.testing:
                wake=state.minute+1440-posmod(state.minute-385,1440)
                hud.resting=true
                clock.rate=clock.RATES.size()-1
                clock.paused=false
        KEY_E,KEY_ENTER:interact()
func travel(p:Vector2) -> void:
    if clock.testing:return
    park_cart(false)
    cam.change(Cam.Kind.WALK,state)
    state.player=p
    state.pace=Vector2.ZERO
    cam.clamber=0.
    cam.climbing=false
    cam.feet=Cam.Travel.new()
    cam.doorway=-1.
    cam.distance=cam.follow_distance
    previous_tip=Vector2.INF
    dragging=""
    cam.yaw=0.
    cam.pitch=-.33
    farmer.rotation.y=0.
func interact() -> void:
    if not clock.editable():return
    if cam.kind==Cam.Kind.PLAN:
        if hud.brush<6:paint(cam.focus)
        elif hud.site_valid:paint(hud.aim_point)
        return
    if cam.overhead() or not cam.on_field():return
    if cam.kind==Cam.Kind.WALK and barrow_use():return
    if hud.at_wardrobe():
        hud.wardrobe_open(true)
        return
    if not clock.testing and state.held==0 and hud.packet<0:
        if state.player.distance_to(state.holding.BIN)<2.45:
            yard_open(2)
            return
        if state.player.distance_to(state.holding.HEARTH)<1.9:
            yard_open(3)
            return
    var place:=destination()
    if place!="":
        village_open(place)
        return
    if hud.context=="shed":
        if cam.kind!=Cam.Kind.WALK or not V.at_rack(state.player):return
        if hud.target==equipment.rack.BOARD:show_book()
        elif hud.target>0 and equipment.rack.models[hud.target-1].visible:take(hud.target)
        else:hud.toast("Aim at a tool or the list on the right wall")
    elif hud.context=="water":command("water")
    elif hud.context=="house":
        if not state.home_read:hud.toast("Field atlas studied   ·   +2 hours")
        state.home_read=true
        clock.remember(["atlas"])
        hud.menu="Water"
    elif state.held and cam.kind==Cam.Kind.WALK:work()
    elif cam.kind==Cam.Kind.WALK and (hud.packet>=0 or hud.crop_focus>=0):tend_by_hand()
    elif cam.kind==Cam.Kind.WALK:
        state.mark(cam.aim)
        clock.remember(["flag",cam.aim])
        hud.toast("Measuring here   ·   Rain follows the weather")
        sound.play("stake")
func work() -> void:
    if not clock.editable():return
    var tool:=state.held
    if tool==0 or not cam.on_field() or cam.kind!=Cam.Kind.WALK or hud.context!="":
        previous_tip=Vector2.INF
        return
    var tip:=cam.target(state)
    if tool==4 and state.mode==Walk.Mode.FARM and state.home.charge<state.home.PASS:
        hud.toast("Rotavator battery empty   ·   Check the laptop at home")
        return
    var continuous:=dragging=="work" and tool==4
    var start:=previous_tip if continuous else Vector2.INF
    var practice:=hold<=0.
    if not practice and (not continuous or not start.is_finite() or tip.distance_to(start)<.15):return
    if not grove.tool_clear(state.player,tip,tool==4) or not state.apply(V.cell(tip),tool,true,tip,start,practice):
        previous_tip=Vector2.INF
        hud.toast("Water stores empty" if tool==5 and state.water.butt+state.water.aquifer==0 else "Aim at open ground")
        return
    clock.remember(["tool",V.cell(tip),tool,tip,start,practice])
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
    if hud.brush==Garden.SPREAD:
        var empty:=state.orders.is_empty()
        if not clock.paint(id,Garden.SPREAD):
            hud.toast(state.spread_issue(id) if clock.editable() else "Pause or wait for the timeline")
            return
        hud.watch_cell=id
        if empty and not clock.testing:clock.paused=true
        hud.toast("Compost reserved   ·   "+("Press Play for Nell" if clock.paused else "Nell is on her way"))
        sound.play("stake")
        changed=true
        return
    if hud.brush>=6:
        if not hud.plain and hud.layer==3:return
        var reason:=blocked(V.position_of(id),Garden.species(hud.brush),true)
        if reason!="":
            hud.toast(reason)
            return
    var first:=state.orders.is_empty()
    var task:=hud.brush
    if task>=6 and hud.needs_compost(id):task+=Garden.BED_OFFSET
    if not clock.paint(id,task):
        if not clock.editable():hud.toast("Pause or wait for the timeline")
        elif not state.practicable(id):hud.toast("Choose clear ground away from structures")
        elif not state.known_plot(id,hud.brush):hud.toast("Survey that ground through the goggles first")
        elif state.orders.size()>=120:hud.toast("Queue full   ·   Play to finish some jobs")
        else:hud.toast("Already queued here")
        return
    if first and not clock.testing:clock.paused=true
    if hud.brush<6:
        var who:="Nell" if clock.testing or not cam.on_field() or not state.practicable(V.cell(state.player)) else "Farmer"
        var step:="Press Play" if clock.paused else "Working"
        hud.toast("%s   ·   %s   ·   %d queued   ·   %s"%[who,Walk.TOOLS[hud.brush],state.orders.size(),step])
    sound.play("stake")
    if hud.brush>=6:
        var help:="Press Play for Nell" if clock.paused else "Nell is on her way"
        hud.toast(Garden.cards[Garden.species(hud.brush)].title+" queued   ·   "+help)
var scrub_x:=0.
var scrub_start:=0.
var scrub_span:=0.
var scrub_badge:=false
var scrub_double:=false
var scrub_relative:=false
var scrub_origin_x:=0.
var scrub_origin_time:=0.

func scrub_precision(fine:bool) -> void:
    if fine:
        hud.last_fine_pointer=hud.pointer
        if clock.waiting:clock.show_target=true
    if fine==(hud.fine_step>0.):return
    # Keep the same instant on a modifier change, even during a long seek.
    # Accumulate from this origin so small mouse movements add up to days.
    scrub_relative=true
    scrub_origin_x=scrub_x
    scrub_origin_time=clock.selected_time()
    hud.fine_step=1. if fine else 0.

func follow_sun_drag() -> bool:
    return hud.fine_step>0. or scrub_badge

func start_scrub(x:float,fine:bool,twice:bool,badge:bool=false) -> void:
    var r:=hud.track
    if r.size.x<=0.:return
    dragging="scrub"
    scrub_x=x
    scrub_start=x
    scrub_origin_x=x
    scrub_double=twice and not badge
    scrub_badge=badge
    scrub_relative=badge
    scrub_span=clock.track_span()
    scrub_origin_time=clock.selected_time()
    hud.last_fine_pointer=Vector2.INF
    scrub_precision(fine)
    var bead:=r.position.x+r.size.x*scrub_origin_time/scrub_span
    if fine or badge or absf(bead-x)<=13.:
        clock.scrub_to(scrub_origin_time,follow_sun_drag())
    else:scrub(x,false)

func scrub(x:float,fine:bool) -> void:
    var r:=hud.track
    if r.size.x<=0.:return
    if absf(x-scrub_start)>4.:scrub_double=false
    scrub_precision(fine)
    var target:float
    if follow_sun_drag():
        var scale:=hud.fine_step if fine else 2.
        # Quantise total displacement to seconds, avoiding tiny window
        # scaling errors that can leave the clock just shy of midnight.
        var seconds:=roundf((x-scrub_origin_x)*scale*60.)
        target=clampf(scrub_origin_time+seconds/60.,0.,scrub_span)
        # A queued job at the pin lives just after zero. Rewinding to
        # the nearest displayed second must recover the untouched pin.
        if seconds<0. and target<.5/60.:target=0.
        if target==0. or target==scrub_span:
            scrub_origin_x=x
            scrub_origin_time=target
    else:
        var fraction:=(x-r.position.x)/r.size.x
        if scrub_relative:fraction=scrub_origin_time/scrub_span+(x-scrub_origin_x)/r.size.x
        target=clock.date_at(fraction,scrub_origin_time,scrub_span)
    clock.scrub_to(target,follow_sun_drag())
    scrub_x=x

func command(id:String) -> void:
    if id=="step_back":
        step_back()
        return
    if id=="tool0_pan":id="tool0"
    if id=="quick_mute":id="sound"
    if id=="block" or id=="":return
    if hud.menu=="Farmers":
        if hud.fit_action(id):dress_farmer()
        return
    if id=="farmers":
        hud.wardrobe_open()
        return
    if hud.menu=="Compost":
        compost_action(id)
        return
    if id=="farm_compost" or (id=="yard" and clock.testing):
        open_compost()
        return
    if hud.menu=="Holding":
        household(id)
        return
    if id=="yard":
        yard_open()
        return
    if id=="bed_method":
        if hud.menu=="" and seed_selected() and not clock.confirm and not hud.growing:
            hud.no_dig=not hud.no_dig
            hud.tip_left=0.
            last_tile=-1
        return
    if id=="remap" or hud.menu=="Bindings":
        hud.binding_command(id)
        return
    if hud.menu=="Almanac":
        hud.book_command(id)
        return
    if id=="almanac" and not clock.confirm:
        hud.menu="Almanac"
        hud.hits.clear()
        dragging=""
        return
    if hud.menu=="Laptop":
        network_action(id)
        return
    if hud.menu=="Start" and id not in ["quality","gain","sound","invert","digital","rain_mix","screen","zoom_gain","quit"]:
        front_action(id)
        return
    if id=="walk_out":
        ramble_open()
        return
    if id=="title" and not clock.testing and not hud.resting:
        if safe_to_finish():
            Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
            get_tree().reload_current_scene()
        return
    if hud.menu=="Exit failed":
        if id=="stay":
            hud.menu=hud.return_menu
            clock.confirm=hud.return_confirm
            hud.hits.clear()
        elif id=="retry_exit":finish()
        elif id=="force_exit":
            skip_exit_save=true
            finish()
        return
    if hud.menu=="Farms":
        if id=="quit":finish()
        else:farm_command(id)
        return
    if id=="farms":
        if clock.testing or hud.resting:
            if hud.menu=="":hud.toast("Return to the present before saving or loading")
        else:farm_menu()
        return
    if hud.menu=="Village":
        village_action(id)
        return
    if id=="neighbours" and hud.menu=="":
        village_open("Neighbours")
        return
    if hud.menu=="Plants":
        plant_command(id)
        return
    if hud.menu=="Catalogue":
        book_action(id)
        return
    if id in ["plan","lens","bird","menu"]:hud.tip_left=0.
    if clock.confirm and id not in ["yes","no"]:return
    if id=="follow" and cam.overhead():
        hud.following=not hud.following
        if hud.following:
            cam.altitude=clampf(cam.altitude,10.,19.)
            cam.angle=maxf(cam.angle,1.04)
        return
    if id.begins_with("roundup_") and cam.overhead() and not clock.testing:
        round_up(id.trim_prefix("roundup_").to_int(),false)
        return
    if clock.testing:
        match id:
            "lens":
                hud.toast("Hop off with T before using the goggles")
                return
            "plan","bird":
                hud.plain=id=="bird"
                return
            "north":hud.following=false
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
        if not state.can_use(state.held):state.held=0
        hud.brush=0
        hud.start_stage=0 if state.mode==Walk.Mode.FARM else 1
        changed=true
    match id:
        "plants","plants_side":plants_open()
        "yes","no":
            if id=="yes":
                if not approve_hop():return
                exit_trial(true)
            hud.hop_error=""
            clock.confirm=false
        "wake":
            hud.watching_build=false
            wake=-1
            hud.resting=false
            clock.rate=0
        "trial":
            if clock.testing:command("accept")
            else:
                if hud.resting:command("wake")
                begin_time()
                # Also protect the pin against a crash during exploration.
                # Never rotate the confirmed pair on entry or cancellation.
                if not files.folder.is_empty() and not save_present("resume"):
                    hud.toast(files.message)
        "pin":
            if clock.testing:
                dragging=""
                selecting=false
                clock.fast=0
                clock.seek(0.)
        "day","week","month","year":
            if clock.testing:
                var days:int={"day":1,"week":7,"month":30,"year":365}[id]
                clock.days(days)
        "fast":clock.cycle_fast()
        "back":
            if clock.testing and not clock.waiting:
                clock.reverse=not clock.reverse
                clock.paused=false
        "accept":
            if clock.testing:
                dragging=""
                if clock.waiting:selecting=true
                else:clock.confirm=true
        "play":
            if clock.waiting:return
            clock.paused=!clock.paused
            if not clock.paused and cam.overhead() and not state.orders.is_empty():
                hud.tip_left=0.
                if clock.testing and state.orders[0]<6*V.COUNT and not clock.reverse:
                    hud.following=true
                    cam.altitude=clampf(cam.altitude,10.,18.)
                elif not clock.testing:
                    hud.following=true
                    cam.altitude=clampf(cam.altitude,9.,18.)
            if clock.at_pin():clock.reverse=false
        "speed":clock.cycle()
        "menu":
            dragging=""
            hud.hits.clear()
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
            hud.queue_redraw()
        "rain_mix":
            hud.rain_level=(hud.rain_level+1)%hud.RAIN_LEVELS.size()
            sound.set_rain_level(hud.rain_level)
        "quality":
            var next:=0 if hud.high and not hud.ultra else (1 if hud.ultra else 2)
            hud.high=next!=0
            hud.ultra=next==2
            weather.set_quality(hud.high)
            weather.environment.ssil_enabled=hud.ultra
            weather.environment.ssr_enabled=hud.ultra
            if hud.ultra:
                get_viewport().msaa_3d=Viewport.MSAA_4X
                weather.sun.directional_shadow_max_distance=124
            # The same simulated steps, in smaller batches on lighter settings.
            clock.replay_budget_usec=clock.REPLAY_BUDGET_USEC if hud.high else clock.LIGHT_BUDGET_USEC
        "screen":
            var full:=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
            DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)
        "clock","digital":hud.analogue=!hud.analogue
        "gear":
            if cam.kind==Cam.Kind.WALK and hud.context=="shed":show_book()
            elif cam.kind==Cam.Kind.PLAN:hud.collapsed=!hud.collapsed
            else:
                hud.kit=!hud.kit
                if cam.kind==Cam.Kind.WALK and not cam.hud_hold:cam.free_pointer=hud.kit
        "undo":clock.undo()
        "north":
            hud.following=false
            cam.face_north()
            if cam.overhead():hud.toast("Facing north   ·   The hillside slopes south")
        "forecast":
            dragging=""
            hud.hits.clear()
            hud.menu="Forecast"
        "water":hud.readout=!hud.readout
        "storm":
            if state.mode!=Walk.Mode.FARM and not clock.testing:
                state.forced=state.minute
                state.tick_rain=state.shower_at(state.minute)
                hud.menu=""
                clock.paused=false
        "lens","plan","bird":
            var next:=Cam.Kind.LENS if id=="lens" else (Cam.Kind.PLAN if id=="plan" else Cam.Kind.BIRD)
            if cam.kind==next:next=Cam.Kind.WALK
            dragging=""
            if next==Cam.Kind.PLAN and hud.packet>=0:hud.brush=Garden.job(hud.packet,hud.start_stage)
            cam.change(next,state)
            sound.play("brass")
            hud.readout=false
