extends "res://tests/controls.gd"
const Files:=preload("res://sim/farm_files.gd")
var folder:=""

func boot() -> void:
    game=(load("res://main.tscn") as PackedScene).instantiate() as Game
    root.add_child(game)
    game.set_process(false)
    game.start_files(folder)

func reload_copy(key:String) -> void:
    game.farm_menu()
    game.command("load_"+key)
    check(game.hud.file_action=="load_"+key,"ask before replacing the current farm")
    game.command("file_ok")
    check(game.hud.menu=="","load "+key)
    game._process(.01)

func run() -> void:
    # Isolated from play saves, tool preferences and earlier test runs.
    folder=ProjectSettings.globalize_path("user://qa/saves-"+str(Time.get_ticks_usec())+"-"+str(OS.get_process_id()))
    boot()
    var s:=game.state
    var c:=game.cam
    var h:=game.hud
    var t:=game.clock
    var f:=game.files
    print("TEST ROOT ",folder)
    check(h.menu=="" and f.rows.is_empty(),"first visit goes straight to farm")
    s.minute=782
    t.remainder=.453
    t.paused=true
    t.rate=2
    game.travel(Vector2(2.5,11.5))
    c.first=true
    c.yaw=-.74
    c.pitch=-.38
    s.water.weather_seed=100201
    check(s.grow(20,Vector2(2,10),0,true),"cabbage seed")
    check(s.garden.harvest(0)==25,"apple harvest")
    s.trade.accept(1)
    s.trade.deliver(1,s.garden)
    s.trade.move_stock(s.garden,0,1,0,7)
    s.trade.move_stock(s.garden,0,2,0,5)
    s.trade.sell(0,2)
    s.trade.accept(0)
    s.home_read=true
    s.experience[2]=4
    s.note(V.cell(s.player),3)
    s.mark(Vector2(3,5))
    var first:=s.snapshot()
    var tick:=Time.get_ticks_usec()
    press(KEY_F5)
    game.command("write_one")
    print("FIRST ",h.file_notice," ",Time.get_ticks_usec()-tick," us")
    check(f.latest=="one" and f.rows.has("one"),"first slot indexed")
    if failed:
        quit(1)
        return
    game.command("write_one")
    check(h.file_action=="write_one","manual overwrite asks")
    press(KEY_ESCAPE)
    check(h.menu=="Farms" and h.file_action=="","Escape leaves slot alone")
    press(KEY_ESCAPE)
    press(KEY_ESCAPE)
    s.minute=947
    game.travel(V.SPAWN)
    reload_copy("one")
    check(first==s.snapshot(),"restore garden, soil, trade, skills, weather and survey byte for byte")
    check(c.first and is_equal_approx(c.yaw,-.74) and t.rate==2 and t.paused and is_equal_approx(t.remainder,.453),"camera, time fraction and rate")
    check(s.trade.pennies==16 and s.trade.barn[0]==7 and s.trade.cart[0]==3 and s.trade.requests[0]==1,"sales, stock and neighbour progress")
    game.autosave(301.)
    f.scan()
    check(f.latest=="resume","automatic save due after active play")
    var start:=s.snapshot()
    press(KEY_T)
    f.scan()
    check_saved(f.open_record("resume").world==start,"pin saved before exploring")
    t.days(365)
    while t.waiting:t.seek_step()
    var future:=s.snapshot()
    check(start!=future,"future differs")
    press(KEY_T)
    press(KEY_ESCAPE)
    f.scan()
    check(t.testing and not f.rows.has("before"),"declining a hop makes no pair")
    game.autosave(600.)
    check(game.safe_to_finish(),"safe to quit while previewing")
    f.scan()
    check_saved(f.open_record("resume").world==start,"trial exit saves only original present")
    press(KEY_T)
    f.folder=f.path("one",0).path_join("unwritable")
    press(KEY_ENTER)
    check(t.testing and t.confirm and h.hop_error!="" and s.snapshot()==future,"failed hop preserves experiment and exact destination")
    f.folder=folder
    press(KEY_ENTER)
    f.scan()
    check(not t.testing and f.latest=="after" and t.speed()==1 and s.snapshot()==future,"retry commits selected moment")
    check_saved(f.open_record("before").world==start and f.open_record("after").world==future,"both sides available")
    check_saved(f.rows.before.serial==f.rows.after.serial,"one generation for both sides")
    var serial:int=f.rows.after.serial
    press(KEY_T)
    press(KEY_T)
    press(KEY_ENTER)
    f.scan()
    check_saved(not t.testing and f.rows.after.serial==serial,"return at pin preserves previous pair")
    reload_copy("before")
    check(s.snapshot()==start and t.rate==2,"original speed and exact before state")
    reload_copy("after")
    check(s.snapshot()==future and t.speed()==1 and t.paused,"exact after state and no live trial")
    check(game.safe_to_finish(),"exit saves current state")
    game.free()
    boot()
    check(game.hud.welcome and game.hud.menu=="Farms" and game.files.latest=="resume","fresh instance finds previous farm")
    check(game.safe_to_finish() and game.hud.welcome,"exit from title does not overwrite progress")
    press(KEY_ENTER)
    game._process(.05)
    check(game.state.snapshot()==future and not game.hud.welcome,"continue after relaunch with no offline ageing")
    check_saved(game.files.open_record("one").world==first,"manual slot survives hops and autosaves")
    f=game.files
    game.travel(V.FIRS[0]+Vector2(0,1.5))
    press(KEY_SPACE)
    for i:int in 55:game.cam.step(game.state,game.grove,.1)
    game.present(.01)
    var pose:=game.posture()
    var perched:=game.state.snapshot()
    check(game.cam.climbing and game.save_present("two"),"save in tree")
    game.travel(V.SPAWN)
    reload_copy("two")
    check(game.cam.climbing and game.posture()==pose and game.state.snapshot()==perched,"return to same tree grip")
    game.travel(V.SPAWN)
    check(game.save_present("three"),"first generation")
    game.state.minute+=10
    var previous:=game.state.snapshot()
    check(game.save_present("three"),"second generation")
    game.state.minute+=10
    check(game.save_present("three"),"rotate generations")
    var damaged:=FileAccess.open(f.path("three",0),FileAccess.READ_WRITE)
    damaged.seek_end(-2)
    damaged.store_8(159)
    damaged.store_8(72)
    damaged.close()
    f.scan()
    check_saved(f.rows.three.recovered and f.open_record("three").world==previous,"bad checksum falls back to earlier farm")
    var partial:=FileAccess.open(f.path("three",1),FileAccess.WRITE)
    partial.store_8(1)
    partial.close()
    var live:=game.state.snapshot()
    check(not game.load_present("three") and game.state.snapshot()==live,"truncated files cannot replace a living farm")
    var temp:=FileAccess.open(f.path("one",1)+".part",FileAccess.WRITE)
    temp.store_string("interrupted")
    temp.close()
    f.scan()
    check_saved(f.open_record("one").world==first,"interrupted write ignored")
    var wrong:=FileAccess.open(f.path("two",0),FileAccess.READ_WRITE)
    wrong.seek(4)
    wrong.store_32(99)
    wrong.close()
    f.scan()
    var row:Dictionary=f.rows.two
    check(row.has("error") and not game.save_present("two"),"future format blocked without overwriting")
    f.folder=f.path("one",0).path_join("unwritable")
    game.finish()
    check(not game.closing and game.hud.menu=="Exit failed","window close stays open after disk failure")
    press(KEY_ESCAPE)
    check(game.hud.menu=="" and not game.closing,"resume after failed exit")
    print(passed," save checks passed")
    quit(1 if failed else 0)

func check_saved(result:Variant,label:String) -> void:
    var passed_check:bool=result
    check(passed_check,label)
