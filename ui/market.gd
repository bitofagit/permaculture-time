extends "res://ui/plant_book.gd"
const Trade:=preload("res://sim/trade.gd")
const PROMPTS:={"Mabel":"Talk to Mabel","Kit":"Talk to Kit","Sign":"Read the signpost","Barn":"Open the produce barn","Garage":"Load Pip’s cart   ·   Market"}
var place:=""
var slip:=""
var item:=-1

func behind_name(pt:Vector2) -> bool:
    if not state.garden.rules.neighbours() or state.player.y<13.:return false
    for p:Vector2 in [V.MABEL,V.KIT]:
        if state.player.distance_to(p)>11.:continue
        var top:=V.point(p,2.11)
        if cam.is_position_behind(top):continue
        var diff:=(cam.unproject_position(top)-pt).abs()
        if diff.x<128. and diff.y<36.:return true
    return false

func neighbours_in_sight() -> void:
    if not state.garden.rules.neighbours() or cam.view>.1 or context!="" or state.player.y<13.:return
    for i:int in 2:
        var p:=V.MABEL if i==0 else V.KIT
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
        "Barn","Garage":loading()
        "Ride":
            panel(Rect2(0,0,size.x,46),INK,0)
            panel(Rect2(0,size.y-87,size.x,87),INK,0)
            centre(Vector2(size.x*.5,size.y-34),slip,28,BRASS,display)
            button("skip",Rect2(size.x-210,size.y-65,182,43),"Skip   ·   Space")
        "Market":square()

func available(i:int) -> int:
    var k:=Trade.crop(i)
    return state.garden.basket[k]+state.trade.barn[k]

func conversation(i:int) -> void:
    var t:=state.trade
    var status:=t.requests[i]
    ribbon(Trade.JOBS[i])
    var words:=""
    var y:=size.y-273.
    var x:=(size.x-1070.)*.5
    var amount:=Trade.need(i)
    panel(Rect2(x-38,y,1146,247),DEEP,23,EDGE)
    txt(Vector2(x,y+50),Trade.NAMES[i],34,BRASS,display)
    var goal:="One winter cabbage   ·   %d portions"%amount if i==0 else "Three apples"
    var label:="%s   /   %d p"%[goal,Trade.REWARD[i]]
    if status==Trade.THANKED:label=slip if slip else "Delivered   ·   Thank you"
    txt(Vector2(x+350,y+47),label,19,MINT,bold,HORIZONTAL_ALIGNMENT_RIGHT,716)
    if status==Trade.OFFER:
        words="We’ve mended the long table at the hall. Trouble is, I’ve invited half the dale and all I’ve got for the soup is a very large spoon. Could you grow me a cabbage?" if i==0 else "I’ve fixed the wheels on Mabel’s old cart. I promised Pip an apple for pulling it, one for me and one for the road. Could you find us three?"
        button("promise",Rect2(x,y+173,292,49),"I’ll grow one" if i==0 else "I’ll pick three",true)
    elif status==Trade.ACCEPTED:
        var ready:=available(i)>=amount
        if ready:
            words="That’s a fine heart on it. Will you spare the whole head for the hall?" if i==0 else "Pip heard those apples before I did. Shall we take three off your hands?"
            button("give",Rect2(x,y+173,319,49),"Give the cabbage" if i==0 else "Hand over three apples",true)
        else:
            words="Take a packet. Aim at open soil and hold Z to see how this spot might suit it. Press E to sow. When it’s mature, press 0 for empty hands, aim and press E to pick." if i==0 else "Through the gate, on your right. The big apple tree’s ready when you first arrive. Press 0 for empty hands, face the tree from a few steps away and press E."
            if i==0:button("seeds",Rect2(x,y+173,319,49),"Take winter cabbage seeds",true)
        txt(Vector2(x+345,y+204),"Basket + barn    %d / %d"%[available(i),amount],19,MINT,bold)
    else:
        if t.supper:
            words="We had to fetch the piano stool for the last guest. Next year I’m growing two." if i==0 else "We got everybody home before the rain. Pip’s still wearing her best ribbon."
        elif t.together():words="Kit’s got the benches out and I’ve got the big pot on. Take Pip to market and invite Rowan. There’s always room for one more."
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
        txt(line+Vector2(22,42),Trade.NAMES[i]+"    /    "+Trade.JOBS[i],26,BRASS,display)
        var task:="One winter cabbage" if i==0 else "Three apples from the orchard"
        var count:="   ·   %d / %d in basket + barn"%[available(i),Trade.need(i)]
        txt(line+Vector2(22,84),task+(count if status!=Trade.THANKED else "   ·   Delivered"),20,PALE)
        var label:="Meet at the gate"
        if status==Trade.ACCEPTED:label="Ready to give" if available(i)>=Trade.need(i) else "Under way"
        if status==Trade.THANKED:label="Earned %d p"%Trade.REWARD[i]
        txt(line+Vector2(604,65),label,20,MINT,bold,HORIZONTAL_ALIGNMENT_RIGHT,278)
    var note:="Facing uphill, the garage is on your left and the barn is on your right."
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

func loading() -> void:
    var barn:=place=="Barn"
    var t:=state.trade
    var g:=state.garden
    var o:=(size-Vector2(926,486))*.5
    panel(Rect2(o,Vector2(926,486)),DEEP,24,EDGE)
    txt(o+Vector2(35,63),"Produce barn" if barn else "Pip’s cart",38,BRASS,display)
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
        if barn:
            if carried:button("store",Rect2(o+Vector2(112,270),Vector2(335,52)),"Store all   ·   %d"%carried,true)
            if stored:button("collect",Rect2(o+Vector2(477,270),Vector2(335,52)),"Take back   ·   %d"%stored)
        else:
            var room:=mini(Trade.CAPACITY-Trade.total(t.cart),carried+stored)
            if room>0:
                button("load_one",Rect2(o+Vector2(55,270),Vector2(222,52)),"Load one")
                button("load_stack",Rect2(o+Vector2(292,270),Vector2(258,52)),"Load   ·   %d"%room,true)
            if aboard:button("unload",Rect2(o+Vector2(565,270),Vector2(307,52)),"Unload to basket   ·   %d"%aboard)
    else:
        centre(o+Vector2(463,264),"Try the apple tree beyond the gate.",21,MINT)
        centre(o+Vector2(463,303),"Press 0 for empty hands, aim and press E.",19,SNOW)
    var hint:="Your harvest is safe here for this visit." if barn else "Pip loads from your basket first, then the barn."
    if not barn and Trade.total(t.cart)==Trade.CAPACITY:hint="Cart full. Unload a stack to change the mix."
    txt(o+Vector2(38,403),hint,19,PALE)
    txt(o+Vector2(38,445),slip,19,BRASS,bold)
    if not barn:button("depart",Rect2(o+Vector2(616,380),Vector2(275,65)),"Ride to market",true,false,22)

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
