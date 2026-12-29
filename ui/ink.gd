# Shared stationery for the HUD. Coordinates in these helpers are screen positions,
# measured from the top left. Larger x goes right, larger y goes down. Colours here
# affect many pages.

class_name FieldInk
extends Control
const Pencil:=preload("res://ui/graphite.gd")
var sketches:=Pencil.new()
const INK:=Color("222f2b")
const NIGHT:=Color("15221ff4")
const SNOW:=Color("ffefd1")
const BRASS:=Color("f3cb83")
const BRONZE:=Color("a86a37")
const MINT:=Color("badaae")
const PALE:=Color("e9e0c8")
var display:=FontVariation.new()
var ui:=FontVariation.new()
var bold:=FontVariation.new()
var caps:=FontVariation.new()
# Each visible button puts its ID and rectangle here. clicked() in ui/panels.gd uses
# the same rectangle to work out what the player pressed.
var hits:Dictionary[String,Rect2]={}
var styles:Dictionary[String,StyleBoxFlat]={}

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    var weight:=TextServerManager.get_primary_interface().name_to_tag("wght")
    display.base_font=preload("res://art/Fraunces.ttf")
    display.variation_opentype={weight:590.}
    for f:FontVariation in [ui,bold,caps]:
        f.base_font=preload("res://art/DMSans.ttf")
        f.variation_opentype={weight:520. if f==ui else 730.}
    caps.spacing_glyph=2

func panel(r:Rect2,tone:Color=NIGHT,rad:int=16,edge:Color=Color.TRANSPARENT) -> void:
    var key:=tone.to_html()+str(rad)+edge.to_html()
    if not styles.has(key):
        var style:=StyleBoxFlat.new()
        style.set_corner_radius_all(rad)
        style.bg_color=tone
        style.border_color=edge
        if edge.a>0.:style.set_border_width_all(1)
        style.corner_detail=10
        styles[key]=style
    draw_style_box(styles[key],r)

## Draw a line of text. Follow the caller to edit its words. Use the same font to
## measure it when leaving room for a neighbouring icon.
func txt(p:Vector2,msg:String,px:int=20,tone:Color=SNOW,font:Font=ui,align:HorizontalAlignment=HORIZONTAL_ALIGNMENT_LEFT,w:float=-1.) -> void:
    draw_string(font,p,prompt(msg),align,w,px,tone)

func centre(p:Vector2,msg:String,px:int,tone:Color=SNOW,font:Font=bold) -> void:
    txt(p-Vector2(250,0),msg,px,tone,font,HORIZONTAL_ALIGNMENT_CENTER,500)

const GILT:=Color("c79452")
const AMBER:=Color("ffdca0")
const ETCH:=Color("563820")
const WINE:=Color("76392a")
const LINEN:=Color("f4e5bf")

func pinhead(p:Vector2,r:float=3.)->void:
    draw_circle(p+Vector2(0,1),r+1.,Color("130e09ac"),true,-1,true)
    draw_circle(p,r,GILT,true,-1,true)
    draw_arc(p,r,-PI,0.,11,AMBER,1.,true)
    draw_line(p+Vector2(-r*.71,r*.38),p+Vector2(r*.71,-r*.38),ETCH,1.1,true)

func casing(r:Rect2,rad:int=10)->void:
    panel(r.grow(3),Color("20140fb0"),rad+3,Color("6b462d"))
    panel(r,Color("172a24fb"),rad,GILT)
    panel(r.grow(-4),Color.TRANSPARENT,maxi(2,rad-4),Color("a9774077"))
    if r.size.x>410 and r.size.y>210:
        for corner:Vector2 in [r.position+Vector2(15,15),r.end-Vector2(15,15),r.position+Vector2(r.size.x-15,15),r.position+Vector2(15,r.size.y-15)]:
            pinhead(corner,3.4)

func inlay(p:Vector2,r:float)->void:
    for side:float in [-1.,1.]:
        var dir:=Vector2.RIGHT*side
        draw_line(p+dir*13.,p+dir*r,GILT,1.3,true)
        draw_line(p+dir*24.+Vector2.DOWN*3.,p+dir*(r-12.)+Vector2.DOWN*3.,GILT,1.,true)
        draw_circle(p+dir*(r+4.),1.9,AMBER,true,-1,true)
    draw_colored_polygon(PackedVector2Array([p+Vector2(-10,0),p+Vector2(0,-4),p+Vector2(10,0),p+Vector2(0,4)]),BRASS)
    draw_circle(p,2.,WINE,true,-1,true)

func enamel(r:Rect2,hot:bool,hover:bool,locked:bool)->void:
    var face:=LINEN if hot else (Color("804332") if hover else (Color("182622") if locked else Color("2c443b")))
    panel(r,face,6,AMBER if hover or hot else Color("655039") if locked else Color("ac8351"))
    var p:=r.position+Vector2(6,2)
    draw_line(p,p+Vector2(r.size.x-12.,0.),Color("ffffef80") if hot else Color("f5ddad36"),1.,true)
    p.y=r.end.y-2.
    draw_line(p,p+Vector2(r.size.x-12.,0.),Color("321c0c88"),1.6,true)

func roundel(p:Vector2,r:float) -> void:
    draw_circle(p+Vector2.DOWN*3,r+5,Color("1b110ec7"),true,-1,true)
    draw_circle(p,r+3.,ETCH,true,-1,true)
    draw_circle(p,r+1,BRONZE,true,-1,true)
    draw_arc(p,r,-PI*.9,.16,72,AMBER,2.7,true)
    draw_circle(p,r-3.,GILT,true,-1,true)
    draw_circle(p,r-5,LINEN,true,-1,true)
    draw_arc(p,r-6.,0.,TAU,84,ETCH,1.,true)
    for i:int in 48:
        var d:=Vector2.from_angle(i*TAU/48.)
        draw_line(p+d*(r-7.),p+d*(r-(10. if i%4 else 13.)),ETCH,1. if i%4 else 1.45,true)

func drop(p:Vector2,r:float,tone:Color) -> void:
    var vertices:=PackedVector2Array([p+Vector2(0,-r*1.65)])
    for i:int in 25:
        vertices.append(p+Vector2.from_angle(-.56+i*(PI+1.12)/24.)*r)
    draw_colored_polygon(vertices,tone)
    draw_arc(p,r*.62,1.9,2.95,18,INK,maxf(1.5,r*.14),true)

func goggles(p:Vector2) -> void:
    draw_line(p-Vector2(32,0),p+Vector2(32,0),BRONZE,7,true)
    for s:float in [-1.,1.]:
        var c:=p+Vector2(14*s,0)
        draw_circle(c,12.,BRASS,true,-1,true)
        draw_circle(c,9.,Color("246e77"),true,-1,true)
        draw_arc(c,6.,3.4,4.95,16,SNOW,2,true)

func mood(p:Vector2,wet:bool,night:bool) -> void:
    if wet:
        for x:int in [-12,0,12]:
            draw_circle(p+Vector2(x,-5 if x!=0 else -11),8. if x else 11.,SNOW,true,-1,true)
            draw_line(p+Vector2(x,7),p+Vector2(x-4,16),MINT,3,true)
    elif night:
        draw_circle(p+Vector2(-3,3),12.,Color("d7e9fc"),true,-1,true)
        for star:Vector2 in [Vector2(11,-11),Vector2(17,2),Vector2(-12,-14)]:
            draw_line(p+star-Vector2.UP*4,p+star+Vector2.UP*4,SNOW,1.5,true)
            draw_line(p+star-Vector2.RIGHT*3,p+star+Vector2.RIGHT*3,SNOW,1.5,true)
    else:
        draw_circle(p,11.,BRASS,true,-1,true)
        for k:int in 8:
            var v:=Vector2.from_angle(k*PI*.25)
            draw_line(p+v*15,p+v*21,BRASS,2.5,true)

# Concentric bands share the optical centre through the put-on animation.
# Highlight arcs, knurling and screws stay in screen space on every zoom.
func brass_ring(p:Vector2,r:float,metal:Color=Color.TRANSPARENT)->void:
    var custom:=metal.a>0.
    var band:=metal.darkened(.31) if custom else BRONZE
    var gleam:=metal.lightened(.32) if custom else AMBER
    draw_arc(p,r,0.,TAU,180,Color("1c140e"),48.,true)
    draw_arc(p,r+2.,0.,TAU,180,band,34.,true)
    draw_arc(p,r+13.,0.,TAU,180,metal if custom else GILT,9.,true)
    draw_arc(p,r+18.,0.,TAU,180,gleam,2.,true)
    draw_arc(p,r+14.,-2.97,.43,104,Color("efc67d"),4.,true)
    draw_arc(p,r,0.,TAU,180,ETCH,15.,true)
    draw_arc(p,r-11.,0.,TAU,180,gleam,4.,true)
    draw_arc(p,r-15.,0.,TAU,180,band,3.,true)
    draw_arc(p,r-24.,0.,TAU,180,Color("ffe4a766"),1.,true)
    for i:int in 180:
        var v:=Vector2.from_angle(i*TAU/180.)
        draw_line(p+v*(r+6),p+v*(r+(-6 if i%5==0 else 0)),BRASS,1.6,true)
        if i%15==0:pinhead(p+v*r,5.8)
        if i%5==0:
            draw_line(p+v*(r-22),p+v*(r-35),AMBER,1.6,true)
    for side:float in [-1.,1.]:
        for j:int in range(-5,6):
            var dx:=sqrt(pow(r-39,2.)-pow(j*44.,2.))
            var q:=p+Vector2(dx*side,44*j)
            draw_line(q,q-Vector2(side*16.,0.),BRASS,1.8,true)
            var mark:=q-Vector2(side*38.,-5.)
            centre(mark+Vector2(1,1),str(abs(j)*5),16,INK,bold)
            centre(mark,str(abs(j)*5),16,SNOW,bold)

# Prompt text is resolved on draw. A toast already on screen can therefore
# switch device along with the rest of the HUD, without rewriting save data.
var pad_active:=false
var pad_pointer:=false
var pad_name:=""
var pad_last:=""
var pad_left:=Vector2.ZERO
var pad_right:=Vector2.ZERO
const Bindings:=preload("res://ui/bindings.gd")
var bindings:=Bindings.new()
func hint_scope()->int:return Bindings.WALK
func in_valley()->bool:return false
func cap(slot:int)->String:return bindings.cap(hint_scope(),slot)
func accept_label()->String:return bindings.cap(Bindings.MAP,JOY_BUTTON_A)
func back_label()->String:return bindings.cap(Bindings.MAP,JOY_BUTTON_B)
func jump_label()->String:return bindings.cap(Bindings.WALK,JOY_BUTTON_A)
func use_label()->String:return bindings.cap(Bindings.WALK,JOY_BUTTON_DPAD_DOWN)
func west()->String:return cap(JOY_BUTTON_X)
func north_key()->String:return cap(JOY_BUTTON_Y)
func plus()->String:return cap(JOY_BUTTON_START)
func minus()->String:return cap(JOY_BUTTON_BACK)
func prompt(msg:String)->String:
    if bindings.parent_menu!="" and not msg.ends_with("   ·   Esc"):return msg
    if not pad_active:
        if msg.ends_with("   Esc"):msg=msg.trim_suffix("Esc")+"Q"
        return bindings.keyboard_hint(msg)
    var ok:=accept_label()
    var back:=back_label()
    var use:=use_label()
    var jump:=jump_label()
    var lt:=cap(Bindings.LT)
    var rt:=cap(Bindings.RT)
    var zoom_pair:=lt+" / "+rt
    var left:=cap(JOY_BUTTON_LEFT_SHOULDER)
    var right:=cap(JOY_BUTTON_RIGHT_SHOULDER)
    var play:=cap(JOY_BUTTON_LEFT_STICK)
    var fine:=cap(JOY_BUTTON_RIGHT_STICK)
    var tools:=cap(JOY_BUTTON_DPAD_LEFT)
    var stow:=cap(JOY_BUTTON_B)
    var cycle:=cap(JOY_BUTTON_DPAD_RIGHT)
    match msg:
        "Farm book   F10":return "Farm book"
        "Lint   ·   G for goggles, then 3. Hold E on the soil in your orchard.   F10 for the farm book":return "Lint   ·   Open the journal with "+minus()+", then Farm book and Return to orchard."
        "Your orchard    ·    Hold E on the soil to record nutrients":return "Your orchard    ·    Hold "+bindings.cap(Bindings.WALK,JOY_BUTTON_RIGHT_STICK)+" to record nutrients"
        "E   Enter farmhouse     J   Laptop     R   Rest until dawn":return use+"   Enter house     "+cycle+"   Laptop"
        "E":return use
        "WASD   Walk     Space   Jump     G   Survey":return "LS   Walk     "+jump+"   Jump     "+west()+"   Survey"
        "Menu   ▾":return "Menu   "+plus()
        "Journal    J","Journal   J","Journal    F1":return "Journal   "+minus()
        "Plants   K":return "Plants   "+north_key()
        "G   Goggles":return west()+"   Goggles"
        "B   Bird’s-eye":return "Bird’s-eye"
        "P   Ponder / Plan","P   Survey layers":return left+"   "+msg.substr(4)
        "Pin time   T","Hop off   T":return msg.replace("   T","   "+right)
        "Tools   ▴","I   Tool list":return tools+"   Tools"
        "Valley   ·   F4":return "Walk the valley"
        "Close    Q / Esc":return "Close   "+back
        "Save & load   ·   F5":return "Save & load"
        "WASD   Walk     Mouse   Look     Hold Ctrl   Pointer":return "LS  Walk    RS  Look    "+jump+"  Jump    Hold "+minus()+"  Pointer"
        "Tab   Return to mouse look","Tab   Resume aiming","Release Ctrl to aim","Click the HUD    ·    Release Ctrl to look":return minus()+"   Return to aiming"
        "Hold Ctrl   Pointer":return "Hold "+minus()+"   Pointer"
        "Mouse   Look     X   Lens     Hold Ctrl   HUD":return "RS  Look     "+cycle+"  Lens     "+zoom_pair+"  Zoom"
        "Hold click   Work     Option   Glance     Hold Ctrl   HUD":return rt+"  Work     RS  Look     "+stow+"  Stow     Hold "+minus()+"  Pointer"
        "Drag   Pan     Shift + drag   Tilt     Scroll   Zoom":return "LS  Pan    RS  Aim    "+fine+"  Tilt    "+zoom_pair+"  Zoom"
        "Click   Queue     Z   Here     X   Ideal     Q   Pan":return ok+"  Queue     "+stow+"  Pan     "+play+"  Play / pause"
        "E   Pick up      I   Tool list      Q   Stow":return use+"   Pick up      "+tools+"   Tool list      "+stow+"   Stow"
        "E   Field atlas     J   Laptop     R   Rest until dawn":return use+"   Field atlas     "+cycle+"   Laptop"
        "Aim at a tool to pick it up, or press I for the list":return "Aim and press "+use+" to take a tool.  "+tools+"   List"
        "Up / down   Browse       F   Favourite       E   Equip       Q   Close":return "D-pad   Browse       "+ok+"   Select       "+back+"   Close"
        "F2   Neighbours     Hold Ctrl   Pointer":return "Hold "+minus()+"   Pointer for Neighbours"
        "E   Inspect water stores":return use+"   Inspect water stores"
        "B  Bestiary       F4  Return to farm":return north_key()+"   Bestiary       "+back+"   Back"
        "Keep walking   ·   B":return "Keep walking   ·   "+back
        "Return to Mossbeck   ·   F4","Return to farm   ·   F4":return "Return to farm"
        "F4 to walk. G for a closer look, E to record.":return "Menu to walk. "+west()+" to watch, "+ok+" to record."
        "WASD  Walk     G  Binoculars     Scroll  Zoom     E  Interact":return "LS  Walk     RS  Look     "+west()+"  Binoculars     "+zoom_pair+"  Zoom     "+ok+"  Use"
        "Hold Z for this patch   ·   X for ideal":return lt+"  Here   ·   "+rt+"  Ideal"
        "Click / E   Plant    Z   Here    X   Ideal    Q   Stow":return use+"   Plant    "+lt+"   Here    "+rt+"   Ideal    "+stow+"   Stow"
        "Z    ESTIMATE":return lt+"    ESTIMATE"
        "X    IDEAL SITE":return rt+"    IDEAL SITE"
        "Z   Compare here","X   Compare ideal":return "Release to return"
        "Drag to turn   ·   Scroll to zoom":return "RS   Turn   ·   "+zoom_pair+"   Zoom"
        "Drag to choose a date   ·   Hold Shift and drag to move the sun":return "Hold "+ok+" on the line and move RS. Press "+fine+" while dragging for hours."
        "Drag for date   ·   Shift for time":return ok+"  Drag   ·   "+fine+"  Fine"
        "Skip   ·   Space":return "Skip"
        "Walk on or jump from the top":return "Walk on or press "+jump+" to jump"
    if msg.begins_with("Seeds take months") or msg.begins_with("Check each plant"):
        return msg.replace("with Z","with "+lt).replace("with E","with "+use).replace("with T,","with "+right+",").replace(", E to pick",", "+use+" to pick")
    if msg.begins_with("Mabel’s pots"):return msg.get_slice("   ·   ",0)+"   ·   "+lt+" to check the soil   ·   "+use+" to plant"
    if msg.begins_with("Last pot planted"):return "Last pot planted   ·   "+right+" to watch them grow"
    if msg.begins_with("Point at open soil"):return "Aim at open soil   ·   "+stow+" to pan"
    if msg.begins_with("Use G to survey"):return "Use "+west()+" to survey this spot first"
    if msg.begins_with("Already planted"):return "Already planted"
    if msg.begins_with("E   "):return (ok if in_valley() else use)+msg.substr(1)
    if msg.begins_with("G   "):return west()+msg.substr(1).replace("Space",jump)
    if msg.begins_with("Space"):return jump+msg.substr(5)
    if msg.begins_with("Paint  ·"):return "Hold "+ok+" to paint     LS  Pan     "+play+"  Play"
    if msg.begins_with("U   "):return cycle+"   "+msg.substr(4)
    if msg.begins_with("T    "):return right+msg.substr(1)
    if msg.ends_with("×   F"):return msg.trim_suffix("   F")
    if msg.ends_with("   Q"):return msg.trim_suffix("Q")+back
    if msg.ends_with("   Esc") or msg.ends_with("   ·   Esc"):return msg.trim_suffix("Esc")+back
    if msg.ends_with("     E"):return msg.trim_suffix("E")+use
    if msg.contains("Hold Z here"):return lt+"   Preview here    "+rt+"   Ideal    "+use+"   Plant"
    if msg.contains("click nearby") or msg.begins_with("Click nearby"):return "Move RS to aim and press "+ok+" to queue"
    if msg.contains("F2 for requests"):return "Village challenge   ·   "+cycle+" at home to buy solar"
    if msg.contains("F3  ▾"):return msg.replace("F3  ▾","▾")
    return msg.replace("with E.","with "+use+".").replace("press E","press "+use).replace("Press E","Press "+use).replace("Press 0","Press "+stow).replace("hold Z","hold "+lt).replace("Press T","Press "+right).replace(" T again"," "+right+" again").replace(" J inside"," "+cycle+" inside").replace("   K for notes","   "+north_key()+" for notes").replace("   Z   Outlook","   "+lt+"   Outlook").replace("Change plant   K","Change plant   "+north_key()).replace("Undo last job   Z","Undo last job").replace("O to pause",play+" to pause")
