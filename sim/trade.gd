extends RefCounted
## Only these counters travel through time. No references to live meshes, UI
## selection or basket arrays survive a rewind. The garden owns the basket.
const Garden:=preload("res://sim/garden.gd")
const Barrow:=preload("res://sim/barrow.gd")
const CAPACITY:=60
const NAMES:Array[String]=["Mabel","Kit"]
const NEED:Array[String]=["winter_cabbage","apple"]
const JOBS:Array[String]=["The Christmas cabbage craze","Three for the road"]
const REWARD:Array[int]=[40,12]
enum { OFFER, ACCEPTED, THANKED }
var rules:=preload("res://sim/scenario.gd").new()
var requests:=PackedInt32Array([OFFER,OFFER])
var barn:=PackedInt32Array()
var cart:=PackedInt32Array()
var pennies:=0
var sold:=0
var visits:=0
var supper:=false
const COST:=30
var decorated:=false

# Deadline in absolute game minutes, exclusive of Boxing Day. Calendar
# year zero starts on 1 January, the player arrives on 30 September.
# Older promises have no deadline and retain the single-head supper.
const CHRISTMAS:=358
const PREMIUM:=20
const POTS:=3
const POT_STAGE:=4
const FINISH_DAYS:=13
class Booking:
    var until:=0
    var plants:=0
    var festive:=false
    # Heads already handed to Mabel, no longer available for sale or sharing.
    var heads:=0
    func pack()->PackedInt64Array:
        var data:=PackedInt64Array([until,plants,int(festive)])
        if heads:data.append(heads)
        return data
    func load_data(data:PackedInt64Array)->void:
        until=data[0]
        plants=data[1]
        festive=data[2]==1
        heads=data[3] if data.size()==4 else 0
var booking:=Booking.new()

static func valid_booking(data:Variant)->bool:
    if not data is PackedInt64Array:return false
    var a:PackedInt64Array=data
    if a.size() not in [3,4] or a[1]<0 or a[1]>POTS or a[2] not in [0,1]:return false
    if a.size()==4 and (a[3]<1 or a[3]>POTS or (a[0]==0 and a[3]!=1)):return false
    if a[0]==0:return a[1]==0 and a[2]==0
    return a[0]>0 and a[0]%1440==0 and Garden.Season.day_of_year(a[0])==CHRISTMAS+1

static func deadline(minute:int)->int:
    var days:=posmod(CHRISTMAS-Garden.Season.day_of_year(minute),365)
    return minute-minute%1440+(days+1)*1440

func due(minute:int)->String:
    var end:=deadline(minute) if requests[0]==OFFER else booking.until
    if end==0:return "Village supper"
    if minute>=end:return "After Christmas"
    var nights:=floori(end/1440.)-floori(minute/1440.)-1
    return "Christmas Day" if nights==0 else "25 Dec   ·   %d days left"%nights

func festive_order(minute:int)->bool:
    if requests[0]==OFFER:return true
    if requests[0]==THANKED:return booking.festive
    return minute<booking.until

func target(person:int,minute:int)->int:
    return need(person)*(POTS if person==0 and festive_order(minute) else 1)

func remaining_heads(minute:int)->int:
    if requests[0]==THANKED:return 0
    return maxi(0,(POTS if festive_order(minute) else 1)-booking.heads)

# Whole order sizes stay stable for the noticeboard. The common larder
# and bulk hand-in reserve only what the farmer has yet to supply.
func outstanding(person:int,minute:int)->int:
    if requests[person]==THANKED:return 0
    return remaining_heads(minute)*need(0) if person==0 else target(person,minute)

func reward(person:int,minute:int)->int:
    return REWARD[person]+(PREMIUM if person==0 and festive_order(minute) else 0)

static func pot_age()->int:
    # The grower has already done nearly a whole season of work. Only the
    # final part uses this farm's soil, water, frost and daylight response.
    return Garden.cards[crop(0)].span()-FINISH_DAYS*Garden.Season.UNIT

func buy_flags() -> bool:
    if not supper or decorated or pennies<COST:return false
    pennies-=COST
    decorated=true
    return true

func _init() -> void:
    barn.resize(Garden.TYPES)
    cart.resize(Garden.TYPES)

static func produce(k:int) -> String:
    match Garden.cards[k].id:
        "apple":return "Apples"
        "damson":return "Damsons"
        "hazel":return "Hazelnuts"
        "winter_cabbage":return "Winter cabbage portions"
        _:return Garden.cards[k].title

static func total(stock:PackedInt32Array) -> int:
    var n:=0
    for amount:int in stock:n+=amount
    return n

static func crop(person:int) -> int:return Garden.ids[NEED[person]]
static func need(person:int) -> int:
    # One complete head is the whole base yield of a cabbage in the plant book.
    return Garden.cards[crop(0)].units if person==0 else 3

func update_help() -> void:
    # Mutual aid is earned, never a permanent increase to the base rate.
    # Derive the benefit from the recorded favours after every rewind.
    rules.help_count=requests.count(THANKED) if rules.mutual() else 0

func accept(person:int,minute:int=0) -> bool:
    if not rules.neighbours():return false
    if person<0 or person>=requests.size() or requests[person]!=OFFER:return false
    requests[person]=ACCEPTED
    if person==0:book_christmas(minute)
    return true

func book_christmas(minute:int)->bool:
    # A pre-fold promise can be upgraded by the player exactly once.
    if not rules.neighbours() or requests[0]!=ACCEPTED or booking.until!=0:return false
    booking.until=deadline(minute)
    booking.plants=POTS
    return true

## Complete an accepted order. Check that the basket and barn can cover it together
## before subtracting anything. A gift on the sharing shelf follows different rules.
func deliver(person:int,g:Garden,minute:int=0) -> bool:
    if not rules.neighbours():return false
    if person<0 or person>=requests.size() or requests[person]!=ACCEPTED:return false
    var k:=crop(person)
    var n:=outstanding(person,minute)
    if g.basket[k]+barn[k]<n:return false
    var hand:=mini(n,g.basket[k])
    g.basket[k]-=hand
    barn[k]-=n-hand
    _complete_delivery(person,minute)
    return true

# Each walk to Mabel accounts for one head, independently of basket stock.
# A partial Christmas delivery also counts towards the late village supper.
func give_head(barrow:Barrow,minute:int)->bool:
    if not rules.neighbours() or requests[0]!=ACCEPTED or not barrow.carried:return false
    if remaining_heads(minute)==0:return false
    barrow.carried=false
    booking.heads+=1
    if remaining_heads(minute)==0:_complete_delivery(0,minute)
    return true

func _complete_delivery(person:int,minute:int)->void:
    if person==0:booking.festive=festive_order(minute)
    requests[person]=THANKED
    update_help()
    pennies+=reward(person,minute)

func together() -> bool:return requests[0]==THANKED and requests[1]==THANKED

enum Store { BASKET, BARN, CART }
func stock(place:Store,g:Garden) -> PackedInt32Array:
    match place:
        Store.BASKET:return g.basket
        Store.BARN:return barn
        _:return cart

# Packed arrays are passed by reference. Debit and credit the very same
# quantity in one call. A full cart takes a partial stack and leaves the rest.
## Move up to n units of crop k and return how many moved. With two spaces left in a
## cart, asking for five apples should leave three behind.
func move_stock(g:Garden,src:Store,dst:Store,k:int,n:int) -> int:
    if src==dst or n<=0 or k<0 or k>=Garden.TYPES:return 0
    var a:=stock(src,g)
    var b:=stock(dst,g)
    var moved:=mini(n,a[k])
    if dst==Store.CART:moved=mini(moved,CAPACITY-total(cart))
    if moved<=0:return 0
    a[k]-=moved
    b[k]+=moved
    return moved

# Fictional market pennies per unit. Rowan buys nursery stock as well as food.
func price(k:int) -> int:
    if k<0 or k>=Garden.TYPES:return 0
    var id:=Garden.cards[k].id
    var base:=2
    if id in ["winter_cabbage","carrot","broad_bean","potato"]:base=3
    if id in ["damson","alpine_strawberry","gooseberry","blackcurrant"]:base=4
    return maxi(1,base+rules.values[rules.PRICES]-1)+int(supper)

func sell(k:int,n:int) -> int:
    if not rules.market():return 0
    if k<0 or k>=cart.size() or n<1 or n>cart[k]:return 0
    var paid:=n*price(k)
    cart[k]-=n
    sold+=n
    pennies+=paid
    return paid
