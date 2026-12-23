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

func _initialize() -> void:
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
    check(early.x>.5 and s.sun_direction().x<-.5,"sun east to west")
    print(count," checks passed")
    quit(1 if fail else 0)
