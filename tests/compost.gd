extends "res://tests/controls.gd"
## Feed the same cabbage twice from identical starting conditions, once
## with compost and once without. No real save or input device is used.
const G:=preload("res://sim/garden.gd")
const DAY:=1440

func settle()->void:
    while game.clock.waiting:game.clock.seek_step()

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files("user://qa/compost-"+str(Time.get_ticks_usec()))
    game.front_open()
    game.command("quick")
    var w:=game.state
    var t:=game.clock
    var g:=w.garden
    var ui:=game.hud
    var p:=Vector2(11,16)
    var i:=V.cell(p)
    var original:=w.snapshot()
    w.minute=170*DAY+750
    w.helper=p
    w.note(i,3)
    w.note(i+1,3)
    w.holding.pigs=0
    w.holding.hens=0
    w.chores(w.minute-DAY,DAY)
    check(w.holding.litter==3,"pig hurdles and chicken tractor deliver bedding")
    var pin:=w.snapshot()
    game.command("trial")
    game.action(KEY_F9)
    check(ui.menu=="Compost","heap directly accessible in a trial")
    game.command("gather_litter")
    game.command("gather_litter")
    check(w.holding.manure_pairs==1 and w.holding.litter==1 and w.holding.green==3,"two bedding only once")
    game.command("mix_heap")
    game.command("mix_heap")
    check(w.holding.manure_batch and w.holding.manure_pairs==0 and w.holding.green==2 and w.holding.brown==2,"one labelled pair used")
    check(w.holding.batch_days(w.minute)==90 and w.holding.manure_ready==0,"immature heap unavailable")
    check(game.files.valid_world(w.snapshot()),"active batch valid")
    game.command("heap_time")
    settle()
    check(w.holding.manure_ready==3 and w.holding.extra==3 and w.compost_left()==9,"forecast reaches maturity")
    var mature:=w.snapshot()
    seek(0)
    check(w.snapshot()==pin,"rewind restores manure, heap and stores")
    seek(1)
    check(w.holding.manure_batch and w.holding.litter==1,"replay collection and mixing at pin")
    seek(90*DAY-1)
    check(w.holding.manure_ready==0 and w.holding.heap>=0,"one minute before maturity")
    seek(90*DAY)
    check(w.snapshot()==mature,"same maturity from checkpoint")
    t.leave(false)
    w.restore(mature)
    w.mode=w.Mode.CREATIVE
    check(w.spread_compost(i,true) and w.holding.manure_ready==3 and w.holding.extra==3,"creative keeps real stock")
    w.restore(mature)
    check(w.grow(g.ids["winter_cabbage"],p,0,true,true) and w.holding.manure_ready==2 and g.soil.dressings[i][1]==1,"no-dig uses the same manure stock")
    w.restore(mature)
    w.helper=p
    check(g.plant(g.ids["winter_cabbage"],p,2,w.minute),"established cabbage")
    g.soil.change(i,Vector3i(-37,-26,-30))
    w.water.stored_ml+=7000-w.water.absorbed[i]
    w.water.absorbed[i]=7000
    var bed:=w.snapshot()
    var initial:=g.soil.at(i)
    var rate:=g.response(1,w.water,w.minute)
    var start_age:=g.ages[1]
    game.command("trial")
    t.days(12)
    settle()
    var untreated:=g.ages[1]
    var control:=g.soil.at(i)
    seek(0)
    check(w.snapshot()==bed,"control rewind")
    game.command("yard")
    game.command("spread")
    check(ui.brush==G.SPREAD and not game.seed_selected() and not ui.plain and ui.layer==2,"brush visible in trial")
    game.paint(p)
    check(w.compost_left()==8 and w.holding.manure_ready==3 and g.soil.at(i)==initial,"reserve without spending")
    check(not w.queue_job(i,G.SPREAD) and not w.queue_job(i+2000,G.SPREAD),"duplicate and remote rejected")
    t.undo()
    check(w.compost_left()==9 and w.orders.is_empty(),"undo frees stock")
    game.paint(p)
    t.project()
    seek(8)
    check(w.helper!=p,"Nell stands beside the crop")
    check(w.holding.manure_ready==2 and w.holding.extra==2 and w.compost_left()==8,"spend tracked portion first")
    check(w.water.treatment[i]==w.water.patch.MULCH and g.soil.at(i)==initial+Vector3i(2,6,8),"immediate dose on rooted bed")
    check(g.soil.residue.has(i) and g.soil.residue[i]==8 and g.soil.dressings.has(i) and g.soil.dressings[i][1]==1,"source and slow reserve recorded")
    check(not w.spread_compost(i,true) and w.compost_left()==8,"no double application")
    check(g.response(1,w.water,w.minute)>rate,"limiting nutrient relief")
    seek(12*DAY)
    var treated:=w.snapshot()
    print("GROWTH ",start_age," -> ",untreated," untreated / ",g.ages[1]," treated, NPK ",control," / ",g.soil.at(i))
    check(g.ages[1]>untreated and untreated>start_age,"same weather, crop and soil grow faster with compost")
    check(g.soil.at(i).x>control.x+2,"suitable dawns release extra nitrogen")
    seek(0)
    check(w.snapshot()==bed and not g.soil.dressings.has(i),"pin erases amendment record")
    seek(12*DAY)
    check(w.snapshot()==treated,"replaying spread does not multiply yield or stock")
    t.confirm=true
    t.leave(true)
    check(w.snapshot()==treated,"hop off keeps the dressed plot")
    check(w.queue_job(i+1,G.SPREAD) and game.save_present("one"),"save pending job alongside previous application")
    w.restore(original)
    check(g.soil.dressings.is_empty() and not w.holding.manure_ready,"legacy farm clears new data")
    game.files.scan()
    check(game.load_present("one") and ui.brush==G.SPREAD and w.orders.size()==1,"load brush and reservation")
    check(g.soil.dressings.has(i) and w.holding.manure_ready==2 and w.compost_left()==7,"load origin and remaining doses")
    for step:int in 250:w.work_frame(.05,true)
    check(w.holding.manure_ready==1 and w.orders.is_empty() and g.soil.dressings.has(i+1),"live spreading on bare land")
    var bad:Dictionary=bytes_to_var(w.snapshot())
    bad.heap_record=PackedInt64Array([0,0,42,0])
    check(not game.files.valid_world(var_to_bytes(bad)),"reject impossible provenance")
    bad=bytes_to_var(w.snapshot())
    bad.dressings=PackedInt64Array([i,5])
    check(not game.files.valid_world(var_to_bytes(bad)),"reject truncated reading")
    w.restore(original)
    var h:=w.holding
    h.worker=1
    h.spirit=70
    h.tasks=3
    h.litter=2
    w.morning_round(420)
    w.morning_round(DAY+420)
    check(h.manure_batch and not h.manure_pairs,"rota uses the same heap")
    w.restore(original)
    h=w.holding
    h.mix(100*DAY)
    check(h.batch_days(100*DAY)==155 and not h.manure_batch,"winter plant-only heap")
    h.work_time(100*DAY,155*DAY,0)
    check(h.extra==3 and h.manure_ready==0,"garden compost kept distinct")
    w.mode=w.Mode.FARM
    w.note(i,3)
    check(w.spread_compost(i,true) and g.soil.dressings[i][1]==0,"ordinary compost hand application")
    var n:=g.soil.at(i)
    w.water.absorbed[i]=0
    g.soil.dawn(w.water.absorbed,15.,10)
    w.water.absorbed[i]=7500
    g.soil.dawn(w.water.absorbed,0.,10)
    check(g.soil.at(i)==n and g.soil.residue[i]==8,"dry or frozen reserve stays put")
    g.soil.dawn(w.water.absorbed,12.,10)
    check(g.soil.at(i).x==n.x+1 and g.soil.residue[i]==7,"one point at a suitable dawn")
    w.restore(original)
    w.holding.litter=2
    w.holding.take_bedding()
    w.holding.mix(w.minute)
    var finish:=w.holding.heap
    w.minute=finish-80
    t.remainder=.625
    game.command("trial")
    game.action(KEY_F9)
    game.command("heap_time")
    settle()
    check(w.minute==finish and w.holding.manure_ready==3,"jump to exact ready minute from a partial day")
    t.leave(false)
    print("COMPOST ",passed," failed=",failed)
    game.finish(int(failed))
