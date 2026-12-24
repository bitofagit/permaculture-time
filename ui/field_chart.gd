extends "res://ui/almanac.gd"
## Draw the plot the player is walking through. Derive all marks from the
## built scene so moving a gate or changing a case cannot leave a false map.
## Unobserved clues are blank unless the player requests a bearing.
const PAPER_SCALE:=14.7
const LANDMARK:=Color("496748")
const CHART_BLUE:=Color("2A666B")

func map_line(a:Vector2,b:Vector2,c:Color,w:float=1.6)->void:
    Pencil.trace(self,PackedVector2Array([a,b]),c,w,roundi(a.x+b.y))

func ink_grove(p:Vector2,j:int)->void:
    var loop:=PackedVector2Array()
    for i:int in 27:
        var angle:=i*TAU/26.
        var r:=8.6+1.3*cos(6.*angle+j)+sin(3.*angle-j)
        loop.append(p+Vector2.from_angle(angle)*r)
    draw_colored_polygon(loop,Color("9BAB6Fb9"))
    draw_polyline(loop,LANDMARK,1.2,true)
    draw_arc(p+Vector2(.4,1.),5.1,.36,2.74,9,LANDMARK,1.3,true)
    draw_circle(p,1.5,LANDMARK,true,-1.,true)

func field_map(a:Vector2,b:Vector2)->void:
    var v:=visit
    var centre_point:=a+Vector2(226,380)
    var corner:=centre_point-Vector2(15,13)*PAPER_SCALE
    var rect:=Rect2(corner,Vector2(30,26)*PAPER_SCALE)
    txt(a+Vector2(0,79),"INSPECTOR GARDENER     /     SKETCH MAP",14,FOX,caps)
    txt(a+Vector2(0,129),v.lesson.place,35,PEN,display)
    var north:=a+Vector2(426,122)
    map_line(north+Vector2.DOWN*17.,north-Vector2.DOWN*11.,PEN,2.)
    draw_colored_polygon(PackedVector2Array([north+Vector2(0,-17),north+Vector2(-7,1),north+Vector2(7,1)]),FOX)
    centre(north+Vector2(0,-22),"N",15,PEN,caps)
    draw_rect(rect,Color("E3DBAA76"))
    for route:PackedVector2Array in v.trails:
        var start:=centre_point+route[0]*PAPER_SCALE
        var end:=centre_point+route[1]*PAPER_SCALE
        draw_line(start,end,Color("CDAC727C"),18.,true)
        draw_dashed_line(start,end,Color("825E3386"),1.4,6.,true)
    if v.assignment==3:
        var water:=centre_point+Vector2(-11.,-2.)*PAPER_SCALE
        map_line(water,water+Vector2.RIGHT*15.*PAPER_SCALE,CHART_BLUE,6.)
    if v.assignment==6:
        var seam:=PackedVector2Array()
        for i:int in 24:
            var z:=i-11.5
            seam.append(centre_point+Vector2(-8.5+.92*sin(z*.84),z)*PAPER_SCALE)
        draw_polyline(seam,Color("FFF9E392"),22.,true)
    for obstacle:AABB in v.walls:
        var mid:=obstacle.get_center()
        if absf(mid.x)>14.7 or absf(mid.z)>12.6:continue
        var dims:=Vector2(obstacle.size.x,obstacle.size.z)*PAPER_SCALE
        if dims.x<13. and dims.y<13.:continue
        var origin:=centre_point+Vector2(mid.x,mid.z)*PAPER_SCALE
        var bounds:=Rect2(origin-dims*.5,dims)
        if minf(dims.x,dims.y)<7.:
            var offset:=Vector2(dims.x*.5,0) if dims.x>dims.y else Vector2(0,dims.y*.5)
            map_line(origin-offset,origin+offset,PEN,2.4)
            continue
        var fill:=Color("B5966F86") if obstacle.size.y>2. else Color("8CA36972")
        draw_rect(bounds,fill)
        draw_rect(bounds,PEN,false,1.5,true)
        for k:int in range(4,int(dims.x)-2,7):
            var begin:=bounds.position+Vector2(k,3.)
            draw_line(begin,begin+Vector2(0,dims.y-6),Color("65533684"),1.15,true)
    for i:int in v.tree_dots.size():ink_grove(centre_point+v.tree_dots[i]*PAPER_SCALE,i)
    for i:int in 4:
        var edge:=PackedVector2Array([rect.position,Vector2(rect.end.x,corner.y),rect.end,Vector2(corner.x,rect.end.y)])
        map_line(edge[i],edge[(i+1)%4],PEN,2.)
    if v.track.size()>1:
        var points:=PackedVector2Array()
        for pos:Vector2 in v.track:points.append(centre_point+pos*PAPER_SCALE)
        draw_polyline(points,Color(FOX,.54),2.,true)
    var lead:=v.guidance()
    if lead>=0 and v.trail.goal==lead and v.trail.path.size()>1:
        # Dots show the walk around obstacles. Arrows on the facing
        # systems page have a different meaning and never use this path.
        var gold:=PackedVector2Array()
        for pos:Vector2 in v.trail.path:gold.append(centre_point+pos*PAPER_SCALE)
        draw_polyline(gold,Color("805B2F"),4.5,true)
        draw_polyline(gold,Color("FEC858"),2.5,true)
    var tutor:=centre_point+v.lesson.perch*PAPER_SCALE
    draw_circle(tutor,14.,FERN,true,-1.,true)
    for s:float in [-1.,1.]:
        var q:=tutor+Vector2(5.1*s,0.)
        draw_circle(q,4.8,BRASS,true,-1.,true)
        draw_circle(q,2.3,PEN,true,-1.,true)
    if lead>=0:
        var dest:=v.owl_point if lead==v.TUTOR else v.sites[lead]
        draw_arc(centre_point+Vector2(dest.x,dest.z)*PAPER_SCALE,18.,0,TAU,42,FOX,2.8,true)
    var row:=0
    txt(b+Vector2(0,79),"MY OBSERVATIONS",15,FOX,caps)
    txt(b+Vector2(0,128),"On the ground",33,FERN,display)
    for i:int in 4:
        if not v.active(i):continue
        var row_pos:=b+Vector2(0.,191.+row*51.)
        row+=1
        var done:=v.done(i)
        var known:=done or lead==i
        var tone:=CHART_BLUE if done else FOX
        if known:
            var point:=centre_point+Vector2(v.sites[i].x,v.sites[i].z)*PAPER_SCALE
            draw_circle(point,12.7,tone,true,-1.,true)
            centre(point+Vector2(0,6),str(row),16,SNOW,bold)
        draw_circle(row_pos+Vector2(12,-6),11.7,tone,true,-1.,true)
        centre(row_pos+Vector2(12,0),str(row),16,SNOW,bold)
        txt(row_pos+Vector2(38,0),v.name_of(i) if known else "Not recorded yet",18,tone,bold)
        if not v.time_over:choice("case_pin"+str(i),row_pos+Vector2(274,-28),"Unmark" if v.hint==i else "Guide me",159)
    var here:=centre_point+v.feet*PAPER_SCALE
    var heading:=Vector2.UP.rotated(-v.yaw)
    var side:=heading.orthogonal()*8.4
    var arrow:=PackedVector2Array([here+heading*17.,here-heading*9.+side,here-heading*5.,here-heading*9.-side])
    draw_colored_polygon(arrow,FOX)
    arrow.append(arrow[0])
    draw_polyline(arrow,SNOW,1.5,true)
    var scale_start:=a+Vector2(13,613)
    var end_point:=scale_start+Vector2(5*PAPER_SCALE,0)
    map_line(scale_start,end_point,PEN,2.)
    for p:Vector2 in [scale_start,end_point]:map_line(p+Vector2.UP*5.,p-Vector2.UP*5.,PEN,2.)
    txt(scale_start+Vector2(83,6),"5 m",16,PEN,bold)
    txt(scale_start+Vector2(180,6),"Red arrow   ·   You and your trail",17,FOX,bold)
    if v.trial:note(b+Vector2(0,325),v.trial.change,435,PEN,19)
    elif lead>=0:note(b+Vector2(0,377),v.question(),435,FOX,17)
    if not v.trial:choice("case_diagram",b+Vector2(0,319),"Trace the links   ·   Stocks & flows",435)
    txt(b+Vector2(0,425),"The green goggles mark Lint’s perch.",19,FERN,bold)
    choice("case_report",b+Vector2(0,460),"Talk to Lint" if v.contact else "Guide me to the owl",435)
    choice("case_entries",b+Vector2(0,553),"Casebook",206)
    choice("case_resume",b+Vector2(216,553),"Back to garden",219,true)

# A two-page notebook, with evidence on the left and a pencil experiment
# on the right. Counter values are examples. Never send them to Walk.
func evidence_map(a:Vector2,b:Vector2)->void:
    var v:=visit
    var card:=v.thread_card
    txt(a+Vector2(0,75),"FIELD NOTES    /    "+v.lesson.place.to_upper(),14,FOX,caps)
    txt(a+Vector2(0,124),"Follow the clues",36,PEN,display)
    var labels:=["DAMAGE","CROSS-CHECK","CONNECTION","ANOTHER LEAD"]
    for n:int in 4:
        # In Independent the recording order must not identify the
        # winning pair. Keep the same numbering as the sketch map.
        var free:=v.independent and not v.course_solved
        var i:=n if free else card.order[n]
        var actual:=v.done(i)
        var next:=i==v.guidance()
        var origin:=a+Vector2(15,178+n*109)
        var colour:=CHART_BLUE if actual else (FOX if next else Color("797664"))
        if n<2 and not free:
            map_line(origin+Vector2(0,17),origin+Vector2(0,88),colour,2.)
            map_line(origin+Vector2(-5,82),origin+Vector2(0,90),colour)
            map_line(origin+Vector2(5,82),origin+Vector2(0,90),colour)
        if actual:Pencil.dot(self,origin,colour,14.)
        else:draw_arc(origin,14.,0,TAU,24,colour,1.8,true)
        centre(origin+Vector2(0,6),str(i+1),16,SNOW if actual else colour)
        var item:=v.name_of(i) if actual or next else "Unseen"
        var prefix:="CLUE" if free else str(labels[n])
        txt(origin+Vector2(27,5),prefix+"   /   "+item.to_upper(),13,colour,caps)
        if actual:note(origin+Vector2(27,32),v.clue(i),407,PEN,17)
        elif not free and next:note(origin+Vector2(27,32),card.questions[n],402,FOX,17)
        else:txt(origin+Vector2(27,33),"Look through the goggles to record this.",16,colour)
    if v.done(card.order[3]) and v.can_model():note(a+Vector2(0,605),card.caution,448,FERN,17)
    else:txt(a+Vector2(0,606),"Numbers match your sketch map.",17,FERN,bold)
    txt(b+Vector2(0,75),"PROFESSOR LINT    /    ON PAPER",14,FOX,caps)
    txt(b+Vector2(0,124),"Stocks & flows",36,FERN,display)
    if v.can_model():
        balance_page(b)
    else:
        var discover:=v.done(card.order[0]) and not v.independent
        txt(b+Vector2(0,182),"STOCK    /    WHAT’S HERE?",14,CHART_BLUE,caps)
        note(b+Vector2(0,219),card.stock if discover else "A stock is something you can count or measure in one place.",436,PEN,22)
        txt(b+Vector2(0,300),"FLOW    /    WHAT CHANGES IT?",14,FOX,caps)
        note(b+Vector2(0,337),"What adds to it? What takes it away? Look for a second place where one of those rates differs.",431,PEN,20)
        var line:="Present your own evidence to Lint, then walk again to test an idea." if v.independent else v.question()
        note(b+Vector2(0,461),line,426,FERN,20)
    choice("case_diagram",b+Vector2(0,577),"Back to notes" if v.screen!=v.CHART else "Back to map",206)
    if not v.time_over:choice("case_resume",b+Vector2(218,577),"Walk the garden",217,true)
    else:choice("case_casual",b+Vector2(218,577),"Take more time",217,true)

func balance_page(b:Vector2)->void:
    var v:=visit
    var card:=v.thread_card
    var tally:=card.balance(v.experiment)
    var end:=card.after(v.experiment)
    note(b+Vector2(0,166),card.link,437,PEN,18)
    txt(b+Vector2(0,247),"ONE INTERVAL    /    EXAMPLE COUNTERS",13,FOX,caps)
    # Side labels are flows over that interval. End is the new stock,
    # never an extra inflow. Each token represents one imaginary unit.
    txt(b+Vector2(0,287),card.stock,22,FERN,bold)
    var entries:Array[String]=["Start",card.inflow,card.outflow,"End"]
    var amounts:Array[int]=[tally.x,tally.y,tally.z,end]
    for i:int in 4:
        var pos:=b+Vector2(0,319+i*30)
        var tone:=CHART_BLUE if i==1 else (FOX if i==2 else PEN)
        if i==3:map_line(pos-Vector2(0,20),pos+Vector2(424,-20),FERN,1.2)
        txt(pos,entries[i],17,tone,bold)
        var sign_text:="+" if i==1 else ("−" if i==2 else "")
        txt(pos+Vector2(198,0),sign_text+str(amounts[i]),18,tone,bold)
        for k:int in amounts[i]:
            Pencil.dot(self,pos+Vector2(249.+k*21,-6),tone,6.2)
    var outcome:="End %d instead of %d"%[end,card.after(false)]
    var suggestion:=card.prediction if v.experiment else "Try one change. Which flow would shift? Would the stock rise, fall or stay the same?"
    note(b+Vector2(0,442),suggestion,438,FERN,17)
    choice("case_experiment",b+Vector2(0,516),("Undo experiment   ·   "+outcome) if v.experiment else card.lever,435,v.experiment)
