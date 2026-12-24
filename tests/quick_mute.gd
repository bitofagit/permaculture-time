extends "res://tests/field_controls.gd"
## Run with -- --capture to isolate the player's settings and save slots.
func verify_switch(label:String,expected:bool)->void:
    var h:=game.hud
    check(h.muted==expected and game.sound.muted==expected and AudioServer.is_bus_mute(0)==expected,label)
    var file:=ConfigFile.new()
    check(file.load(game.sound.preference_path)==OK and is_same(file.get_value("sound","muted",null),expected),"persist "+label)

func footer()->void:
    var h:=game.hud
    var r:Rect2=h.hits.get("quick_mute",Rect2())
    check(r.has_area() and r.position.x<100 and r.end.y<h.size.y and r.position.y>h.size.y-100,"bottom left of "+h.menu)
    for other:String in h.hits:
        if other!="quick_mute" and r.intersects(h.hits[other]):check(false,"overlap with "+other)

func run()->void:
    game=Game.new()
    root.add_child(game)
    root.add_child(TestInput.new())
    game.skip_exit_save=true
    game.away=false
    var folder:=ProjectSettings.globalize_path("user://test-mute-"+str(Time.get_ticks_usec()))
    check(DirAccess.make_dir_recursive_absolute(folder)==OK,"temporary profile")
    game.start_files(folder)
    var path:=folder.path_join("mute.cfg")
    game.sound.restore_mute(path)
    game.front_open()
    var h:=game.hud
    h.bindings.connect_pad("8BitDo Pro 3")
    h.pad_name=h.bindings.device_name
    # macOS can deliver an activation click while the window opens.
    if DisplayServer.get_name()!="headless":
        for frame:int in 100:
            if frame>20 and root.has_focus() and not game.away:break
            await process_frame
        check(root.has_focus() and not game.away,"window active")
    await see("mute_title")
    footer()
    await click("quick_mute")
    verify_switch("title click",true)
    await see("mute_active")
    AudioServer.set_bus_mute(0,false)
    game.sound.muted=false
    game.sound.restore_mute(path)
    verify_switch("restart before ambience",true)
    key(KEY_M,true)
    key(KEY_M,false)
    await see()
    verify_switch("title shortcut",false)
    axis(JOY_AXIS_RIGHT_X,.28)
    axis(JOY_AXIS_RIGHT_X,0.)
    await see()
    await choose("quick_mute")
    verify_switch("title pad",true)
    game.command("modes")
    game.command("pick8")
    game.command("case_fly")
    await see()
    check(not h.hits.has("quick_mute"),"no floating hitbox in flight")
    game.command("case_notes")
    await see("mute_visit")
    footer()
    await click("quick_mute")
    verify_switch("paused flight click",false)
    check(h.visit.screen==h.visit.NOTES,"inspection remains paused")
    game.command("case_leave")
    game.command("front_back")
    game.command("quick")
    game.command("menu")
    await see("mute_pause")
    footer()
    var before:=game.state.snapshot()
    axis(JOY_AXIS_RIGHT_X,.28)
    axis(JOY_AXIS_RIGHT_X,0.)
    await see()
    check(navigation().has("quick_mute"),"pause pad path")
    game.pad_focus("quick_mute")
    tap(OKAY)
    await see()
    verify_switch("pause pad",true)
    check(h.menu=="Walk" and before==game.state.snapshot(),"farm remains paused")
    await click("page6")
    footer()
    await click("rain_mix")
    await click("rain_mix")
    await click("sound")
    verify_switch("settings click",false)
    await click("quick_mute")
    verify_switch("settings footer",true)
    check(h.menu=="Settings" and h.rain_level==2,"preserve rain mix")
    # Headless runs do not start the rain player.
    if DisplayServer.get_name()!="headless":check(game.sound.players["shower"].stream_paused,"rain remains off")
    key(KEY_M,true)
    key(KEY_M,false)
    await see()
    verify_switch("pause shortcut",false)
    game.command("close")
    await see()
    check(not h.hits.has("quick_mute"),"no floating hitbox on farm")
    if FileAccess.file_exists(path):DirAccess.remove_absolute(path)
    DirAccess.remove_absolute(folder)
    print(checks," mute checks, failed=",failed)
    game.finish(2 if failed else 0)
