extends "res://gardening.gd"
const Trade:=preload("res://sim/trade.gd")
var lane:=preload("res://render_3d/market_lane.gd").new()

## Find the person or place the farmer is facing. Use the visitor's current position
## during a walk so the player can follow and talk to them.
func destination() -> String:
    if clock.testing or cam.kind!=Cam.Kind.WALK or not cam.on_field() or cam.view>.02:return ""
    var p:=state.player
    if p.y<23.4:return ""
    if state.garden.rules.neighbours():
        for i:int in 2:
            var d:=lane.call_in.visit.at_gate[i]-p
            if d.length()<2.24 and d.dot(cam.forward())>0.:return Trade.NAMES[i]
    if p.distance_to(V.POST)<1.7:return "Sign"
    var to_slate:=V.STORE+lane.slate.OFFSET-p
    if to_slate.length()<2.6 and to_slate.y>0. and cam.forward().dot(to_slate.normalized())>.83:return "Chalk"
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
    if place=="Chalk":
        hud.open_slate()
        hud.tip_left=0.
        dragging=""
        return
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
    if place=="Barn":
        farmer.hide()
        equipment.hide()
        lane.rack.inspect(lane.shot)
        show_bins()

func show_bins() -> void:
    lane.rack.update(state.trade.barn,hud.goods(),hud.shelf_start())

func village_close() -> void:
    hud.menu=""
    hud.place=""
    hud.hits.clear()
    lane.who=-1
    if lane.rack.lamp.visible:
        lane.rack.lamp.hide()
        lane.rack.update(state.trade.barn)
        lane.shot.set_perspective(46.,.05,4000.)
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
    elif hud.place!="Market":
        if hud.place=="Barn":
            lane.shot.size=lane.rack.frame_height(get_viewport().get_visible_rect().size)
        lane.idle(dt,state)

## Translate a village button ID into a request. Inventory arithmetic belongs in
## sim/trade.gd so the barn and garage can share it.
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
        if id=="promise" and t.accept(person,state.minute):sound.play("brass")
        elif id=="festive" and person==0 and t.book_christmas(state.minute):sound.play("brass")
        elif id=="give_head" and person==0 and t.give_head(state.holding.barrow,state.minute):
            village_close()
            cabbage_lift.give()
            sound.play("bloom")
            if t.requests[0]==Trade.THANKED:
                state.holding.trust+=3
                hud.toast("Mabel   ·   Thank you for the cabbages!   ·   +%d p"%t.reward(0,state.minute))
            else:
                hud.toast("Mabel has %d of 3 for Christmas   ·   %d to bring"%[t.booking.heads,t.remaining_heads(state.minute)])
        elif id=="give" and t.deliver(person,g,state.minute):
            sound.play("bloom")
            state.holding.trust+=3
            hud.slip="+%d p   ·   Delivered"%t.reward(person,state.minute)
        elif id in ["seeds","pots"] and person==0 and t.requests[person]==Trade.ACCEPTED:
            if id=="pots" and (state.mode!=Walk.Mode.FARM or state.pots_free()==0):return
            village_close()
            hud.selected=Trade.crop(0)
            hud.start_stage=0
            hud.study=false
            plant_command("carry")
            if id=="pots":
                hud.start_stage=Trade.POT_STAGE
                hud.toast("Mabel’s pots   ·   %d left   ·   Z to check the soil   ·   E to plant"%state.pots_free())
        return
    if where not in ["Barn","Garage","Market"]:return
    if where=="Barn" and id.begins_with("bin_"):
        var chosen:=id.trim_prefix("bin_").to_int()
        if chosen in hud.goods():hud.item=chosen
        hud.slip=""
        show_bins()
        return
    if id in ["previous_goods","next_goods"]:
        hud.select_goods(-1 if id=="previous_goods" else 1)
        if where=="Barn":show_bins()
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
    # A name ending in _one requests a single item. The transfer returns the quantity
    # that really moved, which can be smaller than the request.
    var amount:=1 if id.ends_with("_one") else Trade.CAPACITY
    if where=="Barn":
        if id in ["store","store_one"]:moved=t.move_stock(g,Trade.Store.BASKET,Trade.Store.BARN,k,1 if id=="store_one" else g.basket[k])
        if id in ["collect","collect_one"]:moved=t.move_stock(g,Trade.Store.BARN,Trade.Store.BASKET,k,1 if id=="collect_one" else t.barn[k])
        show_bins()
    elif where=="Garage":
        if id in ["load_one","load_stack"]:
            moved=t.move_stock(g,Trade.Store.BASKET,Trade.Store.CART,k,amount)
            moved+=t.move_stock(g,Trade.Store.BARN,Trade.Store.CART,k,amount-moved)
        if id=="unload":moved=t.move_stock(g,Trade.Store.CART,Trade.Store.BASKET,k,t.cart[k])
    if moved:
        # Follow the apples into sim/common_table.gd. An invitation gives a visitor
        # time to walk here. The farmer can still take the apples back before the
        # visit.
        if where=="Barn" and id in ["store","store_one"]:state.common.invite(t,state.minute)
        sound.play("stake")
        hud.slip="Moved %d × %s"%[moved,Trade.produce(k)]
    elif id.begins_with("load") and Trade.total(t.cart)>=Trade.CAPACITY:hud.slip="Cart full   ·   Unload something or set off"
