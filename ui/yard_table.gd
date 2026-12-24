extends "res://ui/high_fields.gd"
## Focus mode borrows the farm camera. Stock moves atomically on
## release. Cancelling a drag never has to undo a debit or restore a crop.
const YardStage:=preload("res://render_3d/yard_table.gd")
const Round:=preload("res://sim/roundup.gd")
signal yard_cue(id:String)
var table:YardStage
var roundup:Round
var carry:=-1
var from_cart:=false
var barn_side:=false
var packing_practice:=false
var spare:=PackedInt32Array()
var loan:=W.Holding.Cart.new()
var table_back:=""
var table_msg:=""
var mark_to:=Vector2.INF
var holding_click:=false
var table_ready:=false

func stock_side()->PackedInt32Array:
    if packing_practice:return spare
    return state.trade.barn if barn_side else state.garden.basket

func tub()->W.Holding.Cart:
    return loan if packing_practice else state.holding.barrow

func whole_heads()->int:
    return floori(float(stock_side()[W.Trade.crop(0)])/W.Trade.need(0))

func open_table(r:Round=null)->void:
    table_back=menu
    menu="Yard table"
    hits.clear()
    carry=-1
    mark_to=Vector2.INF
    holding_click=false
    table_msg=""
    table_ready=false
    roundup=r
    drive=r as Drive
    drive_peek=false
    packing_practice=false
    if not r:
        barn_side=absf(state.player.x-V.STORE.x)<3.35 and absf(state.player.y-30.1)<2.55
        if barn_side and not whole_heads() and not tub().heads:barn_side=false
        from_cart=not whole_heads() and tub().heads>0
    table=YardStage.new(state,r)
    cam.get_parent().add_child(table)
    table.eye.make_current()
    table_ready=true
    table_tick(0.,Vector2.ZERO)

func exit_table()->void:
    if not table:return
    table.restore_view()
    cam.make_current()
    table.queue_free()
    table=null
    carry=-1
    roundup=null
    drive=null
    holding_click=false
    menu=table_back
    hits.clear()
    pointer=Vector2(-300,-300)
    table_ready=false

func table_origin()->Vector2:return Vector2.ZERO

func table_move(into:bool)->bool:
    var c:=tub()
    if not c.transfer(stock_side(),W.Trade.crop(0),W.Trade.need(0),into):
        table_msg="The tray is full" if into and c.heads==6 else ("No whole heads left" if into else "Empty barrow")
        return false
    table.arrival=c.heads+5 if into else mini(5,whole_heads()-1)
    table.bounce=1.
    yard_cue.emit("barrow_load_thud" if into else "basket_set_down")
    table_msg=""
    if not whole_heads() or c.heads==6:from_cart=true
    if not c.heads:from_cart=false
    return true

func table_try()->void:
    if roundup:
        roundup.slow=not roundup.slow
    elif not packing_practice and not tub().heads and not whole_heads():
        spare.resize(G.TYPES)
        spare[W.Trade.crop(0)]=6*W.Trade.need(0)
        loan=W.Holding.Cart.new()
        from_cart=false
        packing_practice=true
        table_msg="Practice only   ·   These six stay here"

func table_touch(p:Vector2,down:bool)->void:
    pointer=p
    var spot:=p-table_origin()
    if roundup:
        if roundup.phase==Round.GATHER:
            mark_to=spot
            holding_click=down
        elif down:table_tap()
        return
    if down:
        var best:=81.
        for j:int in range(11,-1,-1):
            if not table.heads[j].visible:continue
            var distance:=spot.distance_to(table.eye.unproject_position(table.seat(j)))
            if distance<best:
                best=distance
                carry=j
        if carry>=0:from_cart=carry>=6
    elif carry>=0:
        var into:=carry<6
        var middle:=table.eye.unproject_position(table.to_global(Vector3(.535,.66,0.) if into else Vector3(-.52,.59,0.)))
        var extent:=Vector2(.46,.51) if into else Vector2(.54,.45)
        if Rect2(middle-extent*size.y/1.88,extent*size.y/.94).has_point(spot):table_move(into)
        carry=-1

func table_tick(dt:float,move:Vector2)->void:
    if not table_ready:return
    if not roundup:
        table.stock(mini(6,whole_heads()),tub().heads,pointer-table_origin(),carry,dt)
        return
    if drive:
        var previous:=drive.count
        drive.tick(dt,move)
        if drive.home_gate() and not drive.paid:
            drive.book(state)
            yard_cue.emit("gate_creak_close")
            yard_cue.emit("handler_thatll_do")
        elif drive.count!=previous:yard_cue.emit("ewe_bleat_low")
        table.pose(dt)
        return
    var r:=roundup
    if r.phase==Round.GATHER and mark_to.is_finite() and move.is_zero_approx():
        var gap:=mark_to-table.screen(r.player)
        move=(gap*.045).limit_length()
    elif not move.is_zero_approx():mark_to=Vector2.INF
    elif r.phase==Round.STEADY and not pad_active:
        var x:=pointer.x-size.x*.5
        if absf(x)<545. and pointer.y>table_origin().y:move.x=clampf(x/195.,-1.,1.)
    var before:=r.phase
    r.tick(dt,move)
    table.pose(dt)
    if before!=Round.HOME and r.phase==Round.HOME:book_return()

# Walking through the gate happens on a frame. Finishing a heavy animal's
# third beat happens between frames. Book both transitions at their source.
func table_tap()->void:
    if roundup.phase==Round.HOME:return
    var old:=roundup.beats
    roundup.tap()
    if roundup.phase==Round.GATHER and roundup.dog:
        yard_cue.emit("handler_come_bye" if roundup.flank<0. else "handler_away_to_me")
    elif roundup.beats>old and roundup.phase!=Round.HOME:yard_cue.emit("handler_steady")
    if roundup.phase==Round.HOME:book_return()

func book_return()->void:
    yard_cue.emit("gate_creak_close")
    if roundup.dog:yard_cue.emit("handler_thatll_do")
    if not roundup.practice:
        var pens:=state.holding.fields
        var id:=pens.index(roundup.kind)
        if id>=0:pens.pens[id][Pasture.LOOSE]=0
        plan_message="Back in the pen. Check the boundary before the next round."
    else:plan_message="Practice complete. Your own animals are undisturbed."

func table_tag(p:Vector2,label:String,tone:Color=SNOW)->void:
    var width:=bold.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+36.
    panel(Rect2(p-Vector2(width*.5,21),Vector2(width,38)),NIGHT,15,tone)
    txt(p+Vector2(-width*.5,4),label,17,tone,bold,HORIZONTAL_ALIGNMENT_CENTER,width)

func table_view()->void:
    if drive:
        hill_view(table)
        return
    hits.clear()
    var mid:=size.x*.5
    var r:=roundup
    var close:=back_label() if pad_active else "Esc"
    var ok:=accept_label() if pad_active else "Space"
    var extra:=north_key() if pad_active else "P"
    table_tag(Vector2(size.x-106,57),close+"   ·   Back",BRASS)
    if not r:
        var c:=tub()
        var source:="Loan crate" if packing_practice else ("Barn" if barn_side else "Basket")
        for i:int in 2:
            var at:=table.eye.unproject_position(table.to_global(Vector3(.535 if i else -.52,.8,-.55)))
            table_tag(at,("Barrow   ·   %d / 6"%c.heads) if i else source+"   ·   "+str(whole_heads()),BRASS if bool(i)==from_cart else SNOW)
        var hint:="Drag a head across to load or unload"
        if pad_active:hint="D-pad   ←  →   Choose side       "+ok+"   Move one"
        if c.heads>4:hint+="   ·   Easy on the bends"
        if not whole_heads() and not c.heads and not packing_practice:
            hint="Cut a ripe cabbage or fetch one from the barn"
            table_tag(Vector2(size.x-311,57),extra+"   ·   Try a crate",MINT)
        if table_msg!="":hint=table_msg
        table_tag(Vector2(mid,size.y-55),hint,BRASS)
        return
    var feet:=table.screen(r.player)
    if r.phase==Round.HOME:return
    if r.phase==Round.GATHER:
        var goal:=Vector2(0,Round.GATE)
        var target:=r.animal+(r.animal-goal).normalized()*1.56
        var pos:=table.screen(target)
        draw_arc(pos,23,0.,TAU,48,NIGHT,4.,true)
        draw_arc(pos,23,0.,TAU,48,BRASS,2.,true)
        draw_arc(feet,22,0.,TAU,48,Color.WHITE,2.,true)
        var lead:="Left stick" if pad_active else "WASD or click"
        var hint:=lead+"   ·   Ease in behind"
        if r.dog:
            var crouch:=cap(JOY_BUTTON_DPAD_DOWN) if pad_active else "Q"
            hint+="      "+ok+"   ·   Switch flank      "+crouch+("   ·   Walk on" if r.down else "   ·   Lie down")
        table_tag(Vector2(mid,size.y-55),hint)
        var gate:=table.screen(goal)
        for side:float in [-1.,1.]:
            var post:=table.screen(goal+Vector2(side*.71,0))
            draw_line(post,post+Vector2(0,-19),BRASS,3.,true)
        var offset:=Vector2(0,4.*sin(r.time*4.))
        draw_polyline(PackedVector2Array([gate+offset+Vector2(-10,5),gate+offset-Vector2(0,6),gate+offset+Vector2(10,5)]),BRASS,3.,true)
        return
    table_tag(Vector2(size.x-311,57),extra+("   ·   Normal pace" if r.slow else "   ·   Slow pace"),MINT)
    var p:=table.screen(r.animal)
    var tint:=MINT if r.on_beat() else BRASS
    for radius:float in [57.,57.+(.74-r.cycle)*73.]:
        draw_circle(p,radius,Color("122b2690"),false,6.,true)
        draw_circle(p,radius,tint,false,2.6,true)
    var b:=Vector2(mid,size.y-112)
    draw_line(b-Vector2(177,0),b+Vector2(177,0),NIGHT,14.)
    draw_line(b+Vector2((r.sweet()-r.window())*177.,0),b+Vector2((r.sweet()+r.window())*177.,0),MINT,12.)
    draw_circle(b+Vector2(r.balance*177.,0),11.,INK,true,-1.,true)
    draw_circle(b+Vector2(r.balance*177.,0),8.,BRASS,true,-1.,true)
    for i:int in 3:draw_circle(b+Vector2((i-1)*18,-26),5.,BRASS if r.beats>i else INK,true,-1.,true)
    var lean:="Stick" if pad_active else "A / D or mouse"
    var hint:=lean+"   ·   Lean into green      "+ok+"   ·   Tap as the rings meet"
    table_tag(Vector2(mid,size.y-55),r.note if r.flash>0. else hint)
