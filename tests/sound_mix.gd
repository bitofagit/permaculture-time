extends "res://tests/field_controls.gd"

func layout()->void:
    var h:=game.hud
    for id:String in h.hits:
        var box:=h.hits[id]
        if not h.get_rect().encloses(box):check(false,"Outside sound sheet "+id)
        for other:String in h.hits:
            if id!=other and box.intersects(h.hits[other]):check(false,id+" overlaps "+other)

func run()->void:
    game=Game.new()
    root.add_child(game)
    root.add_child(TestInput.new())
    game.captured=true
    game.skip_exit_save=true
    game.away=false
    var folder:=ProjectSettings.globalize_path("user://test-mix-"+str(Time.get_ticks_usec()))
    check(DirAccess.make_dir_recursive_absolute(folder)==OK,"isolated preferences")
    game.start_files(folder)
    var path:=folder.path_join("sound.cfg")
    var saved:=ConfigFile.new()
    saved.set_value("sound","muted",false)
    saved.set_value("sound","footsteps",0)
    saved.save(path)
    var h:=game.hud
    var s:=game.sound
    s.restore_mute(path)
    var music:=s.mix_buses["music"]
    var index:=AudioServer.get_bus_index(music)
    var room:=AudioServer.get_bus_index(s.parlour.desk.master)
    check(index>0 and room>index and AudioServer.get_bus_send(room)==music,"parlour, including reverb, reaches music bus")
    for id:String in s.CUES+["beck","pulse","turning"]:check(s.players[id].bus==music,id+" music")
    check(s.players["boot"].bus==&"Master" and s.players["shower"].bus==&"Master","independent rain and footsteps")
    check(s.rill.bus==s.mix_buses["water"] and s.players["larks"].bus==s.mix_buses["birds"],"water and birds")
    check(s.players["stake"].bus==s.mix_buses["effects"] and s.output_for("limb_snap")==s.mix_buses["effects"],"tools and trees")
    game.front_open()
    h.bindings.connect_pad("8BitDo Pro 3")
    h.pad_name=h.bindings.device_name
    await see()
    await click("settings")
    await click("sound_mix")
    layout()
    check(h.menu=="Sound" and h.mix_levels["music"]==4,"existing profile defaults to full music")
    await click("listen_music_0")
    check(AudioServer.is_bus_mute(index) and not AudioServer.is_bus_mute(0),"music only off")
    for group:String in ["birds","water","effects"]:
        var bus:=AudioServer.get_bus_index(s.mix_buses[group])
        check(not AudioServer.is_bus_mute(bus) and is_zero_approx(AudioServer.get_bus_volume_db(bus)),"audible "+group)
    key(KEY_M,true)
    key(KEY_M,false)
    check(s.muted and AudioServer.is_bus_mute(0),"M mutes all")
    await click("sound")
    check(not s.muted and AudioServer.is_bus_mute(index),"master preserves music off")
    await click("listen_water_2")
    await click("listen_rain_1")
    await click("listen_steps_2")
    s.restore_mute(path)
    check(s.mix_levels["music"]==0 and s.rain_level==1 and s.step_level==2 and s.mix_levels["water"]==2,"mix survives reload")
    check(absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(s.mix_buses["water"]))+6.02)<.01,"water at half")
    await click("front_back")
    check(h.menu=="Start" and h.front=="settings","back to title settings")
    game.command("front_back")
    await see()
    check(h.hits.has("sound_mix") and not h.hits.has("next_piece"),"home reports music off")
    game.command("quick")
    game.command("menu")
    game.command("page6")
    await see()
    layout()
    var before:=game.state.snapshot()
    await click("sound_mix")
    axis(JOY_AXIS_RIGHT_X,.28)
    axis(JOY_AXIS_RIGHT_X,0.)
    await see()
    game.pad_focus("listen_music_0")
    await choose("listen_music_3")
    check(h.mix_levels["music"]==3 and not AudioServer.is_bus_mute(index),"controller restores music")
    await choose("mix_defaults")
    check(s.rain_level==0 and s.step_level==0 and s.mix_levels["water"]==4,"reset all levels")
    tap(BACK)
    await see()
    check(h.menu=="Settings" and before==game.state.snapshot(),"return to paused game")
    DirAccess.remove_absolute(path)
    print("SOUND MIX ",checks," failed=",failed)
    game.finish(int(failed))
