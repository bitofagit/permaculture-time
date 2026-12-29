extends "res://tests/field_controls.gd"
func run()->void:
    game=Game.new()
    root.add_child(game)
    root.add_child(TestInput.new())
    game.skip_exit_save=true
    game.away=false
    game.start_files(OS.get_user_data_dir().path_join("test-farms/pad-plot-"+str(Time.get_ticks_usec())))
    game.front_open()
    var h:=game.hud
    h.bindings.connect_pad("8BitDo Pro 3")
    h.pad_name=h.bindings.device_name
    await see()
    axis(JOY_AXIS_RIGHT_X,.28)
    axis(JOY_AXIS_RIGHT_X,0.)
    await see()
    await choose("next_piece")
    game.command("quick")
    game.action(KEY_F10)
    game.command("estate_parish")
    await see()
    await choose("estate_allotments")
    check(game.state.player==game.Walk.Lots.GATE,"Controller visits Thimble End")
    var a:=game.state.lots
    for j:int in 7:a.mark(j)
    game.travel(a.point(a.TAP)+Vector2(0,2.23))
    game.action(KEY_E)
    await see()
    for id:String in ["lot_spiral","lot_bee","lot_key","lot_rota"]:await choose("estate_"+id)
    check(a.pact==2,"Select an ending with a controller")
    tap(BACK)
    await see()
    check(h.menu=="","Back to walking")
    print("PLOT PAD ",checks," failed=",failed)
    game.finish(int(failed))
