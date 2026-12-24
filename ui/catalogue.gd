extends "res://ui/panels.gd"
const Catalogue:=preload("res://sim/tool_list.gd")
var book:Catalogue
var book_notice:=""
var target:=0
const Cut:=preload("res://sim/cutting.gd")
var cut_kit:Cut

func star(at:Vector2,r:float,filled:bool,tone:Color) -> void:
    var points:=PackedVector2Array()
    for i:int in 10:points.append(at+Vector2.UP.rotated(i*PI/5.)*r*(.47 if i%2 else 1.))
    if filled:draw_colored_polygon(points,tone)
    points.append(points[0])
    draw_polyline(points,tone,2.,true)

func shelf_prompt() -> void:
    var o:=size*.5
    var hot:=target!=0
    var tint:=BRASS if hot else SNOW
    var radius:=11. if hot else 7.
    draw_arc(o,radius,0.,TAU,32,NIGHT,5.,true)
    draw_arc(o,radius,0.,TAU,32,tint,2.,true)
    draw_circle(o,2.2,tint)
    if hot:
        for n:int in 4:
            var d:=Vector2.UP.rotated(n*PI*.5)
            draw_line(o+d*14,o+d*20,tint,2.,true)
        var text:="Open tool list" if target<0 else "Pick up "+book.name_of(target).to_lower()
        var width:=bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+91
        var a:=Vector2(o.x-width*.5,size.y-(339 if clock.testing else 202))
        panel(Rect2(a,Vector2(width,56)),NIGHT,14,BRASS)
        panel(Rect2(a+Vector2(12,10),Vector2(36,36)),BRASS,8)
        centre(a+Vector2(30,35),"E",20,INK)
        txt(a+Vector2(62,35),text,20,SNOW,bold)
    else:
        var msg:="Aim at a tool to pick it up, or press I for the list"
        panel(Rect2(size.x*.5-233,size.y-(334 if clock.testing else 197),466,44),NIGHT,18)
        centre(Vector2(size.x*.5,size.y-(305 if clock.testing else 168)),msg,18,PALE)

func icon(c:Vector2,t:int) -> void:
    var wood:=Color("d49a5b")
    var metal:=Color("c1d4ce")
    var a:=c+Vector2(15,-46)
    var b:=c+Vector2(-13,28)
    if t>Catalogue.BASE:
        var k:=t-Catalogue.BASE
        if k in [Cut.LOPPERS,Cut.SECATEURS]:
            var r:=1. if k==Cut.LOPPERS else .68
            for side:float in [-1.,1.]:
                var grip:=c+Vector2(side*23,46)*r
                var end:=c+Vector2(-side*16,-32)*r
                draw_line(grip,end,metal,6.,true)
                draw_line(grip,grip.lerp(c,.44),Color("e37243"),9.,true)
                draw_line(end,c+Vector2(-side*7,-44)*r,metal,5.,true)
            draw_circle(c,6.,BRASS)
        elif k in [Cut.SAW,Cut.CLIP]:
            draw_line(c+Vector2(7,-4),c+Vector2(47,-31),metal,15.,true)
            for j:int in 7:
                var tooth:=c+Vector2(8+j*6,-4-j*4)
                draw_line(tooth+Vector2(-5,-8),tooth+Vector2(5,8),metal,3.,true)
            draw_arc(c+Vector2(-23,-1),17,PI,TAU,15,BRASS,5.,true)
            panel(Rect2(c+Vector2(-49,1),Vector2(57,30)),Color("d96734"),6)
            if k==Cut.SAW:draw_circle(c+Vector2(-9,16),8,INK)
        elif k==Cut.SICKLE:
            draw_line(c+Vector2(-12,-8),c+Vector2(-30,39),wood,9,true)
            draw_arc(c+Vector2(9,-2),28,-PI,1.18,29,metal,7.,true)
        else:
            draw_line(a,b,wood,7,true)
            if k==Cut.AXE:
                draw_colored_polygon(PackedVector2Array([a+Vector2(13,4),a+Vector2(-28,-10),a+Vector2(-41,18),a+Vector2(8,20)]),metal)
            elif k==Cut.SCYTHE:draw_arc(b+Vector2(14,-36),40,.28,1.99,25,metal,6.,true)
            else:
                draw_line(b+Vector2(-25,0),b+Vector2(27,0),metal,5.,true)
                draw_circle(a,13,Color("d96734"))
                draw_line(c+Vector2(-18,-14),c+Vector2(20,0),BRASS,6.,true)
        return
    if t==5:
        for j:int in 4:draw_arc(c,14+j*6,0.,TAU,50,MINT,3.7,true)
        draw_line(c+Vector2(19,24),c+Vector2(34,43),MINT,6,true)
        draw_line(c+Vector2(31,39),c+Vector2(51,41),BRASS,8,true)
        return
    draw_line(a,b,wood,6,true)
    if t==1:
        draw_arc(a+Vector2(1,-4),10,-.37,PI+.43,14,BRASS,4,true)
        draw_line(a+Vector2(-8,-1),a+Vector2(10,-8),BRASS,5,true)
        draw_colored_polygon(PackedVector2Array([b+Vector2(-13,-9),b+Vector2(15,1),b+Vector2(9,18),b+Vector2(-6,24),b+Vector2(-18,10)]),metal)
    elif t==2:
        draw_line(b+Vector2(-31,-11),b+Vector2(31,11),metal,7,true)
        for j:int in range(-4,5):
            var start:=b+Vector2(j*7,j*2.45)
            draw_line(start,start+Vector2(-4,10),metal,3.,true)
    elif t==3:
        draw_line(b,b+Vector2(19,4),metal,5,true)
        draw_colored_polygon(PackedVector2Array([b+Vector2(4,-4),b+Vector2(34,6),b+Vector2(31,20),b+Vector2(0,10)]),metal)
    elif t==4:
        draw_line(a+Vector2(-18,-4),a+Vector2(19,4),metal,5,true)
        for i:int in range(-2,3):draw_circle(b+Vector2(i*10,9),8,metal)
        panel(Rect2(b+Vector2(-24,-18),Vector2(48,24)),Color("d96734"),5)
        draw_line(b+Vector2(-33,5),b+Vector2(33,5),BRASS,5,true)

func catalogue() -> void:
    draw_rect(Rect2(Vector2.ZERO,size),Color("031513aa"))
    var o:=size*.5-Vector2(515,320)
    plate(Rect2(o,Vector2(1030,640)),23)
    txt(o+Vector2(37,64),"Tool shed",40,SNOW,display)
    txt(o+Vector2(261,57),"Star up to five tools to hang them on the rack.",18,PALE)
    button("shelf_close",Rect2(o+Vector2(818,25),Vector2(178,45)),"Back to shed   Esc")
    draw_line(o+Vector2(33,91),o+Vector2(997,91),EDGE,1.)
    for i:int in book.CATEGORIES.size():
        button("filter_"+str(i),Rect2(o+Vector2(35+i*133,112),Vector2(124,43)),book.CATEGORIES[i],book.category==i)
    var ids:=book.entries(state)
    if ids.is_empty():
        txt(o+Vector2(45,243),"No favourites yet" if book.category==1 else "Your kit is empty",27,SNOW,display)
        para(o+Vector2(45,290),"Choose All tools to browse the shed.",450.)
    for n:int in book.SIZE:
        var idx:=book.page*book.SIZE+n
        if idx>=ids.size():break
        var t:=ids[idx]
        var point:=o+Vector2(35,174+n*69)
        var r:=Rect2(point,Vector2(461,60))
        hits["row_"+str(t)]=r
        var active:=book.selected==t
        var shade:=Color("356457") if active else (TILE if r.has_point(pointer) else INK)
        panel(r,shade,10,BRASS if active else Color("35554d"))
        txt(point+Vector2(18,37),"%02d"%t,16,BRASS,bold)
        txt(point+Vector2(69,38),book.name_of(t),21,SNOW,bold)
        txt(point+Vector2(278,37),book.location(state,t),17,MINT,bold)
        var slot:=Rect2(point+Vector2(470,0),Vector2(53,60))
        hits["star_"+str(t)]=slot
        panel(slot,TILE if not slot.has_point(pointer) else Color("496956"),10)
        star(slot.get_center(),14,book.pins.has(t),BRASS if book.pins.has(t) else PALE)
    if ids.size()>book.SIZE:
        button("previous",Rect2(o+Vector2(35,522),Vector2(124,40)),"Previous",false,book.page==0)
        centre(o+Vector2(293,550),"Page %d"%(book.page+1),17,PALE)
        button("next",Rect2(o+Vector2(433,522),Vector2(124,40)),"Next",false,(book.page+1)*book.SIZE>=ids.size())
    else:txt(o+Vector2(37,552),"Star a tool to give it a hook on the rack.",19,PALE)
    detail(o)
    draw_line(o+Vector2(33,579),o+Vector2(997,579),EDGE,1.)
    var help:="Up / down   Browse       F   Favourite       E   Equip       Q   Close"
    txt(o+Vector2(28,616),help if book_notice=="" else book_notice,17,BRASS,bold,HORIZONTAL_ALIGNMENT_CENTER,974.)

func detail(o:Vector2) -> void:
    var t:=book.selected
    var x:=o+Vector2(586,112)
    panel(Rect2(x,Vector2(410,451)),Color("0c2523"),16,EDGE)
    if t<=0:
        star(x+Vector2(205,137),38,false,BRASS)
        centre(x+Vector2(205,224),"Choose a tool to inspect it",20,PALE)
        return
    var c:=x+Vector2(205,82)
    draw_circle(c,66,TILE)
    draw_arc(c,66,0.,TAU,60,EDGE,1.5,true)
    icon(c,t)
    centre(x+Vector2(205,187),book.name_of(t),32,SNOW,display)
    if t>Catalogue.BASE:
        var k:=t-Catalogue.BASE
        centre(x+Vector2(205,219),Cut.HINTS[k],18,MINT)
        draw_multiline_string(ui,x+Vector2(24,256),Cut.NOTES[k],HORIZONTAL_ALIGNMENT_CENTER,362,17)
        var use:=cap(Bindings.RT) if pad_active else "left mouse"
        centre(x+Vector2(205,343),"On foot    ·    Hold "+use+" to work",17,BRASS)
        var out:=book.out(state,t)
        button("take",Rect2(x+Vector2(24,372),Vector2(168 if out else 362,54)),"Use tool" if out else "Take and equip",true)
        if out:button("return",Rect2(x+Vector2(206,372),Vector2(180,54)),"Return to shed")
        return
    centre(x+Vector2(205,219),W.PURPOSE[t],18,MINT)
    draw_multiline_string(ui,x+Vector2(24,260),Catalogue.DESCRIPTIONS[t],HORIZONTAL_ALIGNMENT_CENTER,362,18)
    var uses:=mini(state.experience[t],W.USES)
    var progress:="Job brush unlocked" if uses==W.USES else "Brush practice    %d / %d"%[uses,W.USES]
    centre(x+Vector2(205,343),progress,17,BRASS)
    var carried:=bool(state.kit&(1<<t))
    var width:=168. if carried else 362.
    button("take",Rect2(x+Vector2(24,372),Vector2(width,54)),("Use tool" if state.held==t else "Equip") if carried else "Take and equip",true)
    if carried:button("return",Rect2(x+Vector2(206,372),Vector2(180,54)),"Return to shed")
