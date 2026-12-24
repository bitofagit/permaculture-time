extends "res://ui/almanac.gd"

func glass(raised:float=-1.) -> void:
    var a:=smoothstep(0.,1.,cam.lens if raised<0. else raised)
    var o:=Vector2(size.x*.5,size.y*(a-.5))
    var r:=minf(size.x*.415,size.y*.535)
    if a<.98:
        var amount:=1.-smoothstep(.52,.98,a)
        var c:=size*.5+Vector2(0.,size.y*(.5-a)*1.29)
        var radius:=lerpf(65.,size.x*.31,a)
        draw_line(c-Vector2(radius*1.2,0),c+Vector2(radius*1.2,0),Color(BRONZE,amount),19,true)
        for side:float in [-1.,1.]:
            var glass_c:=c+Vector2(radius*side*1.03,0.)
            draw_circle(glass_c,radius,Color(.05,.25,.25,.38*amount),true,-1,true)
            draw_arc(glass_c,radius,0,TAU,80,Color(BRONZE,amount),21,true)
            draw_arc(glass_c,radius-6.,0,TAU,80,Color(BRASS,amount),4,true)
            draw_arc(glass_c,radius*.79,3.45,4.66,36,Color(SNOW,.63*amount),5,true)
    draw_arc(o,r+size.x*.51,0.,TAU,196,Color("120e0bdc"),size.x*1.02,true)
    brass_ring(o,r)
    for k:int in 4:
        var v:=Vector2.from_angle(k*PI*.5)
        draw_line(o+v*17,o+v*38,SNOW,2,true)
    draw_arc(o,12,0.,TAU,32,BRASS,2,true)

## An observation only comes from the first-person camera. These glints
## and the optional bearing are guidance, never clickable evidence.
func field_key(key:int,button_id:int)->String:
    # txt() and pencil() resolve keyboard remaps exactly once, on draw.
    return cap(button_id) if pad_active else bindings.key_name(key)

func inspection_view()->void:
    var v:=visit
    if not surveying():
        casebook()
        return
    var mid:=size*.5
    if not v.airborne and v.glass>0.:glass(v.glass)
    var place:=str(v.PLACE[v.assignment])
    var clue_count:=v.total()
    plate(Rect2(24,23,430,100))
    txt(Vector2(46,52),"INSPECTOR GARDENER    /    0%d"%(v.assignment+1),14,BRASS,caps)
    txt(Vector2(45,83),place,29,SNOW,display)
    txt(Vector2(46,108),str(v.LETTER[v.assignment]),17,PALE,ui)
    var a:=Vector2(size.x-250,23)
    plate(Rect2(a,Vector2(225,100)))
    txt(a+Vector2(22,29),v.owner_name().to_upper()+"’S PLOT",14,BRASS,caps)
    var timer:="%.1f m"%v.altitude if v.airborne else ("At leisure" if v.relaxed else "0:%02d"%ceili(v.remaining))
    if timer=="0:60":timer="1:00"
    txt(a+Vector2(21,62),timer,27,SNOW if v.relaxed or v.remaining>10. else AMBER,display)
    txt(a+Vector2(22,84),"HEIGHT" if v.airborne else "SCOUT TIME",12,BRASS,caps)
    var dial_pos:=a+Vector2(176,49)
    for i:int in 4:
        draw_arc(dial_pos,29.,i*PI*.5-1.49,i*PI*.5-.08,16,MINT if v.done(i) else GILT,4,true)
    centre(dial_pos+Vector2(0,6),"%d/4"%clue_count,17,SNOW)
    var bar:=Vector2(mid.x,size.y-64)
    if v.airborne:
        plate(Rect2(bar-Vector2(286,60),Vector2(572,95)))
        centre(bar+Vector2(0,-25),"Coming in to land" if v.altitude>1. else "Feet down…",27,SNOW,display)
        centre(bar+Vector2(0,7),("Left stick to steer   ·   Right stick to look" if pad_active else "WASD to steer   ·   Mouse to look")+("   ·   No timer" if v.relaxed else "   ·   60 s on foot"),17,BRASS)
        return
    if v.worn and v.glass>.93:clue_lights(mid)
    if v.hint>=0:bearing(mid,v.hint)
    var scan_key:=field_key(KEY_E,JOY_BUTTON_A)
    var book_key:=field_key(KEY_Q,JOY_BUTTON_BACK)
    var report_key:=field_key(KEY_R,JOY_BUTTON_Y)
    var optic_key:=field_key(KEY_G,JOY_BUTTON_X)
    var target:=""
    var purpose:=""
    if v.contact:
        target=v.owner_name()
        purpose=scan_key+"   Give your report"
    elif v.focus>=0:
        var i:=v.focus
        var req:=v.required(i)
        target=v.name_of(i)
        if v.done(i):purpose="In your casebook   ·   "+book_key+"  Read"
        elif v.optic!=1 and v.optic!=req:purpose="Switch to "+str(v.OPTICS[req])+" or Survey"
        else:
            purpose="Hold "+scan_key+(" to scan" if pad_active else " or left click to scan")
            if v.progress>0.:
                draw_arc(mid,29.,-PI*.5,TAU*v.progress/v.EXPOSURE-PI*.5,56,MINT,6,true)
                purpose="Studying…"
    elif v.distant>=0:
        var distance:=v.eye.position.distance_to(v.sites[v.distant])
        target=v.name_of(v.distant)+"   ·   %.1f m"%distance
        purpose="Walk closer or zoom in" if distance<8.8 else "Walk closer to inspect"
    if target!="":
        var label_pos:=mid+Vector2(0,101)
        panel(Rect2(label_pos-Vector2(169,42),Vector2(338,76)),NIGHT,14,BRASS)
        centre(label_pos+Vector2(0,-12),target,22,SNOW,display)
        centre(label_pos+Vector2(0,15),purpose,17,MINT)
    if v.flash>0. and not v.contact:
        var entry:=Vector2(mid.x-261,145)
        plate(Rect2(entry,Vector2(522,103)))
        txt(entry+Vector2(19,28),"+1    /    "+v.name_of(v.last).to_upper()+"    ·    FILED",15,BRASS,caps)
        note(entry+Vector2(19,56),v.clue(v.last),482,SNOW,18)
    plate(Rect2(bar-Vector2(417,47),Vector2(834,86)))
    var lens_name:=str(v.OPTICS[v.optic])+"   ·   %.1f×"%v.magnify if v.worn else "Goggles off"
    txt(bar+Vector2(-393,-11),lens_name,23,SNOW,display)
    var action_hint:="Walk towards a glint, then aim at it."
    if clue_count==4:action_hint="All four clues filed. Find "+v.owner_name()+" or report here."
    elif v.strong():action_hint="Enough evidence. Compare the other beds or report."
    elif v.focus>=0:action_hint="Hold the reticle steady to record a clue."
    if not v.worn:action_hint=optic_key+"  Put your goggles back on to study clues."
    txt(bar+Vector2(-138,-12),action_hint,18,PALE,bold)
    var lens_key:=field_key(KEY_X,JOY_BUTTON_RIGHT_SHOULDER)
    var help:=(cap(JOY_BUTTON_LEFT_SHOULDER)+" / "+lens_key+"  Lens     Triggers  Zoom" if pad_active else lens_key+"  Lens      Scroll  Zoom")
    help+="      "+optic_key+"  Goggles      "+book_key+"  Casebook      "+report_key+"  Report"
    txt(bar+Vector2(-393,18),help,17,BRASS,bold)

func clue_lights(mid:Vector2)->void:
    var v:=visit
    for i:int in 4:
        if not v.cues[i] or v.done(i) or v.focus==i or v.distant==i:continue
        var world:=v.global_position+v.sites[i]
        if v.eye.is_position_behind(world):continue
        var p:=v.eye.unproject_position(world)
        if p.distance_to(mid)>minf(size.x*.415,size.y*.535)-56.:continue
        var r:=9.+sin(v.elapsed*3.+i)*2.
        if v.hint==i:r*=1.45
        draw_circle(p,r+4.,Color("3429166f"),true,-1,true)
        for j:int in 4:
            var d:=Vector2.from_angle(j*PI*.5)
            draw_colored_polygon(PackedVector2Array([p+d.orthogonal()*2.5,p+d*r,p-d.orthogonal()*2.5]),AMBER)
        draw_circle(p,2.6,SNOW,true,-1,true)

func bearing(mid:Vector2,i:int)->void:
    var v:=visit
    var s:=v.sites[i]
    var dir:=(Vector2(s.x,s.z)-v.feet).rotated(v.yaw)
    var p:=Vector2(mid.x-123,71)
    panel(Rect2(p-Vector2(27,24),Vector2(302,48)),NIGHT,14,GILT)
    var d:=dir.normalized()
    var side:=d.orthogonal()*7.
    draw_colored_polygon(PackedVector2Array([p+d*13.,p-d*10.+side,p-d*6.,p-d*10.-side]),BRASS)
    txt(p+Vector2(24,6),v.name_of(i)+"   ·   %.1f m"%dir.length(),18,SNOW,bold)

func casebook()->void:
    if not grain:bind_book()
    var v:=visit
    var o:=size*.5-Vector2(590,354)
    draw_rect(Rect2(Vector2.ZERO,size),Color("071611a3"))
    draw_texture_rect(preload("res://art/fieldbook.svg"),Rect2(o,Vector2(1180,720)),false)
    paper(o)
    draw_texture_rect(grain,Rect2(o+Vector2(29,31),Vector2(1120,639)),false)
    var a:=o+Vector2(80,0)
    var b:=o+Vector2(635,0)
    txt(a+Vector2(0,76),"CASE   0%d     /     %d OF 4 CLUES"%[v.assignment+1,v.total()],15,FOX,caps)
    txt(a+Vector2(0,124),str(v.PLACE[v.assignment]),38,PEN,display)
    sketches.study(self,"sprig",a+Vector2(340,55),.86,-.064)
    for i:int in 4:
        var p:=a+Vector2(0,181+118*i)
        var known:=v.done(i)
        txt(p,"%02d   "%(i+1)+v.name_of(i),20,FERN if known else FOX,bold)
        if known:
            pencil(p+Vector2(0,32),v.clue(i),463)
        elif v.screen==v.NOTES:
            var req:=v.required(i)
            txt(p+Vector2(0,36),str(v.OPTICS[req])+" lens or Survey",17,PEN,ui)
            choice("case_pin"+str(i),p+Vector2(292,4),"Unmark" if v.hint==i else "Guide me",161)
        else:txt(p+Vector2(0,36),"Still to inspect",18,FOX)
    txt(b+Vector2(0,76),v.owner_name().to_upper()+"    /    FIELD VISIT",15,FOX,caps)
    var heading:=""
    match v.screen:
        v.NOTES,v.TIME:
            heading="Scouting paused" if v.screen==v.NOTES else "The minute’s up"
            pencil(b+Vector2(0,183),str(v.LETTER[v.assignment]),444)
            var hint:="Follow the glints. Get close and aim at a clue. Hold "+field_key(KEY_E,JOY_BUTTON_A)+" until the ring fills. Survey works on every clue."
            if v.screen==v.TIME:hint="Give your report with the clues you found, or take as long as you like to finish looking."
            elif v.strong():hint="You have enough evidence to make a case. Compare the other beds if you want a second opinion."
            note(b+Vector2(0,278),hint,432,PEN,20)
            if v.screen==v.NOTES:
                choice("case_resume",b+Vector2(0,385),"Resume descent" if v.airborne else "Back to the garden",431,true)
            if not v.airborne:choice("case_report",b+Vector2(0,443),"Report to "+v.owner_name(),431,v.screen==v.TIME)
            if not v.relaxed:choice("case_casual",b+Vector2(0,501),"Explore without a timer",431)
            choice("case_leave",b+Vector2(0,581),"Leave the visit",431)
        v.CAUSE,v.PLAN:
            var why:=v.screen==v.CAUSE
            heading="What’s going on?" if why else "What would help?"
            pencil(b+Vector2(0,190),str(v.LETTER[v.assignment]) if why else "You suspect… "+str(v.REASONS[v.diagnosis]).to_lower()+".",449)
            for j:int in 3:
                choice(("case_reason" if why else "case_fix")+str(j),b+Vector2(0,279+70*j),str(v.REASONS[j] if why else v.FIXES[j]),443)
            choice("case_back",b+Vector2(0,581),"Review notes" if why else "Reconsider the cause",443)
        v.VERDICT:
            heading="Case solved" if v.solved() else ("Try another angle" if v.strong() else "A little more evidence")
            var reply:=str(v.REPLIES[v.assignment])
            if not v.strong():
                reply="“What did you see at the "+("gateway" if not v.assignment else "rosemary edge")+" and on the sick beans? Show me both.”"
            elif not v.solved():
                reply="“Do the clues fit your diagnosis?”" if v.diagnosis!=v.assignment else "“That sounds right. Can we try a gentler fix?”"
            pencil(b+Vector2(0,181),reply,446)
            if v.strong():note(b+Vector2(0,315),str(v.EXPLANATIONS[v.assignment]),441,PEN,19)
            if not v.solved():
                choice("case_casual",b+Vector2(0,431),"Go back and investigate",438,true)
            else:choice("case_again",b+Vector2(0,431),"Fly in again",438)
            choice("case_start",b+Vector2(0,493),"Fly to the next case",438,v.solved())
            choice("case_leave",b+Vector2(0,581),"Other modes",438)
    txt(b+Vector2(0,124),heading,35,FERN,display)
