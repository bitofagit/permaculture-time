class_name FieldHUD
extends "res://ui/ink.gd"
const V:=preload("res://sim/valley.gd")
const Field:=preload("res://sim/rain_field.gd")
const Walk:=preload("res://sim/walk.gd")
const Camera:=preload("res://render_3d/field_camera.gd")
var state:Walk
var cam:Camera
var menu:=false
var clean:=false
var muted:=false
var high:=true
var tip:=""
var tip_left:=0.

func clicked(p:Vector2) -> Key:
    for key:Key in hits:
        if hits[key].has_point(p):return key
    return KEY_NONE

func toast(s:String) -> void:
    tip=s
    tip_left=4.3

func _draw() -> void:
    hits.clear()
    if not state or (clean and not menu):return
    if cam.view>.0:glass()
    if menu:
        guide()
        return
    badge()
    weather()
    if cam.goggles:
        scope()
        plot_flags()
    if state.phase==Walk.Phase.RESULT:result()
    elif state.phase==Walk.Phase.RAIN:storm()
    else:scout()
    var x:=size.x-468
    var y:=size.y-54
    panel(Rect2(x-19,y-39,453,63),NIGHT,32)
    goggles(Vector2(x+22,y-8))
    x+=68
    x+=legend(Vector2(x,y),KEY_G,"G","Land" if cam.goggles else "Goggles",true)
    x+=legend(Vector2(x,y),KEY_V,"V","View")
    legend(Vector2(x,y),KEY_ESCAPE,"Esc","Guide")
    if tip_left>0.:
        var width:=ui.get_string_size(tip,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+50
        panel(Rect2((size.x-width)*.5,40,width,54),NIGHT,28)
        txt(Vector2(0,74),tip,20,SNOW,ui,HORIZONTAL_ALIGNMENT_CENTER,size.x)
    elif state.phase==Walk.Phase.SCOUT and not cam.goggles:
        var msg:="W A S D   Walk      •      Drag to look"
        panel(Rect2(size.x-370,y-98,336,46),NIGHT,24)
        txt(Vector2(size.x-370,y-68),msg,18,PALE,ui,HORIZONTAL_ALIGNMENT_CENTER,336)

func badge() -> void:
    var p:=Vector2(75,74)
    panel(Rect2(36,35,322,79),NIGHT,40)
    roundel(p,35)
    drop(p+Vector2(0,4),15,MINT)
    txt(Vector2(131,74),"Mossbeck",34,SNOW,display)
    txt(Vector2(132,98),"YORKSHIRE UPLAND",14,BRASS,caps)

func weather() -> void:
    var p:=Vector2(size.x-74,74)
    var active:=state.phase==Walk.Phase.RAIN
    var wet:=state.rain()>.01
    var label:="Fair weather"
    if active:label="Shower" if wet else "Draining"
    if state.phase==Walk.Phase.RESULT:label="After rain"
    panel(Rect2(p.x-205,35,244,79),NIGHT,40)
    roundel(p,35)
    mood(p,wet)
    txt(Vector2(p.x-180,70),label,20,SNOW,bold)
    var amount:=float(state.water.input_ml)/V.COUNT/1000.
    txt(Vector2(p.x-180,95),("%.1f mm rain"%amount) if state.water.tick else "Dry ground",17,PALE)

func scout() -> void:
    var y:=size.y-180
    panel(Rect2(34,y,532,150),NIGHT,23)
    txt(Vector2(60,y+45),"Where will rain collect?" if state.samples[2]<0 else "Read the hillside",32,SNOW,display)
    txt(Vector2(60,y+78),state.next_challenge(),19,PALE)
    legend(Vector2(60,y+122),KEY_E,"E","Plant flag & call rain",true)
    if state.attempts>0:stamps(Vector2(318,y+114))

func storm() -> void:
    var y:=size.y-193
    var f:=state.water
    panel(Rect2(34,y,538,163),NIGHT,23)
    txt(Vector2(60,y+44),"Time paused" if state.paused else "Follow the rain",31,SNOW,display)
    txt(Vector2(447,y+42),"%d s   ·   %d×"%[ceili((Field.END-f.tick)*Field.DT),state.speed],20,BRASS,bold)
    var at:=state.flag
    var depth:=f.surface[at]*.001
    txt(Vector2(60,y+78),"At your flag   %.1f mm deep     ·     Peak   %.1f mm"%[depth,state.marked_mm()],19,MINT)
    panel(Rect2(60,y+96,480,5),Color("395658"),2)
    draw_rect(Rect2(60,y+96,480.*f.tick/Field.END,5),MINT)
    var x:=60.
    x+=legend(Vector2(x,y+137),KEY_SPACE,"Space","Resume" if state.paused else "Pause")
    x+=legend(Vector2(x,y+137),KEY_F,"F","Speed")
    legend(Vector2(x,y+137),KEY_R,"R","Replay")

func result() -> void:
    var y:=size.y-334
    panel(Rect2(34,y,594,304),NIGHT,24)
    txt(Vector2(60,y+43),state.verdict(),32,SNOW,display)
    stamps(Vector2(385,y+33))
    txt(Vector2(60,y+78),"At your flag    %.1f mm peak    ·    %.1f mm into soil"%[state.marked_mm(),state.water.absorbed[state.flag]*.001],20,MINT,bold)
    draw_multiline_string(ui,Vector2(60,y+109),state.reason(),HORIZONTAL_ALIGNMENT_LEFT,531,19,2,PALE)
    txt(Vector2(60,y+174),"ACROSS THE WHOLE HILLSIDE",14,BRASS,caps)
    var f:=state.water
    var x:=60.
    var labels:=["In soil","On land","Ran off"]
    var colours: Array[Color]=[BRASS,MINT,SNOW]
    var totals: Array[int]=[f.stored_ml,f.standing(),f.exported_ml]
    for j:int in 3:
        var share:=float(totals[j])/f.input_ml
        var w:=share*536.
        draw_rect(Rect2(x,y+187,w-2,8),colours[j])
        txt(Vector2(60+j*183,y+226),"%s  %.1f%%"%[labels[j],share*100.],18,colours[j],bold)
        x+=w
    x=60.
    x+=legend(Vector2(x,y+273),KEY_E,"E","Try a new spot",true)
    x+=legend(Vector2(x,y+273),KEY_R,"R","Replay")
    legend(Vector2(x,y+273),KEY_J,"J","Field notes")

func glass() -> void:
    var a:=cam.view
    var w:=size.x
    var h:=size.y
    for x:float in [0.,w]:
        for y:float in [0.,h]:
            var inset:=Vector2(1 if x==0 else -1,1 if y==0 else -1)
            var origin:=Vector2(x,y)
            var pts:=PackedVector2Array([origin])
            for j:int in 25:
                var q:=Vector2.ONE-Vector2.from_angle(j*PI/48.)
                pts.append(origin+inset*q*245.*a)
            pts.append(origin)
            draw_colored_polygon(pts,Color(INK,.89*a))
            draw_polyline(pts,Color(BRONZE,a),10.,true)
            draw_polyline(pts,Color(BRASS,a),2.,true)
    draw_rect(Rect2(5,5,w-10,h-10),Color(BRONZE,a),false,10)
    draw_rect(Rect2(10,10,w-20,h-20),Color(BRASS,a),false,2)
    for i:int in range(-10,11):
        var p:=Vector2(w*.5+i*26.,11)
        draw_line(p,p+Vector2(0,18 if i%5==0 else 9),Color(BRASS,a),2,true)

func scope() -> void:
    var at:=V.cell(cam.aim)
    var x:=size.x-353
    var y:=145.
    var f:=state.water
    panel(Rect2(x,y,319,217),NIGHT,22)
    txt(Vector2(x+22,y+36),"SURVEY LENS",15,BRASS,caps)
    txt(Vector2(x+22,y+73),"Height    %.1f m"%(f.grade[at]*.000001),25,SNOW,display)
    txt(Vector2(x+22,y+105),"Water    %.1f mm"%(f.surface[at]*.001),19,MINT,bold)
    txt(Vector2(x+22,y+135),"Gold lines   ·   1 m contours",18,BRASS)
    txt(Vector2(x+22,y+163),"Blue arrows   ·   Downslope",18,MINT)
    txt(Vector2(x+22,y+195),"WASD   Pan      Scroll   Zoom",17,PALE)

func guide() -> void:
    draw_rect(Rect2(Vector2.ZERO,size),Color("061c22a8"))
    var p:=size*.5-Vector2(475,334)
    panel(Rect2(p,Vector2(950,668)),Color("102d2bfc"),29,BRONZE)
    txt(p+Vector2(43,54),"P4S    /    FIELD NOTES     01",16,BRASS,caps)
    txt(p+Vector2(42,114),"Follow the rain",51,SNOW,display)
    txt(p+Vector2(43,158),"Find a spot where water pools at least 100 mm deep. Try it by eye first.",23,PALE)
    var keys:=["W A S D   /   Shift","Drag   /   Arrows","E   /   N","G   /   Wheel","V   /   H","Space   /   F","R   /   Home"]
    var desc:=["Walk or pan   /   Run","Look around","Flag a spot   /   Dry reset","Goggles   /   Zoom","Change view   /   Hide UI","Pause rain   /   1×  4×  16×","Replay   /   Return to gate"]
    for i:int in keys.size():
        var at:=p+Vector2(43,218+i*43)
        txt(at,str(keys[i]),19,BRASS,bold)
        txt(at+Vector2(183,0),str(desc[i]),18)
    draw_line(p+Vector2(470,193),p+Vector2(470,516),Color("44605a"),1)
    var sx:=p+Vector2(504,218)
    txt(sx,"Reading the slope",28,SNOW,display)
    var note:="Walk past the apple tree. Each flag earns a field stamp. Can you find all three ways rain travels?"
    if state.attempts>0:
        note=state.next_challenge()+" Walk the slope and try again after each shower."
    draw_multiline_string(ui,sx+Vector2(0,39),note,HORIZONTAL_ALIGNMENT_LEFT,395,20,4,PALE)
    var body:="Close contours mean steeper ground. The same rain falls each time. A flag measures water without changing its path."
    draw_multiline_string(ui,sx+Vector2(0,137),body,HORIZONTAL_ALIGNMENT_LEFT,391,18,4,PALE)
    stamps(sx+Vector2(0,245))
    txt(sx+Vector2(0,301),"Attempts   %d      Best peak   %.1f mm"%[state.attempts,state.best_mm],19,MINT,bold)
    draw_line(p+Vector2(43,546),p+Vector2(906,546),Color("44605a"),1)
    var x:=p.x+44.
    var y:=p.y+610.
    x+=legend(Vector2(x,y),KEY_ESCAPE,"Esc","Resume",true)
    x+=legend(Vector2(x,y),KEY_M,"M","Unmute" if muted else "Mute")
    x+=legend(Vector2(x,y),KEY_L,"L","Lighter graphics" if high else "Full graphics")
    x+=legend(Vector2(x,y),KEY_F11,"F11","Full screen")
    legend(Vector2(x,y),KEY_Q,"Q","Quit")

func stamps(at:Vector2) -> void:
    for i:int in 3:
        var taken:=state.samples[i]>=0
        var p:=at+Vector2(74*i,0)
        panel(Rect2(p-Vector2(0,14),Vector2(68,28)),BRASS if taken else Color("2a4544"),14)
        centre(p+Vector2(34,6),state.sample_names[i],16,INK if taken else PALE,bold)

func plot_flags() -> void:
    if cam.view<.92:return
    for j:int in 4:
        var id:=state.flag if j==3 else state.samples[j]
        if id<0 or (id==state.flag and j<3):continue
        var p:=V.position_of(id)
        var pos:=V.point(p,state.volume_at(p)+.18)
        if cam.is_position_behind(pos):continue
        var xy:=cam.unproject_position(pos)
        if xy.x<100 or xy.y<152 or xy.x>size.x-110 or xy.y>size.y-145:continue
        if xy.x>size.x-381 and xy.y<399:continue
        if xy.x<680 and xy.y>size.y-353:continue
        var tone:=BRASS if j==3 else MINT
        var label:="Your flag" if j==3 else state.sample_names[j]
        var width:=106. if j==3 else 70.
        draw_line(xy,xy-Vector2(0,37),INK,4,true)
        draw_line(xy,xy-Vector2(0,37),tone,2,true)
        panel(Rect2(xy-Vector2(width*.5,63),Vector2(width,32)),INK,16,tone)
        centre(xy-Vector2(0,41),label,17,tone)
