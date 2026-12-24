extends "res://ui/outfitter.gd"
## The plan is a local draft. The model rechecks the site before charging.
const Pasture:=preload("res://sim/pasture.gd")
var ivy_cursor:=-1
var stock_kind:=0
var fence_choice:=0
var field_centre:=Vector2.ZERO
var plan_pin:=Vector2.ZERO
var plan_message:=""
var watching_build:=false
var field_suggestion:=-1
const MAP_SCALE:=4.35

func suggest_site()->void:
    plan_message=""
    # Bounded scan on request only. The displayed pin can always be moved.
    for j:int in 81:
        field_suggestion=(field_suggestion+1)%81
        var n:=(field_suggestion*37+55)%81
        var p:=Vector2(n%9-4,floori(n/9.)-4)*8.
        if state.site_issue(stock_kind,p,site_turn)=="":
            plan_pin=p
            return
    # The coarse grid may miss a remaining strip between occupied pens.
    # Search all snapped sites only when every fast suggestion failed.
    for z:int in range(-36,37):
        for x:int in range(-36,37):
            var q:=Vector2(x,z)
            if state.site_issue(stock_kind,q,site_turn)=="":
                plan_pin=q
                return
    plan_message="No suggested plot. Pick a site on the map."

func draft_field(k:int,where:Vector2)->void:
    stock_kind=k
    plan_message=""
    if not Pasture.nettable(k):fence_choice=mini(fence_choice,1)
    if k==Pasture.BEE:fence_choice=0
    var n:=state.holding.fields.index(k)
    if n>=0:
        plan_pin=Pasture.site(state.holding.fields.pens[n])
        return
    if where.is_finite():plan_pin=where.round()
    if state.site_issue(k,plan_pin,site_turn)!="":suggest_site()

func plan_dot(p:Vector2)->Vector2:
    # North is +Z in this valley and east is -X.
    return field_centre-MAP_SCALE*p

func pasture_map(o:Vector2)->void:
    field_centre=o+Vector2(512,410)
    var base:=Rect2(field_centre-Vector2.ONE*175.,Vector2.ONE*350.)
    panel(base,Color("2b4d41"),7,EDGE)
    hits["pen_map"]=base
    for j:int in range(-36,37,8):
        for axis:Vector2 in [Vector2.LEFT,Vector2.UP]:
            var mid:=plan_dot(axis*j)
            var across:=axis.orthogonal()*170.
            draw_line(mid-across,mid+across,Color("406351"),1.)
    for j:int in range(-38,39):
        draw_line(plan_dot(Vector2(V.channel(j),j)),plan_dot(Vector2(V.channel(j+1),j+1)),Color("62b0bc"),10.)
        draw_line(plan_dot(Vector2(V.path(j),j)),plan_dot(Vector2(V.path(j+1),j+1)),Color("a39365"),5.)
    draw_line(plan_dot(Vector2(-38,30)),plan_dot(Vector2(38,30)),Color("a39365"),6.)
    for p:Vector2 in [V.BARN,V.SHED,V.STORE,V.GARAGE]:
        draw_rect(Rect2(plan_dot(p)-Vector2(12,9),Vector2(24,18)),Color("b57d56"))
    for p:Vector2 in state.tree_years_at_start:draw_circle(plan_dot(p),4.,Color("719e6c"))
    for p:Vector2 in state.garden.sites:draw_circle(plan_dot(p),2.6,Color("d4c974"))
    for row:PackedInt64Array in state.holding.fields.pens:
        var ext:=Vector2.ONE*Pasture.span(row[Pasture.KIND])*MAP_SCALE
        draw_rect(Rect2(plan_dot(Pasture.site(row))-ext,2.*ext),Color("bb8d54"))
    draw_circle(plan_dot(state.player),5.,SNOW)
    var selected:=state.holding.fields.index(stock_kind)>=0
    var shade:=MINT if selected or state.site_issue(stock_kind,plan_pin,site_turn)=="" else Color("fa8969")
    var r:=Vector2.ONE*Pasture.span(stock_kind)*MAP_SCALE
    var centre_pt:=plan_dot(plan_pin)
    draw_rect(Rect2(centre_pt-r,r*2.),shade,false,3.)
    draw_circle(centre_pt,2.8,shade)
    centre(field_centre+Vector2(0,-149),"N",16,SNOW)
    centre(field_centre+Vector2(0,201),"You • white      Plot %d, %d"%[plan_pin.x,plan_pin.y],16,PALE)

func fields_view(o:Vector2)->void:
    var h:=state.holding
    var k:=stock_kind
    var n:=h.fields.index(k)
    txt(o+Vector2(42,238),"ANIMALS   /   "+str(h.fields.pens.size())+" HOMES",14,BRASS,caps)
    for i:int in Pasture.NAMES.size():
        var pos:=o+Vector2(40+(i%2)*144,252+floori(i/2.)*35)
        var slot_id:=h.fields.index(i)
        var badge:=""
        if slot_id>=0:badge=" ! " if h.fields.pens[slot_id][Pasture.LOOSE] else " • "
        button("pen_kind"+str(i),Rect2(pos,Vector2(138,31)),Pasture.NAMES[i]+badge,k==i,false,15)
    pasture_map(o)
    var a:=o+Vector2(710,0)
    txt(a+Vector2(0,246),Pasture.HOMES[k],26,SNOW,display)
    note(a+Vector2(0,263),Pasture.TIPS[k],300,PALE,16)
    if n<0:
        var issue:=state.site_issue(k,plan_pin,site_turn)
        var width:=2*Pasture.span(k)
        var cost:=Pasture.cost(k,fence_choice) if state.mode==W.Mode.FARM else 0
        var hours:=Pasture.hours(k,fence_choice)
        txt(a+Vector2(0,365),"%d × %d m   ·   %d h   ·   %d / %d logs"%[width,width,hours,cost,h.logs],17,BRASS)
        if k!=Pasture.BEE:choice("pen_fence",a+Vector2(0,380),Pasture.FENCES[fence_choice]+"   ›",301)
        else:txt(a+Vector2(0,408),"Open flight path   ·   10 m forage",17,MINT)
        choice("pen_find",a+Vector2(0,432),"Find clear ground",301)
        choice("pen_build",a+Vector2(0,484),"Place in sky view",301,issue=="" and cost<=h.logs)
        if issue=="" and cost>h.logs:issue="Buy logs in town to build here."
        note(a+Vector2(0,544),plan_message if plan_message else (issue if issue else "Clear site. Select the map to move the marker. Arrows fine-tune it."),300,MINT if issue=="" else BRASS,16)
    else:
        var row:=h.fields.pens[n]
        var stage:=Pasture.stage(row,state.minute)
        var ready:=stage==3
        if not ready:
            txt(a+Vector2(0,365),str(["Posts","Framing","Roof & fittings"][stage])+"   ·   %d min left"%(row[Pasture.READY]-state.minute),17,BRASS)
            choice("pen_watch",a+Vector2(0,391),"Watch construction",301,true)
            note(a+Vector2(0,449),"Advances the whole farm to completion. Stop at any time. Animals arrive when the home is ready.",297,PALE,16)
        else:
            var bees:=k==Pasture.BEE
            var label:=Pasture.REPORT[row[Pasture.LAST]]
            if row[Pasture.LOOSE]:label="One outside the fence!"
            if row[Pasture.COMPANY]:label+="   ·   Herd nearby"
            txt(a+Vector2(0,356),label,16,BRASS,bold)
            if not bees:
                txt(a+Vector2(0,382),"Cover %d%%   ·   Water %d/4   ·   Out %d"%[row[Pasture.COVER],row[Pasture.WATER],row[Pasture.TRIPS]],16,PALE)
                choice("pen_care",a+Vector2(0,395),"Refill trough   ·   2 L per mark",301)
                choice("pen_rest",a+Vector2(0,445),"Resume grazing" if row[Pasture.REST] else "Rest ground",147)
                var fix:="Call home" if row[Pasture.LOOSE] else ("Raise fence" if row[Pasture.FENCE]==0 else ("Add roof" if row[Pasture.FENCE]==1 and Pasture.nettable(k) else "Inspect"))
                if fix in ["Raise fence","Add roof"] and state.mode==W.Mode.FARM:fix="Fence + · 1 log" if fix=="Raise fence" else "Net · 1 log"
                choice("pen_fix",a+Vector2(153,445),fix,148)
            choice("pen_sell",a+Vector2(0,493),"Sell %d %s   ·   %d p"%[row[Pasture.GOODS_HELD],Pasture.GOODS[k],row[Pasture.GOODS_HELD]],301)
        choice("pen_view",a+Vector2(0,545),"See on farm",301)
        if plan_message!="":note(o+Vector2(340,626),plan_message,669,MINT,16)
        elif ready and k!=Pasture.BEE:note(o+Vector2(340,626),Pasture.FENCES[row[Pasture.FENCE]]+"    ·    Check water at dawn. Collect bedding under Soil.",664,MINT,16)

var sky_site:=false
var site_turn:=0
var site_roof:=0
var confirm_clear:=false

func site_overlay()->void:
    var k:=stock_kind
    var issue:=state.site_issue(k,plan_pin,site_turn)
    var losses:=state.to_clear(k,plan_pin,site_turn)
    var price:=Pasture.PRICES[site_roof] if state.mode==W.Mode.FARM else 0
    var logs:=Pasture.cost(k,fence_choice) if state.mode==W.Mode.FARM else 0
    var a:=Vector2(size.x*.5-518,24)
    plate(Rect2(a,Vector2(1036,99)))
    txt(a+Vector2(24,42),Pasture.HOMES[k]+"   ·   "+str(site_turn*90)+"°",27,SNOW,display)
    txt(a+Vector2(24,76),"%d logs   ·   %d p   ·   %d h   /   You have %d logs and %d p"%[logs,price,Pasture.hours(k,fence_choice),state.holding.logs,state.trade.pennies],17,PALE)
    choice("pen_roof",a+Vector2(510,27),Pasture.ROOFS[site_roof]+"   ·   "+str(price)+" p  ›",299,true)
    choice("front_back",a+Vector2(828,27),"Back",178)
    var b:=Vector2(size.x*.5-518,size.y-152)
    plate(Rect2(b,Vector2(1036,128)))
    var msg:="Select ground to move the outline. Arrows adjust the site. R turns the entrance."
    if pad_active:msg="Use the direction buttons below to shift the site. Shoulder buttons rotate it."
    if not losses.is_empty():
        var what:="1 plant" if losses.size()==1 else "%d plants"%losses.size()
        msg="Flashing red   ·   %s within 50 cm of the foundation will be cleared."%what
        for q:Vector2 in losses:
            var dot:=cam.unproject_position(V.point(q,.16))
            draw_arc(dot,15.,0,TAU,24,Color("ff5748"),3.,true)
    if issue!="":msg=issue
    if plan_message!="":msg=plan_message
    txt(b+Vector2(24,41),msg,19,BRASS if issue or not losses.is_empty() else MINT,bold)
    for j:int in 4:
        choice("pen_nudge"+str(j),b+Vector2(22+j*62,62),str(["←","↑","↓","→"][j]),55)
    choice("pen_left",b+Vector2(282,62),"↶   Turn left",156)
    choice("pen_right",b+Vector2(449,62),"Turn right   ↷",165)
    choice("pen_find",b+Vector2(625,62),"Find site",135)
    choice("pen_place",b+Vector2(771,62),"Confirm clearing" if confirm_clear else "Build & watch",243,issue=="")
    # The ring follows the real footprint on slopes. Arrow marks gate side.
    var origin:=cam.unproject_position(V.point(plan_pin,.23))
    var facing:=Vector2.DOWN.rotated(-Pasture.axis(site_turn))
    var tip:=cam.unproject_position(V.point(plan_pin+facing*(Pasture.span(k)+.54),.17))
    var v:=origin.direction_to(tip)
    draw_arc(tip,19,0,TAU,24,BRASS,3.,true)
    draw_colored_polygon(PackedVector2Array([tip+v*12,tip-v*8+v.orthogonal()*9,tip-v*8-v.orthogonal()*9]),BRASS)
