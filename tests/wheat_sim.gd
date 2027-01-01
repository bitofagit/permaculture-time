extends SceneTree
## Exercise the Lower Ings field without opening any player save slot.
const W:=preload("res://sim/walk.gd")
const I:=W.Ings
const V:=W.V
const Files:=preload("res://sim/farm_files.gd")
const Clock:=preload("res://sim/timeline.gd")
const HERE:=W.Outer.WHEAT
var failures:=0
var checks:=0

func check(ok:bool,label:String)->void:
    checks+=1
    if ok:return
    push_error("Wheat rotavator: "+label)
    failures+=1

func seek(clock:Clock,minute:int)->void:
    clock.seek(minute)
    while clock.waiting:clock.seek_step()

func _initialize()->void:
    var w:=W.new()
    var files:=Files.new()
    files.schema={"walk":w.values(w),"field":w.values(w.water),"trade":w.values(w.trade),"garden":w.garden.pack()}
    var k:=I.cell(HERE)
    var i:=W.wheat_cell(HERE)
    var soil:=w.outer.at(HERE)
    check(i==V.COUNT+k and HERE==W.plan_position(i),"field address")
    check(W.wheat_cell(Vector2.INF)==-1 and W.wheat_cell(I.ORIGIN-Vector2.ONE)==-1,"reject invalid tips")
    var addresses:=0
    for j:int in I.COUNT:
        var p:=I.centre(j)
        var a:=w.outer.at(p)
        if W.wheat_cell(p)==V.COUNT+j and a>=0 and w.outer.wheat[a]==j:addresses+=1
    check(addresses==I.COUNT,"all 720 wheat parcels align")
    var legacy:=w.snapshot()
    check(files.valid_world(legacy) and w.ings.pack().size()==14,"legacy save")
    var edge:=w.water.treatment.duplicate()
    w.player=HERE+Vector2.DOWN*1.38
    w.held=4
    check(not w.apply(i,4,true,HERE) and not w.queue_job(i,4),"need tool and practice")
    w.kit|=1<<4
    w.home.charge=W.Home.PASS-1
    check(not w.apply(i,4,true,HERE) and not w.ings.tilled[k],"flat battery preserves wheat")
    w.home.charge=90
    var packed:=w.outer.packing[soil]
    var first:=w.snapshot()
    check(not w.apply(i,3,true,HERE) and not w.apply(i+1,4,true,HERE),"wrong tool or address")
    check(w.apply(i,4,true,HERE),"rotavate standing wheat")
    check(w.outer.packing[soil]<packed and w.ings.tilled[k] and not w.ings.cut and not w.ings.sown,"loosen soil without a harvest")
    check(w.water.treatment==edge and w.seen==0 and w.water.tracks.pack().is_empty(),"untouched home garden")
    check(not w.apply(i,4,true,HERE) and w.home.charge==90-W.Home.PASS and w.experience[4]==1,"one charge and practice per strip")
    var after:=w.snapshot()
    check(files.valid_world(after),"field state valid")
    var bad:Dictionary=bytes_to_var(after)
    bad.ings[16][k]=2
    check(not files.valid_world(var_to_bytes(bad)),"invalid till flag rejected")
    bad=bytes_to_var(after)
    bad.ings[17]=2
    check(not files.valid_world(var_to_bytes(bad)),"invalid harvest count rejected")
    w.restore(legacy)
    check(not w.ings.tilled[k] and w.snapshot()==legacy,"rewind to previous save layout")
    w.restore(after)
    check(w.ings.tilled[k] and not w.ings.cut and w.snapshot()==after,"worked save round trip")
    var direction:=Vector2.UP
    var paid:=w.ings.work(I.COMBINE,HERE-direction*2.9,direction,w.day())
    var cut:=w.ings.cut
    check(paid==0 and cut==2 and w.ings.tilled[k],"combine skips buried heads")
    check(w.ings.till(k+1) and w.ings.cut==cut,"cultivate stubble once")
    w.ings.work(I.TRACTOR,HERE+direction*1.9,direction,w.day())
    check(not w.ings.tilled[k] and w.ings.sown==3 and w.ings.swaths[k]==2,"tractor plants cover on disturbed strip")
    var covered:=w.snapshot()
    w.restore(covered)
    check(files.valid_world(covered) and w.ings.sown==3 and w.ings.cut==cut,"unharvested cover does not become sold grain on reload")
    check(w.apply(i,4,true,HERE) and w.ings.sown==2 and w.ings.cut==cut,"incorporate cover without duplicating income")
    w.ings.next_crop(365)
    check(not w.ings.tilled.has(1) and not w.ings.sown and not w.ings.cut and w.ings.pack().size()==14,"annual wheat reset")
    w.restore(first)
    for j:int in 3:
        w.player=I.centre(k+j)
        check(w.apply(i+j,4,true,w.player),"practice pass "+str(j))
    check(w.learned(4) and not w.queue_job(i,4),"learn brush and reject repeats")
    check(w.queue_job(i+3,4) and not w.queue_job(i+3,4),"queue once")
    var code:=w.orders[0]
    check(W.order_cell(code)==i+3 and W.order_tool(code)==4 and not w.reserved(k+3),"no hose, seed or reservation collision")
    check(w.farmer_for_job() and files.valid_world(w.snapshot()),"farmer on site and queued save")
    for frame:int in 120:
        if w.orders.is_empty():break
        w.work_frame(.05,true)
    check(w.ings.tilled[k+3] and w.finished==1 and not w.blocked and w.orders.is_empty(),"live farmer reaches and tills next parcel")
    w.player=V.SPAWN
    var home:=w.helper
    check(w.queue_job(i+4,4) and w.queue_job(i+5,4) and not w.farmer_for_job(),"Nell takes remote jobs")
    w.work_frame(.05,false)
    var working:=w.snapshot()
    check(files.valid_world(working) and w.live_actor==2 and W.wheat_cell(w.helper)>=0,"save during field walk")
    bad=bytes_to_var(working)
    bad.wheat_return=HERE
    check(not files.valid_world(var_to_bytes(bad)),"reject field return outside home map")
    w.unqueue()
    w.unqueue()
    check(w.helper==home and not w.ings.helper_home.is_finite(),"undo field work returns Nell")
    w.restore(working)
    for frame:int in 180:
        if w.orders.is_empty():break
        w.work_frame(.05,false)
    check(w.finished==3 and w.helper==home and not w.blocked and w.ings.tilled[k+5],"live helper returns from field")
    check(files.valid_world(w.snapshot()) and w.home.charge==90-6*W.Home.PASS,"charge for six parcels")
    w.restore(first)
    w.mode=W.Mode.CREATIVE
    var clock:=Clock.new(w)
    var pin:=w.snapshot()
    clock.begin()
    check(w.apply(i,4,true,HERE),"direct pass at pin")
    clock.remember(["tool",i,4,HERE,Vector2.INF,true])
    check(clock.paint(i+1,4) and clock.paint(i+2,4),"record field jobs")
    seek(clock,24)
    var future:=w.snapshot()
    check(w.ings.tilled[k] and w.ings.tilled[k+2] and w.finished==2 and w.helper==home,"minute crew")
    seek(clock,0)
    check(w.snapshot()==pin,"rewind direct and planned work")
    seek(clock,24)
    check(w.snapshot()==future,"deterministic replay")
    clock.leave(false)
    check(w.snapshot()==pin,"cancel pin")
    var plot:=V.cell(Vector2(-3,15))
    check(w.queue_job(i,4) and w.queue_job(plot,4) and w.queue_job(i+1,4),"mixed wheat and garden queue")
    for minute:int in 60:
        if w.orders.is_empty():break
        w.crew()
    check(w.ings.tilled[k] and w.ings.tilled[k+1] and w.water.treatment[plot]==4,"separate garden and field effects")
    check(w.helper==V.position_of(plot) and w.finished==3 and w.blocked==0 and files.valid_world(w.snapshot()),"rejoin garden at previous destination")
    w.restore(first)
    w.mode=W.Mode.CREATIVE
    for j:int in 120:w.queue_job(V.COUNT+j,4)
    check(w.orders.size()==120 and not w.queue_job(V.COUNT+120,4),"queue limit still applies")
    bad=bytes_to_var(w.snapshot())
    bad.walk.orders[0]=W.WHEAT_JOB+I.COUNT
    check(not files.valid_world(var_to_bytes(bad)),"no out of range wheat jobs")
    print("Wheat rotavator checks=",checks," failures=",failures)
    quit(1 if failures else 0)
