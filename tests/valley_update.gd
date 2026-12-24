extends SceneTree
## Run with Godot --headless --script res://tests/valley_update.gd.
## MOSSBECK_OLD_FIXTURE optionally names a copy of the 0.2.23 --write-saves fixture.
const Game:=preload("res://main.gd")
const Web:=preload("res://sim/food_web.gd")
const Rules:=preload("res://sim/scenario.gd")
const Career:=preload("res://sim/consultancy.gd")
const Drill:=preload("res://sim/drill.gd")
var failed:=false
var checks:=0
func _initialize()->void:run.call_deferred()
func expect(ok:bool,description:String)->void:
    if not ok:failed=true
    checks+=1
    print("PASS " if ok else "FAIL ",description)

func after_storm(early:bool)->int:
    var d:=Drill.new()
    d.reset()
    for action:String in ["kiln","pump","plan" if early else "beds","alert"]:d.action(action)
    for i:int in 70:d.tick(.1)
    expect(d.stage==5 and d.notified and d.fire[14]==0,"report and recovery")
    return d.left

func run()->void:
    var game:=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.skip_exit_save=true
    var file:=ProjectSettings.globalize_path("user://test-valley-"+str(Time.get_ticks_usec()))
    game.start_files(file)
    game.front_open()
    var w:=game.state
    var g:=w.garden
    var initial:=w.snapshot()
    expect(game.hud.welcome and not w.home.lightning and w.home.panels,"off-grid default")
    game.front_start("challenge",true)
    expect(w.trade.pennies==20 and not w.home.panels and w.home.challenge,"challenge ration")
    game.network_action("panel")
    expect(w.home.panels and w.trade.pennies==0,"solar purchase")
    w.home.charge=11
    game.network_action("meet")
    game.network_action("meet")
    game.network_action("visit")
    expect(w.home.charge==1 and w.learned(5),"annual limit and water course")
    w.restore(initial)
    game.front_open()
    var custom:=game.hud.draft.values
    custom[Rules.ANNUALS]=5
    custom[Rules.TANK]=0
    custom[Rules.NEIGHBOURS]=0
    custom[Rules.LIGHTNING]=1
    custom[Rules.SOLAR]=0
    custom[Rules.WILDLIFE]=0
    game.front_start("custom",true)
    expect(w.water.balance_error()==0 and w.water.butt==0 and not w.home.panels and w.home.lightning,"scenario water and power")
    expect(g.rules.speed(false,false)==100 and not w.trade.accept(0),"solo and fast annuals")
    game.network_action("visit")
    expect(not w.home.mentor,"solo network")
    w.diary.record(2)
    w.diary.rest(w.minute)
    var pts:=w.points()
    w.diary.rest(w.minute)
    expect(w.points()==pts and not w.diary.calm(w.minute+1440),"rest has no stacking")
    expect(g.plant(g.ids["apple"],Vector2.ONE,2),"new tree")
    for day:int in 17:
        w.minute+=1440
        g.census(w.water,w.minute)
    expect(g.web.history.size()==Web.WIDTH*14 and g.wildlife(1)==0,"fortnight ring and observation mode")
    expect(game.save_present("one"),"write custom farm")
    var saved:=w.snapshot()
    w.restore(initial)
    game.files.scan()
    expect(game.load_present("one") and w.snapshot()==saved and w.diary.count()==1,"book and scenario round trip")
    var bad:Dictionary=bytes_to_var(saved)
    bad.web=PackedInt32Array([1])
    expect(not game.files.valid_world(var_to_bytes(bad)),"reject truncated activity")
    var web:=Web.new()
    var bare:=Web.new()
    for day:int in range(220,229):
        web.survey(day,20.,5.,5,5,5,3)
        bare.survey(day,20.,5.,0,5,0,0)
    expect(web.today[Web.POLLEN]>bare.today[Web.POLLEN] and web.today[Web.SAP]<bare.today[Web.SAP],"flowers and predator feedback")
    expect(web.today[Web.BIRD]>bare.today[Web.BIRD] and web.today[Web.EATEN]>0,"cover attracts insect eaters")
    expect(web.effect("squash",3,false)>0 and web.effect("apple",1,true)<0 and web.effect("lettuce",2,false)<0,"fruit set, roe and sap loss")
    expect(web.effect("squash",0,false)==0 and web.effect("apple",5,true)==0,"leave seeds and finished crops alone")
    var career:=Career.new()
    career.setup(file)
    for i:int in 3:
        career.action("office")
        career.action("case"+str(i))
        career.action("advise")
        expect(career.page=="visit","site inspection required")
        for j:int in 3:career.action("spot"+str(j))
        career.action("advise")
        career.action("plan"+str(Career.CASES[i].best))
    career.setup(file)
    expect(career.done==3 and career.earnings()==210,"consultant fees across restarts")
    expect(after_storm(true)>after_storm(false),"fuel management changes spread")
    var old:=OS.get_environment("MOSSBECK_OLD_FIXTURE")
    if old!="":
        game.start_files(old)
        expect(game.load_present("resume") and w.minute==526227 and w.trade.pennies==6,"0.2.23 farm")
        expect(not g.rules.active and w.home.panels and not w.home.lightning and w.diary.seen==0 and g.web.today[0]==w.day(),"legacy defaults")
        expect(game.load_present("before") and w.minute==627 and game.load_present("after") and w.minute==526227,"legacy hop pair")
    print(checks," valley checks ", "failed" if failed else "passed")
    game.finish(2 if failed else 0)
