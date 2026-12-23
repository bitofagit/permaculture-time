extends SceneTree
const Walk:=preload("res://sim/walk.gd")
const Clock:=preload("res://sim/timeline.gd")
const V:=preload("res://sim/valley.gd")
var s:=Walk.new()
var clock:=Clock.new(s)
var fail:=false
var count:=0

func check(ok:bool,label:String) -> void:
    if not ok:
        printerr("FAIL ",label)
        fail=true
    else:
        count+=1
        print("PASS ",label)

func go(n:int) -> void:
    clock.seek(n)
    while clock.waiting:clock.seek_step()

func real_time() -> void:
    for fps:int in [20,30,60,120]:
        var farm:=Walk.new()
        var timer:=Clock.new(farm)
        for k:int in fps:timer.update(1./fps)
        check(timer.speed()==1 and timer.stamp()=="30 Sep   07:40:01","one real second at %d fps"%fps)
        var early:=farm.sun_direction(timer.fraction())
        for k:int in fps*58:timer.update(1./fps)
        check(timer.seconds()==59 and farm.minute==Walk.START and early.x<farm.sun_direction(timer.fraction()).x,"continuous sun before the minute at %d fps"%fps)
        for k:int in fps:timer.update(1./fps)
        check(timer.seconds()==0 and farm.minute==Walk.START+1,"60 real seconds tick once at %d fps"%fps)
    var f:=Walk.new()
    var timer:=Clock.new(f)
    timer.update(32.75)
    timer.paused=true
    timer.update(600.)
    check(timer.seconds()==32 and f.minute==Walk.START,"paused clock holds partial minute")
    timer.paused=false
    timer.begin()
    check(timer.seconds()==32,"trial starts at live second")
    timer.paused=false
    timer.update(37.)
    timer.reverse=true
    timer.update(10.)
    while timer.waiting:timer.seek_step()
    check(timer.cursor==0 and timer.seconds()==59 and not timer.paused,"smooth reverse across a minute boundary")
    timer.update(100.)
    check(timer.paused and timer.seconds()==32,"reverse stops at the exact anchor")
    timer.seek(2)
    while timer.waiting:timer.seek_step()
    timer.leave(false)
    timer.update(.25)
    check(timer.stamp()=="30 Sep   07:40:33","discard restores fractional seconds")
    timer.begin()
    timer.paused=false
    timer.update(45.)
    timer.confirm=true
    timer.leave(true)
    check(timer.stamp()=="30 Sep   07:41:18" and timer.speed()==1,"new present keeps chosen seconds at 1x")
    timer.rate=timer.RATES.find(240)
    timer.update(1.)
    check(timer.stamp()=="30 Sep   07:45:18","240x opt-in at four minutes per second")
    timer.rate=0
    timer.cycle(-1)
    timer.update(.2,Walk.START+8)
    check(timer.speed()==2880 and f.minute==Walk.START+8 and timer.seconds()==0,"fast rest stops exactly at wake time")
    timer.cycle()
    check(timer.speed()==1,"cycle back to 1x")
    f.minute=Walk.STORM-1
    timer.update(60.)
    check(f.rain()>0. and f.water.input_ml==0,"rain is visible at 09:00 before the first minute is booked")
    timer.update(60.)
    check(f.water.input_ml==f.shower_at(Walk.STORM)*V.COUNT,"exactly one minute of rain booked at 09:01")
    f.minute=1439
    timer.update(60.)
    check(timer.stamp()=="1 Oct   00:00:00","midnight and month at 1x")

func soak() -> void:
    # Leave a measured dose on compact ground before any scheduled rain.
    var farm:=Walk.new()
    var timer:=Clock.new(farm)
    var water:=farm.water
    var spot:=V.cell(Vector2(0,V.GATE))
    var dose:=8000
    check(water.work(spot,5) and water.surface[spot]==dose,"8 L hose dose lands on the surface")
    var start:=farm.snapshot()
    timer.update(59.)
    check(water.stored_ml==0 and water.surface[spot]==dose,"no instant infiltration")
    timer.update(1.)
    check(water.absorbed[spot]==water.drainage[spot] and water.standing()>0 and water.balance_error()==0,"only one minute of infiltration, excess remains available")
    print("HOSE after 1 min, soil ",water.stored_ml," mL, surface ",water.standing()," mL, exported ",water.exported_ml," mL")
    var first:=water.stored_ml
    for k:int in 9:timer.update(60.)
    check(water.stored_ml>first and water.balance_error()==0,"infiltration continues over later minutes")
    print("HOSE after 10 min, soil ",water.stored_ml," mL, surface ",water.standing()," mL, exported ",water.exported_ml," mL")
    var later:=farm.snapshot()
    farm.restore(start)
    timer.rate=timer.RATES.find(240)
    timer.update(2.5)
    check(farm.snapshot()==later,"speed changes viewing time only, same infiltration and runoff")

func _initialize() -> void:
    real_time()
    soak()
    s.mark(Vector2(2,-4))
    check(s.water.input_ml==0 and s.minute==Walk.START and s.forced<0,"flag never sets weather")
    check(not s.apply(s.flag,1,true),"no tool before pickup")
    s.kit=62
    s.note(s.flag,1)
    check(not clock.paint(s.flag,1),"untrained brush locked")
    for i:int in 3:s.apply(s.flag,1,true)
    check(s.learned(1) and not s.learned(2),"learn by doing")
    var start:=s.snapshot()
    clock.begin()
    check(clock.paint(s.flag,1),"first planned job")
    go(86)
    var c:=V.cell(Vector2(0,14))
    go(120)
    var past:=s.snapshot()
    check(s.finished==1 and s.water.input_ml>0 and s.water.balance_error()==0,"worker and rain are simulated")
    go(60)
    go(120)
    check(s.snapshot()==past,"120 forward, 60 back, 60 forward exact state")
    go(20)
    check(not clock.paint(c,1),"unseen patch protected")
    go(230)
    check(s.water.butt==240000 and s.water.recharge>0 and s.water.balance_error()==0,"catchment and recharge")
    clock.leave(false)
    check(s.snapshot()==start,"cancel restores every store")
    s.mode=Walk.Mode.CREATIVE
    clock.begin()
    go(6)
    clock.paint(c,5)
    go(64)
    check(s.finished==1 and s.water.irrigated==8000,"dated irrigation job")
    var updated:=s.snapshot()
    go(0)
    go(64)
    check(s.snapshot()==updated,"dated plan replay")
    clock.leave(true)
    check(clock.testing,"confirmation required")
    clock.confirm=true
    clock.leave(true)
    check(not clock.testing and clock.archive.is_empty() and s.snapshot()==updated,"branch and forget")
    for k:int in 150:s.apply(c,5,true)
    check(s.water.balance_error()==0 and s.water.butt+s.water.aquifer==0 and not s.apply(c,5,true),"finite stores and no hose creation")
    check(Walk.stamp(1440)=="1 Oct   00:00","month rollover")
    s=Walk.new()
    clock=Clock.new(s)
    s.mode=Walk.Mode.DEV
    clock.rate=2
    clock.begin()
    clock.paint(c,3)
    go(300)
    var trial:=s.snapshot()
    go(7)
    clock.paint(V.cell(Vector2(-3,9)),2)
    go(300)
    check(s.finished==2 and s.snapshot()!=trial,"edit in past invalidates cached future")
    var new_future:=s.snapshot()
    go(3)
    go(300)
    check(s.snapshot()==new_future,"revised future repeats")
    clock.paint(c,1)
    clock.undo()
    go(999)
    check(s.day()==1 and s.finished==2 and s.water.balance_error()==0,"midnight, expired checkpoints and undo")
    var rollover:=s.snapshot()
    go(0)
    go(999)
    check(rollover==s.snapshot(),"midnight replay across evicted checkpoints")
    go(1440)
    clock.rate=clock.RATES.find(240)
    clock.paused=false
    clock.update(.3)
    check(clock.limit>1440 and clock.cursor>1440,"unlimited time rolls forward")
    clock.reverse=true
    clock.update(.5)
    while clock.waiting:clock.seek_step()
    check(clock.cursor<1440,"reverse playback")
    clock.leave(false)
    check(s.minute==Walk.START and clock.rate==2,"cancel restores original speed")
    var early:=s.sun_direction()
    s.minute=1060
    check(early.x<-.5 and s.sun_direction().x>.5,"sun east to west")
    print(count," checks passed")
    quit(1 if fail else 0)
