extends "res://ui/inspection.gd"
## The same station cards serve the house and the overhead farm book.
const District:=preload("res://render_3d/district.gd")
const Deed:=preload("res://sim/beck.gd")
const HEADINGS:Array[String]=["The spare key","One more season","A parcel from the hills"]
const ORCHARD_POST:Array[String]=[
    "Son,\n\nThe deed’s in the biscuit tin. Mossbeck’s yours. I’ve gone to our Nell’s for a rest. I was opening the post at three in the morning, then opening it all again.\n\nKeep that little orchard I let you have. It’s the best bit of the place.\n\nDad",
    "Crown & Furrow sold Dad a new licence every spring. One sowing only. Every autumn the lorry took fewer sacks away.\n\nThen sickness took the whole dairy herd. The big field is worn thin. There’s too much nitrogen, old sprays in the soil and green scum on the beck.\n\nYou leave the renewal unsigned.",
    "Something lands in the damson tree. An owl, wearing two pairs of goggles.\n\n“Professor Lint. Flew down from the tops. These are yours.”\n\nThrough the brass lenses, a hundred little lights stir in the roots. The old spirits of this valley still remember how it grew.\n\n“Shall we start with your patch?”"]
const STATION_TASKS:Array[String]=["Make preserves","Balance the books","Pack seed kits","Build fruit crates","Farm & crew","Change clothes","Field repairs","Take a contract","Sleep until dawn","Study the water"]
const MEMORIES:Array[String]=[
    "Two mugs with a line scratched round each. Dad called that the treaty. Neither of you could have more cocoa than the other.",
    "Same acreage. 94 sacks, then 81, then 63. Under the seed licence Dad has written “Borrow till harvest” three years running. This year there’s just a question mark.",
    "Your old sign, in crayon. “My orchard. No tractors.” On the back, in Dad’s pencil, a careful list of everything you’d need to get started.",
    "The vice still grips half a hinge. A red envelope from Crown & Furrow props up the short leg. Further down the pile, the envelopes are still sealed.",
    "A card from Nell. “He slept through the night. Asked about your damsons over breakfast. I’ll bring him up for tea when he’s ready.”",
    "There’s a clean shirt on a hanger with the sale ticket still on. He bought it for the harvest dance. That was the week the last milk cheque bounced.",
    "A tag tied to the bell reads Daisy, last of forty. When sickness took the herd, Dad went out at milking time anyway. The dog went with him.",
    "A message for you from Nell. “Your dad rang me at four. Said he couldn’t see his way through the bills. We’re going to sit down and do one at a time.”",
    "The quilt is tucked tight. His slippers are downstairs under the accounts desk. There’s a note on the pillow. “Wake me up when you put the kettle on.”",
    "A watercolour of the beck, back when it ran clear. Your grandad has drawn a line of willows where the big field meets the water. Lint taps the page with one claw."]
var intro_leaf:=0
const Road:=preload("res://render_3d/rides.gd")
const Ings:=Road.I
const Kennel:=preload("res://render_3d/kennel.gd")
var kennel:Kennel
var rides:Road
const ParishBook:=preload("res://sim/neighbours.gd")
var course_stop:=-1
var rethink:=false
var speaker:=-1
var estate_tab:=0
var station:=-1
var message_line:=""
var trip:District
var return_to_desk:=false
var room_history:Array[int]=[]

func story_view()->void:
    var o:=(size*.5-Vector2(505,311)).round()
    plate(Rect2(o,Vector2(1010,622)))
    panel(Rect2(o+Vector2(23,23),Vector2(964,575)),LINEN,8,BRONZE)
    var left:=o+Vector2(60,0)
    txt(left+Vector2(0,78),"MOSSBECK     /     THE INHERITANCE      •      %02d  /  03"%(intro_leaf+1),15,WINE,caps)
    txt(left+Vector2(-2,141),HEADINGS[intro_leaf],43,INK,display)
    note(left+Vector2(0,196),ORCHARD_POST[intro_leaf],542,INK,20)
    var p:=o+Vector2(780,274)
    draw_circle(p,159.,INK)
    draw_arc(p,148.,0.,TAU,90,GILT,2.,true)
    for i:int in 32:
        var d:=Vector2.RIGHT.rotated(TAU*i/32.)
        draw_line(p+d*137,p+d*145,BRASS,1.5,true)
    if intro_leaf==0:
        draw_arc(p+Vector2(-46,-46),35.,0.,TAU,50,BRASS,13.,true)
        draw_arc(p+Vector2(-46,-46),23.,0.,TAU,50,GILT,3.,true)
        draw_line(p+Vector2(-23,-23),p+Vector2(75,75),BRASS,15.,true)
        for i:int in 2:draw_line(p+Vector2(70,70)-Vector2.ONE*21*i,p+Vector2(42,98)-Vector2.ONE*21*i,GILT,12.,true)
    elif intro_leaf==1:
        for i:int in 3:
            var q:=p+Vector2(-85+i*17,-62-i*10)
            panel(Rect2(q,Vector2(141,160)),SNOW,2,GILT)
            for k:int in 6:draw_line(q+Vector2(16,22+k*20),q+Vector2(117,22+k*20),BRONZE,1.6,true)
        draw_circle(p+Vector2(73,49),33.,WINE)
        centre(p+Vector2(73,59),"DUE",20,SNOW)
    else:
        draw_circle(p+Vector2(0,25),87.,BRONZE)
        for side:float in [-1.,1.]:
            var q:=p+Vector2(side*48,-19)
            draw_colored_polygon(PackedVector2Array([q+Vector2(side*51,-89),q+Vector2(side*42,20),q+Vector2(-side*37,-24)]),BRONZE)
            draw_circle(q,51.,GILT)
            draw_circle(q,45.,SNOW)
            draw_circle(q,39.,INK)
            draw_circle(q,24.,BRASS)
            draw_circle(q,16.,INK)
            draw_circle(q+Vector2(-6,-8),5.,SNOW)
        draw_colored_polygon(PackedVector2Array([p+Vector2(-14,18),p+Vector2(14,18),p+Vector2(0,45)]),AMBER)
    choice("front_back",o+Vector2(56,520),"Back",133)
    if intro_leaf<2:choice("story_skip",o+Vector2(203,520),"Skip to the farm",192)
    choice("story_next",o+Vector2(647,520),"Turn the page" if intro_leaf<2 else "Take the goggles",302,true)

func task_label(i:int)->String:
    if state.story.active:return STATION_TASKS[i]
    return ["Make preserves","Farm & crew","Take clover","Build fruit crates","Hearth & power","Change clothes","Animals","Village network","Sleep until dawn","Study the water"][i]

func next_task()->String:
    var b:=state.story
    if pad_active and not b.inspected:return "Choose Return to orchard. Aim at soil and hold "+bindings.cap(Bindings.WALK,JOY_BUTTON_RIGHT_STICK)+" to scan."
    if not b.inspected:return "Goggles G   ·   3 Nutrients   ·   Aim at orchard soil and hold E"
    if not b.sown:return "Plant in your patch   ·   Take white clover from the farm book"
    if b.share(floori(state.minute/1440.))==16 and b.arrears==0:return "Tea for two   ·   Read Nell’s new card on the settle"
    if b.income==0:return "Try a paid tractor job on the wireless"
    if b.start.has(-1):return "Take a seed kit to the lower fields"
    return "Watch the margins grow   ·   Next accounts at dawn"

func estate_button(id:String,p:Vector2,label:String,width:float,live:bool=true,hot:bool=false)->void:
    var usable:=live and not clock.testing
    button("estate_"+id,Rect2(p,Vector2(width,44)),label,usable and hot,not usable,17)
    if not usable:hits.erase("estate_"+id)

func estate_view()->void:
    var b:=state.story
    var day:=floori(state.minute/1440.)
    var o:=(size*.5-Vector2(547,343)).round()
    plate(Rect2(o,Vector2(1094,686)))
    txt(o+Vector2(40,48),"PERMACULTURE TIME     /     MOSSBECK FARM      •      "+W.stamp(state.minute),15,BRASS,caps)
    txt(o+Vector2(40,105),"The farm book",45,SNOW,display)
    var balance:="%d p in hand    ·    %d p owing"%[state.trade.pennies,b.arrears] if b.active else "%d p in hand    ·    %d crates"%[state.trade.pennies,b.crates]
    txt(o+Vector2(760,42),balance,16,BRASS,bold)
    choice("estate_rides",o+Vector2(600,55),"Rides & dogs",159,estate_tab==6)
    choice("estate_parish",o+Vector2(766,55),"Neighbours",159,estate_tab==7)
    choice("estate_map",o+Vector2(414,55),"Walking map",179,estate_tab==5)
    choice("estate_back",o+Vector2(935,55),"Back",118)
    var home:=Ings.owns(state.player)
    if not home:txt(o+Vector2(43,158),"Shared ground    /    Ask before you plant. Your farm management pages reopen on your land.",20,MINT)
    elif not b.active:
        estate_button("enter",o+Vector2(40,132),"Go to the longhouse",205,true,true)
        estate_button("network",o+Vector2(256,132),"Village network",177)
        estate_button("yard",o+Vector2(444,132),"Farm & crew",159)
        estate_button("pdc_visit",o+Vector2(614,132),"Rani’s PDC   ·   Tutorial",235,true,true)
    for i:int in 5:
        if not home or (not b.active and i!=4):continue
        var title:String=["Homestead","Accounts","Contracts","Land & water","Rooms"][i]
        choice("estate_tab"+str(i),o+Vector2(40+i*205,133),title,194,estate_tab==i)
    var p:=o+Vector2(43,221)
    if station>=0:
        station_card(p,day)
    elif estate_tab==10:wider_sheet(p)
    elif estate_tab==9:course_sheet(p)
    elif estate_tab==8:allotment_sheet(p)
    elif estate_tab==7:parish_sheet(p,day)
    elif estate_tab==6:ride_sheet(p)
    elif estate_tab==5:walking_sheet(p)
    elif estate_tab==0:
        txt(p,"From Professor Lint",29,BRASS,display)
        note(p+Vector2(0,42),next_task(),530,SNOW,21)
        note(p+Vector2(0,126),"Your patch is the little orchard by the apple tree. Scan the soil, then plant something in a gap. The co-op will help turn your seeds into field kits.",516,PALE,19)
        estate_button("patch",p+Vector2(0,236),"Return to orchard",236)
        estate_button("seed",p+Vector2(251,236),"Take white clover",246,true,true)
        txt(p+Vector2(559,0),"The long house",29,BRASS,display)
        note(p+Vector2(559,42),"Follow the cart lane east to the longhouse. At the milk stand, turn downhill for the lower fields.",429,PALE,20)
        estate_button("enter",p+Vector2(559,147),"Go to the longhouse",414,true,true)
        estate_button("yard",p+Vector2(559,202),"Farm & crew",201)
        estate_button("network",p+Vector2(771,202),"Village network",202)
        estate_button("atlas",p+Vector2(559,257),"Field atlas",201)
        estate_button("clothes",p+Vector2(771,257),"Wardrobe",202)
        txt(p+Vector2(0,351),"Stores     •     %d boards     /     %d empty crates     /     %d seed kits     /     %d apple preserves sold"%[b.timber,b.crates,b.bundles,b.sold],19,MINT)
    elif estate_tab==1:
        var rows:Array[String]=["Inherited bills","Gross contract pay","Fuel deducted","Co-op shares","Bills paid, including upkeep"]
        var cash:Array[int]=[54,b.income,b.fuel,b.dividend,b.payments]
        for i:int in 5:
            txt(p+Vector2(0,i*53+8),rows[i],20,PALE)
            txt(p+Vector2(382,i*53+8),str(cash[i])+" p",20,BRASS,bold)
            draw_line(p+Vector2(0,i*53+22),p+Vector2(456,i*53+22),BRONZE,1.)
        txt(p+Vector2(515,8),"Every four weeks",28,SNOW,display)
        note(p+Vector2(515,54),"Upkeep costs 8 p. Each field brings in 4 p per cycle once it’s had 28 days to establish. Unpaid bills stop at 96 p. You’ll always keep the farm.",460,PALE,19)
        txt(p+Vector2(515,203),"Next in %d days    •    %d p due in shares"%[b.due-day,b.share(b.due)],18,MINT)
        var pay:=mini(b.arrears,state.trade.pennies)
        estate_button("pay",p+Vector2(0,296),"Pay %d p towards arrears"%mini(10,pay),333,pay>0,true)
        estate_button("clear",p+Vector2(353,296),"Pay as much as possible   ·   %d p"%pay,353,pay>0)
    elif estate_tab==2:
        for i:int in 3:
            var q:=p+Vector2(0,106*i)
            txt(q+Vector2(0,14),Deed.WORK[i],26,SNOW,display)
            txt(q+Vector2(0,49),"Fee %d p    −    fuel %d p     •     Take home %d p and a board"%[Deed.GROSS[i],Deed.FUEL[i],Deed.GROSS[i]-Deed.FUEL[i]],19,PALE)
            var ready:=b.ready(i,day,state.trade.pennies)
            var label:="Drive tractor" if not b.passes[i] else "Resume   ·   %d / 6"%b.passes[i]
            estate_button("job"+str(i),q+Vector2(715,0),label if ready else "In %d days"%(b.orders[i]-day),252,ready,true)
        txt(p+Vector2(0,351),"The mill renews each job after seven days. Finish all six markers to get paid.",18,MINT)
    elif estate_tab==3:
        txt(p,"Surplus N   %d     /     Spray legacy   %d     /     Beck stress   %d     •     Lower is better"%[b.nitrogen,b.residues,b.pressure],19,BRASS,bold)
        for i:int in 4:
            var q:=p+Vector2(0,40+i*74)
            txt(q+Vector2(0,12),Deed.FIELDS[i]+"    ·    "+Deed.FIX[i],21,SNOW,bold)
            txt(q+Vector2(0,41),Deed.WHY[i],17,PALE)
            var label:="Drive   ·   %d p + kit"%b.price(i)
            if b.start[i]>=0:label="Established" if b.progress(i,day)>=1. else "%d / 28 days"%(day-b.start[i])
            estate_button("job"+str(i+3),q+Vector2(721,0),label,244,b.ready(i+3,day,state.trade.pennies),true)
        var hint:="You have %d kits. Make more at the seed trays. These are game indices."%b.bundles if b.inspected and b.sown else "First scan nutrients and plant in the orchard. See Homestead."
        txt(p+Vector2(0,356),hint,17,MINT)
        estate_button("job7",p+Vector2(721,322),"Go to lower fields",244)
    elif estate_tab==4:
        for i:int in 10:
            var q:=p+Vector2(505*(i%2),floori(i/2.)*68.-16)
            var tag:="  •" if b.pages&(1<<i) else ""
            var place:String=District.Rooms[District.RoomOf[i]]
            button("estate_at"+str(i),Rect2(q,Vector2(268,47)),place+"   /   "+District.At[i]+tag,false,false,16)
            txt(q+Vector2(282,30),task_label(i),17,PALE)
        var footer:="A brass dot marks a keepsake you’ve read. Use Homestead to walk inside." if b.active else "The inheritance, family letters and lower valley contracts are part of Inheritance."
        txt(p+Vector2(0,354),footer,17,MINT)
    var status:="Forecast only    •    Return to the present to run the farm." if clock.testing else message_line
    if status=="" and pad_active:status=back_label()+"   Back     /     "+accept_label()+"   Select     /     Use the shoulders to change tabs"
    if status=="":status="Q   Back     /     F10   Close farm book     /     All rooms are also available from above"
    txt(o+Vector2(43,646),status,17,BRASS)

# The same folio opens from a doorstep and the walking map. Only an
# in-person conversation shows actions, and the simulation checks again.
func parish_sheet(p:Vector2,day:int)->void:
    var book:=state.parish
    var next:=book.need(day)
    txt(p,"Around the parish",26,SNOW,display)
    txt(p+Vector2(254,0),"•  Met in person",16,MINT)
    var order:=[12,0,1,2,3,4,5,6,7,8,9,10,11]
    for j:int in order.size():
        var k:int=order[j]
        var here:=p+Vector2(198*(j%2),19.+floorf(j/2.)*51.)
        var label:=("•  " if book.heard(k) else "")+ParishBook.PLACES[k]
        if k==ParishBook.ORCHARD:label="Pear Tree  ·  PDC"
        estate_button("call_"+str(k),here,label,189,true,next==k or k==ParishBook.ORCHARD)
    estate_button("allotments",p+Vector2(198,325),"Thimble End plots",189,true,true)
    var o:=p+Vector2(414,-24)
    panel(Rect2(o,Vector2(579,267)),LINEN,8,GILT)
    var rani:=speaker==ParishBook.ORCHARD and ParishBook.near(state.player)==speaker and book.heard(speaker)
    txt(o+Vector2(22,34),"Permaculture Design Course" if rani else book.title(day),27,WINE,display)
    draw_line(o+Vector2(22,47),o+Vector2(556,47),GILT,1.)
    var there:=ParishBook.near(state.player)
    var live:=speaker>=0 and there==speaker and book.heard(speaker)
    var voice:="Letter from Edie"
    var words:="Spindle Dairy has had a bovine TB breakdown. Len’s neighbours want a badger cull. Hear the farmers, the vet, the doctor and Lint before we meet by the chapel. Come with a plan to keep the badgers safe."
    if book.future:words=book.outcome(day)
    elif book.second(day):words="In our story a UN fund wants to buy two disused farms for a bigger reserve. Should we bring wolves back to the moor? Talk to Gran, Kit, Asha and the warden. Look at the young birches."
    elif book.badgers:words=book.voice(ParishBook.MEETING,day)
    if live:
        voice=ParishBook.WHO[speaker]
        words=book.voice(speaker,day)
    if rani:words=ParishBook.INTRO if not book.enrolled else "The gate’s always open. Follow the numbered boards round the garden. You can look back through any field notes you’ve collected."
    txt(o+Vector2(22,75),voice,19,WINE,bold)
    note(o+Vector2(22,107),words,534,INK,19)
    txt(o+Vector2(22,245),("Pear Tree Croft    /    %d of 6 field notes"%book.course) if rani else book.next_step(day),18,WINE,bold)
    var a:=o+Vector2(0,282)
    if live and speaker==ParishBook.MEETING and next==ParishBook.MEETING:
        if not book.badgers:
            estate_button("vote1",a,"Offer timber for more feed space    •    1 log",577,state.holding.logs>0,true)
            estate_button("vote2",a+Vector2(0,54),"Host a fundraiser for a badger vaccination team",577,true,true)
        else:
            estate_button("vote1",a,"Study wolves first",213)
            estate_button("vote2",a+Vector2(220,0),"Ranger cull & shared venison",357)
            estate_button("vote3",a+Vector2(0,54),"Protect young trees and leave the deer free",577)
    elif rani:
        estate_button("pdc_join",a,"Join Rani’s course" if not book.enrolled else ("Return to the path" if book.course<6 else "Walk the forest again"),577,true,true)
        if book.course>0:estate_button("pdc_notes",a+Vector2(0,54),"Read your field notes",577)
    elif live and speaker==ParishBook.HOME:
        estate_button("bedding",a,"Cart a pair of bedding sacks to the heap",577,book.muck_day!=day,true)
        txt(a+Vector2(0,81),"One load per day    /    Use in Farm & crew",18,PALE)
    elif live and speaker==ParishBook.BANK and not book.helped:
        estate_button("lend",a,"Lend Fay the seed drill after work",577,true,true)
    elif live and speaker==ParishBook.GRAN and book.meals:
        estate_button("stew",a,"Share venison stew    /    %d meals left"%book.meals,577,true,true)
    else:
        var line:="Pick a place to visit. Walk up and press "+(jump_label() if pad_active else "E")+" to talk."
        if book.badgers and not book.second(day):line="The cull proposal is off. Sleep or let a day pass."
        if book.future==2 and book.meals:line="Gran has stew on the hob. Drop in for a bowl."
        note(a+Vector2(0,23),line,570,MINT,18)
        if live:estate_button("leavevisit",a+Vector2(0,54),"Back to the valley",225)

func station_card(p:Vector2,day:int)->void:
    var b:=state.story
    var i:=station
    var loc:String=District.Rooms[District.RoomOf[i]]
    txt(p,loc+"    /    "+District.At[i],29,SNOW,display)
    panel(Rect2(p+Vector2(0,26),Vector2(553,267)),LINEN,8,GILT)
    var memory:String=MEMORIES[i]
    if not b.active:
        memory="On this farm you can use the rooms in person or run the homestead from above. The same supplies are available in both views."
    if i==4 and b.arrears==0 and b.share(day)==16:
        memory="The postmark is yesterday’s. “Son, I could hear the beck from Nell’s lane. I’m coming for tea on Sunday, if you’ll have me. I’ve had an idea for your orchard. May I borrow a pencil? Love, Dad.”"
    txt(p+Vector2(28,75),"FOUND AT MOSSBECK    /    %02d"%(i+1),15,WINE,caps)
    note(p+Vector2(28,117),memory,492,INK,21)
    var q:=p+Vector2(587,48)
    var action_id:String=["cook","tab1","pack","build","yard","clothes","tab3","tab2","sleep","atlas"][i]
    var hint:String=[
        "Stew one basket apple and send the preserve in a crate to the village for 9 p.",
        "See what’s owed, what the mill pays and when your next co-op share arrives.",
        "Pack one crate with local seed for two field kits. Scan and sow in the orchard first.",
        "Saw a board into two light fruit crates. Earn boards on the tractor or cut a farm log into boards.",
        "Manage animals, staff, pasture, power and construction around the farm.",
        "Change your clothes or pick another saved farmer.",
        "Compare the health of the four fields and the beck. Take a seed kit out on the tractor.",
        "The valley co-op needs a driver. Choose a job and see what you’ll earn after fuel.",
        "Leave the house and let the night pass. The sun will soon be over the hill.",
        "Trace water through the farm and check the stores. Study this atlas once to earn two more hours."][i]
    var apples:=state.garden.basket[state.garden.ids["apple"]]
    var detail:=""
    var ready:=true
    match i:
        0:
            detail="%d apples    /    %d crates"%[apples,b.crates]
            ready=apples>0 and b.crates>0
        2:
            detail="%d crates    /    %d kits"%[b.crates,b.bundles]
            ready=b.inspected and b.sown and b.crates>0
        3:
            detail="%d boards    /    %d logs"%[b.timber,state.holding.logs]
            ready=b.timber>0
        7:if b.active:estate_button("network",q+Vector2(0,206),"Village network",372)
    note(q,hint,374,PALE,19)
    txt(q+Vector2(0,124),detail,18,MINT)
    if not b.active and i in [1,2,4,6,7]:
        action_id=["","yard","seed","","power","","animals","network"][i]
        hint=["","Manage the homestead, staff and construction.","Take a packet of white clover and choose a gap in the garden.","","Check your battery and see to the fire.","","Visit livestock, feeding and bedding controls.","Call the neighbours on the village network."][i]
        detail=""
        ready=true
    if b.active and i in [1,6,7]:choice("estate_"+action_id,q+Vector2(0,151),task_label(i),372,true)
    else:estate_button(action_id,q+Vector2(0,151),task_label(i),372,ready,true)
    if i==3:estate_button("saw",q+Vector2(0,206),"Saw one log into two boards",372,state.holding.logs>0)
    if i==2 and b.active:estate_button("seed",q+Vector2(0,206),"Take white clover to the orchard",372)
    if i==4:estate_button("network",q+Vector2(0,206),"Village network",372)
    if i==8:estate_button("clothes",q+Vector2(0,206),"Change clothes",372)
    if trip:choice("estate_walk",p+Vector2(0,317),"Keep walking",234)
    else:estate_button("enter",p+Vector2(0,317),"Enter the house",234)

func district_view()->void:
    var h:=trip
    var p:=Vector2(size.x*.5,size.y)
    var back:=cap(JOY_BUTTON_B) if pad_active else "Q"
    var view:=cap(JOY_BUTTON_X) if pad_active else "V"
    var go:=cap(JOY_BUTTON_A) if pad_active else "E"
    var reset:=cap(JOY_BUTTON_Y) if pad_active else "R"
    var move:="Left stick" if pad_active else "WASD"
    var title:=""
    var tip:=""
    title=Deed.WORK[h.field_job] if h.field_job<3 else Deed.FIX[h.field_job-3]
    tip=move+"   Drive      "+reset+"   Line up      "+view+"   View      "+back+"   Farm book"
    if not h.finished:
        var msg:="Take the wheel" if h.follow_pass else "Follow route"
        plate(Rect2(p+Vector2(-158,-156),Vector2(316,51)))
        centre(p+Vector2(0,-123),go+"    "+msg,18,BRASS)
    if h.finished:
        tip=h.result+"      "+back+"   Farm book"
    else:
        var towards:=h.track[h.stage]-h.point
        var direction:=towards.normalized().rotated(0. if h.alternate else h.yaw+h.orbit)
        var c:=Vector2(size.x-109,103)
        plate(Rect2(c-Vector2(80,78),Vector2(160,171)))
        draw_arc(c,49,0,TAU,48,GILT,2.)
        var arrow:=c+direction*38.
        draw_colored_polygon(PackedVector2Array([arrow,arrow-direction.rotated(.46)*37,arrow-direction.rotated(-.46)*37]),BRASS)
        centre(c+Vector2(0,76),"%d m   •   %d / 6"%[roundi(towards.length()),h.stage],18,SNOW)
        if h.alternate:
            var curve:=PackedVector2Array()
            for pt:Vector2 in h.track:curve.append(h.eye.unproject_position(h.to_global(Vector3(pt.x,.35,pt.y))))
            draw_polyline(curve,Color("FFE39998"),3.,true)
    plate(Rect2(Vector2(30,30),Vector2(393,89)))
    txt(Vector2(54,61),"MOSSBECK    /    "+"LOWER VALLEY",14,BRASS,caps)
    txt(Vector2(52,97),title,27,SNOW,display)
    plate(Rect2(p+Vector2(-381,-92),Vector2(762,58)))
    txt(p+Vector2(-375,-55),tip,19,SNOW,bold,HORIZONTAL_ALIGNMENT_CENTER,750)

# North up. The map is a diagram of the footpaths, not an image of the
# current viewport. The red arrow is always the real player's position.
const Site:=V.Reach
var goal_pin:=-1
func chart_point(sheet:Vector2,q:Vector2)->Vector2:
    return sheet+Vector2(112,63)-q*.78

func wider_sheet(p:Vector2)->void:
    var a:=p+Vector2(0,-16)
    panel(Rect2(a,Vector2(413,394)),LINEN,8,GILT)
    var plan:=Rect2(a+Vector2(18,12),Vector2(370,370))
    draw_texture_rect(preload("res://art/parish_relief.png"),plan,false)
    var scale_m:=plan.size.x/(Site.T.LIMIT*2.)
    var route:=PackedVector2Array()
    var low:=PackedVector2Array()
    for z:int in range(int(Site.MIN.y),int(Site.MAX.y)+1,8):
        route.append(plan.position+(Site.MAX-Vector2(Ings.Canal.centre(z),z))*scale_m)
        low.append(plan.position+(Site.MAX-Vector2(Site.ORIGIN.x+Site.T.channel(z-Site.ORIGIN.y),z))*scale_m)
    draw_polyline(low,Color("64979D"),1.7,true)
    draw_polyline(route,Color("205460"),5.,true)
    draw_polyline(route,Color("79C0BD"),2.4,true)
    var b:=a+Vector2(449,25)
    txt(b,"The wider parish",30,BRASS,display)
    txt(b+Vector2(0,34),"Choose a place to visit on foot.",18,PALE)
    for i:int in Ings.Canal.SITES.size():
        var q:=Ings.Canal.SITES[i]
        var spot:=plan.position+(Site.MAX-q)*scale_m
        var at:=spot
        if i==0:at+=Vector2(21,0)
        if i==1:at+=Vector2(15,15)
        if i==7:at+=Vector2(-22,3)
        if i==4:at+=Vector2(0,-12)
        if i==3:at+=Vector2(0,8)
        if at!=spot:draw_line(spot,at,INK,1.8,true)
        draw_circle(at,10.1,WINE)
        centre(at+Vector2(0,5),str(i+1),14,SNOW)
        var row:=b+Vector2((i%2)*279,55+floori(i*.5)*54)
        estate_button("wider_"+str(i),row,"%d    %s"%[i+1,Ings.Canal.NAMES[i]],263,true,i==1)
    var here:=plan.position+(Site.MAX-state.player)*scale_m
    draw_circle(here,5.1,INK)
    draw_circle(here,3.75,Color("FFDD70"))
    note(b+Vector2(0,291),"Look for starlings over Curlew Moss at dusk. From the wharf, walk north to the aqueduct. M opens the survey.",530,MINT,18)

func walking_sheet(p:Vector2)->void:
    var sheet:=p+Vector2(0,-20)
    var paper:=Rect2(sheet,Vector2(512,406))
    var ink:=Color("33483A")
    var brick:=Color("984829")
    draw_rect(paper,Color("E7D6A7"))
    draw_rect(paper.grow(-7.),Color("967845"),false,1.5)
    for i:int in 28:
        var line:=PackedVector2Array()
        for j:int in 47:
            var x:=j*10.+19
            var y:=22.+i*13.+6.*sin(.056*x+i*.45)+4.*sin(.09*x-i*.3)
            line.append(sheet+Vector2(x,y))
        draw_polyline(line,Color("98623130"),1.,true)
    for i:int in 4:
        var a:=Site.FIELDS+District.LANDS[i]
        var field:=Rect2(chart_point(sheet,a+Vector2(36,40)),Vector2(56.16,62.4))
        var level:=state.story.progress(i,floori(state.minute/1440.))
        draw_rect(field,Color("BF8656").lerp(Color("7A9848"),level))
        draw_rect(field,ink,false,1.)
        for j:int in 6:draw_line(field.position+Vector2(j*9+5,1),field.position+Vector2(j*9+5,63),Color("FEF9C444"),2.)
    var blue:=Color("427E80")
    for path:Array in [[Vector2(3,41),Vector2(6,-262),Vector2(-295,-262)],[Vector2(-292,36),Vector2(-296,-200),Vector2(-290,-393)],[Vector2(0,28),Site.HOUSE],[Site.CORNER,Vector2(-45,-28),Vector2(-81,-70),Vector2(-81,-254),Vector2(-161,-254),Vector2(-161,-275),Site.PLACES[7],Site.PLACES[6],Site.PLACES[8]],[Vector2(-81,-64),Site.BRIDGE,Vector2(60,-64),Site.RUIN],[Vector2(0,19),Vector2(-15,-40),Vector2(-5,-64),Site.MILL]]:
        var points:=PackedVector2Array()
        for point_in:Vector2 in path:points.append(chart_point(sheet,point_in))
        if path.size()==3:draw_polyline(points,blue,5.,true)
        else:
            draw_polyline(points,ink,4.5,true)
            draw_polyline(points,Color("FFEDC1"),2.4,true)
    for i:int in 64:
        var v:=sheet+Vector2(280.+sin(i*1.9)*63.,133.+i*2.45)
        if i%3==0:v=sheet+Vector2(145.+i*3.1,338.+cos(i*2.1)*22.)
        var leaf:=Color("698154") if i%2 else Color("406340")
        draw_colored_polygon(PackedVector2Array([v+Vector2(0,-11),v+Vector2(-5,1),v+Vector2(5,1)]),leaf)
        draw_line(v+Vector2(0,-3),v+Vector2(0,5),ink,1.)
    centre(sheet+Vector2(306,46),"Mossbeck",31,ink,display)
    centre(sheet+Vector2(305,73),"PARISH FOOTPATHS",14,brick,caps)
    centre(sheet+Vector2(194,255),"Low fields",16,ink)
    centre(sheet+Vector2(306,177),"Birch Wood",17,ink,display)
    var pole:=sheet+Vector2(463,62)
    draw_circle(pole,22.,ink,false,1.5,true)
    draw_colored_polygon(PackedVector2Array([pole+Vector2(0,-21),pole+Vector2(-6,12),pole+Vector2(0,6),pole+Vector2(6,12)]),brick)
    centre(pole+Vector2(0,-25),"N",15,ink)
    var rule:=sheet+Vector2(23,375)
    draw_line(rule,rule+Vector2(78,0),ink,3.)
    centre(rule+Vector2(40,-8),"100 m",15,ink)
    for i:int in Site.PLACES.size():
        var real:=chart_point(sheet,Site.PLACES[i])
        var a:=real
        if i==4:
            a+=Vector2(13,6)
            draw_line(real,a,ink,1.8)
        draw_circle(a,11.,brick if goal_pin==i else ink,true,-1.,true)
        centre(a+Vector2(0,5),str(i+1),15,SNOW)
    var here:=chart_point(sheet,state.player)
    var dot:=here.clamp(sheet+Vector2.ONE*12.,paper.end-Vector2.ONE*12.)
    var dir:=-cam.forward() if here==dot else dot.direction_to(here)
    draw_circle(dot,7.,Color("FCE739"))
    draw_colored_polygon(PackedVector2Array([dot+dir*17.,dot-dir*5.+dir.orthogonal()*6.,dot-dir*5.-dir.orthogonal()*6.]),Color("C13325"))
    var list:=p+Vector2(548,0)
    txt(list,"Set a bearing",25,BRASS,display)
    choice("estate_wider",list+Vector2(210,-32),"Wider parish",229,true)
    for i:int in Site.PLACES.size():
        var q:=Site.PLACES[i]-state.player
        var y:=list+Vector2(0,14+i*32)
        button("estate_pin"+str(i),Rect2(y,Vector2(243,30)),str(i+1)+"    "+Site.LABELS[i],goal_pin==i,false,16)
        txt(y+Vector2(263,23),"%s    %d m"%[Site.T.bearing(q),roundi(q.length())],17,PALE)
    if state.story.active and state.story.next_sample()>=0:
        button("estate_beck_walk",Rect2(list+Vector2(0,340),Vector2(429,37)),"Beck walk    •    %d / 4 notes    •    Earn a seed kit"%state.story.count_notes(),true,false,16)
    else:txt(list+Vector2(0,361),"Choose the same place again to clear the pin.",16,MINT)

func wayfinding()->void:
    var walk:=goal_pin== -2 and state.story.active and state.story.next_sample()>=0
    if goal_pin<0 and not walk:return
    var target:=state.story.next_sample() if walk else goal_pin
    var v:=(Deed.TESTS[target] if walk else Site.PLACES[target])-state.player
    var place:=(str(state.story.count_notes()+1)+"/4   "+Deed.SURVEY[target]) if walk else Site.LABELS[target]
    var a:=Vector2(size.x*.5,161.)
    var label:=place+"   ·   "+("%d m   %s"%[roundi(v.length()),Site.T.bearing(v)] if v.length()>4. else "Arrived")
    var width:=bold.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+78.
    var start:=a-Vector2(width*.5,19.)
    panel(Rect2(start,Vector2(width,38)),NIGHT,18)
    var dir:=Vector2(v.dot(cam.right()),-v.dot(cam.forward())).normalized()
    var at:=start+Vector2(23,19)
    draw_circle(at,13.,BRASS,false,1.3,true)
    if v.length()>4.:
        draw_colored_polygon(PackedVector2Array([at+dir*11.,at-dir*6.+dir.orthogonal()*6.,at-dir*3.,at-dir*6.-dir.orthogonal()*6.]),BRASS)
    else:draw_circle(at,6.,MINT)
    txt(start+Vector2(46,25),label,17,SNOW,bold)

var last_deed:=-1
var deed_left:=0.
var civic_title:=""
var civic_line:=""
var civic_left:=0.

func boundary_tick(dt:float)->void:
    var on_land:=int(Ings.owns(state.player))
    if rides.bus.riding:deed_left=0.
    elif last_deed>=0 and last_deed!=on_land and menu in ["","Riding"]:deed_left=2.8
    last_deed=on_land
    deed_left=maxf(0.,deed_left-dt)
    civic_left=maxf(0.,civic_left-dt)

func neighbour(title:String,line:String)->void:
    civic_title=title
    civic_line=line
    civic_left=7.

func boundary_view()->void:
    if deed_left>0. and cam.kind!=Camera.Kind.LENS and not (menu=="Riding" and rides.cup.running):
        var a:=minf(1.,deed_left*2.)
        var o:=Vector2(size.x-365.,352. if menu=="" else 260.)
        draw_rect(Rect2(o,Vector2(302,36)),Color(INK,.83*a))
        draw_line(o,o+Vector2(302,0),Color(BRASS,a),2.)
        txt(o+Vector2(18,24),"Home   /   Mossbeck Farm" if last_deed else "Leaving Mossbeck Farm",18,Color(SNOW,a),bold)
    if menu!="" or cam.overhead() or not Ings.town(state.player):return
    route_map(Vector2(size.x-171.,233.),1.28,cam.yaw)
    if state.player.distance_to(Ings.CHAPEL)<10. and not state.ings.all_fit():
        var info:="Pan lid swap    /    Pick up a spare lid" if state.ings.lids[3]==0 else "In hand    /    %d cm lid"%state.ings.lids[3]
        var corner:=Vector2(30.,size.y-254.)
        plate(Rect2(corner,Vector2(356,52)))
        txt(corner+Vector2(15,33),info,18,BRASS,bold)
    if civic_left>0.:
        var o:=Vector2((size.x-540.)*.5,210.)
        plate(Rect2(o,Vector2(540,118)),12)
        txt(o+Vector2(20,30),civic_title,21,BRASS,bold)
        note(o+Vector2(20,57),civic_line,500.,SNOW,18)

func ride_sheet(p:Vector2)->void:
    txt(p,"Down to the Ings",30,SNOW,display)
    txt(p+Vector2(367,-4),"Come straight to a parked ride, or approach it on foot.",18,MINT)
    var tips:Array[String]=["Canter up to a wall and jump.","Line up the bales. Keep your speed.","Cut wheat. Earn a penny per 20 strips.","Drill cover into the stubble to heal soil."]
    for i:int in 4:
        var q:=p+Vector2(507*(i%2),25+floorf(i/2.)*86)
        var offer:="Ride "+Ings.NAMES[i]
        if i==Ings.QUAD and state.trailer.lost:
            offer="Recover quad"
            tips[i]="Tow back to the farm with your load."
        estate_button("ride_"+str(i),q,offer,210,true,true)
        note(q+Vector2(225,16),tips[i],240.,PALE,17)
    var b:=state.ings
    estate_button("chase",p+Vector2(0,314),"Pip’s rat run    •    %d wins"%b.wins,306,Ings.owns(state.player),true)
    estate_button("dogs",p+Vector2(319,314),"Pip    /    "+("Send home" if b.dogs else "Call to heel"),218)
    estate_button("soilbig",p+Vector2(555,314),"Walk to Big Field",205,Ings.owns(state.player))
    estate_button("soilwheat",p+Vector2(769,314),"Walk to wheat",205,Ings.owns(state.player))
    txt(p+Vector2(0,212),"Wheat cut  %d / 720     ·     Cover  %d     ·     Soil  %d / 100     ·     Miller’s Run   %s"%[b.cut,b.sown,b.quality(state.day()),"no lap yet" if b.best==0 else "%.2f s"%(b.best*.01)],18,BRASS,bold)
    estate_button("townwalk",p+Vector2(0,242),Ings.GROUP_NAME+"   %d/8"%b.count_plots(),306)
    estate_button("chapel",p+Vector2(319,242),"Old Chapel    /    Swap",218)
    estate_button("cup",p+Vector2(555,242),"Bea’s dare",205,not state.trailer.lost,true)
    note(p+Vector2(780,257),"Golf course   /   2 laps\n"+("Win a veg box" if not b.cup_best else "Best %.2f s  ·  %d wins"%[b.cup_best*.01,b.cup_wins]),217.,MINT,16)

# Ground-locked strip map, +Z north. The gold arrow is the player.
func route_map(o:Vector2,zoom:float,bearing:float)->void:
    draw_circle(o,85.,Color("15221fd9"),true,-1.,true)
    draw_arc(o,84.,0,TAU,72,BRASS,1.6,true)
    var flip:=Vector2(-1,-1)*zoom
    var pos:=state.player
    # Keep the parish map north-up. Draw only segments inside the bezel.
    if not rides.cup.running:
        # Draw only the part of each street inside the brass bezel.
        for l:Vector4 in Ings.Streets.RUNS:
            var a:=(Vector2(l.x,l.y)-pos)*flip
            var b:=(Vector2(l.z,l.w)-pos)*flip
            var d:=a.direction_to(b)
            var foot:=-a.dot(d)
            var mid:=a+d*foot
            if mid.length_squared()>=78.*78.:continue
            var span:=sqrt(78.*78.-mid.length_squared())
            var start:=maxf(0.,foot-span)
            var end:=minf(a.distance_to(b),foot+span)
            if start<end:draw_line(o+a+d*start,o+a+d*end,Color("8B8C7E"),3.,true)
        if pos.distance_squared_to(W.Lots.CENTRE)<85.*85.:
            var gate:=(W.Lots.GATE-pos)*flip
            if gate.length()<74.:draw_circle(o+gate,4.,MINT,false,1.7,true)
            if pos.distance_squared_to(W.Lots.CENTRE)<23.*23.:
                for i:int in W.Lots.SITE.size():
                    var dot:=o+(W.Lots.point(i)-pos)*flip
                    draw_circle(dot,1.8,BRASS if state.lots.next()==i else MINT)
                    if state.lots.next()==i:draw_circle(dot,4.7,BRASS,false,1.2,true)
        for i:int in ParishBook.AT.size():
            var mark:=(ParishBook.AT[i]-pos)*flip
            if mark.length()<75.:draw_circle(o+mark,3.6,BRASS if state.parish.need(state.day())==i else Color("C78D65"))
        var road:=rides.bus.route
        for j:int in range(0,ceili(road.length),6):
            var a:=(road.at(j)-pos)*flip
            var b:=(road.at(j+6)-pos)*flip
            if maxf(a.length(),b.length())<81.:draw_line(o+a,o+b,Color("827353"),2.,true)
        for stop:Vector2 in Ings.Road.STOPS:
            var at:=(stop-pos)*flip
            if at.length()<75.:
                draw_circle(o+at,8.,Color("ab462c"))
                txt(o+at+Vector2(-4,5),"6",13,SNOW,bold)
    for i:int in Ings.PATCHES.size():
        var q:=(Ings.PATCHES[i]-pos)*flip
        if q.length()<78:draw_circle(o+q,4.,MINT if not state.ings.plots&(1<<i) else BRONZE)
    var hall:=(Ings.CHAPEL-pos)*flip
    if hall.length()<76:draw_rect(Rect2(o+hall-Vector2(5,5),Vector2(10,10)),BRASS,false,2.)
    var guide:=(Ings.GROUP-pos)*flip
    if guide.length()<78:draw_circle(o+guide,5.,BRASS)
    for i:int in 4:
        var q:=(Ings.FEET[i]-pos)*flip
        if q.length()<72:draw_line(o+q,o+q+Ings.DIR[i]*flip*7.,Color("f18c52"),4.)
        q=(state.ings.parks[i]-pos)*flip
        if q.length()<80 and i!=rides.id:draw_circle(o+q,3.,SNOW)
    if not rides.cup.running:
        var cart:=(state.trailer.axle-pos)*flip
        if not state.trailer.hitched:draw_rect(Rect2(o+cart.limit_length(75.)-Vector2(4,4),Vector2(8,8)),BRASS,false,2.)
        for crossing:Vector2 in Road.R.crossings():
            var ford:=(crossing-pos)*flip
            if ford.length()>78.:continue
            draw_circle(o+ford,5.,Color("65CFE4"),false,1.8,true)
            draw_line(o+ford-Vector2(3,0),o+ford+Vector2(3,0),SNOW,1.5)
    if rides.step>=0:
        var goal:=(Ings.LOOP[rides.step]-pos)*flip
        draw_circle(o+goal.limit_length(74),6.,Color("ff9b48"))
    if rides.id==Ings.QUAD:
        var cup:=rides.cup
        var track:=cup.map
        if pos.distance_to(Ings.Links.TEE)<265.:
            for j:int in range(0,track.points.size()-2,2):
                var a:=(track.points[j]-pos)*flip
                var b:=(track.points[j+2]-pos)*flip
                if maxf(a.length(),b.length())<81.:draw_line(o+a,o+b,Color("c2cd88"),3.,true)
            for jump:Vector2 in Ings.Links.LIPS:
                var ramp:=(jump-pos)*flip
                if ramp.length()<76.:draw_circle(o+ramp,3.4,BRASS)
        if cup.running:
            for j:int in cup.FIELD:
                var bike:=(cup.riders[j]-pos)*flip
                if bike.length()<79.:draw_circle(o+bike,4.,Color(cup.COATS[j]))
            draw_circle(o+((cup.target()-pos)*flip).limit_length(75.),6.,Color("ffba3f"))
        elif rides.step<0:
            var tee:=(Ings.Road.MEET-pos)*flip
            if tee.length()<155.:draw_circle(o+tee.limit_length(76.),5.,MINT)
    var ahead:=Vector2(sin(bearing),cos(bearing))
    var side:=ahead.orthogonal()*6.
    draw_colored_polygon(PackedVector2Array([o+ahead*12.,o-ahead*6.+side,o-ahead*3.,o-ahead*6.-side]),SNOW)
    txt(o+Vector2(-6,-91),"N",15,BRASS,bold)

func putting_view()->void:
    var g:=rides.golf
    var o:=Vector2((size.x-580.)*.5,size.y-146.)
    var key:=accept_label() if pad_active else "Space"
    var back:=back_label() if pad_active else "Q"
    var count:="1 shot" if g.strokes==1 else "%d shots"%g.strokes
    var heading:="%d of %d   •   %s   •   %d m   •   %s"%[g.Course.ORDER.find(g.hole)+1,g.Course.ORDER.size(),g.Course.NAMES[g.hole],ceili(g.lie.distance_to(g.pin)),count]
    var note:="Stick" if pad_active else "Mouse or A / D"
    note+=" to aim      "+key+"   Start swing"
    if g.lost:heading="Out of bounds    ·    Try from the same spot"
    if g.stage==g.Stage.POWER:note=key+"   Strike at the brass mark"
    if g.stage in [g.Stage.SWING,g.Stage.FLIGHT]:note="On the green" if g.putting else "Watch it land"
    if g.stage==g.Stage.HOLED:
        heading=("Hole in one!" if g.strokes==1 else "Down in %d"%g.strokes)+"    •    %d holes    /    %d shots"%[g.completed,g.total]
        note=key+("   Finish round" if g.completed>=g.Course.ORDER.size() else "   Next tee")
    plate(Rect2(o,Vector2(580,118)),14)
    txt(o+Vector2(23,33),heading,22,SNOW,display)
    if g.stage in [g.Stage.AIM,g.Stage.POWER]:
        var line:=o+Vector2(25,59)
        draw_line(line,line+Vector2(530,0),Color("526456"),9.)
        draw_line(line,line+Vector2(530*g.power,0),MINT,9.)
        var mark:=line+Vector2(530*g.range_mark,0)
        draw_line(mark-Vector2(0,11),mark+Vector2(0,11),BRASS,4.)
    txt(o+Vector2(23,96),note,18,BRASS,bold)
    txt(o+Vector2(454,96),back+"   Leave",18,SNOW)

func trailer_view()->void:
    var h:=state.trailer
    var k:=rides.chosen
    var q:=Vector2(32,size.y-310)
    plate(Rect2(q,Vector2(494,276)),17)
    txt(q+Vector2(20,35),"TAILGATE      /      %d OF %d SPACES"%[h.total(),h.LIMIT],16,BRASS,caps)
    for i:int in h.LIMIT:
        draw_rect(Rect2(q+Vector2(21+i*37,50),Vector2(32,8)),BRASS if i<h.total() else BRONZE)
    txt(q+Vector2(20,99),"‹   "+h.label(k)+"   ›",28,SNOW,display)
    txt(q+Vector2(20,132),"Available   %d        Aboard   %d"%[rides.stores(state,k),h.items[k]],19,MINT)
    txt(q+Vector2(20,162),"Basket + barn nearby" if rides.near_barn(state) else "Basket   ·   Barn out of reach",16,PALE)
    txt(q+Vector2(20,194),rides.message,17,BRASS)
    var keys:="A / D   Choose        W   Load        S   Unload"
    if pad_active:keys="D-pad   ◀  ▶   Choose    ▲   Load    ▼   Unload"
    txt(q+Vector2(20,227),keys,18,SNOW,bold)
    txt(q+Vector2(20,256),(back_label() if pad_active else "Q")+"   Close tailgate",16,BRASS)

func ride_view()->void:
    if rides.cargo:
        trailer_view()
        return
    if rides.reversing:
        var o:=Vector2(size.x*.5-196.,size.y-118.)
        plate(Rect2(o,Vector2(392,75)),12)
        var part:=rides.rewind_time/rides.rewind_length
        txt(o+Vector2(21,33),"◀◀    REWIND      /      − %.1f s"%(rides.rewind_from-rides.tape_time),18,BRASS,caps)
        draw_rect(Rect2(o+Vector2(21,49),Vector2(350,4)),BRONZE)
        draw_rect(Rect2(o+Vector2(21,49),Vector2(350.*(1.-part),4)),MINT)
        return
    if rides.golf.playing:
        putting_view()
        return
    if rides.bus.riding:
        var base:=Vector2(30.,size.y-126.)
        var skip:=accept_label() if pad_active else "E"
        plate(Rect2(base,Vector2(440,98)),14)
        txt(base+Vector2(21,38),"6    /    "+Ings.Road.NAMES[rides.bus.destination],25,SNOW,display)
        txt(base+Vector2(21,73),skip+"    Skip to the stop      ·      "+("Right stick" if pad_active else "Mouse")+"    Look around",17,BRASS)
        return
    var k:=rides.id
    if k<0:return
    route_map(Vector2(size.x-128,144),.71,rides.yaw)
    var p:=Vector2(30.,size.y-138)
    var a:=accept_label() if pad_active else "Space"
    var back:=back_label() if pad_active else "Q"
    var view:=bindings.cap(Bindings.MAP,JOY_BUTTON_X) if pad_active else "V"
    var recover:=bindings.cap(Bindings.MAP,JOY_BUTTON_Y) if pad_active else "R"
    if k==Ings.QUAD:
        var go:=bindings.cap(Bindings.MAP,JOY_BUTTON_RIGHT_SHOULDER) if pad_active else "G"
        if rides.cup.running or (rides.cup.done and rides.cup.results>0.):
            cup_view(go,back,recover)
            return
        var near_tee:=Ings.Links.on_grass(state.player)
        var offer:=("Race again" if rides.cup.done else "Race Bea’s crew") if near_tee else "Ride to Moor End"
        var bottom:=Vector2(30.,size.y-196)
        plate(Rect2(bottom,Vector2(756,48)),15)
        var rewind_key:="D-pad ◀" if pad_active else "Z"
        txt(bottom+Vector2(563,31),rewind_key+"   Rewind",18,MINT,bold)
        txt(bottom+Vector2(18,31),go+"    "+offer+"       /       "+handbrake_hint(),18,BRASS,bold)
    plate(Rect2(p,Vector2(756,110)),15)
    var job:String=["jump","brake","raise header" if rides.working else "lower header","raise drill" if rides.working else "lower drill"][k]
    var summary:="Four jumps    /    Bales, beck, mill and arches"
    if k==Ings.QUAD and Ings.Links.on_grass(state.player):summary="Three jumps    /    Follow the striped fairway"
    if k>=2:summary="Cut %d    •    Cover %d    •    Soil %d / 100"%[state.ings.cut,state.ings.sown,state.ings.quality(state.day())]
    if rides.step>=0:summary="Miller’s Run   %d / 10   •   %.1f s   •   %.0f m"%[rides.step+1,rides.elapsed,Ings.LOOP[rides.step].distance_to(state.player)]
    if k==Ings.QUAD:
        var label:String=rides.Surface.LABEL[rides.ground]
        if rides.ground==rides.Surface.GRASS and rides.wet>.24:label="Damp grass"
        if rides.flying:label="In the air"
        if rides.step<0:summary=label+"    /    "+("Trailer   %d / 12"%state.trailer.total() if state.trailer.hitched else "Trailer   %.0f m"%state.trailer.axle.distance_to(state.player))
    elif k==Ings.HORSE and rides.float_depth>.1:
        summary="Swimming" if rides.float_depth>1.14 else "Wading"
    txt(p+Vector2(18,34),"%s    %d km/h"%[Ings.NAMES[k],roundi(absf(rides.speed)*3.6)],24,SNOW,bold)
    txt(p+Vector2(326,33),summary,17,MINT)
    txt(p+Vector2(18,64),("Stick / triggers" if pad_active else "WASD")+"     "+a+"  "+job+"      "+view+"  view      "+recover+"  recover      "+back+"  get off",18,BRASS)
    var tip:="Farm book    /    Rides & dogs    •    White dots are parked rides. Orange marks the jumps."
    if k==Ings.QUAD and Ings.Links.on_grass(state.player):tip="Hit the amber stripes at speed to jump. Sand will slow you down."
    if k==Ings.QUAD:
        var hitch:="Unhitch" if state.trailer.hitched else "Hitch"
        tip=("D-pad ▼" if pad_active else "F")+"   "+hitch+"      "+("D-pad ▲" if pad_active else "C")+"   Cargo     ·     Blue rings mark fords"
        if rides.float_depth>.33:tip="Deepening water   ·   Turn back or find a blue ring"
    if k==Ings.HORSE:tip="Turn on the spot with the stick" if pad_active else "A / D    Turn on the spot     ·     Blue rings mark fords"
    txt(p+Vector2(18,92),rides.flash if rides.delay>0. else tip,16,PALE)

func chase_view()->void:
    var r:=kennel.track
    if not r:return
    var a:=accept_label() if pad_active else "Space"
    var back:=back_label() if pad_active else "Q"
    var retry:=bindings.cap(Bindings.MAP,JOY_BUTTON_Y) if pad_active else "R"
    var p:=Vector2((size.x-640.)*.5,size.y-122.)
    plate(Rect2(p,Vector2(640,98)),15)
    txt(p+Vector2(20,32),"Pip    /    %d of 3 clear"%[r.caught+r.driven],22,SNOW,bold)
    txt(p+Vector2(264,30),"%d m     ·     %.1f s     ·     Dash"%[ceili(r.course-r.metres),r.elapsed],17,BRASS)
    for i:int in 3:
        draw_rect(Rect2(p+Vector2(507+35*i,17),Vector2(31,12)),BRONZE)
        draw_rect(Rect2(p+Vector2(507+35*i,17),Vector2(31*clampf(r.charge*3.-i,0.,1.),12)),MINT)
    var travel:="Stick   steer & run" if pad_active else "W   run     A / D   steer"
    txt(p+Vector2(20,63),travel+"      "+a+"   leap & dash      "+retry+"   retry      "+back+"   leave",17,PALE)
    draw_line(p+Vector2(20,81),p+Vector2(620,81),BRONZE,4.)
    draw_line(p+Vector2(20,81),p+Vector2(20+600.*r.metres/r.course,81),MINT,4.)
    for pos:float in r.rat:
        if pos>=0.:draw_circle(p+Vector2(20+600.*pos/r.course,81),4.,BRASS)
    var o:=Vector2(size.x*.5-300,49.)
    if r.ready or r.finish:
        plate(Rect2(o,Vector2(600,147)),15)
        var title:="A nose for trouble"
        var line:="Keep close until all three bolt for the hedge, or dash alongside to tag them. Hop logs, dodge barrels and ride the planks. Follow the gold scent."
        if r.finish:
            title="All clear!   /   A very good dog" if not r.missed else "A whisker away"
            line="%d tagged    •    %d chased off    •    %d slipped away.\n%s   Same course      %s   Head home"%[r.caught,r.driven,r.missed,a,back]
        txt(o+Vector2(22,42),title,29,BRASS,display)
        note(o+Vector2(22,77),line,555.,SNOW,18)
    elif r.ttl>0.:
        plate(Rect2(o+Vector2(135,0),Vector2(330,48)))
        txt(o+Vector2(154,31),r.message,20,BRASS,bold)

func handbrake_hint()->String:
    var bind:=bindings.cap(Bindings.MAP,JOY_BUTTON_LEFT_SHOULDER) if pad_active else bindings.key_name(bindings.primary(Bindings.KEYBOARD,KEY_SHIFT))
    return ("Sliding" if absf(rides.slip_angle)>.12 else "Braking") if rides.handbrake else "Hold "+bind+"   handbrake"

## Keep the middle clear for the racing line. The map shows the next
## gate in amber, even if the rider has spun round to face the wrong way.
func cup_view(go:String,back:String,recover:String)->void:
    var run:=rides.cup
    var count:=Ings.Links.GATES.size()
    var mid:=size.x*.5
    var top:=Vector2(32,38)
    plate(Rect2(top,Vector2(336,121)),16)
    txt(top+Vector2(19,28),"BEA’S DARE    /    MOOR END",15,BRASS,caps)
    txt(top+Vector2(19,76),run.PLACES[run.place-1],45,SNOW,display)
    txt(top+Vector2(123,65),"Lap %d / %d     ·     %.2f s"%[mini(run.LAPS,1+floori(float(run.gate)/count)),run.LAPS,run.elapsed],19,SNOW,bold)
    txt(top+Vector2(123,93),"Rags   %02d / %02d"%[run.gate,count*run.LAPS],17,MINT)
    draw_rect(Rect2(top+Vector2(19,104),Vector2(298,4)),BRONZE)
    draw_rect(Rect2(top+Vector2(19,104),Vector2(298.*run.gate/(count*run.LAPS),4)),BRASS)
    if run.done:
        var q:=Vector2(mid,size.y*.26)
        plate(Rect2(q-Vector2(278,61),Vector2(556,196)),20)
        centre(q,"Bea’s dare   ·   "+run.PLACES[run.place-1],36,SNOW,display)
        centre(q+Vector2(0,37),"%.2f s   /   %d jumps   ·   "%[run.elapsed,run.jumps]+("Personal best!" if run.record else "Best %.2f s"%(state.ings.cup_best*.01)),19,MINT)
        centre(q+Vector2(0,75),run.prize,19,BRASS)
        centre(q+Vector2(0,110),go+"   Rematch       "+back+"   Get off       or keep riding",16,PALE)
        return
    var base:=Vector2(32,size.y-138)
    plate(Rect2(base,Vector2(459,106)),15)
    txt(base+Vector2(18,40),"%d km/h"%roundi(absf(rides.speed)*3.6),28,SNOW,bold)
    txt(base+Vector2(178,30),"BURST" if run.burst>0. else "SLIPSTREAM",14,BRASS,caps)
    draw_rect(Rect2(base+Vector2(178,40),Vector2(212,6)),BRONZE)
    draw_rect(Rect2(base+Vector2(178,40),Vector2(212*maxf(run.burst/1.75,run.slip),6)),MINT)
    txt(base+Vector2(18,82),recover+"  Recover    "+back+"  Retire    "+handbrake_hint(),16,PALE)
    if run.ready>0. or run.elapsed<.78:
        var cue:=str(ceili(run.ready)) if run.ready>0. else "GO!"
        var o:=Vector2(mid,size.y*.23)
        draw_circle(o,48,NIGHT)
        draw_arc(o,48,-PI*.5,PI*1.5,60,BRASS,3.,true)
        centre(o+Vector2(0,18),cue,49,SNOW,display)
        plate(Rect2(mid-233, size.y-206,466,48),15)
        centre(Vector2(mid,size.y-175),"Between the rags   ·   First three get the veg",18,BRASS)
    else:
        var text:=""
        if run.wrong or run.line>16.:text="Missed the line?   "+recover+"   Recover"
        elif run.notice>0.:text=run.note
        elif Ings.Links.bunker(state.player):text="Bunker   ·   Head for the grass"
        elif run.line>10.:text="Rough   ·   Back to the stripes"
        if text!="":
            plate(Rect2(mid-220,53,440,51),15)
            centre(Vector2(mid,86),text,19,BRASS)

# The left page holds a permanent record of impressions. The right page
# is always the person or object the farmer is standing next to.
func allotment_sheet(p:Vector2)->void:
    var a:=state.lots
    var j:=speaker
    if j<0 or j>=W.Lots.SITE.size():return
    txt(p,"The Thirteenth Plot",31,SNOW,display)
    txt(p+Vector2(1,34),"THIMBLE END    /    WITNESSES",15,BRASS,caps)
    for i:int in 2:
        var off:=p+Vector2(0,72+i*62)
        var first:=W.Lots.NAMES[i] if a.known(i) else "?"
        var second:=W.Lots.NAMES[i+2] if a.known(i+2) else "?"
        var hue:=MINT if i==0 else BRASS
        draw_line(off+Vector2(0,-18),off+Vector2(0,25),hue,3.)
        txt(off+Vector2(14,0),Ings.GROUP_NAME if i==0 else W.Lots.RIVALS,20,hue,bold)
        txt(off+Vector2(14,23),first+"   /   "+second,17,PALE)
    txt(p+Vector2(1,202),"RUBBINGS    /    SORT BY AGE",15,BRASS,caps)
    for i:int in 3:
        var k:=i+W.Lots.BOOK
        var xy:=p+Vector2(1,235+36*i)
        var text:=W.Lots.INSCRIPTIONS[i] if a.known(k) else W.Lots.NAMES[k]+"   ·   Unread"
        draw_circle(xy+Vector2(6,-6),4.,BRASS,a.known(k),-1. if a.known(k) else 1.5,true)
        txt(xy+Vector2(20,0),text,19,SNOW if a.known(k) else MINT)
    estate_button("lot_exit",p+Vector2(0,329),"Back to the plots",345)
    var o:=p+Vector2(377,-23)
    panel(Rect2(o,Vector2(626,265)),LINEN,9,GILT)
    txt(o+Vector2(24,43),W.Lots.NAMES[j] if j!=W.Lots.TAP or a.turns<3 else "The missing tenancy",30,WINE,display)
    draw_line(o+Vector2(24,59),o+Vector2(601,59),GILT,1.)
    note(o+Vector2(25,93),a.words(j),569,INK,20)
    var footer:=a.lead()
    if j==W.Lots.TAP and a.turns==3 and not a.pact:footer="A decision for both societies"
    txt(o+Vector2(25,241),footer,18,WINE,bold)
    var pos:=o+Vector2(0,285)
    if j==W.Lots.TAP and a.ready(a.heard) and a.pact==0:
        if a.turns==3:
            estate_button("lot_box",pos,"Hang it on the open seed box",625)
            estate_button("lot_rota",pos+Vector2(0,56),"Let the two sides take turns",625)
        else:
            var dials:=""
            for i:int in 3:
                if i:dials+="    /    "
                dials+=W.Lots.MARKS[[1,2,0][i]] if i<a.turns else "—"
            txt(pos+Vector2(2,24),"Seals     "+dials,20,BRASS,bold)
            for i:int in 3:
                estate_button(str(["lot_key","lot_spiral","lot_bee"][i]),pos+Vector2(i*211,46),W.Lots.MARKS[i],201)
    else:
        note(pos+Vector2(0,17),"Follow the gold ring on the compass. Talk to a grower on each side and find three marks. Try the lock at the far end of the middle path." if not a.pact else "Plot XIII   /   Keys handed over. The bean dispute is settled for this season.",610,PALE,18)

func course_sheet(p:Vector2)->void:
    var book:=state.parish
    var i:=course_stop
    if i<0 or i>=6:return
    txt(p,"Rani’s field school",30,SNOW,display)
    txt(p+Vector2(0,32),"PEAR TREE CROFT     /     %d OF 6"%book.course,15,BRASS,caps)
    for j:int in 6:
        var label:="%02d     %s"%[j+1,ParishBook.LESSONS[j]]
        if j<book.course:label+="    ✓"
        estate_button("pdc_read"+str(j),p+Vector2(0,54+j*52),label,290,j<book.course or j==ParishBook.stop_at(state.player),j==i)
    var o:=p+Vector2(318,-21)
    panel(Rect2(o,Vector2(683,259)),LINEN,8,GILT)
    var done:=i<book.course
    var ahead:=i>book.course
    var title:="Lesson %d    /    %s"%[i+1,ParishBook.LESSONS[i]]
    if done and i==5:title="The food forest    /    Course complete"
    txt(o+Vector2(24,42),title,27,WINE,display)
    draw_line(o+Vector2(24,56),o+Vector2(659,56),GILT,1.)
    var body:String=ParishBook.WHY[i] if done else ParishBook.QUESTIONS[i]
    var task:String=ParishBook.PRACTICE[i] if done else (ParishBook.TRY_AGAIN[i] if rethink else "Look at the planting around this stop. Which choice fits this particular site?")
    if ahead:
        body="Let’s start where you left off. Follow the gold marker to stop %d, %s."%[book.course+1,ParishBook.LESSONS[book.course]]
        task="Your completed field notes stay in the left column."
    note(o+Vector2(24,88),body,634,INK,19)
    txt(o+Vector2(24,163),"TRY THIS AT HOME" if done else ("SECOND LOOK" if rethink else "FIELDWORK"),15,WINE,caps)
    note(o+Vector2(24,191),task,634,INK,18)
    var a:=o+Vector2(0,274)
    if done or ahead:
        var next:="Continue to stop %d   ·   %s"%[book.course+1,ParishBook.LESSONS[book.course]] if book.course<6 else "Keep exploring"
        estate_button("pdc_walk",a,next,680,true,true)
        if book.course==6:estate_button("pdc_home",a+Vector2(0,51),"Return to the farm gate",680)
    else:
        estate_button("pdc_a",a,ParishBook.FIRST[i],680)
        estate_button("pdc_b",a+Vector2(0,51),ParishBook.SECOND[i],680)
