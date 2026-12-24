extends "res://ui/legacy.gd"
## This is a draft. Only Save & use (or a confirmed deletion) publishes
## changes to the walking rig. The rack is always safe to browse.
const Roster:=preload("res://sim/farmers.gd")
const Tailor:=preload("res://render_3d/tailor.gd")
const Fitting:=preload("res://render_3d/fitting.gd")
const LETTERS:="ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
var farmers:=Roster.new()
var outfit:Dictionary[String,Mesh]={}
var portrait:Fitting
var farmer_return:=""
var slot:=0
var draft_name:=""
var outfit_draft:=PackedInt32Array()
var closet_tab:=0
var rail:=1
var closet_key:=Roster.SKIN
var fitting_dialog:=""
var fitting_next:=""
var typing:=""
var history:Array[Dictionary]=[]
var future_looks:Array[Dictionary]=[]

func tailor_tick(dt:float)->void:
    if menu!="Farmers":
        if portrait:
            portrait.queue_free()
            portrait=null
        return
    if not portrait:
        portrait=Fitting.new()
        add_child(portrait)
    portrait.tick(dt,outfit_draft)

func wardrobe_open(in_house:bool=false)->void:
    farmer_return=menu
    menu="Farmers"
    fitting_dialog=""
    load_farmer(farmers.active)
    tailor_tick(0.)
    select_rack(2 if in_house else 0)
    portrait.close=false

func load_farmer(index:int)->void:
    slot=index
    draft_name=farmers.names[index]
    if draft_name=="":draft_name="Farmer "+str(index+1)
    outfit_draft=farmers.looks[index].duplicate()
    history.clear()
    future_looks.clear()
    hits.clear()
    if not farmers.blocked:farmers.warning=""

func edited()->bool:
    return draft_name!=farmers.names[slot] or outfit_draft!=farmers.looks[slot]

func remember(stack:Array[Dictionary])->void:
    stack.append({"name":draft_name,"look":outfit_draft.duplicate()})
    if stack.size()>60:stack.pop_front()

func recall(stack:Array[Dictionary],other:Array[Dictionary])->void:
    if stack.is_empty():return
    remember(other)
    var change:Dictionary=stack.pop_back()
    draft_name=change.name
    outfit_draft=change.look
    focus_item()

func changed_look()->void:
    remember(history)
    future_looks.clear()

func name_key(event:InputEventKey)->void:
    if not event.pressed:return
    match event.keycode:
        KEY_BACKSPACE:typing=typing.left(-1)
        KEY_ENTER,KEY_KP_ENTER:fit_action("fit_done")
        KEY_ESCAPE:fit_action("fit_cancel")
        _:
            if event.unicode>=32 and event.unicode!=127 and typing.length()<Roster.LIMIT:
                typing+=String.chr(event.unicode)

func select_rack(index:int)->void:
    closet_tab=index
    closet_key=Roster.PAGES[closet_tab][0]
    portrait.shoes=closet_tab==5
    portrait.close=closet_tab<2 or portrait.shoes
    portrait.yaw=.58 if portrait.shoes else .24

func focus_item()->void:
    if Roster.locked(outfit_draft,closet_key)!="":closet_key=Roster.PAGES[closet_tab][0]
    if closet_key in [Roster.METAL,Roster.CARRY]:
        portrait.yaw=.24
        portrait.close=true
    elif closet_key in [Roster.PACK,Roster.PACK_DYE,Roster.ROLL]:
        portrait.close=false
        portrait.yaw=PI-.36
    elif closet_key!=Roster.TRIM and cos(portrait.yaw)<0.:portrait.yaw=.24

func pick_option(index:int)->void:
    if Roster.locked(outfit_draft,closet_key)!="":return
    if index<0 or index>=Roster.CHOICES[closet_key].size():return
    if outfit_draft[closet_key]!=index:
        changed_look()
        outfit_draft[closet_key]=index
    focus_item()

func browsing_rails()->bool:
    return fitting_dialog=="outfits" or (fitting_dialog=="options" and closet_key==Roster.CUT)

func browse_ids()->Array:
    if fitting_dialog=="outfits":return Roster.OUTFIT_RAILS[rail]
    if closet_key==Roster.CUT:return Roster.GARMENT_RAILS[rail]
    return range(Roster.CHOICES[closet_key].size())

func browse_focus()->String:
    var visible:=browse_ids()
    var selected:=outfit_draft[closet_key]
    return "wear_"+str(visible[0] if fitting_dialog=="outfits" or not selected in visible else selected)

func fit_action(id:String,force:bool=false)->bool:
    hits.clear()
    if not farmers.blocked:farmers.warning=""
    if fitting_dialog!="":
        if id in ["fit_cancel","fit_back"]:
            fitting_dialog=""
        elif fitting_dialog in ["outfits","options"]:
            if id.begins_with("rail_") and browsing_rails():
                rail=posmod(id.substr(5).to_int(),Roster.RAILS.size())
            elif id.begins_with("wear_"):
                var selection:=id.substr(5).to_int()
                if not selection in browse_ids():return false
                if fitting_dialog=="outfits":
                    changed_look()
                    outfit_draft=Roster.outfit(outfit_draft,selection)
                    select_rack(2)
                else:pick_option(selection)
                fitting_dialog=""
        elif fitting_dialog=="name":
            if id=="fit_done" and Roster.valid_name(typing)!="":
                changed_look()
                draft_name=Roster.valid_name(typing)
                fitting_dialog=""
            elif id=="fit_erase":typing=typing.left(-1)
            elif id=="fit_clear":typing=""
            elif id=="fit_space" and typing.length()<Roster.LIMIT:typing+=" "
            elif id.begins_with("letter") and typing.length()<Roster.LIMIT:
                var letter:=LETTERS[id.substr(6).to_int()]
                typing+=letter if typing.is_empty() or typing.ends_with(" ") else letter.to_lower()
        elif id=="fit_confirm":
            var remove:=fitting_dialog=="remove"
            fitting_dialog=""
            if remove:
                if farmers.store(slot,"",PackedInt32Array(Roster.START),true):
                    load_farmer(farmers.active)
                    return true
            else:return fit_action(fitting_next,true)
        return false
    if id=="fit_back" or id.begins_with("far_slot"):
        if id=="far_slot"+str(slot):return false
        if edited() and not force:
            fitting_next=id
            fitting_dialog="discard"
        elif id=="fit_back":menu=farmer_return
        else:load_farmer(id.substr(8).to_int())
    elif id.begins_with("fit_tab"):
        select_rack(id.substr(7).to_int())
    elif id=="fit_presets":
        fitting_dialog="outfits"
        rail=1
    elif id.begins_with("list_"):
        var key:=id.substr(5).to_int()
        if Roster.locked(outfit_draft,key)=="":
            closet_key=key
            fitting_dialog="options"
            if key==Roster.CUT:
                for i:int in Roster.GARMENT_RAILS.size():
                    if outfit_draft[key] in Roster.GARMENT_RAILS[i]:rail=i
    elif id.begins_with("less") or id.begins_with("more"):
        var key:=id.substr(4).to_int()
        if Roster.locked(outfit_draft,key)!="":return false
        closet_key=key
        var turn:=1 if id.begins_with("more") else -1
        pick_option(posmod(outfit_draft[key]+turn,Roster.CHOICES[key].size()))
    elif id.begins_with("pick_dye"):pick_option(id.substr(8).to_int())
    elif id.begins_with("fabric"):
        var key:=id.substr(6).to_int()
        if Roster.locked(outfit_draft,key)=="":
            closet_key=key
            focus_item()
    else:
        match id:
            "fit_prev":portrait.yaw+=PI/6.
            "fit_next":portrait.yaw-=PI/6.
            "fit_zoom":portrait.close=not portrait.close
            "fit_pose":portrait.pose=(portrait.pose+1)%3
            "fit_undo":recall(history,future_looks)
            "fit_redo":recall(future_looks,history)
            "fit_name":
                typing=draft_name
                fitting_dialog="name"
            "fit_copy":
                var empty:=farmers.names.find("")
                if empty<0 or farmers.names[slot]=="":return false
                var copy:=outfit_draft.duplicate()
                var label:=draft_name.left(11)+" copy"
                load_farmer(empty)
                draft_name=label
                outfit_draft=copy
            "fit_reset":
                changed_look()
                outfit_draft=PackedInt32Array(Roster.START)
            "fit_shuffle":
                changed_look()
                # Styling never consumes the farm's weather RNG.
                var rng:=RandomNumberGenerator.new()
                rng.randomize()
                for i:int in outfit_draft.size():outfit_draft[i]=rng.randi_range(0,Roster.CHOICES[i].size()-1)
                portrait.yaw=.24
            "fit_remove":
                if farmers.names[slot]!="":fitting_dialog="remove"
            "fit_save":
                if farmers.store(slot,draft_name,outfit_draft):
                    menu=farmer_return
                    return true
    return false

func fitting_view()->void:
    var o:=size*.5-Vector2(652,391)
    blocks.append(Rect2(Vector2.ZERO,size))
    draw_rect(Rect2(Vector2.ZERO,size),Color("061b1ade"))
    plate(Rect2(o,Vector2(1304,782)))
    txt(o+Vector2(37,43),"MOSSBECK     /     OUTFITTER",14,BRASS,caps)
    txt(o+Vector2(35,94),"Wardrobe" if farmer_return=="" else "Your farmers",43,SNOW,display)
    txt(o+Vector2(342,56),"One wardrobe for every mode",23,SNOW,display)
    txt(o+Vector2(342,87),"Choose an outfit or select a garment name to browse.",18,DIM)
    choice("fit_presets",o+Vector2(941,40),"Outfits",157,true)
    choice("fit_back",o+Vector2(1113,40),"Back   ·   Esc",153)
    draw_line(o+Vector2(35,119),o+Vector2(1268,119),GILT,1.4)
    var a:=o+Vector2(37,148)
    txt(a+Vector2(2,19),"SAVED FARMERS",14,BRASS,caps)
    for i:int in Roster.SLOTS:
        var p:=a+Vector2(0,35+58*i)
        var rect:=Rect2(p,Vector2(235,50))
        hits["far_slot"+str(i)]=rect
        enamel(rect,i==slot,rect.has_point(pointer),false)
        var colour:=INK if i==slot else SNOW
        var label:=farmers.names[i]
        if label.is_empty():
            txt(p+Vector2(16,32),"+    New farmer",18,INK if i==slot else DIM)
        else:
            draw_circle(p+Vector2(24,25),12,colour,true,-1,true)
            draw_circle(p+Vector2(24,25),10,Color(Roster.dye(farmers.looks[i],Roster.COAT)),true,-1,true)
            draw_string(bold,p+Vector2(46,32),label,HORIZONTAL_ALIGNMENT_LEFT,151,18,colour)
            if i==farmers.active:txt(p+Vector2(202,33),"✓",22,colour)
    var saved:=farmers.names[slot]!=""
    var full:=farmers.names.find("")<0
    button("fit_copy",Rect2(a+Vector2(0,514),Vector2(113,43)),"Copy",false,full or not saved)
    button("fit_remove",Rect2(a+Vector2(122,514),Vector2(113,43)),"Delete",false,not saved)
    txt(a+Vector2(4,598),"✓   Currently playing",16,MINT,bold)
    var b:=o+Vector2(302,148)
    # Printed arch and compass ticks sit behind a transparent 3D stage.
    panel(Rect2(b,Vector2(429,501)),Color("244c48"),12,GILT)
    var pivot:=b+Vector2(214,218)
    draw_circle(pivot,184,Color("32605a"),true,-1,true)
    draw_arc(pivot,184,0,TAU,120,GILT,1.3,true)
    for j:int in 72:
        var radial:=Vector2.from_angle(j*TAU/72.)
        draw_line(pivot+radial*190,pivot+radial*(199 if j%6==0 else 194),GILT,1.,true)
    if not portrait:return
    if not portrait.close:
        draw_set_transform(b+Vector2(214,454),0.,Vector2(1.,.153))
        draw_circle(Vector2.ZERO,105,Color("142c2b9c"),true,-1,true)
        draw_set_transform(Vector2.ZERO)
    if DisplayServer.get_name()!="headless":
        draw_texture_rect(portrait.get_texture(),Rect2(b+Vector2(18,1),Vector2(393,499)),false)
    choice("fit_prev",b+Vector2(0,512),"←",69)
    choice("fit_zoom",b+Vector2(77,512),"Full length" if portrait.close else "Close up",133)
    var pose:String=["Idle","Walk","Wave"][portrait.pose]
    choice("fit_pose",b+Vector2(219,512),pose,133)
    choice("fit_next",b+Vector2(360,512),"→",69)
    draw_string(display,b+Vector2(0,601),draft_name+"  *" if edited() else draft_name,HORIZONTAL_ALIGNMENT_CENTER,429,27,SNOW)
    var c:=o+Vector2(762,148)
    var left:=0.
    for i:int in [0,1,2,4,5,3]:
        var w:float=[72.,71.,95.,58.,89.,85.][i]
        button("fit_tab"+str(i),Rect2(c+Vector2(left,0),Vector2(w,42)),Roster.TABS[i],i==closet_tab,false,16)
        left+=w+7.
    var rack:=Roster.PAGES[closet_tab]
    for j:int in rack.size():
        var k:int=rack[j]
        var pos:=c+Vector2(0,59+55*j)
        var id:="fabric"+str(k)
        var label:=Roster.caption(outfit_draft,k)
        var colour:=Roster.SWATCH.has(k)
        var row:=Rect2(pos,Vector2(505,49))
        if k==closet_key:panel(row,Color("284c43"),7,EDGE)
        txt(pos+Vector2(9,31),Roster.LABELS[k],18,BRASS if k==closet_key else PALE,bold)
        var why:=Roster.locked(outfit_draft,k)
        if why!="":
            # Linked rows are explanatory and have no pointer or pad hits.
            panel(Rect2(pos+Vector2(171,4),Vector2(330,41)),Color("142d2b"),6,EDGE)
            if k in [Roster.PANTS,Roster.BOOT] and (k==Roster.PANTS or outfit_draft[Roster.CUT]==Roster.Garment.WADERS):
                draw_circle(pos+Vector2(196,24),10,Color(Roster.dye(outfit_draft,k)),true,-1,true)
            txt(pos+Vector2(201,30),why,16,DIM,bold,HORIZONTAL_ALIGNMENT_CENTER,272)
            continue
        button("less"+str(k),Rect2(pos+Vector2(171,3),Vector2(48,43)),"−",false,false,23)
        button("more"+str(k),Rect2(pos+Vector2(453,3),Vector2(48,43)),"+",false,false,23)
        if colour:
            hits[id]=Rect2(pos+Vector2(224,2),Vector2(220,45))
            if hits[id].has_point(pointer):panel(hits[id],TILE,5,GILT)
            if k==Roster.SKIN:
                panel(hits[id].grow_individual(-18,-9,-18,-9),Color(Roster.dye(outfit_draft,k)),12,SNOW)
                continue
            draw_circle(pos+Vector2(249,24),13,SNOW,true,-1,true)
            draw_circle(pos+Vector2(249,24),11,Color(Roster.dye(outfit_draft,k)),true,-1,true)
        else:
            var box:=Rect2(pos+Vector2(224,2),Vector2(220,45))
            hits["list_"+str(k)]=box
            if box.has_point(pointer):panel(box,TILE,5,GILT)
            var caret:=pos+Vector2(428,25)
            draw_colored_polygon(PackedVector2Array([caret+Vector2(-4,-2),caret+Vector2(4,-2),caret+Vector2(0,3)]),BRASS)
        txt(pos+Vector2(258 if colour else 223,31),label,18,SNOW,bold,HORIZONTAL_ALIGNMENT_CENTER,181 if colour else 202)
    if Roster.locked(outfit_draft,closet_key)!="":
        txt(c+Vector2(6,421),Roster.locked(outfit_draft,closet_key),17,DIM)
    elif Roster.SWATCH.has(closet_key):
        var samples:Array=Roster.SWATCH[closet_key]
        for k:int in samples.size():
            var spacing:=minf(39.,505./samples.size())
            var pos:=c+Vector2((k+.5)*spacing,415)
            var rect:=Rect2(pos-Vector2(spacing*.5,17),Vector2(spacing,34))
            hits["pick_dye"+str(k)]=rect
            var on:=k==outfit_draft[closet_key]
            draw_circle(pos,minf(16.,spacing*.46),BRASS if on else (SNOW if rect.has_point(pointer) else EDGE),true,-1,true)
            draw_circle(pos,11 if on else 13,Color(str(samples[k])),true,-1,true)
    else:
        if closet_key==Roster.CARRY:
            var where:="around the neck" if Roster.around_neck(outfit_draft) else "on the head"
            txt(c+Vector2(6,421),"Goggles rest "+where+". Ready for scanning.",17,DIM)
        elif closet_key==Roster.CUT and Roster.joined(outfit_draft):
            txt(c+Vector2(6,421),"Legs follow the garment. Your separates are kept.",17,MINT)
        else:txt(c+Vector2(6,421),"Select a name to browse, or use − and + to cycle.",17,DIM)
    choice("fit_name",c+Vector2(0,454),"Rename",124)
    choice("fit_undo",c+Vector2(132,454),"Undo",91)
    choice("fit_redo",c+Vector2(231,454),"Redo",91)
    choice("fit_reset",c+Vector2(330,454),"Start over",175)
    choice("fit_shuffle",c+Vector2(0,512),"Surprise me",172)
    choice("fit_save",c+Vector2(181,512),"Save & use" if edited() else "Use this farmer",324,true)
    var status:="*  Unsaved changes" if edited() else "Choose an empty slot to make another farmer."
    txt(c+Vector2(3,597),farmers.warning if farmers.warning else status,16,BRASS if farmers.warning else DIM)
    if fitting_dialog!="":fitting_modal()

func fitting_modal()->void:
    hits.clear()
    draw_rect(Rect2(Vector2.ZERO,size),Color("041615cb"))
    if fitting_dialog in ["options","outfits"]:
        var ready:=fitting_dialog=="outfits"
        var items:Array=Roster.OUTFITS if ready else Roster.CHOICES[closet_key]
        var ids:=browse_ids()
        var grouped:=browsing_rails()
        var cols:=3 if grouped or items.size()>14 else 2
        # Fixed row area across tabs keeps the control under the cursor.
        var rows:=5 if grouped else ceili(float(ids.size())/cols)
        var span:=Vector2(278*cols+56,rows*63+(225 if grouped else 159))
        var start:=(size-span)*.5
        plate(Rect2(start,span))
        txt(start+Vector2(32,58),"Outfits" if ready else Roster.LABELS[closet_key],34,SNOW,display)
        choice("fit_cancel",start+Vector2(span.x-167,26),"Back",132)
        txt(start+Vector2(34,103),"Change clothing only. Undo restores the previous outfit." if ready else "Choose a style to try it on.",17,PALE)
        if grouped:
            for i:int in Roster.RAILS.size():
                button("rail_"+str(i),Rect2(start+Vector2(32+i*208,126),Vector2(201,45)),Roster.RAILS[i],i==rail)
        for j:int in ids.size():
            var i:int=ids[j]
            var at:=start+Vector2(32+(j%cols)*278,(193 if grouped else 127)+floori(float(j)/cols)*63)
            var active:=not ready and outfit_draft[closet_key]==i
            var area:=Rect2(at,Vector2(269,53))
            button("wear_"+str(i),area,"" if ready else str(items[i]),active)
            if ready:txt(at+Vector2(53,33),str(items[i]),18,SNOW,bold)
            if ready:
                var set_look:=Roster.outfit(outfit_draft,i)
                for k:int in 2:
                    var key:=Roster.COAT if k==0 else Roster.PANTS
                    draw_circle(at+Vector2(18+k*14,26),9,Color(Roster.dye(set_look,key)),true,-1,true)
        return
    if fitting_dialog=="name":
        var n:=size*.5-Vector2(364,251)
        plate(Rect2(n,Vector2(728,502)))
        txt(n+Vector2(35,60),"Name your farmer",35,SNOW,display)
        panel(Rect2(n+Vector2(35,84),Vector2(656,57)),TILE,8,GILT)
        draw_string(bold,n+Vector2(53,122),typing+"_",HORIZONTAL_ALIGNMENT_LEFT,530,24,SNOW)
        txt(n+Vector2(605,119),"%d / %d"%[typing.length(),Roster.LIMIT],17,BRASS)
        for i:int in LETTERS.length():
            choice("letter"+str(i),n+Vector2(35+73*(i%9),158+53*floori(i/9.)),LETTERS[i],66)
        choice("fit_space",n+Vector2(35,370),"Space",285)
        choice("fit_erase",n+Vector2(328,370),"Backspace",211)
        choice("fit_clear",n+Vector2(547,370),"Clear",138)
        choice("fit_cancel",n+Vector2(35,433),"Cancel",285)
        choice("fit_done",n+Vector2(328,433),"Done",357,true)
        return
    var o:=size*.5-Vector2(325,118)
    var erase:=fitting_dialog=="remove"
    plate(Rect2(o,Vector2(650,236)))
    txt(o+Vector2(35,63),"Delete this farmer?" if erase else "Discard changes?",35,SNOW,display)
    txt(o+Vector2(36,115),"The saved appearance will be lost. Your farms stay safe." if erase else "The changes to this farmer haven’t been saved.",20,PALE)
    choice("fit_cancel",o+Vector2(35,159),"Keep editing",275,true)
    choice("fit_confirm",o+Vector2(333,159),"Delete" if erase else "Discard",281)
