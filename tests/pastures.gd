extends "res://tests/controls.gd"
## Exercise the actual menu actions and reversible farm, in an isolated profile.
const P:=preload("res://sim/pasture.gd")
func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.captured=true
    game.skip_exit_save=true
    game.away=false
    game.start_files("user://qa/pasture-"+str(Time.get_ticks_usec()))
    game.front_open()
    game.command("quick")
    var w:=game.state
    var g:=w.garden
    var h:=game.hud
    check(game.files.valid_world(w.snapshot()),"original save")
    for t:int in 4:
        var offset:=P.pivot(0)
        var r:=P.axis(t)
        check(P.clears(0,Vector2.ZERO,t,(offset+Vector2(1.86,0)).rotated(-r)) and not P.clears(0,Vector2.ZERO,t,(offset+Vector2(1.87,0)).rotated(-r)),"half metre "+str(t))
        check(not P.clears(0,Vector2.ZERO,t,(offset+P.extent(0)+Vector2(.42,.42)).rotated(-r)),"rounded corner "+str(t))
    game.yard_open(6)
    var p:=h.plan_pin
    var q:=p+P.pivot(0)
    var kept:=p+Vector2(0,1)
    check(g.plant(g.ids["damson"],q,5,w.minute) and g.plant(g.ids["broad_bean"],kept,1,w.minute),"orchard fixtures")
    w.trade.pennies=0
    var logs:=w.holding.logs
    check(w.start_field(0,p,0,0,3)!="" and g.sites.has(q) and w.holding.logs==logs,"cannot afford panels")
    w.trade.pennies=24
    var original:=w.snapshot()
    game.command("pen_build")
    game.command("pen_right")
    check(h.sky_site and w.to_clear(0,p,h.site_turn).is_empty(),"turn saves damson")
    game.command("pen_left")
    game.command("pen_place")
    check(h.confirm_clear and g.sites.has(q),"pause for warning")
    game.command("front_back")
    check(not h.sky_site and g.sites.has(q) and w.holding.fields.pens.is_empty(),"cancel keeps plant")
    game.command("pen_build")
    for j:int in 3:game.command("pen_roof")
    game.command("pen_place")
    game.command("pen_place")
    check(w.holding.fields.pens.size()==1 and h.watching_build,"build starts")
    if w.holding.fields.pens.is_empty():
        game.finish(1)
        return
    game.command("wake")
    var row:=w.holding.fields.pens[0]
    check(w.trade.pennies==6 and w.holding.logs==logs and row[P.TIMBER]==1 and not g.sites.has(q) and g.sites.has(kept),"roof charge, tree log and clearance")
    check(w.site_issue(1,p)!="" and w.start_field(0,p+Vector2(12,0),1)!="","reject collisions and duplicate flock")
    for step:int in 4:
        w.minute=row[P.START]+40*step
        game.present(.1)
        check(P.stage(row,w.minute)==step and (game.ranch.groups[0].is_empty()==(step<3)),"stage "+str(step))
        if step==1:
            var snap:=w.snapshot()
            check(game.files.valid_world(snap),"valid half-built save")
            w.restore(original)
            game.present(0.)
            check(w.holding.fields.pens.is_empty() and g.sites.has(q),"restore before clearing")
            w.restore(snap)
            row=w.holding.fields.pens[0]
            check(w.holding.logs==logs and row[P.TIMBER]==1 and not g.sites.has(q),"no repeat timber")
    var before:=w.water.butt
    w.holding.roof_time=w.minute
    w.water.advance(23)
    check(w.water.butt-before==(w.water.roof.size()+3)*23 and w.water.balance_error()==0,"gutters conserve rain")
    w.home.charge=0
    w.chores(row[P.START],30)
    check(w.home.charge==0,"no early solar")
    w.chores(w.minute,720)
    check(w.home.charge>0 and w.home.charge<=w.Home.CAPACITY,"daylight charge")
    g.ages[g.sites.find(kept)]+=1000
    w.pasture_round(w.minute+1440)
    check(row[P.LAST]==P.BROWSED and w.holding.litter>0 and row[P.WATER]<4,"browse bedding water")
    game.yard_open(6)
    game.command("pen_care")
    check(row[P.WATER]==4 and w.water.balance_error()==0,"refill from tank")
    game.command("pen_fix")
    if row[P.FENCE]==0:game.command("pen_fix")
    check(row[P.FENCE]==1 and w.holding.logs==logs-1 and P.valid(w.holding.fields.pack()),"fence upgrade")
    game.command("pen_rest")
    var cover:=row[P.COVER]
    w.pasture_round(w.minute+2880)
    check(row[P.COVER]>cover and row[P.LAST]==P.RESTED,"rest ground")
    for kind:int in [P.GOAT,P.PEAFOWL]:
        var counts:Array[int]=[0,0,0]
        for j:int in (3 if kind==P.PEAFOWL else 2):
            var test:=P.new()
            test.add(kind,p,j,0)
            for d:int in 1000:
                if P.breaks_out(test.pens[0],d,55):counts[j]+=1
        check(counts[0]>counts[1] and counts[1]>0 and counts[2]==0,"boundary risk "+str(counts))
    w.mode=W.Mode.CREATIVE
    for kind:int in range(1,P.NAMES.size()):
        game.command("pen_kind"+str(kind))
        var failure:=w.start_field(kind,h.plan_pin,0,kind%4)
        if failure!="":
            h.site_turn=kind%4
            h.suggest_site()
            failure=w.start_field(kind,h.plan_pin,0,h.site_turn)
        check(failure=="",P.HOMES[kind]+" "+failure)
    w.minute+=400
    game.present(.1)
    check(game.ranch.groups.size()==P.NAMES.size() and not game.ranch.groups[-1].is_empty(),"all animated groups")
    check(game.files.valid_world(w.snapshot()),"full ledger round trip")
    var bad:=w.holding.fields.pack()
    bad[P.TURN]=4
    check(not P.valid(bad),"reject invalid turn")
    print("PASTURES ",passed," failed=",failed)
    game.finish(int(failed))
