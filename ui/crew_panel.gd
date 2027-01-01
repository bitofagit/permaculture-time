extends "res://ui/soil_window.gd"
## A view of the existing work queue. The extra hand helps a lead worker.
## The morning rota is separate and never counts as a second live order.
var crew_open:=false
var crew_hand:=""

func crew_visible()->bool:
    return menu=="" and not clean and not readout and cam.kind!=Camera.Kind.LENS and not clock.confirm and not resting and not growing and not visit

func crew_lead()->int:
    if state.orders.is_empty():return 0
    if not clock.testing and cam.overhead():
        if state.live_actor:return state.live_actor
        if cam.on_field() and state.farmer_for_job():return 1
    return 2

func crew_order(code:int)->String:
    var tool:=W.order_tool(code)
    if tool==G.SPREAD:return "Spreading compost"
    if tool>=6:return "Planting "+G.cards[G.species(tool)].title.to_lower()
    if tool==4 and W.order_cell(code)>=V.COUNT:return "Rotavating wheat"
    return ["","Digging","Raking","Hoeing","Rotavating","Watering"][tool]

func crew_job(who:int)->String:
    var h:=state.holding
    var lead:=crew_lead()
    var work:=crew_order(state.orders[0]) if lead else ""
    var waiting:=clock.paused or clock.waiting or clock.reverse
    var resting_nell:=lead==2 and (not cam.overhead() or clock.testing) and state.stamina<state.common.cost(h)
    if who==3:
        if not h.worker:return "Invite or hire in People" if state.garden.rules.neighbours() else "Solo farm"
        if h.spirit<38:return "Taking a break"
        if state.common.breath<20:return "Catching breath"
        if lead and not waiting and not resting_nell:
            if state.duty:return "Helping · "+work
            return "Alongside "+("you" if lead==1 else "Nell")
        if h.tasks:
            for n:int in 4:
                var j:=(n+h.next_task)%4
                if h.tasks&(1<<j):return "On rota · "+h.JOBS[j]
        return "Available"
    if who==lead:
        if waiting:return "Queued · "+work
        if resting_nell:return "Catching breath"
        return work if state.duty else "To job · "+work
    if who==2:return "Resting" if state.stamina<100 else "Available"
    if crew_hand!="":return crew_hand
    if h.barrow.carried:return "Carrying a cabbage"
    if h.barrow.pushing:return "Pushing the barrow"
    if packet>=0 and not cam.overhead():return "Seeds · "+G.cards[packet].title
    if state.held and not cam.overhead():return W.TOOLS[state.held]+" in hand"
    if cam.overhead():return "Planning" if cam.kind==Camera.Kind.PLAN else "Surveying"
    return "Walking" if state.pace.length_squared()>.01 else "On foot"

func crew_row(p:Vector2,who:int,label:String,amount:int,tone:Color)->void:
    var active:=who==crew_lead()
    var colour:=tone if amount>=0 else MUTED
    var centre_at:=p+Vector2(19,26)
    draw_circle(centre_at,18.,NIGHT)
    draw_arc(centre_at,19.,0.,TAU,32,Color("46615a"),2.5,true)
    if amount>0:draw_arc(centre_at,19.,-PI*.5,TAU*amount*.01-PI*.5,40,colour,2.5,true)
    draw_circle(centre_at+Vector2.UP*4.,5.,colour)
    draw_arc(centre_at+Vector2.DOWN*10.,7.,PI,TAU,14,colour,4.,true)
    if who==1:
        draw_line(centre_at+Vector2(-9,-7),centre_at+Vector2(9,-7),colour,2.)
        draw_rect(Rect2(centre_at+Vector2(-5,-11),Vector2(10,4)),colour)
    var task:=crew_job(who)
    txt(p+Vector2(52,21),label,18,SNOW,bold,HORIZONTAL_ALIGNMENT_LEFT,206.)
    txt(p+Vector2(52,44),task,15 if task.length()>22 else 16,BRASS if active else PALE,ui,HORIZONTAL_ALIGNMENT_LEFT,216.)

func crew_panel()->void:
    if not crew_visible():return
    var h:=state.holding
    var plans:=cam.kind==Camera.Kind.PLAN and not plain
    var trial:=clock.testing and cam.overhead() and plain
    var near_heap:=cam.kind==Camera.Kind.WALK and state.player.distance_to(h.BIN)<4.3
    if not crew_open:
        var spot:=Rect2(28,139,114,38)
        if plans:spot=Rect2(177,134,85,33)
        elif trial:spot=Rect2(368,154,102,40)
        elif near_heap:spot=Rect2(384,150,110,38)
        button("crew_toggle",spot,"Crew   ›" if plans else "Crew   \\   ›",false,false,16)
        return
    var o:=Vector2(24.,139.)
    var manage:=not clock.testing and W.Ings.owns(state.player)
    var extent:=337. if manage else 288.
    var r:=Rect2(o,Vector2(306.,extent))
    # Cover world markers only within this tray. A click must never issue
    # a job underneath the roster or select a hidden marker.
    for id:String in hits.keys():
        if r.intersects(hits[id]):hits.erase(id)
    plate(r,16)
    txt(o+Vector2(19,35),"Crew",25,SNOW,display)
    var count:=state.orders.size()
    txt(o+Vector2(97,34),"%d queued"%count,16,BRASS,bold)
    button("crew_toggle",Rect2(o+Vector2(221,9),Vector2(75,35)),"Hide   ‹",false,false,16)
    var player_name:=farmers.names[farmers.active]
    crew_row(o+Vector2(19,56),1,player_name+"  ·  You",h.energy,BRASS)
    crew_row(o+Vector2(19,122),2,"Nell",state.stamina,MINT)
    var role:="WWOOFer" if h.worker==1 else ("Paid farmhand" if h.worker==2 else "Extra hand")
    crew_row(o+Vector2(19,188),3,role,state.common.breath if h.worker else -1,AMBER)
    for y:int in [114,180,246]:
        draw_line(o+Vector2(19,y),o+Vector2(287,y),Color("46615a"),1.)
    var summary:="No jobs queued" if not count else ("Paused   ·   Play to start" if clock.paused else "One job remaining")
    if count>1:summary="Next   ·   "+crew_order(state.orders[1])
    elif not count and h.worker and h.tasks:summary="Rota   ·   "+h.RESULTS[h.last_task]
    txt(o+Vector2(19,271),summary,16,MINT,ui,HORIZONTAL_ALIGNMENT_LEFT,268.)
    if manage:
        button("crew_people",Rect2(o+Vector2(16,284),Vector2(132,39)),"People",false,false,17)
        button("crew_rota",Rect2(o+Vector2(158,284),Vector2(132,39)),"Rota",false,false,17)
