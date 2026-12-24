extends "res://ui/consultant.gd"
const Rules:=preload("res://sim/scenario.gd")
const LINKS:Array[String]=["https://www.permaculture.org.uk/land","https://www.opensourceecology.org/gvcs/","https://www.fao.org/agroecology/overview/the-10-elements-of-agroecology/en"]
var front:="home"
var draft:=Rules.new()
var pending:=""
var slider:=-1
var swash:GradientTexture2D
const INDEX:Array[String]=["Farm","Challenge","Consultant","Survival","Worm Food","Creative","Custom scenario","Developer"]
const EVERY:Array[String]=[
    "Work with the seasons, meet the neighbours and learn the tools by hand.",
    "Mabel’s after three winter cabbages for Christmas. Kit needs three apples. Start with a small purse and decide when to buy rooftop solar.",
    "Follow referrals from a market garden to an orchard and a school. Take short courses, investigate the land and earn your first fees.",
    "Play a community emergency exercise. Share tools, manage energy and read the fire forecast before a dry storm reaches the village.",
    "Some people leave a house. Others leave a haunted compost heap. Meet the ghosts of the croft and tend a memorial orchard.",
    "Place mature plants, test rain and try designs without a time limit. Landscape and campaign editors are planned.",
    "Design a game around your own pace, weather penalties, market and community.",
    "Inspect water, root zones and contours with all goggles available and unlimited time trials."
]
var mode_index:=2

func front_view() -> void:
    blocks.append(Rect2(Vector2.ZERO,size))
    if front=="home":
        home_view()
        return
    draw_rect(Rect2(Vector2.ZERO,size),Color("031a1a91"))
    match front:
        "modes":modes_view()
        "custom":scenario_view()
        "career":consultant_view()
        "settings":settings_view()
        "network":network_view()
        "survival":survival_view()
        "confirm":
            var p:=size*.5-Vector2(370,147)
            plate(Rect2(p,Vector2(740,294)),22)
            txt(p+Vector2(39,69),"Start another farm?",36,SNOW,display)
            note(p+Vector2(40,124),"Your next autosave will replace the current one. Your manual saves will stay in their slots.",655)
            choice("front_back",p+Vector2(40,211),"Cancel   ·   Esc",274)
            choice("front_yes",p+Vector2(333,211),"Start farm",366,true)
        "biomes","mods","community":
            var land:=front=="biomes"
            var o:=sheet("Choose a biome" if land else ("Community" if front=="community" else "Mods"),"MOSSBECK    /    FIELD NOTES")
            if front=="community":
                note(o+Vector2(45,208),"Find a demonstration garden, explore open machinery or study agroecology. Each link opens in your browser.",897)
                for i:int in LINKS.size():
                    var label:String=["Permaculture Association   /   LAND network","Open Source Ecology   /   Global Village Construction Set","FAO   /   The ten elements of agroecology"][i]
                    button("link"+str(i),Rect2(o+Vector2(45,300+91*i),Vector2(961,70)),label+"    ↗",false,false,22)
            elif land:
                txt(o+Vector2(44,220),"Yorkshire uplands",34,SNOW,display)
                note(o+Vector2(44,272),"A south-facing slope with a beck, exposed ridges, clay pockets and a sheltered farmhouse. This is the playable landscape.",859)
                choice("front_back",o+Vector2(44,362),"Use Yorkshire uplands",312,true)
                txt(o+Vector2(44,501),"PLANNED LANDSCAPES",16,BRASS,caps)
                note(o+Vector2(44,554),"Sandy coast   /   Dry woodland   /   Cool highlands",900,PALE,25)
            else:
                txt(o+Vector2(44,218),"Local replacements",30,SNOW,display)
                note(o+Vector2(44,280),"You can already replace the orchard apple model and rain sound with files you own. Put apple.glb or rain.ogg in the overrides folder. Relaunch to see the change.",867)
                note(o+Vector2(44,410),"A mod browser and campaign editor are planned. This build doesn’t install third-party scripts.",851,BRASS)
                choice("front_folder",o+Vector2(44,533),"Open local overrides folder",390,true)

func home_view() -> void:
    # One cached, soft vignette keeps the moving valley visible at wide
    # aspect ratios. Godot expands the canvas from a 1440 x 900 baseline.
    if not swash:
        swash=GradientTexture2D.new()
        swash.width=256
        swash.height=4
        swash.gradient=Gradient.new()
        swash.gradient.offsets=PackedFloat32Array([0.,.44,.68,1.])
        swash.gradient.colors=PackedColorArray([Color("071e1dff"),Color("0b2926f7"),Color("0b2622ab"),Color("12251e00")])
    draw_texture_rect(swash,Rect2(0,0,948,size.y),false)
    var o:=Vector2(80.,size.y*.5-382.)
    var lid:=Rect2(o-Vector2(42,32),Vector2(528,698))
    casing(lid,11)
    inlay(o+Vector2(222,180),209.)
    inlay(o+Vector2(222,234),209.)
    draw_line(o+Vector2(8,556),o+Vector2(437,556),GILT,1.3,true)
    for j:int in 2:
        var x:=o.x-42+528*j
        for k:int in 2:
            var y:=o.y+122+365*k
            panel(Rect2(x-6,y-25,12,50),BRONZE,3,AMBER)
            for h:int in 6:draw_line(Vector2(x-5,y-19+h*7),Vector2(x+5,y-19+h*7),ETCH,1.5,true)
    draw_texture_rect(preload("res://art/crest.svg"),Rect2(o+Vector2(-2,4),Vector2(58,58)),false)
    txt(o+Vector2(73,39),"PERMACULTURE FOR SURVIVAL",15,BRASS,caps)
    centre(o+Vector2(222,159),"Mossbeck",89,ETCH,display)
    centre(o+Vector2(222,157),"Mossbeck",89,SNOW,display)
    var resume:=files.latest!=""
    var sub:="Your first season begins on 30 September."
    if resume:sub=str(files.rows[files.latest].label)
    txt(o+Vector2(3,211),sub,18,PALE)
    for i:int in 4:
        var key:String=["continue_farm","quick","modes","choose_file"][i]
        var label:String=["Continue","Quick start","Other modes","Load farm"][i]
        var r:=Rect2(o+Vector2(0,254+i*78),Vector2(445,65))
        var enabled:=(i!=0 or resume) and (i!=3 or not files.rows.is_empty())
        var bright:=i==(0 if resume else 1)
        var over:=r.has_point(pointer) and enabled
        if enabled:hits[key]=r
        enamel(r,bright,over,not enabled)
        var col:=INK if bright else (SNOW if enabled else MUTED)
        txt(r.position+Vector2(24,42),label,26,col,display)
        if enabled:txt(r.position+Vector2(390,43),"→",28,col)
        elif i==0:txt(r.position+Vector2(261,40),"No saved farm",17,MUTED)
    for i:int in 3:
        var key:String=["settings","mods","community"][i]
        var x:float=[0.,151.,279.][i]
        var width:float=[143.,119.,166.][i]
        choice(key,o+Vector2(x,593),key.capitalize(),width)
    txt(o+Vector2(3,692),file_notice,16,BRASS)
    choice("quit",Vector2(80.,size.y-83),"Quit",105)
    txt(Vector2(207,size.y-56),"v"+str(ProjectSettings.get_setting("application/config/version")),16,DIM)
    var badge:=Rect2(size-Vector2(398,120),Vector2(346,80))
    hits["biomes"]=badge
    casing(badge)
    txt(badge.position+Vector2(22,29),"BIOME    /    CHANGE",13,BRASS,caps)
    txt(badge.position+Vector2(21,61),"Yorkshire uplands",24,SNOW,display)
    txt(badge.position+Vector2(295,52),"→",24,BRASS)

func modes_view() -> void:
    var o:=sheet("Other modes","MOSSBECK    /    CHOOSE A LIFE")
    for i:int in INDEX.size():
        button("pick"+str(i),Rect2(o+Vector2(42,172+57*i),Vector2(334,48)),INDEX[i],mode_index==i)
    var p:=o+Vector2(425,215)
    var status:String=["FARM","VILLAGE REQUESTS","CAREER    /    3 CLIENTS","COMMUNITY    /    PILOT","IN DEVELOPMENT","SANDBOX","SCENARIO BUILDER","FIELD TOOLS"][mode_index]
    txt(p,status,15,BRASS,caps)
    txt(p+Vector2(0,70),INDEX[mode_index],38,SNOW,display)
    note(p+Vector2(0,123),EVERY[mode_index],543,PALE,23)
    if mode_index==4:
        note(p+Vector2(0,300),"The ghost story and human composting campaign are planned for a later build.",536,BRASS)
    else:
        var label:String=["Start farm","Start challenge","Open practice","Community survival","","Start creative","Choose rules","Start developer"][mode_index]
        choice("enter_mode",p+Vector2(0,344),label+"   →",367,true)

func settings_view() -> void:
    var o:=sheet("Settings","MOSSBECK    /    DISPLAY AND CONTROLS")
    var keys:Array[String]=["quality","sound","rain_mix","screen","gain","zoom_gain","invert","digital"]
    var labels:Array[String]=["Graphics   ·   "+("Full" if high else "Light"),"Sound   ·   "+("Muted" if muted else "On"),"Rain   ·   "+RAIN_LEVELS[rain_level],"Toggle full screen","Mouse look   ·   "+FEEL[gain],"Zoom   ·   "+FEEL[zoom_gain],"Scroll   ·   "+("Reversed" if invert_scroll else "Standard"),"Clock   ·   "+("Analogue" if analogue else "Digital")]
    for i:int in keys.size():
        button(keys[i],Rect2(o+Vector2(43+493*floori(i/4.),203+89*(i%4)),Vector2(473,66)),labels[i],false,false,21)
    pad_settings(o+Vector2(43,549),963.)

func adjust_slider(id:int,x:float) -> void:
    var fraction:=clampf((x-(size.x*.5-445.))/352.,0.,1.)
    draft.values[id]=roundi(fraction*Rules.BOUNDS[id])

func scenario_view() -> void:
    var o:=sheet("Custom scenario","NEW FARM    /    YORKSHIRE UPLANDS")
    for i:int in 3:
        var p:=o+Vector2(60,201+101*i)
        txt(p,Rules.LABELS[i],20,SNOW,bold)
        txt(p+Vector2(359,0),draft.status(i),20,BRASS,bold)
        var a:=p+Vector2(23,33)
        hits["slider"+str(i)]=Rect2(a-Vector2(19,17),Vector2(390,34))
        var value:=draft.values[i]*352./Rules.BOUNDS[i]
        draw_line(a,a+Vector2(352,0),EDGE,4.)
        draw_line(a,a+Vector2(value,0),MINT,5.)
        for n:int in Rules.RATES.size():draw_circle(a+Vector2(n*70.4,0),5.,DIM)
        draw_circle(a+Vector2(value,0),10.,BRASS,true,-1,true)
    for i:int in range(3,Rules.BOUNDS.size()):
        var at:=o+Vector2(513,165+(i-3)*45)
        txt(at+Vector2(0,27),Rules.LABELS[i],18,PALE)
        button("rule"+str(i),Rect2(at+Vector2(282,0),Vector2(208,39)),draft.status(i),false,false,17)
    note(o+Vector2(60,509),"Speed affects new plantings. Mutual aid adds a growth bonus for each neighbour you help.",415,DIM,17)
    choice("reset_rules",o+Vector2(60,585),"Reset rules",164)
    choice("custom_start",o+Vector2(239,585),"Start scenario",213,true)

var news:=""
func network_view() -> void:
    draw_rect(Rect2(Vector2.ZERO,size),Color("031a1a99"))
    var h:=state.home
    var o:=sheet("Mossbeck exchange","FARMHOUSE    /    SATELLITE LINK","Close")
    var year:=floori(state.minute/float(clock.YEAR))
    txt(o+Vector2(45,201),"Battery   %d / %d Wh       Purse   %d p"%[h.charge,h.CAPACITY,state.trade.pennies],20,SNOW,bold)
    panel(Rect2(o+Vector2(45,223),Vector2(396,12)),EDGE,6)
    if h.charge>0:panel(Rect2(o+Vector2(45,223),Vector2(396.*h.charge/h.CAPACITY,12)),MINT,6)
    if h.panels:txt(o+Vector2(588,210),"Solar fitted   ·   Charges in daylight",20,MINT)
    else:choice("panel",o+Vector2(652,178),"Order rooftop solar   ·   20 p",342,true)
    var titles:Array[String]=["Annual seed swap","Permaculture convergence","Low Beck demonstration farm"]
    var info:Array[String]=["Trade one apple for a broad bean start.","Earn a practice point for your least-used tool.","Take Jean’s water tour and unlock hose planning."]
    var used:Array[bool]=[h.swap==year,h.convergence==year,h.mentor]
    for i:int in 3:
        var p:=o+Vector2(44,270+99*i)
        panel(Rect2(p,Vector2(966,86)),INK,12,EDGE)
        txt(p+Vector2(21,35),titles[i],23,SNOW,display)
        txt(p+Vector2(21,64),info[i],17,PALE)
        if used[i]:centre(p+Vector2(832,51),"Done" if i==2 else "Next year",18,MINT)
        else:
            var key:String=["swap","meet","visit"][i]
            choice(key,p+Vector2(724,22),"Join   ·   5 Wh",214)
    note(o+Vector2(46,612),news if news else "The rotavator uses 3 Wh per pass. Annual events return each farm year.",951,BRASS,19)
var drill:=preload("res://sim/drill.gd").new()
const Board:=preload("res://render_3d/valley_drill.gd")
var board:Board

func update_drill(dt:float) -> void:
    if menu!="Start" or front!="survival":
        if board:
            board.queue_free()
            board=null
        return
    if not board:
        board=Board.new()
        add_child(board)
    drill.tick(dt)
    board.show_step(drill)

func survival_view() -> void:
    var o:=sheet("Community survival","VILLAGE EXERCISE    /    DRY WOODLAND")
    var d:=drill
    var p:=o+Vector2(555,188)
    panel(Rect2(o+Vector2(36,169),Vector2(487,415)),Color("274742"),16)
    if board:draw_texture_rect(board.get_texture(),Rect2(o+Vector2(37,172),Vector2(484,399)),false)
    var title:String=["The pruning pile","One power unit","Dry thunder ahead","Lightning watch","The woodland edge","After the storm"][d.stage]
    var tag:String=["SPRING    /    SHARED WORK","EARLY SUMMER    /    REPAIR CO-OP","JULY    /    WIND FROM THE WEST","AUGUST    /    EXTREME FIRE RISK","REPORT MADE    /    PEOPLE CLEAR","VALLEY REPORT    /    REPLAY"][d.stage]
    txt(p,tag,14,BRASS,caps)
    txt(p+Vector2(0,53),title,31,SNOW,display)
    var text:=""
    var labels:Array[String]=[]
    var actions:Array[String]=[]
    match d.stage:
        0:
            text="A trained crew can turn prunings into biochar in an enclosed unit. Compare one small bed against untreated soil, or keep the wood for mulch. The same pile can’t do both."
            labels=["Run the supervised biochar trial","Keep the prunings for mulch"]
            actions=["kiln","mulch"]
        1:
            text=("The biochar test bed is marked. Its effect depends on the soil." if d.kiln else "The covered bed keeps more moisture in this trial.")+" The co-op has one shared power unit. Run the pump to store water or press blocks for a new hall?"
            labels=["Supply the water pump","Supply the earth block press"]
            actions=["pump","press"]
        2:
            text="After a dry spring, the woods are full of dry grass. Strong westerlies are forecast. Fund an approved fuel management plan before summer, or expand the kitchen garden?"
            labels=["Fund early woodland management","Grow another row of food"]
            actions=["plan","beds"]
        3:
            text="Little rain is expected. A lightning strike could start a fire. All outdoor flame work is suspended. The lookout spots distant smoke. Move away, warn the village and call for help."
            labels=["Alert the village and leave"]
            actions=["alert"]
        4:
            text="The strike ignites dry fuel. Watch how the wind pushes the fire east. The village is clear. Stay away and leave the response to emergency services."
        5:
            text="%d of 35 woodland plots escaped the fire. "%d.left
            text+="The managed strip slowed the front. " if d.prepared else "The village grew an extra row, but the unbroken fuel carried flames further. "
            text+="The tank is full. " if d.water else "The hall has its first blocks. "
            text+="Check both beds before scaling up biochar." if d.kiln else "Mulch helped protect the soil."
            labels=["Replay with different choices"]
            actions=["retry"]
    note(p+Vector2(0,101),text,448,PALE,20)
    for i:int in labels.size():
        if d.stage==1 and d.kiln and d.time<2.:continue
        button("drill_"+actions[i],Rect2(p+Vector2(0,298+67*i),Vector2(450,54)),labels[i],i==0)
    txt(o+Vector2(43,629),"Fictional exercise   ·   No farm saves affected",17,MINT,bold)

const Ramble:=preload("res://render_3d/fell_walk.gd")
var ramble:Ramble
func fell_hud()->void:
    var trail:=ramble
    var c:=size*.5
    if trail.binoculars:
        var radius:=size.y*.433
        draw_arc(c,radius+size.x*.5,0.,TAU,196,Color("091c1bfa"),size.x,true)
        brass_ring(c,radius)
        draw_line(c-Vector2(25,0),c+Vector2(25,0),SNOW,1.6,true)
        draw_line(c-Vector2(0,25),c+Vector2(0,25),SNOW,1.6,true)
    panel(Rect2(29,26,406,65),NIGHT,18)
    txt(Vector2(52,66),"Upper Beck   /   %d of 7 seen"%state.diary.count(),23,SNOW,display)
    panel(Rect2(size.x-425,26,395,65),NIGHT,18)
    txt(Vector2(size.x-400,66),"B  Bestiary       F4  Return to farm",20,SNOW,bold)
    if not trail.seated:draw_circle(c,3.,BRASS)
    panel(Rect2(c.x-407,size.y-117,814,93),NIGHT,19)
    centre(Vector2(c.x,size.y-78),trail.notice if trail.duration>0 else trail.prompt,21,BRASS)
    centre(Vector2(c.x,size.y-46),"WASD  Walk     G  Binoculars     Scroll  Zoom     E  Interact",17,PALE)

# The same sheet opens from the title and the paused farm. Leave both
# parent screens intact, including their selected scenarios and saves.
const PER_PAGE:=16
func binding_command(id:String)->void:
    var b:=bindings
    if id=="remap" and menu in ["Start","Settings"]:
        b.parent_menu=menu
        b.tab=Bindings.WALK if pad_active or pad_name else Bindings.KEYBOARD
        b.page=0
        menu="Bindings"
    elif id=="front_back":
        menu=b.parent_menu
        b.parent_menu=""
    elif id=="layout":
        b.cycle_layout()
        b.reset_armed=false
        return
    elif id=="bind_reset":
        b.reset_tab()
        return
    elif id.begins_with("bind_tab"):
        b.tab=id.trim_prefix("bind_tab").to_int()
        b.page=0
    elif id=="bind_next" or id=="bind_prev":
        var count:=ceili(float(Bindings.KEYS.size())/PER_PAGE)
        b.page=posmod(b.page+(1 if id=="bind_next" else -1),count)
    elif id.begins_with("bind_main") or id.begins_with("bind_plus"):
        b.begin(id.substr(9).to_int(),id.begins_with("bind_plus"))
        return
    else:return
    b.notice=""
    b.reset_armed=false
    hits.clear()

func binding_view()->void:
    var b:=bindings
    var keys:=b.tab==Bindings.KEYBOARD
    draw_rect(Rect2(Vector2.ZERO,size),Color("06181997"))
    var o:=sheet("Remap controls","MOSSBECK    /    SETTINGS")
    var mode:="Auto  ·  "+b.family if b.override_family=="" else "Layout  ·  "+b.family
    choice("layout",o+Vector2(558,39),mode,267.)
    txt(o+Vector2(560,113),pad_name if pad_name else "No controller connected",17,BRASS,bold,HORIZONTAL_ALIGNMENT_LEFT,446.)
    var titles:=["Keyboard","On foot","Menus, map & valley"]
    for i:int in 3:choice("bind_tab"+str(i),o+Vector2(42+i*238,163),str(titles[i]),228,b.tab==i)
    choice("bind_reset",o+Vector2(778,163),"Confirm reset" if b.reset_armed else "Reset this tab",234,b.reset_armed)
    var ids:Array=Bindings.KEYS.keys() if keys else Bindings.BUTTONS
    for i:int in PER_PAGE:
        var index:=b.page*PER_PAGE+i
        if index>=ids.size():break
        var slot:int=ids[index]
        var p:=o+Vector2(43+498*floori(i/8.),225+46*(i%8))
        if i%2==0:panel(Rect2(p,Vector2(471,41)),Color("263b35"),6)
        txt(p+Vector2(10,27),b.title(b.tab,slot),18,PALE,ui,HORIZONTAL_ALIGNMENT_LEFT,237.)
        var code:=b.primary(b.tab,slot)
        var main:=b.key_name(code) if keys else b.label(code)
        button("bind_main"+str(slot),Rect2(p+Vector2(250,2),Vector2(219 if keys else 106,37)),main,code!=b.defaults(b.tab,slot),false,17)
        if not keys:
            var alt:int=b.slots[b.tab][slot][1]
            button("bind_plus"+str(slot),Rect2(p+Vector2(364,2),Vector2(105,37)),"Add" if alt<0 else b.label(alt),alt>=0,false,17)
    draw_line(o+Vector2(43,602),o+Vector2(1011,602),EDGE,1.)
    var hint:="Select a key, then press its replacement. Used keys swap."
    if keys:
        choice("bind_prev",o+Vector2(753,618),"←",76.)
        choice("bind_next",o+Vector2(936,618),"→",76.)
        centre(o+Vector2(883,646),"%d / %d"%[b.page+1,ceili(float(ids.size())/PER_PAGE)],17,BRASS)
    else:hint="Select a button to change it. Add sets a second button. Press that extra again while remapping to clear it."
    txt(o+Vector2(44,645),b.notice if b.notice else hint,17,BRASS if b.notice else MINT,ui,HORIZONTAL_ALIGNMENT_LEFT,696 if keys else 965)
    if b.pending<0:return
    draw_rect(Rect2(Vector2.ZERO,size),Color("061819c9"))
    var p:=size*.5-Vector2(365,131)
    plate(Rect2(p,Vector2(730,262)))
    centre(p+Vector2(365,54),"EXTRA BUTTON" if b.extra else ("KEYBOARD" if keys else "CONTROLLER"),16,BRASS,caps)
    centre(p+Vector2(365,114),b.title(b.tab,b.pending),34,SNOW,display)
    centre(p+Vector2(365,164),"Press a key" if keys else "Press a button, paddle or trigger",22,MINT)
    centre(p+Vector2(365,216),"Esc or click to cancel    ·    %d s"%ceili(b.timeout),17,BRASS)
