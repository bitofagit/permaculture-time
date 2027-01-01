extends "res://ui/estate.gd"
## A projected field glass and a cutaway on the same patch. The illustration
## follows the resident index. A real spade sample is much more weather-
## sensitive. Neither drawing nor sweeping the map takes samples.
var show_life:=false
const SoilGrid:=W.Outer
const FAINT_SOIL:=Color("46615a")
const WIGGLES:Array[Vector2]=[Vector2(79,39),Vector2(227,62),Vector2(144,75),Vector2(267,30),Vector2(39,77),Vector2(173,32),Vector2(104,56)]
const STROKES:Array[float]=[.18,-.27,-.13,.19,-.16,-.02,-.24]

## Draw a simple picture of underground conditions from the supplied scores. The fixed
## seed keeps the specks of soil still between redraws. For actual exposed spadefuls
## see render_3d/spadeful.gd.
func worm_glass(o:Vector2,stock:int,food:int,pores:int,roots:int,wet:int)->void:
    var shade:=Color("855338").lerp(Color("402c25"),minf(1.,food*.007+wet*.003))
    draw_rect(Rect2(o,Vector2(304,96)),shade)
    draw_rect(Rect2(o+Vector2(0,60),Vector2(304,36)),Color("29191938"))
    var rng:=RandomNumberGenerator.new()
    rng.seed=512
    for j:int in 124:
        var q:=o+Vector2(rng.randf_range(4.,300.),rng.randf_range(6.,92.))
        draw_circle(q,rng.randf_range(.7,2.8),Color("f6bc782c") if j%3 else Color("2517105c"))
    for j:int in 8:
        var a:=o+Vector2(19.+j*37.,3.)
        var branch:=PackedVector2Array([a])
        for n:int in 8:
            var b:=a+Vector2(sin(n*1.4+j*2.7)*5.3,9.)
            branch.append(b)
            if n*11+posmod(j*7,15)<roots:
                draw_line(a,b,Color("e8c18bbb"),1.55,true)
                draw_line(b,b+Vector2(8.-j%2*16.,6.),Color("e8c18b99"),1.,true)
            a=b
        if j*11+5<pores:
            var tunnel:=Transform2D(0.,Vector2(13,0))*branch
            draw_polyline(tunnel,Color("2f19199e"),3.4,true)
        var tip:=branch[0]
        if j*9<roots:
            draw_line(tip,tip+Vector2(-6,-6),MINT,2.,true)
            draw_line(tip,tip+Vector2(5,-8),Color("9cb96d"),3.,true)
    draw_rect(Rect2(o,Vector2(304,96)),BRONZE,false,1.5)
    # The engraved bodies undulate on the display clock. The number,
    # channel depth and root length use only the simulated moment.
    var t:=float(Time.get_ticks_msec()%120000)*.001
    for j:int in WIGGLES.size():
        if stock<10+j*13:break
        var bend:=PackedVector2Array()
        var phase:=t*(1.3+.09*j)+2.5*j
        for n:int in 23:
            var u:=n/22.
            var along:=(u-.5)*(48.+6.*cos(phase))
            var wave:=sin(u*TAU+phase)*4.+cos(phase*.7-u*3.)*3.
            bend.append(o+WIGGLES[j]+Vector2(along,wave).rotated(STROKES[j]))
        draw_polyline(bend,Color("331d19"),6.8,true)
        draw_polyline(bend,Color("db907b"),4.7,true)
        draw_polyline(bend.slice(14,18),Color("f2b891"),6.,true)
        draw_polyline(Transform2D(0.,Vector2(0,-1))*bend,Color("ffdba2ad"),1.,true)

func soil_compass(i:int,home:bool)->void:
    if cam.view<.96 or cam.angle<.25:return
    var focus:=V.position_of(i) if home else SoilGrid.centre(i)
    var step:=1. if home else 4.
    var half:=step*.45
    var radius:=clampi(ceili(cam.altitude*.51/step),1,7)
    var room:=Rect2(381,165,size.x-677,size.y-450)
    # Limit the field of dots to nearby visible samples, independent of
    # the area of the farm. Colour and size both encode worm abundance.
    for z:int in range(-radius,radius+1):
        for x:int in range(-radius,radius+1):
            var spot:=focus+Vector2(x,z)*step
            if home!=V.Reach.plot(spot):continue
            var at:=V.cell(spot) if home else state.outer.at(spot)
            if at<0 or (home and not state.water.life.permeable[at]):continue
            var pt:=V.point(spot,.13+state.water.offset(spot))
            if cam.is_position_behind(pt):continue
            var pos:=cam.unproject_position(pt)
            if not room.has_point(pos):continue
            if x or z:
                var n:=state.water.life.stock[at] if home else state.outer.stock[at]
                var tint:=Color("df975c").lerp(MINT,minf(1.,n*.016))
                draw_circle(pos,4.+n*.052,INK,true,-1.,true)
                draw_circle(pos,2.5+n*.052,tint,true,-1.,true)
                continue
            var rim:=PackedVector2Array()
            for d:Vector2 in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1),Vector2(-1,-1)]:
                var q:=spot+d*half
                rim.append(cam.unproject_position(V.point(q,.14+state.water.offset(q))))
            draw_polyline(rim,INK,5.,true)
            draw_polyline(rim,BRASS,2.,true)
            draw_circle(pos,9.,INK,true,-1.,true)
            draw_circle(pos,6.,BRASS,false,2.,true)
            draw_circle(pos,2.,SNOW,true,-1.,true)
            var now:=state.water.life.stock[i] if home else state.outer.stock[i]
            var pin:=clock.pin_garden[i] if home else clock.pin_outer[i]
            if now-pin>=3:
                var tag:=pos-Vector2(0,clampf(2000./cam.altitude,28.,102.))
                panel(Rect2(tag-Vector2(69,16),Vector2(138,32)),NIGHT,14,MINT)
                centre(tag+Vector2(0,6),"+%d worm life"%(now-pin),16,MINT)

func soil_window()->void:
    if not clock.testing or not cam.overhead() or not plain or readout:return
    var o:=Vector2(24,145)
    var home:=V.Reach.plot(cam.focus)
    var field:=state.outer
    var i:=V.cell(cam.focus) if home else field.at(cam.focus)
    var bed:=state.water.life
    var ok:=i>=0 and (not home or bed.permeable[i]!=0)
    var large:=ok and show_life and brush==0
    plate(Rect2(o,Vector2(338,450 if large else 62)),15)
    button("soil_hide" if large else "soil_here",Rect2(o+Vector2(10,11),Vector2(101,40)),"Hide soil" if large else "Soil life",large,false,16)
    button("soil_big",Rect2(o+Vector2(117,11),Vector2(106,40)),"Big Field",false,false,16)
    button("soil_wheat",Rect2(o+Vector2(229,11),Vector2(99,40)),"Wheat",false,false,16)
    if not large:return
    soil_compass(i,home)
    var stock:=bed.stock[i] if home else field.stock[i]
    var food:=bed.food[i] if home else field.food[i]
    var slots:=bed.pores[i] if home else field.pores[i]
    var roots:=roundi(state.water.patch.roots[i]*100.) if home else field.roots[i]
    var packed:=state.water.earth.compact(i) if home else field.packing[i]
    var wet:=mini(100,roundi(state.water.absorbed[i]/240.)) if home else field.wetness(i,state.water.earth.rain)
    var old:=clock.pin_garden[i] if home else clock.pin_outer[i]
    var difference:=stock-old
    var label:="Kitchen garden" if home else field.title(i)
    var col:=MINT if difference>=0 else Color("ffad88")
    txt(o+Vector2(17,86),label,25,SNOW,display)
    txt(o+Vector2(263,84),"1 m²" if home else "16 m²",16,BRASS,bold)
    worm_glass(o+Vector2(17,105),stock,food,slots,roots,wet)
    txt(o+Vector2(17,232),"Worm life   %d / 100"%stock,19,SNOW,bold)
    txt(o+Vector2(178,232),"%+d from pin"%difference,17,col,bold,HORIZONTAL_ALIGNMENT_RIGHT,143)
    draw_line(o+Vector2(18,248),o+Vector2(320,248),FAINT_SOIL,7.)
    if stock>0:draw_line(o+Vector2(18,248),o+Vector2(18+3.02*stock,248),col,7.)
    var tick:=o+Vector2(18+3.02*old,248)
    draw_line(tick-Vector2(0,8),tick+Vector2(0,8),BRASS,2.)
    txt(o+Vector2(17,281),"Food %d    ·    Roots %d    ·    Burrows %d"%[food,roots,slots],17,PALE)
    txt(o+Vector2(17,308),"Moisture %d    ·    Packing %d"%[wet,packed],17,PALE)
    var status:="Leave some cover for the worms"
    if home:status="Try compost in the garden planner"
    elif field.terrain[i]==SoilGrid.GRAIN:
        var k:=field.wheat[i]
        if state.ings.tilled[k]:status="Rotavated   ·   Drill cover by tractor"
        else:status=["Wheat   ·   Cut, then drill cover","Stubble   ·   Drill cover by tractor","Cover drilled   ·   Watch the roots"][state.ings.swaths[k]]
    elif field.terrain[i]<4 and state.story.start[field.terrain[i]]>=0:
        status="Restoration   ·   %d%% established"%roundi(state.story.progress(field.terrain[i],state.day())*100.)
    elif field.terrain[i]==SoilGrid.LANE:status="Track   ·   Compare the verge"
    if not home and (field.clover[i] or field.dressing[i]):status="Trial   ·   "+("Clover + compost" if field.clover[i] and field.dressing[i] else ("Clover" if field.clover[i] else "Compost"))
    txt(o+Vector2(17,341),status,17,MINT,bold)
    if not home and field.terrain[i]!=SoilGrid.LANE:
        var seed:="Sow clover · 1 p" if state.mode==W.Mode.FARM else "Sow clover"
        var feed:="Compost · %d left"%state.compost_left() if state.mode==W.Mode.FARM else "Add compost"
        button("soil_sow",Rect2(o+Vector2(15,358),Vector2(150,40)),"Clover sown" if field.clover[i] else seed,false,not clock.editable() or state.field_issue(i,false)!="",16)
        button("soil_feed",Rect2(o+Vector2(172,358),Vector2(151,40)),"Compost laid" if field.dressing[i] else feed,false,not clock.editable() or state.field_issue(i,true)!="",16)
    else:txt(o+Vector2(17,385),"Larger green dots mean more worms",16,BRASS)
    txt(o+Vector2(17,428),"Pan to compare   ·   Drag time to watch",16,BRASS)
