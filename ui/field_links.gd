extends "res://ui/field_chart.gd"
## Two open pages compare a principle in two places. An unvisited garden
## has the letter and a question, never the diagnosis or the return data.
var studies:=preload("res://ui/field_studies.gd").new()

func field_pair()->void:
    if not grain:bind_book()
    var o:=size*.5-Vector2(590,354)
    draw_rect(Rect2(Vector2.ZERO,size),Color("071611a3"))
    draw_texture_rect(preload("res://art/fieldbook.svg"),Rect2(o,Vector2(1180,720)),false)
    paper(o)
    draw_texture_rect(grain,Rect2(o+Vector2(29,31),Vector2(1120,639)),false)
    var left:=o+Vector2(77,0)
    var right:=o+Vector2(634,0)
    var current:=course.cards[course.selected]
    var partner:=course.cards[course.partner()]
    var complete:=course.grades.has(partner.key)
    txt(left+Vector2(0,76),"PROFESSOR LINT    /    FIELD STUDIES",14,FOX,caps)
    txt(right+Vector2(0,76),"SECOND GARDEN    /    "+("VISITED" if complete else "AN INVITATION"),14,FOX,caps)
    txt(left+Vector2(0,125),current.theme(),34,PEN,display)
    txt(right+Vector2(0,125),partner.place,34,PEN,display)
    studies.diagram(self,current.key,left+Vector2(25,160))
    if complete:studies.diagram(self,partner.key,right+Vector2(25,160))
    else:
        sketches.study(self,"robin",right+Vector2(127,165),1.02,-.07)
        sketches.study(self,"sprig",right+Vector2(257,227),1.,.31)
    txt(left+Vector2(0,364),current.place.to_upper()+"    /    "+current.REGIONS[current.region].to_upper(),14,FERN,caps)
    txt(right+Vector2(0,364),partner.owner.to_upper()+"    /    "+partner.REGIONS[partner.region].to_upper(),14,FERN,caps)
    note(left+Vector2(0,400),current.lesson,447,PEN,19)
    note(right+Vector2(0,400),partner.lesson if complete else "“"+partner.question+"”",448,PEN,19)
    pencil(left+Vector2(0,505),current.thread(),445,FERN)
    pencil(right+Vector2(0,505),partner.thread(),448,FERN)
    choice("case_link_back",left+Vector2(0,587),"Back to Lint" if visit else "Back to notes",427)
    choice("case_partner",right+Vector2(0,587),"Open this lesson" if complete else "Read "+partner.owner+"’s letter",427,true)

## The instrument dial responds only to the current lens. A glint shows
## where to aim. The written reading stays hidden until a full exposure.
## Survey remains a single-lens route through every assignment.
func glass_tint()->Color:
    match visit.optic:
        2:return Color("92E1DC")
        5:return Color("F3BD77")
        7:return Color("FFDF76")
        8:return Color("BADD90")
    return AMBER

func field_instrument()->void:
    var v:=visit
    var colour:=glass_tint()
    var p:=Vector2(127,size.y*.5-109)
    var available:=0
    var read:=0
    for i:int in 4:
        if v.active(i) and v.required(i)==v.optic:
            available+=1
            if v.done(i):read+=1
    var centre_point:=p+Vector2(0,55)
    plate(Rect2(p-Vector2(103,0),Vector2(206,211)),13)
    draw_circle(centre_point,39.,Color("172921"),true,-1,true)
    draw_arc(centre_point,39.,0.,TAU,56,GILT,2.,true)
    draw_arc(centre_point,43.,0.,TAU,56,BRONZE,1.4,true)
    var caption:=""
    match v.optic:
        2:
            caption="Trace the flow"
            var shape:=PackedVector2Array([centre_point+Vector2(0,-28)])
            for j:int in 27:
                shape.append(centre_point+Vector2(0,7)+Vector2.from_angle(-.56+j*(PI+1.12)/26.)*17.)
            draw_colored_polygon(shape,colour)
            draw_arc(centre_point+Vector2(0,7),12.,1.9,3.3,10,CHART_BLUE,3.,true)
        5:
            caption="Look below the surface"
            draw_line(centre_point+Vector2(-26,-5),centre_point+Vector2(26,-5),colour,2.,true)
            draw_line(centre_point+Vector2(0,-15),centre_point+Vector2(0,29),colour,2.,true)
            for side:float in [-1.,1.]:
                for j:int in 3:
                    var q:=centre_point+Vector2(0,-4+7*j)
                    var branch:=q+Vector2(side*(19-4*j),10)
                    draw_line(q,branch,colour,2.,true)
                    draw_line(q.lerp(branch,.62),branch+Vector2(-5*side,6.),colour,1.5,true)
                var leaf:=centre_point+Vector2(0,-13)
                draw_colored_polygon(PackedVector2Array([leaf,leaf+Vector2(side*9,-11),leaf+Vector2(side*21,-10),leaf+Vector2(side*12,-1)]),MINT)
        7:
            if v.lesson.key=="gust":
                caption="Watch the ribbons"
                for i:int in 3:
                    var q:=centre_point+Vector2(-22,-10+i*12)
                    var length:=32.+6.*cos(i*2.)
                    draw_line(q,q+Vector2.RIGHT*length,colour,2.4,true)
                    draw_arc(q+Vector2(length,-4.5),4.5,1.57,-2.6,19,colour,2.4,true)
            else:
                caption="Compare light windows"
                draw_circle(centre_point,11.,colour,true,-1,true)
                for i:int in 12:
                    var d:=Vector2.from_angle(i*TAU/12.)
                    draw_line(centre_point+d*16.,centre_point+d*(27. if i%2==0 else 21.),colour,2.4,true)
        8:
            caption="Look for living things"
            var q:=centre_point+Vector2.DOWN*4
            draw_circle(q+Vector2(0,-18),8.,colour,true,-1,true)
            draw_circle(q,17.,colour,true,-1,true)
            draw_line(q-Vector2.UP*16.,q+Vector2.UP*16.,INK,2.,true)
            for side:float in [-1.,1.]:
                for j:int in 3:
                    var a:=q+Vector2(7.*side,-8+j*8)
                    draw_circle(a,2.6,INK,true,-1,true)
                    draw_line(a+Vector2(side*9,0),a+Vector2(17*side,(j-1)*7),colour,2.3,true)
    centre(p+Vector2(0,128),v.optic_title(v.optic),19,colour,bold)
    centre(p+Vector2(0,155),caption,15,SNOW,ui)
    var counter:="%d of %d filed"%[read,available] if available else "No samples here"
    centre(p+Vector2(0,187),counter,17,BRASS,bold)
