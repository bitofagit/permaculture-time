extends "res://tests/field_controls.gd"
func run()->void:
    game=Game.new()
    root.add_child(game)
    root.add_child(TestInput.new())
    game.captured=false
    game.skip_exit_save=true
    game.away=false
    var folder:=OS.get_user_data_dir().path_join("estate-input-"+str(Time.get_ticks_usec()))
    game.start_files(folder)
    game.front_open()
    var h:=game.hud
    h.bindings.load_profile(folder.path_join("bindings.cfg"))
    h.bindings.connect_pad("8BitDo Pro 3")
    h.pad_name=h.bindings.device_name
    await see()
    game.away=false
    axis(JOY_AXIS_RIGHT_X,.24)
    axis(JOY_AXIS_RIGHT_X,0.)
    await see()
    await choose("story")
    for i:int in 3:await choose("story_next")
    check(game.state.story.active,"Played the prologue")
    tap(JOY_BUTTON_BACK)
    await see()
    await choose("estate")
    await choose("estate_enter")
    check(game.cam.current and game.state.player==game.V.Reach.HOUSE and h.menu=="","Long house from journal")
    if not game.cam.current:
        game.finish(2)
        return
    axis(JOY_AXIS_LEFT_Y,-1.)
    for j:int in 46:await process_frame
    axis(JOY_AXIS_LEFT_Y,0.)
    await see()
    tap(OKAY)
    await see()
    check(h.station==0 and h.menu=="Estate","Kitchen interaction")
    tap(BACK)
    await see()
    check(h.menu=="" and game.V.Reach.indoors(game.state.player),"B leaves recipe by the range")
    tap(JOY_BUTTON_BACK)
    await see()
    await choose("estate")
    check(h.menu=="Estate","Reopen the book indoors")
    for id:String in ["estate_tab4","estate_at3","estate_build","estate_tab2","estate_job0"]:await choose(id)
    check(h.menu=="District","Enter tractor")
    tap(OKAY)
    await see()
    check(h.trip and h.trip.follow_pass,"Follow route on pad")
    tap(BACK)
    await see()
    await choose("estate_tab3")
    await choose("estate_tab1")
    await choose("estate_pay")
    check(game.state.story.arrears==48,"One payment only")
    print("HOUSE INPUT ",checks," failed=",failed)
    game.finish(int(failed))
