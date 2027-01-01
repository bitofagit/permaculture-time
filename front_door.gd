extends "res://yard_work.gd"
## Presentation and scenario selection. The running farm is still frozen
## until the player explicitly commits to a route out of the front door.
var vista:Camera3D
var vista_time:=0.
var home_root:=""

func dress_farmer()->void:
    var look:=hud.farmers.looks[hud.farmers.active]
    hud.outfit=hud.Tailor.sew(look)
    hud.Tailor.wear(farmer.rig,hud.outfit)
    hud.Tailor.wear(boots_view,hud.outfit)
    hud.Tailor.wear(lane.driver.rig,hud.outfit)
    climbing_rig.dress(look)

## Set up the title screen. Look in ui/start.gd for its painted buttons and
## front_action() below for what their IDs mean.
func front_open() -> void:
    if not vista:
        vista=Camera3D.new()
        add_child(vista)
    vista.fov=50.
    vista.make_current()
    hud.welcome=true
    hud.menu="Start"
    hud.front="home"
    hud.story_parent="modes"
    hud.career.setup(files.folder)
    if not captured and not checking:
        hud.farmers=hud.Roster.new()
        hud.farmers.setup(files.folder)
        dress_farmer()
    if not captured and not checking:hud.course.setup(files.folder)
    hud.hits.clear()
    field_light(-1)
    weather.drops.hide()
    weather.flakes.hide()
    front_tick(0.)

# An authored visit holds its light steady, including the return visit.
# Keep the same light for both halves of each comparison. The sun is a
# visual reference. Recorded hours in a letter belong to that grower.
func field_light(index:int)->void:
    var sun:=Vector3(.53,.64,.39)
    var haze:=.00265
    var cloud:=.18
    if index==2:
        cloud=.48
        haze=.0042
    elif index in [3,4,5]:
        cloud=.055
        sun=Vector3(.54,.86,.023) if index==5 else Vector3(.39,.87,.29)
        haze=.0036
    elif index in [6,7,8]:
        cloud=.096
        sun=Vector3(-.84,.51,-.23)
        haze=.0029
    elif index in [9,10,11]:
        cloud=.32
        haze=.0048
        sun=Vector3(.41,.81,-.62)
        if index==9:sun=Vector3(-.27,.8,-.64)
    weather.sync(0.,cloud,Vector3.ZERO,.91)
    weather.daylight(sun.normalized())
    weather.environment.fog_density=haze

func front_tick(dt:float) -> void:
    vista_time+=dt
    vista.position=Vector3(14.6+sin(vista_time*.092)*1.18,15.6+.28*cos(vista_time*.127),25.4)
    vista.look_at(Vector3(1.8,14.13,19.2))
    climbing_rig.foliage.set_shader_parameter("air_time",vista_time)
    climbing_rig.apple_mat.set_shader_parameter("air_time",vista_time)
    grove.meadow_mat.set_shader_parameter("farm_time",vista_time)
    lane.idle(dt,state)

func front_return() -> void:
    hud.hits.clear()
    if hud.front=="story":
        if hud.intro_leaf>0:hud.intro_leaf-=1
        else:hud.front="stories"
        return
    if hud.front=="legacy":
        if hud.inheritance.ask!="":hud.inheritance.action("no")
        elif hud.inheritance.watch:hud.inheritance.action("leave")
        else:hud.front=hud.origin_page
        return
    if hud.linking:
        hud.linking=false
        return
    if hud.visit:
        var v:=hud.visit
        if v.diagram:
            v.diagram=false
            return
        match v.screen:
            v.FIELD,v.NOTES,v.CHART:v.notes()
            v.TIME:v.find_owl()
            v.CAUSE:v.change(v.EVIDENCE if v.independent else v.FIELD)
            v.QUERY:v.revise()
            v.VERDICT,v.COACH,v.EVIDENCE:v.change(v.FIELD)
            v.PLAN:v.change(v.CAUSE)
        return
    if hud.front=="course" and hud.reviewing:
        hud.reviewing=false
        hud.after_review=false
    elif hud.front=="career":
        if hud.career.page in ["course","proposal"]:hud.career.action("visit")
        elif hud.career.page!="office":hud.career.action("office")
        else:hud.front=hud.story_parent
    elif hud.front=="confirm":
        hud.front="home" if hud.pending=="quick" else ("custom" if hud.pending=="custom" else "modes")
    elif hud.front=="biomes":hud.front=hud.case_parent
    elif hud.front in ["course","detective"]:hud.front=hud.story_parent
    elif hud.front in ["custom","survival"]:hud.front="modes"
    else:hud.front="home"

## Turn a choice on the title screen into a playable farm. Follow this route when
## adding a starting rule that should apply only to a fresh game.
func front_start(route:String,confirmed:bool=false) -> void:
    if route=="story":
        if not files.keep_autosave():
            hud.front="stories"
            hud.file_notice="Couldn’t keep your autosave. Check Load farm and free space before trying again."
            return
    elif not confirmed and not files.rows.is_empty():
        hud.pending=route
        hud.front="confirm"
        return
    hud.menu=""
    hud.welcome=false
    hud.file_notice=""
    cam.make_current()
    fresh_load=true
    changed=true
    rides.erase_tape()
    state.ings.park_for_start(route=="story")
    estate.recall_wildlife(state,{})
    wildlife.reset_wings()
    if route=="quick" and not state.parish.enrolled:
        hud.toast("New here?    F10   ·   Rani’s PDC tutorial at Pear Tree Croft")
        hud.tip_left=7.
    if route=="story":
        state.begin_story()
        cam.yaw=.69
        cam.pitch=-.69
        hud.toast("Lint   ·   G for goggles, then 3. Hold E on the soil in your orchard.   F10 for the farm book")
        hud.tip_left=15.
    if route=="creative":state.mode=Walk.Mode.CREATIVE
    if route=="developer":state.mode=Walk.Mode.DEV
    if state.mode!=Walk.Mode.FARM:hud.start_stage=1
    if route=="challenge":
        state.home.panels=false
        state.home.challenge=true
        state.trade.pennies=20
        state.trade.accept(0,state.minute)
        state.trade.accept(1)
        hud.toast("Village challenge   ·   F2 for requests   ·   J at home to buy solar")
        hud.tip_left=8.
    if route=="custom":
        var rules:=state.garden.rules
        rules.choose(hud.draft.values)
        if rules.values[rules.SKILLS]:state.experience.fill(Walk.USES)
        state.home.panels=rules.values[rules.SOLAR]!=0
        state.home.lightning=rules.values[rules.LIGHTNING]!=0
        var tank:=rules.values[rules.TANK]
        if tank!=1:
            var target:=state.water.BUTT_CAP if tank==2 else 0
            state.water.aquifer+=state.water.butt-target
            state.water.butt=target
        hud.toast("Custom scenario   ·   J inside the house for the network")
    until_save=INTERVAL

func enter_garden(index:int)->void:
    hud.origin_page=hud.front
    hud.inheritance=hud.Legacy.new()
    hud.inheritance.open(index,"" if captured or checking else files.folder)
    hud.front="legacy"

## The words on a menu can change. Its short action ID is how the drawing code and
## this handler agree which button was pressed.
func front_action(id:String) -> void:
    hud.hits.clear()
    if id=="front_back":front_return()
    elif hud.front=="legacy":
        if id.begins_with("plot_"):hud.inheritance.action(id.trim_prefix("plot_"))
    elif id=="make_garden":enter_garden(5)
    elif id=="coop_garden":enter_garden(6)
    elif id=="regional_garden" and hud.regions.site<4:enter_garden(hud.regions.site)
    elif id=="front_yes" and hud.front=="confirm":front_start(hud.pending,true)
    elif id=="choose_file":farm_menu(true)
    elif id=="continue_farm" and files.latest!="":
        load_present(files.latest)
    elif id=="stories":
        hud.front="stories"
        hud.file_notice=""
        hud.story_pick=0
    elif hud.front=="stories" and id=="wormfood":enter_garden(4)
    elif hud.front=="stories" and id=="inquiries":
        hud.story_parent="stories"
        inspector_action("atlas")
    elif hud.front=="stories" and id=="referrals":
        hud.story_parent="stories"
        hud.front="career"
        hud.career.action("office")
    elif id=="story":
        hud.intro_leaf=0
        hud.front="story"
    elif hud.front=="story" and id in ["story_next","story_skip"]:
        if id=="story_skip" or hud.intro_leaf>=2:front_start("story")
        else:hud.intro_leaf+=1
    elif id=="quick":front_start("quick")
    elif id=="biomes":
        hud.wildlife_card=false
        hud.case_parent=hud.front
        hud.front="biomes"
        hud.regions.reset(0)
    elif id=="atlas_wild":hud.wildlife_card=not hud.wildlife_card
    elif id.begins_with("atlas_"):
        hud.wildlife_card=false
        hud.regions.choose(id.trim_prefix("atlas_"))
        return
    elif id.begins_with("case_"):inspector_action(id.trim_prefix("case_"))
    elif id in ["modes","settings","mods","community"]:hud.front=id
    elif id=="front_folder":
        var path:=ProjectSettings.globalize_path("user://overrides")
        if DirAccess.make_dir_recursive_absolute(path)==OK:OS.shell_open(path)
    elif id.begins_with("link") and hud.front=="community":
        var link:=id.trim_prefix("link").to_int()
        if link in range(hud.LINKS.size()):OS.shell_open(hud.LINKS[link])
    elif id.begins_with("pick"):hud.mode_index=clampi(id.trim_prefix("pick").to_int(),0,hud.INDEX.size()-1)
    elif id=="enter_mode":
        hud.story_parent="modes"
        var route:=hud.INDEX[hud.mode_index].to_lower()
        match route:
            "inspector gardener":
                inspector_action("fly")
            "consultant":
                hud.front="career"
                hud.career.action("office")
            "survival":
                hud.front="survival"
                hud.drill.reset()
            "custom scenario":hud.front="custom"
            "worm food":enter_garden(4)
            _:front_start(route)
    elif id.begins_with("career_"):hud.career.action(id.trim_prefix("career_"))
    elif id.begins_with("drill_"):hud.drill.action(id.trim_prefix("drill_"))
    elif id=="custom_start":front_start("custom")
    elif id=="reset_rules":hud.draft=hud.Rules.new()
    elif id.begins_with("slider"):
        hud.slider=clampi(id.trim_prefix("slider").to_int(),0,2)
        hud.adjust_slider(hud.slider,hud.pointer.x)
    elif id.begins_with("rule"):
        var index:=id.trim_prefix("rule").to_int()
        if index>=3 and index<hud.Rules.BOUNDS.size():
            hud.draft.values[index]=(hud.draft.values[index]+1)%(hud.Rules.BOUNDS[index]+1)

# A field visit borrows the title screen's daylight, never the farm's
# clock, inventory, player transform or save slot. Retire the temporary
# camera before starting another case, even within the same frame.
func inspector_action(id:String)->void:
    if id=="pace":
        hud.easy_visit=not hud.easy_visit
        return
    var v:=hud.visit
    hud.hits.clear()
    hud.pointer=Vector2(-300,-300)
    var c:=hud.course
    if id=="link":
        if c.grades.has(c.cards[c.selected].key) and (hud.reviewing or (v and v.solved())):hud.linking=true
        return
    if id=="link_back":
        hud.linking=false
        return
    if id=="partner" and hud.linking:
        var peer:=c.partner()
        hud.linking=false
        inspector_action("atlas")
        c.selected=peer
        return
    if id=="level" and not v:
        hud.self_directed=not hud.self_directed
        return
    if id=="compare" and hud.reviewing:
        hud.after_review=not hud.after_review
        return
    hud.after_review=false
    if id=="review":
        hud.reviewing=not hud.reviewing
        return
    hud.reviewing=false
    if id.begins_with("pick") or id.begins_with("region"):
        var row:=id.trim_prefix("pick").trim_prefix("region").to_int()
        c.selected=clampi(row*3 if id.begins_with("region") else row,0,c.cards.size()-1)
        return
    if id in ["leave","start","again","atlas","fly","trial"]:
        var revisit:=id=="trial" or (id=="again" and v!=null and v.trial!=null)
        if revisit and not c.grades.has(c.cards[c.selected].key):return
        cam.pad_sprint=false
        if v:
            var current:=v.assignment
            c.selected=c.next(current+1) if id=="start" or (v.solved() and id=="leave") else current
            vista.make_current()
            v.hide()
            v.queue_free()
            hud.visit=null
        if id in ["leave","atlas"]:
            if v:field_light(-1)
            hud.front=hud.story_parent if id=="leave" else "course"
            return
        field_light(c.selected)
        hud.front="detective"
        hud.visit=hud.Visit.new()
        add_child(hud.visit)
        hud.visit.open(c.selected,hud.high,hud.easy_visit,revisit,hud.self_directed)
        hud.Tailor.wear(hud.visit.pilot.rig,hud.outfit)
        hud.Tailor.wear(hud.visit.boots_view,hud.outfit)
        return
    if not v:return
    match id:
        "back":front_return()
        "notes":v.notes()
        "map":v.map_toggle()
        "entries":v.change(v.NOTES)
        "diagram":
            if not v.trial and v.screen in [v.NOTES,v.TIME,v.CHART]:
                v.diagram=not v.diagram
        "experiment":
            if v.diagram and v.can_model():v.experiment=not v.experiment
        "present":v.present()
        "revise":v.revise()
        "resume":v.change(v.FIELD)
        "casual","lead":
            if id=="lead":v.hint=v.missing()
            if v.time_over or id=="casual":
                v.relaxed=true
                v.time_over=false
            v.change(v.FIELD)
        "report":v.find_owl()
        "rethink":
            if v.talking():v.change(v.CAUSE)
        _:
            var n:=id.right(1).to_int()
            if id.begins_with("offer"):v.offer(n)
            elif id.begins_with("pin") and n<4 and v.active(n):
                v.hint=-1 if v.hint==n else n
                v.change(v.FIELD)
            elif id.begins_with("reason") and n<3 and v.screen==v.CAUSE:
                v.diagnosis=n
                if v.trial:
                    v.change(v.VERDICT)
                    if v.solved():c.record_return(v.assignment)
                else:v.change(v.PLAN)
            elif id.begins_with("fix") and n<3 and v.screen==v.PLAN:
                v.remedy=n
                v.change(v.VERDICT)
                if v.solved():
                    v.course_solved=true
                    c.record_visit(v.assignment,v.total(),v.independent)

func network_action(id:String) -> void:
    var h:=state.home
    if id=="front_back":
        hud.menu=""
        hud.hits.clear()
        return
    var year:=floori(state.minute/float(clock.YEAR))
    if id=="panel":
        if not h.panels and state.trade.pennies>=h.PANEL_COST:
            h.panels=true
            state.trade.pennies-=h.PANEL_COST
            hud.news="Panels fitted. Daylight now charges the battery."
        else:hud.news="Earn 20 p from a neighbour or a sale first."
        return
    if id not in ["swap","meet","visit"]:return
    if not state.garden.rules.neighbours():
        hud.news="The village network is off in a solo scenario."
        return
    if h.charge<h.LAPTOP:
        hud.news="Battery low. Wait for sunlight or use the panel order."
        return
    match id:
        "swap":
            if h.swap==year:return
            var apple:int=Garden.ids["apple"]
            if state.garden.basket[apple]<1:
                hud.news="Bring one apple in your basket to exchange for a broad bean start."
                return
            state.garden.basket[apple]-=1
            h.swap=year
            hud.no_dig=false
            hud.packet=Garden.ids["broad_bean"]
            hud.start_stage=1
            hud.news="Seed swap   ·   One broad bean start selected. Plant with E."
        "meet":
            if h.convergence==year:return
            h.convergence=year
            var tool:=1
            for i:int in range(2,6):
                if state.experience[i]<state.experience[tool]:tool=i
            state.experience[tool]+=1
            hud.news="Convergence workshop   ·   +1 practice with the "+Walk.TOOLS[tool].to_lower()+"."
        "visit":
            if h.mentor:return
            h.mentor=true
            state.experience[5]=maxi(Walk.USES,state.experience[5])
            hud.news="Low Beck’s water tour   ·   Hosepipe unlocked for planning."
    h.charge-=h.LAPTOP

func ramble_open() -> void:
    if clock.testing or clock.confirm or hud.resting or cam.clamber>0. or not cam.on_field():
        hud.toast("Return to the ground in the present to take a walk")
        return
    if hud.ramble:return
    dragging=""
    hud.hits.clear()
    cam.pad_sprint=false
    hud.menu="Valley"
    if state.holding.barrow.pushing:park_cart(false)
    estate.quality(hud.high)
    hud.ramble=estate.trail
    hud.ramble.world=state
    var nearby:=V.Reach.apron(state.player)<=0.
    hud.ramble.pos=state.player-V.Reach.ORIGIN if nearby else V.Reach.T.HOME
    hud.ramble.high_water=nearby and V.Reach.Vale.Canal.deck_at(state.player,cam.feet.floor_y(state,state.player)+cam.up)
    hud.ramble.pitch=cam.pitch if nearby else -.215
    hud.ramble.yaw=cam.yaw if nearby else 0.
    hud.ramble.seated=false
    hud.ramble.journal=false
    hud.ramble.town=false
    hud.ramble.atlas=false
    hud.ramble.binoculars=false
    hud.ramble.walker.hide()
    hud.ramble.equip(0)
    hud.ramble.country.move(hud.ramble.pos,true)
    hud.ramble.update(0.,Vector2.ZERO)
    hud.ramble.eye.make_current()
    farmer.hide()
    boots_view.hide()
    hud.Tailor.wear(hud.ramble.walker.rig,hud.outfit)
    hud.Tailor.wear(hud.ramble.boots_view,hud.outfit)
    sound.rill.volume_db=-60.
    sound.sync(0.,0.,0.,0.,1,true,false,0.)

func ramble_close() -> void:
    cam.pad_sprint=false
    if V.Reach.apron(state.player)<=0. or V.Reach.apron(hud.ramble.pos+V.Reach.ORIGIN)>=0.:
        state.player=hud.ramble.pos+V.Reach.ORIGIN
        cam.feet.up=V.Reach.Vale.Canal.PATH-cam.feet.floor_y(state,state.player) if hud.ramble.high_water and V.Reach.Vale.Canal.deck(state.player) else 0.
        state.pace=Vector2.ZERO
        cam.yaw=hud.ramble.yaw
        cam.pitch=hud.ramble.pitch
    hud.ramble.journal=false
    hud.ramble.seated=false
    hud.ramble.binoculars=false
    hud.ramble.equip(0)
    hud.ramble.walker.hide()
    hud.ramble.boots_view.hide()
    estate.detail_anchor=hud.ramble.pos
    hud.ramble=null
    hud.hits.clear()
    hud.menu=""
    cam.make_current()
    changed=true
    fresh_load=true
    # Return quietly to the same spot and camera.

func rambler_input(event:InputEvent) -> void:
    var trail:=hud.ramble
    if event is InputEventKey:
        var k:=event as InputEventKey
        if not k.pressed or k.echo:return
        match k.keycode:
            KEY_0,KEY_1,KEY_2,KEY_3:trail.equip(k.keycode-KEY_0)
            KEY_F4:ramble_close()
            KEY_ESCAPE,KEY_B:
                trail.journal=not trail.journal
                trail.town=false
            KEY_R:
                trail.journal=true
                trail.town=false
                trail.atlas=true
            KEY_G:
                if not trail.seated and not trail.journal:trail.binoculars=not trail.binoculars
            KEY_E:trail.interact()
        hud.hits.clear()
    elif event is InputEventMouseMotion:
        var m:=event as InputEventMouseMotion
        if trail.journal:
            hud.pointer=m.position
            return
        var gain:=.0025*cam.look_gain*(trail.zoom/69. if trail.binoculars else 1.)
        var turn:=m.screen_relative if not m.screen_relative.is_zero_approx() else m.relative
        trail.yaw-=turn.x*gain
        trail.pitch=clampf(trail.pitch-turn.y*gain,-1.41,1.46)
    elif event is InputEventMouseButton:
        var btn:=event as InputEventMouseButton
        if not btn.pressed:return
        if trail.journal:
            var hit:=hud.clicked(btn.position)
            if hit.begins_with("trail_"):
                trail_action(hit)
                return
            match hit:
                "print_notes":hud.book_command("print_notes")
                "walk_done":ramble_close()
                "walk_more":
                    trail.journal=false
                    trail.town=false
        elif btn.button_index==MOUSE_BUTTON_LEFT:trail.interact()
        elif btn.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
            trail.zoom=clampf(trail.zoom+2.*btn.factor*(1. if btn.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1.),6.,35.)
    elif event is InputEventPanGesture:
        trail.zoom=clampf(trail.zoom+(event as InputEventPanGesture).delta.y,6.,35.)

func trail_action(id:String)->void:
    var r:=hud.ramble
    var h:=state.holding
    hud.hits.clear()
    if id=="trail_map":
        r.atlas=true
        r.page=floori(r.destination/5.)
    elif id=="trail_animals":r.atlas=false
    elif id.begins_with("trail_page"):r.page=clampi(id.trim_prefix("trail_page").to_int(),0,5)
    elif id.begins_with("trail_pin"):
        r.destination=clampi(id.trim_prefix("trail_pin").to_int(),0,29)
        r.journal=false
    elif id.begins_with("trail_go"):r.travel_to(id.trim_prefix("trail_go").to_int())
    elif r.town:
        var week:=floori(state.day()/7.)
        var t:=state.trade
        var g:=state.garden
        if id in ["trail_sell","trail_logs"] and not g.rules.market():
            r.report="No trading in this scenario."
            return
        if id not in ["trail_sell","trail_logs"] and not g.rules.neighbours():
            r.report="The village is quiet in a solo scenario."
            return
        match id:
            "trail_give","trail_sell":
                if id=="trail_give" and h.shared==week:r.report="The basket is full. Come back next week."
                elif g.basket[0]<1:r.report="Bring an apple in your basket from the tree by the gate."
                else:
                    g.basket[0]-=1
                    if id=="trail_give":
                        h.trust+=2
                        h.shared=week
                        h.morale=mini(100,h.morale+5)
                        r.report="The volunteers pass your apple down the table. Someone pulls up a chair for you."
                    else:
                        t.pennies+=t.price(0)
                        t.sold+=1
                        r.report="An apple sold. Your purse is a little heavier."
            "trail_logs":
                if t.pennies<2:r.report="You need 2 p for two logs."
                else:
                    t.pennies-=2
                    h.logs+=2
                    r.report="Two dry logs for the hearth. You have %d."%h.logs
            "trail_speak":r.report="Mabel   ·   "+hud.remark(1)
            "trail_kit":r.report="Kit   ·   "+hud.remark(2)
            "trail_council":
                if h.trust<4:r.report="Help a few neighbours before calling a workday."
                elif h.event_week==week:r.report="One workday per week. Let everyone rest."
                elif t.pennies<4:r.report="The village hall costs 4 p."
                else:
                    t.pennies-=4
                    h.event_week=week
                    h.trust+=1
                    h.extra+=2
                    r.report="Everyone turns the heap. Two portions of compost come home with you."

func yard_open(tab:int=0)->void:
    if not Walk.Ings.owns(state.player):
        hud.toast("Return to the farm to manage your holding.")
        return
    if clock.testing or clock.confirm or hud.resting or hud.growing:
        hud.toast("Manage the household in the present")
        return
    hud.yard_at=cam.focus if cam.overhead() else cam.aim
    hud.menu="Holding"
    hud.show_figures=false
    hud.yard_tab=tab
    if tab==6:hud.draft_field(hud.stock_kind,hud.yard_at)
    hud.yard_note="Professor Lint   ·   "+hud.remark(0)
    hud.hits.clear()
    dragging=""

func household(id:String)->void:
    var h:=state.holding
    var t:=state.trade
    var g:=state.garden
    hud.hits.clear()
    if id=="figures":
        hud.show_figures=not hud.show_figures
        return
    if id=="front_back" and hud.sky_site:
        hud.sky_site=false
        hud.confirm_clear=false
        hud.plan_message=""
        ranch.clear_preview()
        for key:String in previous_site_view:
            if key=="following":hud.following=previous_site_view[key]
            else:cam.set(key,previous_site_view[key])
        previous_site_view.clear()
        present(0.)
        return
    if id=="front_back":
        hud.menu=""
        changed=true
        return
    if id=="farm_family" and not clock.testing:
        hud.yard_tab=7
        return
    if hud.yard_tab==7 and id.begins_with("farm_") and not clock.testing:
        flock_visit(id)
        return
    if id=="farm_drive":
        visit_high_fields()
        return
    if id=="yardtab6" or id=="farm_pens":
        hud.yard_tab=6
        hud.draft_field(hud.stock_kind,hud.yard_at)
        return
    if id.begins_with("pen_") and hud.yard_tab==6 and not clock.testing:
        field_action(id)
        return
    if id.begins_with("yardtab"):
        hud.yard_tab=clampi(id.trim_prefix("yardtab").to_int(),0,5)
        hud.yard_note=str(["With practice the work gets easier. Look after one another.","Rotate runs before the ground turns bare. The first shelters use salvaged timber.","Mulch helps soil life. Roots need room, air and moisture too.","A full battery cannot store more. Rotavating uses 3 Wh per pass.","Habitat encourages visitors. It never guarantees a pest-free crop.","Recruit in People. The helper rotates through ready jobs each morning. Today’s bedding is available tomorrow."][hud.yard_tab])
        return
    if not id.begins_with("farm_") or clock.testing:return
    var msg:=""
    match id.trim_prefix("farm_"):
        "idle":
            clock.rate=0
            clock.paused=false
            hud.menu=""
            hud.clean=true
            hud.quiet_garden=true
            hud.turn_left=0.
        "ivy":
            var p:=hud.yard_at.round()
            var cell:=V.cell(p)
            if not p.is_finite() or not state.practicable(cell) or p!=V.position_of(cell) or absf(p.x-V.channel(p.y))<1.5:msg="Point at open soil beside a field wall first."
            elif g.soil.ivy.has(cell) or g.nearest(p,.65)>=0:msg="Something is already growing here."
            elif g.soil.ivy.size()>=16:msg="All sixteen ivy cuttings are growing."
            else:
                g.soil.ivy[cell]=0
                msg="Aerial roots can grip the stone here." if g.Zone.wall(p).is_finite() else "No wall in reach. This cutting will creep along the ground."
        "ivy_view":
            if g.soil.ivy.is_empty():msg="Plant a cutting first. In bird’s-eye view use the map centre."
            else:
                var cells:=g.soil.ivy.keys()
                cells.sort()
                hud.ivy_cursor=posmod(hud.ivy_cursor+1,cells.size())
                var ivy_cell:int=cells[hud.ivy_cursor]
                var point:=V.position_of(ivy_cell)
                var support:=g.Zone.wall(point)
                hud.menu=""
                cam.change(Cam.Kind.BIRD,state)
                cam.focus=point
                cam.yaw=PI if support.y<0 else 0.
                cam.angle=.57
                cam.altitude=5.6
                hud.toast("Ivy   ·   Clinging to stone" if support.is_finite() else "Ivy   ·   Creeping across soil")
        "wall":
            h.wall=true
            msg="A dry wall with crevices. Look near the sunlit stones during the day."
        "pond_view":
            hud.menu=""
            hud.following=false
            cam.change(Cam.Kind.BIRD,state)
            cam.focus=h.MERE
            cam.yaw=PI
            cam.angle=.79
            cam.altitude=5.65
            hud.toast("Duck pond   ·   Watch the flock after release")
        "pond":
            h.pond=true
            msg="A shallow refuge in the hollow. Look for frogs after dark."
        "manual":
            hud.menu="Almanac"
            hud.book_command("manual")
        "today":msg=h.S.TASKS[h.S.month(state.minute)]
        "meal":
            var k:=8 if g.basket[8]>0 else 0
            if h.day_meal==state.day():msg="You have already eaten today."
            elif g.basket[k]<=0:msg="Bring a broad bean or apple in your basket."
            else:
                g.basket[k]-=1
                h.health=mini(100,h.health+3)
                h.energy=mini(100,h.energy+25)
                h.morale=mini(100,h.morale+3)
                if k==8:h.protein_until=state.minute+1440
                h.day_meal=state.day()
                msg="A bowl of beans. Extra practice for one day." if k==8 else "Apple supper. Energy restored."
        "ask":
            hud.narrator=(hud.narrator+1)%3
            msg=str(["Professor Lint","Mabel","Kit"][hud.narrator])+"   ·   "+hud.remark(hud.narrator)
        "employee","volunteer":
            if not g.rules.neighbours():msg="No recruitment in a solo game."
            elif h.worker:msg="Someone is already helping. A tea break lifts their spirits."
            elif id=="farm_employee" and t.pennies<3:msg="Earn 3 p before offering a job."
            elif id=="farm_volunteer" and h.trust<4:msg="Let people get to know you first. Try a delivery or share a little food."
            else:
                h.worker=2 if id=="farm_employee" else 1
                if h.worker==2:t.pennies-=3
                state.common.new_hand()
                h.spirit=74
                msg="Nell has an extra pair of hands. Planned jobs take less time."
        "restteam":
            if not h.worker or t.pennies==0:msg="A tea break needs a helper and 1 p."
            else:
                t.pennies-=1
                h.spirit=mini(100,h.spirit+18)
                state.common.recover(40)
                msg="A pot of tea, a stretch and a good natter."
        "dog":
            if not h.dog:
                h.dog=true
                msg="Meet Bracken. Choose Gather sheep to send the dog out."
            else:
                h.herd=not h.herd
                msg="Bracken circles the eastern flock." if h.herd else "Bracken returns to heel."
        "hens","pigs":
            var hen:=id=="farm_hens"
            if not state.move_pen(state.minute,hen):msg="A crop occupies the next pitch. Harvest it before moving."
            else:
                var spot:=h.hens if hen else h.pigs
                msg="Pitch %d ready in the east field. Check again after 07:00."%(spot+1)
        "duck_plan":
            hud.yard_tab=6
            hud.draft_field(h.P.DUCK,Vector2(12,-6))
            if h.fields.index(h.P.DUCK)<0:field_action("pen_build")
        "ducks":
            if h.housed(state.minute) and h.walk_to_water.is_empty():msg="The way to water is blocked."
            elif h.fields.index(h.P.DUCK)>=0 and not h.housed(state.minute):msg="Wait for the duck house to be ready."
            elif not h.ducks and not h.housed(state.minute):
                h.ducks=true
                msg="Duck house built. Release the flock once a day."
            elif h.release==state.day():msg="The ducks already ran today."
            else:
                h.let_out(state.day(),state.minute)
                sound.play_take("duck_quack_close")
                msg="The ducks head for the hollow. Slug activity falls along their route."
        "automatic":
            if not h.ducks and not h.housed(state.minute):msg="Build the duck house first."
            else:
                h.duck_auto=not h.duck_auto
                msg="Daily release enabled." if h.duck_auto else "You control the gate."
        "blend":msg=h.mix(state.minute)
        "litter":
            msg="Straw and droppings are ready to compost. Mix a batch." if h.take_bedding() else "The run needs two units of bedding before you can collect."
        "duty0","duty1","duty2","duty3":
            var job:=id.right(1).to_int()
            h.tasks^=1<<job
            msg="Changes start at the next 07:00 round." if h.worker else "Recruit a helper under People. Until then the rota waits."
            if not h.tasks:h.last_task=0
        "rota_off":
            h.tasks=0
            h.last_task=0
            h.next_task=0
            msg="No recurring jobs. Your helper can still help with planned work."
        "net","tunnel":
            if state.place_cover(hud.yard_at,1 if id=="farm_net" else 2):msg="Frame in place. Check the bed with the sun and root lenses."
            else:msg="Find a clear patch away from paths, buildings or trees and reopen Farm & crew."
        "clear":
            h.cover=0
            h.centre=-1
            msg="Frame packed away. Rain can reach the whole bed."
        "mill":
            h.wheel=not h.wheel
            msg="Wheel connected. Only runoff leaving the catchment earns charge." if h.wheel else "Wheel uncoupled."
        "tank":msg="A millimetre of rain across this 15 m² roof gives 15 litres before overflow. The hose draws tank water first."
        "burn":msg="The hearth is alight." if h.fire(state.minute) else ("The fire is still warm." if h.burn_until>state.minute else "Out of logs.")
        "stoke":
            h.auto_fire=not h.auto_fire
            msg="The timer checks every winter midnight." if h.auto_fire else "Back to manual stoking."
        "supply":msg="%d logs left. %d hours of warmth remain."%[h.logs,ceili(maxi(0,h.burn_until-state.minute)/60.)]
    hud.yard_note=msg
    changed=true

var previous_site_view:Dictionary={}
func field_action(id:String)->void:
    var h:=state.holding
    var k:=hud.stock_kind
    var n:=h.fields.index(k)
    hud.plan_message=""
    if id=="pen_practice":
        round_up(k,true)
        return
    if id.begins_with("pen_kind"):
        var which:=id.trim_prefix("pen_kind").to_int()
        if which>=0 and which<h.P.NAMES.size():hud.draft_field(which,hud.plan_pin)
        return
    if n<0:
        if id!="pen_place":hud.confirm_clear=false
        if id.begins_with("pen_nudge"):
            var dir:Vector2=[Vector2.RIGHT,Vector2.DOWN,Vector2.UP,Vector2.LEFT][id.right(1).to_int()]
            hud.plan_pin=(hud.plan_pin+dir).clamp(Vector2(-37,-37),Vector2(37,37))
            if hud.sky_site:cam.focus=hud.plan_pin.lerp(h.MERE,.5) if k==h.P.DUCK else hud.plan_pin
            return
        match id:
            "pen_ground":
                var q:=cam.pick(hud.pointer,state)
                if q.is_finite():hud.plan_pin=q.round().clamp(Vector2(-37,-37),Vector2(37,37))
            "pen_left","pen_right":hud.site_turn=posmod(hud.site_turn+(1 if id=="pen_right" else -1),4)
            "pen_roof":hud.site_roof=(hud.site_roof+1)%4
            "pen_map":
                hud.plan_pin=((hud.field_centre-hud.pointer)/hud.MAP_SCALE).round().clamp(Vector2(-37,-37),Vector2(37,37))
            "pen_find":
                hud.suggest_site()
                if hud.sky_site:cam.focus=hud.plan_pin
            "pen_fence":
                if k!=h.P.BEE:hud.fence_choice=(hud.fence_choice+1)%(3 if h.P.nettable(k) else 2)
            "pen_build":
                previous_site_view.clear()
                for key:String in ["kind","yaw","angle","altitude","focus","lift","lens","free_pointer","mag","optic","pitch","pose"]:
                    previous_site_view[key]=cam.get(key)
                previous_site_view["following"]=hud.following
                hud.sky_site=true
                cam.lens=0.
                hud.following=false
                cam.change(Cam.Kind.BIRD,state)
                cam.yaw=V.NORTH
                cam.angle=1.36
                cam.altitude=16.5
                cam.focus=hud.plan_pin
                if k==h.P.DUCK:
                    cam.focus=hud.plan_pin.lerp(h.MERE,.5)
                    cam.altitude=clampf(hud.plan_pin.distance_to(h.MERE)*1.25+8.,18.,93.)
                cam.lift=1.
                present(0.)
            "pen_place":
                if not hud.sky_site:return
                if not hud.confirm_clear and not state.to_clear(k,hud.plan_pin,hud.site_turn).is_empty() and state.site_issue(k,hud.plan_pin,hud.site_turn)=="":
                    hud.confirm_clear=true
                    return
                hud.plan_message=state.start_field(k,hud.plan_pin,hud.fence_choice,hud.site_turn,hud.site_roof)
                if hud.plan_message=="":
                    changed=true
                    hud.sky_site=false
                    hud.confirm_clear=false
                    ranch.clear_preview()
                    previous_site_view.clear()
                    field_action("pen_watch")
                    present(0.)
        return
    var row:=h.fields.pens[n]
    if id in ["pen_watch","pen_view"]:
        hud.menu=""
        hud.following=false
        cam.change(Cam.Kind.BIRD,state)
        cam.focus=h.P.site(row)
        cam.altitude=11.
        cam.angle=.85
        cam.yaw=h.P.axis(row[h.P.TURN])+.25
        if id=="pen_watch" and row[h.P.READY]>state.minute:
            hud.watching_build=true
            hud.resting=true
            wake=row[h.P.READY]
            clock.rate=clock.RATES.size()-2
            clock.paused=false
        return
    if state.minute<row[h.P.READY]:return
    match id:
        "pen_sell":
            if row[h.P.GOODS_HELD]==0:hud.plan_message="No goods ready. Check the next 07:00 round."
            else:
                state.trade.pennies+=row[h.P.GOODS_HELD]
                hud.plan_message="Sold for %d p."%row[h.P.GOODS_HELD]
                row[h.P.GOODS_HELD]=0
        "pen_care":
            var fills:=mini(4-row[h.P.WATER],floori(state.water.butt/2000.))
            state.water.butt-=fills*2000
            state.water.vapour+=fills*2000
            row[h.P.WATER]+=fills
            hud.plan_message="Trough full." if row[h.P.WATER]==4 else "Not enough stored rain. Rest the ground while the tank refills."
        "pen_rest":
            row[h.P.REST]=1-row[h.P.REST]
            hud.plan_message="Sheltered until you resume. Ground recovers each dawn." if row[h.P.REST] else "Back on pasture."
        "pen_fix":
            if row[h.P.LOOSE]:
                round_up(k,false)
            elif row[h.P.FENCE]>=(2 if h.P.nettable(k) else 1):hud.plan_message="Best available boundary already fitted."
            elif state.mode==Walk.Mode.FARM and h.logs<1:hud.plan_message="A stronger boundary needs one log."
            else:
                if state.mode==Walk.Mode.FARM:h.logs-=1
                row[h.P.FENCE]+=1
                h.fields.revision+=1
                hud.plan_message="Boundary improved."
    changed=true

func present(_dt:float)->void:pass

# Compost can be trialled even though the rest of the household menu
# stays in the present. Only successful changes become timeline events.
func open_compost()->void:
    if not clock.editable() or hud.growing or hud.resting or hud.sky_site:
        hud.toast("Pause or wait for the timeline")
        return
    hud.compost_message=""
    hud.menu="Compost"
    hud.hits.clear()
    dragging=""
    hud.hand_cell=-1
    if not clock.testing and cam.kind==Cam.Kind.LENS and cam.sample_hit and V.Reach.plot(cam.aim) and cam.on_field():
        var cell:=hud.nutrient_cell()
        var p:=V.position_of(cell)
        if p.distance_to(state.player)<=3.55 and grove.tool_clear(state.player,p,false):
            hud.hand_cell=cell

func compost_action(id:String)->void:
    hud.hits.clear()
    var h:=state.holding
    if id=="front_back":
        hud.menu=""
        return
    if not clock.editable():return
    match id:
        "find_cart":
            if clock.testing:return
            hud.menu=""
            hud.find_cart=not hud.find_cart
            hud.clean=false
            if hud.find_cart:
                if cam.kind!=Cam.Kind.WALK:cam.change(Cam.Kind.WALK,state)
                if state.held or hud.packet>=0:choose(0)
                hud.toast("Follow the brass marker to the barrow")
        "gather_litter":
            if not h.take_bedding():
                hud.compost_message="You need two units. Check your pens after the morning round."
                return
            hud.compost_message="Manure and straw collected. The next mix will use this pair first."
            clock.remember(["bedding"])
        "mix_heap":
            var free:=h.heap<0
            hud.compost_message=h.mix(state.minute)
            if free and h.heap>=0:clock.remember(["mix"])
        "heap_time":
            if not clock.testing:return
            hud.menu=""
            if h.heap>=0:
                # Target the exact farm minute even when the mix predates T.
                clock.fast=0
                clock.project()
                clock.seek(h.heap-clock.anchor-clock.was_remainder)
            else:clock.days(1)
            hud.toast("Forecasting   ·   F9 to check your heap")
        "dress_here":
            if clock.testing or hud.hand_cell<0:return
            var i:=hud.hand_cell
            if not state.spread_compost(i,true):
                hud.compost_message=state.spread_issue(i)
                return
            hud.menu=""
            hud.watch_cell=i
            hud.toast("Compost spread   ·   Watch the slow nitrogen reserve")
        "spread":
            if state.compost_left()<=0:
                hud.compost_message="All portions are used or reserved. Finish a batch or undo a job."
                return
            hud.menu=""
            if cam.kind!=Cam.Kind.PLAN:cam.change(Cam.Kind.PLAN,state)
            hud.packet=-1
            hud.no_dig=false
            hud.brush=Garden.SPREAD
            hud.layer=2
            hud.kit=false
            hud.readout=false
            hud.plain=false
            hud.following=false
            hud.collapsed=false
            hud.clean=false
            hud.watch_cell=-1
            last_tile=-1
            hud.toast("Paint a bed, then Play   ·   One portion per square metre")
    changed=true

const Courtship:=preload("res://render_3d/courtship.gd")
var courtship:Courtship

func flock_visit(id:String)->void:
    if courtship or clock.testing:return
    var h:=state.holding
    var k:=h.P.SHEEP
    var n:=h.fields.index(k)
    if id=="farm_invite" or id=="farm_replay":
        # Change the farm once, on deliberate invitation, not at the end
        # of the shot. Skipping, replaying and losing focus are harmless.
        if id=="farm_invite":
            if not h.lambing.invite(h.fields,state.minute):return
            changed=true
        courtship=Courtship.new()
        add_child(courtship)
        courtship.eye.make_current()
        hud.hide()
        return
    if id=="farm_fold":
        hud.yard_tab=6
        hud.draft_field(k,Vector2(-31,0))
        if n<0:field_action("pen_build")
        return
    if n<0 or id not in ["farm_due","farm_look"]:return
    var age:=h.lambing.age(state.minute)
    if h.lambing.joined<0 or (id=="farm_due")!=(age<0):return
    hud.stock_kind=k
    field_action("pen_view")
    cam.focus+=Vector2(0.,1.34).rotated(-h.P.axis(h.fields.pens[n][h.P.TURN]))
    cam.altitude=8.7
    cam.angle=.95
    if id=="farm_due":
        begin_time()
        clock.project()
        clock.seek(h.lambing.due()-state.minute)
        hud.toast("Lambing forecast   ·   Return to the pin to leave today untouched")
    present(0.)

func end_visit()->void:
    if not courtship:return
    cam.make_current()
    courtship.queue_free()
    courtship=null
    hud.show()
    hud.queue_redraw()
