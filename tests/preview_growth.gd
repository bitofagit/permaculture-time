extends SceneTree
## Run headless. The first frame after each drag must show the selected
## season, even if not a single minute of forecast has been processed.
const W:=preload("res://sim/walk.gd")
const G:=preload("res://sim/garden.gd")
const Clock:=preload("res://sim/timeline.gd")
const Crops:=preload("res://render_3d/crops.gd")
const Beds:=preload("res://render_3d/flower_beds.gd")
const DAY:=1440
var failed:=false

func check(ok:bool,why:String)->void:
    if not ok:
        failed=true
        printerr("FAILED ",why)
    else:print("PASS ",why)

func _initialize()->void:
    run.call_deferred()

func run()->void:
    var w:=W.new()
    w.minute+=93*DAY # 1 January
    var g:=w.garden
    var clock:=Clock.new(w)
    var plants:=Crops.new()
    var beds:=Beds.new()
    root.add_child(plants)
    root.add_child(beds)
    check(g.plant(G.ids["tomato"],Vector2(1,16),0,w.minute),"sown in the garden")
    g.flora.rows.append([Vector2(8,18),4,w.minute])
    beds.sync(g.flora,w.minute-1)
    check(not beds.copies[-1].visible,"a flower bed is hidden before it is planted")
    var pin:=w.snapshot()
    clock.begin()
    clock.dragging_strip=true
    var preview:=clock.sprouts
    for group:String in G.Season.RATES:
        var start:=w.minute-9321
        var span:=clock.YEAR+681
        check(preview.elapsed(group,start+span)-preview.elapsed(group,start)==G.Season.gain(group,start,span,1),"month weights "+group)
    clock.scrub_to(52*DAY,false)
    clock.update(.016)
    plants.tend(w,preview)
    check(not plants.models[0].visible and plants.seeds[0].visible,"winter dormancy")
    clock.scrub_to(152*DAY,false)
    clock.update(.016)
    plants.tend(w,preview)
    beds.sync(g.flora,preview.minute(w.minute))
    var spring:=plants.models[0].scale.y
    check(preview.active and clock.waiting and clock.cursor==0 and plants.models[0].visible and spring>.01 and not plants.seeds[0].visible,"spring shoot drawn before replay")
    check(beds.copies[-1].visible and beds.copies[-1].scale.y>.95,"flower bed matches the cursor")
    clock.scrub_to(224*DAY,false)
    clock.update(.016)
    plants.tend(w,preview)
    check(plants.models[0].scale.y>spring,"summer plant is larger")
    clock.scrub_to(152*DAY,false)
    clock.update(.016)
    plants.tend(w,preview)
    check(is_equal_approx(spring,plants.models[0].scale.y) and w.snapshot()==pin,"reversible without changing saved state")
    clock.dragging_strip=false
    clock.replay_budget_usec=1
    clock.update(.016)
    plants.tend(w,preview)
    check(clock.waiting and clock.cursor>0 and preview.active and is_equal_approx(spring,plants.models[0].scale.y),"release keeps the requested plant while the farm catches up")
    clock.replay_budget_usec=clock.REPLAY_BUDGET_USEC
    while clock.waiting:clock.seek_step()
    plants.tend(w,preview)
    var authoritative:=plants.models[0].transform
    plants.tend(w)
    check(not preview.active and w.minute==clock.anchor+152*DAY and plants.models[0].transform.is_equal_approx(authoritative),"completed forecast hands back exact rendering")
    clock.scrub_to(7*DAY,false)
    plants.tend(w,preview)
    check(not plants.models[0].visible,"rewind from simulated spring to dormant winter")
    clock.leave(false)
    plants.tend(w,preview)
    check(w.snapshot()==pin and not preview.active and not plants.models[0].visible,"abandon restores the original farm")
    # Keep the deterministic live preview out of future edits / save files.
    for i:int in 110:
        if g.sites.size()==G.LIMIT:break
        g.plant(G.ids["tomato"],Vector2(-25.+i%11,-23.+floorf(i/11.)),0,w.minute)
    check(g.sites.size()==G.LIMIT,"full crop capacity benchmark")
    clock.begin()
    clock.dragging_strip=true
    plants.tend(w)
    var begin:=Time.get_ticks_usec()
    var total:=0
    for d:int in 365:
        clock.scrub_to((d+1)*DAY,false)
        clock.update(.016)
        for i:int in g.sites.size():total+=preview.age(g,i,w.minute)
    var usec:=Time.get_ticks_usec()-begin
    print("PREVIEW 365 days x ",g.sites.size()," plants (estimator) ",usec," us total, mean ",usec/365.," us/frame")
    check(total>0 and w.minute==clock.anchor and clock.cursor==0,"continuous pointer motion does not replay stale targets")
    var samples:=PackedInt64Array()
    var ordinary:=PackedInt64Array()
    for d:int in 80:
        clock.scrub_to((d*4+1)*DAY,false)
        clock.update(.016)
        begin=Time.get_ticks_usec()
        plants.tend(w,preview)
        samples.append(Time.get_ticks_usec()-begin)
    for d:int in 80:
        begin=Time.get_ticks_usec()
        plants.tend(w)
        ordinary.append(Time.get_ticks_usec()-begin)
    samples.sort()
    ordinary.sort()
    print("CROP CPU 96 plants median ",samples[40]," us p95 ",samples[75]," us vs static median ",ordinary[40]," us")
    plants.free()
    beds.free()
    print("PREVIEW ", "FAILED" if failed else "PASS")
    quit(int(failed))
