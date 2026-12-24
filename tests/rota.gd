extends "res://tests/controls.gd"
const H:=preload("res://sim/holding.gd")
func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.captured=true
    game.skip_exit_save=true
    game.away=false
    var folder:=OS.get_environment("GARDEN_TEST")
    if folder.is_empty():
        printerr("FAIL need fresh GARDEN_TEST folder")
        game.finish(2)
        return
    var w:=game.state
    var original:=w.snapshot()
    var prior:=OS.get_environment("ROTA_PREVIOUS")
    if prior:
        game.start_files(prior)
        check(game.load_present("one") and not w.holding.tasks,"old save untouched")
        w.restore(original)
    game.start_files(folder)
    var h:=w.holding
    game.hud.menu=""
    game.yard_open(5)
    for k:int in 4:game.household("farm_duty"+str(k))
    check(h.tasks==15,"assign four jobs")
    w.morning_round(420)
    check(not h.rounds and h.last_task==8,"no helper")
    h.trust=5
    h.litter=2
    h.green=0
    h.brown=0
    for k:String in ["volunteer","hens","pigs"]:game.household("farm_"+k)
    game.household("front_back")
    game.hud.welcome=false
    var before:=w.snapshot()
    check(game.files.valid_world(before) and game.save_present("one"),"save rota")
    var stamp:=w.minute
    w.chores(stamp,1440)
    check(h.green==1 and h.brown==1 and h.litter==3 and h.rounds==1,"one dawn collection")
    w.chores(stamp+1440,1440)
    check(h.heap>stamp and not h.green and not h.brown and h.rounds==2,"next job starts batch")
    w.chores(stamp+2880,4*1440)
    check(h.hens==1 and h.pigs==1 and h.rounds==6,"pens rotate")
    var result:=w.snapshot()
    w.restore(before)
    for k:int in 8640:w.chores(stamp+k,1)
    check(w.snapshot()==result,"six days match minute steps")
    game.files.scan()
    check(game.load_present("one") and w.holding.tasks==15 and w.holding.rounds==0,"restore from disk")
    var start:=w.snapshot()
    game.clock.begin()
    game.clock.days(8)
    while game.clock.waiting:game.clock.seek_step()
    var end:=w.snapshot()
    check(w.holding.rounds>0 and w.water.balance_error()==0,"fast forward")
    seek(0)
    check(w.snapshot()==start,"pin restores helpers and supplies")
    game.clock.days(8)
    while game.clock.waiting:game.clock.seek_step()
    check(w.snapshot()==end,"repeatable forecast")
    game.clock.leave(false)
    h=w.holding
    h.spirit=37
    w.morning_round(420)
    check(h.last_task==6 and h.rounds==0,"tired worker")
    h.spirit=75
    h.tasks=4
    h.hen_days=4
    check(w.garden.plant(0,h.RUNS[1],1),"seed next pitch")
    w.morning_round(420)
    check(h.hens==0 and h.last_task==7,"protect occupied pitch")
    h.tasks=16
    check(not game.files.valid_world(w.snapshot()),"reject out-of-range duty")
    print(passed," rota checks, failed=",failed)
    game.finish(2 if failed else 0)
