extends "res://tests/village_life.gd"
const L:=W.Lots

func look(at:Vector2,yaw:float,pitch:float,label:String)->void:
    game.travel(at)
    game.cam.first=true
    game.cam.yaw=yaw
    game.cam.pitch=pitch
    game.hud.tip_left=0.
    for i:int in 38:game.present(.033)
    game.hud.deed_left=0.
    await view(label)

func meet(k:int)->void:
    if game.hud.menu=="Estate":game.estate_back()
    game.travel(L.point(k)+Vector2(0,1.61 if k==L.BOOK else 2.04))
    check(game.estate.passable(game.state.player,.31) and game.local_target()==game.ALLOTMENT_ID+k,"Approach "+L.NAMES[k])
    game.action(KEY_E)
    check(game.hud.menu=="Estate" and game.hud.estate_tab==8 and game.state.lots.known(k),"Read "+L.NAMES[k])

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files(OS.get_user_data_dir().path_join("test-farms/thimble-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("story")
    game.command("story_skip")
    var s:=game.state
    var old:=s.snapshot()
    game.action(KEY_F10)
    game.command("estate_parish")
    await view("neighbours")
    game.command("estate_allotments")
    check(s.player==L.GATE and game.hud.menu=="","Entering Thimble End")
    await look(L.GATE,0.,.018,"gates")
    await look(L.CENTRE+Vector2(0,12.54),.15,-.141,"plots")
    var lane:=true
    for j:int in 145:
        var pos:=L.CENTRE+Vector2(0,32.-j*.24)
        if I.owns(pos) or not game.estate.passable(pos,.39):lane=false
    check(lane,"Walk from town between the terraces to plot thirteen")
    meet(L.TAP)
    game.command("estate_lot_spiral")
    check(s.lots.turns==0,"No opening before the witnesses")
    meet(L.SAL)
    await view("sal")
    meet(L.BERT)
    meet(L.MINA)
    meet(L.VERA)
    meet(L.BOOK)
    game.estate_back()
    await look(L.point(L.STONE)+Vector2(0,2.34),0.,-.29,"stone")
    game.action(KEY_G)
    for i:int in 34:game.present(.033)
    game.analyse_plant()
    check(s.lots.known(L.STONE),"Goggles record spiral on stone")
    await view("rubbing")
    game.action(KEY_G)
    meet(L.SKEP)
    game.command("estate_lot_spiral")
    check(s.lots.turns==0,"Must be at cistern")
    meet(L.TAP)
    await view("lock")
    game.command("estate_lot_key")
    check(s.lots.wrong and s.lots.turns==0,"Wrong seal can be retried")
    game.command("estate_lot_spiral")
    var mid:=s.snapshot()
    check(s.lots.turns==1 and game.files.valid_world(mid),"Save halfway through lock")
    game.command("estate_lot_bee")
    game.command("estate_lot_key")
    await view("deed")
    check(s.lots.turns==3 and s.lots.pact==0,"Read the lost line")
    var beans:int=s.garden.ids["broad_bean"]
    var apples:int=s.garden.ids["apple"]
    var crop:=s.garden.basket[beans]
    var fruit:=s.garden.basket[apples]
    game.command("estate_lot_box")
    game.command("estate_lot_box")
    check(s.lots.pact==1 and s.garden.basket[beans]==crop+2,"Seed box and only one present")
    s.restore(mid)
    check(s.lots.turns==1 and s.lots.pact==0 and s.garden.basket[beans]==crop,"Time restores lock and basket")
    game.command("estate_lot_bee")
    game.command("estate_lot_key")
    game.command("estate_lot_rota")
    check(s.lots.pact==2 and s.garden.basket[beans]==crop+1 and s.garden.basket[apples]==fruit+1,"Shared custody")
    game.estate_back()
    await look(L.CENTRE+Vector2(0,-.98),0.,-.21,"thirteen")
    var a:=game.estate.allotments
    check(a.beneath.visible and a.keys[1].visible and not a.keys[0].visible,"Water and rota flag")
    var save:=s.snapshot()
    check(game.files.valid_world(save),"Completed save valid")
    s.restore(old)
    check(s.lots.heard==0 and not L.valid(PackedInt32Array([0,3,2])),"Older saves and impossible outcomes")
    s.restore(save)
    check(s.lots.pact==2 and s.lots.known(L.SAL),"Load after settlement")
    print("THIMBLE ",passed," failed=",failed)
    game.finish(int(failed))
