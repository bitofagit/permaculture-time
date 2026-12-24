extends "res://tests/controls.gd"
const G:=preload("res://sim/garden.gd")
const Plan:=preload("res://sim/prospect.gd")
const Outlook:=preload("res://sim/outlook.gd")
const DAY:=1440
const APRIL:=183*DAY+W.START
func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.skip_exit_save=true
    var clean:=game.state.snapshot()
    var legacy:=OS.get_environment("MOSSBECK_SEEDBED_FIXTURE")
    if legacy:
        game.start_files(legacy)
        check(game.load_present("one") and not game.hud.no_dig and game.state.compost_left()==6,"0.2.28 opens with default method and full heap")
    game.state.restore(clean)
    game.start_files("user://qa/seedbeds-"+str(Time.get_ticks_usec()))
    var w:=game.state
    var g:=w.garden
    var b:=G.ids["broad_bean"]
    var card:=G.cards[b]
    var f:=w.water
    var p:=Vector2(11,16)
    var i:=V.cell(p)
    w.minute=APRIL
    var dirt:=V.cell(Vector2(V.path(13.),13.))
    check(f.patch.ground[dirt]==f.patch.PATH and f.patch.ground[i]==f.patch.TURF,"stony path and grass")
    check(f.patch.ground[V.cell(V.HOLLOW)]!=f.patch.PATH,"wet clay is not a footpath")
    var before:=w.snapshot()
    var turf:=Plan.new(f,i,card,APRIL,0,g)
    var cover:=Plan.new(f,i,card,APRIL,0,g,-1,0,p,true)
    var path:=Plan.new(f,dirt,card,APRIL,0,g)
    var bad:=Plan.new(f,dirt,card,APRIL,0,g,-1,0,V.position_of(dirt),true)
    check(before==w.snapshot(),"read-only comparisons")
    check(path.early[2]>turf.early[2] and turf.early[2]>cover.early[2],"root conditions change the leaf date")
    check(bad.early[2]>cover.early[2] and bad.early[2]<path.early[2],"card and compost cannot fix a packed path")
    check(w.apply(i,4,false,p),"rotavate")
    var tilled:=Plan.new(f,i,card,APRIL,0,g)
    check(tilled.early[2]<turf.early[2] and f.treatment[i]==4,"rotavator improves establishment")
    check(tilled.best==turf.best and turf.best==path.best and path.best==cover.best,"ideal comparison stays independent of bed")
    print("Projected April days to leaves   path ",(path.early[2]-APRIL)/1440.," grass ",(turf.early[2]-APRIL)/1440.," tilled ",(tilled.early[2]-APRIL)/1440.," covered ",(cover.early[2]-APRIL)/1440.)
    var progress:=PackedInt32Array()
    for treatment:int in [0,1,2,3]:
        w.restore(before)
        var q:=V.position_of(dirt) if treatment==0 else p
        if treatment==2:w.apply(i,4,false,p)
        check(w.grow(b,q,0,true,treatment==3),"plant condition "+str(treatment))
        f.absorbed[V.cell(q)]=11000
        g.advance(f,APRIL,18*DAY)
        progress.append(g.ages[-1])
    check(progress[0]<progress[1] and progress[1]<progress[2] and progress[1]<progress[3],"live broad bean growth follows bed choice")
    w.restore(before)
    var dose:=w.compost_left()
    check(w.grow(b,p,0,true,true) and w.compost_left()==dose-1,"one successful planting spends one")
    check(not w.grow(b,p,0,true,true) and w.compost_left()==dose-1,"occupied spot spends nothing")
    var bed:=w.snapshot()
    var peer:=V.cell(p+Vector2.RIGHT*3.)
    f.absorbed[i]=12000
    f.absorbed[peer]=12000
    f.stored_ml+=24000
    f.input_ml+=24000
    f.dry_out(100)
    check(f.absorbed[i]==11928 and f.absorbed[peer]==11900 and f.balance_error()==0,"live mulch reduces evaporation with a balanced ledger")
    w.minute+=DAY
    Outlook.new().soil_day(w)
    check(f.balance_error()==0,"estimated day conserves water")
    w.restore(bed)
    var code:=G.job(b,0)+G.BED_OFFSET
    check(G.with_compost(code) and G.species(code)==b and G.initial_stage(code)==0,"job preserves plant and stage")
    w.helper=p
    for j:int in 5:
        var target:=V.cell(p+Vector2.DOWN*(j+1))
        w.note(target,2)
        check(w.queue_job(target,code),"reserve "+str(j))
    check(w.compost_left()==0 and not w.grow(b,Vector2(15,16),0,true,true),"reservations prevent double spending")
    w.unqueue()
    check(w.compost_left()==1,"cancelled job frees one")
    game.hud.no_dig=true
    game.hud.packet=b
    check(game.save_present("one"),"save amended soil and outstanding orders")
    w.restore(before)
    game.hud.no_dig=false
    game.files.scan()
    var ok:=game.load_present("one")
    check(ok and game.hud.no_dig and w.compost_left()==1 and f.treatment[i]==5 and w.orders.size()==4,"reload method, stock, reservations and mulch")
    w.restore(before)
    w.helper=p
    w.note(i,3)
    var original:=w.snapshot()
    var t:=game.clock
    t.begin()
    check(t.paint(i,code),"reserve in a trial")
    t.seek(36.)
    while t.waiting:t.seek_step()
    var complete:=w.snapshot()
    check(w.orders.is_empty() and g.compost_used==1 and f.treatment[i]==5,"Nell spends once on execution")
    t.seek(0.)
    while t.waiting:t.seek_step()
    check(w.snapshot()==original,"rewind restores heap and soil")
    t.seek(36.)
    while t.waiting:t.seek_step()
    check(w.snapshot()==complete,"identical replay")
    t.leave(false)
    w.restore(bed)
    w.minute+=365*DAY
    check(w.compost_left()==6,"new March allocation")
    w.restore(before)
    check(w.grow(b,p,3,true),"flowering bean")
    var clover:=G.ids["white_clover"]
    check(w.grow(clover,p+Vector2.RIGHT*1.25,4,true),"clover at edge")
    check(g.flower_edge[-2]==1 and g.structure[-2]==0,"separate roots and flowering edge")
    g.web.today[g.Web.POLLEN]=0
    check(g.visits(true,3,APRIL)==1.,"no bee flight means no visit bonus")
    g.web.today[g.Web.POLLEN]=100
    check(g.visits(true,3,APRIL)>1. and g.visits(true,2,APRIL)==1. and g.visits(true,3,100*DAY)==1.,"flower and growing season required")
    g.rules.values[g.rules.WILDLIFE]=0
    check(g.visits(true,3,APRIL)==1.,"observe-only wildlife setting")
    w.restore(before)
    check(w.grow(clover,p+Vector2.RIGHT*.73,4,true),"close clover")
    var near:=g.profile(card,p)
    check(near.crowded and near.change<0 and near.flowers!="","clover can compete as well as feed bees")
    check(g.profile(card,V.TREE+Vector2(1.6,0)).shaded,"tree shade visible")
    print(passed," seedbed checks passed")
    game.finish(2 if failed else 0)
