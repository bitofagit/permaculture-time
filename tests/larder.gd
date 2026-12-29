# After tests/first_basket.gd, try this larger example. It starts the actual game in a
# test folder, reserves food for orders, jumps over several mornings and compares the
# results after a rewind.

extends "res://tests/controls.gd"
const C:=W.Common

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files(OS.get_user_data_dir().path_join("test-farms/chalk-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("story")
    game.command("story_skip")
    var w:=game.state
    var t:=w.trade
    var g:=w.garden
    var u:=game.hud
    var a:=w.common
    var c:=game.clock
    var farm:=w.snapshot()
    check(a.mode==C.AUTO and a.lines.is_empty() and game.files.valid_world(farm),"new farm opens quietly")
    var old:Dictionary=bytes_to_var(farm)
    old.erase("common")
    check(game.files.valid_world(var_to_bytes(old)),"0.2.52 still readable")
    var k:=t.crop(0)
    t.barn[k]=66
    t.barn[0]=9
    t.barn[5]=40
    t.cart[0]=10
    g.basket[0]=5
    t.accept(0,w.minute)
    t.accept(1,w.minute)
    var dawn:=1860
    w.chores(w.minute,1440)
    check(not a.lines.size() and t.barn[k]==66 and t.barn[0]==9 and t.barn[5]==40,"promised heads, apples, home stores and comfrey stay put")
    t.barn[0]+=3
    w.chores(w.minute+1440,1440)
    check(a.lines.size()==1 and a.lines[0]==PackedInt32Array([2,0,0,-3]) and t.barn[0]==9,"Mabel takes the actual surplus")
    check(t.cart[0]==10 and g.basket[0]==5 and t.requests[0]==t.ACCEPTED,"no basket, cart or request side effects")
    var gift:=a.parcel
    w.chores(w.minute+2880,2880)
    check(t.barn[gift]==1 and a.lines[0][3]==1 and a.due<0,"one seasonal return after two mornings")
    w.chores(w.minute+5760,1440*7)
    check(a.lines.size()==2 and w.holding.trust==1,"the only gift is not passed straight back")
    a.change(C.BY_HAND)
    check(not a.give(t,w.holding,dawn,0,k,1) and not a.give(t,w.holding,dawn,1,5,1),"manual offers protect promises and exclude non-food")
    a.change(C.OFF)
    w.restore(var_to_bytes(old))
    check(w.common.mode==C.AUTO and w.common.lines.is_empty(),"older saves cannot inherit another farm's board")
    t.barn[0]=20
    w.holding.worker=1
    w.holding.spirit=74
    w.holding.litter=1
    w.holding.tasks=1
    w.holding.hens=0
    w.common.practise(C.FARMER)
    w.common.practise(C.FARMER)
    var start:=w.snapshot()
    w.chores(w.minute,8*1440)
    var bulk:=w.snapshot()
    check(w.common.fitness[C.FARMER]==1 and w.common.fitness[C.HAND]>2 and w.common.fitness[C.NELL]==0,"one active day per person, no training while idle")
    check(w.common.lines.size()==3 and w.common.lines[0][1]==1,"Kit takes the next turn")
    w.restore(start)
    for i:int in 8*1440:w.chores(w.minute+i,1)
    check(w.snapshot()==bulk,"bulk dawn and minute-by-minute ledger agree")
    w.restore(start)
    c.begin()
    c.days(8)
    while c.waiting:c.seek_step()
    var future:=w.snapshot()
    check(w.common.lines.size()==3 and w.common.fitness[C.HAND]>2,"time preview simulates both food and work")
    seek(0)
    check(w.snapshot()==start and w.common.lines.is_empty(),"pin restores food, pending gifts and bodies")
    c.days(8)
    while c.waiting:c.seek_step()
    check(w.snapshot()==future,"replay exactly matches")
    c.leave(false)
    game.travel(V.STORE+Vector2(2.17,-4.95))
    game.cam.yaw=PI
    game.present(.03)
    check(game.destination()=="Chalk" and game.lane.slate.last=="Open to neighbours","live wall board has its own interaction")
    game.action(KEY_E)
    check(u.menu=="Sharing","E opens the board")
    game.pad_button(JOY_BUTTON_B,true)
    check(u.menu=="","pad Back returns to the yard")
    game.action(KEY_E)
    game.command("more")
    game.command("hand")
    game.command("plus")
    game.command("person")
    game.command("give")
    check(w.common.reserve==7 and w.common.lines.size()==1 and w.common.lines[0][1]==1 and t.barn[0]==18,"choose amount and recipient")
    game.action(KEY_Q)
    check(u.menu=="","universal back from the yard")
    w.chores(w.minute,2*1440)
    w.minute+=2*1440
    check(w.common.lines.size()==1 and w.common.due==2,"manual mode leaves the parcel for collection")
    game.travel(V.STORE-Vector2(0,3.3))
    game.present(.03)
    game.action(KEY_E)
    game.command("slate")
    check(u.menu=="Sharing" and u.chalk_return=="Village","access from shelves")
    game.command("parcel")
    game.command("parcel")
    check(w.common.lines.size()==2 and t.barn[w.common.parcel]==1,"no double collection")
    game.action(KEY_ESCAPE)
    check(u.menu=="Village" and u.place=="Barn","return to shelves")
    game.command("close")
    game.yard_open(0)
    game.command("figures")
    check(u.show_figures,"figures available on request")
    game.command("slate")
    game.command("off")
    game.command("close")
    check(u.menu=="Holding" and w.common.mode==C.OFF,"off from the farm desk")
    game.command("front_back")
    var count:=t.barn.duplicate()
    w.chores(w.minute,14*1440)
    w.minute+=14*1440
    check(count==t.barn and w.common.lines.size()==2,"off means no movement")
    game.present(.033)
    check(game.extra_hand.visible and game.extra_hand.trained>0. and game.extra_hand.arms[0].scale.x>1.,"trained volunteer in the yard")
    check(game.save_present("one"),"save household")
    w.restore(farm)
    game.files.scan()
    check(game.load_present("one") and w.common.mode==C.OFF and w.common.reserve==7 and w.common.lines.size()==2 and w.common.fitness[C.HAND]>0,"board and bodies persisted")
    w.restore(farm)
    w.garden.rules.values[w.garden.rules.NEIGHBOURS]=0
    t.barn[0]=60
    w.chores(w.minute,1440*8)
    check(t.barn[0]==60 and w.common.lines.is_empty(),"solo stays solo")
    w.restore(farm)
    w.holding.worker=2
    w.holding.spirit=75
    t.pennies=100
    game.present(.033)
    check(game.extra_hand.shift==2 and game.extra_hand.trained==0.,"new paid hand starts fresh")
    var tip:=V.cell(Vector2(3,12))
    for d:int in C.DAYS:
        w.orders.append(V.COUNT+tip)
        w.helper=V.position_of(tip)
        w.stamina=100
        w.crew()
        w.crew()
        w.exercise(w.minute,false,false)
        w.chores(w.minute+d*1440,1440)
    game.present(.033)
    check(w.common.cost(w.holding)==3 and w.finished==C.DAYS,"trained pair spends less stamina per job")
    game.cam.first=true
    game.present(.033)
    check(game.boots_view.visible and game.boots_view.arms[0].scale.x>1.,"first-person sleeves follow the farmer")
    game.cam.first=false
    game.present(.033)
    check(game.farmer.trained==1. and game.mate.trained==1. and game.extra_hand.trained==1.,"all three builds respond to actual work")
    var fresh:=C.new()
    var days_work:=C.new()
    days_work.fitness[C.HAND]=C.DAYS
    for n:int in 14:
        fresh.hand_shift()
        days_work.hand_shift()
    check(not fresh.alongside(w.holding) and days_work.alongside(w.holding),"a practised hand can keep going longer")
    fresh.recover(7)
    check(fresh.alongside(w.holding),"automatic break lets the helper rejoin")
    check(w.common.food_name(0,1)=="apple" and w.common.food_name(8,2)=="broad beans","handwritten quantities")
    var scale_before:=game.mate.arms[0].scale
    game.present(.033)
    check(game.mate.arms[0].scale.is_equal_approx(scale_before),"scaling never compounds")
    w.stamina=0
    game.present(.033)
    check(game.mate.rig.rotation.x<-.07,"Nell catches her breath")
    w.restore(farm)
    game.present(.033)
    check(not game.extra_hand.visible and game.mate.arms[0].scale.is_equal_approx(Vector3.ONE),"no ghost or stale build on restore")
    t.barn[0]=85
    w.chores(w.minute,90*1440)
    check(w.common.lines.size()==C.LIMIT and w.common.lines[0][0]>w.common.lines[-1][0],"bounded newest-first history")
    w.common.change(C.OFF)
    check(w.common.due==-1 and not w.common.collect(t,365),"stopping sharing cancels pending visits")
    w.common.fitness[0]=90
    check(not game.files.valid_world(w.snapshot()),"reject bad conditioning")
    w.common.fitness[0]=0
    w.common.lines[0][2]=500
    check(not game.files.valid_world(w.snapshot()),"reject fabricated crop")
    print("LARDER ",passed," checks passed. failed=",failed)
    game.finish(2 if failed else 0)
