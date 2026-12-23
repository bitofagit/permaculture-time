extends SceneTree
## Repeatable CPU probe. Timings are observations, never pass/fail gates.
const Game:=preload("res://main.gd")
const Age:=preload("res://sim/tree_age.gd")
const V:=preload("res://sim/valley.gd")
var game:Game
var failed:=false
var checks:=0

func check(ok:bool,label:String) -> void:
    if ok:
        checks+=1
        print("PASS ",label)
    else:
        failed=true
        printerr("FAIL ",label)

func _initialize() -> void:run.call_deferred()

func sample(years:int) -> void:
    # Alternate between two dates to exercise real transform writes.
    # Zero means the same-day fast path. Exclude warm-up from statistics.
    var times:=PackedInt64Array()
    var g:=game.grove
    var w:=game.state
    for j:int in range(-50,1000):
        var minute:=w.minute+years*Age.YEAR*(j&1)
        var start:=Time.get_ticks_usec()
        g.age_trees(w,minute)
        if j>=0:times.append(Time.get_ticks_usec()-start)
    times.sort()
    print("TREES ",years," y  median ",times[499]," us  p95 ",times[949]," us")
    g.age_trees(w,w.minute)

func run() -> void:
    game=(load("res://main.tscn") as PackedScene).instantiate() as Game
    root.add_child(game)
    game.set_process(false)
    var g:=game.grove
    var w:=game.state
    var t:=game.clock
    var fir:=V.FIRS[0]
    var age:=w.tree_age(fir)
    check(w.tree_years_at_start.size()==g.trees.size() and age>0,"individual starting ages")
    check(Age.seasons(90*t.DAY)==Age.seasons(145*t.DAY),"winter dormancy")
    check(Age.growth("ash",60,1.).y<Age.growth("ash",10,1.).y,"age slows extension")
    check(Age.growth("fir",10,10000.).y<1.6,"long runs stay bounded")
    var before:=w.snapshot()
    for years:int in [0,1,10]:sample(years)
    check(before==w.snapshot(),"drawing future trees never mutates the farm")
    var base:=g.grip_height(fir)
    t.begin()
    t.days(365)
    var slices:=PackedInt64Array()
    var start:=Time.get_ticks_usec()
    while t.waiting and slices.size()<4096:
        var tick:=Time.get_ticks_usec()
        t.seek_step()
        slices.append(Time.get_ticks_usec()-tick)
    var duration:=Time.get_ticks_usec()-start
    slices.sort()
    var memory:=0
    for data:PackedByteArray in t.archive.values():memory+=data.size()
    print("FARM year ",duration," us  slices ",slices.size(),"  p95 ",slices[ceili(.95*slices.size())-1]," us  max ",slices[-1]," us  snapshots ",t.archive.size(),"  payload ",memory," bytes")
    check(not t.waiting and t.archive.size()<=t.MAX_CHECKPOINTS and w.water.balance_error()==0,"bounded replay and water balance")
    g.age_trees(w,w.minute)
    var grown:=0
    for p:Vector2 in g.trees:
        var ratio:=g.trees[p].scale.y/g.base_scale[p].y
        if ratio>1. and ratio<1.04:grown+=1
    check(grown==g.trees.size() and w.tree_age(fir)==age+1,"each farm tree grows a little in one year")
    var taller:=g.grip_height(fir)
    var full_year:=w.snapshot()
    check(taller>base,"fork follows the living crown")
    t.seek(0.)
    while t.waiting:t.seek_step()
    g.age_trees(w,w.minute)
    check(w.snapshot()==before and w.tree_age(fir)==age and is_equal_approx(base,g.grip_height(fir)),"rewind restores ages, grips and world")
    # Discard the cache first. An exact-hit checkpoint would bypass the
    # low-budget replay entirely and make this comparison meaningless.
    t.leave(false)
    game.command("quality")
    check(t.replay_budget_usec==t.LIGHT_BUDGET_USEC,"light setting selects smaller slices")
    t.begin()
    t.days(365)
    slices.clear()
    start=Time.get_ticks_usec()
    while t.waiting and slices.size()<4096:
        var tick:=Time.get_ticks_usec()
        t.seek_step()
        slices.append(Time.get_ticks_usec()-tick)
    duration=Time.get_ticks_usec()-start
    slices.sort()
    print("LIGHT year ",duration," us  slices ",slices.size(),"  p95 ",slices[ceili(.95*slices.size())-1]," us  max ",slices[-1]," us")
    check(not t.waiting and w.snapshot()==full_year,"both budgets reproduce the same year byte for byte")
    game.command("quality")
    check(t.replay_budget_usec==t.REPLAY_BUDGET_USEC,"return to normal budget")
    t.confirm=true
    t.leave(true)
    g.age_trees(w,w.minute)
    check(w.tree_age(fir)==age+1 and is_equal_approx(taller,g.grip_height(fir)),"adopting a year keeps the new age and size")
    var kind:int=w.garden.ids["damson"]
    var site:=Vector2(11.,18.)
    check(w.grow(kind,site,5,true),"plant a mature damson")
    game.crops.tend(w)
    var planted:=game.crops.models[0].scale.y
    var then:=w.garden.planted_at[1]
    w.minute+=t.YEAR
    game.crops.tend(w)
    check(game.crops.models[0].scale.y>planted,"planted tree keeps growing after maturity")
    w.garden.harvest(1)
    check(w.garden.planted_at[1]==then,"picking fruit preserves chronological age")
    print(checks," tree time checks passed")
    game.free()
    quit(2 if failed else 0)
