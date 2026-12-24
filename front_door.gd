extends "res://farm_session.gd"
## Presentation and scenario selection. The running farm is still frozen
## until the player explicitly commits to a route out of the front door.
var vista:Camera3D
var vista_time:=0.
var home_root:=""

func front_open() -> void:
    if not vista:
        vista=Camera3D.new()
        add_child(vista)
    vista.fov=50.
    vista.make_current()
    hud.welcome=true
    hud.menu="Start"
    hud.front="home"
    hud.career.setup(files.folder)
    hud.hits.clear()
    weather.sync(0.,.18,Vector3.ZERO,.91)
    weather.daylight(Vector3(.53,.64,.39).normalized())
    weather.environment.fog_density=.00265
    weather.drops.hide()
    weather.flakes.hide()
    front_tick(0.)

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
    if hud.front=="career":
        if hud.career.page in ["course","proposal"]:hud.career.action("visit")
        elif hud.career.page!="office":hud.career.action("office")
        else:hud.front="modes"
    elif hud.front=="confirm":
        hud.front="home" if hud.pending=="quick" else ("custom" if hud.pending=="custom" else "modes")
    elif hud.front in ["custom","survival"]:hud.front="modes"
    else:hud.front="home"

func front_start(route:String,confirmed:bool=false) -> void:
    if not confirmed and not files.rows.is_empty():
        hud.pending=route
        hud.front="confirm"
        return
    hud.menu=""
    hud.welcome=false
    hud.file_notice=""
    cam.make_current()
    fresh_load=true
    changed=true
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

func front_action(id:String) -> void:
    hud.hits.clear()
    if id=="front_back":front_return()
    elif id=="front_yes" and hud.front=="confirm":front_start(hud.pending,true)
    elif id=="choose_file":farm_menu(true)
    elif id=="continue_farm" and files.latest!="":
        load_present(files.latest)
    elif id=="quick":front_start("quick")
    elif id in ["modes","settings","mods","biomes","community"]:hud.front=id
    elif id=="front_folder":
        var path:=ProjectSettings.globalize_path("user://overrides")
        if DirAccess.make_dir_recursive_absolute(path)==OK:OS.shell_open(path)
    elif id.begins_with("link") and hud.front=="community":
        var link:=id.trim_prefix("link").to_int()
        if link in range(hud.LINKS.size()):OS.shell_open(hud.LINKS[link])
    elif id.begins_with("pick"):hud.mode_index=clampi(id.trim_prefix("pick").to_int(),0,hud.INDEX.size()-1)
    elif id=="enter_mode":
        var route:=hud.INDEX[hud.mode_index].to_lower()
        match route:
            "consultant":
                hud.front="career"
                hud.career.action("office")
            "survival":
                hud.front="survival"
                hud.drill.reset()
            "custom scenario":hud.front="custom"
            "worm food":return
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
    hud.ramble=hud.Ramble.new()
    add_child(hud.ramble)
    hud.ramble.setup(state,climbing_rig.foliage,grove.meadow_mat)
    sound.rill.volume_db=-60.
    sound.sync(0.,0.,0.,0.,1,true,false,0.)

func ramble_close() -> void:
    cam.pad_sprint=false
    hud.ramble.queue_free()
    hud.ramble=null
    hud.hits.clear()
    hud.menu=""
    cam.make_current()
    changed=true
    fresh_load=true
    hud.toast("Back at Mossbeck   ·   "+str(state.diary.count())+" wildlife records")

func rambler_input(event:InputEvent) -> void:
    var trail:=hud.ramble
    if event is InputEventKey:
        var k:=event as InputEventKey
        if not k.pressed or k.echo:return
        match k.keycode:
            KEY_F4:ramble_close()
            KEY_ESCAPE,KEY_B:trail.journal=not trail.journal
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
            match hud.clicked(btn.position):
                "print_notes":hud.book_command("print_notes")
                "walk_done":ramble_close()
                "walk_more":trail.journal=false
        elif btn.button_index==MOUSE_BUTTON_LEFT:trail.interact()
        elif btn.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
            trail.zoom=clampf(trail.zoom+2.*btn.factor*(1. if btn.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1.),6.,35.)
    elif event is InputEventPanGesture:
        trail.zoom=clampf(trail.zoom+(event as InputEventPanGesture).delta.y,6.,35.)
