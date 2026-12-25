extends "res://tests/controls.gd"
const I:=W.Ings
func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files(OS.get_user_data_dir().path_join("test-farms/tea-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("story")
    game.command("story_skip")
    var s:=game.state
    var c:=game.cam
    var pos:=s.player
    game.action(KEY_T)
    game.clock.paused=false
    game.clock.rate=3
    var moved:=false
    var away:=false
    var back:=false
    for i:int in 475:
        game.clock.update(.04)
        game.present(.04)
        if not game.errand.is_empty() and game.farmer.position.distance_to(V.point(pos))>2.:moved=true
        if moved and game.away_for>0. and not game.farmer.visible:away=true
        if away and game.farmer.visible and game.farmer.position.distance_to(V.point(pos))<.75:back=true
        if back:break
    check(moved and away and back and s.player==pos,"Comings and goings without changing the farm")
    game.clock.testing=false
    game.travel(I.CHAPEL+Vector2(0,10))
    c.yaw=0.
    c.movement=Vector2.UP
    for t:int in 150:
        c.step(s,game.grove,.04)
        if s.player.y<I.CHAPEL.y+.38:break
    check(I.table_near(s.player)==1,"Walk through chapel door "+str(s.player))
    c.movement=Vector2.ZERO
    game.travel(I.CHAPEL+Vector2(-4,0))
    game.action(KEY_E)
    check(s.ings.lids[3]==26,"Pick up spare")
    game.travel(I.CHAPEL)
    game.action(KEY_E)
    check(s.ings.lids[3]==26,"Wrong pan")
    check(game.save_present("resume"),"Save at the swap table")
    s.ings.lids[3]=0
    game.files.scan()
    check(game.load_present("resume") and s.ings.lids[3]==26,"Restore the held lid")
    var copy:=I.new()
    var record:Array=bytes_to_var(var_to_bytes(s.ings.pack()))
    copy.unpack(record)
    check(copy.lids[3]==26 and I.valid(record,V.Reach.MIN,V.Reach.MAX),"Mid-swap save")
    for x:float in [4.,0.,-4.]:
        game.travel(I.CHAPEL+Vector2(x,0))
        game.pad_button(JOY_BUTTON_A,true)
    check(s.ings.all_fit() and s.ings.lids[3]==0,"Three lids, three fits")
    for i:int in 8:game.present(.05)
    check(game.estate.precinct.chapel.board.text=="EVERY POT A LID","Hall celebrates")
    print("TEA ",passed," failed=",failed)
    game.finish(int(failed))
