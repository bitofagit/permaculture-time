extends SceneTree
const G:=preload("res://sim/garden.gd")
const W:=preload("res://sim/walk.gd")
const V:=G.V
const Plan:=preload("res://sim/prospect.gd")
const DAY:=1440
var total:=0
var failed:=false

func check(ok:bool,label:String) -> void:
    if not ok:
        failed=true
        printerr("FAIL ",label)
    total+=1

func _initialize() -> void:
    var w:=W.new()
    var f:=w.water
    var site:=f.patch
    var bean:=G.cards[G.ids["broad_bean"]]
    var open:=V.cell(Vector2(11,18))
    var shade:=V.cell(Vector2(5,19))
    var clay:=V.cell(V.HOLLOW)
    var start:=W.START
    var april:=183*DAY+start
    var pin:=w.snapshot()
    for card:G.Card in G.cards:
        for time:int in [start,april]:
            for cell:int in [open,shade,clay]:
                var plan:=Plan.new(f,cell,card,time)
                for k:int in range(1,6):
                    check(plan.best[k]==card.estimate(time,k),"ideal stage "+card.id)
                    check(plan.early[k]>=plan.best[k] and plan.early[k]>plan.early[k-1],"order "+card.id)
                    check(plan.late[k]<0 or plan.late[k]>=plan.early[k],"bounds "+card.id)
                check(plan.size_at(5.)>0. and plan.size_at(5.)<=1.,"size "+card.id)
    check(w.snapshot()==pin,"previewing all species writes nothing")
    var bright:=Plan.new(f,open,bean,start)
    var slow:=Plan.new(f,shade,bean,start)
    var spring:=Plan.new(f,open,bean,april)
    check(bright.early[5]<slow.early[5] and bright.size_at(5.)>slow.size_at(5.),"smaller and later under apple")
    check(bright.late[5]-start>spring.late[5]-april,"season and date")
    check(not bright.at_risk(5) and slow.at_risk(5),"annual may miss season")
    check(Plan.new(f,clay,bean,start,2).early[2]==start,"planting at leaf stage")
    check(site.sun[shade]<site.sun[open] and site.wind[shade]<site.wind[open],"apple shades and shelters")
    var base:=site.potential(open,f.drainage[open],bean)
    var wind:=site.wind[open]
    site.wind[open]=0.
    check(site.potential(open,f.drainage[open],bean)>base,"wind slows growth")
    site.wind[open]=wind
    var sun:=site.sun[open]
    site.sun[open]=.1
    check(site.potential(open,f.drainage[open],bean)<base,"shade slows growth")
    site.sun[open]=sun
    var untreated:=Plan.new(f,clay,bean,april)
    check(f.work(clay,4) and Plan.new(f,clay,bean,april).early[5]<untreated.early[5],"cultivation improves slow soil")
    f.absorbed[open]=12000
    var watered:=Plan.new(f,open,bean,start)
    check(watered.early[1]<bright.early[1],"starting water affects shoot")
    f.surface[open]=16000
    check(Plan.new(f,open,bean,start).early[1]>watered.early[1],"pool delays growth")
    w.restore(pin)
    for i:int in [open,shade]:
        f.absorbed[i]=14000
        check(w.garden.plant(G.ids["broad_bean"],V.position_of(i),0),"plant")
    var before:=w.snapshot()
    var realised:=w.garden.response(1,f,april)
    w.garden.advance(f,april,38*DAY)
    var ages:=w.garden.ages.duplicate()
    var health:=w.garden.vigour.duplicate()
    check(ages[1]>ages[2] and health[1]>health[2],"actual plant responds to patch")
    w.restore(before)
    for j:int in 38*24:w.garden.advance(f,april+j*60,60)
    check(w.garden.ages==ages and is_equal_approx(w.garden.vigour[1],health[1]),"weather replay on hourly steps")
    w.restore(before)
    f.weather_seed+=100
    check(w.garden.response(1,f,april)!=realised,"unseen growing conditions differ")
    check(Plan.new(f,open,bean,start).early==watered.early,"estimate cannot see the future")
    w.restore(before)
    check(w.garden.response(1,f,april)==realised,"pin restores farm weather")
    print("BEAN  open ",W.stamp(bright.early[5])," to ",W.stamp(bright.late[5]),"  shade ",(slow.early[5]-start)/1440.," to ",(slow.late[5]-start)/1440.," days")
    print(total," site checks passed" if not failed else " site checks with failures")
    quit(2 if failed else 0)
