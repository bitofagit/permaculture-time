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
var clean:=false
var high:=true
var muted:=false
var analogue:=true
var kit:=false
var collapsed:=false
var brush:=0
var layer:=0
var tip:=""
var tip_left:=0.
var context:=""
var can_climb:=false
var track:=Rect2()
var pointer:=Vector2(-300,-300)
var aim_point:=Vector2.ZERO
var blocks:Array[Rect2]=[]
var resting:=false
var readout:=false

func toast(s:String) -> void:
    tip=s
    tip_left=3.8

func clicked(p:Vector2) -> String:
    for key:String in hits:
        if hits[key].has_point(p):return key
    for r:Rect2 in blocks:
        if r.has_point(p):return "block"
    return ""

func plate(r:Rect2,rad:int=13) -> void:
    panel(r,DEEP,rad,Color("81794f"))
    blocks.append(r)

func button(id:String,r:Rect2,s:String,hot:bool=false,locked:bool=false,px:int=18) -> void:
    hits[id]=r
    var hover:=r.has_point(pointer) and not locked
    panel(r,BRASS if hot else (Color("366459") if hover else (INK if locked else TILE)),8,MINT if hover else Color.TRANSPARENT)
    txt(r.position+Vector2(0,r.size.y*.5+px*.35),s,px,INK if hot else (MUTED if locked else SNOW),bold,HORIZONTAL_ALIGNMENT_CENTER,r.size.x)

func choice(key:String,p:Vector2,s:String,w:float=190.,active:bool=false) -> void:
    button(key,Rect2(p,Vector2(w,42)),s,active)

func para(p:Vector2,s:String,width:float=595.,tone:Color=PALE) -> void:
    draw_multiline_string(ui,p,s,HORIZONTAL_ALIGNMENT_LEFT,width,21,-1,tone)

func modal() -> void:
    hits.clear()
    blocks.clear()
    blocks.append(Rect2(Vector2.ZERO,size))
    draw_rect(Rect2(Vector2.ZERO,size),Color("061819a1"))
    if clock.confirm:
        var o:=size*.5-Vector2(366,135)
        plate(Rect2(o,Vector2(732,270)),22)
        txt(o+Vector2(33,43),"NEW TIMELINE",16,BRASS,caps)
        txt(o+Vector2(33,92),"Are you sure you want to jump off into the present?",25,SNOW,display)
        para(o+Vector2(33,139),W.stamp(state.minute)+" becomes now. The old timeline will be discarded.",670.)
        choice("no",o+Vector2(34,195),"Keep exploring",269)
        choice("yes",o+Vector2(330,195),"Make this my present",365,true)
        return
    var o:=size*.5-Vector2(476,302)
    plate(Rect2(o,Vector2(952,604)),22)
    txt(o+Vector2(32,59),"Mossbeck",39,SNOW,display)
    txt(o+Vector2(273,53),"FIELD GUIDE    /    "+W.MODES[state.mode].to_upper(),16,BRASS,caps)
    for i:int in PAGES.size():
        choice("page"+str(i),o+Vector2(30,99+i*57),PAGES[i],196.,menu==PAGES[i])
    choice("close",o+Vector2(30,530),"Resume   Esc",196,true)
    choice("quit",o+Vector2(763,530),"Quit game",155)
    draw_line(o+Vector2(248,92),o+Vector2(248,576),EDGE,1.)
    var a:=o+Vector2(282,131)
    var b:=a+Vector2(0,54)
    match menu:
        "Walk":
            txt(a,"Read the hillside",33,SNOW,display)
            para(b,"Walk with WASD. Hold Shift to run. Drag to turn, or use the arrow keys. V changes view. Space jumps. Near a tree, Space climbs or brings you back down.")
            para(b+Vector2(0,132),"Plant a measuring flag with E while your hands are empty. Clouds bring the rain. Follow the bright streaks to a dark pool. Check the flag for depth.")
            para(b+Vector2(0,261),"The shed is left of the path below the gate. Enter the farmhouse to read the field atlas or rest until dawn.",599.,BRASS)
        "Survey":
            txt(a,"Learn by looking",33,SNOW,display)
            para(b,"G lowers your goggles. Drag to aim, scroll to magnify. X switches between the close lens and distance lens. Scan from a tree to see further.")
            para(b+Vector2(0,134),"P opens Ponder. A sweep reveals contours. Inspect a patch more closely to read its soil. Unknown ground stays shaded. B opens an unfiltered aerial view.")
            para(b+Vector2(0,260),"Drag to pan. Scroll to zoom. Shift and drag to tilt or rotate. Click the compass for north. In brush mode, right-drag to pan.",595.,BRASS)
        "Equipment":
            txt(a,"From hands to plans",33,SNOW,display)
            para(b,"Enter the shed and press E to collect tools. Choose 1–5, then press E over soil. Hold the left mouse button to work continuously. 0 returns to empty hands.")
            para(b+Vector2(0,128),"After three uses of a tool, open Ponder and choose its brush. Drag across surveyed ground to send Nell. Watch her route and stamina.")
            para(b+Vector2(0,246),"Spade digs. Rake levels. Hoe makes furrows. Rotavator loosens a wider patch. Hosepipe uses up to 8 L per turn.",595.,BRASS)
        "Water":
            txt(a,"Where the water went",33,SNOW,display)
            var f:=state.water
            var names:=["Rain","On ground","In soil","Water butt","Aquifer","Off site","Evaporated","Balance error"]
            var qty:Array[int]=[f.input_ml,f.standing(),f.stored_ml,f.butt,f.aquifer,f.exported_ml,f.vapour,f.balance_error()]
            for i:int in 8:
                var at:=b+Vector2(308*(i%2),49*floori(i/2.))
                txt(at,str(names[i]),19,PALE)
                txt(at+Vector2(137,0),"%.2f L"%(qty[i]*.001),19,MINT,bold)
            para(b+Vector2(0,219),"The shed roof fills the butt. Overflow goes to the field. The hose draws from the butt first, then the well. You began with 1,010 L in storage.")
            txt(b+Vector2(0,309),"The underground view is a schematic teaching model.",18,BRASS)
            var entries:="Field stamps    "
            for j:int in 3:
                entries+=("●  " if state.stamps&(1<<j) else "○  ")+str(["Soak","Runoff","Pool"][j])+"    "
            txt(b+Vector2(0,345),entries,18,MINT)
        "Time":
            txt(a,"Explore a possible future",33,SNOW,display)
            para(b,"Press T or drag the clock to start a trial. Paint a job and press Play. Drag the gold bead to scrub. From stays fixed. To marks the furthest minute explored.")
            para(b+Vector2(0,138),"Double-click the line to choose a new present. You must confirm before the old timeline disappears. Discard restores the starting moment.")
            para(b+Vector2(0,263),"One point buys one hour of foresight. Survey, climb, practise and study the atlas to extend it. Creative and Dev have no point limit.",603.,BRASS)
        "Rules":
            txt(a,"Choose a mode",33,SNOW,display)
            for i:int in 3:
                choice("mode"+str(i),b+Vector2(0,93*i-16),W.MODES[i],138,state.mode==i)
            para(b+Vector2(161,3),"Natural weather, finite time points and earned tools.",427.)
            para(b+Vector2(161,96),"All tools and layers, unlimited time and manual rain.",427.)
            para(b+Vector2(161,189),"Creative controls plus diagnostics and quick travel.",427.)
            txt(b+Vector2(0,266),"Discard or confirm the current trial before switching." if clock.testing else "All modes keep a finite water supply.",18,BRASS)
            if state.mode!=W.Mode.FARM:choice("storm",b+Vector2(0,292),"Test shower")
        "Settings":
            txt(a,"Display and sound",33,SNOW,display)
            choice("clock",b,"Clock    ·    "+("Analogue" if analogue else "Digital"),300.)
            choice("quality",b+Vector2(0,65),"Graphics    ·    "+("Full" if high else "Light"),300.)
            choice("sound",b+Vector2(0,130),"Sound    ·    "+("Muted" if muted else "On"),300.)
            choice("screen",b+Vector2(0,195),"Toggle full screen",300.)
            txt(b+Vector2(0,306),"H hides the interface. Home returns to the gate.",20,BRASS)
