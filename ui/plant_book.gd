extends "res://ui/catalogue.gd"
const G:=preload("res://sim/garden.gd")
const ORDER:Array[int]=[8,12,0,22,10,26,27,28,29,30,7,5,1,2,3,6,31,32,4,9,11,13,14,15,16,17,18,19,20,21,23,24,25]
const NOTE_TITLES:=["Orchard Trinity","Shade Garden","Three Sisters","Berry Thicket","Pioneer Blast","First roots","In the basket","A dry spell","Wet feet","The first drink","A new stage","Many hands"]
const TASKS:=[
    "Plant broad bean and daikon beside the apple tree to the right beyond the gate. Both root circles must meet the apple’s.",
    "Plant lettuce within the reach of an apple tree. The lettuce is the crop that gets the boost.",
    "Let sweetcorn reach Leaves. Put a climbing bean within 1.45 m and grow squash close enough to shade the corn’s roots.",
    "Give a gooseberry bush two neighbours. Plant blackcurrant and comfrey within reach.",
    "Overlap white clover with daikon and dandelion. This group boosts growth alone.",
    "Pick a plant from the book. Aim at open ground and press E, or ask Nell to plant in Ponder.",
    "Aim at a mature crop with empty hands and press E. The established apple tree starts ready.",
    "Watch a young plant spend half an hour below its soil moisture target.",
    "Find a low spot where standing water holds a young plant back for half an hour.",
    "Wait for a stressed plant to start growing again. Try a hose on dry ground or let a pool drain.",
    "Help one of your plants reach its next growth stage. Use Shift + F from 1× for a long watch.",
    "Survey with G. In Ponder, choose a plant and click a site. Give Nell time to finish the job."
]
const RESULTS:=[
    "Your apple linked to a legume and a deep root. In this game that doubles its growth rate and adds two apples per harvest.",
    "Your lettuce grew inside an apple’s root circle. In the game it gains 50% growth and one extra unit. Real shade also depends on the canopy.",
    "A bean on maize grows 10% faster. Squash cover cuts soil drying by 15%. Keep both working until harvest for three extra corn units.",
    "Comfrey and blackcurrant linked with gooseberry. The model rewards the central bush with faster growth and two more berries.",
    "Clover, dandelion and daikon shared root space. Clover gains a growth bonus. Its harvest size stays the same.",
    "The first plant is in the ground. Its ring shows the space the game uses to check for companions.",
    "You gathered a crop. Annuals leave a gap. Perennials stay in place and can grow another crop.",
    "Growth paused for half an hour. The water held in this patch of soil was below the plant’s target.",
    "This site held too much standing water for half an hour. A pool and a damp root zone behave differently.",
    "Your plant is growing again. The soil now holds enough water and the surface pool is shallow enough.",
    "A plant reached a new stage. Its progress counts minutes with suitable water conditions.",
    "Nell travelled to the plot and planted for you. Give her a moment to catch her breath between beds."
]
const OUTSIDE:=[
    "Look below a fruit tree. How does the ground cover change between the trunk and the edge of the canopy?",
    "Compare the soil surface under a leafy canopy with a sunny patch after a hot day.",
    "Follow a climbing stem upwards. What holds it up? Look for broad leaves shading the soil below.",
    "Look along a hedge. Count the different heights at which leaves catch the light.",
    "Look at a gap beside a path. Which small plants are the first to cover bare ground?",
    "Compare a patch of bare earth with one beneath leaves after a shower.",
    "Watch a fruit tree for a season. Which branches bear fruit and which visitors arrive?",
    "Look for wilting at midday. Revisit the same leaves in the cool of the evening.",
    "After rain, follow the edge of a puddle. Where does the water linger longest?",
    "Find two surfaces drying after rain. Which stays dark longest? What else differs?",
    "Record a bud once a week. How many visits pass before it opens?",
    "Watch a garden through the day. Which jobs are people doing and which are insects doing?"
]
var specimen_view:=preload("res://render_3d/specimen.gd").new()
var field_text:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/valley_notes.json"))["crops"]
var favourites:=PackedInt32Array([8,20,10,0,12,22])
var selected:=8 # Broad bean, the first page of the orchard challenge.
var packet:=-1
var start_stage:=0
var site_valid:=false
var seed_hint:=""
const Prospect:=preload("res://sim/prospect.gd")
var prospect:Prospect
var preview_key:Key=KEY_NONE
var other_key:Key=KEY_NONE
var growing:=false
var examining:=false
var inset:=false
var growth_time:=0.
var ghost_kind:=-1
var gem:=Vector3.ZERO
var seed_stage:=5
var study:=false
var study_age:=5
var log_open:=false
var forest_open:=false
var entry:=0
var crop_focus:=-1
var can_sow:=false
var no_dig:=false

func needs_compost(i:int)->bool:
    return no_dig and state.water.treatment[i]!=state.water.patch.MULCH

func heap_label()->String:
    return str(state.compost_left())+" left" if state.mode==W.Mode.FARM else "unlimited"

func _ready() -> void:
    super()
    add_child(specimen_view)

func known_notes() -> int:
    var n:=0
    for i:int in 12:
        if state.garden.journal&(1<<i):n+=1
    return n

func tabs(o:Vector2) -> void:
    draw_rect(Rect2(Vector2.ZERO,size),Color("051918a6"))
    blocks.append(Rect2(Vector2.ZERO,size))
    plate(Rect2(o,Vector2(1070,658)),24)
    txt(o+Vector2(34,56),"Plant book",31,SNOW,display)
    button("nursery",Rect2(o+Vector2(209,23),Vector2(123,44)),"Beds",bed_book)
    button("pages",Rect2(o+Vector2(343,23),Vector2(126,44)),"Plants   ·   33",not log_open and not forest_open and not bed_book)
    button("forest",Rect2(o+Vector2(479,23),Vector2(171,44)),"Forest garden",forest_open)
    button("journal",Rect2(o+Vector2(660,23),Vector2(216,44)),"Field journal   %d / 12"%known_notes(),log_open)
    button("shut",Rect2(o+Vector2(889,23),Vector2(146,44)),"Close   Esc")
    draw_line(o+Vector2(33,85),o+Vector2(1036,85),EDGE,1.5)

func book_view() -> void:
    if study:
        field_study()
        return
    var o:=size*.5-Vector2(535,329)
    tabs(o)
    if bed_book:
        nursery_page(o)
        return
    if forest_open:
        forest_guide(o)
        return
    if log_open:
        notebook(o)
        return
    var g:=state.garden
    var card:=G.cards[selected]
    var page:=floori(ORDER.find(selected)/6.)
    var total:=0
    for amount:int in g.basket:total+=amount
    txt(o+Vector2(35,124),"COLLECTION",15,MINT,caps)
    txt(o+Vector2(190,124),"Basket   %d"%total,16,BRASS,bold)
    for i:int in 6:
        var index:=page*6+i
        if index>=ORDER.size():break
        var k:=ORDER[index]
        var r:=Rect2(o+Vector2(32,143+i*52),Vector2(262,45))
        button("crop_"+str(k),r,"",selected==k)
        var tone:=INK if k==selected else SNOW
        txt(r.position+Vector2(13,29),G.cards[k].title,17,tone,bold)
        if g.basket[k]:txt(r.position+Vector2(217,29),str(g.basket[k]),16,tone,bold)
    button("prev",Rect2(o+Vector2(32,465),Vector2(79,39)),"Prev")
    centre(o+Vector2(163,490),"%d / 6"%(page+1),17,BRASS)
    button("next",Rect2(o+Vector2(215,465),Vector2(79,39)),"Next")
    var pic:=o+Vector2(315,106)
    panel(Rect2(pic,Vector2(320,398)),Color("efe3bb"),17,BRASS)
    draw_circle(pic+Vector2(160,176),137.,Color("e5d4a4"),true,-1,true)
    draw_arc(pic+Vector2(160,176),145.,0.,TAU,90,Color("b9ac7b"),1.4,true)
    draw_texture_rect(specimen_view.get_texture(),Rect2(pic+Vector2(0,16),Vector2(320,320)),false)
    hits["study"]=Rect2(pic+Vector2(0,46),Vector2(320,352))
    button("favourite",Rect2(pic+Vector2(18,6),Vector2(284,36)),("Remove from wheel" if selected in favourites else "Add to plant wheel"),selected in favourites,false,16)
    centre(pic+Vector2(160,348),G.STRATA[card.band]+"   ·   "+("Perennial" if card.perennial else "Annual"),17,INK)
    centre(pic+Vector2(160,377),"Root radius   %.2f m"%card.radius,16,Color("625636"))
    var a:=o+Vector2(664,139)
    txt(a,card.title,30,SNOW,display)
    txt(a+Vector2(1,40),"IDEAL CONDITIONS  ·  IN GAME",14,BRASS,caps)
    txt(a+Vector2(1,74),card.labels[5]+"   ·   "+date_label(card,5),18,PALE)
    txt(a+Vector2(1,104),"Soil target   %.1f mm or more"%(card.minimum*.001),18,PALE)
    txt(a+Vector2(1,134),"Harvest   %d units"%card.units if card.units else "Habitat plant   ·   No crop",18,PALE)
    txt(a+Vector2(1,179),"SPOT IT OUTSIDE",14,MINT,caps)
    var field:Array=field_text[card.id]
    draw_multiline_string(ui,a+Vector2(0,207),str(field[0]),HORIZONTAL_ALIGNMENT_LEFT,362.,16,2,SNOW)
    draw_multiline_string(ui,a+Vector2(0,249),str(field[1]),HORIZONTAL_ALIGNMENT_LEFT,362.,16,2,MINT)
    if state.mode!=W.Mode.FARM:
        button("stage",Rect2(o+Vector2(664,400),Vector2(368,38)),"Stage %d   ·   %s    ▸"%[start_stage,card.labels[start_stage]])
    else:txt(o+Vector2(664,433),"Z this patch    X ideal    ·    Click model for 3D",15,MINT,bold)
    button("carry",Rect2(o+Vector2(664,452),Vector2(174,52)),("Plan" if cam.overhead() else ("Take seed" if start_stage==0 else "Take plant"))+"     E",true)
    button("carry_mulch",Rect2(o+Vector2(848,452),Vector2(184,52)),"No-dig  ·  "+heap_label(),false,false,16)
    panel(Rect2(o+Vector2(32,527),Vector2(1003,103)),TILE,15)
    var group:=-1
    for j:int in 5:
        if card.id in G.GROUPS[j]:
            group=j
            break
    if hits["carry_mulch"].has_point(pointer):
        txt(o+Vector2(53,564),"No-dig   ·   one compost portion per new bed",20,BRASS,bold)
        txt(o+Vector2(53,600),"Cover grass with card and compost. Leave a planting hole. Fresh supply in March.",17,SNOW)
    elif card.id=="broad_bean":
        txt(o+Vector2(53,564),"Broad beans   ·   leave a sunny gap",20,BRASS,bold)
        txt(o+Vector2(53,600),"Try clover at the edge. The Orchard Trinity bonus goes to the apple.",18,SNOW)
    elif group==2:
        txt(o+Vector2(53,565),"Three Sisters   ·   give the corn a head start",20,BRASS,bold)
        txt(o+Vector2(53,602),"Bean on corn +10% growth   ·   Squash −15% drying   ·   Together +3 corn",17,SNOW)
    elif group>=0:
        var group_name:String=G.NAMES[group]
        txt(o+Vector2(53,565),group_name+"    ·    %.1f× growth    ·    +%d harvest"%[G.MULT[group]*.1,G.BONUS[group]],20,BRASS,bold)
        var label:=PackedStringArray()
        for species:String in G.GROUPS[group]:label.append(G.cards[G.ids[species]].title)
        txt(o+Vector2(53,602),"   +   ".join(label),19,SNOW)
    else:
        txt(o+Vector2(53,565),"Try two planting sites",21,BRASS,bold)
        txt(o+Vector2(53,602),"Compare the growth of a plant on a slope with one in a hollow.",18,SNOW)
    button("challenge",Rect2(o+Vector2(841,558),Vector2(172,42)),"View challenge")

func notebook(o:Vector2) -> void:
    var got:=bool(state.garden.journal&(1<<entry))
    for i:int in 12:
        var r:=Rect2(o+Vector2(32+327*(i%3),110+56*floori(i/3.)),Vector2(315,46))
        button("note_"+str(i),r,"",i==entry)
        var done:=state.garden.journal&(1<<i)
        var tone:=INK if entry==i else (MINT if done else PALE)
        txt(r.position+Vector2(15,30),"●" if done else "%02d"%(i+1),17,tone,bold)
        txt(r.position+Vector2(53,30),str(NOTE_TITLES[i]),18,tone,bold)
    panel(Rect2(o+Vector2(32,352),Vector2(1003,274)),TILE,16)
    txt(o+Vector2(57,394),str(NOTE_TITLES[entry]),29,SNOW,display)
    txt(o+Vector2(60,427),"RECORDED" if got else "TRY THIS",15,BRASS,caps)
    draw_multiline_string(ui,o+Vector2(59,459),str(RESULTS[entry] if got else TASKS[entry]),HORIZONTAL_ALIGNMENT_LEFT,448.,19,-1,SNOW)
    txt(o+Vector2(546,427),"SPOT IT OUTSIDE" if got else "FIELD NOTE",15,MINT,caps)
    var note:=str(OUTSIDE[entry]) if got else "Complete this challenge to reveal an observation to try on your next walk."
    draw_multiline_string(ui,o+Vector2(545,459),note,HORIZONTAL_ALIGNMENT_LEFT,445.,19,-1,PALE)
    if entry<5:
        var members:Array=G.GROUPS[entry]
        for i:int in members.size():
            var k:=G.ids[members[i]]
            button("crop_"+str(k),Rect2(o+Vector2(56+252*i,558),Vector2(240,43)),G.cards[k].title)
        txt(o+Vector2(835,586),"+1 trial hour" if not got else "Hour earned",18,BRASS,bold)
    else:button("browse",Rect2(o+Vector2(56,558),Vector2(225,43)),"Browse plants")

func plant_summary() -> Array[String]:
    var g:=state.garden
    if packet>=0:
        var prompt:="Click / E   Plant    Z   Here    X   Ideal    Q   Stow"
        if state.is_pot(packet,start_stage):
            return ["Mabel’s cabbage   ·   %d pots"%state.pots_free(),prompt if can_sow else seed_hint]
        return [G.cards[packet].title,prompt if can_sow else seed_hint]
    if crop_focus>=0:
        var i:=crop_focus
        var label:=g.card(i).title+"   ·   "+g.card(i).labels[g.stage(i)]
        var detail:=g.status(i,state.water,state.minute)
        if g.guild[i]>=0:detail=G.NAMES[g.guild[i]]+"   ·   "+detail
        if g.stage(i)<5 and g.guild[i]<0:detail+="   ·   %d%%"%g.progress(i)
        if i>0 and g.stage(i)<5:detail+="   ·   Z   Outlook"
        if g.stage(i)==5 and g.yield_count(i)>0:
            label="E   Harvest "+g.card(i).title
            if i==0:label="E   Pick apples"
        if i>0 and g.card(i).is_tree:
            var days:=floori((state.minute-g.planted_at[i])/1440.)
            label+="   ·   %d d"%days if days<365 else "   ·   %.1f yr"%(days/365.)
        return [label,detail]
    return ["",""]

func date_label(card:G.Card,k:int) -> String:
    var target:=card.estimate(state.minute,k)
    var days:=floori(target/1440.)-floori(state.minute/1440.)
    var date:=W.stamp(target).split("   ")[0]
    if days>=365:return "%s   %.1f yr"%[date,days/365.]
    return "%s   +%dd"%[date,days] if days>0 else date

# Show the most relevant cluster only. One labelled chip per member,
# suspended above the canopy and nudged apart in screen space.
func guild_links()->void:
    var g:=state.garden
    var focus:=cam.aim if cam.kind==Camera.Kind.LENS else aim_point
    var anchor:=-1
    var distance:=16.
    for i:int in g.sites.size():
        if g.guild[i]<0:continue
        var d:=g.sites[i].distance_squared_to(focus)
        if d<distance:
            anchor=i
            distance=d
    if anchor<0:return
    var members:Array[int]=[anchor]
    for species:String in G.GROUPS[g.guild[anchor]]:
        if species==g.card(anchor).id:continue
        var chosen:=-1
        var best:=INF
        for j:int in g.sites.size():
            if g.card(j).id!=species or not g.stage(j):continue
            var d:=g.sites[anchor].distance_squared_to(g.sites[j])
            if d<best:best=d;chosen=j
        if chosen>=0:members.append(chosen)
    var origin:=cam.unproject_position(V.point(g.sites[anchor],.18))
    var boxes:Array[Rect2]=[]
    for i:int in members:
        var p:=g.sites[i]
        var point:=V.point(p,.17+state.water.offset(p))
        if cam.is_position_behind(point):continue
        var screen:=cam.unproject_position(point)
        if screen.x<280 or screen.x>size.x-277 or screen.y<119 or screen.y>size.y-126:continue
        var gain:=g.benefit(i)
        if gain=="":gain="Linked roots"
        var text_value:=g.card(i).title+"   ·   "+gain
        var width:=bold.get_string_size(text_value,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+28
        var top:=screen.y-77.-(114. if i==anchor else 0.)
        var left:=screen.x-width*.5
        if i!=anchor:left+=(-.57 if screen.x<origin.x else .57)*width
        var margin_x:=400. if cam.kind==Camera.Kind.LENS else 281.
        var r:=Rect2(clampf(left,margin_x,size.x-277.-width),maxf(128.,top),width,33.)
        for other:Rect2 in boxes:
            if r.grow(4.).intersects(other):r.position.y=other.end.y+7.
        if r.end.y>size.y-120.:continue
        boxes.append(r)
        var hue:=BRASS if i==anchor else MINT
        draw_line(screen,r.get_center(),NIGHT,4.,true)
        draw_line(screen,r.get_center(),hue,1.7,true)
        draw_circle(screen,4.,hue,true,-1.,true)
        panel(r,NIGHT,9,hue)
        centre(r.get_center()+Vector2(0,5),text_value,15,hue,bold)

## Show what the farmer is pointing at before committing a seed. Conditions here are a
## forecast. The gardener can still walk away without planting.
func rotor_cell(i:int,tint:Color,active:bool)->void:
    var half:=2. if i>=V.COUNT else .5
    var centre_point:=W.plan_position(i)
    var points:=PackedVector2Array()
    for corner:Vector2 in [Vector2(-1,-1),Vector2(1,-1),Vector2.ONE,Vector2(-1,1)]:
        var place:=centre_point+corner*half
        var raised:=V.point(place,state.water.offset(place)+.10)
        if cam.is_position_behind(raised):return
        points.append(cam.unproject_position(raised))
    draw_colored_polygon(points,Color(tint,.28 if active else .14))
    points.append(points[0])
    draw_polyline(points,tint,2.6 if active else 1.4,true)

func planting_overlay() -> void:
    if not growing and ghost_kind<0:
        if cam.kind==Camera.Kind.LENS and cam.optic==Camera.Optic.GUILD and cam.sample_hit:guild_links()
        elif cam.kind==Camera.Kind.PLAN and not plain and layer==2 and (state.mode!=W.Mode.FARM or state.survey[V.cell(aim_point)]>0):guild_links()
    if cam.overhead() and cam.view>.96:
        if cam.kind==Camera.Kind.PLAN and brush==4 and site_valid and not clock.confirm:
            var id:=V.cell(aim_point) if V.Reach.plot(aim_point) else W.wheat_cell(aim_point)
            if id>=0:
                var clear:=not state.ings.tilled[id-V.COUNT] if id>=V.COUNT else state.practicable(id) and state.known_plot(id,4)
                rotor_cell(id,MINT if clear else Color("ee9673"),true)
        var index:=0
        for job:int in state.orders:
            index+=1
            var cell:=W.order_cell(job)
            var place:=W.plan_position(cell)
            var top:=V.point(place,state.water.offset(place)+.24)
            if cam.is_position_behind(top):continue
            var at:=cam.unproject_position(top)
            if at.y<85. or at.y>size.y-(270 if clock.testing else 135):continue
            if W.order_tool(job)==4:rotor_cell(cell,BRASS,false)
            var tint:=BRASS if index==1 else PALE
            var radius:=14. if index<100 else 18.
            draw_circle(at,radius,NIGHT,true,-1,true)
            draw_circle(at,radius,tint,false,1.7,true)
            centre(at+Vector2(0,5),str(index),14,tint)
        if (clock.testing or state.live_actor) and (following or index>0):
            var actor:=state.player if state.live_actor==1 else state.helper
            var pos:=V.point(actor,2.45+state.water.offset(actor))
            var dot_at:=cam.unproject_position(pos)
            if not cam.is_position_behind(pos) and dot_at.y>=120. and dot_at.y<size.y-285:
                var label:="Farmer" if state.live_actor==1 else "Nell"
                if not state.orders.is_empty() and state.duty>0:
                    var work:=W.order_tool(state.orders[0])
                    label+="   ·   "+("Spreading" if work==G.SPREAD else ("Planting" if work>=6 else W.TOOLS[work]))
                var width:=bold.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+28.
                panel(Rect2(dot_at-Vector2(width*.5,26),Vector2(width,27)),NIGHT,13)
                centre(dot_at-Vector2(0,7),label,16,MINT)
                draw_colored_polygon(PackedVector2Array([dot_at-Vector2(5,0),dot_at+Vector2(5,0),dot_at+Vector2(0,6)]),MINT)
    if examining:
        if not cam.is_position_behind(gem):outlook_panel(cam.unproject_position(gem))
        return
    if ghost_kind<0 or cam.is_position_behind(gem):return
    var pt:=cam.unproject_position(gem)
    if can_sow:
        plant_section(pt)
        var pulse:=sin(Time.get_ticks_msec()*.004)*.5+.5
        var shine:=pt+Vector2(9,-11) if not cam.overhead() else pt+Vector2(6,-7)
        for i:int in range(6,0,-1):
            draw_circle(pt,(4.+pulse)*i,Color(BRASS,.045),true,-1,true)
        var star:=PackedVector2Array()
        for i:int in 8:
            var d:=Vector2.from_angle(i*PI*.25)
            star.append(shine+d*(2.2 if i%2 else 6.+pulse*5.))
        draw_colored_polygon(star,Color("fff9bc"))
    if not growing:return
    outlook_panel(pt)

## Display stage dates for the preview. To change how the estimate is made, look in
## sim/prospect.gd.
func growth_dates() -> String:
    var k:=seed_stage
    var ideal:=preview_key==KEY_X
    var a:=prospect.best[k] if ideal else prospect.early[k]
    var b:=prospect.best[k] if ideal else prospect.late[k]
    if not ideal and prospect.at_risk(k):
        if a<0 or a>prospect.season_end:return "Unlikely this season"
        return "From "+W.stamp(a).split("   ")[0]+"   ·   At risk"
    if a<0:return "Growth may stall"
    var month_a:=W.stamp(a).split("   ")[0]
    var month_b:=W.stamp(b).split("   ")[0] if b>=0 else ""
    if k==prospect.first:return month_a+"    ·    Today"
    if b<0:return "From "+month_a+"   ·   May stall"
    var days_a:=floori(a/1440.)-floori(prospect.origin/1440.)
    var days_b:=floori(b/1440.)-floori(prospect.origin/1440.)
    if days_b>=365:
        if ideal:return "%s   ·   %.1f years"%[month_a,days_a/365.]
        return "%s – %s   ·   %.1f–%.1f yr"%[month_a,month_b,days_a/365.,days_b/365.]
    if days_a==days_b:return "%s   ·   %d days"%[month_a,days_a]
    return "%s – %s   ·   %d–%d days"%[month_a,month_b,days_a,days_b]

func outlook_panel(pt:Vector2) -> void:
    var ideal:=preview_key==KEY_X
    var accent:=BRASS if ideal else MINT
    var x:=clampf(pt.x+(90. if pt.x<size.x*.5 else -442.),280.,size.x-627.)
    var lift:=177. if inset else 0.
    var y:=clampf(pt.y-185.,100.+lift,size.y-(484. if clock.testing else 356.))
    var o:=Vector2(x,y)
    panel(Rect2(o-Vector2(0,lift),Vector2(352,(207 if ideal else 231)+lift)),Color("0b2426f4"),18,Color(accent,.78))
    if inset:
        var c:=o+Vector2(176,-81)
        draw_circle(c,77.,Color("eadfbf"),true,-1,true)
        draw_circle(c,80.,Color(accent,.55),false,1.3,true)
        draw_texture_rect(specimen_view.get_texture(),Rect2(c-Vector2(86,86),Vector2(172,172)),false)
        draw_circle(c+Vector2(0,65),5,BRASS,true,-1,true)
    txt(o+Vector2(20,27),"X    IDEAL SITE" if ideal else "Z    ESTIMATE",15,accent,caps)
    txt(o+Vector2(168,27),"Z   Compare here" if ideal else "X   Compare ideal",15,PALE,bold,HORIZONTAL_ALIGNMENT_RIGHT,164.)
    var card:=state.garden.card(crop_focus) if examining else G.cards[ghost_kind]
    txt(o+Vector2(19,61),card.labels[seed_stage],26,SNOW,display)
    txt(o+Vector2(20,88),growth_dates(),17,BRASS,bold)
    draw_line(o+Vector2(25,111),o+Vector2(325,111),Color(accent,.35),2.,true)
    var phase:=clampf(prospect.phase_start+(growth_time-.45)/1.12,prospect.phase_start,5.)
    draw_line(o+Vector2(25,111),o+Vector2(25.+60.*phase,111),accent,2.4,true)
    for i:int in 6:
        draw_circle(o+Vector2(25+60*i,111),6. if i==seed_stage else 3.5,BRASS if i==seed_stage else (accent if i<seed_stage else DIM),true,-1,true)
    txt(o+Vector2(20,142),"Loam  ·  Open sun  ·  Sheltered" if ideal else prospect.location,16,SNOW,bold)
    txt(o+Vector2(20,166),"Free drainage  ·  Steady moisture" if ideal else prospect.roots,16,PALE)
    var note:="Best case from today" if ideal else prospect.advice
    if not ideal and prospect.at_risk(seed_stage):note="Harvest at risk" if examining else "Try another spot or planting date"
    txt(o+Vector2(20,190),note,15,accent)
    if not ideal:
        var rate:=prospect.young_rate if seed_stage<2 else prospect.settled_rate
        var cause:=prospect.bed_name+"   ·   "+("Clear roots" if rate>=.97 else "Root competition" if prospect.bed_name=="Meadow grass" else "Root restriction")
        if card.id=="climbing_bean":cause="Climbs corn   ·   +10% growth" if state.garden.support(prospect.planted)>=0 else "Trailing   ·   no tall corn nearby"
        var cell:=V.cell(prospect.planted)
        if state.garden.soil.factor(cell,card.id)<1.:cause=state.garden.soil.limit_note(cell,card.id)
        txt(o+Vector2(20,214),cause,15,BRASS)

func study_command(id:String) -> void:
    match id:
        "study","book_back":
            study=id=="study"
            study_age=5
            specimen_view.study_mode(study)
            hits.clear()
        "spin":specimen_view.spinning=not specimen_view.spinning
        "closer":specimen_view.zoom_to(specimen_view.magnification*1.28)
        "further":specimen_view.zoom_to(specimen_view.magnification/1.28)
        "fit":specimen_view.zoom_to(1.)
        _:
            if id.begins_with("age"):
                study_age=clampi(id.trim_prefix("age").to_int(),1,5)
                specimen_view.study_stage(study_age)

func field_study() -> void:
    var card:=G.cards[selected]
    var o:=size*.5-Vector2(565,365)
    var pic:=o+Vector2(24,24)
    var right:=o+Vector2(710,0)
    draw_rect(Rect2(Vector2.ZERO,size),Color("061b1ac4"))
    plate(Rect2(o,Vector2(1130,730)),25)
    panel(Rect2(pic,Vector2(652,682)),Color("f1e7c8"),17,BRASS)
    var c:=pic+Vector2(326,313)
    for i:int in range(12,0,-1):
        draw_circle(c,24.*i,Color("a4833b08"),true,-1,true)
    draw_circle(c,289,Color("bda472"),false,1.3,true)
    var box:=Rect2(pic+Vector2(0,1),Vector2(652,616))
    hits["specimen"]=box
    draw_texture_rect(specimen_view.get_texture(),Rect2(pic+Vector2(18,1),Vector2(616,616)),false)
    var cm:=maxi(1,roundi(100.*specimen_view.height_m))
    panel(Rect2(pic+Vector2(16,17),Vector2(167,35)),Color("112d2be8"),15)
    centre(pic+Vector2(99,40),"Model   ·   ~%d cm"%cm,16,SNOW)
    var controls:=pic+Vector2(16,625)
    button("spin",Rect2(controls,Vector2(124,40)),"Pause turn" if specimen_view.spinning else "Auto turn",false,false,16)
    txt(controls+Vector2(141,26),"Drag to turn   ·   Scroll to zoom",16,INK,bold)
    button("further",Rect2(controls+Vector2(412,0),Vector2(50,40)),"−",false,false,22)
    button("fit",Rect2(controls+Vector2(469,0),Vector2(94,40)),"Fit  %.1f×"%specimen_view.magnification,false,false,16)
    button("closer",Rect2(controls+Vector2(570,0),Vector2(50,40)),"+",false,false,22)
    txt(right+Vector2(0,54),"PLANT STUDY     /     %02d"%[selected+1],15,BRASS,caps)
    button("book_back",Rect2(right+Vector2(251,25),Vector2(141,43)),"Back   Esc")
    txt(right+Vector2(0,118),card.title,31 if card.title.length()<19 else 25,SNOW,display)
    var sow:=W.stamp(state.minute).split("   ")[0]
    txt(right+Vector2(0,161),"Planted "+sow+"   ·   "+("Perennial" if card.perennial else "Annual"),19,MINT,bold)
    draw_line(right+Vector2(0,187),right+Vector2(390,187),EDGE,1.5)
    txt(right+Vector2(0,222),"GROWTH STAGE",14,BRASS,caps)
    txt(right+Vector2(230,222),"ESTIMATED DATE",14,BRASS,caps)
    for i:int in range(1,6):
        var a:=right+Vector2(0,240+55*(i-1))
        var active:=study_age==i
        button("age"+str(i),Rect2(a,Vector2(391,47)),"",active)
        txt(a+Vector2(16,30),card.labels[i],19,INK if active else SNOW,bold)
        txt(a+Vector2(190,30),date_label(card,i),18,INK if active else MINT,ui,HORIZONTAL_ALIGNMENT_RIGHT,181)
    var hint:="Ideal site with steady water. Hold Z on the farm for local timing."
    if card.season=="warm":hint="Warm crops pause in winter. Frost can damage emerging leaves."
    if card.id=="broad_bean" and W.Season.month(state.minute) in [8,9,10]:hint="In a sheltered bed, autumn shoots can overwinter and crop in early summer."
    draw_multiline_string(ui,right+Vector2(0,549),hint,HORIZONTAL_ALIGNMENT_LEFT,390,18,-1,PALE)
    draw_line(right+Vector2(0,597),right+Vector2(390,597),EDGE,1.5)
    draw_multiline_string(ui,right+Vector2(0,630),card.observe,HORIZONTAL_ALIGNMENT_LEFT,390,19,-1,MINT)

# A deliberately short route into the full catalogue. Heights and radii
# belong to the same cards that create the 3D plants and root circles.
const DESIGNS:Array[Array]=[
    ["Orchard edge","apple","blackcurrant","alpine_strawberry","Start by the old apple. Try the currant at the edge of its crown and strawberries in the gap. Compare with open ground."],
    ["A spring woodland","damson","gooseberry","wild_garlic","Try low spring growth under a deciduous crown. Leave space to reach the berries. Garlic is a seasonal cover."],
    ["Hedgerow flowers","hawthorn","hazel","white_clover","Give the hazel room to spread. Put clover on the bright side of the hedge and watch pollinator activity in the almanac."],
    ["The sunny side","apple","broad_bean","daikon","Try the original Orchard Trinity. Keep the bean outside deep shade while its root circle still meets the apple. A root crop leaves bare ground after harvest."]
]
var design:=0
const LEAVES:Array[Color]=[Color("44644a"),Color("8a9a54"),Color("a86436")]

func section_tree(p:Vector2,h:float,w:float,index:int,id:String)->void:
    # A plate drawn to the same metre scale as the printed heights.
    # Keep the highest tip exactly on its measurement. The silhouette
    # varies gently over a crown, while low herbs form a spreading clump.
    var wood:=Color("68472e")
    var tone:=LEAVES[index]
    var breadth:=clampf(w,9.,109.)
    if index==2 or id=="broad_bean":
        # A loose patch of leaves, or three upright bean stalks.
        var bean:=id=="broad_bean"
        var count:=3 if bean else 7
        for n:int in count:
            var spread:=n*2./(count-1)-1.
            var tip:=p+Vector2(spread*breadth*.81,-h*(1.-.31*absf(spread)))
            var start:=p+Vector2(spread*breadth*.53,0.)
            Pencil.trace(self,[start,tip],MOSS_LEAF,1.8,n)
            for j:int in (4 if bean else 2):
                var q:=tip.lerp(start,.2+j*.17)
                var side:=1. if (j+n)%2 else -1.
                var d:=Vector2(side*minf(h*.24,10.),-minf(h*.18,4.))
                draw_line(q,q+d,tone,minf(4.,h*.22),true)
        return
    var flank:=minf(h*(.32 if index==0 else .43),breadth*.94)
    var mass:=PackedVector2Array()
    for n:int in 85:
        var t:=TAU*n/84.
        var tooth:=.90+.054*cos(t*11.)+.046*cos(t*29.)+.04*sin(t*7.)
        mass.append(p+Vector2(sin(t)*breadth*tooth,-h+flank*(1.-cos(t)*tooth)))
    draw_colored_polygon(mass,Color(tone,.19))
    Pencil.trace(self,mass,tone,2.25,index)
    if index==0:
        Pencil.trace(self,[p,p+Vector2(-4,-h*.21),p+Vector2(2,-h*.45),p+Vector2(-4,-h*.64)],wood,6.7,index)
    for j:int in 8:
        var x:=(j-3.5)/3.5
        var top:=p+Vector2(x*breadth*.78,-h+flank*(.37+.7*absf(x)+.16*sin(j*4.)))
        var base:=p+Vector2(0,-h*(.55-.24*absf(x)+.08*sin(j*6.9))) if index==0 else p+Vector2(x*6,0.)
        var elbow:=top.lerp(base,.49)+Vector2(x*breadth*.09,flank*.13*sin(j*4.))
        Pencil.trace(self,[base,elbow],wood,clampf(breadth*.029,1.35,3.1),j+7)
        var twig:=elbow.lerp(top,.46)+Vector2(-5*sin(j*2.),0)
        Pencil.trace(self,[elbow,twig,top],wood,1.8,j+7)
        Pencil.trace(self,[twig,top+Vector2(-x*breadth*.20,flank*.15)],tone,1.5,j)
        for k:int in 4:
            var leaf_tip:=top+Vector2.from_angle(j*.9+k*2.2)*flank*.14
            draw_line(leaf_tip,leaf_tip+Vector2(3.,-3.),tone,2.2,true)
        if j%2==0 and id in ["apple","damson","hawthorn","blackcurrant","gooseberry"]:
            var accent:=Color("523154") if id in ["damson","blackcurrant"] else (FOX_RED if id!="gooseberry" else MOSS_LEAF)
            Pencil.dot(self,top+Vector2(1,4),accent,clampf(breadth*.043,1.5,4.))
    # Short oblique pencil strokes build up shadow on the lower foliage.
    for j:int in 39:
        var x:=(j-19.)/20.
        var depth:=sqrt(1.-x*x)*flank
        var q:=p+Vector2(x*breadth,-h+flank+depth*.82)
        var d:=depth*(.6+.45*sin(j*7.1))
        draw_line(q,q+Vector2(d*.23,-d),Color(tone,.63),1.65,true)

const MOSS_LEAF:=Color("455b3c")
const FOX_RED:=Color("aa4329")
func forest_guide(o:Vector2)->void:
    var mix:=DESIGNS[design]
    var page:=o+Vector2(32,108)
    panel(Rect2(page,Vector2(486,415)),LINEN,12,GILT)
    txt(page+Vector2(24,40),"MATURE HEIGHT    /    METRES",14,ETCH,caps)
    for tick:int in 6:
        var p:=page+Vector2(39,352-tick*55)
        Pencil.trace(self,[p,p+Vector2(12,0)],ETCH,1.65,tick)
        txt(p+Vector2(-22,5),str(tick),14,ETCH,bold)
    Pencil.trace(self,[page+Vector2(39,352),page+Vector2(460,352)],ETCH,2.9,42)
    var info:=o+Vector2(550,108)
    txt(info+Vector2(0,27),str(mix[0]),32,SNOW,display)
    for i:int in 3:
        var id:String=mix[i+1]
        var card:=G.cards[G.ids[id]]
        var at:=page+Vector2(157+i*125,351)
        section_tree(at,card.height*55.,card.radius*51.,i,card.id)
        draw_circle(at,4.,ETCH,true,-1.,true)
        centre(at+Vector2(0,34),str(i+1),19,ETCH,bold)
        var r:=info+Vector2(0,52+i*80)
        button("mix_pick"+str(i),Rect2(r,Vector2(483,69)),"")
        txt(r+Vector2(16,27),str(i+1)+"    "+G.STRATA[i].to_upper(),14,BRASS,caps)
        txt(r+Vector2(15,53),card.title,20,SNOW,bold)
        txt(r+Vector2(337,43),"%.2f m    →"%card.height,19,MINT,bold)
    draw_multiline_string(ui,info+Vector2(0,320),str(mix[4]),HORIZONTAL_ALIGNMENT_LEFT,475.,18,5,PALE)
    button("mix_prev",Rect2(o+Vector2(32,555),Vector2(111,46)),"Previous")
    centre(o+Vector2(202,584),"%d / %d"%[design+1,DESIGNS.size()],18,BRASS)
    button("mix_next",Rect2(o+Vector2(256,555),Vector2(111,46)),"Next")
    draw_multiline_string(ui,o+Vector2(418,569),"Choose a plant to open its card. Aim on the farm to see the three layers at that spot. Try one change at a time.",HORIZONTAL_ALIGNMENT_LEFT,610.,19,3,MINT)

# A five-sprout judgement of this bed if watered. Keep passing weather
# separate, so a dry morning doesn't turn every possible site red. Read
# the same seasonal, soil and root terms as Z. Never run a year per frame.
func sprout(at:Vector2,colour:Color)->void:
    draw_line(at,at+Vector2(0,-12),colour,2.,true)
    for side:float in [-1.,1.]:
        var joint:=at+Vector2(0,-7 if side<0 else -11)
        var tip:=joint+Vector2(10.*side,-7)
        draw_colored_polygon(PackedVector2Array([joint,joint+Vector2(2.*side,-5),tip,joint+Vector2(7.*side,-1)]),colour)
    draw_line(at+Vector2(-5,1),at+Vector2(5,1),colour,1.7,true)

func plant_section(pt:Vector2)->void:
    if growing or cam.kind==Camera.Kind.LENS:return
    var g:=state.garden
    var card:=G.cards[ghost_kind]
    var plan:=g.profile(card,aim_point)
    var live:=g.profile(card,aim_point,-1,false)
    var f:=state.water
    var site:=f.patch
    var i:=V.cell(aim_point)
    var method:=site.MULCH if no_dig else f.treatment[i]
    var initial:=G.initial_stage(brush) if cam.overhead() else start_stage
    var start_rate:=site.bed_rate(i,method,card,initial<2)
    var score:=site.potential(i,f.intake(i),card)*start_rate*(1.+.01*live.change)
    score*=g.soil.factor(i,card.id)
    var grade:=1+int(score>=.36)+int(score>=.56)+int(score>=.71)+int(score>=.84)
    var tint:=Color("ffab87") if grade<=2 else (BRASS if grade==3 else Color("bde3a2"))
    var verdict:=str(["","Poor","Tough","Fair","Good","Strong"][grade])
    var bed:=site.bed_name(i,method)
    var why:="Roots have room to spread."
    if site.ground[i]==site.PATH:why="Stones and hard soil restrict roots."
    elif method==site.MULCH:why="Fewer weeds. Moisture lasts longer."
    elif method==4:why="Loose soil. Less grass to fight."
    elif method in [1,2,3]:why="Fewer weeds in the prepared soil."
    elif site.ground[i]==site.TURF and card.id!="grass":why="Grass competes for water and space."
    elif site.ground[i]==site.BANK:why="Slow drainage. Watch for puddles."
    var advice:="Clear of close neighbours."
    var margin:=g.margin(aim_point) if g.rules.values[g.rules.WILDLIFE] and card.id in G.Web.TENDER else 0
    if plan.crowded:advice=plan.partner+" too close. Move out."
    elif plan.shaded and card.id in G.OPEN_SUN:advice=plan.canopy+" casts shade. Try the edge."
    elif card.id=="climbing_bean":advice="Corn in reach · +10% growth" if g.support(aim_point)>=0 else "No support. Let corn leaf out first."
    elif card.id=="squash":advice="Leaves cover soil · −15% drying."
    elif card.id=="sweetcorn":advice="Support beans once leaves open."
    elif card.id=="winter_cabbage" and margin&1:advice="Scent may confuse leaf beetles."
    elif card.id=="winter_cabbage" and state.holding.wall and aim_point.distance_to(state.holding.WALL)<5. and g.rules.values[g.rules.WILDLIFE]:advice="Warm wall · lizards hunt by day."
    elif card.id in G.Web.TENDER and state.holding.pond and aim_point.distance_to(state.holding.POOL)<6. and g.rules.values[g.rules.WILDLIFE]:advice="Pond · frogs hunt slugs at night."
    elif margin&2 and card.id in G.Web.TENDER and state.holding.S.month(state.minute) in [3,4,5,6,7,8]:advice="Flowers may draw aphid hunters."
    elif plan.flowers!="" and g.rules.values[g.rules.WILDLIFE]>0:
        advice=plan.flowers+" may draw bees at bloom."
    elif plan.change>0:advice="Low cover and shelter help here."
    elif card.id=="broad_bean" and g.rules.values[g.rules.WILDLIFE]>0:advice="Try clover at the edge for bees."
    elif plan.mask==7:advice="Three layers within reach."
    if g.soil.factor(i,card.id)<1.:advice=g.soil.limit_note(i,card.id)
    var status:="Roots moist"
    var air:=f.climate.at(state.minute,f.weather_seed)
    if f.surface[i]>card.maximum:status="Waterlogged"
    elif air.temp<=0.:status="Frost"
    elif G.Season.factor(card.season,state.minute)==0:status="Dormant"
    elif f.absorbed[i]<card.minimum:status="Dry · needs rain"
    var pos:=Vector2(28,155) if not cam.overhead() else Vector2(291,170)
    # Flip across the map when the pointer would cover the advice.
    if cam.overhead() and pt.x<pos.x+411:pos.x=size.x-646
    panel(Rect2(pos,Vector2(361,345)),NIGHT,13,GILT)
    txt(pos+Vector2(19,30),"SEEDBED    /    "+card.title.to_upper(),13,BRASS,caps,HORIZONTAL_ALIGNMENT_LEFT,327.)
    txt(pos+Vector2(18,70),bed,27,SNOW,display)
    for j:int in 5:sprout(pos+Vector2(31+29*j,106),tint if j<grade else EDGE)
    txt(pos+Vector2(186,104),verdict+" start",19,tint,bold)
    txt(pos+Vector2(19,137),why,17,PALE)
    draw_line(pos+Vector2(18,152),pos+Vector2(342,152),EDGE,1.)
    txt(pos+Vector2(19,177),site.light(i)+"    ·    "+status,17,BRASS,bold)
    txt(pos+Vector2(19,205),advice,16,SNOW,ui,HORIZONTAL_ALIGNMENT_LEFT,327.)
    for j:int in 3:
        var p:=pos+Vector2(24+107*j,232)
        var present:=bool(plan.mask&(1<<j))
        draw_circle(p,5.,BRASS if j==card.band else (MINT if present else DIM),present,-1. if present else 1.3,true)
        txt(p+Vector2(11,5),str(["Canopy","Mid layer","Ground"][j]),15,BRASS if j==card.band else (MINT if present else DIM))
    draw_line(pos+Vector2(18,252),pos+Vector2(342,252),EDGE,1.)
    var hint:="Direct   ·   Try no-dig"
    if method==site.MULCH:hint="New bed   ·   1 compost" if needs_compost(i) else "Reuse bed   ·   No cost"
    elif method>0:hint="Prepared   ·   No compost"
    var toggle:=north_key()+"  Plants" if pad_active else bindings.key_name(bindings.primary(Bindings.KEYBOARD,KEY_6))+"  Switch"
    txt(pos+Vector2(19,278),hint,16,MINT,bold)
    txt(pos+Vector2(237,278),toggle,15,BRASS,bold,HORIZONTAL_ALIGNMENT_RIGHT,104.)
    txt(pos+Vector2(19,299),"Compost   ·   "+heap_label()+"    /    refills in March" if state.mode==W.Mode.FARM else "Unlimited compost",14,DIM)
    txt(pos+Vector2(19,328),g.soil.reading(i)+"   /   100",16,BRASS,bold)
    if method==site.MULCH and needs_compost(i):txt(pos+Vector2(228,328),"+8 N later",15,MINT)
    # The ring stays with the glowing seed, leaving the aim point clear.
    if pt.y>94. and pt.y<size.y-155.:
        draw_arc(pt,19.,.14,TAU-.14,40,NIGHT,4.,true)
        draw_arc(pt,19.,.14,.14+(TAU-.28)*grade/5.,40,tint,2.8,true)

const SEED_FILE:="user://favourite_plants.cfg"
func load_seeds()->void:
    var cfg:=ConfigFile.new()
    if cfg.load(SEED_FILE)!=OK:return
    var raw:Variant=cfg.get_value("wheel","seeds")
    if raw is PackedInt32Array:
        var list:PackedInt32Array=raw
        if list.size()>8:return
        for k:int in list:
            if k<0 or k>=G.TYPES:return
        favourites=list

func favourite(id:int)->void:
    if favourites.has(id):favourites.remove_at(favourites.find(id))
    else:
        if favourites.size()>=8:favourites.remove_at(0)
        favourites.append(id)
    if DisplayServer.get_name()!="headless" and not "--capture" in OS.get_cmdline_user_args() and not "--verify" in OS.get_cmdline_user_args():
        var cfg:=ConfigFile.new()
        cfg.set_value("wheel","seeds",favourites)
        if cfg.save(SEED_FILE)!=OK:toast("Could not save favourites")

var dial:=-1
var sector:=-1
var slices:Array[String]=[]
const DIAL_NAMES:Array[String]=["Lenses","Tools","Plant wheel","Farm"]
func set_dial(kind:int)->void:
    dial=kind
    sector=-1
    slices.clear()
    match kind:
        0:
            for n:int in Camera.DIAL:slices.append(Camera.OPTICS[n])
        1:slices.assign(["Stow","Spade","Rake","Hoe","Rotavator","Hose"])
        2:
            for n:int in favourites:slices.append(G.cards[n].title)
            slices.append("Plant book")
        3:slices.assign(["Farm & crew","Ponder","Almanac","Time pin","Valley","Weather","Bird’s-eye","No-dig"])

## Draw the radial choices. Selection from the right stick and acceptance on release
## live in ui/controller.gd.
func wheel_view()->void:
    var c:=size*.5
    draw_rect(Rect2(Vector2.ZERO,size),Color("0e222180"))
    var radius:=minf(size.y*.356,312.)
    draw_circle(c,radius+5.,Color("0c2428f3"),true,-1.,true)
    brass_ring(c,radius)
    var arc:=TAU/slices.size()
    for j:int in slices.size():
        var ang:=-PI*.5+j*arc
        var a:=ang-arc*.5+.012
        var b:=ang+arc*.5-.012
        var on:=sector==j
        draw_arc(c,radius*.693,a,b,32,Color("916135") if on else Color("26483f"),radius*.516,true)
        var d:=Vector2.from_angle(ang)
        var p:=c+d*radius*.716
        centre(p+Vector2(0,6),slices[j],17,SNOW if on else PALE,bold)
        draw_circle(c+d*radius*.905,5. if on else 2.5,BRASS)
        if on:draw_arc(c,radius*.965,a,b,32,BRASS,6.,true)
    brass_ring(c,radius*.413)
    centre(c+Vector2(0,-35),DIAL_NAMES[dial].to_upper(),14,BRASS,caps)
    centre(c+Vector2(0,7),"Aim with RS" if sector<0 else slices[sector],25,SNOW,display)
    centre(c+Vector2(0,43),"Release to cancel" if sector<0 else "Release to choose",16,MINT)
    centre(c+Vector2(0,radius+40),"↑ Lenses      ← Tools      → Plants      ↓ Farm",19,SNOW,bold)

const Flowers:=G.Flora
var reader:=preload("res://render_3d/plant_reader.gd").new()
var bed_book:=false
var bed_choice:=0
var bed_hand:=-1
var bed_centre:=Vector2.ZERO
var bed_problem:=""

func nursery_page(o:Vector2)->void:
    var f:=state.garden.flora
    var count:=0
    for j:int in 12:
        if f.found&(1<<j):count+=1
    txt(o+Vector2(35,127),"BUILD   /   FOUR BEDS",17,BRASS,caps)
    txt(o+Vector2(35,229),"MEADOW PLUGS    /    %d OF 12 STUDIED"%count,17,MINT,caps)
    for k:int in Flowers.NAMES.size():
        var title:=Flowers.NAMES[k]
        if k>=4 and f.found&(1<<(k-4)):title="✓   "+title
        var y:=146. if k<4 else 243.+floorf((k-4.)/4.)*60.
        button("nursery_"+str(k),Rect2(o+Vector2(34.+252*(k%4),y),Vector2(239,48)),title,k==bed_choice,false,18)
    var info:=Flowers.NAMES[bed_choice]
    if bed_choice>=4:info+="    ·    "+Flowers.window(bed_choice)
    txt(o+Vector2(38,464),info,28,SNOW,display)
    draw_multiline_string(ui,o+Vector2(38,507),Flowers.NOTES[bed_choice],HORIZONTAL_ALIGNMENT_LEFT,961,20,3,PALE)
    var ready:=not clock.testing and not cam.overhead() and not state.holding.barrow.pushing
    var hint:="Choose a design. Place it on foot, then use Plants for crops." if ready else "Return to walking with free hands to place a bed."
    txt(o+Vector2(38,610),hint,18,MINT)
    button("nursery_take",Rect2(o+Vector2(743,573),Vector2(289,54)),"Carry bed" if bed_choice<4 else "Carry flower",true,not ready)

func reading_plate()->void:
    if bed_hand>=0 and cam.kind==Camera.Kind.WALK:
        var p:=Vector2(size.x-434.,size.y*.5-94.)
        plate(Rect2(p,Vector2(406,152)),14)
        txt(p+Vector2(18,34),Flowers.NAMES[bed_hand],23,SNOW,display)
        var text:=bed_problem if bed_problem!="" else "Clear ground   ·   Ready to place"
        draw_multiline_string(ui,p+Vector2(18,72),text,HORIZONTAL_ALIGNMENT_LEFT,370,18,2,Color("ed9469") if bed_problem!="" else MINT)
        txt(p+Vector2(18,132),accept_label()+"  Place    "+back_label()+"  Stow" if pad_active else "Click or E   Place     Q   Stow",17,BRASS,bold)
    if cam.kind!=Camera.Kind.LENS or reader.key<0 or cam.hud_hold or cam.free_pointer:return
    var box:=reader.box.grow(5.*(1.-reader.reveal))
    for x:int in [-1,1]:
        for y:int in [-1,1]:
            var at:=box.get_center()+box.size*.5*Vector2(x,y)
            for offset:Vector2 in [Vector2(-14*x,0),Vector2(0,-14*y)]:
                draw_line(at,at+offset,DEEP,5.,true)
                draw_line(at,at+offset,MINT,2.,true)
    var w:=minf(392.,size.x*.32)
    var p:=Vector2(size.x-w-52.,size.y*.5-143.)
    var full:=reader.recorded
    plate(Rect2(p,Vector2(w,305 if full else 124)),16)
    txt(p+Vector2(20,31),"SPECIMEN    /    "+("JOURNAL  +" if full and sparkle>0. else ("FIELD NOTE" if full else "IN SIGHT")),15,BRASS,caps)
    txt(p+Vector2(20,67),reader.heading,25,SNOW,display)
    if full:
        txt(p+Vector2(20,103),reader.live,17,MINT,bold)
        draw_multiline_string(ui,p+Vector2(20,137),reader.observation,HORIZONTAL_ALIGNMENT_LEFT,w-38.,17,2,BRASS)
        draw_multiline_string(ui,p+Vector2(20,197),reader.advice,HORIZONTAL_ALIGNMENT_LEFT,w-38.,17,5,PALE)
    else:
        var key:=accept_label() if pad_active else "Left click"
        txt(p+Vector2(20,101),key+"   Analyse",19,MINT,bold)
