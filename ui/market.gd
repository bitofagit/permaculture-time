extends "res://ui/chalk.gd"
const Trade:=preload("res://sim/trade.gd")
const PROMPTS:={"Chalk":"Read the sharing shelf","Mabel":"Talk to Mabel","Kit":"Talk to Kit","Sign":"Read the signpost","Barn":"Open the produce barn","Garage":"Load Pip’s cart   ·   Market"}
var place:=""
var slip:=""
var item:=-1
var lane_orchard:Orchard
var lane_visit:=preload("res://sim/lane_visit.gd").new()

## Place a caption beside the person speaking. A player who walks away can miss the
## line without missing the exchange. Dialogue choices live in sim/lane_visit.gd.
func hear_lane()->void:
    var v:=lane_visit
    v.hearing=false
    if v.speaker<0 or v.words=="" or clock.waiting or clock.reverse or clock.speed()>4:return
    if cam.overhead():
        if cam.altitude>17. or cam.focus.distance_to(v.at)>8.:return
    elif state.player.distance_to(v.at)>10. or cam.indoors:return
    var point:=V.point(v.at,2.05)
    if cam.is_position_behind(point):return
    if lane_orchard:
        for n:int in range(1,14):
            if lane_orchard.obstructed(cam.position.lerp(point,n/14.)):return
    # Convert a 3D point above the speaker into a 2D screen position. A caption uses
    # pixels even though the person walks in metres.
    var tip:=cam.unproject_position(point)
    if tip.x<12. or tip.x>size.x-12. or tip.y>size.y-190. or tip.y<0.:return
    var alpha:=v.opacity
    if not cam.overhead():alpha*=1.-smoothstep(7.,10.,state.player.distance_to(v.at))
    if alpha<.02:return
    v.hearing=true
    var who:="Nell" if v.speaker==2 else Trade.NAMES[v.person]
    var width:=maxf(224.,ui.get_string_size(v.words,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+49.)
    var centre_x:=clampf(tip.x,width*.5+23.,size.x-width*.5-23.)
    var top:=Vector2(centre_x-width*.5,maxf(135.,tip.y-97.))
    var rect:=Rect2(top,Vector2(width,75))
    var ink:=Color("142d2aea")
    var gold:=MINT if v.speaker==2 else BRASS
    # Readable local speech, never a modal conversation or a click target.
    # Quantise fade steps to bound the panel style cache.
    var blend:=snappedf(alpha,.0625)
    panel(rect,Color(ink,blend*.93),13,Color(gold,blend*.72))
    var stem:=Vector2(clampf(tip.x,top.x+25.,rect.end.x-25.),rect.end.y-1.)
    draw_colored_polygon(PackedVector2Array([stem+Vector2(-9,0),stem+Vector2(9,0),stem+Vector2(0,11)]),Color(ink,blend*.93))
    txt(top+Vector2(22,27),who,17,Color(gold,alpha),bold)
    txt(top+Vector2(22,55),v.words,22,Color(SNOW,alpha),ui)

func behind_name(pt:Vector2) -> bool:
    if not state.garden.rules.neighbours() or state.player.y<13.:return false
    for p:Vector2 in lane_visit.at_gate:
        if state.player.distance_to(p)>11.:continue
        var top:=V.point(p,2.11)
        if cam.is_position_behind(top):continue
        var diff:=(cam.unproject_position(top)-pt).abs()
        if diff.x<128. and diff.y<36.:return true
    return false

func neighbours_in_sight() -> void:
    if not state.garden.rules.neighbours() or cam.view>.1 or context!="" or state.player.y<13.:return
    for i:int in 2:
        if lane_visit.together and lane_visit.person==i:continue
        var p:=lane_visit.at_gate[i]
        if state.player.distance_to(p)>11.:continue
        var top:=V.point(p,2.11)
        if cam.is_position_behind(top):continue
        var at:=cam.unproject_position(top)
        if at.y<120. or at.y>size.y-235. or at.x<83. or at.x>size.x-83.:continue
        var flag:="" if state.trade.requests[i]==Trade.THANKED else ("  !" if state.trade.requests[i]==Trade.OFFER else "  •")
        panel(Rect2(at-Vector2(54,23),Vector2(108,31)),NIGHT,15)
        centre(at,Trade.NAMES[i]+flag,17,BRASS if flag else MINT)

func goods() -> Array[int]:
    var t:=state.trade
    var result:Array[int]=[]
    for k:int in G.TYPES:
        if (place!="Market" and state.garden.basket[k]+t.barn[k]>0) or (place!="Barn" and t.cart[k]>0):
            result.append(k)
    return result

func select_goods(step:int) -> void:
    # Keep a stable species ID as stacks disappear or change location.
    var list:=goods()
    if list.is_empty():
        item=-1
        return
    var index:=list.find(item)
    item=list[0] if index<0 else list[posmod(index+step,list.size())]

func ribbon(title:String) -> void:
    panel(Rect2(35,31,452,67),NIGHT,32,EDGE)
    txt(Vector2(66,75),title,29,SNOW,display)
    panel(Rect2(size.x-205,31,167,67),NIGHT,32,EDGE)
    centre(Vector2(size.x-121,74),"%d p"%state.trade.pennies,26,BRASS,display)

func village_view() -> void:
    match place:
        "Mabel","Kit":conversation(Trade.NAMES.find(place))
        "Sign","Neighbours":errands()
        "Barn":shelves()
        "Garage":loading()
        "Ride":
            panel(Rect2(0,0,size.x,46),INK,0)
            panel(Rect2(0,size.y-87,size.x,87),INK,0)
            centre(Vector2(size.x*.5,size.y-34),slip,28,BRASS,display)
            button("skip",Rect2(size.x-210,size.y-65,182,43),"Skip   ·   Space")
        "Market":square()

func available(i:int) -> int:
    var k:=Trade.crop(i)
    return state.garden.basket[k]+state.trade.barn[k]

func clipping() -> void:
    # Mabel has brought the actual page with her. Keep it clear of her face.
    var o:=Vector2(102,144)
    draw_set_transform(o,-.065)
    panel(Rect2(5,8,270,336),Color("24181066"),2)
    panel(Rect2(0,0,270,336),LINEN,2,GILT)
    draw_rect(Rect2(9,9,252,318),WINE,false,1.5)
    centre(Vector2(135,34),"T H E   F E S T I V E   I S S U E",12,WINE,bold)
    centre(Vector2(135,71),"The Dales Dish",32,INK,display)
    draw_line(Vector2(22,82),Vector2(248,82),WINE,1.5)
    var heart:=Vector2(135,165)
    draw_circle(heart,70,Color("e4bc72"),true,-1.,true)
    for j:int in 8:
        var a:=j*PI*.25
        var middle:=heart+Vector2.from_angle(a)*36.
        draw_circle(middle,28,Color("32543d"),true,-1.,true)
        draw_circle(middle,26,Color("718541"),true,-1.,true)
        draw_line(heart,middle+Vector2.from_angle(a)*17.,LINEN,1.8,true)
    draw_circle(heart,46,INK,true,-1.,true)
    draw_circle(heart,44,Color("b6c56b"),true,-1.,true)
    for j:int in 5:
        var a:=j*2.4
        draw_arc(heart+Vector2.from_angle(a)*7.,37.-j*5.,a-1.,a+2.4,30,Color("446038"),3.,true)
    for s:int in [-1,1]:
        for n:int in 3:draw_circle(heart+Vector2(s*(87+7*(n%2)),n*9-10),5,WINE)
    centre(Vector2(135,268),"CABBAGE",32,WINE,display)
    centre(Vector2(135,294),"IS THE NEW KALE",18,INK,bold)
    centre(Vector2(135,316),"Three ways to turn heads",14,WINE,display)
    draw_set_transform(Vector2.ZERO)

func conversation(i:int) -> void:
    var t:=state.trade
    var status:=t.requests[i]
    var now:=state.minute
    var christmas:=i==0 and t.festive_order(now)
    var late:=i==0 and not christmas and t.booking.until>0
    ribbon(Trade.JOBS[i] if christmas or i==1 else "Soup at the hall")
    if christmas:clipping()
    var words:=""
    var y:=size.y-273.
    var x:=(size.x-1070.)*.5
    var amount:=t.outstanding(i,now)
    panel(Rect2(x-38,y,1146,247),DEEP,23,EDGE)
    txt(Vector2(x,y+50),Trade.NAMES[i],34,BRASS,display)
    var aside:=state.common.thanks(i,state.day())
    if aside!="":txt(Vector2(x+139,y+49),aside,24,SUN,SCRIPT_FACE)
    var goal:="One winter cabbage" if i==0 else "Three apples"
    if christmas:goal="Three winter cabbages   ·   "+t.due(now)
    var label:="%s   /   %d p"%[goal,t.reward(i,now)]
    if status==Trade.THANKED:label=slip if slip else "Delivered   ·   Thank you"
    txt(Vector2(x+290,y+47),label,19,MINT,bold,HORIZONTAL_ALIGNMENT_RIGHT,776)
    if status==Trade.OFFER:
        words="Look what’s in The Dales Dish! Cabbage is the new kale. I’ve promised the hall three for Christmas dinner. Can we put mine in? I started them in pots in spring." if i==0 else "I’ve fixed the wheels on Mabel’s old cart. I promised Pip an apple for pulling it, one for me and one for the road. Could you find us three?"
        button("promise",Rect2(x,y+173,292,49),"Let’s turn some heads" if i==0 else "I’ll pick three",true)
    elif status==Trade.ACCEPTED:
        var ready:=available(i)>=amount
        var spare:=state.pots_free()
        if i==0 and state.holding.barrow.carried and amount>0:
            words="A beauty, and still cool from the garden! Bring them one at a time if you like. I’ll keep them fresh for Christmas dinner." if christmas else "That one in your hands looks perfect for our soup. May I have it?"
            if christmas and t.booking.heads==1:words="That’s our second! Just one more and I can start the slaw."
            if christmas and t.booking.heads==2:words="Here comes the centrepiece! That makes three for Christmas dinner."
            button("give_head",Rect2(x,y+173,302,49),"Hand Mabel this cabbage",true)
            if t.booking.until==0:button("festive",Rect2(x+315,y+173,193,49),"Swap to Christmas")
        elif i==0 and t.booking.until==0:
            words="Our soup’s still on. But The Dales Dish says cabbage is all the rage. Fancy swapping to three for Christmas dinner? I’ll bring three potted plants and pay 60p."
            button("give" if ready else "seeds",Rect2(x,y+173,171,49),"Give one" if ready else "Take seeds")
            button("festive",Rect2(x+180,y+173,193,49),"Swap to Christmas",true)
        elif ready:
            words="Three beauties! One for the slaw, one for the braise and one for the centrepiece. Are you sure I can take all three?" if christmas else ("That’ll do nicely for soup. Shall I take one head for the hall?" if i==0 else "Pip heard those apples before I did. Shall we take three off your hands?")
            var offer:="Give three cabbages" if christmas else "Give one cabbage"
            if i==0 and t.booking.heads>0:
                if not christmas:
                    words="I’ve still got the cabbage you brought. I can use that for the hall’s soup. Let me pay you."
                    offer="Settle up for soup"
                else:
                    offer="Give one more cabbage" if t.remaining_heads(now)==1 else "Give two more cabbages"
                    words="I’ve kept yours cool. Shall I take the rest from the basket and barn for Christmas dinner?"
            button("give",Rect2(x,y+173,319,49),offer if i==0 else "Hand over three apples",true)
        elif i==0:
            if late:words="The sprouts stood in at Christmas. Your cabbages are still welcome! One head for the soup at the hall will do nicely."
            elif state.mode!=state.Mode.FARM:words="Pick winter cabbage in the plant book. You can choose a later stage there. I’ll take three heads for Christmas, or one for soup afterwards."
            elif spare>0:words="Seeds take months. Mine are nearly there. Find a bright patch, check it with Z and plant each pot with E. Miss Christmas and I’ll still pay 40p for one for soup."
            else:words="Check each plant with Z. Try a month ahead with T, then keep a good date. Empty hands, E to pick. If we miss Christmas I’ll buy one for soup."
            if spare and state.mode==state.Mode.FARM:
                button("pots",Rect2(x,y+173,222,49),"Take pots   ·   %d"%spare,true)
                button("seeds",Rect2(x+235,y+173,141,49),"Take seed")
            else:button("seeds",Rect2(x,y+173,319,49),"Take winter cabbage seeds",true)
        else:
            words="Through the gate, on your right. The big apple tree’s ready when you first arrive. Press 0 for empty hands, face the tree from a few steps away and press E."
        var unit:=" portions" if i==0 else ""
        var progress:="Basket + barn    %d / %d%s"%[available(i),amount,unit]
        if christmas and (t.booking.heads or state.holding.barrow.carried):
            progress="With Mabel   %d / 3    ·    In store   %d heads"%[t.booking.heads,floori(float(available(i))/Trade.need(0))]
        if not (i==0 and t.booking.until==0 and state.holding.barrow.carried):
            txt(Vector2(x+397,y+204),progress,18,MINT,bold)
    else:
        if t.supper:
            words="We had to fetch the piano stool for the last guest. Next year I’m growing twice as many." if i==0 else "We got everybody home before the rain. Pip’s still wearing her best ribbon."
        elif t.together():words="Kit’s got the benches out and I’ve got the big pot on. Take Pip to market and invite Rowan. There’s always room for one more."
        elif christmas:words="The magazine’s asked for a photograph. I’ve had to lend the biggest one my good hat. Get Kit his apples and we can fetch the benches."
        else:words="That’ll fill the pot. Tell Kit we’ll need a lift with the benches. Last I heard, Pip was holding out for apples." if i==0 else "Hear that crunch? Pip’s ready to roll. Take any spare apples up to the garage. Mabel’s still looking for something to put in that pot."
    para(Vector2(x,y+94),words,1060)
    button("close",Rect2(x+836,y+173,230,49),"See you soon   ·   Esc")

func errands() -> void:
    draw_rect(Rect2(Vector2.ZERO,size),Color("091a1b80"))
    var o:=(size-Vector2(990,604))*.5
    panel(Rect2(o,Vector2(990,604)),DEEP,27,EDGE)
    txt(o+Vector2(40,65),"Mossbeck neighbours",39,SNOW,display)
    button("close",Rect2(o+Vector2(780,30),Vector2(170,48)),"Back   ·   Esc")
    txt(o+Vector2(42,109),"Home returns you to the gate. Walk up to a neighbour and press E.",21,MINT)
    for i:int in 2:
        var t:=state.trade
        var status:=t.requests[i]
        var line:=o+Vector2(40,140+128*i)
        panel(Rect2(line,Vector2(910,113)),INK,14,EDGE)
        var festive:=i==0 and t.festive_order(state.minute)
        var title:=Trade.JOBS[i] if i==1 or festive else "Soup at the hall"
        txt(line+Vector2(22,42),Trade.NAMES[i]+"    /    "+title,25,BRASS,display)
        var task:="One winter cabbage" if i==0 else "Three apples from the orchard"
        if festive:task="3 Christmas cabbages" if status==Trade.THANKED else "3 heads   ·   "+t.due(state.minute)
        var unit:="portions" if i==0 else "in basket + barn"
        var count:="   ·   %d / %d %s"%[available(i),t.target(i,state.minute),unit]
        if i==0 and t.requests[0]==Trade.ACCEPTED and festive:
            count="   ·   With Mabel   %d / 3"%t.booking.heads
        txt(line+Vector2(22,84),task+(count if status!=Trade.THANKED else "   ·   Delivered"),20,PALE)
        var label:="Meet at the gate"
        if status==Trade.ACCEPTED:
            label="Ready to give" if available(i)>=t.outstanding(i,state.minute) else "Under way"
            if i==0 and state.holding.barrow.carried:label="Carrying a cabbage"
        if status==Trade.THANKED:label="Earned %d p"%t.reward(i,state.minute)
        txt(line+Vector2(604,65),label,20,MINT,bold,HORIZONTAL_ALIGNMENT_RIGHT,278)
    var note:="Facing uphill, the garage is on your left and the barn is on your right."
    if state.trade.requests[0]==Trade.ACCEPTED and state.trade.festive_order(state.minute):
        note="3 heads for 60p by Christmas   ·   1 for 40p later   ·   22 portions per head"
        if state.pots_free()>0 and state.mode==state.Mode.FARM:note+="   ·   %d pots left"%state.pots_free()
    if state.trade.together():note="Invite Rowan at market to complete the village supper."
    if state.trade.supper:note="The hall is full! Rowan pays one extra penny for each unit."
    txt(o+Vector2(42,450),note,21,BRASS,bold)
    para(o+Vector2(42,497),"Press E at the barn to store a harvest. At the cart, load from your basket or barn and ride to market. Press T to explore time and T again to keep a result before picking.",899)
    txt(o+Vector2(42,576),"Purse   %d p      /      Sold   %d      /      Market visits   %d"%[state.trade.pennies,state.trade.sold,state.trade.visits],18,MINT,bold)

func goods_row(o:Vector2,width:float) -> void:
    var list:=goods()
    var text:="Pip’s cart" if place=="Market" else "No produce here yet"
    if item>=0:text="%s     ·     %d of %d"%[Trade.produce(item),list.find(item)+1,list.size()]
    if list.size()>1:
        button("previous_goods",Rect2(o,Vector2(62,49)),"‹",false,false,28)
        button("next_goods",Rect2(o+Vector2(width-62,0),Vector2(62,49)),"›",false,false,28)
    centre(o+Vector2(width*.5,34),text,24,SNOW,display)

const Rack:=preload("res://render_3d/stock_rack.gd")
func shelf_start() -> int:
    return maxi(0,floori(goods().find(item)/float(Rack.SLOTS)))*Rack.SLOTS

## Draw the barn page. To change what pressing Store does, follow the store ID into
## village_action() in village.gd.
func shelves() -> void:
    # Project the wood lips from the front orthographic view. The click
    # target covers the full cubby, including those waiting for a harvest.
    var list:=goods()
    var t:=state.trade
    var basket:=state.garden.basket
    var start:=shelf_start()
    var px:=size.y/Rack.frame_height(size)
    var mid:=size*.5
    for i:int in Rack.SLOTS:
        var at:=Rack.lip(i)-Rack.CENTRE
        var lip:=mid-Vector2(at.x,at.y)*px
        var span:=Rack.GAP*px-12.
        var rect:=Rect2(lip-Vector2(span*.5,Rack.ROW*px-39.),Vector2(span,Rack.ROW*px-12.))
        if start+i>=list.size():continue
        var k:=list[start+i]
        var active:=k==item
        var hover:=rect.has_point(pointer)
        hits["bin_"+str(k)]=rect
        if active or hover:
            draw_rect(rect,Color("ffdfa117"))
            draw_rect(rect,BRASS if active else SNOW,false,3.)
        var title:=G.cards[k].title if k!=0 else "Apples"
        panel(Rect2(lip-Vector2(span*.5-4.,22),Vector2(span-8.,44)),AMBER if active else NIGHT,4,GILT)
        var font_size:=mini(17,floori((span-15.)/maxf(1.,bold.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x)*17.))
        centre(lip-Vector2(0,3),title,font_size,INK if active else SNOW)
        centre(lip+Vector2(0,15),"Stored   %d"%t.barn[k],15,INK if active else MINT)
    var left:=mid-Vector2(px*1.37+336.,201.)
    var right:=mid+Vector2(px*1.37,-201.)
    for side:Vector2 in [left,right]:
        plate(Rect2(side,Vector2(336,402)),17)
    txt(left+Vector2(27,61),"Produce barn",36,BRASS,display)
    txt(left+Vector2(28,104),"M O S S B E C K    /    S T O R E S",15,MINT,bold)
    for j:int in 3:
        var label:String=["In your basket","On the shelves","On Pip’s cart"][j]
        var n:int=[Trade.total(basket),Trade.total(t.barn),Trade.total(t.cart)][j]
        txt(left+Vector2(27,163+45*j),label,21)
        txt(left+Vector2(188,163+45*j),str(n),22,BRASS,bold,HORIZONTAL_ALIGNMENT_RIGHT,117)
    chalk_button("slate",left+Vector2(27,264),282,"Sharing shelf")
    button("close",Rect2(left+Vector2(27,320),Vector2(282,52)),"Back to the yard   ·   Esc")
    if item<0:
        txt(right+Vector2(26,65),"Bare shelves",32,BRASS,display)
        para(right+Vector2(27,124),"Beyond the gate there’s an apple tree. With empty hands, face the fruit and press E to pick it.",278)
        para(right+Vector2(27,286),"Bring your harvest here to fill the shelves.",278,MINT)
        return
    var name_text:=Trade.produce(item)
    var title_size:=mini(27,floori(282.*27./display.get_string_size(name_text,HORIZONTAL_ALIGNMENT_LEFT,-1,27).x))
    txt(right+Vector2(27,56),name_text,title_size,BRASS,display)
    for j:int in 2:
        var count:=basket[item] if j==0 else t.barn[item]
        var y:=102.+j*112.
        var id:="store" if j==0 else "collect"
        var verb:="Store" if j==0 else "Take"
        txt(right+Vector2(28,y),("In basket   " if j==0 else "On shelf   ")+str(count),19,MINT,bold)
        if count:
            button(id+"_one",Rect2(right+Vector2(26,y+15),Vector2(133,48)),verb+" one")
            button(id,Rect2(right+Vector2(169,y+15),Vector2(140,48)),verb+" all",true)
        else:txt(right+Vector2(29,y+49),"Empty",18,PALE)
    if list.size()>1:
        button("previous_goods",Rect2(right+Vector2(26,319),Vector2(63,49)),"‹",false,false,28)
        button("next_goods",Rect2(right+Vector2(246,319),Vector2(63,49)),"›",false,false,28)
    centre(right+Vector2(168,351),"%d of %d"%[list.find(item)+1,list.size()],19,SNOW)
    panel(Rect2(mid.x-315,size.y-83,630,50),NIGHT,19,EDGE)
    var tip:="Choose a bin   ·   Arrows change crop"
    if pad_active:tip="Choose a bin   ·   "+cap(JOY_BUTTON_LEFT_SHOULDER)+" and "+cap(JOY_BUTTON_RIGHT_SHOULDER)+" change crop"
    centre(Vector2(mid.x,size.y-51),slip if slip else tip,20,BRASS if slip else SNOW)

func loading() -> void:
    var t:=state.trade
    var g:=state.garden
    var o:=(size-Vector2(926,486))*.5
    panel(Rect2(o,Vector2(926,486)),DEEP,24,EDGE)
    txt(o+Vector2(35,63),"Pip’s cart",38,BRASS,display)
    button("close",Rect2(o+Vector2(721,26),Vector2(174,48)),"Back   ·   Esc")
    var load_label:="Basket    %d       /       Barn    %d       /       Cart    %d of %d"%[Trade.total(g.basket),Trade.total(t.barn),Trade.total(t.cart),Trade.CAPACITY]
    txt(o+Vector2(37,111),load_label,21,MINT,bold)
    panel(Rect2(o+Vector2(32,139),Vector2(862,210)),INK,15,EDGE)
    goods_row(o+Vector2(53,159),819.)
    if item>=0:
        var carried:=g.basket[item]
        var stored:=t.barn[item]
        var aboard:=t.cart[item]
        centre(o+Vector2(463,244),"Basket   %d      /      Barn   %d      /      Cart   %d"%[carried,stored,aboard],19,MINT)
        var room:=mini(Trade.CAPACITY-Trade.total(t.cart),carried+stored)
        if room>0:
            button("load_one",Rect2(o+Vector2(55,270),Vector2(222,52)),"Load one")
            button("load_stack",Rect2(o+Vector2(292,270),Vector2(258,52)),"Load   ·   %d"%room,true)
        if aboard:button("unload",Rect2(o+Vector2(565,270),Vector2(307,52)),"Unload to basket   ·   %d"%aboard)
    else:
        centre(o+Vector2(463,264),"Try the apple tree beyond the gate.",21,MINT)
        centre(o+Vector2(463,303),"Press 0 for empty hands, aim and press E.",19,SNOW)
    var hint:="Pip loads from your basket first, then the barn."
    if Trade.total(t.cart)==Trade.CAPACITY:hint="Cart full. Unload a stack to change the mix."
    txt(o+Vector2(38,403),hint,19,PALE)
    txt(o+Vector2(38,445),slip,19,BRASS,bold)
    button("depart",Rect2(o+Vector2(616,380),Vector2(275,65)),"Ride to market",true,false,22)

func square() -> void:
    var y:=size.y-315.
    draw_rect(Rect2(Vector2.ZERO,size),INK)
    draw_texture_rect(preload("res://art/market_square.svg"),Rect2(0,0,size.x,y+14),false)
    ribbon("Market day   /   Fellbridge")
    var t:=state.trade
    var x:=size.x*.5
    var o:=Vector2(x-656,y)
    panel(Rect2(0,y,size.x,330),DEEP,16,EDGE)
    txt(o+Vector2(0,58),"Rowan",39,BRASS,display)
    var words:="You must be the new grower up at Mossbeck. Show me what you’ve brought. I buy plants for the nursery too."
    if t.visits>1:words="Back again! Pip knows the way now. What’s in the cart today?"
    if item<0:words="An empty cart? Stay for a natter. Next time, load up by the garage before you set off."
    if t.sold>0 and item<0:words="Every last bit sold. Mind the bend on the way home. Pip likes to take it at a canter."
    if t.together():words="Mabel sent word about a supper. Do you think there’s a chair for a market gardener?"
    if t.supper:words="I’ll bring the fiddle. From here on, I’ll pay an extra penny per unit for the supper club."
    if t.decorated:words="Kit’s hung the bunting, Mabel’s laid the table and Pip’s got her own place. You can see the flags from the lane."
    para(o+Vector2(0,105),words,488)
    if t.supper and not t.decorated and t.pennies>=Trade.COST:
        button("garland",Rect2(o+Vector2(0,227),Vector2(458,55)),"Buy bunting for the gate   ·   %d p"%Trade.COST)
    if t.together() and not t.supper:button("supper",Rect2(o+Vector2(0,227),Vector2(458,55)),"Invite Rowan to supper",true)
    draw_line(o+Vector2(525,32),o+Vector2(525,285),EDGE,2.)
    goods_row(o+Vector2(563,31),746.)
    if item>=0:
        var n:=t.cart[item]
        centre(o+Vector2(936,113),"%d on board    ·    %d p each"%[n,t.price(item)],19,MINT)
        button("sell_one",Rect2(o+Vector2(627,134),Vector2(223,51)),"Sell one")
        button("sell_stack",Rect2(o+Vector2(864,134),Vector2(362,51)),"Sell %d for %d p"%[n,n*t.price(item)],true)
    else:centre(o+Vector2(936,145),"The cart is empty",22,MINT)
    txt(o+Vector2(566,219),slip,19,BRASS,bold)
    button("close",Rect2(o+Vector2(565,241),Vector2(743,51)),"Take Pip home   ·   Esc")
