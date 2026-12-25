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
    if hud.menu=="Chase":
        kennel.end()
        hud.menu=""
        cam.make_current()
        present(0.)
        return
    if hud.menu=="Riding":
        rides.key(state,KEY_Q)
        ride_end()
        return
    if hud.menu in ["District","Estate"]:estate_back()
    elif hud.table:finish_table()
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
    if hud.menu=="Chase":
        if key==KEY_ESCAPE:step_back()
        elif key==KEY_R or (kennel.track.finish and key in [KEY_SPACE,KEY_ENTER]):
            if not kennel.begin(state,grove,estate,true):step_back()
        elif key==KEY_SPACE:kennel.track.leap()
        return
    if hud.menu=="Riding":
        rides.key(state,key)
        if rides.ride_out:ride_end()
        return
    if hud.menu=="District":
        district_key(key)
        return
    if hud.menu=="Estate":
        if key==KEY_ESCAPE:estate_back()
        elif key==KEY_F10:district_end()
        elif key in [KEY_RIGHT,KEY_LEFT]:estate_action("estate_tab"+str(posmod(hud.estate_tab+(1 if key==KEY_RIGHT else -1),5)))
        return
    if key==KEY_F10 and hud.menu in ["","Almanac"]:
        estate_action("estate")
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
            if hud.front=="home":command("continue_farm" if files.latest else "stories")
            elif hud.front=="stories":command(hud.BOOK_KEYS[hud.story_pick])
            elif hud.front=="story":command("story_next")
            elif hud.front=="confirm":command("front_yes")
            elif hud.front=="modes":command("enter_mode")
        elif hud.front=="stories" and key in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
            hud.story_pick=posmod(hud.story_pick+(-1 if key in [KEY_LEFT,KEY_UP] else 1),hud.BOOK_KEYS.size())
            hud.pointer=Vector2(-300,-300)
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
    if not clock.testing and local_use():return
    if cam.kind==Cam.Kind.WALK and barrow_use():return
    if not V.Reach.plot(state.player):
        if estate.current>=0:open_station(estate.current)
        elif V.Reach.apron(state.player)<=0.:
            ramble_open()
            if hud.ramble and (hud.ramble.near_town or hud.ramble.on_hill or hud.ramble.monument>=0):
                hud.ramble.interact()
        elif state.player.distance_to(V.Reach.PARK)<4. and state.story.active:
            estate_open()
            hud.estate_tab=2
        elif estate.section>=0 and state.story.active:
            estate_open()
            hud.estate_tab=3
        else:
            var note:=estate.read(state)
            if note!="":
                var i:=estate.nearest(state.player)
                var credit:=state.story.record(estate.tags[i]) if not clock.testing else ""
                if credit!="":
                    changed=true
                    sound.play("bloom")
                    if state.story.next_sample()<0:hud.goal_pin=-1
                hud.toast(credit if credit!="" and state.story.next_sample()<0 else note)
            else:
                estate_open()
                hud.estate_tab=5
        return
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
    elif hud.context=="house" and (state.story.active or state.player.y>V.BARN.y+1.95) and not clock.testing:
        district_begin(-1)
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
    if not V.Reach.plot(state.player):return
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
    if not V.Reach.plot(q):return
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
    if id=="estate" or id.begins_with("estate_"):
        estate_action(id)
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
        if not Walk.Ings.owns(state.player):
            hud.toast("Return to your own land to manage the farm.")
            return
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
            if id!="lens" and not Walk.Ings.owns(state.player):
                hud.toast("Beyond the farm   ·   Walk and talk here. Plan on your own land.")
                return
            var next:=Cam.Kind.LENS if id=="lens" else (Cam.Kind.PLAN if id=="plan" else Cam.Kind.BIRD)
            if cam.kind==next:next=Cam.Kind.WALK
            dragging=""
            if next==Cam.Kind.PLAN and hud.packet>=0:hud.brush=Garden.job(hud.packet,hud.start_stage)
            cam.change(next,state)
            sound.play("brass")
            hud.readout=false

# Physical stations and the RTS book dispatch to this one set of actions.
# The farm clock is held while inside. No changes can escape a forecast.
func estate_open()->void:
    if clock.waiting or clock.confirm or hud.growing or hud.resting:return
    hud.menu="Estate"
    hud.station=-1
    hud.message_line=""
    hud.room_history.clear()
    hud.estate_tab=(0 if state.story.active else 4) if Walk.Ings.owns(state.player) else 6
    hud.hits.clear()
    hud.scan_down=false
    dragging=""

func district_end()->void:
    if hud.trip:
        var stop:=hud.trip.point+V.Reach.FIELDS
        var bearing:=hud.trip.yaw
        if not cam.overhead():
            travel(stop)
            cam.yaw=bearing
        else:cam.focus=stop
        estate.parked.show()
        farmer.show()
        hud.trip.queue_free()
        hud.trip=null
        cam.make_current()
        fresh_load=true
    hud.menu=""
    hud.hits.clear()
    hud.station=-1
    hud.return_to_desk=false
    hud.room_history.clear()
    changed=true

func district_begin(job:int)->void:
    if clock.testing or (job>=0 and not state.story.active) or clock.confirm:return
    var day:=floori(state.minute/1440.)
    if job>=0 and job!=7 and not state.story.ready(job,day,state.trade.pennies):return
    if state.holding.barrow.pushing:park_cart(false)
    district_end()
    if job<0 or job==7:
        var bird:=cam.overhead()
        var stop:=V.Reach.HOUSE if job<0 else V.Reach.FIELDS+Vector2(4,13)
        travel(stop)
        if bird and job==7:
            cam.change(Cam.Kind.BIRD,state)
            cam.focus=stop
            cam.altitude=109.
        changed=true
        fresh_load=true
        return
    estate.parked.hide()
    farmer.hide()
    boots_view.hide()
    hud.trip=hud.District.new()
    add_child(hud.trip)
    hud.trip.detailed=hud.high
    hud.trip.begin(job,state.story,day)
    if cam.overhead():hud.trip.alternate=true
    hud.menu="District"

func estate_back()->void:
    hud.message_line=""
    hud.hits.clear()
    if hud.menu=="District":
        var tab:=2 if hud.trip.field_job<3 else 3
        district_end()
        if tab>=0:
            estate_open()
            hud.estate_tab=tab if state.story.active else 4
    elif not hud.room_history.is_empty():
        var previous:int=hud.room_history.pop_back()
        if previous>=10:
            hud.station=-1
            hud.estate_tab=previous-10
        else:hud.station=previous
    elif hud.trip:
        hud.menu="District"
        hud.station=-1
    elif hud.estate_tab in [5,6] or (hud.station>=0 and V.Reach.indoors(state.player)):district_end()
    elif hud.estate_tab!=0 and state.story.active:
        hud.estate_tab=0
        hud.station=-1
    else:district_end()

func open_station(i:int)->void:
    if i<0 or i>=hud.District.At.size():return
    if hud.menu=="Estate":hud.room_history.append(hud.estate_tab+10)
    else:hud.room_history.clear()
    hud.station=i
    hud.estate_tab=4
    hud.menu="Estate"
    hud.message_line=""
    hud.hits.clear()
    if state.story.active and not clock.testing:
        state.story.pages|=1<<i
        changed=true

func district_key(key:Key)->void:
    var h:=hud.trip
    if not h:return
    match key:
        KEY_ESCAPE,KEY_Q:estate_back()
        KEY_E,KEY_ENTER:
            if h.finished:estate_back()
            else:h.follow_pass=not h.follow_pass
        KEY_V:h.alternate=not h.alternate
        KEY_R:
            h.follow_pass=false
            h.orbit=0.
            h.pitch=-.19
            if not h.finished:h.align_vehicle()
        KEY_F10:estate_back()

func district_tick(dt:float,motion:Vector2)->void:
    var h:=hud.trip
    h.tick(dt,motion)
    var j:=h.field_job
    if h.result!="":return
    var b:=state.story
    if not h.finished:
        if b.passes[j]!=h.stage:
            b.passes[j]=h.stage
            changed=true
        return
    var prev:=state.trade.pennies
    state.trade.pennies=b.finish(j,floori(state.minute/1440.),prev)
    if j<3:h.result="Delivered    +%d p after fuel    +1 board"%(state.trade.pennies-prev)
    else:h.result="Planted    ·    1 kit and %d p used    ·    Check in 28 days"%b.price(j-3)
    changed=true

func estate_action(id:String)->void:
    if id=="estate_map" and hud.menu in ["","Almanac","Estate"]:
        estate_open()
        if hud.menu=="Estate":hud.estate_tab=5
        return
    if id=="estate" and hud.menu in ["","Almanac"]:
        estate_open()
        return
    if hud.menu!="Estate":return
    hud.hits.clear()
    hud.message_line=""
    var code:=id.trim_prefix("estate_")
    if code=="rides":
        hud.estate_tab=6
        hud.station=-1
        return
    if code=="dogs" and not clock.testing:
        state.ings.dogs=not state.ings.dogs
        changed=true
        return
    if code=="chase" and not clock.testing:
        if not Walk.Ings.owns(state.player):
            hud.message_line="The rat run starts on your land."
            return
        if kennel.begin(state,grove,estate):
            district_end()
            kennel.visible=true
            kennel.eye.make_current()
            hud.menu="Chase"
            marks.hide()
            boots_view.hide()
            equipment.hide()
        else:hud.message_line="Pip needs a clearer run. Try the courtyard."
        return
    if code=="chapel" and not clock.testing:
        district_end()
        hud.tip_left=0.
        travel(Walk.Ings.CHAPEL+Vector2(0,16.))
        cam.pitch=-.15
        fresh_load=true
        return
    if code=="townwalk" and not clock.testing:
        district_end()
        hud.tip_left=0.
        travel(Walk.Ings.GROUP+Vector2(0,2))
        fresh_load=true
        return
    if code.begins_with("ride_") and not clock.testing:
        ride_start(code.substr(5).to_int())
        return
    if not Walk.Ings.owns(state.player) and not (code in ["back","beck_walk"] or code.begins_with("pin")):
        hud.message_line="Out on common ground. Head home to manage your holding."
        return
    var b:=state.story
    if not b.active and (code in ["patch","pay","clear","pack"] or code.begins_with("job")):return
    if code=="beck_walk":
        if b.active and b.next_sample()>=0:
            hud.goal_pin=-2
            hud.tip_left=0.
            district_end()
        return
    if code.begins_with("pin"):
        var pin:=code.substr(3).to_int()
        if pin>=0 and pin<V.Reach.PLACES.size():
            hud.goal_pin=-1 if hud.goal_pin==pin else pin
            hud.tip_left=0.
            district_end()
        return
    if code=="back":
        estate_back()
        return
    if code.begins_with("tab"):
        hud.room_history.clear()
        if hud.station>=0:
            if not V.Reach.indoors(state.player):hud.room_history.append(14)
            hud.room_history.append(hud.station)
        hud.estate_tab=clampi(code.substr(3).to_int(),0,4) if b.active else 4
        hud.station=-1
        return
    if code.begins_with("at") and code!="atlas":
        open_station(code.substr(2).to_int())
        return
    if clock.testing or clock.confirm:return
    if code.begins_with("job"):
        district_begin(code.substr(3).to_int())
        return
    var apples:=state.garden.ids["apple"]
    var t:=state.trade
    match code:
        "enter","walk":district_begin(-1)
        "pay","clear":
            var amount:=mini(b.arrears,t.pennies)
            if code=="pay":amount=mini(amount,10)
            b.arrears-=amount
            b.payments+=amount
            if hud.trip:hud.trip.mail(b.arrears)
            t.pennies-=amount
            hud.message_line="Paid %d p. %d p left to clear."%[amount,b.arrears] if b.arrears else "Accounts clear. Put the kettle on."
        "cook":
            if b.crates<=0 or state.garden.basket[apples]<=0:return
            state.garden.basket[apples]-=1
            b.crates-=1
            b.sold+=1
            t.pennies+=9
            hud.message_line="A crate of apple preserve sent to the village.   +9 p"
        "pack":
            if not b.inspected or not b.sown or b.crates<=0:return
            b.crates-=1
            b.bundles+=2
            hud.message_line="Two kits packed with orchard and co-op seed. Choose a field in Land & water."
        "build":
            if b.timber<=0:return
            b.timber-=1
            b.crates+=2
            hud.message_line="Two fruit crates made. Use them at the range or the seed trays."
        "saw":
            if state.holding.logs<=0:return
            state.holding.logs-=1
            b.timber+=2
            hud.message_line="Two boards cut. Leave a few logs for the fire."
        "patch","seed":
            district_end()
            if code=="patch" or (b.active and not cam.overhead() and not b.in_plot(state.player)):
                travel(Vector2(9.65,21.3))
                cam.yaw=.69
                cam.pitch=-.96
            if code=="seed":
                if not cam.overhead() and state.player.distance_to(Vector2(9.65,21.3))<.35:cam.pitch=-.58
                hud.selected=state.garden.ids["white_clover"]
                hud.start_stage=0
                plant_command("carry")
            else:
                cam.change(Cam.Kind.LENS,state)
                select_lens(Cam.Optic.NITROGEN)
                hud.toast("Your orchard    ·    Hold E on the soil to record nutrients")
        "yard","animals","power":
            hud.return_to_desk=true
            if hud.trip:cam.make_current()
            yard_open(1 if code=="animals" else (3 if code=="power" else 0))
        "network":
            hud.return_to_desk=true
            hud.news=""
            hud.menu="Laptop"
        "clothes":hud.wardrobe_open(true)
        "atlas":
            hud.return_to_desk=true
            state.home_read=true
            hud.menu="Water"
        "sleep":
            district_end()
            wake=state.minute+1440-posmod(state.minute-385,1440)
            hud.resting=true
            clock.rate=clock.RATES.size()-1
            clock.paused=false
    changed=true

func ride_start(which:int)->void:
    if clock.testing or which<0 or which>=4 or rides.id>=0:return
    district_end()
    travel(state.ings.parks[which])
    choose(0)
    hud.tip_left=0.
    cam.lift=0.
    hud.menu="Riding"
    hud.hits.clear()
    rides.start(state,which)
    fresh_load=false
    changed=true

func ride_end()->void:
    if rides.id<0 or not rides.dismount(state,estate,grove):return
    rides.fleet.stand(farmer)
    cam.make_current()
    cam.yaw=rides.yaw
    cam.pitch=-.27
    cam.distance=cam.follow_distance
    hud.menu=""
    fresh_load=true
    changed=true

# Vehicle IDs 0–3, group 4, then the eight little gardens.
func local_target()->int:
    var which:=rides.nearest(state)
    if which>=0:return which
    var table:=Walk.Ings.table_near(state.player)
    if table>=0:return table+13
    if state.player.distance_to(Walk.Ings.GROUP)<3.55:return 4
    for i:int in Walk.Ings.PATCHES.size():
        if state.player.distance_to(Walk.Ings.PATCHES[i])<3.35:return 5+i
    return -1

func local_hint()->String:
    var k:=local_target()
    var use:=(hud.accept_label() if hud.pad_active else "E")+"    "
    if k<0:
        if state.player.distance_to(Walk.Ings.CHAPEL)<11.:return "Pan lid swap   •   Walk up to a table" if not state.ings.all_fit() else "Old Chapel   •   Everyone’s got a lid"
        if Walk.Ings.cell(state.player)>=0:return "Lower Ings   ·   Soil %d / 100   ·   Cut wheat, then drill cover"%state.ings.quality(floori(state.minute/1440.))
        return ""
    if k<4:return use+"Ride "+Walk.Ings.NAMES[k]
    if k>=13:
        var n:=k-13
        var label:="%s   •   %d cm pan"%[Walk.Ings.FOLK[n],Walk.Ings.PANS[n]]
        if state.ings.all_fit():return "Everyone’s got a lid!"
        return use+label+("   •   Try lid" if state.ings.lids[3] else "   •   %d cm spare"%state.ings.lids[n])
    if k==4:return use+"Meet Incredible Edible"
    var i:=k-5
    var label:=Walk.Ings.PLACES[i]
    if state.ings.plots&(1<<i):return use+label+"   •   Growing together"
    if not state.ings.joined:return use+label+"   •   Find the group"
    return use+("Plant together" if state.ings.consent&(1<<i) else "Ask the neighbours")+"   ·   "+label

func local_use()->bool:
    var k:=local_target()
    if k<0:return false
    if k<4:
        ride_start(k)
        return true
    var b:=state.ings
    if k>=13:
        var i:=k-13
        var before:=b.all_fit()
        var reply:=b.exchange(i)
        hud.neighbour("Pan lid swap    /    "+Walk.Ings.FOLK[i],reply)
        if not before and b.all_fit():sound.play("bloom")
    elif k==4:
        b.joined=true
        hud.neighbour("Jo   /   Incredible Edible","We share the harvest. Ask at each bed first, then lend a hand. The library’s just along the square.")
    elif not b.joined:
        hud.neighbour("A little patch of common ground","Meet Jo by the clock first. Look for the gold marker or open Rides & dogs in the farm book.")
    else:
        var i:=k-5
        var bit:=1<<i
        if b.plots&bit:
            hud.neighbour(Walk.Ings.PLACES[i],"Help yourself. Leave a little for whoever walks past next.")
        elif not b.consent&bit:
            b.consent|=bit
            hud.neighbour(Walk.Ings.PLACES[i],Walk.Ings.REQUESTS[i])
        else:
            b.plots|=bit
            hud.neighbour("Incredible Edible   /   %d of 8"%b.count_plots(),"Every bed is growing. Eight little gardens, one very long lunch." if b.plots==255 else "Together you tuck the plants in and give them a drink. Follow the green dots to the next bed.")
            sound.play("bloom")
    changed=true
    return true
