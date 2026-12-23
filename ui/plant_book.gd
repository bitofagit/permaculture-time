extends "res://ui/catalogue.gd"
const G:=preload("res://sim/garden.gd")
const ORDER:Array[int]=[8,12,0,22,10,26,27,28,29,30,7,5,1,2,3,6,31,32,4,9,11,13,14,15,16,17,18,19,20,21,23,24,25]
const NOTE_TITLES:=["Orchard Trinity","Shade Garden","Three Sisters","Berry Thicket","Pioneer Blast","First roots","In the basket","A dry spell","Wet feet","The first drink","A new stage","Many hands"]
const TASKS:=[
    "Plant broad bean and daikon beside the apple tree to the right beyond the gate. Both root circles must meet the apple’s.",
    "Plant lettuce within the reach of an apple tree. The lettuce is the crop that gets the boost.",
    "Plant sweetcorn with a climbing bean and squash. Link both companions to the corn.",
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
    "The corn, bean and squash formed three layers. Look for tall support, a climber and ground cover. The corn earns three extra units.",
    "Comfrey and blackcurrant linked with gooseberry. The model rewards the central bush with faster growth and two more berries.",
    "Clover, dandelion and daikon shared root space. Clover gains a growth bonus. Its harvest size stays the same.",
    "The first plant is in the ground. Its ring shows the space the game uses to check for companions.",
    "You gathered a crop. Annuals leave a gap. Perennials stay in place and can grow another crop.",
    "Growth paused for half an hour. The water held in this patch of soil was below the plant’s target.",
    "This site held too much standing water for half an hour. A pool and a damp root zone behave differently.",
    "Your plant is growing again. The soil now holds enough water and the surface pool is shallow enough.",
    "A plant reached a new stage. Its progress counts minutes with suitable water conditions.",
    "Nell travelled to the plot and planted for you. Watch her queue and stamina when you plan the next bed."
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
var selected:=8 # Broad bean, the first page of the orchard challenge.
var packet:=-1
var start_stage:=1
var log_open:=false
var entry:=0
var crop_focus:=-1
var can_sow:=false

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
    txt(o+Vector2(34,56),"The plant book",38,SNOW,display)
    button("pages",Rect2(o+Vector2(393,23),Vector2(185,44)),"Plants   ·   33",not log_open)
    button("journal",Rect2(o+Vector2(589,23),Vector2(238,44)),"Field journal   %d / 12"%known_notes(),log_open)
    button("shut",Rect2(o+Vector2(889,23),Vector2(146,44)),"Close   Esc")
    draw_line(o+Vector2(33,85),o+Vector2(1036,85),EDGE,1.5)

func book_view() -> void:
    var o:=size*.5-Vector2(535,329)
    tabs(o)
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
    centre(pic+Vector2(160,348),card.layer.capitalize()+"   ·   "+("Perennial" if card.perennial else "Annual"),17,INK)
    centre(pic+Vector2(160,377),"Root radius   %.2f m"%card.radius,16,Color("625636"))
    var a:=o+Vector2(664,139)
    txt(a,card.title,30,SNOW,display)
    txt(a+Vector2(1,40),"IN THIS GAME",14,BRASS,caps)
    txt(a+Vector2(1,74),"%d days from seed in good conditions"%card.days,18,PALE)
    txt(a+Vector2(1,104),"Soil target   %.1f mm or more"%(card.minimum*.001),18,PALE)
    txt(a+Vector2(1,134),"Harvest   %d units"%card.units if card.units else "Habitat plant   ·   No crop",18,PALE)
    txt(a+Vector2(1,179),"SPOT IT OUTSIDE",14,MINT,caps)
    para(a+Vector2(0,210),card.observe,362.,SNOW)
    if state.mode!=W.Mode.FARM:
        button("stage",Rect2(o+Vector2(664,400),Vector2(368,38)),"Stage %d   ·   %s    ▸"%[start_stage,G.STAGES[start_stage]])
    else:txt(o+Vector2(664,424),"Farm   ·   Young plant supplied",17,MINT,bold)
    button("carry",Rect2(o+Vector2(664,452),Vector2(368,52)),("Plan planting" if cam.overhead() else "Take plant")+"     E",true)
    panel(Rect2(o+Vector2(32,527),Vector2(1003,103)),TILE,15)
    var group:=-1
    for j:int in 5:
        if card.id in G.GROUPS[j]:
            group=j
            break
    if group>=0:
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
    if crop_focus>=0:
        var i:=crop_focus
        var label:=g.card(i).title+"   ·   "+G.STAGES[g.stage(i)]
        var detail:=g.status(i,state.water)
        if g.guild[i]>=0:detail=G.NAMES[g.guild[i]]+"   ·   "+detail
        if g.stage(i)<5 and g.guild[i]<0:detail+="   ·   %d%%"%g.progress(i)
        if g.stage(i)==5 and g.yield_count(i)>0:
            label="E   Harvest "+g.card(i).title
            if i==0:label="E   Pick apples"
        return [label,detail]
    return [G.cards[packet].title,"E   Plant here     K   Book     0   Stow" if can_sow else "Find a clear patch     0   Stow"]
