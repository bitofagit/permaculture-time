extends "res://ui/plant_book.gd"
## The same board opens from the barn, the yard and the farm desk.
## Page, cursor and an unfinished offer belong to the UI, never a save.
const Shelf:=W.Common
const SCRIPT_FACE:=preload("res://art/Caveat.ttf")
const FLOUR:=Color("fff5d8")
const LIME:=Color("afe2c5")
const SUN:=Color("ffcf83")
var chalk_return:=""
var chalk_person:=0
var chalk_index:=0
var chalk_amount:=1
var chalk_page:=0
var chalk_note:=""

## Remember which screen brought us here. Someone reading the barn door and someone
## using the crew menu need different destinations when they press Back.
func open_slate()->void:
    chalk_return=menu
    menu="Sharing"
    hits.clear()
    chalk_person=state.common.visits%2
    chalk_index=0
    chalk_amount=1
    chalk_page=0
    chalk_note=""

## Read and edit the farm's sharing rules. A preview can be rewound, so only allow
## manual decisions in the present.
func chalk_action(id:String)->void:
    var a:=state.common
    var t:=state.trade
    if not t.rules.neighbours() or clock.testing:return
    hits.clear()
    chalk_note=""
    match id:
        "leaf":chalk_page=1-chalk_page
        "natural":a.change(Shelf.AUTO)
        "hand":a.change(Shelf.BY_HAND)
        "off":a.change(Shelf.OFF)
        "less","more":
            if a.mode==Shelf.AUTO:a.reserve=clampi(a.reserve+(1 if id=="more" else -1),0,99)
        _:
            if a.mode!=Shelf.BY_HAND:return
            var kinds:=Shelf.stock(t)
            match id:
                "person":chalk_person=1-chalk_person
                "parcel":
                    if a.collect(t,state.day(),state.minute):
                        chalk_page=0
                        chalk_note="On the shelf. Ta, "+W.Trade.NAMES[a.guest]+"!"
                "earlier","later":
                    if kinds.is_empty():return
                    chalk_index=posmod(chalk_index+(1 if id=="later" else -1),kinds.size())
                    chalk_amount=1
                "minus","plus","give":
                    if kinds.is_empty():return
                    var k:=kinds[mini(chalk_index,kinds.size()-1)]
                    var spare:=t.barn[k]-Shelf.promised(t,k,state.minute)
                    if id=="give":
                        if a.give(t,state.holding,state.minute,chalk_person,k,chalk_amount):
                            chalk_note="Left a basket for "+W.Trade.NAMES[chalk_person]+"."
                            chalk_page=0
                            chalk_amount=1
                        else:chalk_note="That much isn’t spare."
                    else:chalk_amount=clampi(chalk_amount+(1 if id=="plus" else -1),1,clampi(spare,1,99))

func stroke_line(a:Vector2,b:Vector2,c:Color,weight:float=1.7)->void:
    var pts:=PackedVector2Array()
    var v:=a.direction_to(b).orthogonal()
    for i:int in 44:pts.append(a.lerp(b,i/43.)+v*(sin(i*.79)+sin(i*1.83))*.52)
    draw_polyline(pts,c,weight,true)

func chalk_leaf(at:Vector2,dir:float)->void:
    var v:=Vector2(dir,-.16)
    stroke_line(at,at+v*72,LIME,2.)
    for i:int in 4:
        for j:int in [-1,1]:
            var p:=at+v*(i*15.+9.)
            var tip:=p+v*16.+Vector2(0,j*(19.-i*2.))
            var mid:=p.lerp(tip,.5)
            draw_polyline(PackedVector2Array([p,mid+Vector2(5.*dir,-j*3.),tip,mid-Vector2(4.*dir,-j*3.),p]),LIME,1.9,true)

func chalk_button(id:String,p:Vector2,w:float,s:String,on:bool=false,px:int=19)->void:
    var r:=Rect2(p,Vector2(w,44))
    hits[id]=r
    var high:=r.has_point(pointer)
    panel(r,Color("fcdb99") if on else (Color("47615b") if high else Color("233f39")),5,SUN if high or on else Color("7c998a"))
    txt(p+Vector2(0,22+px*.35),s,px,INK if on else FLOUR,bold,HORIZONTAL_ALIGNMENT_CENTER,w)
    if high:draw_rect(r.grow(3.),SUN,false,2.)

func chalk_view()->void:
    var t:=state.trade
    var a:=state.common
    var o:=(size-Vector2(1096,650))*.5
    draw_rect(Rect2(Vector2.ZERO,size),Color("09150fe2"))
    var board:=Rect2(o,Vector2(1096,650))
    blocks.append(board.grow(24))
    panel(board.grow(24),Color("502e1e"),10)
    panel(board.grow(20),Color("b37845"),8,Color("e4b470"))
    panel(board.grow(12),Color("704326"),5,Color("dfad6d"))
    panel(board.grow(6),Color("31261b"),3)
    panel(board,Color("183531"),2,Color("ac855b"))
    for x:int in [-15,1111]:
        for y:int in [-15,665]:pinhead(o+Vector2(x,y),4.)
    # Faint old eraser marks, fixed in board space. Never use the farm RNG.
    for i:int in 125:
        var p:=o+Vector2(22+posmod(i*1331,891),16+posmod(i*317,606))
        draw_line(p,p+Vector2(80+posmod(i*113,94),sin(i*7.5)*15.),Color("d4eed307"),1.+posmod(i,7),true)
    centre(o+Vector2(548,78),"The sharing shelf",64,FLOUR,SCRIPT_FACE)
    for j:int in [-1,1]:chalk_leaf(o+Vector2(548+j*228,61),j)
    stroke_line(o+Vector2(34,104),o+Vector2(1062,104),Color("a1b8a0"))
    stroke_line(o+Vector2(635,125),o+Vector2(635,551),Color("8aab95"))
    txt(o+Vector2(47,151),"Down the lane",36,SUN,SCRIPT_FACE)
    if a.lines.size()>6:chalk_button("leaf",o+Vector2(488,115),116,"Recent" if chalk_page else "Older")
    var start:=chalk_page*6
    if a.lines.is_empty():
        txt(o+Vector2(57,247),"Nell, save a few for the house.",36,FLOUR,SCRIPT_FACE)
        txt(o+Vector2(58,303),"Anything spare can go down the lane.",32,FLOUR,SCRIPT_FACE)
        txt(o+Vector2(364,370),"with love, Mabel",34,LIME,SCRIPT_FACE)
    for i:int in mini(6,a.lines.size()-start):
        var entry:=a.lines[start+i]
        var p:=o+Vector2(45,205+54*i)
        var incoming:=entry[3]>0
        var date:=W.stamp(entry[0]*1440).get_slice("   ",0)
        txt(p,date,26,Color("c6d6bf"),SCRIPT_FACE)
        txt(p+Vector2(103,0),("From " if incoming else "To ")+W.Trade.NAMES[entry[1]],29,LIME if incoming else SUN,SCRIPT_FACE)
        var goods:="%d   %s"%[absi(entry[3]),Shelf.food_name(entry[2],absi(entry[3]))]
        var width:=SCRIPT_FACE.get_string_size(goods,HORIZONTAL_ALIGNMENT_LEFT,-1,30).x
        txt(p+Vector2(273,0),goods,mini(30,floori(281.*30./width)),FLOUR,SCRIPT_FACE)
        stroke_line(p+Vector2(0,16),p+Vector2(552,14),Color("a9c7ac49"),1.)
    if a.due>=0 and t.rules.neighbours():
        var parcel:=Shelf.food_name(a.parcel,1)
        var when:="ready" if a.due<=state.day() else W.stamp(a.due*1440).get_slice("   ",0)
        txt(o+Vector2(44,539),"%s is bringing 1 %s   ·   %s"%[W.Trade.NAMES[a.guest],parcel.to_lower(),when],24,LIME,SCRIPT_FACE)
    var r:=o+Vector2(667,0)
    if not t.rules.neighbours():
        txt(r+Vector2(0,164),"A quiet lane",36,SUN,SCRIPT_FACE)
        txt(r+Vector2(0,226),"No neighbours in this scenario.",21,FLOUR)
    else:
        chalk_button("natural",r+Vector2(0,126),137,"Automatic",a.mode==Shelf.AUTO)
        chalk_button("hand",r+Vector2(147,126),131,"By hand",a.mode==Shelf.BY_HAND)
        chalk_button("off",r+Vector2(288,126),106,"Off",a.mode==Shelf.OFF)
        if a.mode==Shelf.AUTO:
            txt(r+Vector2(0,228),"A little for the neighbours",33,SUN,SCRIPT_FACE)
            draw_multiline_string(ui,r+Vector2(0,273),"Once a week, Nell shares two or three from the fullest spare shelf. Mabel and Kit bring a little something back.",HORIZONTAL_ALIGNMENT_LEFT,396,20,-1,FLOUR)
            txt(r+Vector2(0,400),"Keep at home, per crop",27,LIME,SCRIPT_FACE)
            chalk_button("less",r+Vector2(0,420),63,"−")
            centre(r+Vector2(197,453),str(a.reserve),36,FLOUR,SCRIPT_FACE)
            chalk_button("more",r+Vector2(331,420),63,"+")
            txt(r+Vector2(0,509),"Promised food is set aside first.",19,FLOUR)
        elif a.mode==Shelf.OFF:
            txt(r+Vector2(0,239),"The shelf is closed",36,SUN,SCRIPT_FACE)
            draw_multiline_string(ui,r+Vector2(0,289),"No more visits or deliveries. The writing stays until you open up again.",HORIZONTAL_ALIGNMENT_LEFT,373,21,-1,FLOUR)
        else:
            chalk_button("person",r+Vector2(0,193),394,"To   "+W.Trade.NAMES[chalk_person]+"     ›")
            var kinds:=Shelf.stock(t)
            if kinds.is_empty():
                txt(r+Vector2(0,308),"Nothing edible on the shelves yet.",19,FLOUR)
            else:
                chalk_index=mini(chalk_index,kinds.size()-1)
                var k:=kinds[chalk_index]
                var free:=maxi(0,t.barn[k]-Shelf.promised(t,k,state.minute))
                chalk_button("earlier",r+Vector2(0,257),48,"‹")
                chalk_button("later",r+Vector2(346,257),48,"›")
                centre(r+Vector2(197,286),W.Trade.produce(k),18,FLOUR)
                txt(r+Vector2(0,334),"%d on shelf    ·    %d spare after promises"%[t.barn[k],free],18,LIME)
                if free>0:
                    chalk_button("minus",r+Vector2(0,359),51,"−")
                    centre(r+Vector2(101,389),str(chalk_amount),24,FLOUR)
                    chalk_button("plus",r+Vector2(151,359),51,"+")
                    chalk_button("give",r+Vector2(217,359),177,"Send basket",true)
            if a.due>=0 and a.due<=state.day():chalk_button("parcel",r+Vector2(0,430),394,"Collect from "+W.Trade.NAMES[a.guest])
            txt(r+Vector2(0,524),chalk_note if chalk_note else "You choose what leaves and comes in.",18,SUN)
    stroke_line(o+Vector2(35,561),o+Vector2(1061,562),Color("8aab95"))
    var message:="Your basket and the market cart are yours to keep."
    if a.due<0 and a.mode!=Shelf.OFF and not a.lines.is_empty() and t.rules.neighbours():
        var person:=a.lines[0][1]
        var thanks:=a.thanks(person,state.day())
        if thanks!="":message=thanks+"    — "+W.Trade.NAMES[person]
    txt(o+Vector2(46,616),message,30,FLOUR,SCRIPT_FACE)
    chalk_button("close",o+Vector2(859,584),201,"Back")
    panel(Rect2(o+Vector2(163,651),Vector2(73,13)),FLOUR,4)
    panel(Rect2(o+Vector2(243,652),Vector2(39,12)),LIME,4)
