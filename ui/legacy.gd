extends "res://ui/consultant.gd"
const Legacy:=preload("res://sim/legacy_garden.gd")
const Stage:=preload("res://render_3d/legacy_stage.gd")
var inheritance:=Legacy.new()
var origin_page:="modes"
var theatre:Stage

func legacy_tick(dt:float)->void:
    if menu!="Start" or get("front")!="legacy":
        if theatre:
            theatre.queue_free()
            theatre=null
        return
    if not theatre:
        theatre=Stage.new()
        add_child(theatre)
    theatre.refresh(inheritance,dt)

func plot_button(id:String,a:Vector2,title:String,width:float=195.,hot:bool=false)->void:
    button("plot_"+id,Rect2(a,Vector2(width,43)),title,hot,false,17)

func legacy_view()->void:
    var g:=inheritance
    var o:=size*.5-Vector2(665,386)
    var left:=o+Vector2(24,116)
    var right:=o+Vector2(880,140)
    draw_rect(Rect2(Vector2.ZERO,size),Color("071D20DB"))
    plate(Rect2(o,Vector2(1330,772)),20)
    var strap:="WORM FOOD" if g.ghost() else ("CAMPAIGN STUDIO" if g.mode==g.MAKER else "GARDEN STUDIES")
    txt(o+Vector2(35,40),strap+"    /    "+g.slot()+"     •     "+("DESIGN" if g.editing else "SEASON "+str(g.turn+1)),15,BRASS,caps)
    txt(o+Vector2(32,90),g.heading() if not g.watch else "Night watch",39,SNOW,display)
    var tag:=g.warning if g.warning!="" else "Separate autosave"
    if g.file=="" and g.warning=="":tag="Practice session"
    txt(o+Vector2(768,70),tag,18,PALE)
    choice("front_back",o+Vector2(1122,40),"Back    ·    Esc",172)
    draw_line(o+Vector2(25,106),o+Vector2(1305,106),GILT,1.3,true)
    panel(Rect2(left,Stage.DIM),Color("102D34") if g.ghost() or g.watch else Color("304640"),14,EDGE)
    if g.ghost() or g.watch:
        for i:int in 88:
            var p:=left+Vector2(12+posmod(i*149,794),7+posmod(i*i*19,75 if not g.watch else 188))
            draw_circle(p,1.7 if i%4==0 else .95,Color("b8e1dda3"),true,-1,true)
        var moon:=left+Vector2(646,62 if not g.watch else 90)
        for i:int in 6:draw_circle(moon,17.+4*i,Color("fff6c30a"))
        draw_circle(moon,16.,Color("FBE6A9"),true,-1,true)
        draw_circle(moon-Vector2(7,5),15.,Color("19363C"),true,-1,true)
    if theatre and theatre.stage==g.watch:
        draw_texture_rect(theatre.get_texture(),Rect2(left,Stage.DIM),false)
        if not g.watch:plot_markers(g,left)
        effects(g,left)
    if g.watch:
        watch_view(g,left,right)
    else:
        var a:=g.plots[g.selected]
        var name:=str(["Empty",g.tree(),g.crop()][a[3]])
        if a[3]:name+="  "+str(a[4])+"/3"
        txt(right,"PLOT  %02d    •    "%(g.selected+1)+g.site(g.selected),16,BRASS,bold)
        txt(right+Vector2(0,40),name,29,SNOW,display)
        txt(right+Vector2(0,75),"Water %d / 6    ·    Soil cover %d / 2"%[a[1],a[2]],19,MINT,bold)
        if g.editing:editor_view(g,right)
        else:season_view(g,right)
        if not g.completed and not g.editing:
            caption(left+Vector2(410,37),"Three good seasons to mature    •    Orange marks show a setback",16,PALE)
        if g.completed:
            caption(left+Vector2(410,614),"The garden is thriving. Stay a while or turn the page.",20,BRASS)
        elif g.editing:
            caption(left+Vector2(410,614),"Select any bed. Changes to its height, water and cover save as you go.",19,PALE)
        else:
            caption(left+Vector2(410,608),g.objective(),21,BRASS)
            caption(left+Vector2(410,637),"Plot %02d     •     "%(g.selected+1)+g.balance(g.selected),17,Color("A6E2DB"),bold)
    if g.ask!="":
        hits.clear()
        draw_rect(Rect2(Vector2.ZERO,size),Color("041918BA"))
        var a:=size*.5-Vector2(337,124)
        plate(Rect2(a,Vector2(674,248)),18)
        txt(a+Vector2(32,58),"Return to the drawing board?" if g.ask=="edit" else "Start again?",31,SNOW,display)
        var warn:="Your three designs stay saved. This playthrough ends." if g.ask=="edit" else ("This chapter will restart." if g.ask=="retry" else "The first chapter will restart.")
        note(a+Vector2(34,106),warn+" Your main farm is safe.",599,PALE,19)
        plot_button("no",a+Vector2(34,168),"Keep playing",287,true)
        plot_button("yes",a+Vector2(345,168),"Confirm",288)

func caption(p:Vector2,s:String,px:int,tone:Color,font:Font=bold)->void:
    txt(p-Vector2(399,0),s,px,tone,font,HORIZONTAL_ALIGNMENT_CENTER,798.)

func plot_markers(g:Legacy,left:Vector2)->void:
    if theatre.marks.size()!=g.N:return
    for i:int in g.N:
        var p:=left+theatre.marks[i]
        var r:=Rect2(p-Vector2(61,72),Vector2(122,89))
        var focus:=r.has_point(pointer) and not g.completed
        if not g.completed:hits["plot_plot"+str(i)]=r
        var chosen:=i==g.selected
        var cell:=g.plots[i]
        var stalled:=cell[3]>0 and cell[4]<3 and g.snag(i,cell[3])!=""
        var tone:=BRASS if chosen else (SNOW if focus else NIGHT)
        if chosen or focus:
            panel(r,Color("FFE8B21A"),8,tone)
            panel(r.grow(-3.),Color.TRANSPARENT,6,tone)
        panel(Rect2(p-Vector2(46,14),Vector2(92,28)),tone,8,BRASS if chosen else BRONZE)
        txt(p+Vector2(-39,6),"%02d"%(i+1),15,INK if chosen or focus else SNOW,bold)
        for k:int in 6:
            var col:=Color("275780") if chosen or focus else Color("97DFDA")
            draw_circle(p+Vector2(-11+8*k,0),3.1,col if k<cell[1] else Color("72827D"))
        if stalled or cell[4]==3:
            var mark:=p+Vector2(46,-12)
            draw_circle(mark,11.,Color("F7B078") if stalled else MINT)
            centre(mark+Vector2(0,5),"!" if stalled else "✓",15,INK)

func editor_view(g:Legacy,p:Vector2)->void:
    var a:=g.page()
    var row:=p+Vector2(0,101)
    plot_button("land",row,"Height",129)
    plot_button("wet",row+Vector2(138,0),"Water",127)
    plot_button("soil",row+Vector2(274,0),"Cover",130)
    txt(row+Vector2(0,82),"CHAPTER    /    "+g.slot(),15,BRASS,caps)
    plot_button("prev",row+Vector2(215,52),"←",86)
    plot_button("next",row+Vector2(310,52),"→",94)
    plot_button("region",row+Vector2(0,108),str(g.PLACE[g.region()]))
    plot_button("goal",row+Vector2(207,108),str(g.GOALS[g.goal()]))
    plot_button("cost",row+Vector2(0,160),"Drying  ·  "+str(g.LEVELS[a[2]]))
    plot_button("budget",row+Vector2(207,160),"Actions  ·  "+str(a[3]))
    plot_button("village",row+Vector2(0,212),"Co-op  ·  "+("On" if g.village() else "Off"),195,g.village())
    plot_button("magic",row+Vector2(207,212),"Night watch  ·  "+("On" if g.night() else "Off"),195,g.night())
    note(row+Vector2(0,302),g.msg,403,MINT,19)
    note(row+Vector2(0,403),"Shared harvest adds a co-op. Night watch brings storybook visitors.",405,PALE,17)
    plot_button("play",row+Vector2(0,466),"Play from chapter one    →",404,true)

func season_view(g:Legacy,p:Vector2)->void:
    var msg:=g.msg
    if g.completed:
        txt(p+Vector2(0,150),"A good season",32,BRASS,display)
        note(p+Vector2(0,206),msg,394,PALE,22)
        var more:=g.chapter+1<g.pages.size()
        plot_button("next" if more else "again",p+Vector2(0,432),"Next chapter   →" if more else "Play again",405,true)
        if g.mode==g.MAKER:plot_button("edit",p+Vector2(0,489),"Edit the campaign",405)
        return
    txt(p+Vector2(0,111),"Tank %d / 9     Cuttings %d     Rain +%d"%[g.tank,g.chips,g.rain()],18,PALE)
    var crop:=g.crop()
    var ids:Array[String]=["tree","crop","water","mulch","lift","clear"]
    var labels:Array[String]=[g.tree(),crop,"Water  +2","Mulch  −1","Raise bed","Clear plot"]
    if g.ghost() and g.planted<0:
        ids[0]="urn"
        labels[0]="Return urn"
    if g.village():
        ids.append_array(["kindle","kiln","trial","share"])
        labels.append_array(["Hearth  ·  "+("Closed" if g.storm() else ("Lit" if g.warm else "Light")),"Kiln  ·  "+("Closed" if g.storm() else ("Carry ember" if g.warm else "2 bundles")),"Trial char  ·  "+str(g.coal),"Share crop"])
    for i:int in ids.size():
        plot_button(ids[i],p+Vector2(207*(i%2),132+49*floori(i/2.)),labels[i],196,ids[i]=="urn")
    var info:=303 if not g.village() else 402
    note(p+Vector2(0,info),msg,409,MINT,18)
    if not g.village():note(p+Vector2(0,413),"Watch the blue dots. Full beds can stall roots. Orange marks show a setback. Each plant needs three good seasons.",402,PALE,17)
    var y:=p+Vector2(0,506)
    plot_button("story",y,"Letter",102)
    plot_button("retry",y+Vector2(111,0),"Restart",115)
    if g.night() and g.turn%3==1 and g.watch_round<4:plot_button("watch",y+Vector2(235,0),"Night watch",168,true)
    elif g.mode==g.MAKER:plot_button("edit",y+Vector2(235,0),"Edit design",168)
    plot_button("season",y+Vector2(0,58),"End season    ·    %d actions left"%g.labour,403,g.labour==0)

func watch_view(g:Legacy,left:Vector2,p:Vector2)->void:
    txt(p,"ORCHARD FOLKLORE    /    OPTIONAL",15,BRASS,caps)
    txt(p+Vector2(0,62),g.watch_name(),33,SNOW,display)
    txt(p+Vector2(0,111),"Dreams dispersed    ·    %d / 4"%g.watch_round,20,PALE,bold)
    note(p+Vector2(0,178),g.msg,407,MINT,19)
    note(p+Vector2(0,288),"The ghost shotgun appears from chapter two or season four. These visitors are made of straw and moonlight.",395,PALE,18)
    plot_button("tool",p+Vector2(0,406),"Change kit    ·    "+g.kit(),404)
    plot_button("bell",p+Vector2(0,465),"Ring the bell",404,true)
    plot_button("leave",p+Vector2(0,524),"Back to the garden",404)
    for i:int in 3:
        var r:=Rect2(left+Vector2(39+250*i,105),Vector2(241,354))
        hits["plot_lane"+str(i)]=r
        var on:=r.has_point(pointer)
        if on:panel(r,Color("FFF7CE10"),12,BRASS)
        var aim:=r.get_center()
        if on:
            draw_arc(aim,35.,0,TAU,40,BRASS,2.,true)
            draw_circle(aim,3.,SNOW)
        centre(aim+Vector2(0,160),str(["Left","Centre","Right"][i]),19,BRASS if on else SNOW)
    caption(left+Vector2(410,619),"Select the apparition to turn it back into petals.",19,BRASS)

# Direction is observable without speeding up time. Blue beads show the
# next downslope transfer. A young tree has no shade until its first turn.
func effects(g:Legacy,left:Vector2)->void:
    var t:=theatre.tick-theatre.start
    if g.watch:
        if g.effect!="shot" or t>.65:return
        var impact:=left+Vector2(410.+(g.aim-1)*245.,302.)
        var src:=left+Vector2(605,476)
        var f:=clampf(t*6.,0.,1.)
        if f<1.:
            draw_line(src.lerp(impact,maxf(f-.22,0.)),src.lerp(impact,f),BRASS,2.,true)
            draw_circle(src.lerp(impact,f),6.,SNOW,true,-1,true)
        elif g.shot_hit:petals(impact,(t-.166)*2.)
        return
    if theatre.marks.size()!=g.N:return
    for i:int in 8:
        if not g.runs(i):continue
        var a:=left+theatre.marks[i]+Vector2(0,17)
        var b:=left+theatre.marks[i+4]-Vector2(0,64)
        draw_line(a,b,Color("86DEDFB0"),2.,true)
        draw_circle(a.lerp(b,fposmod(theatre.tick,1.)),4.,Color("A3F0ED"),true,-1,true)
        for signum:float in [-1.,1.]:draw_line(b,b+Vector2(6*signum,-7),Color("A3F0ED"),2.,true)
    var p:=left+theatre.marks[g.selected]-Vector2(0,39)
    if g.effect in ["bloom","urn","share"] and t<1.3:petals(p,t/1.3)
    if g.effect=="rain" and t<.8:
        for i:int in 60:
            var k:=fposmod(i*.339+t*1.7,1.)
            var drop:=left+Vector2(97+posmod(i*397,594),83+k*397)
            draw_line(drop,drop+Vector2(-2,12),Color("A9E5E2D9"),2.,true)
    if g.effect=="water" and t<.83:
        for i:int in 10:
            var f:=clampf(t*1.85-i*.06,0.,1.)
            var bead:=(left+Vector2(726,286)).lerp(p,f)-Vector2(0,81*sin(PI*f))
            draw_circle(bead,4.,Color("97EDFA"),true,-1,true)

func petals(p:Vector2,f:float)->void:
    for i:int in 28:
        var tone:=Color("FFD879") if i%3 else Color("F2ABA3")
        tone.a=clampf(1.-f,0.,1.)
        var a:=p+Vector2.RIGHT.rotated(2.4*i)*(20.+f*(52+9*(i%6)))+Vector2(0,-32*sin(PI*f))
        draw_line(a,a+Vector2(6,4).rotated(i+f*3.),tone,4.,true)
