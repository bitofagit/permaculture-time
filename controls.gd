# Start here for what a player action means. ui/controller.gd and ui/gestures.gd
# handle the actual devices. action() receives a logical key, command() a button ID,
# and interact() decides what the player is near.

extends "res://front_door.gd"
# The dial is in shortcut order. The stored IDs also index saved scans,
# so advance the dial position and leave the IDs alone.
func cycle_lens(step:int) -> void:
    var slot:=Cam.DIAL.find(cam.optic)
    select_lens(Cam.DIAL[posmod(slot+step,Cam.DIAL.size())])

# A fresh cut in front of us is small compared with a normal macro
# field of view. Frame it once on entry. Never lock or follow the mouse.
func nearby_cut()->Array:
    if not cam.on_field() or cam.overhead():return []
    var row:=state.water.life.recent(state.player+cam.forward()*2.1,state.minute,1.17)
    if row.is_empty():return []
    var point:Vector2=row[Walk.Field.Life.POINT]
    if not grove.tool_clear(state.player,point,false):return []
    return row

func select_lens(index:int) -> void:
    if cam.kind!=Cam.Kind.LENS:return
    var count:=Cam.OPTICS.size()
    cam.choose_optic(posmod(index,count))
    if cam.macro:
        var sample:=nearby_cut()
        if not sample.is_empty():
            var p:Vector2=sample[Walk.Field.Life.POINT]
            var from:=V.point(state.player,1.66+state.water.offset(state.player))
            var d:=Spadeful.anchor(p,state.water)-from
            cam.end_glance()
            cam.yaw=atan2(-d.x,-d.z)
            cam.pitch=atan2(d.y,Vector2(d.x,d.z).length())
            cam.mag=clampf(d.length()*2.72,5.,10.)
            hud.tip_left=0.
    survey.direction=Vector3.INF
    survey.last=-1.
    sound.play("brass")

func finish(_code:int=0) -> void:pass
# Back dismisses one layer. Keep destructive decisions (time, saves,
# construction) inside their existing confirmation and cancellation paths.
## One press closes one thing. Check specific activities first so pressing Back while
## holding a tool or viewing a book cannot also leave the farm.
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
        if rides.ride_out:ride_end()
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
    elif hud.bed_hand>=0:
        hud.bed_hand=-1
        bedding.ghost.hide()
    elif cam.overhead():
        if hud.brush or hud.packet>=0:
            hud.brush=0
            hud.packet=-1
            hud.no_dig=false
            hud.watch_cell=-1
        elif clock.testing:command("accept")
        else:cam.change(Cam.Kind.WALK,state)
    elif state.held or trimmer.cutting.tool or hud.packet>=0 or state.holding.barrow.pushing or state.holding.barrow.carried:choose(0)
    elif cam.climbing:action(KEY_SPACE)

## A key can mean different things in a book, on a ride or on foot. A return finishes
## this press. Put the narrowest context before the general walking controls.
func action(key:Key) -> void:
    if cabbage_lift.busy() and hud.menu=="" and key!=KEY_ESCAPE:return
    if key==KEY_Z and rides.grace>0. and state.trailer.lost and hud.menu=="" and not clock.testing and not cam.overhead():
        if rides.rewind(state):
            hud.menu="Riding"
            hud.hits.clear()
            changed=true
        return
    if key==KEY_Q:
        step_back()
        return
    if hud.menu=="Sharing":
        if key in [KEY_ESCAPE,KEY_F9,KEY_F2]:command("close")
        elif key in [KEY_LEFT,KEY_RIGHT]:command("earlier" if key==KEY_LEFT else "later")
        return
    if hud.menu=="Chase":
        if key==KEY_ESCAPE:step_back()
        elif key==KEY_R or (kennel.track.finish and key in [KEY_SPACE,KEY_ENTER]):
            if not kennel.begin(state,grove,estate,true):step_back()
        elif key==KEY_SPACE:kennel.track.leap()
        return
    if hud.menu=="Riding":
        rides.key(state,key)
        if key in [KEY_F,KEY_C,KEY_Z] or rides.cargo:changed=true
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
    if hud.menu=="Sound":
        mix_key(key)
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
    if key in [KEY_J,KEY_F1] and hud.recent_scan():
        command("read_scan")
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
    if key==KEY_M and hud.menu!="":command("sound")
    if key==KEY_L:command("quality")
    if key==KEY_F11:command("screen")
    if hud.menu!="":
        if key in [KEY_J,KEY_F1]:command("almanac")
        return
    if hud.bed_hand>=0 and key==KEY_E:
        place_nursery()
        return
    if cam.kind==Cam.Kind.LENS and key>=KEY_1 and key<=KEY_9:
        select_lens(Cam.DIAL[key-KEY_1])
        return
    if key==KEY_9 and cam.kind==Cam.Kind.WALK and not nearby_cut().is_empty():
        command("lens")
        select_lens(Cam.Optic.CLOSE)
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
    spray.clear()
    state.water.earth.reset_stride()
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
## Try each use of the interact button in priority order. For example, at the barn
## with empty hands, destination() in village.gd can identify the shelves or the
## chalkboard.
func interact() -> void:
    if not clock.editable():return
    if cam.kind==Cam.Kind.PLAN:
        if hud.brush<6:paint(cam.focus)
        elif hud.site_valid:paint(hud.aim_point)
        return
    if cam.overhead() or not cam.on_field():return
    if cabbage_lift.busy():return
    if cam.kind==Cam.Kind.WALK and state.holding.barrow.carried and not clock.testing:
        barrow_use()
        return
    if not clock.testing and local_use():return
    if cam.kind==Cam.Kind.WALK and barrow_use():return
    if cam.kind==Cam.Kind.WALK and state.held in [1,4] and Walk.Ings.owns(state.player) and not V.Reach.plot(state.player):
        work()
        return
    if not V.Reach.plot(state.player):
        if estate.current>=0:open_station(estate.current)
        elif V.Reach.apron(state.player)<=0.:
            # Bind E to a real place. F4 remains available for wildlife
            # surveys, even on a completely empty stretch of the moor.
            var visit:=estate.trail
            if visit.near_town or visit.on_hill or visit.monument>=0:
                ramble_open()
                if hud.ramble:hud.ramble.interact()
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
            elif state.player.distance_to(V.Reach.CORNER)<6.:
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
        if not state.home_read:hud.toast("Field atlas studied   ·   You can look further ahead")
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
    if not V.Reach.plot(state.player) and state.held!=4:
        if state.held!=1 or not clock.editable() or clock.testing or cam.kind!=Cam.Kind.WALK or not cam.on_field() or hold>0.:return
        # A single press takes one sample even if the trigger stays held.
        dragging=""
        var site:=state.player+cam.forward()*cam.reach(state)
        if not grove.tool_clear(state.player,site,false) or not state.field_dig(site):
            hud.toast("Find open ground on your own land")
            return
        changed=true
        equipment.swing=1.
        sound.play("stake")
        hold=.46
        hud.toast("Fresh spadeful   ·   "+("Hold "+hud.cap(JOY_BUTTON_DPAD_UP)+"   →   Close lens" if hud.pad_active else "9   Look for worms"))
        return
    if not clock.editable():return
    var tool:=state.held
    if tool==0 or not cam.on_field() or cam.kind!=Cam.Kind.WALK or hud.context!="":
        previous_tip=Vector2.INF
        return
    var tip:=cam.target(state)
    var site_id:=V.cell(tip) if V.Reach.plot(state.player) else Walk.wheat_cell(tip)
    if site_id<0:
        if hold<=0.:hud.toast("Rotavate the home plot or Lower Ings wheat")
        previous_tip=Vector2.INF
        hold=.22
        return
    if site_id>=V.COUNT and state.ings.tilled[site_id-V.COUNT]!=0:
        # Holding the trigger on one strip never consumes a second pass.
        if not previous_tip.is_finite():hud.toast("Already rotavated   ·   Walk into the next strip")
        previous_tip=tip
        return
    if tool==4 and state.mode==Walk.Mode.FARM and state.home.charge<state.home.PASS:
        hud.toast("Rotavator battery empty   ·   Check the laptop at home")
        return
    var continuous:=dragging=="work" and tool==4
    var start:=previous_tip if continuous else Vector2.INF
    var practice:=hold<=0.
    if site_id>=V.COUNT:practice=true
    if not practice and (not continuous or not start.is_finite() or tip.distance_to(start)<.15):return
    if not grove.tool_clear(state.player,tip,tool==4) or not state.apply(site_id,tool,true,tip,start,practice):
        previous_tip=Vector2.INF
        hud.toast("Water stores empty" if tool==5 and state.water.butt+state.water.aquifer==0 else "Aim at open ground")
        return
    clock.remember(["tool",site_id,tool,tip,start,practice])
    previous_tip=tip if continuous else Vector2.INF
    changed=true
    if not practice:return
    hold=.46
    equipment.swing=1.
    sound.play("stake")
    if tool==1 and not state.water.life.recent(tip,state.minute,.15).is_empty():
        hud.toast("Fresh spadeful   ·   "+("Hold "+hud.cap(JOY_BUTTON_DPAD_UP)+"   →   Close lens" if hud.pad_active else "9   Look for worms"))
    if site_id>=V.COUNT:hud.toast("Lower Ings   ·   16 m² rotavated")
    if state.experience[tool]==Walk.USES:
        hud.toast(Walk.TOOLS[tool]+" brush unlocked   ·   P to plan")
        sound.play("bloom")
## Translate a ground position into a job. Dragging over one cell for several frames
## should queue only one stroke. sim/timeline.gd records accepted jobs for replay.
var last_rotor_sound:=-100
func paint(q:Vector2) -> void:
    if hud.brush<=0:return
    var id:=-1
    if V.Reach.plot(q):id=V.cell(q)
    elif hud.brush==4:id=Walk.wheat_cell(q)
    if id<0:
        if hud.brush==4 and last_tile==-1:hud.toast("Choose the home plot or Lower Ings wheat")
        return
    if id==last_tile and dragging=="paint":return
    var pressed:=last_tile<0 or dragging!="paint"
    last_tile=id
    if id>=V.COUNT and state.ings.tilled[id-V.COUNT]!=0:
        if pressed:hud.toast("Already rotavated   ·   Drag over standing wheat")
        return
    if hud.brush==4 and state.mode==Walk.Mode.FARM and state.home.charge<state.home.PASS:
        if pressed:hud.toast("Rotavator battery empty   ·   Check the laptop at home")
        return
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
        elif id<V.COUNT and not state.practicable(id):hud.toast("Choose clear ground away from structures")
        elif id<V.COUNT and not state.known_plot(id,hud.brush):hud.toast("Survey that ground through the goggles first")
        elif state.orders.size()>=120:hud.toast("Queue full   ·   Play to finish some jobs")
        elif hud.brush!=4 or pressed:hud.toast("Already queued here")
        return
    if first and not clock.testing:clock.paused=true
    if hud.brush<6:
        var who:="Farmer" if not clock.testing and cam.on_field() and state.farmer_for_job() else "Nell"
        var step:="Press Play" if clock.paused else "Working"
        hud.toast("%s   ·   %s   ·   %d queued   ·   %s"%[who,Walk.TOOLS[hud.brush],state.orders.size(),step])
    if hud.brush==4:
        if Time.get_ticks_msec()-last_rotor_sound<90:return
        last_rotor_sound=Time.get_ticks_msec()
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

## Menu buttons send short IDs here. To trace the sharing board, search for the ID
## slate here, then follow open_slate() and chalk_action() in ui/chalk.gd.
# Apply slider changes live, then write the preferences once on release.
func edit_mix(i:int,level:int,persist:bool=true)->void:
    hud.mix_index=i
    var group:=hud.MIX_ROWS[i]
    var amount:=clampi(level,0,100)
    sound.set_percent(group,amount,persist)
    hud.step_level=sound.step_level
    hud.rain_level=sound.rain_level
    hud.queue_redraw()

func toggle_channel(i:int)->void:
    hud.mix_index=i
    sound.toggle_channel(hud.MIX_ROWS[i])
    hud.step_level=sound.step_level
    hud.rain_level=sound.rain_level
    hud.queue_redraw()

func move_mix(x:float)->void:
    if hud.mix_drag<0:return
    var id:="mix_"+hud.MIX_ROWS[hud.mix_drag]
    if not hud.hits.has(id):return
    var track:=hud.hits[id]
    edit_mix(hud.mix_drag,roundi(100.*clampf((x-track.position.x)/track.size.x,0.,1.)),false)

func end_mix_drag()->void:
    if hud.mix_drag<0:return
    hud.mix_drag=-1
    sound.save_mix()
    hud.queue_redraw()

func mix_key(key:Key)->void:
    end_mix_drag()
    var i:=hud.mix_index
    match key:
        KEY_ESCAPE:command("front_back")
        KEY_M:command("sound")
        KEY_DOWN,KEY_UP:
            hud.mix_index=posmod(i+(1 if key==KEY_DOWN else -1),hud.MIX_ROWS.size())
            hud.queue_redraw()
        KEY_RIGHT,KEY_LEFT:edit_mix(i,sound.percent(hud.MIX_ROWS[i])+(5 if key==KEY_RIGHT else -5))
        KEY_HOME:edit_mix(i,0)
        KEY_END:edit_mix(i,100)
        KEY_SPACE:toggle_channel(i)
        KEY_ENTER,KEY_KP_ENTER:command("front_back")

func command(id:String) -> void:
    if id=="step_back":
        step_back()
        return
    if hud.menu=="Sharing":
        if id=="close":
            hud.menu=hud.chalk_return
            hud.hits.clear()
            if hud.menu=="Village":
                hud.select_goods(0)
                hud.slip=""
                show_bins()
        elif id not in ["","block"]:hud.chalk_action(id)
        lane.slate.sync(state)
        changed=true
        return
    if id=="slate" and not clock.testing and (hud.menu=="Holding" or (hud.menu=="Village" and hud.place=="Barn")):
        hud.open_slate()
        return
    if id=="estate" or id.begins_with("estate_"):
        estate_action(id)
        return
    if id=="tool0_pan":id="tool0"
    if id=="next_piece":
        sound.parlour.skip()
        return
    if id=="quick_mute":id="sound"
    if id=="sound_mix" and (hud.menu=="Start" or hud.menu in hud.PAGES):
        hud.sound_parent=hud.menu
        hud.mix_index=0
        hud.mix_drag=-1
        hud.menu="Sound"
        hud.hits.clear()
        dragging=""
        hud.queue_redraw()
        return
    if hud.menu=="Sound" and id!="sound":
        end_mix_drag()
        if id in ["front_back","close"]:
            hud.menu=hud.sound_parent
            hud.hits.clear()
        elif id=="mix_defaults":
            sound.reset_mix()
        elif id.begins_with("quiet_"):
            var row:=hud.MIX_ROWS.find(id.trim_prefix("quiet_"))
            if row>=0:toggle_channel(row)
        hud.step_level=sound.step_level
        hud.rain_level=sound.rain_level
        hud.queue_redraw()
        return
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
    if id=="read_scan" or (id=="almanac" and hud.recent_scan()):
        if not clock.confirm and hud.recent_scan():
            dragging=""
            hud.open_scan()
        return
    if id=="almanac" and not clock.confirm:
        hud.menu="Almanac"
        hud.hits.clear()
        dragging=""
        return
    if hud.menu=="Laptop":
        network_action(id)
        return
    if hud.menu=="Start" and id not in ["quality","gain","sound","invert","digital","rain_mix","step_mix","screen","zoom_gain","quit"]:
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
    if id.begins_with("soil_") and clock.testing and hud.menu=="" and cam.overhead():
        if id in ["soil_big","soil_wheat","soil_here"]:
            if id!="soil_here":
                cam.focus=Walk.Outer.BIG if id=="soil_big" else Walk.Outer.WHEAT
                cam.altitude=33.
                cam.angle=1.19
                cam.yaw=0.
            hud.show_life=true
            hud.brush=0
            hud.plain=true
            hud.watch_cell=-1
            hud.following=false
            hud.tip_left=0.
            dragging=""
        elif id=="soil_hide":hud.show_life=false
        elif id in ["soil_feed","soil_sow"] and hud.show_life and hud.plain and not hud.brush:
            var cell:=state.outer.at(cam.focus)
            var feed:=id=="soil_feed"
            if not clock.editable():return
            if not state.field_trial(cell,feed):
                hud.toast(state.field_issue(cell,feed))
                return
            clock.remember(["field_trial",cell,feed])
            changed=true
            hud.tip_left=0.
            sound.play("leaf")
        return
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
                if clock.testing and Walk.order_tool(state.orders[0])<6 and not clock.reverse:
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
        "step_mix":
            sound.cycle_steps()
            hud.step_level=sound.step_level
        "rain_mix":
            sound.set_rain_level((sound.rain_level+1)%hud.RAIN_LEVELS.size())
            hud.rain_level=sound.rain_level
        "quality":
            var next:=0 if hud.high and not hud.ultra else (1 if hud.ultra else 2)
            hud.high=next!=0
            hud.ultra=next==2
            weather.set_quality(hud.high)
            weather.cinema=hud.ultra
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
    hud.speaker=-1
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
    elif hud.estate_tab in [5,6,7,8,9,10] or (hud.station>=0 and V.Reach.indoors(state.player)):district_end()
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
    var previous:=h.point
    h.tick(dt,motion)
    state.water.wheel(previous+V.Reach.FIELDS,h.point+V.Reach.FIELDS,state.water.earth.TRACTOR,h.yaw,h.speed,-motion.y)
    spray.tick(dt,state.water,weather.breeze)
    contact.sync(state.water.earth,h.point+V.Reach.FIELDS,dt,hud.high,false)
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
    if id=="estate" and hud.menu in ["","Almanac","Walk"]:
        estate_open()
        return
    if hud.menu!="Estate":return
    hud.hits.clear()
    hud.message_line=""
    var code:=id.trim_prefix("estate_")
    if code.begins_with("pdc_"):
        course_action(code)
        return
    if code=="parish":
        hud.estate_tab=7
        hud.station=-1
        hud.speaker=-1
        return
    if code=="wider" and hud.estate_tab==5:
        hud.estate_tab=10
        hud.station=-1
        return
    if code.begins_with("wider_") and hud.estate_tab==10 and not clock.testing:
        var n:=code.trim_prefix("wider_").to_int()
        if n not in range(Walk.Ings.Canal.SITES.size()):return
        district_end()
        travel(Walk.Ings.Canal.SITES[n])
        var dir:=Walk.Ings.Canal.LOOK[n]-state.player
        cam.yaw=atan2(-dir.x,-dir.y)
        cam.pitch=.315 if n==2 else (.185 if n==0 else -.115)
        fresh_load=true
        hud.goal_pin=-1
        if n==2:hud.toast("Curlew Moss   ·   Look up for starlings near sunset")
        else:hud.toast(Walk.Ings.Canal.NAMES[n]+"   ·   M for the survey")
        return
    if code=="allotments" and hud.estate_tab==7 and not clock.testing:
        district_end()
        travel(Walk.Lots.GATE)
        cam.pitch=-.015
        fresh_load=true
        hud.toast("Thimble End    /    Ask Sal and Bert about the lock on the beans")
        return
    if hud.estate_tab==8 and allotment_action(code):return
    if hud.estate_tab==7 and parish_action(code):return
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
    if code in ["soilbig","soilwheat"] and not clock.testing and Walk.Ings.owns(state.player):
        district_end()
        travel((Walk.Outer.BIG if code=="soilbig" else Walk.Outer.WHEAT)+Vector2(0,2.15))
        fresh_load=true
        hud.toast("T    Watch the soil   ·   Dig with a spade, then use Close")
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
        travel(Walk.Ings.GROUP+Vector2(0,3.24))
        cam.pitch=-.165
        fresh_load=true
        return
    if code=="cup" and not clock.testing:
        if state.trailer.lost:return
        ride_start(Walk.Ings.QUAD)
        rides.links(state,true)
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
    if which==Walk.Ings.QUAD and state.trailer.lost:
        var h:=state.trailer
        h.lost=false
        rides.erase_tape()
        state.ings.parks[which]=Vector2(1.85,25.49)
        state.ings.headings[which]=.365
        if h.hitched:h.hitch(state.ings.parks[which],.365)
    travel(state.ings.parks[which])
    choose(0)
    hud.tip_left=0.
    cam.lift=0.
    hud.menu="Riding"
    hud.hits.clear()
    if which==Walk.Ings.HORSE:rides.fleet.cob.fit(hud.farmers.looks[hud.farmers.active])
    rides.start(state,which)
    fresh_load=false
    changed=true

func catch_bus(stop:int)->void:
    if clock.testing or hud.menu!="":return
    choose(0)
    travel(Walk.Ings.Road.STOPS[stop]+Vector2(1.33,0))
    hud.tip_left=0.
    hud.hits.clear()
    hud.menu="Riding"
    rides.ride_out=false
    hud.civic_left=0.
    rides.bus.board(stop)
    rides.look=0.
    rides.pitch=-.32
    rides.eye.make_current()
    fresh_load=false
    changed=true

func play_hole(index:int)->void:
    choose(0)
    travel(Walk.Ings.Links.TEES[index])
    hud.tip_left=0.
    hud.hits.clear()
    hud.menu="Riding"
    rides.ride_out=false
    rides.golf.start(index)
    state.player=rides.golf.stance()
    rides.eye.make_current()
    changed=true

func ride_end()->void:
    if rides.golf.playing:
        var round_at:=rides.golf
        var facing:=Vector2.from_angle(round_at.heading)
        rides.yaw=atan2(-facing.x,-facing.y)
        travel(round_at.pin if round_at.stage==round_at.Stage.HOLED else round_at.stance())
        round_at.finish(farmer)
        rides.ride_out=false
    elif rides.bus.riding:
        travel(rides.bus.arrive())
        rides.ride_out=false
        rides.yaw=-1.33 if rides.bus.terminal else 1.84
        farmer.show()
    else:
        if rides.id<0 or not rides.dismount(state,estate,grove):return
        rides.fleet.stand(farmer)
        if rides.sunk:
            cam.feet=Cam.Travel.new()
            cam.first=false
            cam.change(Cam.Kind.WALK,state)
            hud.toast("Overboard!   ·   Rewind or swim to shore" if rides.grace>0. else "Swim ashore   ·   Recover the quad in Rides & dogs")
            rides.sunk=false
    cam.make_current()
    cam.yaw=rides.yaw
    cam.pitch=-.27
    cam.distance=cam.follow_distance
    hud.menu=""
    fresh_load=true
    changed=true

# IDs 0–3 are parked vehicles, 4 is Jo, 5–12 are beds and
# 13–15 are the chapel tables. Stops and counters start at 16.
const STOP_ID:=16
const CREW_ID:=18
const TEA_ID:=19
const BOOK_ID:=20
const BREAD_ID:=21
const FRIEND_ID:=22
const TEE_ID:=30
const CALL_ID:=64
const COURSE_ID:=88
const ALLOTMENT_ID:=96
func local_target()->int:
    var which:=rides.nearest(state)
    # The quad now shares the yard with people and gardening jobs. Use
    # the same test for the hint, keyboard and controller so that looking
    # away, carrying a tool or scanning soil gives those actions back.
    # The cart has its own horse. Offer the load menu at the wagon
    # even if Sorrel is within mounting distance behind the player.
    if which==Walk.Ings.HORSE and V.Reach.plot(state.player) and destination()!="":return -1
    if which==Walk.Ings.QUAD and V.Reach.plot(state.player):
        if cam.kind!=Cam.Kind.WALK or not cam.on_field():return -1
        if state.held or hud.packet>=0 or trimmer.cutting.tool or state.holding.barrow.pushing:return -1
        if hud.context!="" or destination()!="":return -1
        var offset:=state.ings.parks[which]-state.player
        if offset.dot(cam.forward())<=0.:return -1
    if which>=0:return which
    if cam.kind!=Cam.Kind.WALK or not cam.on_field():return -1
    var plot_visit:=Walk.Lots.near(state.player)
    if plot_visit>=0:return ALLOTMENT_ID+plot_visit
    if state.parish.enrolled:
        var lesson:=Walk.Parish.stop_at(state.player)
        if lesson>=0:return COURSE_ID+lesson
    var visitor:=Walk.Parish.near(state.player)
    if visitor>=0:return CALL_ID+visitor
    for j:int in Walk.Ings.Road.STOPS.size():
        var stand:=state.player-Walk.Ings.Road.STOPS[j]
        if absf(stand.y)<4.4 and absf(stand.x)<2.7:return STOP_ID+j
    if state.player.distance_to(Walk.Ings.Road.MEET)<4.5:return CREW_ID
    for i:int in Walk.Ings.Links.TEES.size():
        if state.player.distance_to(Walk.Ings.Links.TEES[i])<3.25:return TEE_ID+i
    var table:=Walk.Ings.table_near(state.player)
    if table>=0:return table+13
    if state.player.distance_to(Walk.Ings.GROUP)<3.55:return 4
    for i:int in Walk.Ings.PATCHES.size():
        if state.player.distance_to(Walk.Ings.PATCHES[i])<3.35:return 5+i
    if Walk.Ings.town(state.player):
        if state.player.distance_to(Walk.Ings.BREW)<3.:return TEA_ID
        if state.player.distance_to(Walk.Ings.BAKERY)<3.:return BREAD_ID
        if state.player.distance_to(Walk.Ings.LIBRARY)<2.65:return BOOK_ID
        var street:=estate.precinct
        for i:int in range(1,street.villagers.size()):
            if street.villagers[i].visible and state.player.distance_to(street.at[i])<2.15:return FRIEND_ID+i
    return -1

func shop_open()->bool:
    var now:=fmod(state.minute,1440.)
    return now>=390. and now<1080.

func local_hint()->String:
    var k:=local_target()
    # On foot the jump button doubles as mount. Its binding can differ
    # from the player's menu confirm button.
    var use:=(hud.jump_label() if hud.pad_active else "E")+"    "
    if k<0:
        if state.player.distance_to(Walk.Ings.CHAPEL)<11.:return "Pan lid swap   •   Walk up to a table" if not state.ings.all_fit() else "Old Chapel   •   Everyone’s got a lid"
        if Walk.Ings.cell(state.player)>=0:return "Lower Ings   ·   Soil %d / 100   ·   Cut wheat, then drill cover"%state.ings.quality(floori(state.minute/1440.))
        return ""
    if k>=ALLOTMENT_ID:
        var who:=k-ALLOTMENT_ID
        return use+("Talk to " if who<Walk.Lots.BOOK else "Inspect ")+Walk.Lots.NAMES[who]
    if k>=COURSE_ID:return use+"PDC   ·   "+Walk.Parish.LESSONS[k-COURSE_ID]
    if k>=CALL_ID:return use+Walk.Parish.WHO[k-CALL_ID]
    if k>=TEE_ID:return use+"Pitch & putt   ·   Hole "+str(Walk.Ings.Links.ORDER.find(k-TEE_ID)+1)
    if k>=FRIEND_ID:return use+"Chat to "+estate.precinct.PEOPLE[k-FRIEND_ID]
    if k==BOOK_ID:return use+"Read the library noticeboard"
    if k==TEA_ID or k==BREAD_ID:
        if not shop_open():return "Open 6.30 am – 6 pm"
        if k==TEA_ID:return use+"Pot of tea   ·   1p"
        return use+"Warm oatcake   ·   1p"
    if k==CREW_ID and state.trailer.lost:return "Recover the quad in Rides & dogs"
    if k==CREW_ID:return use+"Race Bea’s crew   ·   “Two laps. Quick!”"
    if k>=STOP_ID:return use+"Catch the 6 to "+Walk.Ings.Road.NAMES[1-(k-STOP_ID)]
    if k<4:return use+"Ride "+Walk.Ings.NAMES[k]
    if k>=13:
        var n:=k-13
        var label:="%s   •   %d cm pan"%[Walk.Ings.FOLK[n],Walk.Ings.PANS[n]]
        if state.ings.all_fit():return "Everyone’s got a lid!"
        return use+label+("   •   Try lid" if state.ings.lids[3] else "   •   %d cm spare"%state.ings.lids[n])
    if k==4:return use+"Talk to Jo   ·   "+Walk.Ings.GROUP_NAME
    var i:=k-5
    var label:=Walk.Ings.PLACES[i]
    if state.ings.plots&(1<<i):return use+label+"   •   Growing together"
    if not state.ings.joined:return use+label+"   •   Find the group"
    return use+("Plant together" if state.ings.consent&(1<<i) else "Ask the neighbours")+"   ·   "+label

# Only let the player turn a seal while standing at the cistern.
# The same check protects both the mouse and controller pathways.
func allotment_action(code:String)->bool:
    if code=="lot_exit":
        district_end()
        return true
    var locks:=["lot_key","lot_spiral","lot_bee"]
    var answer:=["lot_box","lot_rota"]
    if not code in locks and not code in answer:return false
    if clock.testing or hud.speaker!=Walk.Lots.TAP or Walk.Lots.near(state.player)!=Walk.Lots.TAP:return true
    var a:=state.lots
    if code in locks:
        if a.turn(locks.find(code)):
            if not a.wrong:sound.play("bloom")
            changed=true
    elif a.settle(answer.find(code)+1):
        var g:=state.garden
        g.basket[g.ids["broad_bean"]]+=1
        g.basket[g.ids["broad_bean" if a.pact==1 else "apple"]]+=1
        sound.play("bloom")
        changed=true
    return true

func parish_action(code:String)->bool:
    if clock.testing or hud.station>=0:return false
    if code=="leavevisit":
        district_end()
        return true
    if code.begins_with("call_"):
        var target:=code.trim_prefix("call_")
        if not target.is_valid_int() or int(target) not in range(Walk.Parish.AT.size()):return true
        var k:=int(target)
        district_end()
        hud.tip_left=0.
        travel(Walk.Parish.arrival(k))
        cam.yaw=PI if k<6 else 0.
        cam.pitch=-.19
        fresh_load=true
        return true
    var book:=state.parish
    var here:=Walk.Parish.near(state.player)
    if here<0 or here!=hud.speaker or not book.heard(here):return false
    var day:=state.day()
    var h:=state.holding
    if code in ["vote1","vote2","vote3"] and here==Walk.Parish.MEETING:
        var pick:=int(code.right(1))
        var first:=not book.badgers
        if first and pick==1 and h.logs<1:return true
        if not book.vote(pick,day):return true
        if first and pick==1:h.logs-=1
        h.trust+=1
        hud.message_line="Len has stood the contractor down. No cull." if first else "The plan is in the minutes. Visit Gran and check the wood as the seasons turn."
        sound.play("bloom")
    elif code=="bedding" and here==Walk.Parish.HOME and day!=book.muck_day:
        book.muck_day=day
        h.bag_pair()
        hud.message_line="One pair of manure and straw bags is ready for the next compost batch."
    elif code=="lend" and here==Walk.Parish.BANK and not book.helped:
        book.helped=1
        h.trust+=1
        hud.message_line="Fay has planted cover at Bare Bank. Have a look behind the shed."
    elif code=="stew" and here==Walk.Parish.GRAN and book.meals>0:
        book.meals-=1
        h.energy=mini(100,h.energy+22)
        h.protein_until=maxi(h.protein_until,state.minute)+1440
        hud.message_line="A hot bowl with Gran. Energy restored and a day of protein."
    else:return false
    changed=true
    return true

func local_use()->bool:
    var k:=local_target()
    if k<0:return false
    if k<4:
        ride_start(k)
        return true
    if k>=ALLOTMENT_ID:
        estate_open()
        if hud.menu!="Estate":return true
        hud.estate_tab=8
        hud.speaker=k-ALLOTMENT_ID
        if not state.lots.known(hud.speaker):sound.play("bloom")
        state.lots.mark(hud.speaker)
        changed=true
        return true
    if k>=COURSE_ID:
        estate_open()
        if hud.menu=="Estate":
            hud.estate_tab=9
            hud.course_stop=k-COURSE_ID
            hud.rethink=false
        return true
    if k>=CALL_ID:
        estate_open()
        if hud.menu!="Estate":return true
        hud.estate_tab=7
        hud.speaker=k-CALL_ID
        state.parish.visit(hud.speaker,state.day())
        changed=true
        return true
    if k>=TEE_ID:
        play_hole(k-TEE_ID)
        return true
    if k>=FRIEND_ID:
        var who:=k-FRIEND_ID
        var street:=estate.precinct
        street.linger[who]=4.
        var face:=street.at[who]-state.player
        street.villagers[who].rotation.y=atan2(face.x,face.y)
        hud.neighbour(street.PEOPLE[who],street.CHAT[who])
        return true
    if k==BOOK_ID:
        var n:=state.ings.count_plots()
        var text:="All eight troughs are planted. Take a cutting, leave a cutting. Jo’s got spare pots."
        for i:int in Walk.Ings.PATCHES.size():
            if state.ings.plots&(1<<i):continue
            text=Walk.Ings.REQUESTS[i] if state.ings.joined else "Eight places to grow food in town. Ask Jo under the striped canopy next to the library."
            break
        hud.neighbour(Walk.Ings.GROUP_NAME+"   /   %d of 8"%n,text)
        return true
    if k==TEA_ID or k==BREAD_ID:
        var place:="Tea rooms" if k==TEA_ID else "Pye’s Bakery"
        var folk:=state.holding
        if not shop_open():hud.neighbour(place,"Back at half six in the morning.")
        elif (folk.morale>=100 if k==TEA_ID else folk.energy>=100):hud.neighbour(place,"You’re right as rain. Save your penny for the trip home.")
        elif state.trade.pennies<1:hud.neighbour(place,"Keep your pennies. The number six is free, both ways.")
        else:
            state.trade.pennies-=1
            if k==TEA_ID:
                folk.morale=mini(100,folk.morale+12)
                hud.neighbour(place,"A pot for one, a seat in the square. You feel a little brighter.")
            else:
                folk.energy=mini(100,folk.energy+22)
                hud.neighbour(place,"Still warm from the griddle. That’ll put a spring in your step.")
            changed=true
        return true
    if k==CREW_ID:
        if state.trailer.lost:return true
        ride_start(Walk.Ings.QUAD)
        rides.links(state,true)
        return true
    if k>=STOP_ID:
        catch_bus(k-STOP_ID)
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
        hud.neighbour("Jo   /   "+Walk.Ings.GROUP_NAME,"Ask at the library before you plant. Then try Thimble End behind the terraces. Our beans are under lock and key!" if not state.lots.pact else "The new tenant’s just brought us a tin of beans. Bert still counts them. Twice.")
    elif not b.joined:
        hud.neighbour("A little patch of common ground","Jo’s at the green stall outside the library. Look for the brass dot on the map.")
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
            hud.neighbour(Walk.Ings.GROUP_NAME+"   /   %d of 8"%b.count_plots(),"Every bed is growing. Eight little gardens, one very long lunch." if b.plots==255 else "Together you tuck the plants in and give them a drink. Follow the green dots to the next bed.")
            sound.play("bloom")
    changed=true
    return true

func course_action(code:String)->void:
    if clock.testing or clock.waiting or clock.confirm or hud.station>=0:return
    var b:=state.parish
    var n:=Walk.Parish.ORCHARD
    if code=="pdc_visit":
        district_end()
        travel(Walk.Parish.arrival(n))
        cam.yaw=PI
        cam.pitch=-.19
        hud.toast("Pear Tree Croft    ·    Talk to Rani at the gate")
        return
    if code in ["pdc_join","pdc_notes"]:
        if hud.estate_tab!=7 or hud.speaker!=n or not b.heard(n) or Walk.Parish.near(state.player)!=n:return
        if code=="pdc_notes":
            if not b.enrolled or b.course<1:return
            hud.estate_tab=9
            hud.course_stop=b.course-1
            hud.rethink=false
            return
        b.enrolled=true
        changed=true
    elif hud.estate_tab!=9 or not b.enrolled:return
    if code=="pdc_home" and b.course==6:
        district_end()
        travel(V.SPAWN)
        return
    if code=="pdc_walk" or code=="pdc_join":
        district_end()
        if b.course<6:
            var target:=Walk.Parish.AT[n]+Walk.Parish.STATIONS[b.course]
            cam.yaw=(target-state.player).angle_to(Vector2.UP)
            cam.pitch=-.25
            hud.toast("Follow the gold marker    ·    %d   %s"%[b.course+1,Walk.Parish.LESSONS[b.course]])
        return
    if code.begins_with("pdc_read"):
        var tag:=code.trim_prefix("pdc_read")
        if tag.is_valid_int() and int(tag) in range(6) and (int(tag)<b.course or int(tag)==Walk.Parish.stop_at(state.player)):
            hud.course_stop=int(tag)
            hud.rethink=false
        return
    if code not in ["pdc_a","pdc_b"] or hud.course_stop!=b.course or b.course>=6:return
    if b.answer(state.player,hud.course_stop,0 if code=="pdc_a" else 1):
        changed=true
        hud.rethink=false
        sound.play("bloom")
    else:hud.rethink=true
