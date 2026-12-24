extends "res://tests/controls.gd"
const T:=preload("res://sim/trails.gd")
func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.captured=true
    game.skip_exit_save=true
    game.away=false
    var h:=game.hud
    h.high=false
    game.ramble_open()
    var r:=h.ramble
    var w:=game.state
    var c:=r.country
    var water:=w.water.balance_error()
    r.equip(3)
    r.update(.02,Vector2.ZERO)
    r.interact()
    r.update(.45,Vector2.ZERO)
    check(w.holding.targets==3 and w.holding.spent==1,"straw target")
    r.equip(0)
    for j:int in T.SITES.size():
        r.travel_to(j)
        r.pos=T.SITES[j]+Vector2(0,3.)
        r.update(.01,Vector2.ZERO)
        check(r.monument==j,"landmark "+str(j))
        r.interact()
        check(w.holding.stamps&(1<<j)!=0,"stamp "+str(j))
        if j%5==0:await process_frame
    check(w.holding.discoveries()==30,"all six trails")
    check(water==w.water.balance_error(),"valley never creates water")
    for p:Vector2 in [Vector2(479,-479),Vector2(-479,-479),Vector2(-479,479),Vector2(479,479)]:
        r.pos=p
        for j:int in 32:r.update(.01,Vector2.ZERO)
        check(c.cells.size()==25 and c.queue.is_empty(),"Light budget across corners")
        await process_frame
    print("STREAM Light ",c.cells.size()," cells ",c.built," lifetime builds, worst ",c.worst," us")
    r.travel_to(20)
    r.interact()
    check(r.town,"market")
    w.garden.basket[0]=2
    game.trail_action("trail_give")
    game.trail_action("trail_give")
    check(w.garden.basket[0]==1 and w.holding.trust==2,"one donation per week")
    game.trail_action("trail_sell")
    check(w.trade.pennies==2 and w.garden.basket[0]==0,"sell apple")
    game.ramble_close()
    print(passed," country checks passed")
    game.finish(2 if failed else 0)
