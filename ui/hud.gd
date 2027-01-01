# The heads-up display (HUD) is a single Control that draws many screens. Follow
# extends for the drawing helpers. ui/ink.gd supplies fonts and colours, ui/panels.gd
# supplies buttons, and ui/start.gd draws the title menu.

class_name FieldHUD
extends "res://ui/crew_panel.gd"
const BAND:=Color("1a2c26fa")
const FAINT:=Color("46615a")
var fixed_light:=false
var fine_step:=0.
var last_fine_pointer:=Vector2.INF

var quiet_garden:=false
var turn_text:=""
var turn_left:=0.
## Godot calls this after queue_redraw(). Draw the active page first, then overlays
## like controller prompts. This may run many times for one click, so put the effect
## of a button in its handler.
func _draw()->void:
    if table:
        table_view()
        return
    draw_content()
    if menu=="" and not visit and not linking:scan_card()
    if menu in ["","Riding"] and not clean:boundary_view()
    if not clean and not clock.waiting and turn_left>0. and menu=="" and dial<0 and not clock.confirm:
        var roots:=cam.kind==Camera.Kind.PLAN and not plain and layer==2
        var width:=minf(538.,size.x-907.) if roots else 584.
        var centre:=Vector2(624. if roots else (size.x-width)*.5,143)
        plate(Rect2(centre,Vector2(width,108 if roots else 96)),16)
        txt(centre+Vector2(20,29),turn_text.get_slice("   •   ",0)+"    /    Professor Lint",21,BRASS,bold)
        note(centre+Vector2(20,57),turn_text.get_slice("   •   ",1),width-40.,SNOW,17 if roots else 18)
    if dial>=0:wheel_view()
    elif not surveying() and menu not in ["District","Riding","Chase"]:
        pad_overlay()
        if pad_active and pad_pointer and (visit or (menu=="Start" and front=="course")):
            var item:=clicked(pointer)
            if hits.has(item):
                var r:=hits[item]
                var tip:=Vector2(r.position.x-4.,r.get_center().y)
                var base:=tip-Vector2(13,0)
                draw_circle(base,13.,INK,true,-1.,true)
                draw_circle(base,10.5,BRASS,true,-1.,true)
                draw_colored_polygon(PackedVector2Array([tip-Vector2(6,0),base+Vector2(-4,-7),base+Vector2(-4,7)]),INK)

func draw_content() -> void:
    hits.clear()
    blocks.clear()
    track=Rect2()
    if menu=="Sharing":
        chalk_view()
        return
    if menu=="Start" and front=="story":
        story_view()
        return
    if menu=="Estate":
        estate_view()
        return
    if menu=="Chase":
        chase_view()
        return
    if menu=="Riding":
        ride_view()
        return
    if menu=="District":
        district_view()
        return
    if menu=="Farmers":
        fitting_view()
        return
    if linking:
        field_pair()
        return
    if visit:
        inspection_view()
        return
    if menu=="Valley" and ramble.journal and (ramble.atlas or ramble.town):
        ramble_book()
        return
    if menu=="Almanac" or (menu=="Valley" and ramble.journal):
        spread()
        return
    if menu=="Valley":
        fell_hud()
        return
    if menu=="Sound":
        sound_view()
        return
    if menu=="Bindings":
        binding_view()
        return
    if menu=="Start":
        front_view()
        return
    if menu=="Compost":
        compost_view()
        return
    if menu=="Holding":
        if sky_site:site_overlay()
        else:yard_view()
        return
    if menu=="Laptop":
        network_view()
        return
    if menu in ["Farms","Exit failed"]:
        farms_view()
        return
    if menu=="Village":
        village_view()
        return
    if menu=="Forecast":
        weather_board()
        return
    if menu=="Plants":
        book_view()
        return
    if menu=="Catalogue":
        catalogue()
        return
    if menu!="" or clock.confirm:
        modal()
        return
    if clean:return
    planting_overlay()
    if cam.lens>0.:glass()
    header()
    if tip_left<=0. and turn_left<=0. and not clock.testing:wayfinding()
    bottom()
    if clock.testing:
        if not (crew_open and crew_visible()):soil_window()
        line_of_time()
    if cam.overhead():
        overhead_work()
        var x:=size.x-261
        plate(Rect2(x,112,236,55))
        button("zoom_out",Rect2(x+9,119,53,41),"−",false,false,26)
        centre(Vector2(x+118,146),"%.1f m"%cam.altitude,18,MINT)
        button("zoom_in",Rect2(x+174,119,53,41),"+",false,false,26)
    if cam.kind==Camera.Kind.PLAN and not plain and not (crew_open and crew_visible()):layers()
    specimen_visible=reader.key>=0 and not cam.free_pointer and not cam.hud_hold
    if cam.kind==Camera.Kind.LENS:inspect()
    bed_watch()
    reading_plate()
    yard_panel()
    if (cam.kind==Camera.Kind.PLAN and not collapsed) or (not cam.overhead() and cam.kind!=Camera.Kind.LENS and kit):tools()
    hear_lane()
    crew_panel()
    if state.mode==W.Mode.DEV:debug_box()
    if readout:ledger()
    if tip_left>0.:
        var width:=minf(880.,bold.get_string_size(prompt(tip),HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+48)
        var message_y:=143 if hits.has("estate") else 93
        panel(Rect2((size.x-width)*.5,message_y,width,46),NIGHT,20)
        txt(Vector2((size.x-width)*.5,message_y+30),tip,19,BRASS,bold,HORIZONTAL_ALIGNMENT_CENTER,width)
    if not cam.overhead() and cam.kind!=Camera.Kind.LENS and cam.climb_shot()<.15:
        places()
        neighbours_in_sight()
        if context=="shed":
            shelf_prompt()
        elif (context!="" or climb_hint!="") and not state.holding.barrow.pushing:
            var t:=climb_hint
            if at_wardrobe():t="E   Wardrobe   ·   Change clothes"
            elif context=="house" and t=="":t="E   Enter farmhouse     J   Laptop     R   Rest until dawn" if state.story.active or state.player.y>V.BARN.y+1.95 else "E   Field atlas     J   Laptop     R   Rest until dawn"
            elif context=="water" and t=="":t="E    Inspect water stores"
            var span:=maxf(382.,bold.get_string_size(prompt(t),HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+46.)
            panel(Rect2((size.x-span)*.5,size.y-(344 if clock.testing else 206),span,47),NIGHT,22)
            centre(Vector2(size.x*.5,size.y-(313 if clock.testing else 175)),t,19,BRASS)
    if resting:
        button("wake",Rect2(size.x*.5-156,159,312,45),"Building   ·   Stop watching" if watching_build else "Resting until dawn   ·   Stop",true)

# The prompt and Interact use the same test in both walking views.
# Aim across the whole door width so the handle is easy to use up close.
func at_wardrobe()->bool:
    if context!="house" or clock.testing or resting or cam.kind!=Camera.Kind.WALK or not cam.on_field():return false
    var d:=V.WARDROBE-state.player
    if d.x<=0. or d.length_squared()>2.75*2.75 or absf(cam.pitch)>1.31:return false
    d.y-=clampf(d.y,-.53,.53)
    var facing:=Vector2.UP.rotated(-cam.yaw-cam.look_offset)
    return facing.dot(d.normalized())>.72

func header() -> void:
    plate(Rect2(24,20,611,62),31)
    button("almanac",Rect2(41,31,193,40),"Journal    F1" if context=="house" else "Journal    J",false,false,20)
    button("menu",Rect2(250,31,113,40),"Menu   ▾")
    button("water",Rect2(372,31,126,40),"Water   ▾",readout)
    button("plants",Rect2(507,31,110,40),"Plants   K",packet>=0 or (brush>=6 and brush!=G.SPREAD and cam.kind==Camera.Kind.PLAN))
    var yard_y:=89 if cam.kind==Camera.Kind.PLAN and not plain else 92
    button("yard",Rect2(41,yard_y,193,36),"Compost   F9" if clock.testing else "Farm & crew  F9",false,false,16)
    button("estate",Rect2(449,yard_y,169,36),"Farm book   F10",false,false,16)
    var back_action:=""
    if readout or kit or cam.free_pointer:back_action="Back"
    elif cam.kind==Camera.Kind.LENS:back_action="Lift goggles"
    elif cam.overhead():back_action=("Stop painting" if brush or packet>=0 else ("Hop off…" if clock.testing else "Walk"))
    elif state.holding.barrow.carried:back_action="Basket"
    elif state.holding.barrow.pushing:back_action="Park barrow"
    elif state.held or (cut_kit and cut_kit.tool):back_action="Stow tool"
    elif packet>=0:back_action="Put seeds away"
    elif cam.climbing:back_action="Climb down"
    if back_action=="" and not clock.testing:button("estate_map",Rect2(250,yard_y,190,36),"Walking map",goal_pin>=0,false,16)
    if back_action!="":
        var key:=cap(JOY_BUTTON_B) if pad_active else "Q"
        button("step_back",Rect2(250,yard_y,190,36),key+"   "+back_action,false,false,16)
    var end:=size.x-119
    var forecast:=Rect2(end-375,17,375,69)
    plate(forecast,25)
    hits["forecast"]=forecast
    var shown:=clock.display_time()
    var minute:=floori(shown)
    var a:=state.water.climate.at(minute,state.water.weather_seed)
    var wet:=state.rain() if minute==state.minute else state.shower_at(minute)/315.
    var night:=state.sun_at(shown).y<0.
    var icon:=Vector2(end-343,51)
    if a.temp<=0.:snowflake(icon,15.)
    else:mood(icon,wet>0.,night)
    var label:=a.description(wet)
    if fixed_light:label="Light held"
    txt(Vector2(end-313,45),"%s   ·   %s   ·   %.1f°C"%[a.season,label,a.temp],18,SNOW,bold)
    txt(Vector2(end-313,69),"%s %d km/h     Tank %d L     F3  ▾"%[a.compass(),roundi(a.speed),roundi(state.water.butt*.001)],16,MINT,bold)
    var c:=Vector2(size.x-65,58)
    roundel(c,36)
    hits["north"]=Rect2(c-Vector2(40,40),Vector2(80,80))
    var north:=Vector2.UP.rotated(cam.yaw+cam.look_offset-V.NORTH)
    var right:=north.orthogonal()
    draw_colored_polygon(PackedVector2Array([c+north*16,c+right*6,c-right*6]),WINE)
    draw_colored_polygon(PackedVector2Array([c-north*19,c+right*6,c-right*6]),INK)
    pinhead(c,2.6)
    draw_circle(c+north*23,7.,LINEN)
    centre(c+north*23+Vector2(0,5),"N",14,WINE)
    if clock.testing:
        var p:=Vector2(size.x*.5+71.,51.)
        hits["time_badge"]=Rect2(p-Vector2(140,24),Vector2(280,48))
        panel(hits["time_badge"],NIGHT,24,Color("99e1d6ac"))
        var colour:=BRASS if clock.at_pin() else MINT
        var centre_at:=p-Vector2(112,0)
        draw_circle(centre_at,11,colour,false,1.4,true)
        draw_arc(centre_at,16,.48,4.53,24,colour,1.3,true)
        draw_circle(centre_at,4,colour,true,-1,true)
        var tag:="TIME PIN" if clock.at_pin() else "POSSIBLE FUTURE"
        if hits["time_badge"].has_point(pointer):tag="DRAG FOR SUN"
        centre(p+Vector2(13,6),tag,17,colour,caps)
    elif state.mode==W.Mode.FARM and state.garden.rules.neighbours():
        button("neighbours",Rect2(652,30,218,42),"Neighbours   ·   %d p"%state.trade.pennies)
    elif state.mode!=W.Mode.FARM:
        button("storm",Rect2(size.x*.5-66,30,234,42),W.MODES[state.mode]+"   ·   Test shower",false,clock.testing)

func snowflake(p:Vector2,r:float) -> void:
    for i:int in 6:
        var ray:=Vector2.from_angle(i*PI/3.)
        draw_line(p,p+ray*r,SNOW,2.,true)
        for sign_side:float in [-1.,1.]:
            draw_line(p+ray*r*.6,p+ray*r*.83+ray.orthogonal()*r*.23*sign_side,SNOW,1.7,true)

func weather_board() -> void:
    blocks.append(Rect2(Vector2.ZERO,size))
    draw_rect(Rect2(Vector2.ZERO,size),Color("061b1ab0"))
    var o:=size*.5-Vector2(487,310)
    plate(Rect2(o,Vector2(974,620)),23)
    var a:=state.air()
    var f:=state.water
    var climate:=f.climate
    var start:=state.minute
    var base:=start-posmod(start,60)
    var readings:=PackedFloat32Array()
    var showers:=PackedInt32Array()
    var cold:=-1
    var thunder:=-1
    var lo:=-5.
    var high:=5.
    for h:int in 25:
        var t:=base+h*60
        var air:=climate.at(t,f.weather_seed)
        if W.Home.storm(t,f.weather_seed,air) and thunder<0:thunder=t
        readings.append(air.temp)
        lo=minf(lo,floorf(air.temp)-2.)
        high=maxf(high,ceilf(air.temp)+2.)
        if air.temp<=0. and cold<0:cold=t
        var first:=maxi(start,t)
        showers.append(climate.hour_total(first,mini(start+1440,t+60)-first,f.weather_seed,state.forced))
    var snow:=Color("badffb")
    txt(o+Vector2(36,44),"MOSSBECK    /    "+a.season.to_upper()+"    /    "+clock.stamp(),16,BRASS,caps)
    txt(o+Vector2(35,95),"Weather outlook",38,SNOW,display)
    button("close",Rect2(o+Vector2(806,32),Vector2(132,44)),"Back    Esc")
    var labels:Array[String]=["NOW","WIND","GUSTS","DAYLIGHT"]
    var values:Array[String]=["%.1f°C   %s"%[a.temp,a.description(state.rain())],"%s   %d km/h"%[a.compass(),roundi(a.speed)],"%d km/h"%roundi(a.gust),"%.1f hours"%a.day_length]
    for j:int in 4:
        var p:=o+Vector2(36+228*j,123)
        panel(Rect2(p,Vector2(218,76)),Color("1a3b38"),10)
        txt(p+Vector2(17,26),labels[j],14,MINT,caps)
        txt(p+Vector2(17,56),values[j],20,SNOW,bold)
    txt(o+Vector2(36,237),"NEXT 24 HOURS    /    ESTIMATE",14,BRASS,caps)
    var chart:=o+Vector2(95,263)
    var freeze_y:=high/(high-lo)*144.
    draw_rect(Rect2(chart+Vector2(0,freeze_y),Vector2(818,144.-freeze_y)),Color("9bcce51a"))
    for value:float in [high,.0,lo]:
        var at:=chart+Vector2(0,(high-value)/(high-lo)*144.)
        # Only the frost boundary spans the chart. Ticks keep the other
        # readings legible without running a grid through the observations.
        if value==0.:Pencil.trace(self,[at,at+Vector2(818,0)],Color("779495"),1.7,3)
        else:draw_line(at,at+Vector2(9,0),PALE,2.,true)
        txt(at+Vector2(-58,5),"%d°C"%roundi(value),14,snow if value==0. else PALE)
    var points:=PackedVector2Array()
    for i:int in 25:
        var x:=818.*i/24.
        var pt:=chart+Vector2(x,(high-readings[i])/(high-lo)*144.)
        points.append(pt)
        if i%3==0:
            draw_line(chart+Vector2(x,143),chart+Vector2(x,149),PALE,2.,true)
            centre(chart+Vector2(x,168),"%02d:00"%floori(posmod(base+i*60,1440)/60.),14,PALE)
        if showers[i]>0:
            var tall:=clampf(showers[i]*.006,4.,122.)
            var base_mark:=chart+Vector2(x,144)
            var hatch:=PackedVector2Array()
            var n:=ceili(tall/3.)
            for j:int in n+1:
                hatch.append(base_mark+Vector2(7. if j%2 else -7.,-tall*j/n))
            Pencil.trace(self,hatch,snow if readings[i]<=0. else MINT,1.8,23+i)
    Pencil.trace(self,points,BRASS,3.4,6)
    for j:int in range(0,25,3):Pencil.dot(self,points[j],BRASS,4.)
    txt(o+Vector2(476,237),"Temperature",15,BRASS,bold)
    txt(o+Vector2(622,237),"Rain",15,MINT,bold)
    txt(o+Vector2(706,237),"Snow",15,snow,bold)
    txt(o+Vector2(791,237),"Frost at 0°C",15,PALE)
    var tip:="Frost possible from "+W.stamp(cold,false) if cold>start else "Frost now"
    if cold<0:tip="No frost expected in the next day"
    txt(o+Vector2(36,485),tip,23,snow if cold>=0 else MINT,bold)
    var why:="Temperature, wind and root moisture affect growth. Compare exposed and sheltered plots."
    if cold>=0:why="Growth stops at freezing. Tender leaves can suffer frost damage and need warm hours to recover."
    txt(o+Vector2(36,519),why,18,PALE)
    if thunder>=0:txt(o+Vector2(475,485),"Lightning possible   ·   "+W.stamp(thunder,false),18,BRASS,bold)
    var reservoir:="Water held as snow    ·    %.1f mm"%(f.snow*.001)
    txt(o+Vector2(36,565),reservoir,18,SNOW,bold)
    txt(o+Vector2(36,592),"Thaw feeds the roof tank, soil and stream. Cold slows the melt.",16,PALE)

func bottom() -> void:
    var y:=size.y-126.
    var x:=size.x*.5
    panel(Rect2(0,y,size.x,126),BAND,0,Color("937546"))
    blocks.append(Rect2(0,y,size.x,126))
    draw_rect(Rect2(0,y+2,size.x,3),GILT)
    draw_line(Vector2(0,y+6),Vector2(size.x,y+6),AMBER,1.)
    draw_line(Vector2(0,y+119),Vector2(size.x,y+119),GILT,1.)
    for pos:float in [12.,size.x-12.]:
        for height:float in [16.,108.]:pinhead(Vector2(pos,y+height),3.4)
    for pos:float in [x-232.,x+291.]:
        draw_line(Vector2(pos,y+21),Vector2(pos,y+102),GILT,1.)
        draw_line(Vector2(pos+3,y+30),Vector2(pos+3,y+93),GILT,1.)
        pinhead(Vector2(pos+1,y+61),4.)
    var title:="E    Place a gauge" if state.flag<0 else "Follow the rain"
    var sub:="WASD   Walk     Mouse   Look     Hold Ctrl   Pointer"
    if state.flag>=0:
        title="At your flag    %.1f mm"%(state.water.surface[state.flag]*.001)
        sub="Peak %.1f mm   ·   Leaving %.1f L/min"% [state.flag_peak*.001,state.water.flow[state.flag]*.001]
    if state.last_stamp!="":title=state.last_stamp+"   ·   %.1f mm at gauge"%(state.water.surface[state.flag]*.001)
    if cam.free_pointer and cam.kind==Camera.Kind.WALK:sub="Tab   Return to mouse look"
    if state.held>0 and not cam.overhead():
        title=W.TOOLS[state.held]+"    ·    "+W.PURPOSE[state.held]
        title+="   %d/3"%mini(3,state.experience[state.held]) if state.experience[state.held]<3 else ""
        sub="Hold click   Work     Option   Glance     Hold Ctrl   HUD"
        if cam.free_pointer:sub="Tab   Resume aiming"
        elif cam.glancing:sub="Looking around    ·    Release to face the row"
    if cam.kind==Camera.Kind.WALK and context=="" and cam.on_field() and not state.held and (crop_focus>=0 or packet>=0):
        var summary:=plant_summary()
        title=summary[0]
        sub=summary[1]
    if not V.Reach.plot(state.player) and not cam.overhead() and cam.kind==Camera.Kind.WALK:
        title="Mossbeck    /    "+("Longhouse" if Site.indoors(state.player) else ("Footpath" if Site.apron(state.player)>0 else "Reserve"))
        if Ings.town(state.player):title="Mossbeck    /    "+("Old Chapel" if state.player.distance_to(Ings.CHAPEL)<10. else "High Street")
        elif state.player.distance_to(Ings.Road.CLUB)<25.:title="Moor End    /    Clubhouse"
        elif Ings.Links.on_grass(state.player):title="Moor End    /    Golf course"
        elif Ings.cell(state.player)>=0:title="Mossbeck    /    Lower Ings"
        var distance:=19.
        for k:int in ParishBook.AT.size():
            var d:=state.player.distance_to(ParishBook.AT[k])
            if d<distance:
                distance=d
                title="Mossbeck    /    "+ParishBook.PLACES[k]
        sub="F10    Farm book     Hold Ctrl   Pointer"
        if state.held==4 and Ings.cell(cam.target(state))>=0:
            title="Rotavator   ·   Lower Ings"
            sub="Hold click and walk   ·   P   Plan passes"
        if state.held==1 and Ings.owns(state.player):
            title="Spade   ·   Take a sample"
            sub="E   Dig      9   Look for worms      T   Soil life"
    elif climb_hint.begins_with("E    "):
        title=climb_hint
        sub="F2   Neighbours     Hold Ctrl   Pointer"
    if cam.clamber>0.:
        title=state.tree_label(cam.tree) if cam.clamber>=1. else ("Climbing up" if cam.climbing else "Climbing down")
        sub="G   Survey     Space   Climb down" if cam.climbing else "Returning to the ground"
    elif cam.feet.pull>0.:
        title="Pulling up"
        sub="Walk on or jump from the top"
    elif cam.feet.airborne:
        title="In the air"
        sub="Space   Grab a ledge within reach"
    elif cam.feet.support:
        title=cam.feet.Steps.NAMES[cam.feet.support].capitalize()
        sub="WASD   Walk     Space   Jump     G   Survey"
    if context=="house" and cam.kind==Camera.Kind.WALK:
        title="Farmhouse"
        sub="Wardrobe beside the bed"
        if at_wardrobe():
            title="Wardrobe   ·   "+farmers.names[farmers.active]
            sub="Choose an outfit or change one piece"
    if context=="shed" and cam.kind==Camera.Kind.WALK:
        title="Tool shed" if state.held==0 else W.TOOLS[state.held]+"   ·   Equipped"
        sub="E   Pick up      I   Tool list      Q   Stow" if not cam.free_pointer else "Tab   Return to mouse look"
    if bed_hand>=0 and cam.kind==Camera.Kind.WALK:
        title=Flowers.NAMES[bed_hand]
        sub=accept_label()+"   Place     "+back_label()+"   Stow" if pad_active else "E   Place     Q   Stow"
    if cam.kind==Camera.Kind.LENS:
        title="Space   Climb down" if cam.climbing else "Field goggles"
        sub="Tab    Return to mouse look" if cam.free_pointer else ("D-pad   Lens     "+accept_label()+"   Analyse" if pad_active else "Click   Analyse     Shift   Lens     Ctrl   HUD")
    if cam.overhead():
        title="Ponder  /  Professor Lint" if cam.kind==Camera.Kind.PLAN else "Bird’s-eye"
        if clock.testing:title="Timey-wimey   ·   "+("At pin" if clock.at_pin() else "Forecast")
        sub="Drag   Pan     Shift + drag   Tilt     Scroll   Zoom"
        if brush==G.SPREAD and cam.kind==Camera.Kind.PLAN:
            title="Spread compost   ·   "+free_compost()+" free"
            sub="Paint ground   ·   Play to spread   ·   Q to pan"
        elif brush>=6 and cam.kind==Camera.Kind.PLAN:
            title="Plant   ·   "+G.cards[G.species(brush)].title
            sub="Click   Queue     Z   Here     X   Ideal     Q   Pan" if can_sow else seed_hint
        elif brush==4 and cam.kind==Camera.Kind.PLAN:
            if not clock.testing:title="Rotavator   ·   "+("Lower Ings" if Ings.cell(cam.focus)>=0 else "Plan passes")
            sub="Drag a row   ·   Play to work   ·   Right-drag to pan"
        elif brush and cam.kind==Camera.Kind.PLAN:sub="Paint  ·  "+W.TOOLS[brush]+"    Right-drag  ·  Pan"
    elif cam.hud_hold and not cam.free_pointer:
        sub="Click the HUD    ·    Release Ctrl to look"
    if cam.kind==Camera.Kind.WALK and cart_prompt!="" and not state.holding.barrow.pushing:
        title="Wheelbarrow & pitchfork" if cart_prompt.begins_with("Take") else "In the yard"
        sub="Take the handles   ·   Stop to work" if cart_prompt.begins_with("Take") else cart_prompt
    if cam.kind==Camera.Kind.WALK and state.holding.barrow.carried:
        title="Carrying a winter cabbage"
        var stow:=cap(JOY_BUTTON_B) if pad_active else bindings.key_name(bindings.primary(Bindings.KEYBOARD,KEY_Q))
        sub="Take it to Mabel   ·   "+stow+"   Stow in basket"
    if cam.kind==Camera.Kind.WALK and state.holding.barrow.pushing:
        title=cart_load()
        var use:=cap(Bindings.RT) if pad_active else "Click"
        var park:=cap(JOY_BUTTON_B) if pad_active else bindings.key_name(bindings.primary(Bindings.KEYBOARD,KEY_Q))
        sub=use+"   Work     "+park+"   Park"
        if cart_detail!="":sub=cart_detail+"    ·    "+park+" Park"
        var cart:=state.holding.barrow
        if not cart.ripe and not cart.raw and not cart.heads:
            var pack_key:=cap(JOY_BUTTON_Y) if pad_active else bindings.key_name(bindings.primary(Bindings.KEYBOARD,KEY_K))
            sub=pack_key+"   Pack cabbages    ·    "+park+"   Park"
    if cut_kit and cut_kit.tool and cam.kind==Camera.Kind.WALK:
        title=cut_kit.NAMES[cut_kit.tool]
        sub=cut_kit.HINTS[cut_kit.tool]
        if cut_kit.tool==cut_kit.SAW:
            sub="RT   Trunk     LT   Limb" if pad_active else "Hold left   Trunk     Right   Limb"
        if cut_kit.target.is_finite():
            var spot:=cut_kit.target
            var mark_height:=.51
            if cut_kit.tool==cut_kit.SAW:
                mark_height=cut_kit.P.LOW
                if cut_kit.vertical and cut_kit.limb>=0:
                    mark_height=cut_kit.P.union_height(cut_kit.limb)
                    spot+=cut_kit.P.direction(spot,cut_kit.limb)*.2
                title+="   /   "+("Vertical" if cut_kit.vertical else "Horizontal")
            var p:=cam.unproject_position(V.point(spot,mark_height))
            draw_circle(p,15.,NIGHT,false,5.,true)
            draw_arc(p,15.,-.5*PI,1.5*PI,36,BRASS,2.,true)
            if cut_kit.progress>0.:draw_arc(p,15.,-.5*PI,(cut_kit.progress*2.-.5)*PI,36,MINT,5.,true)
            var instruction:=cap(Bindings.RT) if pad_active else "Hold click"
            if cut_kit.tool==cut_kit.SAW:instruction="%d ready"%cut_kit.branch_count
            table_tag(Vector2(size.x*.5,size.y-157),cut_kit.label+"   ·   "+instruction)
        elif cut_kit.near.is_finite():
            var d:=cut_kit.near-state.player
            var dir:=Vector2(cam.right().dot(d),-cam.forward().dot(d)).normalized()
            var p:=Vector2(size.x*.5,size.y-163)
            table_tag(p,"Verge   ·   %.1f m"%d.length())
            draw_colored_polygon(PackedVector2Array([p+dir*49.,p+dir*31.+dir.orthogonal()*7.,p+dir*31.-dir.orthogonal()*7.]),BRASS)
    txt(Vector2(31,y+39),title,21 if title.length()>26 else 25,SNOW,display)
    txt(Vector2(31,y+69),sub,15 if sub.length()>45 else 17,PALE)
    var jobs:=""
    if not state.orders.is_empty() and cam.overhead():
        var tool:=W.order_tool(state.orders[0])
        var farmer:=crew_lead()==1
        var action:="Compost" if tool==G.SPREAD else ("Plant" if tool>=6 else W.TOOLS[tool])
        var step:="Press Play" if clock.paused else ("Working" if state.duty else "Walking")
        if clock.testing and not clock.paused and state.stamina<state.common.cost(state.holding):step="Catching breath"
        jobs="%s   ·   %s   ·   %d queued   ·   %s"%["Farmer" if farmer else "Nell",action,state.orders.size(),step]
    txt(Vector2(31,y+100),jobs,16,BRASS)
    var t:=clock.display_time()
    if analogue:
        var c:=Vector2(x-169,y+62)
        roundel(c,47)
        for k:int in 4:
            var v:=Vector2.from_angle(k*TAU/4-PI*.5)
            centre(c+v*27.+Vector2(0,4),str(12 if k==0 else k*3),11,ETCH,bold)
        draw_line(c,c+Vector2.UP.rotated(t*TAU/720.)*18,INK,4,true)
        draw_line(c,c+Vector2.UP.rotated(t*TAU/60.)*29,INK,2,true)
        var hand:=Vector2.UP.rotated(fposmod(t,1.)*TAU)
        draw_line(c-hand*7,c+hand*32,WINE,1.5,true)
        pinhead(c,3.5)
        hits["clock"]=Rect2(c-Vector2(46,46),Vector2(92,92))
    var width:=222. if analogue else 298.
    var left:=x-109 if analogue else x-185
    var stamp:=clock.label(clock.goal) if clock.waiting and clock.paused and clock.testing else clock.stamp()
    button("digital",Rect2(left,y+14,width,42),stamp,false,false,19 if analogue else 24)
    button("play",Rect2(left,y+66,104,39),"Play" if clock.paused else "Pause",clock.paused)
    var speed_text:="%d d/s"%clock.FAST[clock.fast] if clock.fast else "%d×   F"%clock.speed()
    button("speed",Rect2(left+114,y+66,width-114,39),speed_text)
    button("trial",Rect2(x+125,y+14,146,42),"Hop off   T" if clock.testing else "Pin time   T",clock.testing)
    var points:="Unlimited" if state.mode!=W.Mode.FARM else "%d time pts"%state.points()
    centre(Vector2(x+198,y+92),points,17,MINT)
    var a:=size.x-413
    if clock.testing or (cam.overhead() and not state.orders.is_empty()):
        button("follow",Rect2(a,y+14,164,42),"Following" if following else ("Follow Nell" if clock.testing else "Follow work"),following)
    else:button("lens",Rect2(a,y+14,164,42),"G   Goggles",cam.kind==Camera.Kind.LENS)
    button("plan",Rect2(a+174,y+14,210,42),"P   Survey layers" if clock.testing else "P   Ponder / Plan",cam.kind==Camera.Kind.PLAN and not plain)
    if (cam.kind==Camera.Kind.WALK and packet>=0) or (cam.kind==Camera.Kind.PLAN and brush>=6 and brush!=G.SPREAD):
        var shortcut:="" if pad_active else "   "+bindings.key_name(bindings.primary(Bindings.KEYBOARD,KEY_6))
        button("bed_method",Rect2(a,y+66,164,39),("No-dig" if no_dig else "Direct")+shortcut,no_dig)
    else:button("gear",Rect2(a,y+66,164,39),"I   Tool list" if context=="shed" else "Tools   ▴",kit)
    button("bird",Rect2(a+174,y+66,210,39),"B   Bird’s-eye",plain or cam.kind==Camera.Kind.BIRD)

func time_span(t:float) -> String:
    var s:=roundi(t*60.)
    var days:=floori(s/86400.)
    var h:=floori(s/3600.)%24
    var m:=floori(s/60.)%60
    if days>0:return "+%d d   %02d:%02d:%02d"%[days,h,m,s%60]
    return "+%02d:%02d:%02d"%[h,m,s%60]

func fine_ruler(x:float,y:float,shown:float) -> void:
    var when:=clock.anchor+clock.was_remainder+shown
    var sun:=state.sun_at(when)
    var degrees:=rad_to_deg(asin(clampf(sun.y,-1.,1.)))
    var light:="Sun below horizon" if degrees<0. else "Sun   %.1f° high"%degrees
    panel(Rect2(x-345,y-86,690,78),DEEP,14,EDGE)
    txt(Vector2(x-322,y-60),"FINE TIME",15,MINT,caps)
    centre(Vector2(x,y-59),clock.label(shown),21,SNOW)
    txt(Vector2(x+126,y-60),light,17,BRASS,bold,HORIZONTAL_ALIGNMENT_RIGHT,194.)
    # Keep a rolling 24 hours centred on the selection. Each side of
    # midnight uses its own seasonal day length, including New Year.
    var start:=clock.anchor+clock.was_remainder
    var finish:=start+clock.track_span()
    var px:=630./clock.DAY
    var low:=maxf(start,when-clock.DAY*.5)
    var high:=minf(finish,when+clock.DAY*.5)
    var bar:=Vector2(x,y-43)
    draw_line(bar+Vector2((low-when)*px,0),bar+Vector2((high-when)*px,0),Color("578099"),5.,true)
    var midnight:=floori(when/clock.DAY)*clock.DAY
    for i:int in range(-1,2):
        var day:=midnight+i*clock.DAY
        var noon:=day+clock.DAY*.5
        var half_day:=W.Climate.daylight_hours(day)*30.
        var rise:=maxf(noon-half_day,low)
        var dusk:=minf(noon+half_day,high)
        if dusk>rise:draw_line(bar+Vector2((rise-when)*px,0),bar+Vector2((dusk-when)*px,0),BRASS,5.,true)
    for i:int in range(ceili(low/60.),floori(high/60.)+1):
        var p:=bar+Vector2((i*60.-when)*px,0)
        var major:=i%3==0
        draw_line(p,p+Vector2(0,9 if major else 4),SNOW if major else DIM,1.5,true)
        if major:centre(p+Vector2(0,27),W.stamp(i*60,false),15,MINT if i%24==0 else PALE)
    draw_line(bar-Vector2(0,8),bar+Vector2(0,10),SNOW,3.,true)
    draw_circle(bar,5.,INK,true,-1.,true)
    draw_circle(bar,3.5,BRASS,true,-1.,true)

func calendar_marks(a:Vector2,b:Vector2,bead:Vector2,span:float) -> void:
    # Align ticks to the actual first of each month, even from a mid-month pin.
    var month:=W.Season.month(clock.anchor)
    var day:=W.Season.day_of_year(clock.anchor)
    for i:int in month:day-=W.DAYS[i]
    var offset:=-float(day*clock.DAY+clock.anchor%clock.DAY)-clock.was_remainder
    var stride:=maxi(1,ceili(span/(2.*clock.YEAR)))
    while offset<span:
        var next:=offset
        for i:int in stride:next+=W.DAYS[(month+i)%12]*clock.DAY
        var left:=a.lerp(b,maxf(0.,offset)/span)
        var right:=a.lerp(b,minf(span,next)/span)
        if offset>0.:draw_line(left-Vector2(0,5),left+Vector2(0,7),SNOW,1.5,true)
        var label_at:=(left.x+right.x)*.5
        if right.x-left.x>=43. and absf(label_at-bead.x)>33.:
            centre(Vector2(label_at,a.y-8),W.MONTHS[month],15,MINT if month==0 else PALE)
        offset=next
        month=(month+stride)%12

## Draw the time strip. If the pin looks right but lands at the wrong time, also check
## the pointer calculation in controls.gd and date_at() in sim/timeline.gd.
func line_of_time() -> void:
    var y:=size.y-262.
    var x:=size.x*.5
    var left:=x-655.
    var shown:=clock.selected_time()
    var span:=clock.track_span()
    var at:=clampf(shown/span,0.,1.)
    var coarse:=clock.forecast_from>=0
    var reach:=maxf(0.,clock.forecast_from-clock.was_remainder) if coarse else (span if clock.unlimited else float(clock.window))
    var estimate:=shown>reach
    plate(Rect2(left,y,1310,126),18)
    button("pin",Rect2(left+14,y+10,138,36),"To pin",false,false,17)
    button("back",Rect2(left+160,y+10,116,36),"Forward" if clock.reverse else "Reverse",clock.reverse,false,17)
    var title:="Drag for date   ·   Shift for time"
    if clock.sprouts.active:title="Plant preview   ·   Estimating"
    elif fine_step>0.:title="Drag through the hours"
    elif clock.waiting:title="Updating the farm…" if clock.show_target else "Calculating   "+time_span(clock.position())
    elif estimate and not clock.paused:title="Estimate   ·   O to pause"
    elif not clock.unlimited and not coarse and shown>=clock.limit:title="Detail limit   ·   Try a forecast"
    elif not clock.paused:title="Rewinding" if clock.reverse else "Playing   ·   O to pause"
    centre(Vector2(left+451,y+34),title,18,BRASS if estimate else MINT)
    txt(Vector2(left+633,y+34),"FORECAST",15,BRASS,caps)
    var labels:Array[String]=["+1 day","+7 days","+30 days","+1 year"]
    for i:int in 4:
        var key:String=["day","week","month","year"][i]
        button(key,Rect2(left+739+i*99,y+10,91,36),labels[i],false,false,16)
    var fast:="U   Grow fast" if not clock.fast else "U   %d days/s"%clock.FAST[clock.fast]
    button("fast",Rect2(left+1138,y+10,157,36),fast,clock.fast>0,false,17)
    # The complete strip works on the first frame. The small ring marks
    # the furthest explored time independently of the draggable bead.
    track=Rect2(left+34,y+52,1242,36)
    hits["line"]=track.grow_individual(18.,5.,18.,5.)
    var a:=track.position+Vector2(0,18)
    var b:=a+Vector2(track.size.x,0)
    var bead:=a.lerp(b,at)
    var exact:=clampf(reach/span,0.,1.)
    draw_line(a,b,FAINT,5.,true)
    if exact>0.:draw_line(a,a.lerp(b,exact),MINT,6.,true)
    if exact<1.:
        for j:int in 84:
            var lo:=lerpf(exact,1.,j/84.)
            var hi:=lerpf(exact,1.,(j+.91)/84.)
            var days:=maxf(0.,lo*span-reach)/1440.
            var fade:=clampf(log(1.+days)/log(366.),0.,1.)
            draw_line(a.lerp(b,lo),a.lerp(b,hi),Color(BRASS,.99-.68*fade),6.,true)
    if fine_step>0.:
        fine_ruler(x,y,shown)
    elif hits["line"].has_point(pointer) and not clock.waiting and pointer.distance_to(last_fine_pointer)>5.:
        var fraction:=clampf((pointer.x-a.x)/track.size.x,0.,1.)
        var over:=a.lerp(b,fraction)
        var hint_at:=clampf(over.x,left+114,left+1196)
        panel(Rect2(hint_at-112,y-47,224,40),NIGHT,11,FAINT)
        centre(Vector2(hint_at,y-20),clock.label(clock.date_at(fraction,shown,span)),18,SNOW)
        draw_line(over-Vector2(0,11),over+Vector2(0,11),SNOW,2.,true)
    calendar_marks(a,b,bead,span)
    draw_line(a-Vector2(0,14),a+Vector2(0,11),SNOW,3.,true)
    draw_line(a-Vector2(9,14),a+Vector2(9,-14),SNOW,3.,true)
    if clock.end>0.:draw_circle(a.lerp(b,clock.end/span),7.,SNOW,false,2.,true)
    draw_circle(bead,16.,NIGHT,true,-1,true)
    draw_circle(bead,13.,BRASS,true,-1,true)
    for side:float in [-1.,1.]:
        var tip:=bead+Vector2(side*9.,0)
        draw_polyline(PackedVector2Array([tip-Vector2(side*5.,5.),tip,tip-Vector2(side*5.,-5.)]),INK,2.5,true)
    txt(Vector2(left+24,y+110),"T    "+clock.label(0.),17,SNOW,bold)
    var hint:=time_span(shown)+"    ·    "+clock.label(shown)
    if estimate:hint+="    ·    Fading gold means less certainty"
    elif not clock.unlimited:hint+="    ·    %d h detail"%roundi(clock.window/60.)
    txt(Vector2(x-386,y+110),hint,17,BRASS if estimate else MINT,bold,HORIZONTAL_ALIGNMENT_CENTER,772.)
    var tail:="+1 yr   " if span==clock.YEAR else "End    "
    txt(Vector2(left+1051,y+110),tail+clock.label(span),17,PALE)

func layers() -> void:
    plate(Rect2(24,131,246,351),16)
    txt(Vector2(44,160),"Plan layers",25,SNOW,display)
    for i:int in 4:button("map"+str(i),Rect2(42,170+46*i,209,38),LAYERS[i],layer==i)
    var patch:=Ings.cell(aim_point if site_valid else cam.focus)
    if brush==4 and patch>=0:
        txt(Vector2(44,384),"Lower Ings   ·   4 × 4 m",17,BRASS,bold)
        var field_state:String=["Standing wheat","Stubble","Cover crop"][state.ings.swaths[patch]]
        var action:="Tilling loses the grain" if state.ings.swaths[patch]==0 else "Drag to mark a row"
        if state.ings.tilled[patch]:
            field_state="Rotavated"
            action="Drill cover by tractor"
        elif state.orders.has(W.WHEAT_JOB+patch):
            field_state="Rotavator queued"
            action="Play to work" if clock.paused else "Work in progress"
        txt(Vector2(44,418),field_state,17,SNOW)
        txt(Vector2(44,450),action,17,MINT)
        return
    if not V.Reach.plot(cam.focus) and not site_valid:
        var plot:=V.Reach.in_field(cam.focus)
        txt(Vector2(44,384),"Outside the garden",17,BRASS,bold)
        if plot>=0 and state.story.active:
            var ratio:=state.story.progress(plot,floori(state.minute/1440.))
            txt(Vector2(44,418),Deed.FIELDS[plot],18,SNOW,bold)
            txt(Vector2(44,450),"Cover   %d%%"%roundi(ratio*100.),17,MINT)
        else:
            var patch_id:=state.outer.at(cam.focus)
            var hint:="Worm life   %d / 100"%state.outer.stock[patch_id] if patch_id>=0 else "Find open ground"
            txt(Vector2(44,418),hint,17,SNOW)
            txt(Vector2(44,450),"F10    Farm book",17,MINT)
        return
    var id:=V.cell(aim_point if brush or layer==2 else cam.aim)
    if layer==2 and watch_cell>=0 and (brush==G.SPREAD or clock.testing):id=watch_cell
    var level:=state.survey[id] if state.mode==W.Mode.FARM else 3
    var f:=state.water
    txt(Vector2(44,381),"%d m² surveyed"%state.seen,17,BRASS,bold)
    var a:="Unsurveyed"
    var b:="Survey before T" if clock.testing else "Look through G first"
    if not level and brush>=6 and state.known_plot(id,brush):b="Within sowing reach"
    if level>0:
        a="Height   %.1f m"%(f.grade[id]*.000001)
        b="Scan closer for soil"
        if level>=2:b="Water   %.1f mm"%(f.surface[id]*.001)
        if level>=3:b="Soil   %.1f mm"%(f.absorbed[id]*.001)
    if layer==2 and level>=3:
        var site:=f.patch
        a=site.bed_name(id,f.treatment[id])
        b="Roots   %.1f mm"%(f.absorbed[id]*.001)
        plate(Rect2(24,493,246,134))
        txt(Vector2(44,616),state.garden.soil.reading(id),17,MINT,bold)
        txt(Vector2(44,520),site.drain_label(f.intake(id))+" drainage",17,SNOW,bold)
        txt(Vector2(44,545),site.breeze(id)+"   ·   "+site.light(id),16,PALE)
        draw_circle(Vector2(48,566),4.,Color("ddad60"),true,-1,true)
        draw_circle(Vector2(48,585),4.,Color("c8716a"),true,-1,true)
        draw_circle(Vector2(151,566),4.,Color("67dcd4"),true,-1,true)
        txt(Vector2(59,571),"Loam",15,PALE)
        txt(Vector2(59,590),"Clay",15,PALE)
        txt(Vector2(162,571),"Moist",15,PALE)
    if layer==2 and level>0:
        var g:=state.garden
        var focus:=g.in_bed(id) if watch_cell>=0 and (brush==G.SPREAD or clock.testing) else crop_focus
        if focus>=0:
            a=g.card(focus).title
            b=g.status(focus,f,state.minute)
    if layer==3:
        a="Aquifer   ·   schematic"
        b="Well   %d / 2400 L"%roundi(f.aquifer*.001)
    if layer==1 and level>=2:
        a="Stored    %.1f L"%(f.surface[id]*.001)
        b="Flow   %.1f L/min"%(f.flow[id]*.001)
    txt(Vector2(44,416),a,18,SNOW,bold)
    txt(Vector2(44,449),b,17,MINT)
    if layer in [1,3]:
        plate(Rect2(24,494,246,94))
        txt(Vector2(44,530),"Blue   ·   Aquifer" if layer==3 else "Deep blue   ·   Pools",17,MINT,bold)
        txt(Vector2(44,562),"Streaks   ·   Recharge" if layer==3 else "Pale streaks   ·   Flow",17,PALE)
    if layer==2 and level<3 and crop_focus<0:txt(Vector2(44,469),"Inspect at close range",15,BRASS)

func tools() -> void:
    var x:=size.x-261
    var planning:=cam.kind==Camera.Kind.PLAN
    var dy:=65. if planning else 0.
    plate(Rect2(x,112+dy,236,414),18)
    txt(Vector2(x+21,151+dy),"Job brush" if planning else "Field tools",25,SNOW,display)
    for i:int in 6:
        var locked:=not state.learned(i) if planning else not state.can_use(i)
        var name:="Pan" if planning and not i else W.TOOLS[i]
        if i and locked:name+=("  %d/3"%state.experience[i]) if planning else "  ·"
        button("tool"+str(i),Rect2(x+15,167+dy+i*(40 if planning else 46),206,36 if planning else 38),str(i)+"    "+name,(brush==i if planning else state.held==i),locked,17)
    if planning:
        button("farm_compost",Rect2(x+15,407+dy,206,38),"Compost   ·   "+free_compost(),brush==G.SPREAD,false,17)
    if planning and not state.orders.is_empty():
        button("undo",Rect2(x+16,454+dy,202,47),"Undo last job" if brush>=6 else "Undo last job   Z")
    elif planning and brush==4:
        txt(Vector2(x+18,467+dy),"Drag to mark a row.",17,BRASS)
        txt(Vector2(x+18,494+dy),"Play to rotavate.",17,PALE)
    elif planning and brush==G.SPREAD:
        button("tool0_pan",Rect2(x+16,454+dy,202,47),"Finish spreading")
    elif planning and brush>=6:
        button("plants_side",Rect2(x+16,454+dy,202,47),"Change plant   K",true)
    elif planning:
        txt(Vector2(x+18,467+dy),"Use each tool 3 times",17,BRASS)
        txt(Vector2(x+18,494+dy),"to unlock its brush.",17,PALE)
    else:
        txt(Vector2(x+17,467),"Collect at the shed",17,BRASS)
        txt(Vector2(x+17,494),"left below the gate.",17,PALE)

func places() -> void:
    if context=="house" and cam.kind==Camera.Kind.WALK and not clock.testing and not at_wardrobe():
        var door:=V.WARDROBE
        var mark:=Vector3(door.x-.16,V.height(V.BARN.x,V.BARN.y)+1.91,door.y)
        if not cam.is_position_behind(mark) and state.player.x<door.x-.15:
            var screen:=cam.unproject_position(mark)
            if Rect2(98,128,size.x-196,size.y-374).has_point(screen):
                panel(Rect2(screen-Vector2(65,22),Vector2(130,34)),NIGHT,15)
                centre(screen+Vector2(0,1),"Wardrobe",17,BRASS)
    if context!="" or cam.view>.1:return
    if not V.Reach.plot(state.player):return
    for p:Vector2 in [V.SHED,V.BARN]:
        var marker:=V.point(p,4.4 if p==V.SHED else 7.4)
        if cam.is_position_behind(marker):continue
        var pt:=cam.unproject_position(marker)
        if tip_left>0. and pt.y<213:continue
        if pt.y<120 or pt.y>size.y-(353 if clock.testing else 250) or pt.x<123 or pt.x>size.x-120:continue
        if p==V.SHED and state.kit and state.player.distance_to(p)>18.:continue
        if p==V.BARN and state.home_read:continue
        # Keep the nearby person legible when their name overlaps a more
        # distant landmark. The building label reappears as we turn.
        if behind_name(pt):continue
        panel(Rect2(pt-Vector2(67,21),Vector2(134,32)),NIGHT,15)
        centre(pt+Vector2(0,1),"Tool shed" if p==V.SHED else "Farmhouse",16,BRASS)

func ledger() -> void:
    var x:=size.x*.5-210
    plate(Rect2(x,98,420,267),18)
    txt(Vector2(x+24,138),"Water stores",26,SNOW,display)
    var f:=state.water
    var lines:=["Water butt        %d / 240 L"%roundi(f.butt*.001),"Aquifer               %d / 2400 L"%roundi(f.aquifer*.001),"Hose used         %.1f L"%(f.irrigated*.001),"Runoff                %.1f L"%(f.exported_ml*.001)]
    for k:int in 4:txt(Vector2(x+26,178+k*34),str(lines[k]),19,MINT)
    button("accounts",Rect2(x+21,303,375,42),"Whole field budget")

func debug_box() -> void:
    var y:=size.y-(288. if clock.testing else 170.)
    var x:=size.x*.5-330.
    panel(Rect2(x,y,660,35),NIGHT,14)
    var label:="DEV    %d fps     (%d, %d)     %d mL error"%[Engine.get_frames_per_second(),state.player.x,state.player.y,state.water.balance_error()]
    label+="     F6 shed   F7 house   F8 hollow" if not clock.testing else "     Time pinned"
    txt(Vector2(x,y+24),label,17,BRASS,bold,HORIZONTAL_ALIGNMENT_CENTER,660.)

# Project small, constant-pixel progress marks above the actual actors.
# The ground animation stays readable through the centre of each ring.
func overhead_work()->void:
    if cam.view<.94 or (not plain and cam.kind==Camera.Kind.PLAN and layer==3):return
    var room:=Rect2(88,181,size.x-185,size.y-(485 if clock.testing else 340))
    if not state.orders.is_empty():
        var at:=state.player if state.live_actor==1 else state.helper
        var base:=V.point(at,.1+state.water.offset(at))
        if not cam.is_position_behind(base):
            var pos:=cam.unproject_position(base)
            if room.has_point(pos):
                var radius:=clampf(601./cam.altitude,16.,46.)
                draw_arc(pos,radius,0.,TAU,48,NIGHT,5.,true)
                var fraction:=state.stroke_time/1.16 if state.live_actor else state.duty/3.
                draw_arc(pos,radius,0.,TAU,48,BRASS,2.,true)
                if fraction>0.:draw_arc(pos,radius,-PI*.5,TAU*fraction-PI*.5,48,MINT,5.,true)
    for row:PackedInt64Array in state.holding.fields.pens:
        var active:=row[Pasture.READY]>state.minute
        if not active and (not row[Pasture.LOOSE] or clock.testing):continue
        var point:=V.point(Pasture.site(row),2.54)
        if cam.is_position_behind(point):continue
        var pos:=cam.unproject_position(point)
        if not room.has_point(pos):continue
        if active:
            var frac:=clampf(float(state.minute-row[Pasture.START])/(row[Pasture.READY]-row[Pasture.START]),0.,1.)
            draw_line(pos-Vector2(41,0),pos+Vector2(41,0),NIGHT,10.)
            draw_line(pos-Vector2(39,0),pos+Vector2(78.*frac-39,0),BRASS,5.)
        else:
            var k:=row[Pasture.KIND]
            button("roundup_"+str(k),Rect2(pos-Vector2(86,18),Vector2(172,36)),Pasture.NAMES[k]+("  ·  Rescue" if Pasture.urgent(k) else "  ·  Call"),true,false,15)
