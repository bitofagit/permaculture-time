extends "res://farm_session.gd"
## Resolve the same target at display time and at the instant of a click.
## Actions use the farm clock, never the render animation's contact frame.
var barrow_action:=""
var barrow_source:=-1
var barrow_aim:=Vector2.INF
var barrow_issue:=""

func sees_yard_point(p:Vector2,reach:float,width:float)->bool:
    var gap:=p-state.player
    var along:=gap.dot(cam.forward())
    if along<.14 or gap.length()>reach or absf(gap.cross(cam.forward()))>width:return false
    return grove.tool_clear(state.player,state.player+gap.normalized()*maxf(.06,gap.length()-.56),false)

## Find what a tool can reach. A target shown in a hint may have moved before the
## player presses the button, so check it again at the point of use.
func yard_target()->void:
    var h:=state.holding
    var cart:=h.barrow
    barrow_action=""
    barrow_source=-1
    barrow_aim=Vector2.INF
    barrow_issue=""
    hud.cart_prompt=""
    hud.cart_detail=""
    hud.cart_target=Vector2.INF
    if cam.kind!=Cam.Kind.WALK or not cam.on_field() or clock.testing or hud.menu!="":return
    if trimmer.cutting.tool or cabbage_lift.busy() or hud.bed_hand>=0:return
    if cart.carried:
        if destination()=="Mabel":
            barrow_action="offer_head"
            return
        barrow_action="set_head"
        if cam.feet.airborne or cam.climbing or V.river_depth(state.player)>=V.SWIM:
            barrow_issue="Find your footing first"
        elif cart.fallen.size()>=cart.MAX_DROPS:
            barrow_issue="Ground full   ·   Stow in basket"
        else:
            var gap:=hud.aim_point-state.player
            var reach:=clampf(gap.dot(cam.forward()),.65,1.54) if gap.is_finite() else 1.
            barrow_aim=state.player+cam.forward()*reach
            hud.cart_target=barrow_aim
            if not state.can_put_cabbage(barrow_aim) or not grove.tool_clear(state.player,barrow_aim,false) or cart.location.distance_to(barrow_aim)<.68:
                barrow_issue="Find a clear patch of ground"
        hud.cart_blocked=barrow_issue!=""
        hud.cart_prompt=barrow_issue if hud.cart_blocked else "Set cabbage down"
        return
    if not state.held and hud.packet<0:
        for i:int in cart.fallen.size():
            if sees_yard_point(cart.fallen[i],3.13 if cart.pushing else 2.1,.88):
                barrow_action="recover"
                barrow_source=i
                barrow_aim=cart.fallen[i]
                hud.cart_prompt="Recover cabbage" if cart.pushing else "Pick up cabbage"
                hud.cart_target=barrow_aim
                return
    if not cart.pushing:
        var focus:=hud.crop_focus
        var garden:=state.garden
        if not state.held and hud.context=="" and focus>0 and focus<garden.sites.size() and garden.kinds[focus]==Walk.Trade.crop(0) and garden.stage(focus)==5:
            barrow_action="pull_head"
            barrow_source=focus
            barrow_aim=garden.sites[focus]
            hud.cart_target=barrow_aim
            if not sees_yard_point(barrow_aim,2.1,.95) or cam.feet.airborne or cam.climbing:
                barrow_issue="Step closer to the cabbage"
            hud.cart_blocked=barrow_issue!=""
            hud.cart_prompt=barrow_issue if hud.cart_blocked else "Pull up winter cabbage"
            return
        if not state.held and hud.packet<0 and sees_yard_point(cart.location,2.9,.88):
            barrow_action="take"
            hud.cart_prompt="Take wheelbarrow & pitchfork"
            hud.cart_target=cart.location
        elif not state.held and hud.packet<0:
            for row:PackedInt64Array in h.fields.pens:
                if not row[h.P.LOOSE]:continue
                var k:=row[h.P.KIND]
                var gate:=h.bed_at(cart.FIRST_PEN+k,state.minute)
                if not sees_yard_point(gate,4.7,2.12):continue
                barrow_action="gather"
                barrow_source=k
                hud.cart_prompt="Round up   ·   "+h.P.NAMES[k]
                hud.cart_target=gate
                break
        return
    if not cart.raw and not cart.ripe and hud.crop_focus>=0:
        var j:=hud.crop_focus
        if state.garden.kinds[j]==Walk.Trade.crop(0) and state.garden.stage(j)==5:
            barrow_action="harvest"
            hud.cart_prompt="Cut cabbage and pack"
            hud.cart_target=state.garden.sites[j]
            return
    if cart.heads:
        barrow_action="pack"
        hud.cart_prompt="Unload at the barn" if absf(state.player.x-V.STORE.x)<3.35 and absf(state.player.y-30.1)<2.55 else "Repack cabbages"
        hud.cart_detail="Easy on the bends!" if cart.wobble>.54 or cart.heads>4 else "Take the heads to the barn"
        hud.cart_route=Vector2(V.STORE.x,29.7)
        hud.cart_label="Barn"
        return
    var aim:=cam.pick(get_viewport().get_visible_rect().size*.5,state)
    var f:=cam.forward()
    var bay:=h.BIN-state.player
    var side:=state.player.x+f.x*maxf(.1,bay.dot(f))-h.BIN.x
    if sees_yard_point(h.BIN,3.32,1.69):
        barrow_aim=h.BIN+Vector2(-.57,0.)
        hud.cart_detail="Left   ·   Mix     /     Right   ·   Load" if f.y<=0. else "Left   ·   Load     /     Right   ·   Mix"
        if cart.raw:
            barrow_action="tip"
            hud.cart_prompt="Tip bedding into the heap"
        elif side>0. or cart.ripe:
            barrow_aim.x+=1.14
            barrow_action="load"
            hud.cart_prompt="Fork compost into barrow"
            if cart.ripe>=cart.RIPE_MAX:barrow_issue="Full   ·   Take it to a bed"
            elif not state.compost_left():barrow_issue="No unreserved compost"
        else:
            barrow_action="mix"
            hud.cart_prompt="Mix the heap"
            if h.heap>=0:barrow_issue="Breaking down   ·   %d days left"%h.batch_days(state.minute)
            elif cart.waiting and not h.manure_pairs:barrow_issue="Bring one more forkful"
            elif h.green<1 or h.brown<1:barrow_issue="Bring fresh bedding"
        hud.cart_target=barrow_aim
    elif cart.ripe>0:
        barrow_action="spread"
        hud.cart_prompt="Spread a forkful"
        if not aim.is_finite() or aim.distance_to(state.player)>3.55 or (aim-state.player).dot(f)<.65:
            barrow_issue="Look down at a nearby bed"
        else:
            var i:=V.cell(aim)
            barrow_aim=V.position_of(i)
            hud.cart_target=barrow_aim
            if h.in_bin(barrow_aim) or not grove.tool_clear(state.player,barrow_aim,false):barrow_issue="Choose open ground"
            else:barrow_issue=state.spread_issue(i,true,true)
            if barrow_issue=="":
                var j:=state.garden.in_bed(i)
                var crop:=state.garden.card(j).title if j>=0 else "Bare soil"
                hud.cart_detail=crop+"   ·   "+state.garden.soil.reading(i)
    else:
        var nearest:=INF
        var next:=INF
        var target:=Vector2.INF
        var name:=""
        for source:int in cart.BEDS:
            var p:=h.bed_at(source,state.minute)
            if not p.is_finite():continue
            var gap:=p-state.player
            var dist:=gap.length()
            if cart.bedding[source] and dist<next:
                target=p
                name=h.bed_title(source)
                next=dist
            var score:=absf(gap.cross(f))*2.+dist
            if score<nearest and sees_yard_point(p,3.17,1.17):
                nearest=score
                barrow_source=source
                barrow_aim=p
        if barrow_source>=0 and cart.raw<cart.RAW_MAX:
            barrow_action="muck"
            hud.cart_target=barrow_aim
            hud.cart_prompt="Muck out   ·   "+h.bed_title(barrow_source)
            var units:=cart.bedding[barrow_source]
            hud.cart_detail="%d forkfuls at the gate"%units
            if not units:barrow_issue="Clean   ·   Check after the next round"
        if cart.raw==cart.RAW_MAX or (cart.raw and not target.is_finite()):
            hud.cart_route=h.BIN
            hud.cart_label="Compost bays"
        elif target.is_finite():
            hud.cart_route=target
            hud.cart_label=name
        elif not cart.raw:
            hud.cart_route=h.BIN
            hud.cart_label="Compost bays"
            if hud.cart_detail=="":hud.cart_detail="No bedding yet   ·   Check Livestock"
    if barrow_issue!="":hud.cart_prompt=barrow_issue
    if yard_rig.gesture!="":hud.cart_prompt=""
    hud.cart_blocked=barrow_issue!=""

## Handle the barrow before the ordinary tool action. A true result means this button
## press was used up. Letting it fall through could make the farmer dig as well.
func barrow_use()->bool:
    if cabbage_lift.busy():return true
    yard_target()
    var h:=state.holding
    var c:=h.barrow
    if barrow_action=="":return c.pushing and cam.kind==Cam.Kind.WALK
    if not clock.editable() or clock.testing or yard_rig.gesture!="":return true
    if barrow_issue!="":
        hud.toast(barrow_issue)
        return true
    if barrow_action=="offer_head":
        village_open("Mabel")
        return true
    if barrow_action=="pull_head":
        if not state.pull_cabbage(barrow_source):return true
        hud.crop_focus=-1
        hud.packet=-1
        hud.no_dig=false
        cabbage_lift.pull(barrow_aim,true,state.water.offset(barrow_aim))
        sound.play_take("cabbage_cut")
    elif barrow_action=="set_head":
        if not state.put_cabbage(barrow_aim):return true
        cabbage_lift.put(barrow_aim)
    elif barrow_action=="recover" and not c.pushing:
        if not state.lift_cabbage(barrow_source):return true
        cabbage_lift.pull(barrow_aim,false,state.water.offset(barrow_aim))
    elif barrow_action=="gather":
        round_up(barrow_source,false)
    elif barrow_action=="recover":
        var previous:=c.heads
        if c.recover(barrow_source,state.garden.basket,Walk.Trade.crop(0),Walk.Trade.need(0)):
            hud.toast("Cabbage rescued   ·   "+("Back in the barrow" if c.heads>previous else "Back in the basket"))
    elif barrow_action=="pack":pack_cabbages()
    elif barrow_action=="harvest":
        tend_by_hand()
        sound.play_take("cabbage_cut")
        pack_cabbages()
    elif barrow_action=="take":
        sound.play_take("barrow_handle_lift")
        c.pushing=true
        cam.free_pointer=false
        hud.find_cart=false
        hud.kit=false
        cam.pitch=clampf(cam.pitch,-.82,-.32)
        cam.align_cart(state)
        hud.toast("Aim at bedding or compost   ·   K to pack cabbages")
    else:
        yard_rig.start(barrow_action,barrow_aim,h,barrow_source)
        match barrow_action:
            "muck":sound.play_take("fork_stab_hay")
            "tip":sound.play_take("barrow_tip_dump")
            "mix":sound.play_take("fork_turn_compost")
            "load":sound.play_take("fork_stab_compost")
            "spread":sound.play_take("compost_shovel_in")
        match barrow_action:
            "muck":
                if h.muck_out(barrow_source,state.minute):
                    state.common.practise(Walk.Common.FARMER)
                    hud.toast("Bedding   %d / 2   ·   "%c.raw+("Take it to the compost bays" if c.raw==2 else "Room for one more"))
            "tip":hud.toast(h.tip_barrow(state.minute))
            "mix":hud.toast(h.mix(state.minute))
            "load":
                if state.fill_barrow():hud.toast("Loaded   %d / 3   ·   Point at soil or load again"%c.ripe)
            "spread":
                var i:=V.cell(barrow_aim)
                if state.spread_compost(i,true,true):
                    state.note(i,3)
                    hud.toast("Compost spread   ·   G then 3 to inspect the soil")
    dragging=""
    previous_tip=Vector2.INF
    changed=true
    return true

func pack_cabbages()->void:
    var cart:=state.holding.barrow
    if not cart.pushing or clock.testing or hud.menu!="" or cam.kind!=Cam.Kind.WALK:return
    if cart.ripe or cart.raw or yard_rig.gesture!="":
        hud.toast("Finish the fork work and empty the barrow first")
        return
    dragging=""
    state.pace=Vector2.ZERO
    hud.open_table()
    var t:=hud.table
    t.global_transform=yard_rig.truck.global_transform*Transform3D(Basis.IDENTITY,-t.TUB)
    for head:MeshInstance3D in yard_rig.greens:t.conceal(head)
    for glove:MeshInstance3D in yard_rig.gloves:t.conceal(glove)
    t.conceal(boots_view)
    t.conceal(farmer)
    t.conceal(marks)
    t.conceal(yard_rig.fork)

func round_up(k:int,practice:bool)->void:
    var h:=state.holding
    var i:=h.fields.index(k)
    if clock.testing or k==h.P.BEE or hud.sky_site:return
    if not practice and (i<0 or not h.fields.pens[i][h.P.LOOSE]):return
    dragging=""
    hud.open_table(hud.Round.new(k,practice,h.dog,h.worker>0))
    sound.play_take("gate_creak_open")
    const CALLS:Dictionary[int,String]={Walk.Holding.P.SHEEP:"ewe_bleat_low",Walk.Holding.P.CATTLE:"cow_low_close",Walk.Holding.P.GOAT:"goat_bleat_nasal",Walk.Holding.P.PEAFOWL:"peacock_call_close",Walk.Holding.P.DONKEY:"donkey_bray_close",Walk.Holding.P.PIG:"pig_grunt_close",Walk.Holding.P.HORSE:"horse_snort_rest",Walk.Holding.P.HEN:"hen_cluck_close",Walk.Holding.P.DUCK:"duck_quack_close",Walk.Holding.P.GOOSE:"goose_honk_close"}
    if CALLS.has(k):sound.play_take(CALLS[k])
    if hud.roundup.dog:sound.play_take("collie_isolated_bark_alert")
    var t:=hud.table
    t.conceal(farmer)
    t.conceal(boots_view)
    t.conceal(mate)
    t.conceal(marks)
    t.conceal(equipment)
    if not stock.animals.is_empty():t.conceal(stock.animals[0])
    if t.built and i<ranch.groups.size() and not ranch.groups[i].is_empty():
        var head:Node3D=ranch.groups[i][0]
        t.conceal(head)
        var local:=t.to_local(head.global_position)
        if not practice and local.z>t.game.GATE and local.z<2.:
            t.game.animal=Vector2(local.x,local.z)
        if k==h.P.SHEEP:
            for other:Node3D in ranch.groups[i]:t.conceal(other)
    for p:Vector2 in grove.trees:
        var q:=t.to_local(V.point(p))
        if absf(q.x)<6. and absf(q.z)<6.:t.conceal(grove.trees[p])

func finish_table()->void:
    if not hud.table:return
    if hud.roundup and hud.roundup.phase==hud.Round.HOME and not hud.roundup.practice:
        hud.toast("Safe inside   ·   Stronger fences reduce escapes")
    if hud.drive and hud.drive.home_gate():
        hud.yard_note=hud.drive.outcome
    hud.exit_table()
    changed=true
    dragging=""

func table_key(key:Key)->void:
    if hud.drive:
        drive_key(key)
        return
    if key==KEY_ESCAPE or (key==KEY_K and not hud.roundup):
        finish_table()
    elif key==KEY_C and hud.roundup:
        var r:=hud.roundup
        if r.dog and r.phase==r.GATHER:
            r.lie_down()
            sound.play_take("handler_lie_down" if r.down else "handler_walk_on")
            if r.down:sound.play_take("collie_crouch_shift")
    elif key==KEY_P:hud.table_try()
    elif key in [KEY_SPACE,KEY_ENTER,KEY_E]:
        if hud.roundup:
            if hud.roundup.phase==hud.Round.HOME:finish_table()
            else:hud.table_tap()
        elif hud.carry<0:
            if hud.table_move(not hud.from_cart):changed=true
    elif key in [KEY_LEFT,KEY_RIGHT] and not hud.roundup:hud.from_cart=key==KEY_RIGHT

func saw_begin(vertical:bool)->void:
    var c:=trimmer.cutting
    if c.tool!=c.SAW or cam.kind!=Cam.Kind.WALK or hud.menu!="" or clock.confirm:return
    if c.progress>0.:sound.timber("cancel")
    c.reset()
    c.vertical=vertical
    dragging="trim"
    trimmer.timber.sync(state,c,0.)
    trim_frame(0.)

func trim_frame(dt:float)->void:
    var c:=trimmer.cutting
    if not c.tool:return
    if cam.kind!=Cam.Kind.WALK or clock.testing or not cam.on_field() or not clock.editable() or hud.menu!="" or clock.confirm:
        if c.tool==c.SAW and c.progress>0.:sound.timber("cancel")
        if dragging=="trim":dragging=""
        c.reset()
        return
    var targets:=c.select(state,cam.forward())
    for i:int in range(targets.size()-1,-1,-1):
        var id:=targets[i]
        var p:=c.sites[-id-1] if id<0 else state.garden.sites[id]
        if not grove.tool_clear(state.player,p,false):targets.remove_at(i)
    if targets.is_empty():c.target=Vector2.INF
    if c.tool==c.SAW and c.progress>0. and (dragging!="trim" or c.contact!=c.target or c.last_limb!=c.limb):
        sound.timber("cancel")
    if dragging!="trim":
        c.progress=0.
        return
    if c.tool==c.SAW and not targets.is_empty() and dt>0.:
        var elapsed:=(.78 if c.vertical else c.TIMES[c.SAW])*c.progress if c.contact==c.target and c.last_limb==c.limb else 0.
        if elapsed==0.:sound.timber("chainsaw_limb" if c.vertical else "chainsaw_cut_wood")
        if elapsed<.42 and elapsed+dt>=.42:sound.timber("tree_strain")
    var result:=c.work(state,targets,dt)
    if result!="":
        trimmer.scatter(c.strike,targets,cam.yaw)
        const CUTS:Array[String]=["","scythe_swing","strimmer_cut_grass","hedge_trimmer_cut","chainsaw_cut_wood","axe_chop_log","shears_cut","secateurs_snip","wheat_cut_hand"]
        if c.wood:
            var arm:=c.limb if c.tool==c.SAW and c.vertical else -1
            trimmer.hit=trimmer.timber.drop(c.strike,arm,cam.forward())
            if c.tool==c.SAW:dragging=""
        if c.tool!=c.SAW:sound.play_take(CUTS[c.tool])
        hud.toast(result)
        changed=true

func visit_high_fields()->void:
    if clock.testing or clock.confirm or hud.table:return
    dragging=""
    hud.open_table(hud.Drive.new(state))

func drive_key(key:Key,pressed:bool=true)->void:
    var r:=hud.drive
    if not r:return
    if not pressed:
        if key in [KEY_SPACE,KEY_E,KEY_ENTER]:r.help=false
        return
    if key==KEY_ESCAPE:
        finish_table()
        return
    var accept:=key in [KEY_SPACE,KEY_E,KEY_ENTER]
    if r.stage==r.Stage.CHOOSE:
        if key in [KEY_LEFT,KEY_A]:r.choose(r.choice-1)
        elif key in [KEY_RIGHT,KEY_D]:r.choose(r.choice+1)
        elif key in [KEY_1,KEY_2,KEY_3]:r.choose(key-KEY_1)
        elif key==KEY_P:hud.drive_peek=not hud.drive_peek
        elif key==KEY_C and not r.rehearsal:r.voluntary=not r.voluntary
        elif accept:
            r.start()
            hud.hits.clear()
            sound.play_take("gate_creak_open")
            sound.play_take("collie_isolated_bark_alert")
    elif r.home_gate():
        if key==KEY_P:
            finish_table()
            visit_high_fields()
        elif accept:finish_table()
    elif key==KEY_C:
        r.quiet()
        sound.play_take("handler_lie_down" if r.down else "handler_walk_on")
        if r.down:sound.play_take("collie_crouch_shift")
    elif accept:
        r.help=true
        r.aim=Vector2.INF
        sound.play_take("handler_walk_on")

func drive_click(p:Vector2,pressed:bool)->void:
    var r:=hud.drive
    hud.pointer=p
    if not pressed:
        hud.holding_click=false
        r.help=false
        return
    var id:=hud.clicked(p)
    if id.begins_with("ley_"):
        r.choose(id.trim_prefix("ley_").to_int())
        return
    match id:
        "leave":drive_key(KEY_ESCAPE)
        "prev":drive_key(KEY_LEFT)
        "next":drive_key(KEY_RIGHT)
        "week","again":drive_key(KEY_P)
        "down","mode":drive_key(KEY_C)
        "assist","go":drive_key(KEY_SPACE)
        _:
            var q:=hud.table.on_grass(p)
            if r.stage==r.Stage.CHOOSE:
                for i:int in 3:
                    if absf(q.x-r.FIELD_X[i])<3.84 and q.y<=r.FENCE+.25:r.choose(i)
            elif r.stage==r.Stage.DRIVE:
                r.aim=q
                hud.holding_click=true
