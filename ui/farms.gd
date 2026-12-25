extends "res://ui/market.gd"
const Files:=preload("res://sim/farm_files.gd")
var files:Files
var welcome:=false
var file_action:=""
var file_notice:=""
var return_menu:=""
var return_confirm:=false

func file_choice() -> void:
    var o:=size*.5-Vector2(379,152)
    plate(Rect2(o,Vector2(758,304)),24)
    var slot:=file_action.get_slice("_",1)
    var title:="Start a new farm?"
    var body:="The next autosave will replace your current autosave. Your three manual slots stay as they are."
    var accept:="Start new farm"
    if file_action.begins_with("load_"):
        title="Load "+Files.TITLES[Files.KEYS.find(slot)]+"?"
        body="You’ll return to "+str(files.rows[slot].label)+". Any unsaved changes to your current farm will be lost."
        accept="Load farm"
    elif file_action.begins_with("write_"):
        title="Replace "+Files.TITLES[Files.KEYS.find(slot)]+"?"
        body="Save the farm as it is now in this slot? This will replace the previous save here."
        accept="Replace save"
    txt(o+Vector2(35,47),"SAVED FARMS",16,MINT,caps)
    txt(o+Vector2(34,106),title,34,SNOW,display)
    para(o+Vector2(36,151),body,684.)
    choice("cancel_file",o+Vector2(35,227),"Cancel   ·   Esc",286)
    choice("file_ok",o+Vector2(342,227),accept,380,true)

func exit_failure() -> void:
    var o:=size*.5-Vector2(417,144)
    plate(Rect2(o,Vector2(834,288)),24)
    txt(o+Vector2(34,68),"Your farm hasn’t been saved",33,BRASS,display)
    para(o+Vector2(36,116),files.message+" The previous save is safe.",750.)
    choice("stay",o+Vector2(35,198),"Keep playing",217)
    choice("force_exit",o+Vector2(267,198),"Quit without saving",286)
    choice("retry_exit",o+Vector2(568,198),"Try again",229,true)

func farms_view() -> void:
    draw_rect(Rect2(Vector2.ZERO,size),Color("071a1978"))
    blocks.append(Rect2(Vector2.ZERO,size))
    if menu=="Exit failed":
        exit_failure()
        return
    if file_action!="":
        file_choice()
        return
    var o:=size*.5-Vector2(532,392)
    plate(Rect2(o,Vector2(1064,784)),26)
    txt(o+Vector2(39,51),"MOSSBECK    /    SAVED FARMS",16,MINT,caps)
    txt(o+Vector2(36,103),"Welcome back" if welcome else "Save & load",42,SNOW,display)
    if welcome:
        if files.latest!="":
            button("continue_farm",Rect2(o+Vector2(690,36),Vector2(338,63)),"Continue   ·   "+Files.TITLES[Files.KEYS.find(files.latest)],true,false,21)
    else:
        txt(o+Vector2(552,62),"CURRENT FARM",14,MINT,caps,HORIZONTAL_ALIGNMENT_RIGHT,472)
        txt(o+Vector2(496,98),"%s     /     %d p"%[clock.stamp(),state.trade.pennies],23,SNOW,bold,HORIZONTAL_ALIGNMENT_RIGHT,528)
    txt(o+Vector2(41,148),"AUTOMATIC",15,BRASS,caps)
    txt(o+Vector2(320,148),"Every five minutes, on exit, at the pin and when you hop",17,PALE)
    txt(o+Vector2(41,468),"MANUAL",15,BRASS,caps)
    txt(o+Vector2(320,468),"Only you can replace these saves.",17,PALE)
    for i:int in Files.KEYS.size():
        var key:=Files.KEYS[i]
        var row:Dictionary=files.rows.get(key,{})
        var manual:=key in ["one","two","three"]
        var y:=164.+(i+1 if manual else (3 if key=="keepsake" else i))*69.+(47. if manual else 0.)
        var p:=o+Vector2(34,y)
        var newest:=files.latest==key
        panel(Rect2(p,Vector2(996,63)),TILE if newest else INK,12,BRASS if newest else EDGE)
        txt(p+Vector2(20,40),Files.TITLES[i],23,SNOW,display)
        if row.has("label"):
            txt(p+Vector2(192,28),str(row.label),18,PALE,bold)
            var note:="Saved "+str(row.saved).replace("T","   ")
            if row.recovered:note+="    ·    Recovered backup"
            elif newest:note+="    ·    Latest"
            txt(p+Vector2(192,50),note,15,BRASS if row.recovered or newest else DIM)
            button("load_"+key,Rect2(p+Vector2(850,10),Vector2(132,43)),"Load")
        else:
            var empty:="Empty slot" if manual else ("No previous story start" if key=="keepsake" else ("No autosave yet" if i==0 else "No time hop yet"))
            txt(p+Vector2(192,39),str(row.get("error",empty)),18,BRASS if row.has("error") else MUTED)
        if manual and not welcome:
            button("write_"+key,Rect2(p+Vector2(702,10),Vector2(135,43)),"Save here",row.is_empty())
    if welcome:
        choice("back_file",o+Vector2(36,710),"Back   ·   Esc",207)
        choice("new_farm",o+Vector2(848,710),"New farm",180)
    else:
        choice("back_file",o+Vector2(36,710),"Back   ·   Esc",207)
        choice("resume_now",o+Vector2(848,710),"Resume",180)
    var hint:="The clock stops while you’re away." if welcome else "To keep a moment for later, save it in a manual slot."
    var line:=file_notice if file_notice!="" else hint
    draw_multiline_string(ui,o+Vector2(269,728 if line.length()>60 else 737),line,HORIZONTAL_ALIGNMENT_LEFT,556,17,2,BRASS if file_notice!="" else PALE)
