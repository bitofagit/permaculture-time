extends "res://tests/field_controls.gd"
func run()->void:
    game=Game.new()
    root.add_child(game)
    root.add_child(TestInput.new())
    game.captured=false
    game.skip_exit_save=true
    game.away=false
    var folder:=OS.get_environment("GARDEN_TEST")
    if folder.is_empty():
        check(false,"Need a temporary test folder.")
        game.finish(2)
        return
    game.start_files(folder)
    game.front_open()
    var before:=game.state.snapshot()
    var h:=game.hud
    h.bindings.load_profile(folder.path_join("bindings.cfg"))
    h.bindings.connect_pad("8BitDo Pro 3")
    h.pad_name=h.bindings.device_name
    await see()
    game.away=false
    axis(JOY_AXIS_RIGHT_X,.24)
    axis(JOY_AXIS_RIGHT_X,0.)
    await see()
    for id:String in ["modes","pick4","enter_mode","plot_plot5","plot_urn","plot_season","plot_watch","plot_tool","plot_lane1","plot_bell","plot_retry","plot_no","plot_season","plot_season","plot_next"]:
        await choose(id)
    check(h.inheritance.chapter==1,"first memorial")
    tap(BACK)
    await see()
    await choose("enter_mode")
    check(h.inheritance.chapter==1,"resume")
    await choose("front_back")
    for id:String in ["pick5","make_garden","plot_plot3","plot_land","plot_wet","plot_goal","plot_village","plot_next","plot_prev","plot_play","plot_edit","plot_yes","front_back"]:
        await choose(id)
    await choose("pick3")
    await choose("coop_garden")
    await choose("plot_kindle")
    await choose("plot_kiln")
    await choose("plot_trial")
    check(h.inheritance.plots[5][5]==1,"community trial")
    await choose("front_back")
    await choose("front_back")
    await choose("biomes")
    await choose("atlas_site2")
    await choose("regional_garden")
    await click("plot_plot0")
    await click("plot_tree")
    await choose("plot_plot8")
    await choose("plot_crop")
    for n:int in 3:await choose("plot_season")
    check(h.inheritance.completed,"wheatbelt mixed input")
    await choose("front_back")
    check(h.front=="biomes" and h.regions.site==2,"regional breadcrumb")
    await choose("front_back")
    check(before==game.state.snapshot(),"farm unchanged")
    print(checks," garden input checks, failed=",failed)
    game.finish(2 if failed else 0)
