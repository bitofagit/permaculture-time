extends SceneTree
const Walk:=preload("res://sim/walk.gd")
const TimeLine:=preload("res://sim/timeline.gd")
const V:=preload("res://sim/valley.gd")
var w:=Walk.new()
var c:=TimeLine.new(w)
var count:=0
var failed:=false

func check(ok:bool,label:String) -> void:
    if not ok:
        failed=true
        printerr("FAIL ",label)
    else:
        count+=1
        print("PASS ",label)

func settle() -> void:
    var guard:=0
    while c.waiting and guard<3000:
        c.seek_step()
        guard+=1
    if guard>=3000:check(false,"seek terminates")

func seek(t:float) -> void:
    c.seek(t)
    settle()

func _initialize() -> void:
    for x:float in [-18.,0.,18.]:
        check(V.height(x,25.)>V.height(x,-25.)+5.,"north is uphill")
    w.minute=720
    check(w.sun_direction().dot(V.SOUTH)>.45,"midday sun lights south slope")
    w.minute=Walk.START
    c.update(47.375)
    w.kit=62
    var pin:=w.snapshot()
    c.begin()
    check(c.label(0.)=="30 Sep   07:40:47","pin to the second")
    var spot:=Vector2(1,16)
    var cell:=V.cell(spot)
    check(w.grow(8,spot,1,true),"hand plant at start")
    c.remember(["plant",8,spot,1])
    seek(3./60.)
    w.apply(cell,5,true)
    c.remember(["tool",cell,5,spot,Vector2.INF,true])
    var watered:=w.snapshot()
    seek(1./60.)
    check(w.garden.kinds.size()==2 and w.water.irrigated==0,"separate two hand actions in one minute")
    seek(3./60.)
    check(w.snapshot()==watered,"hand watering replays once")
    seek(0.)
    check(w.snapshot()==pin and c.at_pin(),"pin precedes even paused edits")
    seek(3./60.)
    check(w.snapshot()==watered,"scrub from pin replays paused actions")
    seek(18.)
    check(w.water.stored_ml>0 and w.water.balance_error()==0,"detailed infiltration before forecast")
    var early:=w.snapshot()
    var start:=Time.get_ticks_msec()
    c.days(365)
    settle()
    print("YEAR ",Time.get_ticks_msec()-start," ms, cached ",c.archive.size()," steps. Water residual ",w.water.balance_error())
    check(c.estimated() and w.minute==Walk.START+18+365*1440 and c.seconds()==47,"year jump keeps exact second")
    check(c.archive.size()<=54 and c.archive.has(0),"bounded archive retains pin")
    check(w.water.balance_error()==0 and w.garden.stage(1)==5,"estimated mature plant and conserved water")
    var later:=w.snapshot()
    var endpoint:=c.end
    seek(18.)
    check(w.snapshot()==early and c.end==endpoint,"rewind out of estimate retains future")
    seek(18.+201.32*1440.)
    var middle:=w.snapshot()
    seek(endpoint)
    check(w.snapshot()==later,"full year reproducible")
    seek(18.+201.32*1440.)
    check(w.snapshot()==middle,"arbitrary date reproducible")
    check(w.garden.harvest(1)==0,"an autumn bean is still developing in April")
    seek(18.+301.32*1440.)
    check(w.garden.harvest(1)>0,"harvest in projection")
    c.remember(["pick",1])
    var edited:=w.snapshot()
    check(c.end<endpoint,"editing removes obsolete future")
    var at:=c.position()
    seek(0.)
    check(w.snapshot()==pin,"pin restores plants, basket, water and tools")
    seek(at)
    check(w.snapshot()==edited,"dated harvest replay")
    c.confirm=true
    c.leave(true)
    check(not c.testing and c.events.entries.is_empty() and c.archive.is_empty() and c.original.is_empty() and c.poses.is_empty(),"confirmation forgets old timeline")
    c.update(60.)
    check(w.minute==Walk.START+floori(at+47.375/60.)+1 and w.water.balance_error()==0,"estimated present resumes normal water ledger")
    var new_now:=w.snapshot()
    c.begin()
    c.cycle_fast()
    c.update(.6)
    settle()
    check(c.estimated() and c.position()>1440.,"fast playback moves by days")
    c.reverse=true
    c.update(1.)
    settle()
    check(c.at_pin() and c.paused and w.snapshot()==new_now,"reverse to new pin cannot recover past timeline")
    c.confirm=true
    c.leave(true)
    w=Walk.new()
    c=TimeLine.new(w)
    c.update(24.)
    c.begin()
    c.seek(365.*1440.)
    settle()
    check(c.position()==360. and c.seconds()==24 and not c.estimated(),"farm points still bound detailed simulation")
    print(count," forecast checks passed")
    quit(1 if failed else 0)
