extends "res://tests/yard_games.gd"
const SheepPen:=preload("res://sim/pasture.gd")
func settle()->void:
    for i:int in 350:
        if not game.clock.waiting:break
        game.clock.seek_step()
    game.present(0.)

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files("user://qa/lambs-"+str(Time.get_ticks_usec()))
    game.front_open()
    game.command("quick")
    var w:=game.state
    var u:=game.hud
    var c:=game.clock
    c.paused=true
    var old:=w.snapshot()
    game.action(KEY_F9)
    game.command("farm_drive")
    var r:=u.drive
    game.pad_button(JOY_BUTTON_DPAD_LEFT,true)
    game.pad_button(JOY_BUTTON_A,true)
    game.pad_button(JOY_BUTTON_A,false)
    game.pad_button(JOY_BUTTON_DPAD_DOWN,true)
    u.table_tick(.1,Vector2.ZERO)
    check(r.down and r.crouch>0. and not r.help,"Pad starts the drive and calls down")
    game.pad_button(JOY_BUTTON_B,true)
    check(u.table==null and not w.holding.leys.moves,"Early departure leaves grass alone")
    game.command("farm_drive")
    r=u.drive
    game.action(KEY_1)
    game.action(KEY_SPACE)
    game.pad_button(JOY_BUTTON_A,true)
    for i:int in 860:
        u.table_tick(.033,Vector2.ZERO)
        if r.paid:break
    game.pad_button(JOY_BUTTON_A,false)
    check(r.paid and w.holding.leys.moves==1,"All six home and ledger updated")
    var wallet:=w.trade.pennies
    r.book(w)
    check(w.trade.pennies==wallet,"The whistle cannot pay twice")
    game.action(KEY_P)
    check(u.drive.practice_only(),"Same day repetition is practice")
    game.action(KEY_ESCAPE)
    game.command("yardtab1")
    game.command("farm_family")
    check(u.yard_tab==7,"Livestock opens the lambing book")
    game.command("farm_invite")
    check(not game.courtship and w.holding.lambing.joined<0,"Needs a fold")
    game.command("farm_replay")
    check(game.courtship and not u.visible,"Rehearsal opens a camera")
    game.held_codes[JOY_BUTTON_A]=JOY_BUTTON_A
    var origin:=w.minute
    for i:int in 70:game._process(1./30.)
    check(not game.courtship and u.visible and w.holding.lambing.joined<0 and w.minute==origin,"Rehearsal returns without changing time")
    check(game.held_codes.is_empty(),"Rehearsal releases the confirm button")
    game.command("farm_fold")
    check(u.sky_site and u.stock_kind==SheepPen.SHEEP,"Fold placement from the book")
    game.command("pen_place")
    var pen:=w.holding.fields.pens[0]
    var family:=w.holding.lambing
    check(not family.invite(w.holding.fields,w.minute),"Finish construction first")
    w.minute=pen[SheepPen.READY]
    u.watching_build=false
    u.resting=false
    c.paused=true
    for field:int in [SheepPen.LOOSE,SheepPen.COVER,SheepPen.WATER]:
        var saved:=pen[field]
        pen[field]=1 if field==SheepPen.LOOSE else 0
        check(not family.invite(w.holding.fields,w.minute),"Care gate "+str(field))
        pen[field]=saved
    game.action(KEY_F9)
    game.command("farm_family")
    game.command("farm_invite")
    check(game.courtship and family.joined==w.minute,"One invitation recorded")
    var skip:=InputEventKey.new()
    skip.keycode=KEY_ESCAPE
    skip.pressed=true
    game._unhandled_input(skip)
    check(not game.courtship and u.visible and family.joined==w.minute,"Skip keeps the visit")
    check(not family.invite(w.holding.fields,w.minute+1),"No duplicate visit")
    var expected:=w.snapshot()
    check(game.files.valid_world(expected),"Both ledgers pass save checks")
    var broken:Dictionary=bytes_to_var(expected)
    for bad:Variant in [w.minute-1,w.minute+1,"bad",null,-10]:
        broken.tupping=bad
        check(not game.files.valid_world(var_to_bytes(broken)),"Reject corrupt visit")
    var term:=family.due()
    check(family.count(term-1)==0 and family.count(term)==2,"Twins appear on the right minute")
    game.command("farm_due")
    settle()
    check(c.testing and c.estimated() and w.minute==term and game.ranch.nursery.size()==2,"Time preview shows the family")
    c.seek(0.)
    settle()
    check(game.ranch.nursery.is_empty() and w.holding.lambing.joined==family.joined,"Rewind removes both lambs")
    c.seek(family.TERM)
    settle()
    check(game.ranch.nursery.size()==2,"Replay is stable")
    game.exit_trial(false)
    game.present(0.)
    check(w.minute==family.joined and game.ranch.nursery.is_empty(),"Leaving forecast restores the ewe")
    w.restore(expected)
    w.minute=term+42*1440
    check(w.holding.lambing.grazing(w.minute-1)==0 and w.holding.lambing.grazing(w.minute)==2,"Young take a share at six weeks")
    check(family.stature(term)<family.stature(w.minute) and family.stature(w.minute)<family.stature(term+210*1440),"Age changes size")
    pen=w.holding.fields.pens[0]
    pen[SheepPen.FENCE]=1
    var grass:=pen[SheepPen.COVER]
    w.pasture_round(w.minute)
    check(pen[SheepPen.COVER]==grass-12,"Twins change actual grazing")
    var later:=family.joined+family.INTERVAL
    check(not family.invite(w.holding.fields,later-1) and family.invite(w.holding.fields,later+1440),"One season of rest")
    check(family.count(family.due())==1,"A single lamb in a later season")
    w.restore(old)
    check(w.holding.leys.moves==0 and w.holding.lambing.joined<0,"Legacy farm is childless")
    print("LAMBING ",passed," failed=",failed)
    game.finish(int(failed))
