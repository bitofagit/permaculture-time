extends "res://ui/compost.gd"
## The landscape is the selector. Each card is aligned with a real gate.
const Drive:=preload("res://sim/shepherd.gd")
const HillView:=preload("res://render_3d/yard_table.gd")
var drive:Drive
var drive_peek:=false

func hill_box(area:Rect2,id:String,title:String,lit:bool=false)->void:
    hits[id]=area
    var hot:=lit or area.has_point(pointer)
    panel(area,BRASS if hot else NIGHT,10,BRASS if hot else BRONZE)
    txt(area.position+Vector2(0,area.size.y*.5+6.),title,17,INK if hot else SNOW,bold,HORIZONTAL_ALIGNMENT_CENTER,area.size.x)

func plate_at(p:Vector2,s:String,colour:Color=SNOW)->void:
    var width:=bold.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+34.
    panel(Rect2(p-Vector2(width*.5,18),Vector2(width,36)),NIGHT,18,colour)
    centre(p+Vector2(0,6),s,16,colour)

func meadow_bar(p:Vector2,len_px:float,start:int,end:int)->void:
    var a:=p+Vector2.RIGHT*(len_px*start*.01)
    var b:=p+Vector2.RIGHT*(len_px*end*.01)
    draw_line(p,p+Vector2.RIGHT*len_px,Color("060f0e"),9.)
    draw_line(p,a,Color("916341"),8.)
    if end>0:draw_line(p,b,MINT if end>=Drive.Grass.SAFE else Color("ec9269"),8.)
    var cut:=p+Vector2.RIGHT*len_px*(Drive.Grass.SAFE*.01)
    draw_line(cut+Vector2.UP*7.,cut+Vector2.DOWN*7.,SNOW,2.)

func field_card(i:int,table:HillView)->void:
    var r:=drive
    var point:=table.screen(Vector2(r.FIELD_X[i],r.FENCE))
    var width:=minf(274.,size.x*.221)
    var o:=Vector2(point.x-width*.5,clampf(point.y-163.,87.,size.y*.15))
    var area:=Rect2(o,Vector2(width,111))
    var selected:=i==r.choice
    var key:="ley_"+str(i)
    hits[key]=area
    var accent:=Color(r.Grass.INK[i])
    var lit:=selected or area.has_point(pointer)
    var value:=r.week[i] if drive_peek else r.after[i]
    draw_line(Vector2(point.x,o.y+105),point,INK,4.,true)
    draw_line(Vector2(point.x,o.y+105),point,accent,2.,true)
    draw_circle(point,6.,accent)
    panel(area,Color("112925f8") if lit else Color("142922e8"),12,accent)
    if selected:
        panel(Rect2(o+Vector2(14,-2),Vector2(width-28,5)),accent,2)
    var badge:=o+Vector2(26,29)
    draw_circle(badge,13.,accent,selected,-1. if selected else 1.6,true)
    centre(badge+Vector2(0,6),str(i+1),16,INK if selected else accent)
    txt(o+Vector2(49,36),r.Grass.NAMES[i],22,SNOW,display)
    if r.badges&(1<<i):txt(o+Vector2(width-30,36),"✓",19,MINT,bold)
    var status:="Soft" if r.wet[i] else "Firm"
    txt(o+Vector2(17,64),"%d%%  →  %d%%"%[r.cover[i],value],18,accent,bold)
    txt(o+Vector2(width-72,63),status,16,PALE)
    meadow_bar(o+Vector2(18,81),width-36.,r.cover[i],value)
    var read:="After 7 days of rest" if drive_peek else ("Leaves enough cover" if r.after[i]>=r.Grass.SAFE else "Close graze  ·  slow recovery")
    txt(o+Vector2(17,103),read,14,MINT if r.after[i]>=r.Grass.SAFE else Color("ffbb8a"),ui)

func field_tip()->String:
    var r:=drive
    if r.rehearsal:return "A practice run. Leave the grass as you found it and try a different gate."
    if r.voluntary:return "Try the run without grazing. You can still do today’s visit afterwards."
    if drive_peek:return "A week’s rest lets the grass recover. Cold weather and hoof marks slow it down."
    if not r.preserved():return "“That’s a short bite. I’d leave that one a little longer.”    — Kit"
    if r.wet[r.choice]:return "“It’s soft underfoot. They’ll tread some of that feed into the mud.”    — Kit"
    if r.badges&(1<<r.choice):return "“They’ve had a turn here. Shall we give it another day?”    — Kit"
    if r.previous<0:return "“Pick a field that’ll have 35% cover left. We’ll need the grass again.”    — Kit"
    return "“A turn on all three with 35% left on each earns a little trust.”    — Kit"

func hill_view(table:HillView)->void:
    hits.clear()
    var r:=drive
    var mid:=size.x*.5
    var back:=back_label() if pad_active else "Esc"
    var ok:=accept_label() if pad_active else "Space"
    var other:=north_key() if pad_active else "P"
    var low:=cap(JOY_BUTTON_DPAD_DOWN) if pad_active else "Q"
    var title:="Six before tea"
    if r.stage==Drive.Stage.DRIVE:title=r.Grass.NAMES[r.choice]
    if r.home_gate():title="All six through"
    var o:=Vector2(24,19)
    panel(Rect2(o,Vector2(338,67)),NIGHT,12,BRONZE)
    txt(o+Vector2(17,22),"KIT’S HIGH FIELDS     /     "+r.date.to_upper(),13,BRASS,caps)
    txt(o+Vector2(16,53),title,27,SNOW,display)
    hill_box(Rect2(size.x-192,24,165,44),"leave",back+"   ·   Back")
    if r.stage==Drive.Stage.CHOOSE:
        for i:int in 3:field_card(i,table)
        var status:="Cover now  →  after grazing" if not drive_peek else "Cover now  →  in a week"
        plate_at(Vector2(mid,51),status,BRASS)
        var width:=minf(980.,size.x-50.)
        var y:=size.y-138.
        panel(Rect2(mid-width*.5,y,width,118),NIGHT,14,BRONZE)
        txt(Vector2(mid-width*.5+12,y+32),field_tip(),18,SNOW,ui,HORIZONTAL_ALIGNMENT_CENTER,width-24.)
        var label:="Practice" if r.voluntary else "Today’s flock"
        hill_box(Rect2(mid-437,y+52,208,45),"week",other+("   ·   After grazing" if drive_peek else "   ·   In a week"))
        if not r.rehearsal:hill_box(Rect2(mid-220,y+52,201,45),"mode",low+"   ·   "+label,r.voluntary)
        else:txt(Vector2(mid-195,y+81),"Practice only",18,MINT,bold)
        hill_box(Rect2(mid-9,y+52,48,45),"prev","‹")
        hill_box(Rect2(mid+47,y+52,48,45),"next","›")
        hill_box(Rect2(mid+106,y+52,331,45),"go",ok+"   ·   "+("Practise at " if r.practice_only() else "Open ")+r.Grass.NAMES[r.choice],true)
        return
    if r.home_gate():
        var p:=Vector2(mid-376,size.y-195.)
        panel(Rect2(p,Vector2(752,171)),NIGHT,15,BRASS)
        var head:="“Quiet as snow. That’ll do, Bracken.”" if r.is_quiet() else "“They’re all here. Let them settle.”"
        if not r.practice_only() and state.holding.leys.rounds>r.circuits:head="“A bell for Bracken. You’ve earned it.”" if r.circuits==0 else "“That’s another full round. Grand.”"
        centre(Vector2(mid,p.y+36),head,24,BRASS,display)
        txt(p+Vector2(10,68),r.detail,17,SNOW,ui,HORIZONTAL_ALIGNMENT_CENTER,732.)
        txt(p+Vector2(10,96),r.outcome,18,MINT,bold,HORIZONTAL_ALIGNMENT_CENTER,732.)
        hill_box(Rect2(mid-254,p.y+112,235,41),"again",other+"   ·   Another run")
        hill_box(Rect2(mid-8,p.y+112,263,41),"leave",ok+"   ·   Back to the yard",true)
        return
    var gate:=table.screen(r.entry())
    plate_at(gate-Vector2(0,59),"%d / 6    ·    %s"%[r.count,("Practice" if r.practice_only() else "Through")],MINT if r.chime>0. else BRASS)
    var dog:=table.screen(r.collie)
    var goal:=table.screen(r.approach)
    var route:=table.screen(r.goal)
    draw_arc(dog,24.,0.,TAU,44,NIGHT,4.,true)
    draw_arc(dog,24.,0.,TAU,44,SNOW if not r.down else MINT,2.,true)
    if r.aim.is_finite() and r.aim.distance_to(r.collie)>.3 and not r.help:
        draw_dashed_line(dog,table.screen(r.aim),Color("fdf0d5af"),2.,6.,true)
    var tone:=Color("ffac78") if r.burst>.21 else BRASS
    draw_arc(goal,19.+2.*sin(r.time*3.),0.,TAU,36,NIGHT,5.,true)
    draw_arc(goal,19.+2.*sin(r.time*3.),0.,TAU,36,tone,2.6,true)
    for i:int in 3:
        var v:=route+Vector2(0,8.*i+3.*sin(3.*r.time))
        var path:=PackedVector2Array([v+Vector2(-10,5),v-Vector2(0,3),v+Vector2(10,5)])
        draw_polyline(path,NIGHT,5.,true)
        draw_polyline(path,BRASS,2.5,true)
    var advice:="Bring Bracken to the gold ring" if r.narrow else "Come round behind the last ewe"
    if r.count>0:advice="Keep the tail of the flock moving"
    if r.collie.distance_to(r.approach)<.76 and not r.down:advice="Hold just there. Give them room."
    if r.down:advice="Lying low   ·   Let them settle"
    if r.burst>.1:advice="Too close   ·   Ease off"
    if r.help:advice="Kit’s whistle   ·   Following the flock"
    plate_at(Vector2(mid,51),advice,BRASS)
    var lead:="Left stick   ·   Steer Bracken" if pad_active else "WASD or drag   ·   Steer Bracken"
    plate_at(Vector2(mid-275,size.y-46.),lead)
    hill_box(Rect2(mid-98,size.y-69,190,44),"down",low+("   ·   Walk on" if r.down else "   ·   Lie down"),r.down)
    hill_box(Rect2(mid+105,size.y-69,302,44),"assist","Hold "+ok+"   ·   Kit’s whistle",r.help)
