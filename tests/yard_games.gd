extends "res://tests/barrow.gd"
const Round:=preload("res://sim/roundup.gd")

func guide(r:Round)->void:
    for i:int in 900:
        if r.phase!=r.GATHER:return
        var aim:=r.animal+(r.animal-Vector2(0,r.GATE)).normalized()*1.56
        game.hud.table_tick(1./60.,(aim-r.player).limit_length())

func click(p:Vector2,down:bool)->void:
    var e:=InputEventMouseButton.new()
    e.button_index=MOUSE_BUTTON_LEFT
    e.position=p
    e.pressed=down
    game._unhandled_input(e)

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files("user://qa/games-"+str(Time.get_ticks_usec()))
    game.front_open()
    game.command("quick")
    var w:=game.state
    var u:=game.hud
    var c:=w.holding.barrow
    var k:=w.Trade.crop(0)
    var amt:=w.Trade.need(0)
    c.pushing=true
    stand(w.player)
    press(KEY_K)
    check(u.table!=null,"table opens with handles")
    press(KEY_P)
    game.pad_button(JOY_BUTTON_A,true)
    check(u.packing_practice and not c.heads and u.loan.heads==1,"borrowed crate outside the food ledger")
    game.pad_button(JOY_BUTTON_B,true)
    var plot:=Vector2(16,15)
    check(w.garden.plant(k,plot,5,w.minute),"ripe harvest")
    stand(plot+Vector2(0,2.55),0.,-.59)
    game.action(KEY_E)
    check(u.table and u.whole_heads()>=1 and w.garden.in_bed(V.cell(plot))<0,"cut directly to packing")
    game.action(KEY_ESCAPE)
    w.garden.basket[k]=amt*6+1
    game.action(KEY_K)
    var o:=u.table_origin()
    var from:=o+u.table.eye.unproject_position(u.table.seat(3))
    click(from,true)
    click(o+Vector2(-40,17),false)
    check(not c.heads and u.carry==-1,"cancelled drop")
    click(from,true)
    click(o+u.table.eye.unproject_position(u.table.seat(6)),false)
    check(c.heads==1 and w.garden.basket[k]==amt*5+1,"real drag drop")
    for i:int in 5:game.pad_button(JOY_BUTTON_A,true)
    check(c.heads==6 and w.garden.basket[k]==1 and not w.fill_barrow(),"whole heads only and no compost")
    game.pad_button(JOY_BUTTON_B,true)
    for i:int in 60:
        game.cam.yaw+=.14
        game.walk_frame(1./60.)
    check(c.heads==6,"turning in place safe")
    stand(Vector2(16,15))
    game.cam.movement=Vector2.UP
    for i:int in 160:
        game.cam.yaw+=.064
        game.walk_frame(1./60.)
        if c.heads<6:break
    check(c.heads==5 and c.fallen.size()==1,"tight bend spills a real head")
    if c.fallen.is_empty():
        game.finish(1)
        return
    var spot:=c.fallen[0]
    var before:=w.snapshot()
    check(game.save_present("one"),"save the spill")
    var bad:Dictionary=bytes_to_var(before)
    bad.barrow[4]=7
    check(not game.files.valid_world(var_to_bytes(bad)),"reject an overloaded save")
    w.restore(before)
    c=w.holding.barrow
    check(c.heads==5 and c.fallen[0]==spot,"load restores stray head")
    stand(spot+Vector2(0,1.86))
    game.action(KEY_E)
    check(c.heads==6 and c.fallen.is_empty(),"pick up stray exactly once")
    stand(Vector2(V.STORE.x,29.4),PI)
    game.action(KEY_K)
    for i:int in 6:game.pad_button(JOY_BUTTON_A,true)
    check(w.trade.barn[k]==amt*6 and not c.heads and w.garden.basket[k]==1,"shelve six at barn")
    game.action(KEY_ESCAPE)
    game.action(KEY_0)
    var h:=w.holding
    h.fields.add(P.CATTLE,Vector2(-19,-10),0,0)
    h.fields.add(P.HEN,Vector2(-9,-8),0,0)
    h.fields.pens[0][P.LOOSE]=1
    h.fields.pens[1][P.LOOSE]=1
    w.pasture_round(1440)
    check(h.fields.escaped()==1 and h.fields.pens[0][P.LOOSE]==1 and not h.fields.pens[0][P.GOODS_HELD],"only major escape persists")
    w.minute=1440+725
    game.yard_open(6)
    u.stock_kind=P.CATTLE
    game.command("pen_fix")
    check(u.roundup and not u.roundup.dog and not u.roundup.worker,"no free help")
    guide(u.roundup)
    check(u.roundup.phase==Round.STEADY,"solo wrangle possible")
    game.action(KEY_ESCAPE)
    check(h.fields.escaped()==1,"cancel does not return the animal")
    h.dog=true
    h.worker=2
    game.command("pen_fix")
    var r:=u.roundup
    var side:=r.flank
    game.pad_button(JOY_BUTTON_A,true)
    check(r.flank==-side and r.dog and r.worker,"controller switches Bracken's flank")
    guide(r)
    check(r.phase==Round.STEADY,"team reaches gate")
    game.pad_button(JOY_BUTTON_A,true)
    check(r.beats==0,"off-beat tap")
    game.action(KEY_P)
    check(r.slow,"slow rhythm")
    for i:int in 600:
        if r.phase==Round.HOME:break
        u.table_tick(1./30.,Vector2(signf(r.sweet()),0))
        if r.on_beat() and not r.touched:game.pad_button(JOY_BUTTON_A,true)
    check(r.phase==Round.HOME and r.beats==3 and not h.fields.escaped(),"three balanced beats")
    game.pad_button(JOY_BUTTON_B,true)
    var saved:=w.snapshot()
    u.stock_kind=P.GOAT
    game.command("pen_practice")
    guide(u.roundup)
    check(u.roundup.phase==Round.HOME and w.snapshot()==saved,"practice leaves farm intact")
    game.action(KEY_ESCAPE)
    game.command("front_back")
    for i:int in 420:game.pip.sync(w,game.grove,1./30.)
    check(game.pip.catches>0,"Pip catches a mouse")
    w.restore(saved)
    check(not w.holding.fields.escaped() and w.trade.barn[k]==amt*6,"roundup and barn retained on restore")
    var old:Dictionary=bytes_to_var(saved)
    old.erase("barrow")
    w.restore(var_to_bytes(old))
    check(w.holding.barrow.assigned()==w.holding.litter,"recover older pooled bedding")
    print("YARD GAMES ",passed," failed=",failed)
    game.finish(int(failed))
