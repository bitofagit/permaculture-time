extends "res://ui/start.gd"
## The notebook is a view of the current world. Turning a page never takes a
## new sample, awards a sighting or mutates the state behind a time pin.
const Web:=preload("res://sim/food_web.gd")
const PEN:=Color("302f29")
const FOX:=Color("8e3923")
const FERN:=Color("275841")
const TABS:Array[String]=["The web","Crops","Bestiary","Scans","Pastures"]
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
    if id!="print_notes":note_open=false
    if id=="all_scans":
        leaf=3
        filter_id=-1
        offset=0
    elif id=="close":
        if manual:manual=false
        else:menu=""
    elif id=="manual":
        manual=not manual
        volume=0
    elif id=="manual_home":volume=0
    elif id=="soil_spread":volume=state.garden.cards.size()+2
    elif id=="page_next":volume=posmod(volume+1,state.garden.cards.size()+3)
    elif id=="page_last":volume=posmod(volume-1,state.garden.cards.size()+3)
    elif id=="older":offset+=4
    elif id=="newer":offset=maxi(0,offset-4)
    elif id=="filter":
        filter_id=posmod(filter_id+2,10)-1
        offset=0
    elif id=="print_notes":print_notes=not print_notes
    elif id.begins_with("leaf"):
        manual=false
        leaf=clampi(id.trim_prefix("leaf").to_int(),0,TABS.size()-1)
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
    if manual and not valley:
        reference(o)
        return
    paper(o)
    draw_texture_rect(grain,Rect2(o+Vector2(29,31),Vector2(1120,639)),false)
    sketches.study(self,"sprig",o+Vector2(413,54),.94,-.064)
    var a:=o+Vector2(83,0)
    var b:=o+Vector2(632,0)
    txt(a+Vector2(0,61),"MOSSBECK    /    FARM JOURNAL",15,FOX,caps)
    txt(a+Vector2(-3,121),str(["The living farm","Plant ledger","Valley bestiary","Lens notes","Pasture diary"][tab]),39,PEN,display)
    txt(b+Vector2(0,61),("TIME TRIAL    /    " if clock.testing else "FARM    /    ")+W.stamp(state.minute).to_upper(),15,FOX,caps)
    if tab==0:living(a,b)
    elif tab==1:crop_ledger(a,b)
    elif tab==2:watch_list(a,b)
    elif tab==3:observations(a,b)
    else:pasture_notes(a,b)
    var row:=o+Vector2(35,735)
    if valley:
        choice("trail_map",row+Vector2(279,0),"Walking routes   R",253)
        choice("walk_more",row,"Keep walking   ·   B",265,true)
        choice("walk_done",row+Vector2(823,0),"Return to farm   ·   F4",289)
    else:
        for i:int in TABS.size():choice("leaf"+str(i),row+Vector2(119*i,0),TABS[i],113,i==leaf)
        choice("manual",row+Vector2(782,0),"Almanac",156)
        choice("close",row+Vector2(948,0),"Close   Q",155)
    choice("print_notes",row+Vector2(596,0),"Handwriting" if print_notes else "Print notes",176)
    txt(a+Vector2(0,651),"MOSSBECK     •     YORKSHIRE",13,FOX,caps)
    if not valley:choice("estate",b+Vector2(208,620),"Farm book   F10",233)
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

var manual:=false
var volume:=0
var filter_id:=-1
# A notification refers to one saved note, never whatever is now under
# the crosshair. The timer and selection are UI state, outside the save.
var note_slot:=-1
var note_caption:=""
var note_line:=""
var note_left:=0.
var note_open:=false

func announce_scan(slot:int,caption:String)->void:
    if not state.holding.scans.has(slot):return
    note_slot=slot
    note_caption=caption.strip_edges()
    note_line=state.holding.scans[slot]
    note_left=6.
    note_open=false
    sparkle=1.45
    filter_id=-1
    offset=0

func same_note()->bool:
    return note_slot>=0 and state.holding.scans.get(note_slot,"")==note_line

func recent_scan()->bool:
    return note_left>0. and not clock.testing and menu=="" and same_note()

func open_scan()->void:
    if not recent_scan():return
    note_left=0.
    note_open=true
    scan_down=false
    manual=false
    leaf=3
    filter_id=-1
    offset=0
    menu="Almanac"
    hits.clear()
    queue_redraw()

func scan_card()->void:
    if not recent_scan() or clean or clock.confirm or dial>=0:return
    var w:=minf(414.,size.x-880.)
    if w<315.:w=315.
    var p:=Vector2((size.x-w)*.5,maxf(202.,size.y*.5-156.)).round()
    var r:=Rect2(p,Vector2(w,78))
    hits["read_scan"]=r
    plate(r)
    var focus:=r.has_point(pointer)
    if focus:panel(r.grow(-4),TILE,8,BRASS)
    # A two-page journal mark, readable without icon fonts.
    var mark:=p+Vector2(40,39)
    for side:float in [-1.,1.]:
        var dx:=Vector2(side*17.,0.)
        draw_colored_polygon(PackedVector2Array([mark+Vector2(side,-10),mark+dx+Vector2(0,-14),mark+dx+Vector2(0,10),mark+Vector2(side,14)]),BRASS)
        for line:int in 3:
            var y:=-5.+line*5.
            draw_line(mark+Vector2(4.*side,y),mark+Vector2(13.*side,y-2.),ETCH,1.4,true)
    var caption:="Scanned   ·   "+note_caption
    while caption.length()>15 and bold.get_string_size(caption+"…",HORIZONTAL_ALIGNMENT_LEFT,-1,20).x>w-91.:
        caption=caption.left(-1)
    if caption!="Scanned   ·   "+note_caption:caption+="…"
    txt(p+Vector2(74,33),caption,20,SNOW,bold)
    txt(p+Vector2(74,59),(minus() if pad_active else "J")+"   Read journal entry",17,MINT,bold)
    draw_line(p+Vector2(13,72),p+Vector2(13+(w-26)*note_left/6.,72),GILT,2.,true)

func scan_detail(a:Vector2,b:Vector2)->void:
    txt(a+Vector2(0,183),Camera.OPTICS[slot_lens(note_slot)].to_upper()+"   /   OBSERVATION",16,FERN,caps)
    draw_multiline_string(display,a+Vector2(0,244),note_caption,HORIZONTAL_ALIGNMENT_LEFT,446,32,3,PEN)
    txt(a+Vector2(0,386),note_line.get_slice("   /   ",0),20,FOX,bold)
    choice("all_scans",a+Vector2(0,550),"All scans",208)
    txt(b+Vector2(0,115),"Field note",34,FERN,display)
    var start:=note_line.find("   /   ")
    var body:=note_line.substr(start+7) if start>=0 else note_line
    draw_multiline_string(ui if print_notes else scrawl,b+Vector2(0,189),body,HORIZONTAL_ALIGNMENT_LEFT,443,20 if print_notes else 26,-1,PEN)

var scan_down:=false
var scan_time:=0.
var scan_cell:=-1
const WAIT:=1.55

# One journal slot per site and lens. A later dig can replace an older
# observation there. Looking twice at the very same sample stays quiet.
func filed(slot:int)->bool:
    if not state.holding.scans.has(slot):return false
    if slot>=STOCK_START:return true
    if slot>=PARISH_START:return str(state.holding.scans[slot]).ends_with(" · ".join(readings()))
    if slot>=CLUB_START:
        # A new week's ledger may replace an older observation. Looking
        # twice at the same bill shouldn't spend another notebook slot.
        return str(state.holding.scans[slot]).ends_with(club_entry())
    var sample:=spade_sample()
    if sample.is_empty():return true
    var stamp:int=sample[SoilLife.WHEN]
    var line:String=state.holding.scans[slot]
    return line==W.stamp(stamp)+"   /   "+" · ".join(readings())

# Preserve all legacy notebook keys and append a second nine-lens range.
const OUTER_START:=9*V.COUNT
# Append four club habitat addresses per lens. Existing farm and outer
# parcel indices keep their meaning, including in old saved notebooks.
const CLUB_START:=OUTER_START+9*W.Outer.SIZE
const PARISH_START:=CLUB_START+9*Turf.ZONES
# Separate mobile subjects from stationary sites. Keep every earlier index.
const STOCK_START:=PARISH_START+9*W.Parish.OBSERVATIONS
func club_entry()->String:
    var k:=course_zone()
    var b:=state.turf
    b.update(state.minute,state.water.weather_seed,state.forced)
    var when:="Last summer, " if b.archive else ""
    var cost:="Fairways took %s."%Turf.litres(b.fair_litres)
    var note:=cost+" Water just the greens?"
    if cam.optic in [Camera.Optic.SOIL,Camera.Optic.NITROGEN]:note=cost+" Excess feed can wash downhill."
    elif cam.optic in [Camera.Optic.GUILD,Camera.Optic.LIFE]:note=cost+" "+turf_clue(k)
    return "%s. %s%s, %.1f mm rain. Club used %s. %s"%[b.chemical(k),when,b.period,b.rain_mm,Turf.litres(b.fair_litres+b.green_litres),note]
## Give each combination of lens and patch a different notebook address. A water
## reading and a wildlife reading at the same spot can then coexist.
func scan_slot()->int:
    if cam.sample_hit and cam.animal_kind>=0:return STOCK_START+cam.optic*W.Pasture.NAMES.size()+cam.animal_kind
    var k:=course_zone()
    if k>=0:return CLUB_START+cam.optic*Turf.ZONES+k
    if cam.sample_hit:
        var visit:=state.parish.observation(cam.aim)
        if visit>=0:return PARISH_START+cam.optic*W.Parish.OBSERVATIONS+visit
    if cam.sample_hit and not V.Reach.plot(cam.aim):
        return OUTER_START+cam.optic*W.Outer.SIZE+W.Outer.index(cam.aim)
    return cam.optic*V.COUNT+(nutrient_cell() if cam.optic==Camera.Optic.NITROGEN else V.cell(cam.aim))

static func slot_lens(k:int)->int:
    if k>=STOCK_START:return floori(float(k-STOCK_START)/W.Pasture.NAMES.size())
    if k>=PARISH_START:return floori(float(k-PARISH_START)/W.Parish.OBSERVATIONS)
    if k>=CLUB_START:return floori(float(k-CLUB_START)/Turf.ZONES)
    return floori(float(k-OUTER_START)/W.Outer.SIZE) if k>=OUTER_START else floori(float(k)/V.COUNT)

## Time a steady look at one target. A move to a new lens or patch restarts the timer.
## Return true when a new entry deserves a sound.
func scan_tick(dt:float)->bool:
    sparkle=maxf(0.,sparkle-dt)
    note_left=maxf(0.,note_left-dt)
    if clock.testing or menu!="":note_left=0.
    if cam.kind!=Camera.Kind.LENS or menu!="" or clock.testing or dial>=0:
        scan_down=false
    if not scan_down or not cam.sample_hit:
        scan_cell=-1
        scan_time=0.
        return false
    var slot:=scan_slot()
    if slot!=scan_cell:
        scan_time=0.
        scan_cell=slot
    var records:=state.holding.scans
    if filed(slot):
        if slot>=STOCK_START:
            scan_time+=dt
            if scan_time>=WAIT:
                announce_scan(slot,W.Pasture.NAMES[cam.animal_kind])
                scan_down=false
                scan_time=0.
        return false
    scan_time+=dt
    if scan_time<WAIT:return false
    if records.size()>=512 and not records.has(slot):
        scan_down=false
        toast("Lens notebook full   ·   512 entries")
        return false
    var sample:=spade_sample()
    var observed:int=state.minute if sample.is_empty() else sample[SoilLife.WHEN]
    if records.has(slot):records.erase(slot)
    # Completion consumes the entire hold. A changed reading, including
    # a new report at midnight, needs a full scan before replacing it.
    scan_time=0.
    var detail:=readings()
    var entry:=club_entry() if slot>=CLUB_START and slot<PARISH_START else " · ".join(detail)
    if slot>=STOCK_START:
        entry=detail[0]+"   ·   "+W.Pasture.TIPS[cam.animal_kind]+"   ·   "+detail[2]
    records[slot]=(W.stamp(observed)+"   /   "+entry).left(300)
    if cam.optic==Camera.Optic.NITROGEN and state.story.in_plot(cam.aim) and not state.story.inspected:
        state.story.inspected=true
        toast("Orchard soil recorded   ·   Plant in a gap. The farm book has white clover.")
    announce_scan(slot,detail[0])
    scan_down=false
    return true

func scan_ring(line_y:int=-1)->void:
    var slot:=scan_slot()
    var known:=filed(slot)
    var key:=cap(JOY_BUTTON_RIGHT_STICK) if pad_active else bindings.key_name(bindings.primary(Bindings.KEYBOARD,KEY_E))
    var hint:="Hold "+key+"   ·   add to journal"
    if known:hint="Filed  ·  Journal  /  Scans"
    if not cam.sample_hit:hint="Aim at a visible patch"
    if line_y<0:line_y=414 if cam.optic==Camera.Optic.NITROGEN else 363
    txt(Vector2(83,line_y),hint,18,BRASS,bold)
    var c:=size*.5
    if scan_time>0. and not known:
        draw_arc(c,34,0.,TAU,66,DEEP,8.,true)
        draw_arc(c,34,-PI*.5,TAU*minf(1.,scan_time/WAIT)-PI*.5,66,BRASS,5.,true)

func observations(a:Vector2,b:Vector2)->void:
    if note_open and same_note():
        scan_detail(a,b)
        return
    var logbook:=state.holding.scans
    var keys:Array[int]=[]
    for slot:int in logbook:
        if filter_id<0 or slot_lens(slot)==filter_id:keys.append(slot)
    keys.reverse()
    if offset>=keys.size():offset=0
    choice("filter",b+Vector2(0,81),"Lens   /   "+("All" if filter_id<0 else Camera.OPTICS[filter_id]),253)
    if offset>0:choice("newer",b+Vector2(266,81),"←",75)
    if offset+4<keys.size():choice("older",b+Vector2(354,81),"→",75)
    if keys.is_empty():
        pencil(a+Vector2(0,209),"No notes here yet. Raise the goggles with G and find a patch of ground.",441)
        pencil(b+Vector2(0,209),"Hold E or the right stick button until the ring fills. Switch lens to see another side of the same patch.",440)
    for j:int in mini(keys.size()-offset,4):
        var k:=keys[offset+j]
        var p:=(a if j<2 else b)+Vector2(0,182+219*(j%2))
        if k>=CLUB_START:
            var title:="MOOR END   /   "+Turf.NAMES[(k-CLUB_START)%Turf.ZONES]
            if k>=STOCK_START:
                title="LIVESTOCK   /   "+W.Pasture.NAMES[(k-STOCK_START)%W.Pasture.NAMES.size()]
            elif k>=PARISH_START:
                var patch:=(k-PARISH_START)%W.Parish.OBSERVATIONS
                title="PARISH   /   "+state.parish.clues(patch,false,state.day())[0]
            txt(p,title+"   ·   "+Camera.OPTICS[slot_lens(k)],16,FERN,bold)
            draw_multiline_string(ui if print_notes else scrawl,p+Vector2(0,38),str(logbook[k]),HORIZONTAL_ALIGNMENT_LEFT,438,17 if print_notes else 22,5,PEN)
            continue
        var q:=W.Outer.centre((k-OUTER_START)%W.Outer.SIZE) if k>=OUTER_START else V.position_of(k%V.COUNT)
        txt(p,Camera.OPTICS[slot_lens(k)].to_upper()+"    /    %d, %d"%[q.x,q.y],17,FERN,caps)
        draw_multiline_string(ui if print_notes else scrawl,p+Vector2(0,42),str(logbook[k]),HORIZONTAL_ALIGNMENT_LEFT,436,18 if print_notes else 25,5,PEN)

func reference(o:Vector2)->void:
    var a:=o+Vector2(74,0)
    var b:=o+Vector2(630,0)
    for pos:Vector2 in [a,b]:
        draw_rect(Rect2(pos+Vector2(-32,33),Vector2(505,623)),Color("eef0da"))
        draw_rect(Rect2(pos+Vector2(-19,47),Vector2(478,595)),FERN,false,1.5)
        txt(pos+Vector2(1,86),"THE MOSSBECK ALMANAC     /     %02d"%(volume+1),15,FERN,caps)
        draw_line(pos+Vector2(0,102),pos+Vector2(434,102),FERN)
    if volume==0:
        txt(a+Vector2(0,157),"Room for hunters",34,FERN,display)
        txt(b+Vector2(0,157),"Scent & shelter",34,FERN,display)
        var items:Array[String]=[
            "Sunny stone • A lizard hunts small insects by day. In this model, warm wall edges lose less cabbage growth to leaf beetles. Lizards also eat useful invertebrates.",
            "Wildlife pond • Frogs hunt small slugs on mild nights. Try lettuce or young beans near the hollow. Ducks share the slug supply along their run.",
            "Build refuges in Farm & crew → Habitats. Scan with lens 8 by day and after dark. Compare equal beds beyond the wall or pond.",
            "Try rosemary or water mint near cabbage. The game makes host finding a little harder for beetles. A smell alone is unreliable. Many pests ignore it.",
            "Let clover or herbs flower. Adult hoverflies visit flowers. Many of their larvae eat aphids. Compare bean tips at the edge with a bare row.",
            "Pack different heights together. Leave light and root room for seedlings. Test two plots in T and change just one thing."]
        for i:int in items.size():note((a if i<3 else b)+Vector2(0,202+145*(i%3)),items[i],434,PEN,18)
    elif volume==state.garden.cards.size()+2:
        txt(a+Vector2(0,157),"A spadeful of life",31,FERN,display)
        txt(b+Vector2(0,157),"Two small experiments",31,FERN,display)
        var items:Array[String]=[
            "Turn a spadeful anywhere on the farm and pick Close on the lens wheel. Count the wrigglers. Hold the scan button to file the spot in your journal.",
            "Try several places in mild weather after a few damp days. A cold or dry patch can look empty while its worms shelter deeper down.",
            "Food means decaying organic matter. Packed records pressure before you dug. Both run from 0 to 100. A worm count is just one clue.",
            "Walk a strip repeatedly in wet weather. Check the intake limit through Root zone. Compare spadefuls beside the track and on it.",
            "Press T and choose Big Field. Sow a trial of clover, then pass a few weeks. Pan across to compare the untreated ground. To pin undoes the trial.",
            "In the wheat, cut with the combine and drill cover with the tractor. Watch roots, worms and then burrows return. Worm life is an index, not a count."]
        for j:int in items.size():note((a if j<3 else b)+Vector2(0,202+145*(j%3)),items[j],434,PEN,18)
    elif volume==state.garden.cards.size()+1:
        txt(a+Vector2(0,157),"What is in this bed?",31,FERN,display)
        txt(b+Vector2(0,157),"Try the Three Sisters",31,FERN,display)
        var items:Array[String]=[
            "Lens 3 reads nitrogen (N), phosphorus (P) and potassium (K). Each game index runs from 0 to 100. The most depleted nutrient limits growth.",
            "Plants draw on the bed as they grow. Compare sweetcorn and a bean in the same spot. Their needs differ.",
            "One fresh no-dig bed adds 2 N, 6 P and 8 K immediately. Another 8 N can become available on mild, moist mornings.",
            "An experiment inspired by Haudenosaunee gardens. Grow sweetcorn first. Once leaves open, try a climbing bean one metre away.",
            "Grow squash close by. See how far its cover reaches using lens 4. A thirsty plant still needs water.",
            "Pick the beans. Roots leave up to 10 N for later. Watch the reading on warm, damp mornings. Replant here and compare growth."]
        for j:int in items.size():note((a if j<3 else b)+Vector2(0,202+145*(j%3)),items[j],434,PEN,18)
    else:
        var c:=state.garden.cards[volume-1]
        var facts:Array=field_text[c.id]
        txt(a+Vector2(0,159),c.title,32,FERN,display)
        txt(b+Vector2(0,159),"Try it in the field",31,FERN,display)
        note(a+Vector2(0,218),str(facts[0]),417,PEN,21)
        note(a+Vector2(0,366),str(facts[1]),417,PEN,21)
        note(b+Vector2(0,219),str(facts[2]),421,PEN,21)
        note(b+Vector2(0,415),"This month in Yorkshire",421,FOX,19)
        note(b+Vector2(0,456),state.holding.S.TASKS[state.holding.S.month(state.minute)],420,PEN,20)
    var row:=o+Vector2(42,735)
    choice("manual",row,"←  Farm journal",236)
    choice("soil_spread",row+Vector2(245,0),"Soil life",158,volume==state.garden.cards.size()+2)
    choice("page_last",row+Vector2(418,0),"Previous",184)
    choice("page_next",row+Vector2(616,0),"Next",155,true)
    choice("manual_home",row+Vector2(818,0),"Pests & habitats",255)

# No new counters to keep in sync. On a forecast this reads the projected
# farm, including the cut dates that were present at that minute.
const DiaryVerge:=preload("res://sim/cutting.gd")
var verges:=DiaryVerge.new()

func pasture_notes(a:Vector2,b:Vector2)->void:
    var l:=state.holding.leys
    var day:=state.day()
    var ink:=Color("93683a")
    txt(a+Vector2(0,166),"KIT’S MEADOWS     /     GRASS COVER",15,FERN,caps)
    for i:int in 3:
        var p:=a+Vector2(0,214+i*85)
        var cover:=l.cover(i,day)
        var rested:=l.cover(i,day+7)
        var colour:=FERN if cover>=l.SAFE else FOX
        txt(p,l.NAMES[i]+("   ✓" if l.circuit&(1<<i) else ""),21,colour,bold)
        txt(p+Vector2(172,0),"%d%% now     ·     %d%% in a week"%[cover,rested],17,PEN)
        var start:=p+Vector2(2,24)
        Pencil.trace(self,[start,start+Vector2(429,0)],Color("b6a882"),2.,i)
        for stripe:int in 3:
            var s:=start+Vector2(0,stripe*3.-3.)
            Pencil.trace(self,[s,s+Vector2(4.29*rested,0)],ink,3.2,stripe+i)
            if cover:Pencil.trace(self,[s,s+Vector2(4.29*cover,0)],colour,3.2,stripe+i)
        var mark:=start+Vector2(4.29*l.SAFE,0)
        Pencil.trace(self,[mark+Vector2.UP*11,mark+Vector2.DOWN*11],FOX,2.2,i)
    pencil(a+Vector2(0,470),"Leave 35% on each field to earn Kit’s bell for Bracken. Gold shows a week of rest.",453,FERN)
    txt(a+Vector2(0,573),"%d drives   ·   %d rotations"%[l.moves,l.rounds],19,PEN,bold)
    txt(a+Vector2(0,608),"Six before tea   /   Farm & crew",17,FOX)
    txt(b+Vector2(0,120),"Edges & hedges",33,PEN,display)
    txt(b+Vector2(0,166),"STEMS    /    AVERAGE HEIGHT    /    FULL AGAIN",15,FERN,caps)
    for j:int in verges.VERGES.size():
        var total:=0.
        var stems:=0
        var ready:=state.minute
        for i:int in range(6*j,6*j+6):
            if not verges.standing(state,i):continue
            total+=verges.regrowth(state,i)
            stems+=1
            if state.holding.cut_dates.has(i):
                ready=maxi(ready,state.holding.cut_dates[i]+1440*verges.DAYS[verges.kinds[i]])
        var label:String=["West verge","Yard edge","East bank","Hedgerow"][j]
        var pos:=b+Vector2(0,206+47*j)
        txt(pos,label,19,PEN,bold)
        var report:="Ground in use"
        if stems:
            var date:="Full" if ready<=state.minute else W.stamp(ready).get_slice("   ",0)
            report="%d stems     ·     %d%%     ·     %s"%[stems,roundi(100.*total/stems),date]
        txt(pos+Vector2(156,0),report,18,FERN)
    var family:=state.holding.lambing
    var age:=family.age(state.minute)
    txt(b+Vector2(0,422),"The sheep fold",30,PEN,display)
    var line:="No ram booked. See the Lambing book under Livestock."
    if family.joined>=0:
        if age<0:line="Expecting. Look in on "+W.stamp(family.due())+"."
        else:
            line=("Twins" if family.count(state.minute)==2 else "One lamb")+"   ·   "
            line+=("Born today. " if age==0 else ("One day old. " if age==1 else "%d days old. "%age))
            line+="Still close to Mum." if age<42 else "Grazing with Mum."
    pencil(b+Vector2(0,473),line,447)
    txt(b+Vector2(0,597),"Growth and lambing dates are game estimates.",17,FOX)
