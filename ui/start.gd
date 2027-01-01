extends "res://ui/yard_table.gd"
const Rules:=preload("res://sim/scenario.gd")
const LINKS:Array[String]=["https://www.permaculture.org.uk/land","https://www.opensourceecology.org/gvcs/","https://www.fao.org/agroecology/overview/the-10-elements-of-agroecology/en"]
var front:="home"
var draft:=Rules.new()
var pending:=""
var slider:=-1
var swash:GradientTexture2D
const INDEX:Array[String]=["Farm","Challenge","Consultant","Survival","Worm Food","Creative","Custom scenario","Developer","Inspector Gardener"]
const EVERY:Array[String]=[
    "Work with the seasons, meet the neighbours and learn the tools by hand.",
    "Mabel’s after three winter cabbages for Christmas. Kit needs three apples. Start with a small purse and decide when to buy rooftop solar.",
    "Follow referrals from a market garden to an orchard and a school. Take short courses, investigate the land and earn your first fees.",
    "Play a community emergency exercise. Share tools, manage energy and read the fire forecast before a dry storm reaches the village.",
    "Some people leave a house. Others leave a haunted compost heap. Meet the ghosts of the croft and tend a memorial orchard.",
    "Place mature plants, test rain and try designs without a time limit. Or design three connected gardens, set their challenges and play them in order.",
    "Design a game around your own pace, weather penalties, market and community.",
    "Inspect water, root zones and contours with all goggles available and unlimited time trials.",
    "Parachute into a failing garden. Follow a trail through your goggles, test an idea on paper and take your theory to Professor Lint."
]
var mode_index:=2

func front_view() -> void:
    blocks.append(Rect2(Vector2.ZERO,size))
    if front=="legacy":
        legacy_view()
        return
    if front=="home":
        home_view()
        return
    draw_rect(Rect2(Vector2.ZERO,size),Color("031a1a91"))
    match front:
        "stories":stories_view()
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
        "biomes":region_page()
        "course":course_page()
        "mods","community":
            var o:=sheet(("Community" if front=="community" else "Mods"),"MOSSBECK    /    FIELD NOTES")
            if front=="community":
                note(o+Vector2(45,208),"Find a demonstration garden, explore open machinery or study agroecology. Each link opens in your browser.",897)
                for i:int in LINKS.size():
                    var label:String=["Permaculture Association   /   LAND network","Open Source Ecology   /   Global Village Construction Set","FAO   /   The ten elements of agroecology"][i]
                    button("link"+str(i),Rect2(o+Vector2(45,300+91*i),Vector2(961,70)),label+"    ↗",false,false,22)
            else:
                txt(o+Vector2(44,218),"Local replacements",30,SNOW,display)
                note(o+Vector2(44,280),"You can already replace the orchard apple model and rain sound with files you own. Put apple.glb or rain.ogg in the overrides folder. Relaunch to see the change.",867)
                note(o+Vector2(44,410),"For your own time-lapse music, add garden.mid with C4.wav and optional drum.wav. Use MIDI 60 for middle C and channel 10 for the drum. Restart the game.",851,BRASS)
                choice("front_folder",o+Vector2(44,533),"Open local overrides folder",390,true)

## Draw the first page of the game. A first contribution can be as small as changing
## the short invitation beside Stories. Run the project to see it without opening a
## farm.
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
    centre(o+Vector2(222,109),"Permaculture",58,SNOW,display)
    centre(o+Vector2(222,168),"Time",69,BRASS,display)
    var resume:=files.latest!=""
    var sub:="Mossbeck Farm    ·    The Yorkshire Pennines"
    if resume:sub=str(files.rows[files.latest].label)
    txt(o+Vector2(3,211),sub,18,PALE)
    for i:int in 5:
        # i starts at zero. The third label (Quick start) sends the third key (quick)
        # to front_action() in front_door.gd. Change only the label to rename a
        # button.
        var key:String=["continue_farm","stories","quick","modes","choose_file"][i]
        var label:String=["Continue","Stories","Quick start","Other modes","Load farm"][i]
        var r:=Rect2(o+Vector2(0,237+i*63),Vector2(445,55))
        var enabled:=(i!=0 or resume) and (i!=4 or not files.rows.is_empty())
        var bright:=i==(0 if resume else 1)
        var over:=r.has_point(pointer) and enabled
        if enabled:hits[key]=r
        enamel(r,bright,over,not enabled)
        var col:=INK if bright else (SNOW if enabled else MUTED)
        txt(r.position+Vector2(24,36),label,25,col,display)
        # First edit in CONTRIBUTING.md. Keep the invitation short so it fits between
        # Stories and the arrow.
        if i==1:txt(r.position+Vector2(200,34),"Choose a tale",17,col)
        if enabled:txt(r.position+Vector2(390,36),"→",28,col)
        elif i==0:txt(r.position+Vector2(261,40),"No saved farm",17,MUTED)
    for i:int in 3:
        var key:String=["settings","mods","community"][i]
        var x:float=[0.,151.,279.][i]
        var width:float=[143.,119.,166.][i]
        choice(key,o+Vector2(x,593),key.capitalize(),width)
    txt(o+Vector2(3,692),file_notice,16,BRASS)
    mute_button()
    button("quit",Rect2(256,size.y-74,105,44),"Quit")
    if edition!="":txt(Vector2(376,size.y-55),edition,16,BRASS,bold,HORIZONTAL_ALIGNMENT_CENTER,89)
    var version_y:=size.y-(35 if edition!="" else 46)
    txt(Vector2(376,version_y),"v"+str(ProjectSettings.get_setting("application/config/version")),16,DIM,ui,HORIZONTAL_ALIGNMENT_CENTER,89)
    choice("farmers",size-Vector2(398,179),"Farmers   ·   "+farmers.names[farmers.active],346)
    var badge:=Rect2(size-Vector2(398,120),Vector2(346,80))
    hits["biomes"]=badge
    casing(badge)
    txt(badge.position+Vector2(22,29),"BIOME    /    CHANGE",13,BRASS,caps)
    txt(badge.position+Vector2(21,61),"Regional gardens",24,SNOW,display)
    txt(badge.position+Vector2(295,52),"→",24,BRASS)

func modes_view() -> void:
    var o:=sheet("Other modes","MOSSBECK    /    CHOOSE A LIFE")
    choice("farmers",o+Vector2(532,39),"Farmer   ·   "+farmers.names[farmers.active],290)
    for i:int in INDEX.size():
        button("pick"+str(i),Rect2(o+Vector2(42,162+54*i),Vector2(334,48)),INDEX[i],mode_index==i)
    var p:=o+Vector2(425,215)
    var status:String=["FARM","VILLAGE REQUESTS","CAREER    /    3 CLIENTS","COMMUNITY    /    PILOT","A GHOST STORY    /    3 CHAPTERS","SANDBOX","SCENARIO BUILDER","FIELD TOOLS","A FIELD MYSTERY"][mode_index]
    txt(p,status,15,BRASS,caps)
    txt(p+Vector2(0,70),INDEX[mode_index],38,SNOW,display)
    note(p+Vector2(0,123),EVERY[mode_index],543,PALE,23)
    if mode_index==8:
        if self_directed:txt(p+Vector2(383,230),"Independent",16,MINT,bold)
        choice("case_atlas",p+Vector2(0,205),"Choose a lesson    ·    %d / 12 solved"%course.grades.size(),367)
        choice("case_pace",p+Vector2(0,262),"Time   ·   Free exploration" if easy_visit else "Time   ·   60 seconds after landing",367)
    if mode_index==4:
        note(p+Vector2(0,241),"A gentle fantasy about human composting, with optional night watch. Saves separately.",512,MINT,19)
    if mode_index in [5,6]:choice("make_garden",p+Vector2(0,263),"Landscape & campaign studio",367)
    if mode_index==3:choice("coop_garden",p+Vector2(0,263),"Play the village garden",367)
    var label:String=["Start farm","Start challenge","Open practice","Wildfire exercise","Enter the orchard","Start creative","Choose rules","Start developer","Fly to the garden"][mode_index]
    if mode_index==8:label="Fly to "+course.cards[course.selected].place
    choice("enter_mode",p+Vector2(0,344),label+"   →",367,true)

## Each row takes its action from keys and its caption from labels at the same index.
## When adding a setting, change both lists and follow command() in controls.gd.
func settings_view() -> void:
    var o:=sheet("Settings","MOSSBECK    /    DISPLAY, SOUND AND CONTROLS")
    var keys:Array[String]=["quality","sound","rain_mix","screen","gain","zoom_gain","invert","digital"]
    var labels:Array[String]=["Graphics   ·   "+("Ultra" if ultra else ("Full" if high else "Light")),"Unmute all   ·   M" if muted else "Mute all   ·   M","Rain   ·   "+RAIN_LEVELS[rain_level],"Toggle full screen","Mouse look   ·   "+FEEL[gain],"Zoom   ·   "+FEEL[zoom_gain],"Scroll   ·   "+("Reversed" if invert_scroll else "Standard"),"Clock   ·   "+("Analogue" if analogue else "Digital")]
    for i:int in keys.size():
        button(keys[i],Rect2(o+Vector2(43+493*floori(i/4.),181+70*(i%4)),Vector2(473,57)),labels[i],false,false,21)
    button("step_mix",Rect2(o+Vector2(43,461),Vector2(473,57)),"Footsteps   ·   "+Soundscape.STEP_NAMES[step_level],false,false,21)
    button("sound_mix",Rect2(o+Vector2(536,461),Vector2(473,57)),"Sound mix   ›",true,false,21)
    pad_settings(o+Vector2(43,549),963.)

# Both Settings pages open this sheet. A level is a direct choice, so
# turning the music off never requires cycling through louder settings.
const MIX_ROWS:Array[String]=["music","birds","water","effects","rain","steps"]
const MIX_LABELS:Array[String]=["Music","Birdsong","Running water","Sound effects","Rain","Footsteps"]
const MIX_HINTS:Array[String]=["Parlour, seasons and time pin","Larks and wingbeats","Streams and the beck","Tools, animals and actions","Showers and downpours","Walking and running"]
const MIX_GAINS:Array[String]=["Off","25%","50%","75%","100%"]
var sound_parent:=""

func sound_view()->void:
    blocks.append(Rect2(Vector2.ZERO,size))
    draw_rect(Rect2(Vector2.ZERO,size),Color("061819a1"))
    var o:=sheet("Sound mix","MOSSBECK    /    SETTINGS")
    button("sound",Rect2(o+Vector2(620,39),Vector2(206,43)),"Unmute all   ·   M" if muted else "Mute all   ·   M",muted)
    var status:="You can turn music off and keep the sounds of the farm."
    if muted:status="All sound is muted. Unmute to hear your mix."
    elif mix_levels["music"]==0:status="Music is off. The farm keeps its own sounds."
    txt(o+Vector2(367,115),status,19,BRASS if muted else MINT)
    for i:int in MIX_ROWS.size():
        var group:=MIX_ROWS[i]
        var p:=o+Vector2(44,163+69*i)
        var fine:=i<4
        var setting:=mix_levels[group] if fine else (rain_level if group=="rain" else step_level)
        var on:=setting>0 if fine else setting!=2
        var count:=5 if fine else 3
        draw_circle(p+Vector2(10,27),6.,MINT if on and not muted else MUTED,false,2.,true)
        if on and not muted:draw_circle(p+Vector2(10,27),3.,MINT,true,-1.,true)
        txt(p+Vector2(33,23),MIX_LABELS[i],22,SNOW,bold)
        txt(p+Vector2(33,47),MIX_HINTS[i],16,DIM)
        var step:=620./count
        for j:int in count:
            var n:=j if fine else 2-j
            var label:=MIX_GAINS[n] if fine else RAIN_LEVELS[n]
            var box:=Rect2(p+Vector2(353+step*j,4),Vector2(step-8.,46))
            button("listen_"+group+"_"+str(n),box,label,setting==n)
        if i<5:draw_line(p+Vector2(0,61),p+Vector2(966,61),Color("63827666"),1.)
    draw_line(o+Vector2(43,578),o+Vector2(1011,578),EDGE,1.)
    txt(o+Vector2(44,624),"Saved on this Mac" if OS.get_name()=="macOS" else "Saved on this device",18,PALE)
    button("mix_defaults",Rect2(o+Vector2(784,594),Vector2(226,44)),"Restore mix defaults")

func adjust_slider(id:int,x:float) -> void:
    var fraction:=clampf((x-(size.x*.5-445.))/352.,0.,1.)
    draft.values[id]=roundi(fraction*Rules.BOUNDS[id])

func scenario_view() -> void:
    var o:=sheet("Custom scenario","NEW FARM    /    YORKSHIRE UPLANDS")
    choice("biomes",o+Vector2(594,39),"Regional cases",218)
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
    tailor_tick(dt)
    legacy_tick(dt)
    museum_tick(dt)
    if menu!="Start" or front!="survival":
        if board:
            board.queue_free()
            board=null
        return
    if not board:
        board=Board.new()
        add_child(board)
        Tailor.wear(board.person.rig,outfit)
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
    txt(Vector2(52,66),trail.T.habitat(trail.pos)+"   /   %d of 7 seen"%state.diary.count(),23,SNOW,display)
    panel(Rect2(size.x-425,26,395,65),NIGHT,18)
    txt(Vector2(size.x-400,66),"B  Bestiary       F4  Return to farm",20,SNOW,bold)
    var target:=trail.T.SITES[trail.destination]-trail.pos
    var pin:=Vector2(c.x,56)
    var arrow:=target.normalized().rotated(trail.yaw)
    panel(Rect2(pin.x-196,23,392,69),NIGHT,15)
    var hub:=pin-Vector2(164,0)
    draw_arc(hub,19.,0,TAU,36,BRASS,2.,true)
    draw_line(hub-arrow*11,hub+arrow*13,MINT,3.,true)
    draw_circle(hub+arrow*13,4.,BRASS)
    txt(pin+Vector2(-132,-3),trail.T.PLACES[trail.destination]+"   ·   "+trail.T.bearing(target)+"   "+str(roundi(target.length()))+" m",18,SNOW,bold)
    txt(pin+Vector2(-132,21),"R   Routes     ·     %d / 30 notes"%state.holding.discoveries(),16,BRASS)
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

const Trails:=preload("res://sim/trails.gd")
var stories:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/valley_notes.json"))
var narrator:=0
var saying:=""
var voice_rng:=RandomNumberGenerator.new()
func remark(speaker:int)->String:
    var key:=str(["owlwords","mabel","kit"][speaker])
    var groups:Array=stories[key]
    var lines:Array=groups[floori(posmod(W.Season.month(state.minute)-2,12)/3.)]
    var chosen:=voice_rng.randi_range(0,lines.size()-1)
    if str(lines[chosen])==saying:chosen=(chosen+1)%lines.size()
    saying=str(lines[chosen])
    return saying

func ramble_book()->void:
    var r:=ramble
    var h:=state.holding
    draw_rect(Rect2(Vector2.ZERO,size),Color("0922229c"))
    var o:=sheet("Mossbeck market" if r.town else "Across the valley","WEEKLY EXCHANGE" if r.town else "FIELD NOTES    /    %d OF 30"%h.discoveries(),"Walk")
    hits["walk_more"]=hits["front_back"]
    hits.erase("front_back")
    if r.town:
        var week:=floori(state.day()/7.)
        txt(o+Vector2(44,193),"Week %d    ·    %d p    ·    %s"%[week+1,state.trade.pennies,"Village steward" if h.trust>=8 else ("Known grower" if h.trust>=3 else "Visitor")],21,MINT,bold)
        var names:Array[String]=["Harvest supper","Seed Saturday","Orchard work party","Winter store"]
        var prompts:Array[String]=["The supper club needs fruit. Keep the best for market or share an apple?","A neighbour wants a stall at the seed fair. Donate an apple for their lunch?","The pruning group forgot lunch. Share a piece of fruit with them?","The village pantry is short this week. Will you share an apple?"]
        txt(o+Vector2(44,247),names[week%4],29,SNOW,display)
        note(o+Vector2(44,286),prompts[week%4],932,PALE,19)
        choice("trail_give",o+Vector2(44,348),"Share an apple",294,true)
        choice("trail_sell",o+Vector2(354,348),"Sell apple  ·  %d p"%state.trade.price(0),293)
        choice("trail_logs",o+Vector2(661,348),"Buy two logs  ·  2 p",315)
        choice("trail_speak",o+Vector2(44,405),"Talk to Mabel",294)
        choice("trail_kit",o+Vector2(354,405),"Talk to Kit",293)
        choice("trail_council",o+Vector2(661,405),"Host a workday  ·  4 p",315)
        txt(o+Vector2(46,500),"Basket   ·   %d apples       %s"%[state.garden.basket[0],"Shared this week" if h.shared==week else "New invitation"],18,BRASS,bold)
        note(o+Vector2(45,548),r.report,933,SNOW,21)
        return
    for j:int in 6:
        choice("trail_page"+str(j),o+Vector2(38+164*j,168),Trails.ROUTES[j],156,j==r.page)
    for j:int in 5:
        var i:=r.page*5+j
        var a:=o+Vector2(46,240+j*67)
        var d:=Trails.SITES[i]-r.pos
        var seen:=bool(h.stamps&(1<<i))
        txt(a+Vector2(0,20),("✓  " if seen else "")+Trails.PLACES[i]+"    ·    "+Trails.bearing(d)+"  "+str(roundi(d.length()))+" m",21,MINT if seen else SNOW,bold)
        txt(a+Vector2(0,45),Trails.HINTS[i] if seen else "Walk close and press E to make a note.",17,PALE)
        choice("trail_pin"+str(i),a+Vector2(655,0),"Mark",118,r.destination==i)
        choice("trail_go"+str(i),a+Vector2(789,0),"Visit",163)
    choice("trail_go20",o+Vector2(44,597),"Town square",206,true)
    choice("trail_animals",o+Vector2(265,597),"Bestiary",161)
    txt(o+Vector2(455,626),"Mark sets a bearing. Visit takes you to the path.",17,BRASS)

var show_figures:=false
func company(h:W.Holding)->String:
    if not h.worker:
        if state.stamina<30:return "Nell’s catching her breath"
        if state.common.build(Shelf.NELL)>.55:return "Nell makes light work of the beds"
        return "Nell’s tending the beds"
    var who:="Our volunteer" if h.worker==1 else "Our farmhand"
    if state.common.breath<20:return who+" is catching a breath"
    if h.spirit<38:return who+" needs a break"
    if h.spirit<52:return who+" looks tired"
    return who+(" has found a rhythm" if state.common.build(Shelf.HAND)>.4 else " is settling in")

var yard_tab:=0
var yard_note:=""
var yard_at:=Vector2.ZERO
const TABS_YARD:Array[String]=["People","Livestock","Soil & cover","Power & heat","Habitats","Rota","Build"]
func yard_view()->void:
    draw_rect(Rect2(Vector2.ZERO,size),Color("031a1a80"))
    var h:=state.holding
    var f:=state.water
    var o:=sheet("Farm & crew","%d p    •    %d TIME POINTS"%[state.trade.pennies,state.points()],"Close")
    if yard_tab==0:
        choice("slate",o+Vector2(602,39),"Sharing shelf",222)
        choice("figures",o+Vector2(399,39),"Hide figures" if show_figures else "Show figures",184,show_figures)
    for j:int in TABS_YARD.size():choice("yardtab"+str(j),o+Vector2(42+j*140,163),TABS_YARD[j],132,j==yard_tab)
    if yard_tab==7:
        family_view(o)
        return
    if yard_tab==6:
        fields_view(o)
        return
    var rows:Array[Array]=[]
    var body:=""
    match yard_tab:
        0:
            var mood:="Time for a sit down" if h.energy<25 else ("A long day" if h.morale<38 else ("Getting into the swing of it" if h.strength()>3 else "Ready for the day"))
            body=mood+"    ·    "+company(h)
            if show_figures:body="Energy %d   ·   Morale %d   ·   Health %d   ·   Strength %d   ·   Trust %d   ·   Nell’s stamina %d   ·   Crew morale %d"%[h.energy,h.morale,h.health,h.strength(),h.trust,state.stamina,h.spirit]
            rows=[
                ["meal","Dinner from the basket","One bean serving or apple. A bean meal supports the next day’s practice."],
                ["idle","Stay a while","Return to real time with a clear view and a quieter score. H brings the HUD back."],
                ["ask","Ask Professor Lint","The goggled owl, Mabel and Kit have seasonal advice."],
                ["volunteer","Invite a volunteer","Word gets round when you share food or lend a hand."],
                ["employee","Offer paid work","3 p now and at midnight. Missed wages hurt morale."],
                ["restteam","Tea break","A pot for two costs 1 p. Sit together when the work feels heavy."]]
        1:
            body="Run litter %d    ·    Slug activity %d / 100    ·    Poached patches %d"%[h.litter,h.slugs,h.compacted]
            rows=[
                ["dog",("Gather sheep" if not h.herd else "Heel") if h.dog else "Adopt Bracken","Call the collie to the flock or back to your side."],
                ["hens","Move tractor" if h.hens>=0 else "Build chicken tractor","East field  ·  %d days here. Hens scratch the surface at dawn."%h.hen_days],
                ["ducks" if h.ducks or h.fields.index(h.P.DUCK)>=0 else "duck_plan","Release ducks" if h.ducks or h.housed(state.minute) else ("House under way" if h.fields.index(h.P.DUCK)>=0 else "Place duck house"),"Release once daily. They hunt slugs and swim if you dig a pond."],
                ["automatic","Dawn release  ·  "+("On" if h.duck_auto else "Off"),"At 07:00, open the duck run once. Keep muck out of the beck."],
                ["pens","Build animal homes","Choose animals, fence height and a site. Check water, escapes and sales."],
                ["pigs","Move pig hurdles" if h.pigs>=0 else "Build pigsty","%d days here. Wet ground or over five days can reduce drainage."%h.pig_days]]
        2:
            body="Greens %d    ·    Browns %d    ·    Compost %d    ·    %s"%[h.green,h.brown,state.compost_left(),"Heap idle" if h.heap<0 else "%d days left"%h.batch_days(state.minute)]
            rows=[
                ["compost","Compost & spreading","Follow the manure from your pens to the heap and feed a bed."],
                ["blend","Mix compost","One green and one brown. A finished batch yields three portions."],
                ["litter","Collect bedding","Bag manure and straw. Two units make one pair for the heap."],
                ["net","Rig shade net","Over 3 × 5 m. Slower drying and less light. Aim at open soil first."],
                ["tunnel","Raise polytunnel","Warmer, sheltered soil. Rain runs off both sides. Check water."],
                ["clear","Take down cover","Current plot    ·    "+h.LABELS[h.cover]+"    /    One frame to move between beds."]]
        3:
            var watts:=0
            var air:=state.air()
            if state.home.panels and state.sun_direction().y>0.:watts=60 if air.cloud>.52 else 120
            for field:PackedInt64Array in h.fields.pens:
                if field[Pasture.READY]<=state.minute and field[Pasture.ROOF]&Pasture.SOLAR and air.cloud<.85 and absf(12.-floorf(posmod(state.minute,1440)/60.)-.5)<air.day_length*.5:watts+=60
            body="Battery %d / 600 Wh    ·    Solar ~%d W    ·    Wheel stored %d Wh    ·    %d logs"%[state.home.charge,watts,h.hydro_wh,h.logs]
            rows=[
                ["mill","Uncouple wheel" if h.wheel else "Connect wheel","Only outgoing water turns the generator. Standing water adds no power."],
                ["tank","Trace rainfall","Shed roof → 240 L tank → overflow. Tank %.1f L. Well %.1f L."%[f.butt*.001,f.aquifer*.001]],
                ["burn","Feed hearth","One log gives eight hours. A warm winter night improves recovery."],
                ["stoke","Winter timer  ·  "+("On" if h.auto_fire else "Off"),"At midnight, light the hearth in winter if a log is available."],
                ["supply","Check supplies","Buy logs at the town square or visit the first stop of each trail."]]
        4:
            body="Small refuges    /    Lens 8 shows likely activity close to each site."
            rows=[
                ["wall","Stone wall   ·   built" if h.wall else "Build a sunny wall","East field (10, 8). Lizards hunt small insects on warm days."],
                ["pond","Pond   ·   dug" if h.pond else "Dig a wildlife pond","Hollow (4, −4). Frogs take small slugs on milder nights."],
                ["ivy","Plant ivy here","Face soil near a dry stone wall for a climber. On open soil it trails."],
                ["ivy_view","Find ivy   ·   %d / 16"%state.garden.soil.ivy.size(),"Visit the next cutting. A warm, moist growing season helps it spread."],
                ["manual","Read the Almanac","Compare scent, mixed cover and flowers. See who eats whom."],
                ["today","This month","Advice for this Yorkshire season."]]
        5:
            body=company(h)+"   ·   "+str(h.RESULTS[h.last_task])
            var tasks:=["Collect two units of used bedding for greens and browns.","Mix one batch when the heap is free and both ingredients are in.","Rotate after four days if the next pitch is free of crops.","Move the hurdles after four days. Wet soil is still at risk."]
            for k:int in 4:
                rows.append(["duty"+str(k),str(h.JOBS[k])+("   ·   On" if h.tasks&(1<<k) else "   ·   Off"),tasks[k]])
            rows.append(["rota_off","Clear rota","One job at seven each morning. Tired helpers take a rest."])
    if yard_tab==1:
        body="%d bedding   ·   %s   ·   %s"%[h.litter,"Slugs about" if h.slugs>40 else "Few slugs","Trampled" if h.compacted else "Firm turf"]
        choice("farm_family",o+Vector2(516,213),"Lambing book",230)
        choice("farm_pond_view" if h.pond else "farm_pond",o+Vector2(760,213),"Watch duck pond" if h.pond else "Dig duck pond",250)
    var px:=mini(21,floori(965.*21./maxf(1.,bold.get_string_size(body,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x)))
    txt(o+Vector2(47,250),body,px,BRASS,bold,HORIZONTAL_ALIGNMENT_LEFT,970.)
    for j:int in rows.size():
        var p:=o+Vector2(44,263+(51 if rows.size()>5 else 59)*j)
        var row:Array=rows[j]
        choice("farm_"+str(row[0]),p,str(row[1]),260)
        note(p+Vector2(284,24),str(row[2]),663,PALE,17)
    if yard_tab in [0,1]:
        var l:=h.leys
        var label:="Six before tea" if state.garden.rules.neighbours() and l.available(state.day()) else "Practise the drive"
        choice("farm_drive",o+Vector2(44,575),label,260,true)
        var brief:="Play as Bracken   ·   Choose a meadow and bring six ewes through the gate."
        if l.last>=0:
            brief="%s   ·   %d%% cover   ·   %d rotations   ·   %s"%[l.NAMES[l.last],l.cover(l.last,state.day()),l.rounds,"Kit’s ready" if l.available(state.day()) else "Next visit tomorrow"]
        note(o+Vector2(328,599),brief,661,PALE,17)
        note(o+Vector2(45,644),yard_note,962,MINT,16)
    else:note(o+Vector2(45,604),yard_note,962,MINT,19)

const Cabinet:=preload("res://render_3d/cabinet.gd")
var cabinet:Cabinet
var regions:=preload("res://sim/regions.gd").new()
var wildlife_card:=false
var case_parent:="home"
const Visit:=preload("res://render_3d/inspector.gd")
var visit:Visit
const Course:=preload("res://sim/field_course.gd")
var course:=Course.new()
var reviewing:=false
var after_review:=false
var linking:=false
var self_directed:=false
const Comparison:=preload("res://sim/field_return.gd")
var easy_visit:=false

func surveying()->bool:return visit!=null and visit.screen==Visit.FIELD

func museum_tick(_dt:float)->void:
    if menu!="Start" or front!="biomes":
        if cabinet:
            cabinet.queue_free()
            cabinet=null
        return
    if not cabinet:
        cabinet=Cabinet.new()
        add_child(cabinet)
    cabinet.display(regions.item())

func region_page()->void:
    var r:=regions
    var o:=sheet("Restoration cases","REGIONAL FIELD VISITS    /    TWO DECISIONS PER VISIT")
    for i:int in 5:choice("atlas_site"+str(i),o+Vector2(42+196*i,162),r.TITLES[i],185,r.site==i)
    if cabinet:draw_texture_rect(cabinet.get_texture(),Rect2(o+Vector2(60,214),Vector2(330,330)),false)
    var a:=o+Vector2(435,264)
    txt(a,r.SITE[r.site],25,SNOW,display)
    if r.stage<2:
        note(a+Vector2(0,50),r.START[r.site] if r.stage==0 else r.NEXT[r.site],558,PALE,19)
        for i:int in 2:choice("atlas_"+("a" if i==0 else "b"),a+Vector2(0,141+58*i),str(r.CHOICES[r.site][r.stage][i]),541)
    else:
        note(a+Vector2(0,66),"Visit complete    /    %d of 2 choices helped the site."%r.score,510,SNOW,22)
        choice("atlas_retry",a+Vector2(0,143),"Try a different approach",420,true)
    note(a+Vector2(0,286),r.last if r.last!="" else "These visits leave your Yorkshire farm untouched.",537,MINT,19)
    if r.site<4 and not wildlife_card:choice("regional_garden",a+Vector2(0,334),"Tend this garden    →",311,true)
    if r.site in [1,2,3]:
        choice("atlas_wild",o+Vector2(508,92),"Wildlife   /   "+("Hide" if wildlife_card else "Read"),251,wildlife_card)
        if wildlife_card:
            for key:String in ["atlas_a","atlas_b","atlas_retry"]:hits.erase(key)
            plate(Rect2(o+Vector2(421,222),Vector2(602,399)),17)
            txt(a+Vector2(18,24),"Leave a way through",30,BRASS,display)
            var visitor:="snakes" if r.site==2 else "snakes or scorpions"
            note(a+Vector2(18,87),"A gap under a rock may shelter "+visitor+". Leave animals undisturbed. Give them space and choose another path. No reward depends on a closer look.",504,SNOW,22)
            note(a+Vector2(18,266),"A local guide can tell you which species live here. There is no need to handle wildlife to record a sighting.",515,PALE,19)
    if r.site==4:note(o+Vector2(52,572),"Restricted site. No food crops.",333,BRASS,19)
    else:
        var id:=r.item().trim_prefix("flora_")
        var title:="Compare climates" if r.site==0 else "Explore plants"
        if r.specimen>=0:title=id.capitalize()
        choice("atlas_plant",o+Vector2(51,530),title+"   →",329)
        note(o+Vector2(53,599),str(r.PURPOSE.get(id,"Browse the 3D collection.")),356,PALE,16)

func course_page()->void:
    var c:=course
    var item:=c.cards[c.selected]
    var o:=sheet("Inspector Gardener","FIELD SCHOOL    /    %d OF 12 SOLVED      ·      %d RETURNS"%[c.grades.size(),c.returns.size()])
    choice("case_level",o+Vector2(588,39),"Mode    ·    Independent" if self_directed else "Mode    ·    Guided",234,self_directed)
    for i:int in 4:
        choice("case_region"+str(i),o+Vector2(43+245*i,169),item.REGIONS[i],230,i==item.region)
    for row:int in 3:
        var n:=item.region*3+row
        var card:=c.cards[n]
        var pos:=o+Vector2(43,248+112*row)
        var rect:=Rect2(pos,Vector2(425,98))
        var hot:=n==c.selected
        var ink:=INK if hot else SNOW
        hits["case_pick"+str(n)]=rect
        enamel(rect,hot,rect.has_point(pointer),false)
        txt(pos+Vector2(19,38),"%02d    "%(n+1)+card.place,23,ink,display)
        txt(pos+Vector2(19,70),card.owner+"’s garden" if self_directed and not reviewing else card.topic,17,ink,ui)
        if c.grades.has(card.key):
            var count:=c.grades[card.key]
            txt(pos+Vector2(321,68),"✓  %d / 4"%count,17,Color("295440") if hot else MINT,bold)
            if c.returns.has(card.key):txt(pos+Vector2(331,34),"RETURN",12,ink,caps)
            if c.independent.has(card.key):
                draw_circle(pos+Vector2(302,61),10,Color("9B5A36") if hot else BRASS,true,-1,true)
                centre(pos+Vector2(302,66),"I",13,SNOW if hot else INK,bold)
    var b:=o+Vector2(508,267)
    if reviewing and c.grades.has(item.key):
        var returned:=c.returns.has(item.key)
        var report:=Comparison.new(item.key) if returned and after_review else null
        txt(b,"RETURN NOTES     /     "+report.after.to_upper() if report else "LINT’S FIELD NOTES     /     %d OF 4 CLUES"%c.grades[item.key],15,BRASS,caps)
        note(b+Vector2(0,45),report.takeaway if report else item.lesson,467,SNOW,20)
        txt(b+Vector2(0,151),"WHAT TO WATCH NEXT" if report else "A FOLLOW-UP TO TRY",14,MINT,caps)
        note(b+Vector2(0,190),report.next_check if report else item.test,470,PALE,19)
        choice("case_review",b+Vector2(0,270),"Back to letter",216)
        if returned:choice("case_compare",b+Vector2(230,270),"First visit" if report else "Return notes",236,true)
        else:choice("case_trial",b+Vector2(230,270),"See what changed",236,true)
        txt(o+Vector2(46,632),item.topic+"    ·    "+item.place,17,BRASS,ui)
        choice("case_link",o+Vector2(508,597),"Compare gardens    ·    "+item.theme(),465)
        return
    txt(b,"FIELD LETTER    /    "+item.owner.to_upper(),15,BRASS,caps)
    note(b+Vector2(0,47),"“"+item.question+"”",474,SNOW,24)
    var mission:=item.brief
    if self_directed:mission="Start with the grower’s question. Gather evidence in the garden, then make your case to Professor Lint."
    note(b+Vector2(0,122),mission,473,PALE,20)
    if c.grades.has(item.key):
        choice("case_review",b+Vector2(0,206),"Lint’s notes",215)
        choice("case_trial",b+Vector2(232,206),"See what changed",233)
    else:txt(b+Vector2(0,231),"Choose two clues to earn an independent seal." if self_directed else "Return to the owl with a diagnosis and a plan.",18,MINT,bold)
    choice("case_pace",b+Vector2(0,264),"Free exploration" if easy_visit else "60 s to scout",215)
    choice("case_fly",b+Vector2(232,264),"Fly to this plot   →",233,true)
    var footer:="Guided    ·    Follow gold on foot. Blue shows movement in the garden. Trace the links in your casebook."
    if c.grades.size()==12:footer="Field course complete   ·   Revisit any garden to compare all four observations."
    if c.returns.size()==12:footer="All twelve gardens revisited. Your field record is complete."
    if self_directed:footer="Independent    ·    %d / 12 seals earned    ·    Pick two clues and defend your reasoning."%c.independent.size()
    if c.warning:footer=c.warning
    txt(o+Vector2(46,632),footer,17,BRASS,ui)

# Each cover leads to its existing campaign and its own persistence rules.
const BOOK_KEYS:Array[String]=["story","wormfood","inquiries","referrals"]
const BOOK_NAMES:Array[String]=["Inheritance","Wormfood","Inspector Gardener","The Consultant"]
const BOOK_COPY:Array[String]=[
    "Dad’s left you the keys, a stack of bills and one good orchard. Follow an owl down to the sick beck.",
    "The residents of a haunted croft have one last request. Give their memories a home among the fruit trees.",
    "Parachute into twelve troubled gardens. Follow the clues and talk through each case with Professor Lint.",
    "Your first client has a struggling market garden. Earn a referral and see where the next letter takes you."
]
var story_parent:="modes"
var story_pick:=0

func stories_view()->void:
    var o:=(size*.5-Vector2(585,321)).round()
    plate(Rect2(o,Vector2(1170,642)),25)
    txt(o+Vector2(42,50),"MOSSBECK    /    THE LIBRARY",15,BRASS,caps)
    txt(o+Vector2(39,111),"Stories",52,SNOW,display)
    choice("front_back",o+Vector2(952,57),"Back",172)
    for i:int in BOOK_KEYS.size():
        var q:=o+Vector2(40+275*i,144)
        var r:=Rect2(q,Vector2(263,421))
        hits[BOOK_KEYS[i]]=r
        if r.has_point(pointer):story_pick=i
    for i:int in BOOK_KEYS.size():
        var r:=hits[BOOK_KEYS[i]]
        var selected:=i==story_pick
        var q:=r.position
        var dye:Color=[Color("814532"),Color("353451"),Color("225248"),Color("385268")][i]
        panel(r.grow(3),BRASS if selected else BRONZE,10)
        panel(r,LINEN,8)
        panel(Rect2(q,Vector2(263,168)),dye,7)
        draw_rect(Rect2(q+Vector2(0,157),Vector2(263,11)),dye)
        bookplate(q+Vector2(132,84),i,dye)
        txt(q+Vector2(18,211),BOOK_NAMES[i],23 if i==2 else 27,INK,display)
        note(q+Vector2(19,246),BOOK_COPY[i],225,INK,17)
        var tab:=Rect2(q+Vector2(12,361),Vector2(239,48))
        panel(tab,dye if selected else Color("ddc89f"),6,BRONZE)
        centre(tab.get_center()+Vector2(0,7),str(["Read Dad’s letter","Visit the croft","Open casebook","Open office"][i]),18,SNOW if selected else INK)
    var hint:="Your farm, casebook and consultancy each keep their own progress."
    if files.rows.has("resume"):hint="Inheritance keeps one previous autosave in Load farm under “Before story”. Manual saves stay in place."
    txt(o+Vector2(34,611),file_notice if file_notice!="" else hint,17,BRASS if file_notice!="" else PALE,ui,HORIZONTAL_ALIGNMENT_CENTER,1102)

# Small two-ink bookplates, drawn at canvas resolution so the fine lines
# scale with the engraved UI and don't require a separate texture atlas.
func bookplate(p:Vector2,i:int,dye:Color)->void:
    for radius:float in [65.,69.]:draw_arc(p,radius,0.,TAU,96,BRASS,1.6,true)
    for sign_x:float in [-1.,1.]:
        var end:=p+Vector2(sign_x*107.,0.)
        draw_line(p+Vector2(sign_x*69.,0.),end,BRASS,2.,true)
        draw_circle(end,3.,BRASS)
        for j:int in 3:
            var root:=end-Vector2(sign_x*(11+9*j),0.)
            for side:float in [-1.,1.]:
                draw_line(root,root+Vector2(sign_x*8.,side*(8+j*4)),BRASS,3.,true)
    match i:
        0:
            draw_arc(p-Vector2(19,19),18.,0.,TAU,48,BRASS,7.,true)
            draw_circle(p-Vector2(19,19),5.,SNOW)
            draw_line(p-Vector2(7,7),p+Vector2(35,35),BRASS,8.,true)
            for j:int in 2:
                var a:=p+Vector2.ONE*(15+j*13)
                draw_line(a,a+Vector2(-13,13),SNOW,7.,true)
        1:
            draw_circle(p-Vector2(19,20),20.,SNOW)
            draw_circle(p-Vector2(11,27),19.,dye)
            for j:int in 6:
                draw_circle(p+Vector2(34*sin(j*2.3),-14.-26.*absf(cos(j*1.3))),2.,BRASS)
            for j:int in 3:
                var a:=p+Vector2(-31+29*j,23+6*sin(j*2.5))
                draw_line(a,a-Vector2(1,18),SNOW,5.,true)
                draw_arc(a-Vector2(0,15),12.,PI,TAU,30,BRASS,8.,true)
                draw_line(a+Vector2(-12,-14),a+Vector2(12,-14),BRASS,3.,true)
            draw_arc(p+Vector2(1,86),57.,-2.3,-.84,32,BRASS,2.,true)
        2:
            draw_arc(p-Vector2(12,12),28.,0.,TAU,48,BRASS,6.,true)
            draw_line(p+Vector2.ONE*9,p+Vector2.ONE*37,BRASS,10.,true)
            draw_arc(p-Vector2(12,12),16.,PI,4.6,15,SNOW,3.,true)
            draw_line(p-Vector2(12,0),p+Vector2(1,-22),MINT,3.,true)
            draw_circle(p-Vector2(12,15),5.,MINT)
        3:
            panel(Rect2(p-Vector2(43,27),Vector2(86,55)),SNOW,3,BRASS)
            for side:float in [-1.,1.]:
                draw_line(p+Vector2(42*side,-25),p+Vector2(0,6),dye,3.,true)
                draw_line(p+Vector2(42*side,26),p+Vector2(12*side,-2),dye,2.,true)
            draw_circle(p+Vector2(0,4),10.,WINE)
            draw_circle(p+Vector2(0,4),4.,BRASS)
