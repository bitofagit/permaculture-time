# An example you can run without the 3D farm is in tests/first_basket.gd. Follow
# expected() to see what might leave the barn and exchange() to see what actually
# happens.

extends RefCounted
## The lane, not a second market. Only barn food changes hands. A visitor
## brings something from their own garden afterwards. History is bounded and
## part of the world, so even a very long preview can't fill memory with gifts.
const Trade:=preload("res://sim/trade.gd")
const G:=Trade.Garden
const H:=preload("res://sim/holding.gd")
enum { AUTO, BY_HAND, OFF }
enum { FARMER, NELL, HAND }
const FOOD:=["apple","damson","hazel","yorkshire_rhubarb","blackcurrant","broad_bean","rosemary","wild_garlic","daikon","alpine_strawberry","water_mint","potato","winter_cabbage","carrot","lettuce","tomato","sweetcorn","climbing_bean","squash","gooseberry"]
const PICKS:=["potato","carrot","yorkshire_rhubarb","wild_garlic","lettuce","broad_bean","gooseberry","tomato","apple","squash","hazel","potato"]
const BACK_GARDEN:=["carrot","potato","wild_garlic","yorkshire_rhubarb","rosemary","alpine_strawberry","blackcurrant","climbing_bean","damson","apple","carrot","hazel"]
const KEEP:=6
const LIMIT:=12
const DAYS:=16
var mode:=AUTO
var reserve:=KEEP
var last:=-7
var visits:=0
# A single basket on the way down the lane. BY_HAND waits for collection.
var due:=-1
var guest:=0
var parcel:=0
var lines:Array[PackedInt32Array]=[]
# An invitation sent when the barn first has enough to share. No stock
# reservation. Recheck the shelf and promises at the moment of handover.
var invitation:=-1
# [meeting minute, neighbour, species, signed portions]. A receipt for
# the scene, never a second instruction to move a basket.
var receipt:=PackedInt32Array()
# Conditioning is a record of active mornings, separate from immediate
# fatigue. One day's flurry of clicks can never replace a fortnight of work.
var fitness:=PackedInt32Array([0,0,0])
var worked:=0
var breath:=100

func alongside(h:H)->bool:
    return h.worker!=0 and breath>=20 and h.spirit>=38

func hand_shift()->void:
    practise(HAND)
    breath=maxi(0,breath-6+roundi(3.*build(HAND)))

func recover(minutes:int)->void:
    breath=mini(100,breath+minutes)

func practise(who:int)->void:
    worked|=1<<who

func new_hand()->void:
    breath=100
    fitness[HAND]=0
    worked&=~(1<<HAND)

func build(who:int)->float:
    return float(fitness[who])/DAYS

func cost(h:H)->int:
    return 5-mini(2,roundi(1.55 * build(NELL)+(.95 * build(HAND) if alongside(h) else 0.)))

static func edible(k:int)->bool:
    return k>=0 and k<G.TYPES and G.cards[k].id in FOOD

## How much of crop k is already spoken for? Check the order at the proposed time so a
## gift cannot silently use the food promised to a neighbour.
static func promised(t:Trade,k:int,at:int)->int:
    for i:int in Trade.NAMES.size():
        if t.requests[i]==Trade.ACCEPTED and Trade.crop(i)==k:return t.outstanding(i,at)
    return 0

static func stock(t:Trade)->Array[int]:
    var kinds:Array[int]=[]
    for k:int in G.TYPES:
        if t.barn[k]>0 and edible(k):kinds.append(k)
    return kinds

static func food_name(k:int,n:int)->String:
    var id:=G.cards[k].id
    match id:
        "winter_cabbage":return "cabbage portion" if n==1 else "cabbage portions"
        "potato":return "potato" if n==1 else "potatoes"
        "tomato":return "tomato" if n==1 else "tomatoes"
        "hazel":return "hazelnut" if n==1 else "hazelnuts"
        "alpine_strawberry":return "strawberry" if n==1 else "strawberries"
        "gooseberry":return "gooseberry" if n==1 else "gooseberries"
        "yorkshire_rhubarb":return "rhubarb stalk" if n==1 else "rhubarb stalks"
        "apple","blackcurrant","damson","carrot","broad_bean","climbing_bean","lettuce":
            return id.replace("_"," ")+("" if n==1 else "s")
        _:return id.replace("_"," ")

func thanks(person:int,d:int)->String:
    for row:PackedInt32Array in lines:
        if d-row[0]>6:break
        if row[1]!=person or row[3]>0:continue
        match G.cards[row[2]].id:
            "apple":return "Ta for the apples. Best crumble yet!" if person==0 else "Pip heard the apple basket coming."
            "broad_bean":return "Your beans went straight in the pot."
            "potato","winter_cabbage","carrot","daikon","squash":return "That soup fed half the lane. Ta!"
            "damson","blackcurrant","alpine_strawberry","gooseberry":return "Your fruit made lovely jam."
            _:return "Thanks for the basket. It made my day."
    return ""

func change(next:int)->void:
    if next not in [AUTO,BY_HAND,OFF]:return
    if next!=mode:
        invitation=-1
        receipt.clear()
    mode=next
    if mode==OFF:due=-1

## The newest line goes first. A negative amount means food left our barn. A positive
## one means a gift came in. The door and the open chalkboard read the same list.
func record(d:int,person:int,k:int,count:int)->void:
    lines.push_front(PackedInt32Array([d,person,k,count]))
    if lines.size()>LIMIT:lines.pop_back()

func give(t:Trade,h:H,at:int,person:int,k:int,n:int)->bool:
    if mode==OFF or not t.rules.neighbours() or person not in [0,1] or not edible(k):return false
    var d:=floori(at/1440.)
    var keep:=reserve if mode==AUTO else 0
    if n<1 or n>99 or t.barn[k]-promised(t,k,at)-keep<n:return false
    t.barn[k]-=n
    record(d,person,k,-n)
    remember(at,person,k,-n)
    # One favour per week at most. Neither splitting a gift into singles
    # nor toggling the board repeatedly generates extra visits or trust.
    if d-last>=7 and due<0:
        last=d
        guest=person
        visits+=1
        due=d+2
        var month:=G.Season.month(due*1440)
        parcel=G.ids[PICKS[month] if person==0 else BACK_GARDEN[month]]
        if parcel==k:parcel=G.ids["carrot" if k!=G.ids["carrot"] else "potato"]
        if h.trust<4:h.trust+=1
    return true

func remember(at:int,person:int,k:int,n:int)->void:
    invitation=-1
    # By-hand food was moved on confirmation. Leave walking time for
    # collecting that packed basket after the player closes the book.
    receipt=PackedInt32Array([at+(2 if mode==BY_HAND else 0),person,k,n])

func collect(t:Trade,d:int,at:int=-1)->bool:
    if mode==OFF or not t.rules.neighbours() or due<0 or d<due or t.barn[parcel]>=2147483647:return false
    t.barn[parcel]+=1
    record(d,guest,parcel,1)
    remember(d*1440+420 if at<0 else at,guest,parcel,1)
    due=-1
    return true

func morning(t:Trade,h:H,at:int)->void:
    if not h.worker:new_hand()
    for i:int in 3:
        if worked&(1<<i):fitness[i]=mini(DAYS,fitness[i]+1)
    breath=100
    worked=0
    exchange(t,h,at)

## Pencil in the first daytime collection at the second change of the minute. Do not
## remove any food yet. A player can still change their mind.
func invite(t:Trade,at:int)->void:
    if visits or invitation>=0 or at%1440<425 or at%1440>=1077:return
    if not expected(t,at+2).is_empty():invitation=at+2

## Check again at handover. If the apples have gone, the old invitation still expires.
## Only give() or collect() can change the barn balance here.
func exchange(t:Trade,h:H,at:int)->void:
    var next:=expected(t,at)
    if invitation==at:invitation=-1
    if next.is_empty():return
    if next[3]>0:collect(t,floori(at/1440.),at)
    else:give(t,h,at,next[1],next[2],-next[3])

# The walk in previews the same decision the clock makes. Turning round,
# opening a menu or skipping the whole morning never spends another item.
## Preview the next exchange without changing stocks. With twelve apples, six kept at
## home and none promised, six are spare. The most a visitor will take is three.
func expected(t:Trade,at:int)->PackedInt32Array:
    if mode!=AUTO or not t.rules.neighbours():return PackedInt32Array()
    var d:=floori(at/1440.)
    if due>=0:
        if due<=d and t.barn[parcel]<2147483647:return PackedInt32Array([at,guest,parcel,1])
        return PackedInt32Array()
    if d-last<7:return PackedInt32Array()
    # Start at a different shelf after each visit to break ties. Leave
    # isolated morsels alone, including single gifts on an empty shelf.
    var best:=-1
    # A shelf must beat this number. One spare apple stays put, two can travel.
    # Rotation only breaks ties between equally generous shelves.
    var spare:=1
    for i:int in G.TYPES:
        var k:=(i+visits)%G.TYPES
        if t.barn[k]<=reserve+spare or not edible(k):continue
        var free:=t.barn[k]-promised(t,k,at)-reserve
        if free>spare:
            best=k
            spare=free
    if best>=0:return PackedInt32Array([at,visits%2,best,-mini(3,spare)])
    return PackedInt32Array()

## This array is saved in order. Keep the older entries in place and make restore()
## handle a missing invitation or receipt from older farms.
func pack()->Array:
    return [PackedInt32Array([mode,reserve,last,visits,due,guest,parcel,worked,breath]),fitness,lines,invitation,receipt]

func restore(a:Array)->void:
    var v:PackedInt32Array=a[0]
    mode=v[0]
    reserve=v[1]
    last=v[2]
    visits=v[3]
    due=v[4]
    guest=v[5]
    parcel=v[6]
    worked=v[7]
    breath=v[8]
    fitness=a[1]
    var log_lines:Array=a[2]
    lines.assign(log_lines)
    if a.size()==5:
        invitation=a[3]
        receipt=a[4]

static func valid(a:Variant)->bool:
    if not a is Array or len(a) not in [3,5] or not a[0] is PackedInt32Array or not a[1] is PackedInt32Array or not a[2] is Array:return false
    if len(a)==5:
        if not a[3] is int or a[3]<-1 or a[3]>2147483647 or not a[4] is PackedInt32Array:return false
        var r:PackedInt32Array=a[4]
        if not r.is_empty():
            if r.size()!=4 or r[0]<0 or r[1] not in [0,1] or not edible(r[2]) or r[3]<-99 or r[3]>1 or not r[3]:return false
            if not len(a[2]) or not a[2][0] is PackedInt32Array:return false
            var top:PackedInt32Array=a[2][0]
            if top.size()!=4 or top.slice(1)!=r.slice(1):return false
    var v:PackedInt32Array=a[0]
    if v.size()!=9 or v[8]<0 or v[8]>100 or len(a[1])!=3 or len(a[2])>LIMIT:return false
    if v[0] not in [AUTO,BY_HAND,OFF] or v[1]<0 or v[1]>99 or v[2]<-7 or v[3]<0 or v[4]<-1:return false
    if v[5] not in [0,1] or not edible(v[6]) or v[7]<0 or v[7]>7:return false
    if v[4]>=0 and (v[0]==OFF or v[4]!=v[2]+2):return false
    for value:int in a[1]:
        if value<0 or value>DAYS:return false
    for row:Variant in a[2]:
        if not row is PackedInt32Array or len(row)!=4:return false
        var item:PackedInt32Array=row
        if item[0]<0 or item[1] not in [0,1] or not edible(item[2]) or not item[3] or item[3]<-99 or item[3]>1:return false
    return true
