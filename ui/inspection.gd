extends "res://ui/field_links.gd"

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
        if v.talking():tutor_view()
        else:
            casebook()
            mute_button()
        return
    var mid:=size*.5
    if not v.airborne and v.glass>0.:glass(v.glass)
    var place:=v.lesson.place
    var clue_count:=v.total()
    plate(Rect2(24,23,430,100))
    var badge:="INSPECTOR GARDENER    /    %02d"%(v.assignment+1)
    if v.independent:badge="INDEPENDENT    /    CASE %02d"%(v.assignment+1)
    if v.trial:badge="RETURN    /    "+v.trial.after.to_upper()
    txt(Vector2(46,52),badge,14,BRASS,caps)
    txt(Vector2(45,83),place,29,SNOW,display)
    txt(Vector2(46,108),"“"+v.lesson.question+"”",17,PALE,ui)
    var a:=Vector2(size.x-250,23)
    plate(Rect2(a,Vector2(225,100)))
    txt(a+Vector2(22,29),v.owner_name().to_upper()+"’S PLOT",14,BRASS,caps)
    var timer:="%.1f m"%v.altitude if v.airborne else ("At leisure" if v.relaxed else "0:%02d"%ceili(v.remaining))
    if timer=="0:60":timer="1:00"
    txt(a+Vector2(21,62),timer,27,SNOW if v.relaxed or v.remaining>10. else AMBER,display)
    txt(a+Vector2(22,84),"HEIGHT" if v.airborne else "SCOUT TIME",12,BRASS,caps)
    var dial_pos:=a+Vector2(176,49)
    var goal:=v.target_count()
    for i:int in goal:
        var site:=v.lesson.pair[i] if v.trial else i
        draw_arc(dial_pos,29.,i*TAU/goal-1.49,(i+1)*TAU/goal-1.65,26,MINT if v.done(site) else GILT,4,true)
    centre(dial_pos+Vector2(0,6),"%d/%d"%[clue_count,goal],17,SNOW)
    var bar:=Vector2(mid.x,size.y-64)
    if v.airborne:
        plate(Rect2(bar-Vector2(286,60),Vector2(572,95)))
        centre(bar+Vector2(0,-25),"Coming in to land" if v.altitude>1. else "Feet down…",27,SNOW,display)
        centre(bar+Vector2(0,7),("Left stick to steer   ·   Right stick to look" if pad_active else "WASD to steer   ·   Mouse to look")+("   ·   No timer" if v.relaxed else "   ·   60 s on foot"),17,BRASS)
        return
    if v.worn and v.glass>.93:
        clue_lights(mid)
        if v.optic!=1:field_instrument()
    if v.hint>=0 and not (v.hint==v.TUTOR and v.contact):bearing(mid,v.hint)
    var scan_key:=field_key(KEY_E,JOY_BUTTON_A)
    var book_key:=field_key(KEY_Q,JOY_BUTTON_BACK)
    var report_key:=field_key(KEY_R,JOY_BUTTON_Y)
    var optic_key:=field_key(KEY_G,JOY_BUTTON_X)
    var target:=""
    var purpose:=""
    if v.contact:
        target="Professor Lint"
        purpose=scan_key+"   Talk to the owl"
    elif v.focus>=0:
        var i:=v.focus
        var req:=v.required(i)
        target=v.name_of(i)
        if v.time_over:purpose=book_key+"   Take more time"
        elif v.done(i):purpose="In your casebook   ·   "+book_key+"  Read"
        elif v.optic!=1 and v.optic!=req:purpose="Switch to "+v.optic_title(req)+" or Survey"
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
    if v.trial and v.total()==0 and v.elapsed<v.FLIGHT+8. and v.focus<0 and not v.contact:
        var message:=Vector2(mid.x-272,139)
        plate(Rect2(message,Vector2(544,101)))
        txt(message+Vector2(19,28),"A NOTE FROM "+v.owner_name().to_upper(),14,BRASS,caps)
        note(message+Vector2(19,56),v.trial.change,504,SNOW,19)
    var reread:=v.focus>=0 and v.optic==v.required(v.focus) and v.done(v.focus)
    if (v.flash>0. or reread) and not v.contact:
        var n:=v.last if v.flash>0. else v.focus
        var entry:=Vector2(mid.x-261,145)
        plate(Rect2(entry,Vector2(522,103)))
        var mark:="+1    /    " if v.flash>0. else "NOTES    /    "
        txt(entry+Vector2(19,28),mark+v.name_of(n).to_upper()+"    ·    FILED",15,BRASS,caps)
        note(entry+Vector2(19,56),v.clue(n),482,SNOW,18)
    plate(Rect2(bar-Vector2(417,47),Vector2(834,86)))
    var lens_name:=v.optic_title(v.optic)+"   ·   %.1f×"%v.magnify if v.worn else "Goggles off"
    txt(bar+Vector2(-393,-11),lens_name,20 if lens_name.length()>22 else 23,SNOW,display)
    var action_hint:="Walk towards a glint, then aim at it."
    if v.time_over:action_hint="Find the owl or open your casebook for more time."
    elif v.trial:action_hint="Take both readings to Lint." if v.strong() else "Inspect both flags. Compare your notes in the casebook."
    elif v.independent and clue_count>=2:action_hint="Show Lint two clues or keep looking for a stronger pair."
    elif clue_count==4:action_hint="All four clues filed. Talk to Professor Lint."
    elif v.strong():action_hint="Enough evidence. Visit the owl or keep looking."
    elif v.optic!=1 and v.focus<0:action_hint="Follow a coloured glint or use Survey for every clue."
    elif v.focus>=0:
        if v.done(v.focus):action_hint="Filed. Follow another glint or read the casebook."
        else:action_hint="Hold the reticle steady to record a clue."
    if not v.worn:action_hint=optic_key+"  Put your goggles back on to study clues."
    txt(bar+Vector2(-138,-12),action_hint,18,PALE,bold)
    var lens_key:=field_key(KEY_X,JOY_BUTTON_RIGHT_SHOULDER)
    var help:=(cap(JOY_BUTTON_LEFT_SHOULDER)+" / "+lens_key+"  Lens     Triggers  Zoom" if pad_active else lens_key+"  Lens      Scroll  Zoom")
    help+="      "+optic_key+"  Goggles      "+book_key+"  Casebook      "+report_key+"  Find owl      "+field_key(KEY_B,JOY_BUTTON_DPAD_DOWN)+"  Map"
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
        if v.optic!=1 and v.optic!=v.required(i):
            draw_arc(p,5.5,0.,TAU,16,Color("FCF6DF91"),1.5,true)
            continue
        var tone:=glass_tint()
        draw_circle(p,r+4.,Color("3429166f"),true,-1,true)
        if v.optic!=1:draw_arc(p,r+4.,0.,TAU,30,tone,1.8,true)
        for j:int in 4:
            var d:=Vector2.from_angle(j*PI*.5)
            draw_colored_polygon(PackedVector2Array([p+d.orthogonal()*2.5,p+d*r,p-d.orthogonal()*2.5]),tone)
        draw_circle(p,2.6,SNOW,true,-1,true)

func bearing(mid:Vector2,i:int)->void:
    var v:=visit
    var s:=v.owl_point if i==v.TUTOR else v.sites[i]
    var dir:=(Vector2(s.x,s.z)-v.feet).rotated(v.yaw)
    var p:=Vector2(mid.x-123,71)
    panel(Rect2(p-Vector2(27,24),Vector2(302,48)),NIGHT,14,GILT)
    var d:=dir.normalized()
    var side:=d.orthogonal()*7.
    draw_colored_polygon(PackedVector2Array([p+d*13.,p-d*10.+side,p-d*6.,p-d*10.-side]),BRASS)
    txt(p+Vector2(24,6),("Professor Lint" if i==v.TUTOR else v.name_of(i))+"   ·   %.1f m"%dir.length(),18,SNOW,bold)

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
    if v.screen==v.CHART:
        field_map(a,b)
        return
    if v.trial:
        trial_book(a,b)
        return
    txt(a+Vector2(0,76),"CASE   %02d     /     %d OF 4 CLUES"%[v.assignment+1,v.total()],15,FOX,caps)
    txt(a+Vector2(0,124),v.lesson.place,38,PEN,display)
    sketches.study(self,"sprig",a+Vector2(340,55),.86,-.064)
    for i:int in 4:
        var p:=a+Vector2(0,181+118*i)
        var known:=v.done(i)
        txt(p,"%02d   "%(i+1)+v.name_of(i),20,FERN if known else FOX,bold)
        if known:
            pencil(p+Vector2(0,32),v.clue(i),463)
        elif v.screen==v.NOTES and not v.time_over:
            var req:=v.required(i)
            txt(p+Vector2(0,36),v.optic_title(req)+" lens or Survey",17,PEN,ui)
            choice("case_pin"+str(i),p+Vector2(292,4),"Unmark" if v.hint==i else "Guide me",161)
        else:txt(p+Vector2(0,36),"Still to inspect",18,FOX)
    txt(b+Vector2(0,76),v.owner_name().to_upper()+"    /    FIELD VISIT",15,FOX,caps)
    var heading:="The minute’s up" if v.time_over else "Scouting paused"
    txt(b+Vector2(0,124),heading,35,FERN,display)
    pencil(b+Vector2(0,183),"“"+v.lesson.question+"”",447)
    var msg:="Hold "+field_key(KEY_E,JOY_BUTTON_A)+" on a glint to scan. Survey reads every clue. Take your findings to Professor Lint."
    if v.time_over:msg="The walk to Lint is untimed. To look for more clues, switch to free exploration. All your notes stay with you."
    elif v.independent:msg="You choose two observations to show Lint. Look for a useful comparison, or a trail linking cause and effect."
    elif v.strong():msg="Take your evidence to the owl. He’ll ask what happened and what you would change first."
    note(b+Vector2(0,274),msg,434,PEN,20)
    if v.screen==v.NOTES:
        choice("case_resume",b+Vector2(0,373),"Resume descent" if v.airborne else "Back to garden",431 if v.airborne else 211,true)
        if not v.airborne:choice("case_map",b+Vector2(221,373),"Sketch map",210)
    if not v.airborne:choice("case_report",b+Vector2(0,431),"Talk to Lint" if v.contact else "Guide me to Professor Lint",431,v.screen==v.TIME)
    if not v.relaxed:choice("case_casual",b+Vector2(0,489),"Explore without a timer",431)
    choice("case_atlas",b+Vector2(0,571),"Leave for lessons",212)
    choice("case_leave",b+Vector2(222,571),"Other modes",209)

## Lint stays in the 3D garden, framed beside the conversation. Make one
## decision at a time, with the relevant observations visible for reference.
func tutor_view()->void:
    var v:=visit
    var card:=v.lesson
    var o:=Vector2(size.x*.735-317.,size.y*.5-331.)
    var left:=Vector2(size.x*.27,size.y-126)
    plate(Rect2(left-Vector2(186,40),Vector2(372,82)))
    centre(left+Vector2(0,-5),"Professor Lint",28,SNOW,display)
    var tutor_label:="FIELD TUTOR    /    LESSON %02d"%(v.assignment+1)
    if v.independent:tutor_label="INDEPENDENT    /    CASE %02d"%(v.assignment+1)
    if v.trial:tutor_label="RETURN    /    "+v.trial.after.to_upper()
    centre(left+Vector2(0,22),tutor_label,14,BRASS,caps)
    plate(Rect2(o,Vector2(634,660)),18)
    var a:=o+Vector2(38,0)
    txt(a+Vector2(0,48),card.REGIONS[card.region].to_upper()+"    /    "+card.place.to_upper(),14,BRASS,caps)
    var title:="A lead to follow"
    match v.screen:
        v.EVIDENCE:
            title="Show me two clues"
            evidence_choices(a)
        v.QUERY:
            title="What’s missing?"
            var n:=v.challenge
            txt(a+Vector2(0,184),v.name_of(n).to_upper(),14,MINT,caps)
            note(a+Vector2(0,224),v.clue(n),542,PALE,20)
            note(a+Vector2(0,335),"“"+card.question_for(n)+"”",542,SNOW,23)
            choice("case_revise",a+Vector2(0,485),"Swap this observation",552,true)
            choice("case_casual" if v.time_over else "case_resume",a+Vector2(0,555),"Take more time" if v.time_over else "Back to the garden",552)
        v.COACH:
            var prompt_text:=card.query if not v.independent else "I’ll need two observations to follow your thinking. Where else could you look?"
            note(a+Vector2(0,169),"“"+prompt_text+"”",550,SNOW,24)
            txt(a+Vector2(0,307),"TRY ANOTHER LOOK",15,MINT,caps)
            var target:=v.missing()
            note(a+Vector2(0,354),v.name_of(target)+"   ·   "+v.optic_title(v.required(target))+" lens or Survey",541,SNOW,22)
            note(a+Vector2(0,409),"Bring me two observations that fit together. I’ll wait here.",534,PALE,20)
            choice("case_lead",a+Vector2(0,484),"Guide me there"+("   ·   Untimed" if v.time_over else ""),552,true)
            choice("case_resume",a+Vector2(0,553),"I’ll find my own way",552)
        v.CAUSE,v.PLAN:
            var why:=v.screen==v.CAUSE
            title="What do you suspect?" if why else "What would you try first?"
            if v.trial:title="What can we conclude?"
            note(a+Vector2(0,158),"“"+card.query+"”" if why else "You suspect…  "+card.causes[v.diagnosis]+".",555,SNOW,21)
            for i:int in 2:
                var n:=card.pair[i]
                var y:=244+i*78
                txt(a+Vector2(0,y),v.name_of(n).to_upper(),14,MINT,caps)
                note(a+Vector2(0,y+25),v.clue(n),552,PALE,17)
            for j:int in 3:
                var answer:=card.causes[j] if why else card.choices[j]
                button(("case_reason" if why else "case_fix")+str(j),Rect2(a+Vector2(0,392+55*j),Vector2(554,46)),answer,false,false,17)
            var go_back:="Choose other clues" if v.independent else "Keep looking"
            choice("case_back",a+Vector2(0,587),go_back if why else "Reconsider the cause",554)
        v.VERDICT:
            var solved:=v.solved()
            title="A sound diagnosis" if solved else "Let’s think it through"
            if v.trial:title="A careful reading" if solved else "Have another look"
            var verdict:=card.lesson
            var follow:=card.test
            if not solved:
                if v.diagnosis!=card.diagnosis:
                    verdict="“"+card.query+"”"
                    follow="Does ‘"+card.causes[v.diagnosis]+"’ explain both observations? Try comparing them again."
                    if v.trial:follow="Do the two readings really show that? Separate what we saw from what we would need to measure next."
                else:
                    verdict="“I agree about the cause. "+card.lesson+"”"
                    follow="Would ‘"+card.choices[v.remedy]+"’ address that cause? Think of a small change you could check."
            note(a+Vector2(0,162),verdict,548,SNOW,22)
            var subheading:="A FOLLOW-UP TO TRY" if solved else "ONE MORE QUESTION"
            if v.trial and solved:subheading="WHAT TO WATCH NEXT"
            txt(a+Vector2(0,288),subheading,14,MINT,caps)
            note(a+Vector2(0,333),follow,550,PALE,20)
            if solved:
                var grade:="%d / 12 lessons complete    ·    %d / 4 clues"%[course.grades.size(),v.total()]
                if course.grades.size()==12:grade="Field course complete    ·    12 / 12"
                if v.independent:grade="Independent seal earned    ·    %d / 12"%course.independent.size()
                if v.trial:grade="%d / 12 return visits complete"%course.returns.size()
                txt(a+Vector2(0,461),course.warning if course.warning else grade,19,BRASS,bold)
                if v.trial:
                    if course.grades.size()<12:choice("case_start",a+Vector2(0,497),"Next lesson   ·   "+course.cards[course.next(v.assignment+1)].place,554,true)
                    else:choice("case_atlas",a+Vector2(0,497),"Review your field record",554,true)
                else:
                    choice("case_trial",a+Vector2(0,497),"See what changed",264,true)
                    if course.grades.size()<12:choice("case_start",a+Vector2(279,497),"Next lesson   →",275)
                    else:choice("case_again",a+Vector2(279,497),"Fly in again",275)
            else:
                choice("case_rethink",a+Vector2(0,497),"Let me try again",554,true)
            if solved:
                choice("case_casual",a+Vector2(0,569),"Walk again",149)
                choice("case_link",a+Vector2(161,569),"Compare gardens",219)
                if v.trial and course.grades.size()==12:choice("case_leave",a+Vector2(392,569),"Other modes",162)
                else:choice("case_atlas",a+Vector2(392,569),"All lessons",162)
            else:
                choice("case_casual",a+Vector2(0,569),"Walk the garden",264)
                choice("case_atlas",a+Vector2(279,569),"All lessons",275)
    txt(a+Vector2(0,108),title,35,SNOW,display)

func trial_book(a:Vector2,b:Vector2)->void:
    var v:=visit
    txt(a+Vector2(0,76),"RETURN VISIT     /     %d OF 2 READINGS"%v.total(),15,FOX,caps)
    txt(a+Vector2(0,125),v.lesson.place,36,PEN,display)
    for j:int in 2:
        var i:=v.lesson.pair[j]
        var p:=a+Vector2(0,182+j*232)
        txt(p,v.name_of(i),22,FERN,bold)
        txt(p+Vector2(0,36),"THEN",13,FOX,caps)
        note(p+Vector2(74,36),v.original[i],382,PEN,17)
        txt(p+Vector2(0,124),"NOW",13,FOX,caps)
        if v.done(i):note(p+Vector2(74,124),v.clue(i),382,FERN,18)
        else:
            choice("case_pin"+str(i),p+Vector2(74,95),"Unmark" if i==v.hint else "Guide me to this flag",295)
    txt(b+Vector2(0,76),v.owner_name().to_upper()+"    /    TRIAL NOTES",15,FOX,caps)
    txt(b+Vector2(0,128),v.trial.after,32,FERN,display)
    pencil(b+Vector2(0,193),v.trial.change,442)
    note(b+Vector2(0,315),"Find the two flagged sites, then discuss what changed with Lint. Take all the time you need.",435,PEN,19)
    choice("case_resume",b+Vector2(0,427),"Continue descent" if v.airborne else "Resume visit",437 if v.airborne else 211,true)
    if not v.airborne:choice("case_map",b+Vector2(222,427),"Sketch map",215)
    if not v.airborne:choice("case_report",b+Vector2(0,493),"Talk to Lint" if v.contact else "Guide me to the owl",437)
    choice("case_atlas",b+Vector2(0,576),"Leave for lessons",211)
    choice("case_leave",b+Vector2(223,576),"Other modes",214)

func evidence_choices(a:Vector2)->void:
    var v:=visit
    txt(a+Vector2(0,149),"Pick the observations that best answer "+v.lesson.owner+"’s question.",18,PALE,ui)
    for i:int in 4:
        var pos:=a+Vector2(0,173+i*86)
        var rect:=Rect2(pos,Vector2(553,80))
        var marked:=i in v.proof
        var known:=v.done(i)
        var enabled:=known and (marked or v.proof.size()<2)
        if enabled:hits["case_offer"+str(i)]=rect
        enamel(rect,marked,enabled and rect.has_point(pointer),not known)
        var tone:=INK if marked else (SNOW if known else MUTED)
        txt(pos+Vector2(16,24),("✓   " if marked else "%02d   "%(i+1))+v.name_of(i),17,tone,bold)
        note(pos+Vector2(16,47),v.clue(i) if known else "Still to inspect",522,tone,16)
    if v.proof.size()==2:
        choice("case_present",a+Vector2(0,532),"Show Lint these two clues",553,true)
    else:
        centre(a+Vector2(277,560),"Choose one more clue" if v.proof else "Choose two clues",18,BRASS)
    choice("case_casual" if v.time_over else "case_resume",a+Vector2(0,590),"Take more time" if v.time_over else "Keep looking",553)
