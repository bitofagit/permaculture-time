extends "res://gardening.gd"
const Trade:=preload("res://sim/trade.gd")
var lane:=preload("res://render_3d/market_lane.gd").new()

func destination() -> String:
    if clock.testing or cam.kind!=Cam.Kind.WALK or not cam.on_field() or cam.view>.02:return ""
    var p:=state.player
    if p.y<23.4:return ""
    if state.garden.rules.neighbours() and p.distance_to(V.MABEL)<2.24 and (V.MABEL-p).dot(cam.forward())>0.:return "Mabel"
    if state.garden.rules.neighbours() and p.distance_to(V.KIT)<2.24 and (V.KIT-p).dot(cam.forward())>0.:return "Kit"
    if p.distance_to(V.POST)<1.7:return "Sign"
    if p.y>29.52 and p.y<=31.17 and absf(p.x-V.STORE.x)<2.98:return "Barn"
    if p.y>29.52 and p.y<=31.17 and absf(p.x-V.GARAGE.x)<2.98:return "Garage"
    var gap:=p-V.WAGON
    if absf(gap.y)<2.15 and gap.x> -2. and gap.x<4.45:return "Garage"
    return ""

func village_open(place:String) -> void:
    if place in ["Mabel","Kit","Neighbours"] and not state.garden.rules.neighbours():
        hud.toast("Solo scenario   ·   Neighbour requests are off")
        return
    if place in ["Garage","Sign","Market","Ride"] and not state.garden.rules.market():
        hud.toast("The market is closed in this scenario")
        return
    if place.is_empty() or clock.testing or clock.confirm or hud.resting:return
    hud.place=place
    hud.menu="Village"
    hud.slip=""
    hud.item=-1
    hud.hits.clear()
    hud.tip_left=0.
    hud.kit=false
    hud.readout=false
    dragging=""
    picking.hide()
    var person:=Trade.NAMES.find(place)
    if person>=0:
        farmer.hide()
        equipment.hide()
        lane.portrait(person)
    hud.select_goods(0)

func village_close() -> void:
    hud.menu=""
    hud.place=""
    hud.hits.clear()
    lane.who=-1
    cam.make_current()
    farmer.visible=not cam.hidden
    equipment.show()
    changed=true

func journey(outward:bool) -> void:
    lane.direction=1 if outward else -1
    lane.elapsed=0.
    hud.place="Ride"
    hud.slip="Out to market" if outward else "Home to Mossbeck"
    farmer.hide()
    equipment.hide()
    lane.driver.show()
    lane.ride(0.)
    lane.shot.make_current()

func arrive() -> void:
    hud.hits.clear()
    if lane.direction>0:
        state.trade.visits+=1
        hud.place="Market"
        hud.slip=""
        hud.item=-1
        hud.select_goods(0)
    else:
        village_close()
        hud.toast("Welcome home   ·   Unsold goods stay on the cart" if Trade.total(state.trade.cart)>0 else "Welcome home   ·   The cart is empty")
    lane.parked()
    cam.make_current()

func village_tick(dt:float) -> void:
    if hud.place=="Ride":
        # Sound follows the stride phase. A skipped film never queues hoofbeats.
        var before:=lane.beat()
        if lane.ride(dt):arrive()
        elif before!=lane.beat():sound.play("trot"+str(lane.beat()%2))
    elif hud.place!="Market":lane.idle(dt,state)

func village_action(id:String) -> void:
    # The sign and the notebook are read-only. Transactions require the
    # appropriate location, and are never replayable clock events.
    var where:=hud.place
    if clock.testing or hud.menu!="Village":return
    var t:=state.trade
    var g:=state.garden
    var k:=hud.item
    hud.hits.clear()
    if where=="Ride":
        if id in ["skip","close"]:arrive()
        return
    if id=="close":
        if where=="Market":journey(false)
        else:village_close()
        return
    if where!="Market" and destination()!=where:return
    var person:=Trade.NAMES.find(where)
    if person>=0:
        if id=="promise" and t.accept(person):sound.play("brass")
        elif id=="give" and t.deliver(person,g):
            sound.play("bloom")
            hud.slip="+%d p   ·   Delivered"%Trade.REWARD[person]
        elif id=="seeds" and person==0 and t.requests[person]==Trade.ACCEPTED:
            village_close()
            hud.selected=Trade.crop(0)
            hud.start_stage=0
            hud.study=false
            plant_command("carry")
        return
    if where not in ["Barn","Garage","Market"]:return
    if id in ["previous_goods","next_goods"]:
        hud.select_goods(-1 if id=="previous_goods" else 1)
        hud.slip=""
        return
    if where=="Garage" and id=="depart":
        journey(true)
        return
    if where=="Market":
        if id=="supper" and not t.supper and t.together():
            t.supper=true
            hud.slip="Supper club   ·   +1 p per unit from now on"
            sound.play("supper")
        if id=="garland" and t.buy_flags():
            hud.slip="Bunting for the gate   ·   −%d p"%Trade.COST
            sound.play("bloom")
        if k>=0 and id in ["sell_one","sell_stack"]:
            var n:=1 if id=="sell_one" else t.cart[k]
            var paid:=t.sell(k,n)
            if paid>0:
                sound.play("brass")
                hud.slip="Sold %d × %s   ·   +%d p"%[n,Trade.produce(k),paid]
                hud.select_goods(0)
        return
    if k<0:return
    var moved:=0
    var amount:=1 if id.ends_with("_one") else Trade.CAPACITY
    if where=="Barn":
        if id=="store":moved=t.move_stock(g,Trade.Store.BASKET,Trade.Store.BARN,k,g.basket[k])
        if id=="collect":moved=t.move_stock(g,Trade.Store.BARN,Trade.Store.BASKET,k,t.barn[k])
    elif where=="Garage":
        if id in ["load_one","load_stack"]:
            moved=t.move_stock(g,Trade.Store.BASKET,Trade.Store.CART,k,amount)
            moved+=t.move_stock(g,Trade.Store.BARN,Trade.Store.CART,k,amount-moved)
        if id=="unload":moved=t.move_stock(g,Trade.Store.CART,Trade.Store.BASKET,k,t.cart[k])
    if moved:
        sound.play("stake")
        hud.slip="Moved %d × %s"%[moved,Trade.produce(k)]
    elif id.begins_with("load") and Trade.total(t.cart)>=Trade.CAPACITY:hud.slip="Cart full   ·   Unload something or set off"
