class_name FieldPanels
extends "res://ui/ink.gd"
const V:=preload("res://sim/valley.gd")
const W:=preload("res://sim/walk.gd")
const Camera:=preload("res://render_3d/field_camera.gd")
const Clock:=preload("res://sim/timeline.gd")
const EDGE:=Color("62746a")
const DEEP:=Color("102e2bfc")
const TILE:=Color("244740")
const DIM:=Color("aec7b8")
const MUTED:=Color("879e98")
const PAGES:Array[String]=["Walk","Survey","Equipment","Water","Time","Rules","Settings"]
const LAYERS:Array[String]=["Contours","Water","Root zone","Aquifer"]
var state:W
var clock:Clock
var cam:Camera
var menu:=""
var hop_error:=""
var clean:=false
var edition:="Low Res" if OS.has_feature("low_res") else ("High Res" if OS.has_feature("high_res") else "")
var high:=true
var ultra:=false
var muted:=false
const RAIN_LEVELS:Array[String]=["Soft","Faint","Off"]
var rain_level:=0
var mix_percent:Dictionary[String,int]={"music":100,"birds":100,"water":100,"effects":100,"rain":100,"steps":100}
var step_level:=0
var mix_levels:Dictionary[String,int]={"music":4,"birds":4,"water":4,"effects":4}
var analogue:=true
var invert_scroll:=false
var gain:=1
var zoom_gain:=1
const GAINS:Array[float]=[.54,1.,1.55]
const FEEL:Array[String]=["Fine","Normal","Quick"]
var kit:=false
var collapsed:=false
var plain:=false
var following:=false
var brush:=0
var layer:=0
var tip:=""
var tip_left:=0.
var context:=""
var climb_hint:=""
var track:=Rect2()
var pointer:=Vector2(-300,-300)
var aim_point:=Vector2.ZERO
var blocks:Array[Rect2]=[]
var resting:=false
var readout:=false

func toast(s:String) -> void:
    tip=s
    tip_left=3.8

## Return the button ID at a screen position. The special result block means a panel
## caught the click. An empty result lets the click pass through to the farm.
func clicked(p:Vector2) -> String:
    for key:String in hits:
        if hits[key].has_point(p):return key
    for r:Rect2 in blocks:
        if r.has_point(p):return "block"
    return ""

func plate(r:Rect2,rad:int=13) -> void:
    casing(r,mini(rad,12))
    blocks.append(r)

## Draw the button and remember its clickable rectangle. id is the internal action, s
## is the visible text. A locked look still needs a check in the action handler.
func button(id:String,r:Rect2,s:String,hot:bool=false,locked:bool=false,px:int=18) -> void:
    hits[id]=r
    var hover:=r.has_point(pointer) and not locked
    enamel(r,hot,hover,locked)
    txt(r.position+Vector2(0,r.size.y*.5+px*.35),s,px,INK if hot else (MUTED if locked else SNOW),bold,HORIZONTAL_ALIGNMENT_CENTER,r.size.x)

func choice(key:String,p:Vector2,s:String,w:float=190.,active:bool=false) -> void:
    button(key,Rect2(p,Vector2(w,42)),s,active)

func para(p:Vector2,s:String,width:float=595.,tone:Color=PALE) -> void:
    draw_multiline_string(ui,p,prompt(s),HORIZONTAL_ALIGNMENT_LEFT,width,21,-1,tone)

# The footer stays in one place on the title, farm guide and field book.
# It has its own hit region because Settings also draws a Sound control.
var current_piece:=""
func mute_button() -> void:
    var r:=Rect2(80,size.y-74,146,44)
    hits["quick_mute"]=r
    enamel(r,muted,r.has_point(pointer),false)
    var p:=r.position+Vector2(30,22)
    var tone:=WINE if muted else BRASS
    var cone:=PackedVector2Array([Vector2(-12,-4),Vector2(-7,-4),Vector2(0,-10),
        Vector2(0,10),Vector2(-7,4),Vector2(-12,4)])
    draw_colored_polygon(Transform2D(0.,p)*cone,tone)
    if muted:
        for sign_y:float in [-1.,1.]:
            draw_line(p+Vector2(4,-4*sign_y),p+Vector2(12,4*sign_y),tone,2.4,true)
    else:
        for radius:float in [6.,11.]:
            draw_arc(p,radius,-.81,.81,16,tone,2.,true)
    centre(p+Vector2(61,6),"Unmute" if muted else "Mute",18,INK if muted else SNOW)
    if mix_levels["music"]==0:
        if (menu=="Start" or (menu in PAGES and menu!="Settings")) and size.x>=1190.:
            button("sound_mix",Rect2(476,size.y-74,288,44),"Music off   ·   Sound mix   ›")
    elif current_piece!="":
        var area:=Rect2(476,size.y-74,minf(525,size.x-893),44)
        if area.size.x>219:
            enamel(area,false,false,false)
            txt(area.position+Vector2(16,28),current_piece,16,SNOW,ui,HORIZONTAL_ALIGNMENT_LEFT,area.size.x-129.)
            button("next_piece",Rect2(area.end-Vector2(107,44),Vector2(107,44)),"Next  ›",false,false,18)

func modal() -> void:
    hits.clear()
    blocks.clear()
    blocks.append(Rect2(Vector2.ZERO,size))
    draw_rect(Rect2(Vector2.ZERO,size),Color("061819a1"))
    if clock.confirm:
        var o:=size*.5-Vector2(392,169)
        plate(Rect2(o,Vector2(784,338)),22)
        var original:=clock.at_pin()
        var title:="RETURN TO THE PIN" if original else ("ESTIMATED FUTURE" if clock.estimated() else "NEW PRESENT")
        txt(o+Vector2(33,43),title,16,BRASS,caps)
        txt(o+Vector2(33,92),"Are you sure you want to hop off here?",28,SNOW,display)
        var note:=clock.stamp()+" becomes now. All other moments will be forgotten."
        if original:note="Restore "+clock.label(0.)+" and forget everything you did after T?"
        elif clock.estimated():
            var ahead:=floori(clock.position()/1440.)
            note="Keep the estimate at "+clock.stamp()+" ("+str(ahead)+" days ahead)? Soil and growth are approximate. This erases the timeline."
        para(o+Vector2(33,133),note,713.)
        var hint:="Your last hop saves will stay intact." if original else "Before hop and After hop will be saved together."
        if hop_error!="":hint=hop_error
        draw_multiline_string(bold,o+Vector2(33,215),hint,HORIZONTAL_ALIGNMENT_LEFT,717,17,2,BRASS)
        choice("no",o+Vector2(34,262),"Keep exploring",269)
        choice("yes",o+Vector2(330,262),"Restore the pin" if original else "Make this my present",365,true)
        return
    mute_button()
    var o:=size*.5-Vector2(476,302)
    plate(Rect2(o,Vector2(952,604)),22)
    if menu=="Walk" and not resting:
        if clock.testing or W.Ings.owns(state.player):
            button("yard",Rect2(o+Vector2(26,25),Vector2(124,42)),"Compost" if clock.testing else "Farm & crew",false,false,16)
        button("estate",Rect2(o+Vector2(158,25),Vector2(110,42)),"Farm book",false,false,16)
    else:txt(o+Vector2(32,59),"Permaculture Time",24,SNOW,display)
    choice("farmers",o+Vector2(278,25),"Farmers",108)
    choice("survey_map",o+Vector2(396,25),"Map" if menu=="Settings" else "Map   M",106)
    choice("almanac",o+Vector2(514,25),"Journal   J",164)
    var dev:=state.mode==W.Mode.DEV
    button("dev",Rect2(o+Vector2(702,24),Vector2(216,45)),"Trial in progress" if clock.testing else ("Dev mode   ·   On" if dev else "Dev mode   ·   Off"),dev and not clock.testing,clock.testing)
    draw_line(o+Vector2(30,82),o+Vector2(918,82),HAIRLINE,1.)
    # Keep the same hit rectangles as the toolbar. A single leading rule
    # identifies the current page without competing with Resume.
    for i:int in PAGES.size():
        var tab:=Rect2(o+Vector2(30,99+i*57),Vector2(196,42))
        var current:=menu==PAGES[i]
        hits["page"+str(i)]=tab
        if current or tab.has_point(pointer):
            panel(tab,Color("2f5244") if current else Color("254237"),6)
        if current:draw_rect(Rect2(tab.position+Vector2(0,7),Vector2(3,28)),SAGE)
        txt(tab.position+Vector2(17,27),PAGES[i],18,SNOW if current or tab.has_point(pointer) else PALE,bold)
    if not clock.testing and not resting:choice("walk_out",o+Vector2(30,487),"Valley   ·   F4",196)
    choice("close",o+Vector2(30,537),"Resume   Esc",196,true)
    button("farms",Rect2(o+Vector2(282,530),Vector2(302,42)),"Return to present to save" if clock.testing else ("Wake to save" if resting else "Save & load   ·   F5"),false,clock.testing or resting)
    if clock.testing or resting:
        choice("quit",o+Vector2(675,530),"Save pin & quit" if clock.testing else "Save & quit",243)
    else:
        choice("title",o+Vector2(601,530),"Save & title",149)
        choice("quit",o+Vector2(761,530),"Save & quit",157)
    draw_line(o+Vector2(248,99),o+Vector2(248,576),HAIRLINE,1.)
    var a:=o+Vector2(282,131)
    var b:=a+Vector2(0,54)
    if pad_active and menu in ["Walk","Survey","Equipment","Time"]:
        pad_instructions(a,b)
        return
    match menu:
        "Walk":
            txt(a,"Read the hillside",33,SNOW,display)
            para(b,"WASD walks, Shift runs. V swaps views. Hold Ctrl for the pointer or tap Tab to keep it. Space jumps or climbs. Tap again to grab a ledge.")
            para(b+Vector2(0,132),"Plant a measuring flag with E while your hands are empty. Clouds bring the rain. Follow the bright streaks to a dark pool. Check the flag for depth.")
            para(b+Vector2(0,261),"Try climbing the water barrel beside the shed, then the roof. At the farmhouse, climb the barrel and log stack or go inside to study and rest.",599.,BRASS)
        "Survey":
            txt(a,"Learn by looking",33,SNOW,display)
            para(b,"G puts on goggles. Move the mouse to look and scroll to zoom. Shift cycles lenses. Left click analyses a plant. Hold Ctrl to click the HUD. Tab keeps the pointer free.")
            para(b+Vector2(0,134),"Use 1–9 for lenses. Hold E to file a note. J opens your journal and the Almanac. P opens your survey map. Inspect nearby soil to learn more. B shows a plain aerial view.")
            para(b+Vector2(0,260),"Drag to pan. Slide a finger up or down to zoom. Shift-drag tilts and rotates. Click the compass for a north-facing view uphill. Right-drag pans with a brush.",595.,BRASS)
        "Equipment":
            txt(a,"From hands to plans",33,SNOW,display)
            para(b,"In the shed, aim at a tool and press E. Aim at the list on the right wall and press E to browse. Star favourites to put them on the rack.")
            para(b+Vector2(0,128),"Use a kit tool three times to unlock its Ponder brush. Try the Cutting tab for hand tools you use on foot.")
            para(b+Vector2(0,246),"Hold click to work. Q stows your tool or parks the barrow. I opens the shed list. Return kit tools there to refill their hooks.",595.,BRASS)
        "Water":
            txt(a,"Where the water went",33,SNOW,display)
            var f:=state.water
            var names:=["Precipitation","On ground","In soil","Water butt","Aquifer","Off site","Evaporated","Balance error","Snow water"]
            var qty:Array[int]=[f.input_ml,f.standing(),f.stored_ml,f.butt,f.aquifer,f.exported_ml,f.vapour,f.balance_error(),f.snow*V.COUNT]
            for i:int in names.size():
                var at:=b+Vector2(308*(i%2),41*floori(i/2.))
                txt(at,str(names[i]),19,PALE)
                txt(at+Vector2(130,0),"%.2f L"%(qty[i]*.001),16,MINT,bold)
            para(b+Vector2(0,219),"The shed roof fills the butt. Overflow goes to the field. The hose draws from the butt first, then the well. You began with 1,010 L in storage.")
            txt(b+Vector2(0,309),"The underground view is a schematic teaching model.",18,BRASS)
            var entries:="Field stamps    "
            for j:int in 3:
                entries+=("●  " if state.stamps&(1<<j) else "○  ")+str(["Soak","Runoff","Pool"][j])+"    "
            txt(b+Vector2(0,345),entries,18,MINT)
        "Time":
            txt(a,"Explore a possible future",33,SNOW,display)
            para(b,"T pauses on a bird’s-eye map. Pick seeds with K or select a tool. Click land to give Nell jobs. Follow Nell and press Play. F changes speed.")
            para(b+Vector2(0,138),"Drag for dates. Shift-drag for hours, even past midnight. [ ] steps an hour. Edits replace later events. Backspace rewinds to T. T asks to keep this moment.")
            para(b+Vector2(0,263),"Each point gives one detailed hour in Farm. Forecast buttons jump ahead. U runs at 2, 14 or 60 days per second. Fading gold marks estimates of soil and growth.",603.,BRASS)
        "Rules":
            txt(a,"Choose a mode",33,SNOW,display)
            for i:int in 3:
                choice("mode"+str(i),b+Vector2(0,93*i-16),W.MODES[i],138,state.mode==i)
            para(b+Vector2(161,3),"Natural weather, finite time points and earned tools.",427.)
            para(b+Vector2(161,96),"All tools and layers, unlimited time and manual rain.",427.)
            para(b+Vector2(161,189),"Adds three field lenses, diagnostics and quick travel.",427.)
            txt(b+Vector2(0,266),"Hop off the timeline before switching." if clock.testing else "All modes keep a finite water supply.",18,BRASS)
            if state.mode!=W.Mode.FARM:choice("storm",b+Vector2(0,292),"Test shower")
        "Settings":
            txt(a,"Settings",33,SNOW,display)
            settings_rows(b-Vector2(0,10),630.,46.,true)
            pad_settings(b+Vector2(0,269),605.)

# One settings grid at two widths. Values line up, controls stay in the
# same order whether the user enters from the title or a paused walk.
func settings_rows(o:Vector2,width:float,dy:float,compact:bool)->void:
    var gap:=22. if compact else 36.
    var span:=(width-gap)*.5
    var keys:=["quality","screen","digital" if not compact else "clock","gain","zoom_gain","sound_mix","sound","rain_mix","step_mix","invert"]
    var labels:=["Graphics","Full screen","Clock","Mouse look","Zoom speed","Sound mix","Master sound","Rain","Footsteps","Scrolling"]
    var levels:=["Ultra" if ultra else ("Full" if high else "Light"),
        "On" if get_window().mode in [Window.MODE_FULLSCREEN,Window.MODE_EXCLUSIVE_FULLSCREEN] else "Off",
        "Analogue" if analogue else "Digital", FEEL[gain],FEEL[zoom_gain],"Adjust   ›","Muted" if muted else "On",
        str(mix_percent["rain"])+"%" if mix_percent["rain"] else "Off",str(mix_percent["steps"])+"%" if mix_percent["steps"] else "Off",
        "Reversed" if invert_scroll else "Standard"]
    # Display on the left, pointer settings on the right, audio below.
    var order:=[0,1,2,5,6,3,4,9,7,8]
    var px:=16 if compact else 19
    var heading:=13 if compact else 14
    var offset:=32. if compact else 39.
    txt(o+Vector2(1,-10),"DISPLAY",heading,BRASS,caps)
    txt(o+Vector2(span+gap+1.,-10),"CONTROLS",heading,BRASS,caps)
    txt(o+Vector2(1,dy*3+offset-10.),"AUDIO",heading,BRASS,caps)
    for j:int in order.size():
        var i:int=order[j]
        var p:=o+Vector2((span+gap) if j>=5 else 0.,dy*(j%5)+(offset if j%5>=3 else 0.))
        var r:=Rect2(p,Vector2(span,dy-7.))
        var over:=r.has_point(pointer)
        hits[keys[i]]=r
        var tint:=Color("28463b") if over else (Color("244339") if i==5 else Color("1b322c"))
        panel(r,tint,6,BRASS if over else Color("36534a"))
        var at:=p+Vector2(14,r.size.y*.5+px*.35)
        txt(at,str(labels[i]),px,SNOW,bold)
        txt(at,str(levels[i]),px,BRASS if i==5 else MINT,ui,HORIZONTAL_ALIGNMENT_RIGHT,span-28.)

func grade_slope(p:Vector2) -> float:
    var g:=state.water.grade
    var dx:=g[V.cell(p+Vector2.RIGHT)]-g[V.cell(p+Vector2.LEFT)]
    var dz:=g[V.cell(p+Vector2.DOWN)]-g[V.cell(p+Vector2.UP)]
    return rad_to_deg(atan(Vector2(dx,dz).length()*.0000005))

const SoilLife:=preload("res://sim/soil_life.gd")
func spade_sample()->Array:
    if not cam.macro or not cam.sample_hit or cam.animal_kind>=0:return []
    return state.water.life.recent(cam.aim,state.minute,.34)

# The club has a grounds ledger, not an editable parcel in the farm soil
# simulation. Read it at the point under the reticle, never at the boots.
const Turf:=W.Turf

func course_zone()->int:
    if not cam.sample_hit or cam.animal_kind>=0:return -1
    return Turf.zone(cam.aim)

func club_reading(k:int)->Array[String]:
    var b:=state.turf
    b.update(state.minute,state.water.weather_seed,state.forced)
    return ["Moor End   /   "+Turf.NAMES[k],b.chemical(k),b.water_bill()+" in 7 days"]

func readings() -> Array[String]:
    var p:=cam.aim
    var i:=V.cell(p)
    var f:=state.water
    var clue:=W.Lots.aim(state.player,-cam.global_basis.z)
    if clue>=0:
        var hint:="Press confirm" if pad_active else "Left click"
        return [W.Lots.NAMES[clue],"Thimble End   /   Brass rubbing",W.Lots.INSCRIPTIONS[clue-W.Lots.BOOK] if state.lots.known(clue) else hint+" to take a rubbing"]
    if not cam.sample_hit:return ["Out of sight","Try a clearer angle","Aim towards the ground"]
    if cam.animal_kind>=0:
        var animal:=cam.animal_kind
        return [W.Pasture.NAMES[animal],"Livestock   ·   "+W.Pasture.HOMES[animal],"Farm produce   ·   "+W.Pasture.GOODS[animal]]
    var zone:=course_zone()
    if zone>=0:return club_reading(zone)
    var holding:=state.parish.observation(p)
    if holding>=0:return state.parish.clues(holding,cam.optic==Camera.Optic.LIFE,state.day())
    var crop:=state.garden.nearest(p,1.4)
    var bed:=f.patch.bed_name(i,f.treatment[i])
    var sample:=spade_sample()
    if not sample.is_empty():
        var wet:String=SoilLife.WETNESS[sample[SoilLife.WATER]]
        return [SoilLife.count_text(sample),"%s   ·   Food %d   ·   Packed %d"%[wet,sample[SoilLife.FOOD],sample[SoilLife.PACKED]],SoilLife.clue(sample)]
    if not V.Reach.plot(p):
        var h:=state.outer
        var k:=h.at(p)
        if k<0:return ["Land boundary","No soil reading","Try open ground"]
        var where:=h.title(k)
        var wet:String=SoilLife.WETNESS[h.water_class(k,f.earth.rain)]
        if cam.optic==Camera.Optic.WATER:return [where,"Moisture   %d / 100"%h.wetness(k,f.earth.rain),"%s   ·   Burrows %d"%[wet,h.pores[k]]]
        if cam.optic==Camera.Optic.CONTOURS:return [where,"%.2f m elevation"%V.height(p.x,p.y),"Field soil   ·   lens 5"]
        if cam.optic==Camera.Optic.CLOSE:return [where,"Dig here with a spade","9   Inspect the fresh cut"]
        if cam.optic in [Camera.Optic.SOIL,Camera.Optic.LIFE]:
            return [where,"Worm life   %d / 100   ·   %s"%[h.stock[k],wet],"Packed %d   ·   Roots %d"%[h.packing[k],h.roots[k]]]
        if cam.optic==Camera.Optic.NITROGEN and state.story.active and h.terrain[k]<4:
            return [where,"Valley surplus N   %d"%state.story.nitrogen,"Food %d   ·   Roots %d"%[h.food[k],h.roots[k]]]
        return [where,"%s   ·   Food %d   ·   Packed %d"%[wet,h.food[k],h.packing[k]],"Root zone   ·   T for soil life"]
    match cam.optic:
        Camera.Optic.NITROGEN:
            var soil:=state.garden.soil
            var target:=nutrient_cell()
            crop=state.garden.in_bed(target)
            var impact:="Bed indices · out of 100"
            if crop>=0:impact=soil.limit_note(target,state.garden.card(crop).id)
            var stock:="N, P, K   ·   game indices"
            if soil.residue.has(target):stock="%d N in residue · slow release"%soil.residue[target]
            return [soil.reading(target),impact,stock]
        Camera.Optic.GUILD:
            if crop<0:return ["No crop here",bed,"Try a tree or a mixed bed"]
            var g:=state.garden
            var gain:=g.benefit(crop)
            if gain!="":
                var link:=g.NAMES[g.guild[crop]] if g.guild[crop]>=0 else ("Sweetcorn support" if g.poles[crop]>=0 else "Growth habit")
                return [g.card(crop).title,link,gain]
            var mix:=g.profile(g.card(crop),g.sites[crop],crop,false)
            return [g.card(crop).title,"Crowded roots" if mix.crowded else ("Canopy overhead" if mix.shaded else "Room for roots"),g.NAMES[g.guild[crop]] if g.guild[crop]>=0 else ("Flowers in reach" if mix.flowers!="" else "No named guild")]
        Camera.Optic.LIGHT:
            var shade:=crop>=0 and state.garden.profile(state.garden.card(crop),state.garden.sites[crop],crop,false).shaded
            return ["Under crown" if shade else f.patch.light(i),f.patch.breeze(i)+"  ·  "+state.air().season,"Try lettuce in part shade"]
        Camera.Optic.LIFE:
            var web:=state.garden.web
            var root:=crop>=0 and state.garden.soil_life(crop,f,state.minute)>1.
            var h:=state.holding
            var g:=state.garden
            var air:=state.air()
            if not g.rules.values[g.rules.WILDLIFE]:return ["Wildlife off","Custom rules","No effects on crops"]
            var line:="Root fungi  ·  potential" if root else "J   Open the food web"
            var bits:=g.margin(p)
            var title:="Farm activity"
            if bits&1:title="Scent · cabbage cover"
            if bits&2 and h.S.month(state.minute) in [3,4,5,6,7,8]:line="Flowers  →  aphid hunters"
            if p.distance_to(h.POOL)<6. and h.pond:line="Frog  →  slugs" if h.hunting(state.minute,air.temp) else "Pond  ·  try a mild night"
            if p.distance_to(h.WALL)<5. and h.wall:line="Lizard  →  beetles" if h.basking(state.minute,air.temp) else "Wall  ·  try a warm day"
            return [title,"Bee flight  %d   Aphids  %d"%[web.today[web.POLLEN],web.today[web.SAP]],line]
        Camera.Optic.WATER:
            return ["%.2f L held"%(f.surface[i]*.001),"Leaving   %.2f L/min"%(f.flow[i]*.001),"Blue pools  ·  pale currents"]
        Camera.Optic.SOIL:
            var pressure:=f.earth.compact(i)
            var demand:=roundi(f.patch.roots[i]*100.)
            var label:="Ochre dry  ·  teal moist"
            if pressure or demand:label="Packed %d   ·   Roots %d"%[pressure,demand]
            return ["%.2f mm in soil"%(f.absorbed[i]*.001),"Intake limit   %d mL/min"%f.intake(i),label]
        Camera.Optic.CONTOURS:
            return ["%.2f m elevation"%(f.grade[i]*.000001),"Local slope   %.1f°"%grade_slope(p),"Gold contours  ·  1 m rise"]
    var plant:=state.garden.nearest(p,.62)
    if plant>=0 and cam.specimen=="":
        var g:=state.garden
        return [g.card(plant).title,"%s   ·   %d%%   ·   K for notes"%[g.card(plant).labels[g.stage(plant)],g.progress(plant)],g.status(plant,f,state.minute)]
    var title:=cam.specimen if cam.specimen!="" else ("Clay" if V.clay(p.x,p.y)>.43 else "Grassland")
    var detail:="Fine teeth, rounded leaves" if title=="Mint" else "Deep teeth, pointed leaves"
    if cam.specimen=="":detail="Water   %.1f mm"%(f.surface[i]*.001)
    return [title,detail,"%d m² surveyed"%state.seen]

func scan_ring(line_y:int=-1)->void:pass

func turf_clue(k:int)->String:
    var b:=state.turf
    if k==Turf.SAND:return "The bill below covers turf, not sand."
    if k==Turf.ROUGH:return "Wildflowers get a foothold here."
    match cam.optic:
        Camera.Optic.WATER:
            if b.running:return "Sprinklers on until 9 am. Even in rain."
            return "Summer timer   ·   4 mm every morning"
        Camera.Optic.NITROGEN,Camera.Optic.SOIL:
            if b.flush_risk:return "The club fed the grass this week."
            return "Excess nitrogen can wash downhill."
        Camera.Optic.LIFE,Camera.Optic.GUILD:
            return "Fewer flowers, less food for bees."
        Camera.Optic.CONTOURS:
            return "Follow runoff down the slope."
        Camera.Optic.LIGHT:
            return "Full sun dries exposed turf faster."
        _:
            return "Excess feed can wash into the beck." if k==Turf.GREEN else "Weedkiller takes the clover with it."

func club_plate(k:int)->void:
    var b:=state.turf
    var blue:=Color("91ddf5")
    var rust:=Color("ffa177")
    var origin:=Vector2(61,157)
    casing(Rect2(origin,Vector2(395,489)))
    var o:=origin+Vector2(23,0)
    var line:=Vector2(348,0)
    txt(o+Vector2(0,34),"MOOR END    /    "+Camera.OPTICS[cam.optic].to_upper(),16,BRASS,caps)
    txt(o+Vector2(0,76),Turf.NAMES[k],29,SNOW,display)
    txt(o+Vector2(0,109),b.chemical(k),18,rust if k<=Turf.FAIRWAY else MINT,bold)
    txt(o+Vector2(0,137),turf_clue(k),17,PALE)
    draw_line(o+Vector2(0,156),o+Vector2(348,156),EDGE,1.5)
    var label:="LAST SUMMER" if b.archive else "PAST WEEK"
    txt(o+Vector2(0,185),label+"   /   "+b.period,16,BRASS,caps)
    var spell:="Dry spell" if b.dry else "Timer unchanged"
    if b.archive:spell="Driest week"
    txt(o+Vector2(0,218),"%.1f mm rain   ·   "%b.rain_mm+spell,19,AMBER if b.dry else blue,bold)
    txt(o+Vector2(0,259),b.water_bill(),28,blue,display)
    var bar:=o+Vector2(0,281)
    draw_line(bar,bar+line,MINT,12.)
    draw_line(bar,bar+line*(float(b.fair_litres)/(b.fair_litres+b.green_litres)),rust,12.)
    txt(o+Vector2(0,317),"Fairways",17,rust,bold)
    txt(o+Vector2(115,317),Turf.litres(b.fair_litres),18,SNOW)
    txt(o+Vector2(0,345),"Greens",17,MINT,bold)
    txt(o+Vector2(115,345),Turf.litres(b.green_litres),18,SNOW)
    var icon:=o+Vector2(305,333)
    draw_arc(icon,30.,0,TAU,60,EDGE,4.,true)
    draw_arc(icon,30.,-PI*.5,-PI*.5+TAU*b.saved_percent*.01,60,rust,4.,true)
    centre(icon+Vector2(0,6),str(b.saved_percent)+"%",17,AMBER,bold)
    txt(o+Vector2(0,388),"Greens only? Save %d%% of that water."%b.saved_percent,18,MINT,bold)
    var line_two:="Lint   “Has nobody told them it rained?”"
    if cam.optic==Camera.Optic.WATER:
        var barrels:=floori(b.fair_litres*1000./W.Field.BUTT_CAP)
        line_two="That’s %d full water butts, wasted."%barrels
    elif cam.optic in [Camera.Optic.SOIL,Camera.Optic.NITROGEN]:line_two=b.advice(k)
    elif b.dry:line_two="Lint   “All that water. For stripes.”"
    txt(o+Vector2(0,417),line_two,17,PALE)
    draw_line(o+Vector2(0,435),o+Vector2(348,435),EDGE,1.5)
    scan_ring(622)


# The same cell drives the reticle, the comparison and the hand action.
# Use the exact square first, so bare mulched ground beside a crop can
# still be inspected without snapping to the crop's roots.
func nutrient_cell()->int:
    var i:=V.cell(cam.aim)
    var g:=state.garden
    if g.soil.dressings.has(i) or g.in_bed(i)>=0:return i
    var near:=g.nearest(cam.aim,.84)
    return V.cell(g.sites[near]) if near>=0 else i

var specimen_visible:=false
var sparkle:=0.
func inspect() -> void:
    var k:=course_zone()
    if k>=0:
        state.turf.update(state.minute,state.water.weather_seed,state.forced)
        club_plate(k)
    else:inspect_patch()
    if not specimen_visible or cam.hud_hold or cam.free_pointer:optic_picker()

func inspect_patch()->void:
    var data:=readings()
    var ink:=BRASS
    if cam.optic==Camera.Optic.WATER:ink=Color("82e6ff")
    if cam.optic==Camera.Optic.SOIL:ink=MINT
    plate(Rect2(62,156,330,288 if cam.optic==Camera.Optic.NITROGEN else 238),18)
    if W.Lots.aim(state.player,-cam.global_basis.z)<0:scan_ring()
    txt(Vector2(83,194),Camera.OPTICS[cam.optic]+" lens    %.1f×"%cam.mag,22,ink,bold)
    txt(Vector2(83,239),data[0],25,SNOW,display)
    txt(Vector2(83,277),data[1],18,PALE)
    txt(Vector2(83,317),data[2],18,MINT)
    var cut:=spade_sample()
    if not cut.is_empty():
        for old:Array in state.water.life.samples:
            if old==cut:continue
            var caption:="Other cut    ·    %d seen    ·    %s"%[old[SoilLife.NUMBER],SoilLife.WETNESS[old[SoilLife.WATER]]]
            plate(Rect2(62,402,330,47),13)
            txt(Vector2(82,433),caption,17,PALE)
            break
    if cam.optic==Camera.Optic.SOIL and cam.sample_hit:
        var site:=V.cell(cam.aim)
        var life:=state.water.life
        var field:=state.outer.at(cam.aim)
        if field>=0:
            plate(Rect2(62,402,330,47),13)
            txt(Vector2(82,433),"Food %d    ·    Burrows %d    / 100"%[state.outer.food[field],state.outer.pores[field]],17,PALE)
        elif V.Reach.plot(cam.aim) and life.permeable[site]:
            plate(Rect2(62,402,330,47),13)
            var stats:="Food %d    ·    Burrows %d    / 100"%[life.food[site],life.pores[site]]
            txt(Vector2(82,433),stats,17,PALE)
    if cam.optic==Camera.Optic.NITROGEN and cam.sample_hit and V.Reach.plot(cam.aim):
        var g:=state.garden
        var n:=g.soil.at(nutrient_cell())
        for j:int in 3:
            var pos:=Vector2(83+98*j,344)
            var hue:Color=[MINT,BRASS,Color("ec997b")][j]
            txt(pos+Vector2(0,20),str(["Nitrogen","Phosphorus","Potassium"][j]),14,hue,bold)
            draw_line(pos,pos+Vector2(84,0),EDGE,6.)
            draw_line(pos,pos+Vector2(n[j]*.84,0),hue,6.)

func optic_picker()->void:
    var x:=size.x-264
    var n:=Camera.DIAL.size()
    plate(Rect2(x,156,220,112+n*45),17)
    txt(Vector2(x+18,193),"OPTICAL WORKS",15,BRASS,caps)
    for i:int in n:
        var id:=Camera.DIAL[i]
        button("optic"+str(id),Rect2(x+14,211+i*45,192,37),str(i+1)+"   "+Camera.OPTICS[id],cam.optic==id,false,18)
    txt(Vector2(x+19,243+n*45),"Tab   Resume aiming" if cam.free_pointer else ("Release Ctrl to aim" if cam.hud_hold else "Hold Ctrl   Pointer"),17,MINT,bold)

func pad_settings(o:Vector2,w:float)->void:
    choice("remap",o+Vector2(w-212,10),"Remap controls",212.)
    if pad_name=="" and not pad_active:
        txt(o+Vector2(0,37),"Connect a controller to try both sticks here.",18,PALE)
        return
    var device:=pad_name if pad_name else bindings.family
    if bold.get_string_size(device,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x>w-353.:device=bindings.family+" controller"
    txt(o+Vector2(0,20),device,17,BRASS,bold,HORIZONTAL_ALIGNMENT_LEFT,w-353.)
    var sample:=accept_label()+" selects   "+back_label()+" back"
    if pad_last!="":sample+="   Last "+pad_last
    if ui.get_string_size(sample,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x>w-353.:sample="Last button   "+pad_last
    txt(o+Vector2(0,50),sample,16,PALE,ui,HORIZONTAL_ALIGNMENT_LEFT,w-353.)
    for i:int in 2:
        var centre_at:=o+Vector2(w-315+63*i,31)
        draw_circle(centre_at,24.,INK)
        draw_arc(centre_at,24.,0.,TAU,44,GILT,2.,true)
        draw_circle(centre_at+(pad_left if i==0 else pad_right)*17.,6.,BRASS,true,-1.,true)

func in_valley()->bool:return menu=="Valley"

func hint_scope()->int:
    return Bindings.MAP if menu!="" or (cam and (cam.overhead() or cam.free_pointer or cam.hud_hold)) or (clock and clock.confirm) else Bindings.WALK

func pad_instructions(a:Vector2,b:Vector2)->void:
    var lines:Array[String]=[]
    var title:="Controller"
    var walk:=Bindings.WALK
    var book:=bindings.cap(walk,JOY_BUTTON_BACK)
    var play:=cap(JOY_BUTTON_LEFT_STICK)
    var right:=cap(JOY_BUTTON_RIGHT_SHOULDER)
    var tools:=bindings.cap(walk,JOY_BUTTON_DPAD_LEFT)
    var goggles:=bindings.cap(walk,JOY_BUTTON_X)
    var lens:=bindings.cap(walk,JOY_BUTTON_DPAD_RIGHT)
    match menu:
        "Walk":
            title="On foot"
            lines=["Left stick walks, right stick looks. Tap "+bindings.cap(walk,JOY_BUTTON_LEFT_STICK)+" to sprint until you stop or hit something. "+jump_label()+" jumps or climbs.",
                use_label()+" uses what you’re facing. Hold "+bindings.cap(walk,Bindings.RT)+" to work. "+tools+" for tools, "+bindings.cap(walk,JOY_BUTTON_B)+" to stow. Tap "+book+" for the almanac.",
                "Hold "+book+" for the pointer. Press "+lens+" at home for the laptop. "+bindings.cap(walk,JOY_BUTTON_RIGHT_STICK)+" changes view. Choose Settings to remap controls."]
        "Survey":
            title="Survey the hillside"
            lines=["Hold "+bindings.cap(walk,JOY_BUTTON_LEFT_SHOULDER)+" for goggles. Double tap to lock, tap to close. D-pad left or right changes lens. "+accept_label()+" analyses a lit plant.",
                bindings.cap(walk,JOY_BUTTON_LEFT_SHOULDER)+" + "+goggles+" opens Ponder. The left stick pans, the right moves the pointer. Hold "+cap(JOY_BUTTON_RIGHT_STICK)+" while moving it to tilt or turn.",
                "In the valley, "+west()+" raises binoculars, "+accept_label()+" records a sighting and "+north_key()+" opens the bestiary. "+back_label()+" backs out or returns home."]
        "Equipment":
            title="Hands and tools"
            lines=["Face a shed tool and press "+use_label()+" to pick it up. Use "+tools+" for the tool list. Select a star to pick a favourite.",
                bindings.cap(walk,JOY_BUTTON_Y)+" opens Plants. Choose a crop, then choose Carry. On foot, hold "+bindings.cap(walk,Bindings.LT)+" for local growth or "+bindings.cap(walk,Bindings.RT)+" for ideal conditions.",
                "Practise a tool three times. In Ponder, select its brush, hold "+accept_label()+" to paint jobs, then press "+play+" to play or pause."]
        "Time":
            title="Try another season"
            lines=[bindings.cap(walk,JOY_BUTTON_RIGHT_SHOULDER)+" pins a moment. Choose seeds or a tool. Aim at the ground with the right stick and press "+accept_label()+" to give Nell a job.",
                "Press "+play+" to play or pause. Use "+cap(JOY_BUTTON_DPAD_RIGHT)+" for faster growth. Hold "+accept_label()+" to drag the pin. Press "+cap(JOY_BUTTON_RIGHT_STICK)+" while dragging for finer control.",
                right+" asks whether to keep the result. Choose To pin first if you want to go back. Fading gold marks a forecast."]
    txt(a,title,33,SNOW,display)
    for i:int in 3:
        draw_multiline_string(ui,b+Vector2(0,121*i),lines[i],HORIZONTAL_ALIGNMENT_LEFT,609,20,4,BRASS if i==2 else PALE)

func pad_overlay()->void:
    if not pad_active or (clean and menu=="") or bindings.pending>=0:return
    if menu=="Start" or (menu!="" and menu!="Valley") or clock.confirm:
        var move_hint:="D-pad"
        for slot:int in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN]:
            if bindings.primary(Bindings.MAP,slot)!=slot:move_hint="Stick"
        var msg:=move_hint+"  Move     "+accept_label()+"  Select     "+back_label()+"  Back"
        if menu in ["Plants","Almanac","Estate"]:msg+="     "+cap(JOY_BUTTON_LEFT_SHOULDER)+" / "+cap(JOY_BUTTON_RIGHT_SHOULDER)+"  Page"
        var wide:=bold.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+37
        var pos:=Vector2(size.x*.5,size.y-27)
        panel(Rect2(pos-Vector2(wide*.5,24),Vector2(wide,41)),NIGHT,9,GILT)
        centre(pos+Vector2(3,3),msg,17,BRASS,bold)
    if not pad_pointer:return
    var hit:=clicked(pointer)
    if hits.has(hit):
        var r:=hits[hit].grow(3.)
        panel(r.grow(1.),Color.TRANSPARENT,8,INK)
        panel(r,Color.TRANSPARENT,7,AMBER)
        panel(r.grow(-1.),Color.TRANSPARENT,6,AMBER)
    if hits.has(hit) and hit not in ["line","specimen","time_badge"] and not hit.begins_with("slider"):return
    draw_circle(pointer,10.,Color("1b201caa"),true,-1,true)
    draw_arc(pointer,9.,0.,TAU,32,AMBER,2.,true)
    draw_circle(pointer,2.6,LINEN,true,-1,true)
