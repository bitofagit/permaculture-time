extends "res://ui/farms.gd"
const Practice:=preload("res://sim/consultancy.gd")
var career:=Practice.new()

func note(p:Vector2,s:String,width:float,colour:Color=PALE,px:int=20) -> void:
    draw_multiline_string(ui,p,s,HORIZONTAL_ALIGNMENT_LEFT,width,px,-1,colour)

func sheet(title:String,kicker:String,back:String="Back") -> Vector2:
    var o:=size*.5-Vector2(528,339)
    plate(Rect2(o,Vector2(1056,678)),24)
    txt(o+Vector2(43,51),kicker,15,BRASS,caps)
    txt(o+Vector2(41,115),title,46,SNOW,display)
    button("front_back",Rect2(o+Vector2(844,39),Vector2(166,43)),back+"   ·   Esc")
    draw_line(o+Vector2(42,147),o+Vector2(1014,147),EDGE,1.)
    return o

func consultant_view() -> void:
    var c:=career
    var job:=Practice.CASES[c.site]
    var title:="Permaculture consultant" if c.page=="office" else str(job.place)
    var o:=sheet(title,"FIELD PRACTICE    /    "+Practice.RANKS[c.done].to_upper()+"    /    £"+str(c.earnings()))
    if c.page=="office":
        txt(o+Vector2(43,197),"Letters from the valley",27,SNOW,display)
        txt(o+Vector2(43,233),"Visit a site, read the land and send your advice. Each referral opens another farm.",19,PALE)
        for i:int in Practice.CASES.size():
            var info:=Practice.CASES[i]
            var at:=o+Vector2(42,264+i*106)
            panel(Rect2(at,Vector2(972,94)),TILE if i==c.done else INK,12,EDGE)
            centre(at+Vector2(49,57),"0"+str(i+1),23,BRASS,display)
            txt(at+Vector2(94,41),str(info.place),25,SNOW,display)
            txt(at+Vector2(94,70),str(info.client),17,DIM)
            txt(at+Vector2(412,54),str(info.course),18,PALE)
            txt(at+Vector2(700,54),"£"+str(info.fee),20,BRASS,bold)
            if i<=c.done:choice("career_case"+str(i),at+Vector2(781,26),"Revisit" if i<c.done else "Visit",166,i==c.done)
            else:centre(at+Vector2(862,54),"By referral",17,MUTED)
        var foot:="All three reports delivered. Revisit a client to practise." if c.done==3 else "Your completed reports and fees are saved separately from your farm."
        note(o+Vector2(44,622),c.warning if c.warning else foot,937,BRASS if c.warning else DIM,18)
        return
    txt(o+Vector2(43,192),str(job.client),19,MINT,bold)
    if c.page=="visit":
        note(o+Vector2(44,243),str(job.letter),445,SNOW,23)
        txt(o+Vector2(44,377),"SITE NOTES    /    %d OF 3"%[int(c.seen&1)+int((c.seen>>1)&1)+int((c.seen>>2)&1)],15,BRASS,caps)
        var detail:="Choose a numbered place on the plan to investigate it."
        if c.focus>=0:detail=job.notes[c.focus]
        note(o+Vector2(44,418),detail,444)
        draw_plan(o+Vector2(515,187))
        choice("career_course",o+Vector2(44,574),"Short course",198)
        if c.seen==7:choice("career_advise",o+Vector2(258,574),"Give advice",213,true)
        else:txt(o+Vector2(267,601),"Visit all three places",17,DIM)
        return
    var heading:="Your recommendation"
    var copy:=str(job.question)
    if c.page=="course":
        heading=job.course
        copy=job.lesson
    elif c.page=="report":
        heading="Report delivered"
        copy=job.result
    txt(o+Vector2(43,262),heading,35,SNOW,display)
    note(o+Vector2(44,317),copy,890,PALE,22)
    if c.page=="proposal":
        for i:int in 2:
            button("career_plan"+str(i),Rect2(o+Vector2(43,358+66*i),Vector2(962,54)),str(job.plans[i]),false,false,20)
        note(o+Vector2(44,529),c.warning if c.warning else c.feedback,913,BRASS,19)
    elif c.page=="report":
        txt(o+Vector2(45,476),"TOTAL FEES   /   £%d       COMPLETED   /   %d OF 3"%[c.earnings(),c.done],17,BRASS,caps)
    choice("career_office" if c.page=="report" else "career_visit",o+Vector2(44,583),"Back to letters" if c.page=="report" else "Return to site",271,true)

func draw_plan(o:Vector2) -> void:
    # Three small, deliberately different annotated plans. The points
    # are local coordinates so the click regions follow the paper on resize.
    var sites:Array[Array]=[[Vector2(100,75),Vector2(333,206),Vector2(146,338)],
        [Vector2(90,216),Vector2(260,79),Vector2(352,321)],
        [Vector2(116,118),Vector2(342,86),Vector2(317,333)]]
    var page:=career.site
    panel(Rect2(o,Vector2(495,430)),Color("e6dfb8"),13)
    for row:int in 14:
        var curve:=PackedVector2Array()
        for x:int in range(5,495,8):curve.append(o+Vector2(x,21.+row*29.+14.*sin(x*.017+.3*row+page)))
        draw_polyline(curve,Color("a6ab77"),1.,true)
    var path:=PackedVector2Array()
    for i:int in 42:path.append(o+Vector2(184.+46.*sin(i*.18+page),10.+10.*i))
    draw_polyline(path,Color("bb9363"),13.,true)
    var home:=o+Vector2(100,76) if page!=1 else o+Vector2(377,134)
    panel(Rect2(home-Vector2(59,34),Vector2(118,71)),Color("95523a"),3)
    draw_line(home-Vector2(59,0),home+Vector2(59,0),Color("f6b675"),4.)
    for row:int in 5:
        for j:int in 7:
            var at:=o+Vector2(268.+j*24.,188.+row*27.)
            if page==1:
                draw_circle(at,10.,Color("65853e"),true,-1,true)
                draw_circle(at-Vector2(2,3),6.,Color("96ad4e"),true,-1,true)
            elif j==0:panel(Rect2(at,Vector2(158,16)),Color("8e663c") if row%2==0 else Color("688045"),6)
    if page==1:
        for i:int in 11:draw_circle(o+Vector2(192.+i*17.,104.+sin(i)*6.),15.,Color("4c7138"))
        for j:int in 3:
            var start:=o+Vector2(23,134+j*40)
            draw_line(start,start+Vector2(110,0),INK,2.)
            draw_line(start+Vector2(110,0),start+Vector2(95,-8),INK,2.)
    if page==0:draw_polyline(PackedVector2Array([home+Vector2(48,33),o+Vector2(177,212),o+Vector2(137,351)]),Color("5f9196"),5.,true)
    txt(o+Vector2(448,46),"N",18,INK,caps)
    for i:int in 3:
        var pos:Vector2=sites[page][i]
        var at:=o+pos
        var r:=Rect2(at-Vector2(81,20),Vector2(162,41))
        hits["career_spot"+str(i)]=r
        var selected:=career.focus==i or r.has_point(pointer)
        panel(r,BRASS if selected else INK,20)
        var label:=str(Practice.CASES[page].sites[i])
        centre(at+Vector2(0,6),str(i+1)+"   "+label,16,INK if selected else (MINT if career.seen&(1<<i) else SNOW))
