extends RefCounted
## Only these counters travel through time. No references to live meshes, UI
## selection or basket arrays survive a rewind. The garden owns the basket.
const Garden:=preload("res://sim/garden.gd")
const CAPACITY:=60
const NAMES:Array[String]=["Mabel","Kit"]
const NEED:Array[String]=["winter_cabbage","apple"]
const JOBS:Array[String]=["A chair for everyone","Three for the road"]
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

func accept(person:int) -> bool:
    if not rules.neighbours():return false
    if person<0 or person>=requests.size() or requests[person]!=OFFER:return false
    requests[person]=ACCEPTED
    return true

func deliver(person:int,g:Garden) -> bool:
    if not rules.neighbours():return false
    if person<0 or person>=requests.size() or requests[person]!=ACCEPTED:return false
    var k:=crop(person)
    var n:=need(person)
    if g.basket[k]+barn[k]<n:return false
    var hand:=mini(n,g.basket[k])
    g.basket[k]-=hand
    barn[k]-=n-hand
    requests[person]=THANKED
    update_help()
    pennies+=REWARD[person]
    return true

func together() -> bool:return requests[0]==THANKED and requests[1]==THANKED

enum Store { BASKET, BARN, CART }
func stock(place:Store,g:Garden) -> PackedInt32Array:
    match place:
        Store.BASKET:return g.basket
        Store.BARN:return barn
        _:return cart

# Packed arrays are passed by reference. Debit and credit the very same
# quantity in one call. A full cart takes a partial stack and leaves the rest.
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
