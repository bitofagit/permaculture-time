extends "res://tests/controls.gd"
const Trade:=preload("res://sim/trade.gd")

func approach(start:Vector2,goal:Vector2,where:String) -> void:
    game.travel(start)
    var c:=game.cam
    c.first=true
    c.yaw=atan2(start.x-goal.x,start.y-goal.y)
    c.movement=Vector2.UP
    for i:int in 50:c.step(game.state,game.grove,.033)
    game.present(.01)
    var p:=game.state.player
    check(not V.blocked(p) and p.distance_to(goal)>.39 and p.distance_to(start)>.18 and (p-goal).dot(start-goal)>0.,where+" stops boots "+str(p))
    check(game.destination()==where,where+" reachable")
    press(KEY_E)
    check(game.hud.place==where,where+" opens at closest approach")
    press(KEY_ESCAPE)
    check(c.current and game.hud.menu=="",where+" releases camera")

func run() -> void:
    game=(load("res://main.tscn") as PackedScene).instantiate() as Game
    root.add_child(game)
    game.set_process(false)
    approach(V.MABEL+Vector2(0,2),V.MABEL,"Mabel")
    approach(V.KIT+Vector2(0,2),V.KIT,"Kit")
    approach(V.POST-Vector2(0,2),V.POST,"Sign")
    approach(V.STORE-Vector2(0,5),V.STORE,"Barn")
    approach(V.GARAGE-Vector2(0,4),V.GARAGE,"Garage")
    approach(V.WAGON-Vector2(0,2),V.WAGON,"Garage")
    var s:=game.state
    var g:=s.garden
    var t:=s.trade
    var c:=game.clock
    var h:=game.hud
    check(not s.grow(20,Vector2(0,V.lane(0)),1,true),"no planting on road")
    game.travel(V.TREE+Vector2(0,1.47))
    game.cam.pitch=-.21
    game.present(.05)
    check(h.crop_focus==0,"pick close to the tree")
    press(KEY_E)
    check(g.basket[0]==25 and g.stage(0)<5,"one harvest")
    press(KEY_E)
    check(g.basket[0]==25,"second press adds nothing")
    check(not t.deliver(1,g) and t.accept(1) and not t.accept(1),"accept once")
    check(t.move_stock(g,0,1,0,24)==24,"store all but one")
    check(t.deliver(1,g) and not t.deliver(1,g) and t.barn[0]==22 and g.basket[0]==0 and t.pennies==12,"split delivery paid exactly once")
    check(t.accept(0) and not t.deliver(0,g),"apples cannot pay for cabbage")
    check(s.grow(20,Vector2(1,13),5,true) and g.harvest(1)==22,"one mature cabbage")
    check(t.move_stock(g,0,2,20,1)==1 and not t.deliver(0,g) and g.basket[20]==21,"cart goods unavailable for delivery")
    check(t.move_stock(g,2,0,20,1)==1 and not t.deliver(0,g,s.minute),"one head cannot fill Christmas order")
    for i:int in 2:
        check(s.grow(20,Vector2(1,13),5,true) and g.harvest(1)==22,"finish the row")
    check(t.move_stock(g,0,1,20,30)==30 and t.deliver(0,g,s.minute) and t.together(),"deliver 3 heads from basket and barn")
    for i:int in 2:
        check(s.grow(21,Vector2(1,13),5,true) and g.harvest(1)>0,"extra crop")
    check(t.move_stock(g,0,2,21,-1)==0 and t.move_stock(g,0,2,-1,5)==0,"reject invalid transfers")
    check(t.move_stock(g,1,2,0,99)==22,"cart takes only available goods")
    check(t.move_stock(g,0,2,21,99)==24,"multiple species on cart")
    check(s.grow(20,Vector2(1,13),5,true) and g.harvest(1)==22,"another head")
    check(t.move_stock(g,0,2,20,22)==14 and g.basket[20]==8 and Trade.total(t.cart)==60,"capacity preserves overflow")
    check(t.sell(0,23)==0 and t.sell(0,0)==0 and t.sell(0,-1)==0 and t.sell(-1,1)==0,"no phantom sales")
    game.travel(V.WAGON-Vector2(0,1.88))
    game.present(.1)
    press(KEY_E)
    game.command("depart")
    var start:=game.lane.cart.position
    for i:int in 15:game._process(.05)
    check(h.place=="Ride" and game.lane.cart.position.x>start.x+2. and game.lane.driver.visible,"horse advances during journey")
    press(KEY_SPACE)
    check(h.place=="Market" and h.item==0,"arrival with several stacks")
    game.command("next_goods")
    check(h.item==20,"next stack")
    game.command("sell_stack")
    check(h.item==0 and t.cart[20]==0 and t.sold==14 and t.pennies==114,"sold-out selection advances")
    game.command("supper")
    game.command("supper")
    check(t.price(0)==3,"supper bonus applied once")
    press(KEY_ESCAPE)
    press(KEY_ESCAPE)
    check(game.cam.current and not game.lane.driver.visible and h.menu=="","skip both journeys")
    var pin:=s.snapshot()
    c.begin()
    c.days(30)
    while c.waiting:c.seek_step()
    game.village_open("Garage")
    check(h.menu=="" and t.pennies==114 and t.barn[0]==0,"hold trade during time travel")
    c.leave(false)
    check(s.snapshot()==pin and t.supper and t.cart[0]==22,"discard restores all trade counters")
    c.begin()
    c.days(30)
    while c.waiting:c.seek_step()
    c.confirm=true
    c.leave(true)
    check(t.pennies==114 and t.cart[0]==22 and t.cart[21]==24 and t.sold==14 and t.together(),"adopt keeps stock and earned pennies")
    check(t.sell(0,22)==66 and t.sell(0,22)==0,"cannot sell twice")
    s.restore(pin)
    check(t.pennies==114 and t.cart[0]==22 and s.snapshot()==pin,"restore after mutations")
    check(t.buy_flags() and not t.buy_flags() and t.pennies==84,"one charge for the flags")
    s.restore(pin)
    check(not t.decorated and t.pennies==114,"decoration follows the inventory snapshot")
    print(passed," trade and movement checks passed")
    quit(1 if failed else 0)
