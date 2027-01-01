extends SceneTree
## In-memory only. No player save slots are opened by this test.
const W:=preload("res://sim/walk.gd")
const T:=W.Trade
const Files:=preload("res://sim/farm_files.gd")
const BED:=Vector2(1,16)
const SPOT:=Vector2(1,18)
var failures:=0

func check(ok:bool,what:String)->void:
    if ok:return
    failures+=1
    push_error("Hand harvest: "+what)

func pull(w:W)->void:
    check(w.garden.plant(T.crop(0),BED,5,w.minute),"plant a ripe head")
    check(w.pull_cabbage(w.garden.sites.size()-1),"pull ripe head")

func _init()->void:
    var w:=W.new()
    var files:=Files.new()
    files.schema={"walk":w.values(w),"field":w.values(w.water),"trade":w.values(w.trade),"garden":w.garden.pack()}
    var g:=w.garden
    var t:=w.trade
    var k:=T.crop(0)
    var units:=T.need(0)
    var old:=w.snapshot()
    check(files.valid_world(old),"legacy farm without a barrow")
    check(not w.pull_cabbage(0) and not w.pull_cabbage(-1),"wrong crop or absent index")
    check(g.plant(k,BED,4,w.minute),"plant filling head")
    var i:=g.sites.size()-1
    check(not w.pull_cabbage(i) and g.sites[i]==BED,"leave immature cabbage alone")
    g.ages[i]=g.card(i).span()
    g.refresh()
    var before:=w.snapshot()
    check(w.pull_cabbage(i) and g.sites.size()==i and not w.pull_cabbage(i),"lift one annual")
    check(g.basket[k]==0 and w.holding.barrow.carried,"no second copy in basket")
    check(not t.give_head(w.holding.barrow,w.minute),"no unrequested delivery")
    var carried:=w.snapshot()
    check(files.valid_world(carried),"held save")
    var bad:Dictionary=bytes_to_var(carried)
    bad.barrow[7]=1
    check(not files.valid_world(var_to_bytes(bad)),"reject invalid carried flag")
    bad.barrow[7]=true
    bad.barrow[2][0]=1
    check(not files.valid_world(var_to_bytes(bad)),"hands cannot push barrow while carrying")
    check(not w.put_cabbage(Vector2.INF) and not w.put_cabbage(W.V.WELL),"invalid placement")
    check(w.put_cabbage(SPOT) and not w.put_cabbage(BED),"place once")
    var placed:=w.snapshot()
    var legacy:Dictionary=bytes_to_var(placed)
    check(len(legacy.barrow)==7 and len(legacy.booking)==3 and files.valid_world(placed),"legacy loose head and booking")
    check(not w.lift_cabbage(-1) and w.lift_cabbage(0) and not w.lift_cabbage(0),"lift once")
    check(w.stow_cabbage() and not w.stow_cabbage() and g.basket[k]==units,"stow exactly one")
    check(t.move_stock(g,T.Store.BASKET,T.Store.CART,k,units)==units,"stowed cabbage can be sold")
    check(t.move_stock(g,T.Store.CART,T.Store.BARN,k,units)==units,"move that head to the barn")
    var cart:=w.holding.barrow
    check(cart.transfer(t.barn,k,units,true),"load barrow")
    cart.spill(SPOT)
    cart.pushing=true
    check(not w.lift_cabbage(0),"release handles before lifting")
    cart.pushing=false
    check(w.lift_cabbage(0) and w.put_cabbage(SPOT) and cart.roll_time==1.,"carry spilled head without rolling")
    pull(w)
    check(not w.put_cabbage(SPOT) and cart.carried,"do not stack on loose heads")
    for j:int in range(1,cart.MAX_DROPS):
        cart.fallen.append(SPOT+Vector2(0,j))
    check(not w.put_cabbage(BED) and cart.carried and w.stow_cabbage(),"full ground leaves stow available")
    w.restore(before)
    check(not w.holding.barrow.carried and g.sites[i]==BED and w.pull_cabbage(i) and w.snapshot()==carried,"replay pull")
    w.restore(placed)
    check(not w.holding.barrow.carried and w.holding.barrow.fallen[0]==SPOT and w.snapshot()==placed,"restore loose")
    var oldest:Array=legacy.barrow
    oldest.resize(4)
    check(files.valid_world(var_to_bytes(legacy)),"four-field barrow")
    w.restore(var_to_bytes(legacy))
    check(not w.holding.barrow.carried and w.holding.barrow.fallen.is_empty(),"restore oldest barrow")
    w.restore(carried)
    check(w.holding.barrow.carried and w.holding.barrow.fallen.is_empty() and w.snapshot()==carried,"restore held")
    check(g.plant(k,BED,5,w.minute) and not w.pull_cabbage(i),"arms already full")
    check(t.accept(0,w.minute) and t.remaining_heads(w.minute)==3,"accept order")
    w.minute=t.booking.until-60
    check(t.give_head(w.holding.barrow,w.minute) and not t.give_head(w.holding.barrow,w.minute),"hand over one")
    check(t.remaining_heads(w.minute)==2 and t.pennies==0 and not t.deliver(0,g,w.minute),"credit one without payment")
    check(W.Common.promised(t,k,w.minute)==units*2 and t.target(0,w.minute)==units*3,"reserve only outstanding portions")
    var part:=w.snapshot()
    check(files.valid_world(part),"partial delivery save")
    bad=bytes_to_var(part)
    bad.booking[3]=3
    check(not files.valid_world(var_to_bytes(bad)),"unsettled third head")
    bad.booking[3]=4
    check(not files.valid_world(var_to_bytes(bad)),"reject extra heads")
    check(w.pull_cabbage(i) and t.give_head(w.holding.barrow,w.minute) and t.pennies==0,"second head")
    pull(w)
    check(t.give_head(w.holding.barrow,w.minute) and t.remaining_heads(w.minute)==0,"third head")
    check(t.pennies==T.REWARD[0]+T.PREMIUM and t.requests[0]==T.THANKED and not t.deliver(0,g,w.minute),"earn Christmas reward once")
    check(files.valid_world(w.snapshot()),"completed delivery save")
    w.restore(part)
    check(t.booking.heads==1 and t.remaining_heads(w.minute)==2,"rewind handover")
    g.basket[k]=units+1
    t.barn[k]=units-1
    check(t.deliver(0,g,w.minute) and not g.basket[k] and not t.barn[k],"basket and barn settle remainder")
    w.restore(part)
    w.minute=t.booking.until
    check(t.remaining_heads(w.minute)==0 and t.deliver(0,g,w.minute) and t.pennies==T.REWARD[0],"earlier head counts for late supper")
    w.restore(carried)
    check(t.booking.heads==0 and t.accept(0,w.minute),"fresh order after rewind")
    w.minute=t.booking.until
    check(t.give_head(w.holding.barrow,w.minute) and t.pennies==T.REWARD[0] and not t.booking.festive,"one late head")
    w.restore(carried)
    t.requests[0]=T.ACCEPTED
    check(t.booking.until==0 and t.give_head(w.holding.barrow,w.minute),"legacy supper without a deadline")
    check(t.pennies==T.REWARD[0] and files.valid_world(w.snapshot()),"save completed legacy supper")
    w.restore(old)
    check(not w.holding.barrow.carried and not t.booking.heads and w.snapshot()==old,"old save clears carry and delivery")
    print("Cabbage carry failures: ",failures)
    quit(1 if failures else 0)
