extends "res://ui/start.gd"
## The notebook is a view of the current world. Turning a page never takes a
## new sample, awards a sighting or mutates the state behind a time pin.
const Web:=preload("res://sim/food_web.gd")
const PEN:=Color("302f29")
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
    scrawl.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):720.}
    var noise:=FastNoiseLite.new()
    noise.frequency=.45
    noise.fractal_octaves=3
    grain=NoiseTexture2D.new()
    grain.width=1152
    grain.height=660
    grain.noise=noise
    grain.generate_mipmaps=false
    grain.color_ramp=Gradient.new()
    grain.color_ramp.colors=PackedColorArray([Color("765e4234"),Color("fffdec08")])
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
    # The controller footer sits below the tab row. Leave clearance for
    # both even when switching input device with the book already open.
    var o:=(size*.5-Vector2(590,389)).round()
    var valley:=menu=="Valley"
    var tab:=2 if valley else leaf
    panel(Rect2(o+Vector2(-4,18),Vector2(1190,712)),Color("0e100d77"),23)
    draw_texture_rect(preload("res://art/fieldbook.svg"),Rect2(o,Vector2(1180,720)),false)
    paper(o)
    draw_texture_rect(grain,Rect2(o+Vector2(29,31),Vector2(1120,639)),false)
    sketches.study(self,"sprig",o+Vector2(413,54),.94,-.064)
    var a:=o+Vector2(83,0)
    var b:=o+Vector2(632,0)
    txt(a+Vector2(0,61),"MOSSBECK    /    ALMANAC",15,FOX,caps)
    txt(a+Vector2(-3,121),str(["The living farm","Plant ledger","Valley bestiary"][tab]),39,PEN,display)
    txt(b+Vector2(0,61),("TIME TRIAL    /    " if clock.testing else "FARM    /    ")+W.stamp(state.minute).to_upper(),15,FOX,caps)
    if tab==0:living(a,b)
    elif tab==1:crop_ledger(a,b)
    else:watch_list(a,b)
    var row:=o+Vector2(35,735)
    if valley:
        choice("walk_more",row,"Keep walking   ·   B",265,true)
        choice("walk_done",row+Vector2(823,0),"Return to farm   ·   F4",289)
    else:
        for i:int in 3:choice("leaf"+str(i),row+Vector2(193*i,0),TABS[i],177,i==leaf)
        choice("close",row+Vector2(914,0),"Close    Q / Esc",196)
    choice("print_notes",row+Vector2(589,0),"Handwriting" if print_notes else "Print notes",186)
    txt(a+Vector2(0,651),"MOSSBECK     •     YORKSHIRE",13,FOX,caps)
    txt(b+Vector2(0,651),"FIELD NOTES      /      %02d"%[tab+1],13,FOX,caps)

# Warm, unruled stock. Keep the existing leather cover and the page
# silhouettes. Only the edges and the fold cast shadows over the paper.
func paper(o:Vector2)->void:
    var xs:Array[int]=[29,53,180,513,562,589,591,620,680,1022,1126,1149]
    var shades:Array[int]=[0xd9bf8d,0xeedbb3,0xf8eccd,0xf7eaca,0xedddb9,0xb09a75,0xac926b,0xecdbb6,0xf7ebcd,0xfbf0d1,0xf2e4bc,0xdac08f]
    for i:int in range(1,xs.size()):
        var l:=float(xs[i-1])
        var r:=float(xs[i])
        var top:=36. if i in [5,6,7] else 29.
        var left:=Color.hex(int(shades[i-1])*256+255)
        var right:=Color.hex(int(shades[i])*256+255)
        draw_polygon(PackedVector2Array([o+Vector2(l,top),o+Vector2(r,top),o+Vector2(r,662),o+Vector2(l,662)]),PackedColorArray([left,right,right,left]))
    # The compass ribbon overlaps only the free outside corner.
    draw_texture_rect_region(preload("res://art/fieldbook.svg"),Rect2(o+Vector2(1032,13),Vector2(51,99)),Rect2(1032,13,51,99))

func count_note(n:int,singular:String)->String:
    return str(n)+" "+singular+("" if n==1 else "s")

func living(a:Vector2,b:Vector2)->void:
    var web:=state.garden.web
    var r:=web.today
    var logbook:=web.history
    var samples:=floori(logbook.size()/float(Web.WIDTH))
    txt(b+Vector2(-2,121),"In the margins",37,FERN,display)
    txt(a+Vector2(0,177),"ACTIVITY",14,FERN,caps)
    txt(a+Vector2(150,177),"NOW",14,FERN,caps)
    txt(a+Vector2(221,177),"%d DAYS"%samples if samples>1 else "TODAY",14,FERN,caps)
    if samples>1:txt(a+Vector2(385,177),"CHANGE",14,FOX,caps)
    else:txt(a+Vector2(391,177),"0 – 100",14,FOX,caps)
    for i:int in 5:
        var p:=a+Vector2(0,224+60*i)
        var value:=r[i+1]
        var col:=FOX if i in [1,4] else FERN
        txt(p,Web.HEADINGS[i],19,PEN,bold)
        txt(p+Vector2(148,1),str(value),24,col,display,HORIZONTAL_ALIGNMENT_RIGHT,41.)
        if samples>1:
            # Spread the real observations across the full strip. All five
            # strips share one vertical scale, even on a very quiet day.
            var series:=PackedVector2Array()
            for j:int in samples:
                var score:=logbook[j*Web.WIDTH+i+1]
                series.append(p+Vector2(221.+137.*j/(samples-1),11.-score*.40))
            Pencil.trace(self,series,col,3.25,i*43)
            Pencil.dot(self,series[-1],col,4.1)
            var diff:=value-logbook[(samples-2)*Web.WIDTH+i+1]
            txt(p+Vector2(390,0),"%+d"%diff if diff else "steady",18,col,bold)
        else:
            # With no yesterday, draw a horizontal measure rather than a
            # fictional trend. Its last dot sits at the exact score.
            var start:=p+Vector2(221,-7)
            var finish:=start+Vector2(2.26*value,0)
            for n:int in 2:
                var mark:=start+Vector2(226*n,0)
                Pencil.trace(self,[mark+Vector2.UP*6,mark+Vector2.DOWN*6],Color("867854"),1.7,17+i+n)
            if value>0:
                for j:int in 3:
                    var lift:=Vector2(0,2.8*(j-1))
                    Pencil.trace(self,[start+lift,finish+lift],col,2.1,i*29+j)
            Pencil.dot(self,finish,col,4.)
    pencil(a+Vector2(0,527),"Just the first day. Come back tomorrow to see what’s changed." if samples<2 else "Each dot marks today. The figures on the right show the change since yesterday.",456,FERN)
    txt(a+Vector2(0,608),"Activity out of 100, recorded at midnight.",18,PEN,bold)
    var sign:="Quiet wings. Look for bees on clover and comfrey." if r[1]<25 else "Busy wings. Watch the bean flowers give way to pods."
    txt(b+Vector2(0,177),count_note(r[6],"flowering plant")+"   /   "+count_note(r[8],"woody shelter"),20,FERN,bold)
    pencil(b+Vector2(0,220),sign,276)
    sketches.study(self,"bee",b+Vector2(291,182),.91,.038)
    txt(b+Vector2(0,349),count_note(r[7],"aphid host")+"   /   "+count_note(r[9],"young tree"),20,FERN,bold)
    pencil(b+Vector2(0,391),"Birds and ladybirds brought aphid pressure down by %d today."%r[10] if r[10]>0 else "Watch for ladybirds a day or two after the aphids appear.",459)
    pencil(b+Vector2(0,504),"Roe nibble tender shoots. Check the young trees for signs of browsing." if r[9] else "No young saplings today. Roe deer browse the tender tips when they find them.",451,FOX)
    txt(b+Vector2(0,609),"Daily estimates   ·   Up to a fortnight",17,PEN,bold)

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
    sketches.study(self,"bee",b+Vector2(271,42),.58,-.11)
    pencil(b+Vector2(0,186),"The percentage adjusts growth while conditions allow it. A dry root still needs water." if g.rules.values[g.rules.WILDLIFE] else "Observe only. Wildlife is recorded without changing plant growth.",452)
    pencil(b+Vector2(0,307),"Flowers feed visiting insects. In turn, pollinators help fruit and pods form.",455,FERN)
    pencil(b+Vector2(0,424),"Aphids sap new growth. Ladybirds follow the aphids, and birds feed near cover.",448,FOX)
    var ready:=0
    for i:int in g.sites.size():
        if g.stage(i)==5 and g.yield_count(i)>0:ready+=1
    txt(b+Vector2(0,551),"%d ready to pick   /   "%ready+count_note(sum_goods(),"item")+" in the basket",18,PEN,bold)
    txt(b+Vector2(0,596),"%d litres in the butt   /   %.1f °C"%[roundi(state.water.butt*.001),state.air().temp],18,FERN,bold)

func sum_goods()->int:
    var total:=0
    for amount:int in state.garden.basket:total+=amount
    return total

func watch_list(a:Vector2,b:Vector2)->void:
    var diary:=state.diary
    txt(b+Vector2(-2,121),"Field signs",37,FERN,display)
    if diary.seen&1:sketches.study(self,"robin",b+Vector2(269,42),.64,-.03)
    for i:int in 7:
        var logged:=bool(diary.seen&(1<<i))
        var p:=(a if i<4 else b)+Vector2(0,176+(i%4)*118)
        txt(p,W.Notes.NAMES[i] if logged else ("Bird   /   ?" if i<4 else "Mammal   /   ?"),21,FERN if logged else FOX,bold)
        pencil(p+Vector2(0,35),W.Notes.SIGNS[i] if logged else HINTS[i],453)
    txt(b+Vector2(0,542),"%d of 7 seen    /    "%diary.count()+("Peace of mind  +1" if diary.calm(state.minute) else "Upper Beck"),20,FERN,bold)
    pencil(b+Vector2(0,585),"F4 to walk. G for a closer look, E to record.",448,FOX)
