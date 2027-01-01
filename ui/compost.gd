extends "res://ui/pastures.gd"
## A single ledger for the heap, a lens sample and a painted plot.
## No UI timers advance the batch. The farm clock owns every transition.
var compost_message:=""
var hand_cell:=-1
var watch_cell:=-1

func free_compost()->String:
    return str(state.compost_left()) if state.mode==W.Mode.FARM else "∞"

func bin_emblem(p:Vector2,step:int)->void:
    var leaf:=Color("b4ce87")
    var straw:=Color("efbf75")
    var clay:=Color("ce8961")
    draw_circle(p,39.,DEEP,true,-1,true)
    draw_arc(p,39.,0.,TAU,64,GILT,1.4,true)
    match step:
        0:
            for j:int in 3:
                var v:=p+Vector2((j-1)*11,18)
                var d:=Vector2(5*j-5,-17)
                draw_line(v,v+2.*d,straw,2.,true)
                for k:int in 3:
                    var base:=v+d*(.58+.44*k)
                    for sign_x:int in [-1,1]:
                        draw_line(base,base+Vector2(5*sign_x,-7.),straw,3.,true)
            draw_line(p+Vector2(-19,6),p+Vector2(19,6),clay,4.,true)
        1:
            draw_circle(p+Vector2(0,5),17.,clay,true,-1,true)
            for j:int in 3:
                var a:=p+Vector2(-22.,j*8-2.)
                draw_line(a,a+Vector2(44,0),straw,5.,true)
            for j:int in [-1,1]:
                var a:=p+Vector2(17*j,20)
                draw_line(a,a+Vector2(0,-30),GILT,4.,true)
                draw_arc(p+Vector2(8*j,-20),5.,-.8,2.,10,PALE,1.6,true)
        2:
            draw_line(p+Vector2(0,12),p+Vector2(0,-4),leaf,3.,true)
            for j:int in [-1,1]:
                var a:=p+Vector2(0,-2)
                draw_colored_polygon(PackedVector2Array([a,a+Vector2(5*j,-12),a+Vector2(21*j,-15),a+Vector2(14*j,-2)]),leaf)
            for j:int in 3:
                draw_circle(p+Vector2((j-1)*13,15+absi(j-1)*2),7.,clay,true,-1,true)

func compost_view()->void:
    var h:=state.holding
    var active:=h.heap>=0
    var left:=h.batch_days(state.minute)
    var o:=sheet("From pen to plot","FARM LEDGER     /     COMPOST     /     "+("TIMEY-WIMEY" if clock.testing else "THE PRESENT"),"Close")
    if not clock.testing:
        if h.barrow.pushing:
            txt(o+Vector2(536,104),cart_load(),19,MINT,bold)
        else:
            button("find_cart",Rect2(o+Vector2(536,67),Vector2(265,45)),"Stop tracking" if find_cart else "Find wheelbarrow",false,false,18)
    var ready:=h.manure_ready
    var reserved:=state.compost_left(false)-state.compost_left()
    var source:="Manure & straw" if h.manure_pairs>0 else "Greens & browns"
    var kind:="Manure & straw" if h.manure_batch else "Garden cuttings"
    var labels:Array[String]=["01    Animal pens","02    Compost heap","03    Ready to spread"]
    var totals:Array[String]=["%d bedding"%h.litter,("%d days left"%left if active else "Heap empty"),free_compost()+" free"]
    var caption:Array[String]=["%d manure pairs bagged"%h.manure_pairs,kind if active else "Next mix  ·  "+source,"%d manure portions in store"%ready]
    var story:Array[String]=[
        "Collect two units of used bedding for one pair of manure and straw.",
        "A batch gives three portions. A winter start takes 155 days, otherwise 90.",
        "One portion covers 1 m². Paint bare soil or feed a growing plant, then press Play."]
    if not clock.testing:
        story[0]="Use the pitchfork at a pen gate, or collect two bedding units here."
    for j:int in 3:
        var b:=o+Vector2(42+j*330,171)
        panel(Rect2(b,Vector2(312,337)),TILE,14,EDGE)
        bin_emblem(b+Vector2(156,56),j)
        centre(b+Vector2(156,123),labels[j],18,BRASS,bold)
        centre(b+Vector2(156,162),totals[j],29,SNOW,display)
        centre(b+Vector2(156,189),caption[j],16,MINT,ui)
        var start:=b+Vector2(20,204)
        draw_line(start,start+Vector2(272,0),EDGE,3.)
        var portion:=0.
        if j==0:portion=minf(1.,h.litter*.5)
        elif j==1 and active:portion=1.-(h.heap-state.minute)/(1440.*maxi(1,maxi(h.batch_length,left)))
        elif j==2:portion=minf(1.,state.compost_left()/3.)
        if portion>0.:draw_line(start,start+Vector2(272*portion,0),BRASS,3.)
        note(b+Vector2(20,229),story[j],274,PALE,16)
        var locked:=h.litter<2
        if j==1:locked=active or h.green<1 or h.brown<1
        if j==2:locked=state.compost_left()<=0
        var action_id:String=["gather_litter","mix_heap","spread"][j]
        var label:String=["Collect bedding","Mix batch","Paint a trial bed" if clock.testing else "Spread in Ponder"][j]
        button(action_id,Rect2(b+Vector2(20,278),Vector2(272,43)),label,not locked,locked,18)
    txt(o+Vector2(44,544),"%d greens    ·    %d browns    ·    %d reserved    ·    Manure used first"%[h.green,h.brown,reserved],17,BRASS,bold)
    txt(o+Vector2(44,575),"Bed indices    +2 N    +6 P    +8 K    ·    Up to 8 more N slowly released",17,PALE)
    if clock.testing:
        button("heap_time",Rect2(o+Vector2(725,529),Vector2(288,48)),"Forecast to ready" if active else "Forecast one day",false,false,17)
    elif hand_cell>=0:
        button("dress_here",Rect2(o+Vector2(725,529),Vector2(288,48)),"Spread under goggles",true,false,17)
    else:
        txt(o+Vector2(744,558),"G   /   3    Inspect nutrients",17,MINT,bold)
    draw_line(o+Vector2(43,600),o+Vector2(1012,600),EDGE,1.)
    var hint:="Pens add bedding at the morning round. With a helper, set up collection and mixing under Rota."
    if h.hens<0 and h.pigs<0 and not h.ducks and h.fields.pens.is_empty():hint="Build a chicken tractor or pigsty under Livestock to start collecting manure. Garden cuttings work too."
    if active:hint="The batch stays in the heap until ready. Close this page and press T, then F9 to forecast."
    if clock.testing:hint="Roll back to the pin to recover your original supplies and soil. Changes here belong to this trial."
    note(o+Vector2(44,633),compost_message if compost_message!="" else hint,966,MINT,17)

func compost_ring(cell:int,tone:Color)->void:
    var place:=V.position_of(cell)
    var pts:=PackedVector2Array()
    for n:int in 33:
        var p:=place+.54*Vector2.from_angle(TAU*n/32.)
        var point:=V.point(p,state.water.offset(p)+.09)
        if cam.is_position_behind(point):return
        pts.append(cam.unproject_position(point))
    draw_polyline(pts,NIGHT,5.,true)
    draw_polyline(pts,tone,2.4,true)

func bed_watch()->void:
    if cam.kind==Camera.Kind.LENS and cam.optic==Camera.Optic.NITROGEN and cam.sample_hit and V.Reach.plot(cam.aim):
        var i:=nutrient_cell()
        var recent:=state.garden.soil.dressings.has(i)
        if recent or state.garden.in_bed(i)>=0:
            bed_card(i,Vector2(62,454),true)
        button("farm_compost",Rect2(62,672 if recent or state.garden.in_bed(i)>=0 else 454,330,42),"Compost   ·   "+free_compost()+" free",false,false,18)
        return
    if cam.kind!=Camera.Kind.PLAN or cam.view<.98 or plain or layer!=2 or growing:return
    var working:=brush==G.SPREAD
    if brush and not working:return
    var hover:=V.cell(aim_point) if site_valid else -1
    var sample:=hover
    # Preserve the treated bed as the mouse travels to the forecast bar.
    # The planning ring remains free to paint a different square.
    if watch_cell>=0 and (working or clock.testing):sample=watch_cell
    if working and hover>=0 and hover!=sample:
        compost_ring(hover,MINT if state.spread_issue(hover)=="" else Color("ea9a79"))
    if sample<0:return
    var fed:=state.garden.soil.dressings.has(sample)
    if not working and not fed and not clock.testing:return
    if not working and not fed and state.garden.in_bed(sample)<0 and watch_cell!=sample:return
    if not state.known_plot(sample,G.SPREAD):
        if working and hover>=0:
            compost_ring(hover,Color("ea9a79"))
            panel(Rect2(284,152,330,52),DEEP,14,GILT)
            txt(Vector2(302,185),"Scan with goggles before planning",16,BRASS,bold)
        return
    var issue:=state.spread_issue(sample) if working else ""
    if not fed and not state.reserved(sample) and issue!="":
        compost_ring(sample,Color("ea9a79"))
        panel(Rect2(284,152,330,52),DEEP,14,GILT)
        txt(Vector2(302,185),issue,16,BRASS,bold)
        return
    compost_ring(sample,BRASS if fed or state.reserved(sample) else MINT)
    bed_card(sample,Vector2(284,152),false)

func bed_card(i:int,o:Vector2,lens:bool)->void:
    var g:=state.garden
    var soil:=g.soil
    var now:=soil.at(i)
    var before:=now
    var recent:=soil.dressings.has(i)
    var crop:=g.in_bed(i)
    var label:="No compost recorded"
    var date:="TRIAL" if clock.testing else "BED"
    var was:=-1
    if recent:
        var logbook:=soil.dressings[i]
        before=Vector3i(logbook[soil.OLD_N],logbook[soil.OLD_P],logbook[soil.OLD_K])
        var elapsed:=floori((state.minute-logbook[soil.STAMP])/1440.)
        date="< 1 DAY" if elapsed==0 else "%d D AGO"%elapsed
        label="Manure compost" if logbook[soil.MANURE] else "Garden compost"
        if crop>=0 and g.kinds[crop]==logbook[soil.CROP] and g.planted_at[crop]==logbook[soil.PLANTED]:
            was=logbook[soil.PROGRESS]
    if state.orders.has(G.SPREAD*V.COUNT+i):label="Spread queued"
    var height:=207 if lens else 293
    panel(Rect2(o,Vector2(330,height)),DEEP,14,GILT)
    txt(o+Vector2(17,30),label,18,BRASS,bold)
    txt(o+Vector2(202,29),date,14,PALE,caps,HORIZONTAL_ALIGNMENT_RIGHT,109)
    var x:=o+Vector2(17,54)
    draw_line(x-Vector2(0,11),x+Vector2(295,-11),EDGE,1.)
    txt(x+Vector2(0,9),"BEFORE SPREADING    →    NOW" if recent else "AVAILABLE    /    100",13,DIM,caps)
    for n:int in 3:
        var at:=x+Vector2(n*99,34)
        var tone:Color=[MINT,BRASS,Color("f59e7d")][n]
        var pair:="%d→%d"%[before[n],now[n]] if recent else str(now[n])
        txt(at,str(soil.ELEMENTS[n])+" "+pair,16,tone,bold)
        draw_line(at+Vector2(0,10),at+Vector2(86,10),EDGE,4.)
        if now[n]>0:draw_line(at+Vector2(0,10),at+Vector2(.86*now[n],10),tone,4.)
        if recent:
            var tick:=at+Vector2(.86*before[n],10)
            draw_line(tick-Vector2(0,5),tick+Vector2(0,5),SNOW,2.)
    var row:=o+Vector2(17,127)
    if not lens:
        txt(row,"%d N in slow reserve"%(soil.residue[i] if soil.residue.has(i) else 0),17,MINT,bold)
        var info:=soil.limit_note(i,g.card(crop).id) if crop>=0 else "No crop here"
        txt(row+Vector2(0,25),info,16,PALE)
        row.y+=54
    if crop>=0:
        var pc:=g.progress(crop)
        var title:=g.card(crop).title
        var value:="%d → %d%%"%[was,pc] if was>=0 else "%d%%"%pc
        txt(row,title,17,SNOW,bold,HORIZONTAL_ALIGNMENT_LEFT,184)
        txt(row+Vector2(184,0),value,17,MINT,bold,HORIZONTAL_ALIGNMENT_RIGHT,110)
        var base:=row+Vector2(0,14)
        draw_line(base,base+Vector2(295,0),EDGE,6.)
        if pc:draw_line(base,base+Vector2(2.95*pc,0),MINT,6.)
        if was>=0:draw_line(base+Vector2(2.95*was,-6),base+Vector2(2.95*was,6),BRASS,2.)
        var phase:=g.card(crop).labels[g.stage(crop)]
        if was>=0 and g.stage(crop)<5:
            var id:=g.card(crop).id
            var past_loss:=soil.penalty(before,id)
            var loss:=soil.penalty(now,id)
            phase+="    ·    Growth penalty %d → %d%%"%[past_loss,loss]
        txt(row+Vector2(0,40),phase,15,BRASS,bold)
        txt(row+Vector2(0,64),g.status(crop,state.water,state.minute),17,PALE)
    else:
        txt(row,"Bare bed",18,SNOW,bold)
        note(row+Vector2(0,26),"Warm, moist mornings release nitrogen. Crops draw nutrients as they grow.",292,PALE,16)
    if not lens:
        var hint:="Slow N needs warmth and moisture"
        if state.orders.has(G.SPREAD*V.COUNT+i):hint="Play to spread   ·   Undo to release"
        elif not recent and brush==G.SPREAD:hint="One dose   +2 N    +6 P    +8 K"
        elif clock.estimated():hint="Forecast   ·   approximate growth"
        txt(o+Vector2(17,274),hint,15,BRASS,bold)

# All direction prompts are derived from the same farm points as the
# scoop hit tests. Both input families retain their remapped Use binding.
var find_cart:=false
var cart_prompt:=""
var cart_detail:=""
var cart_blocked:=false
var cart_route:=Vector2.INF
var cart_label:=""
var cart_target:=Vector2.INF

func cart_load()->String:
    var c:=state.holding.barrow
    if c.heads:return "Cabbages   %d / 6"%c.heads
    if c.raw:return "Bedding   %d / 2"%c.raw
    if c.ripe:return "Compost   %d / 3"%c.ripe
    return "Empty wheelbarrow"

func yard_panel()->void:
    var h:=state.holding
    var c:=h.barrow
    var testing_heap:=clock.testing and cam.focus.distance_to(h.BIN)<2.9 and plain
    var walking:=cam.kind==Camera.Kind.WALK and cam.view<.06
    if not testing_heap and not walking:return
    var nearby:=state.player.distance_to(h.BIN)<4.3 and not V.shed(state.player) and not V.at_rack(state.player)
    var use:=use_label() if pad_active else bindings.key_name(bindings.primary(Bindings.KEYBOARD,KEY_E))
    if testing_heap or nearby:
        var at:=Vector2(35,151)
        var stage:=h.heap_progress(state.minute)
        var mix:="Manure & straw" if h.manure_batch else "Garden cuttings"
        var what:="Left bay empty" if h.heap<0 else mix
        var detail:="Bring two forkfuls"
        if h.heap>=0:
            var phase:String=["Fresh","Warming","Settling","Crumbling","Finishing"][mini(4,floori(5.*stage))]
            detail="%s   ·   %d days left"%[phase,h.batch_days(state.minute)]
        elif h.manure_pairs or c.waiting:
            what="Fresh bedding"
            detail="%d batches waiting"%h.manure_pairs if h.manure_pairs>1 else ("Ready to mix" if h.manure_pairs else "One more forkful needed")
        panel(Rect2(at,Vector2(311,174)),DEEP,13,GILT)
        var flipped:=cam.forward().y>0.
        txt(at+Vector2(16,27),"COMPOST    /    "+("RIGHT BAY" if flipped else "LEFT BAY"),14,BRASS,caps)
        txt(at+Vector2(16,57),what,21,SNOW,bold)
        draw_line(at+Vector2(17,74),at+Vector2(293,74),EDGE,6.)
        if stage>0.:draw_line(at+Vector2(17,74),at+Vector2(17+276*stage,74),MINT,6.)
        txt(at+Vector2(16,102),detail,17,PALE)
        draw_line(at+Vector2(16,118),at+Vector2(293,118),EDGE,1.)
        txt(at+Vector2(16,147),("Left bay" if flipped else "Right bay")+"   ·   "+free_compost()+" ready to load",18,BRASS,bold)
    if not walking:return
    if c.pushing and c.heads:
        var origin:=Vector2(size.x*.5-104,size.y-213)
        draw_line(origin,origin+Vector2(208,0),NIGHT,11.)
        if c.wobble>0.:
            draw_line(origin,origin+Vector2(c.wobble*208,0),BRASS if c.wobble<.68 else Color("ff7755"),7.)
    if not c.fallen.is_empty():
        var lost:=c.fallen[0]
        for head:Vector2 in c.fallen:
            if head.distance_to(state.player)<lost.distance_to(state.player):lost=head
        if not find_cart:
            cart_route=lost
            cart_label="Loose cabbage"
    var to:=c.location if find_cart and not c.pushing else cart_route
    if to.is_finite() and (find_cart or c.pushing or not c.fallen.is_empty()):
        var gap:=to-state.player
        var label:="Wheelbarrow" if not c.pushing and find_cart else cart_label
        var turn:=Vector2(cam.right().dot(gap),-cam.forward().dot(gap)).normalized()
        var at:=Vector2(size.x*.5,158.)
        panel(Rect2(at-Vector2(147,16),Vector2(294,43)),NIGHT,18,GILT)
        var pivot:=at+Vector2(-121,5)
        draw_circle(pivot,15.,TILE,true,-1,true)
        var tip:=pivot+turn*11.
        var fletch:=pivot-turn*7.
        draw_colored_polygon(PackedVector2Array([tip,fletch+turn.orthogonal()*6.,pivot-turn*2.,fletch-turn.orthogonal()*6.]),BRASS)
        centre(at+Vector2(15,12),"%s    %.1f m"%[label,gap.length()],17,SNOW)
        if gap.length()>2.9:
            var mark:=V.point(to,1.46)
            if not cam.is_position_behind(mark):
                var pos:=cam.unproject_position(mark)
                if pos.y>197. and pos.y<size.y-194.:
                    draw_circle(pos,10.,NIGHT,true,-1,true)
                    draw_circle(pos,8.,BRASS,false,2.4,true)
    if cart_target.is_finite() and c.pushing and c.ripe and not nearby:
        compost_ring(V.cell(cart_target),Color("ef906b") if cart_blocked else BRASS)
    elif cart_target.is_finite():
        var y:=.28 if not nearby else .96
        var q:=V.point(cart_target,y)
        if not cam.is_position_behind(q):
            var point:=cam.unproject_position(q)
            draw_circle(point,12.,NIGHT,false,5.,true)
            draw_circle(point,12.,BRASS,false,2.,true)
    if cart_prompt!="":
        var text:="" if cart_blocked else use+"   ·   "
        text+=cart_prompt
        var width:=bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+54
        # Leave the lower middle free for the cabbage held at eye level.
        var cx:=size.x*.27 if c.carried and cam.first else size.x*.5
        panel(Rect2(cx-width*.5,size.y-193,width,48),NIGHT,17,GILT)
        centre(Vector2(cx,size.y-162),text,19,BRASS if cart_blocked else MINT,bold)
