extends "res://ui/start.gd"
## The notebook is a view of the current world. Turning a page never takes a
## new sample, awards a sighting or mutates the state behind a time pin.
const Web:=preload("res://sim/food_web.gd")
const PEN:=Color("293630")
const FOX:=Color("8e3923")
const FERN:=Color("275841")
const TABS:Array[String]=["The web","Crops","Bestiary"]
const HINTS:Array[String]=["Watch the path as you arrive.","Search the meadow beside the path.","Follow the bend in the beck.","Look high above open grass.","Move slowly by the trees.","Scan the wooded slope.","Look across the water."]
var leaf:=0
var offset:=0
var print_notes:=false
var scrawl:=FontVariation.new()
var grain:NoiseTexture2D

func bind_book()->void:
    scrawl.base_font=preload("res://art/Caveat.ttf")
    scrawl.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):634.}
    var noise:=FastNoiseLite.new()
    noise.frequency=.45
    noise.fractal_octaves=3
    grain=NoiseTexture2D.new()
    grain.width=1152
    grain.height=660
    grain.noise=noise
    grain.generate_mipmaps=false
    grain.color_ramp=Gradient.new()
    grain.color_ramp.colors=PackedColorArray([Color("6c421545"),Color("fffceb00")])
    grain.changed.connect(queue_redraw)

func pencil(p:Vector2,s:String,w:float,colour:Color=PEN)->void:
    draw_multiline_string(ui if print_notes else scrawl,p,prompt(s),HORIZONTAL_ALIGNMENT_LEFT,w,19 if print_notes else 27,3,colour)

func book_command(id:String)->void:
    if id=="close":menu=""
    elif id=="print_notes":print_notes=not print_notes
    elif id.begins_with("leaf"):
        leaf=clampi(id.trim_prefix("leaf").to_int(),0,2)
        offset=0
    elif id=="earlier":offset=maxi(0,offset-10)
    elif id=="later" and offset+10<state.garden.sites.size():offset+=10
    hits.clear()
    queue_redraw()

func spread()->void:
    if not grain:bind_book()
    blocks.append(Rect2(Vector2.ZERO,size))
    draw_rect(Rect2(Vector2.ZERO,size),Color("100e09b4"))
    var o:=size*.5-Vector2(590,359)
    var valley:=menu=="Valley"
    var tab:=2 if valley else leaf
    panel(Rect2(o+Vector2(-4,18),Vector2(1190,712)),Color("0e100d77"),23)
    draw_texture_rect(preload("res://art/fieldbook.svg"),Rect2(o,Vector2(1180,720)),false)
    draw_texture_rect(grain,Rect2(o+Vector2(29,31),Vector2(1120,639)),false)
    var a:=o+Vector2(83,0)
    var b:=o+Vector2(632,0)
    txt(a+Vector2(0,61),"MOSSBECK    /    ALMANAC",15,FOX,caps)
    txt(a+Vector2(-3,121),str(["The living farm","Plant ledger","Valley bestiary"][tab]),39,PEN,display)
    txt(b+Vector2(0,61),("TIME TRIAL    /    " if clock.testing else "FARM    /    ")+W.stamp(state.minute).to_upper(),15,FOX,caps)
    for side:Vector2 in [a,b]:
        for y:int in range(146,634,40):draw_line(side+Vector2(0,y),side+Vector2(464,y+1),Color("78755244"),1.,true)
        draw_line(side+Vector2(0,143),side+Vector2(464,142),Color("71442f85"),1.,true)
    if tab==0:living(a,b)
    elif tab==1:crop_ledger(a,b)
    else:watch_list(a,b)
    var row:=o+Vector2(35,739)
    if valley:
        choice("walk_more",row,"Keep walking   ·   B",265,true)
        choice("walk_done",row+Vector2(823,0),"Return to farm   ·   F4",289)
    else:
        for i:int in 3:choice("leaf"+str(i),row+Vector2(193*i,0),TABS[i],177,i==leaf)
        choice("close",row+Vector2(914,0),"Close    Q / Esc",196)
    choice("print_notes",row+Vector2(589,0),"Handwriting" if print_notes else "Print notes",186)
    txt(a+Vector2(0,658),"ABOVE THE BECK     •     YORKSHIRE",13,FOX,caps)
    txt(b+Vector2(0,658),"FIELD NOTES      /      %02d"%[tab+1],13,FOX,caps)

func living(a:Vector2,b:Vector2)->void:
    var web:=state.garden.web
    var r:=web.today
    var logbook:=web.history
    var samples:=floori(logbook.size()/float(Web.WIDTH))
    txt(b+Vector2(-2,121),"In the margins",37,FERN,display)
    txt(a+Vector2(0,174),"DAILY ACTIVITY     /     0 – 100",14,FERN,caps)
    txt(a+Vector2(360,174),"CHANGE",14,FOX,caps)
    for i:int in 5:
        var p:=a+Vector2(0,218+60*i)
        var value:=r[i+1]
        txt(p,Web.HEADINGS[i],20,PEN,bold)
        txt(p+Vector2(151,0),str(value),22,FERN,display)
        var line:=PackedVector2Array()
        var col:=FOX if i in [1,4] else FERN
        draw_line(p+Vector2(198,4),p+Vector2(331,4),Color("8866447e"))
        for j:int in samples:
            line.append(p+Vector2(330.-10.*(samples-j-1),2.-logbook[j*Web.WIDTH+i+1]*.40))
        if samples>=2:draw_polyline(line,col,2.2,true)
        draw_circle(line[-1],3.5,col,true,-1.,true)
        if samples>1:
            var diff:=value-logbook[(samples-2)*Web.WIDTH+i+1]
            txt(p+Vector2(369,0),"%+d"%diff if diff else "steady",19,col,bold)
        else:txt(p+Vector2(369,0),"first",18,FOX,ui)
    pencil(a+Vector2(0,522),"A fortnight of estimates. Each dot marks today’s activity, on a scale of 100.",454,FERN)
    txt(a+Vector2(0,619),"First entry. Check again tomorrow." if samples==1 else "%d days on file. Change since yesterday."%samples,18,PEN,bold)
    var sign:="Quiet wings. Try clover or comfrey in bloom." if r[1]<25 else "Busy wings. Watch the beans as flowers turn to pods."
    txt(b+Vector2(0,179),"%d flowering plants   /   %d woody shelters"%[r[6],r[8]],20,FERN,bold)
    pencil(b+Vector2(0,217),sign,310)
    draw_texture_rect(preload("res://art/humblebee.svg"),Rect2(b+Vector2(296,186),Vector2(166,119)),false)
    txt(b+Vector2(0,335),"%d aphid hosts   /   %d young trees"%[r[7],r[9]],20,FERN,bold)
    pencil(b+Vector2(0,375),"Birds and ladybirds took %d points off the aphid pressure today."%r[10] if r[10]>0 else "No drop from predators today. Watch for ladybirds after an aphid rise.",453)
    pencil(b+Vector2(0,495),"Roe nibble young shoots. Check Crops for the effect on each tree." if r[9] else "No tender saplings today. Roe can browse a young tree and slow it down.",451,FOX)
    txt(b+Vector2(0,617),"Daily survey   •   Changes appear at midnight",17,PEN,bold)

func crop_ledger(a:Vector2,b:Vector2)->void:
    var g:=state.garden
    offset=clampi(offset,0,10*floori((g.sites.size()-1)/10.))
    txt(a+Vector2(0,174),"PLANT",14,FERN,caps)
    txt(a+Vector2(210,174),"STAGE",14,FERN,caps)
    txt(a+Vector2(361,174),"WILDLIFE",14,FERN,caps)
    for i:int in range(offset,mini(g.sites.size(),offset+10)):
        var c:=g.card(i)
        var p:=a+Vector2(0,218+(i-offset)*40)
        txt(p,c.title,16 if c.title.length()>17 else 18,PEN,bold)
        txt(p+Vector2(210,0),c.labels[g.stage(i)],17,PEN,ui)
        var n:=g.wildlife(i)
        txt(p+Vector2(361,0),"%+d%%"%n if n else "—",19,FOX if n<0 else FERN,bold)
    txt(a+Vector2(0,618),"%d to %d of %d"%[offset+1,mini(g.sites.size(),offset+10),g.sites.size()],17,FERN,bold)
    if offset>0:choice("earlier",a+Vector2(186,586),"Earlier",119)
    if offset+10<g.sites.size():choice("later",a+Vector2(316,586),"Next",114)
    txt(b+Vector2(-2,121),"What moved?",37,FERN,display)
    pencil(b+Vector2(0,186),"The percentage adjusts growth while conditions allow it. A dry root still needs water." if g.rules.values[g.rules.WILDLIFE] else "Observe only. Wildlife is recorded without changing plant growth.",452)
    pencil(b+Vector2(0,307),"Flowers feed visiting insects. In turn, pollinators help fruit and pods form.",455,FERN)
    pencil(b+Vector2(0,424),"Aphids sap new growth. Ladybirds follow the aphids, and birds feed near cover.",448,FOX)
    var ready:=0
    for i:int in g.sites.size():
        if g.stage(i)==5 and g.yield_count(i)>0:ready+=1
    txt(b+Vector2(0,551),"%d ready to pick   /   %d items in the basket"%[ready,sum_goods()],18,PEN,bold)
    txt(b+Vector2(0,596),"%d litres in the butt   /   %.1f °C"%[roundi(state.water.butt*.001),state.air().temp],18,FERN,bold)

func sum_goods()->int:
    var total:=0
    for amount:int in state.garden.basket:total+=amount
    return total

func watch_list(a:Vector2,b:Vector2)->void:
    var diary:=state.diary
    txt(b+Vector2(-2,121),"Field signs",37,FERN,display)
    for i:int in 7:
        var logged:=bool(diary.seen&(1<<i))
        var p:=(a if i<4 else b)+Vector2(0,176+(i%4)*118)
        txt(p,W.Notes.NAMES[i] if logged else ("Bird   /   ?" if i<4 else "Mammal   /   ?"),21,FERN if logged else FOX,bold)
        pencil(p+Vector2(0,35),W.Notes.SIGNS[i] if logged else HINTS[i],453)
    txt(b+Vector2(0,542),"%d of 7 seen    /    "%diary.count()+("Peace of mind  +1" if diary.calm(state.minute) else "Upper Beck"),20,FERN,bold)
    pencil(b+Vector2(0,585),"F4 to walk. G for a closer look, E to record.",448,FOX)
