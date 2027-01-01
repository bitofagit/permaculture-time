extends RefCounted
## The existing handlers consume logical buttons and keys. Only the input
## boundary sees physical codes. Prompts use the same table in reverse.
## A layout is shared by pads of the same family, never stored in a farm.
const KEYBOARD:=0
const WALK:=1
const MAP:=2
const LT:=1000 # separate namespace from all Godot joypad buttons
const RT:=1001
const FAMILIES:=["Xbox","Nintendo","PlayStation"]
const KEYS:={
    KEY_W:"Forward",KEY_S:"Backwards",KEY_A:"Strafe left",KEY_D:"Strafe right",
    KEY_SPACE:"Jump / climb",KEY_SHIFT:"Sprint (hold)",KEY_E:"Interact / plant",KEY_V:"Change view",
    KEY_G:"Goggles",KEY_X:"Lens / ideal growth",KEY_Z:"Local growth / undo",KEY_K:"Plants",
    KEY_Q:"Back / stow",KEY_I:"Tool list",KEY_0:"Stow tool",KEY_TAB:"Toggle pointer",
    KEY_P:"Ponder / plan",KEY_B:"Bird’s-eye / bestiary",KEY_N:"Face north",KEY_T:"Pin time / hop off",
    KEY_O:"Play / pause",KEY_F:"Time speed / favourite",KEY_U:"Fast growth",KEY_Y:"Reverse",
    KEY_BACKSPACE:"Return to pin",KEY_C:"Clock display",KEY_R:"Rest",KEY_J:"Journal / laptop",
    KEY_F2:"Neighbours",KEY_F3:"Forecast",KEY_F4:"Valley walk",KEY_F5:"Save & load",
    KEY_1:"Tool 1",KEY_2:"Tool 2",KEY_3:"Tool 3",KEY_4:"Tool 4",KEY_5:"Tool 5",
    KEY_H:"Hide HUD",KEY_M:"Survey map / menu mute",KEY_L:"Graphics",KEY_HOME:"Return to gate",
    KEY_LEFT:"Look left",KEY_RIGHT:"Look right",KEY_UP:"Look up",KEY_DOWN:"Look down",
    KEY_EQUAL:"Zoom in",KEY_MINUS:"Zoom out",KEY_F11:"Full screen",KEY_6:"No-dig planting",KEY_7:"Light lens",KEY_8:"Wildlife lens",KEY_9:"Close lens",KEY_F9:"Farm & crew",KEY_F10:"Farm book"
}
const BUTTONS:=[JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_LEFT_STICK,JOY_BUTTON_RIGHT_STICK,
    JOY_BUTTON_X,JOY_BUTTON_Y,LT,RT,JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER,
    JOY_BUTTON_BACK,JOY_BUTTON_START,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN,
    JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]
const ON_FOOT:=["Jump / climb","Back / stow","Sprint (press once)","Change view",
    "Goggles","Plants","Local growth / zoom","Work / ideal / zoom","Goggles / hold + side to plan","Pin time",
    "Journal / hold pointer","Menu","Journal","Interact / plant","Tool list","Lens / laptop / speed"]
const IN_MENU:=["Select / paint / record","Back / cancel","Play / valley sprint","Tilt / fine control",
    "Bird’s-eye / binoculars","Plants / bestiary","Zoom out","Zoom in","Ponder / previous","Time / next",
    "Journal / hold play","Menu","Up / almanac","Down / stow","Left / tools","Right / speed"]
const RESERVED:=[KEY_NONE,KEY_UNKNOWN,KEY_ESCAPE,KEY_CTRL,KEY_ALT,KEY_META,KEY_ENTER,KEY_KP_ENTER,
    KEY_F1,KEY_F6,KEY_F7,KEY_F8,KEY_END,KEY_KP_ADD,KEY_KP_SUBTRACT,KEY_PLUS,KEY_COMMA,
    KEY_LESS,KEY_PERIOD,KEY_GREATER,KEY_BRACKETLEFT,KEY_BRACKETRIGHT]
const CAPS:={
    "Nintendo":["B","A","Y","X","−","Home","+","L3","R3","L","R","↑","↓","←","→","Capture","ZL","ZR"],
    "Xbox":["A","B","X","Y","View","Guide","Start","L3","R3","LB","RB","↑","↓","←","→","Share","LT","RT"],
    "PlayStation":["Cross","Circle","Square","Triangle","Create","PS","Options","L3","R3","L1","R1","↑","↓","←","→","Mute","L2","R2"]
}
var path:=""
var config:=ConfigFile.new()
var family:="Xbox"
var device_name:=""
var override_family:=""
# Each slot is [primary, optional extra]. Every physical code occurs at
# most once in a context. Reverse lookup also catches arbitrary paddle IDs.
var slots:Array[Dictionary]=[{},{},{}]
var lookup:Array[Dictionary]=[{},{},{}]
var key_labels:Dictionary[String,String]={}
# The Mac media row can consume F9 and F10. Aliases stay outside slots
# so they never displace a player's custom key or alter saved profiles.
var farm_shortcuts:Dictionary[int,int]={}
var tokens:=RegEx.new()
var tab:=WALK
var page:=0
var pending:=-1
var extra:=false
var timeout:=0.
var notice:=""
var parent_menu:=""
var reset_armed:=false

## Choose a starting layout from the device name. Keep the printed button names and
## their physical positions separate. For example, A can be the right or bottom
## button.
static func detect(label:String)->String:
    var s:=label.to_lower()
    if "dualsense" in s or "dualshock" in s or "playstation" in s or "ps4" in s or "ps5" in s or s=="wireless controller" or "sony" in s:return "PlayStation"
    if "xbox" in s or "xinput" in s:return "Xbox"
    if "nintendo" in s or "switch" in s or "pro controller" in s or "8bitdo pro 3" in s:return "Nintendo"
    return "Xbox"

func _init()->void:
    tokens.compile("\\b(?:WASD|Space|Tab|Home|Backspace|Shift|0(?=   (?:Stow|Pan))|(?<=Press )0|F[1-9][0-9]?|[A-Z])\\b")
    load_profile("")

func load_profile(filename:String)->void:
    path=filename
    config.clear()
    if path and FileAccess.file_exists(path) and config.load(path)!=OK:config.clear()
    restore(KEYBOARD)
    connect_pad(device_name)

func connect_pad(label:String)->void:
    pending=-1
    device_name=label
    notice=""
    reset_armed=false
    override_family=str(config.get_value("layout",str(label.hash()),""))
    if override_family not in FAMILIES:override_family=""
    family=detect(label) if override_family.is_empty() else override_family
    restore(WALK)
    restore(MAP)

func cycle_layout()->void:
    var next:=FAMILIES.find(override_family)+1
    config.set_value("layout",str(device_name.hash()),"" if next>=FAMILIES.size() else FAMILIES[next])
    connect_pad(device_name)
    save("Layout set to "+family)

func section(scope:int)->String:
    return "keyboard" if scope==KEYBOARD else family+("_walk" if scope==WALK else "_map")

func defaults(scope:int,slot:int)->int:
    if scope!=KEYBOARD and family=="Nintendo" and slot in [JOY_BUTTON_A,JOY_BUTTON_B]:return 1-slot
    return slot

func valid(scope:int,code:int)->bool:
    if scope==KEYBOARD:return code>0 and code<KEY_UNKNOWN and code not in RESERVED and OS.get_keycode_string(code as Key)!=""
    return code in [LT,RT] or (code>=0 and code<JOY_BUTTON_MAX)

func restore(scope:int,reset:bool=false)->void:
    var source:Variant=config.get_value(section(scope),"slots",{}) if not reset else {}
    var table:Dictionary=source if source is Dictionary else {}
    var ids:Array=KEYS.keys() if scope==KEYBOARD else BUTTONS
    var seen:Dictionary={}
    var safe:=true
    for id:int in ids:
        var pair:Variant=table.get(id,[defaults(scope,id),-1])
        var values:Array=pair if pair is Array else []
        if values.size()!=2:
            safe=false
            break
        for i:int in 2:
            var raw:Variant=values[i]
            var code:int=raw if raw is int else -2
            if i==1 and code==-1:continue
            if not valid(scope,code) or seen.has(code) or (scope==KEYBOARD and (i==1 or (code==KEY_SHIFT and id!=KEY_SHIFT))):
                safe=false
                break
            seen[code]=true
    for id:int in ids:
        var fallback:=[defaults(scope,id),-1]
        slots[scope][id]=table.get(id,fallback) if safe else fallback
    index_scope(scope)

func index_scope(scope:int)->void:
    lookup[scope].clear()
    for id:int in slots[scope]:
        for code:int in slots[scope][id]:
            if code>=0:lookup[scope][code]=id
    if scope==KEYBOARD:
        key_labels.clear()
        for id:int in KEYS:
            if id!=primary(KEYBOARD,id):key_labels[key_name(id)]=key_name(primary(KEYBOARD,id))
        farm_shortcuts.clear()
        for alias:int in [KEY_SLASH,KEY_APOSTROPHE]:
            var target:=KEY_F9 if alias==KEY_SLASH else KEY_F10
            if primary(KEYBOARD,target)==target and not lookup[KEYBOARD].has(alias):
                farm_shortcuts[alias]=target
                key_labels[key_name(target)]="/" if alias==KEY_SLASH else "'"

func primary(scope:int,slot:int)->int:return slots[scope][slot][0]
## Look up what a physical input means in this context. Use this route for remappable
## actions so a new shortcut respects the player's choices.
func resolve(scope:int,code:int)->int:return lookup[scope].get(code,-1)
func pressed(slot:Key)->bool:
    return Input.is_key_pressed(primary(KEYBOARD,slot) as Key)

func key_name(code:int)->String:return OS.get_keycode_string(code as Key)
func label(code:int)->String:
    if code<0:return "Add"
    if code==LT or code==RT:return str(CAPS[family][16 if code==LT else 17])
    if code<16:return str(CAPS[family][code])
    if code in [16,17,18,19]:return "Paddle "+str(code-15)
    if code==20:return "Touchpad"
    return "Btn "+str(code)
func cap(scope:int,slot:int)->String:return label(primary(scope,slot))
func title(scope:int,slot:int)->String:
    if scope==KEYBOARD:return str(KEYS[slot])
    return str((ON_FOOT if scope==WALK else IN_MENU)[BUTTONS.find(slot)])

# Substitute only whole shortcut tokens, in one pass so exchanging two
# keys does not translate the result a second time. Leave prose alone.
func keyboard_hint(msg:String)->String:
    if key_labels.is_empty():return msg
    # Leave the compass and tracked capitals in decorative headings alone.
    if msg=="N" or (msg.length()>=5 and msg[1]==" " and msg[3]==" " and msg==msg.to_upper()):return msg
    var out:=""
    var at:=0
    for token:RegExMatch in tokens.search_all(msg):
        var word:=token.get_string()
        if word=="WASD":
            word=""
            for k:String in ["W","A","S","D"]:word+=key_labels.get(k,k)
        elif word=="Shift" and ("drag" in msg or "time" in msg):continue
        elif word=="A" and msg.substr(token.get_end(),1)==" " and msg.substr(token.get_end()+1,1)!=" ":continue
        elif word in ["L","C"] and token.get_start()>=2 and msg.substr(token.get_start()-2,1).is_valid_int():continue
        else:word=key_labels.get(word,word)
        out+=msg.substr(at,token.get_start()-at)+word
        at=token.get_end()
    return out+msg.substr(at)

func save(message:String)->void:
    notice=message
    if path and config.save(path)!=OK:notice="Changed for this session. Couldn’t save controls."

func store_scope(scope:int,message:String)->void:
    index_scope(scope)
    config.set_value(section(scope),"slots",slots[scope].duplicate(true))
    save(message)

func begin(id:int,second:bool)->void:
    pending=id
    extra=second
    timeout=10.
    notice=""
    reset_armed=false

func cancel()->void:
    pending=-1
    notice="No change"

func assign(code:int)->void:
    if pending<0:return
    var id:=pending
    pending=-1
    if not valid(tab,code) or (tab==KEYBOARD and code==KEY_SHIFT and id!=KEY_SHIFT):
        notice="Reserved control. Choose another."
        return
    var prior:=resolve(tab,code)
    var name:=key_name(code) if tab==KEYBOARD else label(code)
    var old:=primary(tab,id)
    var message:=title(tab,id)+"   ·   "+name+" saved"
    if extra:
        if prior==id and code!=old:
            slots[tab][id][1]=-1
            message="Extra button removed"
        elif prior>=0:
            notice=name+" already controls "+title(tab,prior)+". Choose a free button."
            return
        else:slots[tab][id][1]=code
    else:
        if prior>=0 and prior!=id:
            if tab==KEYBOARD and old==KEY_SHIFT:
                notice="Choose a free key for sprint."
                return
            var pair:Array=slots[tab][prior]
            var other:int=pair.find(code)
            slots[tab][prior][other]=old
            message="Swapped "+title(tab,id)+" and "+title(tab,prior)
        elif prior==id and code!=old:slots[tab][id][1]=old
        slots[tab][id][0]=code
    store_scope(tab,message)

func reset_tab()->void:
    if not reset_armed:
        reset_armed=true
        notice="Press again to restore this tab’s defaults."
        return
    reset_armed=false
    restore(tab,true)
    store_scope(tab,"Defaults restored for this tab")
