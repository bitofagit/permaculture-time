extends "res://tests/controls.gd"
const G:=preload("res://sim/garden.gd")
const Z:=preload("res://sim/root_zone.gd")
func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.captured=true
    game.skip_exit_save=true
    game.start_files("user://qa/soil-"+str(Time.get_ticks_usec()))
    game.front_open()
    game.command("quick")
    var w:=game.state
    var g:=w.garden
    var market:=g.basket.duplicate()
    var clean:=w.snapshot()
    var p:=Vector2(11,16)
    var i:=V.cell(p)
    var bean:=g.ids["climbing_bean"]
    var bean_cell:=V.cell(p+Vector2.RIGHT)
    var before:=g.soil.at(i)
    var sample:=Z.new()
    sample.uptake(i,"winter_cabbage",1)
    check(sample.at(i)==before-Vector3i.ONE,"light seedling demand")
    sample.uptake(i,"winter_cabbage",2)
    check(sample.at(i).x==before.x-7,"heavier draw once leaves open")
    check(w.grow(g.ids["sweetcorn"],p,1,true,true),"no-dig corn")
    check(g.soil.at(i)==before+Vector3i(2,6,8) and g.soil.residue[i]==8,"compost split")
    check(g.plant(bean,p+Vector2.RIGHT,5,w.minute) and g.poles[2]<0,"unsupported bean")
    check(g.plant(g.ids["squash"],p+Vector2.LEFT,1,w.minute),"squash shoot")
    check(g.guild[1]==2 and g.yield_count(1)==g.card(1).units and not w.holding.groundcover.has(i),"recognition precedes benefits")
    g.ages[1]=g.card(1).levels[5]
    g.ages[3]=g.card(3).levels[3]
    g.refresh()
    check(g.poles[2]==1 and g.yield_count(1)==g.card(1).units+3 and w.holding.groundcover.has(i),"physical support, cover and reward")
    game.present(.1)
    check(game.crops.models[1].has_node("Runner"),"render coiled bean")
    var saved:=w.snapshot()
    check(game.files.valid_world(saved),"valid nutrient save")
    check(g.harvest(1)>0 and g.poles[1]==-1,"support lost at harvest")
    var root_n:=g.soil.at(bean_cell).x
    check(g.harvest(1)>0 and g.soil.residue[bean_cell]==10 and g.soil.at(bean_cell).x==root_n,"leave roots, no instant nitrogen")
    w.water.absorbed[bean_cell]=6000
    g.soil.dawn(w.water.absorbed,3.,8)
    check(g.soil.residue[bean_cell]==10,"cold morning")
    g.soil.dawn(w.water.absorbed,10.,8)
    check(g.soil.residue[bean_cell]==9 and g.soil.at(bean_cell).x==root_n+1,"mineralisation")
    for j:int in 12:g.soil.uptake(i,"sweetcorn",3)
    check(g.soil.at(i).x==0 and g.soil.factor(i,"sweetcorn")<g.soil.factor(i,"broad_bean"),"limited bed and differing needs")
    w.restore(saved)
    check(g.poles[2]==1 and w.holding.groundcover.has(i) and g.soil.at(i).x==before.x+2,"restore supports and soil")
    var malformed:=g.soil.pack()
    malformed[2]=101
    check(not Z.valid(malformed),"reject overfull ledger")
    w.water.absorbed[i]=8000
    w.water.treatment[i]=0
    # Same crop, weather and stores. Roots transpire in both trials, so
    # isolate the 15 mL evaporation saving by removing only surface cover.
    var covered:=w.snapshot()
    w.water.dry_out(100)
    var with_cover:=w.water.absorbed[i]
    w.restore(covered)
    w.holding.groundcover.erase(i)
    w.water.dry_out(100)
    check(with_cover-w.water.absorbed[i]==15 and with_cover<7915,"squash saves 15 percent of evaporation while roots draw water")
    w.restore(clean)
    check(g.basket==market and g.soil.pack().is_empty() and w.holding.groundcover.is_empty(),"legacy state clears changes")
    game.yard_open(4)
    var cutting:=Vector2(-28,12)
    game.hud.yard_at=cutting
    game.command("farm_ivy")
    check(g.soil.ivy.has(V.cell(cutting)) and Z.wall(cutting).is_finite() and not Z.wall(p).is_finite(),"wall and trailing ivy")
    game.command("farm_ivy_view")
    game.present(.1)
    check(game.cam.focus==cutting and game.crops.wall_plants.has(cutting),"find cutting")
    var snap:=w.snapshot()
    check(game.files.valid_world(snap),"save ivy")
    w.restore(clean)
    w.restore(snap)
    check(g.soil.ivy.has(V.cell(cutting)),"load ivy")
    w.mode=W.Mode.CREATIVE
    w.minute=270*1440+410
    w.water.absorbed[V.cell(cutting)]=6000
    w.water.stored_ml+=6000
    w.trade.pennies=100
    g.soil.leave_roots(i)
    game.yard_open(6)
    var plot:=game.hud.plan_pin
    check(w.start_field(0,plot,0,2,3)=="","pen across pin")
    var foundation:=plot+Vector2(0,2)
    check(w.net.is_point_solid(Vector2i(foundation)),"crew routes round shed")
    var pin:=w.snapshot()
    game.clock.begin()
    seek(125)
    var after:=w.snapshot()
    seek(5)
    seek(125)
    check(w.snapshot()==after,"replay with ivy, solar, animals and soil")
    game.clock.leave(false)
    check(w.snapshot()==pin,"discard leaves pin intact")
    w.restore(clean)
    check(not w.net.is_point_solid(Vector2i(foundation)),"route restored")
    print("ROOT ZONE ",passed," failed=",failed)
    game.finish(int(failed))
