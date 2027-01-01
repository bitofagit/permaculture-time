extends RefCounted
## One physical barrow. Its contents have already left the pen or store.
## Keep this small record separate from the pre-existing farm schema.
const V:=preload("res://sim/valley.gd")
const P:=preload("res://sim/pasture.gd")
const HOME:=Vector2(-12.05,14.)
const HENS:=0
const PIGS:=1
const DUCKS:=2
const FIRST_PEN:=3
const BEDS:=FIRST_PEN+P.GUINEA+1
const RAW_MAX:=2
const RIPE_MAX:=3
const REACH:=1.13
var location:=HOME
var yaw:=0.
var pushing:=false
var raw:=0
var ripe:=0
# First out is always the oldest scoop. Bit zero is the next forkful.
var origins:=0
var waiting:=0
var bedding:=PackedInt64Array()

# Whole winter cabbages only. The basket and barn still count portions.
# The lower four nest in the tray. The fifth and sixth ride on the rim.
const MAX_HEADS:=6
const MAX_DROPS:=8
var heads:=0
# One whole head can travel in the farmer's arms, outside all stores.
var carried:=false
var fallen:=PackedVector2Array()
var wobble:=0.
var miles:=0.
var last_side:=1.
var roll_from:=Vector3.INF
var roll_time:=1.

## Convert between stored portions and one visible cabbage. A head on the barrow has
## already been removed from the store. A spill must move that same head.
func transfer(store:PackedInt32Array,k:int,units:int,into:bool)->bool:
    if raw or ripe or units<=0:return false
    if into:
        if heads>=MAX_HEADS or store[k]<units:return false
        store[k]-=units
        heads+=1
    else:
        if not heads:return false
        heads-=1
        store[k]+=units
    if not heads:wobble=0.
    return true

# Integrate travel, not frame count. Turning in place never shakes out a
# head. A short straight run lets the load settle. No random spill rolls.
func jostle(distance:float,turn:float,speed:float,rough:float,dt:float)->bool:
    if not pushing or not heads:return false
    if distance<.00001 or speed<.7:
        wobble=maxf(0.,wobble-dt*.64)
        return false
    miles+=distance
    var high:=maxi(0,heads-4)
    var sway:=minf(absf(turn),distance*2.3)*(.39+.11*high)
    if sway>.001:last_side=signf(turn)
    var bumps:=distance*(rough*(.058+.07*high)+.065*high-.096)
    wobble=clampf(wobble+sway+bumps,0.,1.)
    return wobble>=1. and fallen.size()<MAX_DROPS

func spill(p:Vector2)->void:
    if heads<=0 or fallen.size()>=MAX_DROPS:return
    fallen.append(p)
    heads-=1
    wobble=0.
    roll_time=0.
    roll_from=Vector3.INF

func recover(i:int,store:PackedInt32Array,k:int,units:int)->bool:
    if i<0 or i>=fallen.size():return false
    if pushing and not raw and not ripe and heads<MAX_HEADS:heads+=1
    else:store[k]+=units
    fallen.remove_at(i)
    roll_time=1.
    return true

func _init()->void:
    bedding.resize(BEDS)

func collect(source:int)->bool:
    if heads or ripe or raw>=RAW_MAX or source<0 or source>=BEDS or not bedding[source]:return false
    bedding[source]-=1
    raw+=1
    return true

func load_dose(manure:bool)->void:
    if manure:origins|=1<<ripe
    ripe+=1

func unload_dose()->void:
    ripe-=1
    origins>>=1

func assigned()->int:
    var result:=0
    for count:int in bedding:result+=count
    return result

func use_shared(amount:int)->void:
    # Unlocated legacy bedding is spent before the named piles.
    for i:int in BEDS:
        if amount<=0:return
        var taken:=mini(bedding[i],amount)
        amount-=taken
        bedding[i]-=taken

func pack()->Array:
    var data:=[location,yaw,PackedInt64Array([int(pushing),raw,ripe,origins,waiting]),bedding,heads,fallen,wobble]
    if carried:data.append(true)
    return data

func restore(data:Array)->void:
    location=data[0]
    yaw=data[1]
    var load_data:PackedInt64Array=data[2]
    pushing=bool(load_data[0])
    raw=load_data[1]
    ripe=load_data[2]
    origins=load_data[3]
    waiting=load_data[4]
    bedding=data[3]
    carried=data.size()==8 and data[7]
    if data.size()>=7:
        heads=data[4]
        fallen=data[5]
        wobble=data[6]

static func valid(data:Variant,stock:Variant)->bool:
    if not data is Array or len(data) not in [4,7,8]:return false
    if not data[0] is Vector2 or not data[1] is float:return false
    var p:Vector2=data[0]
    var angle:float=data[1]
    if not V.Reach.bounded(p) or not is_finite(angle) or absf(angle)>TAU:return false
    if not data[2] is PackedInt64Array or not data[3] is PackedInt64Array:return false
    var flags:PackedInt64Array=data[2]
    var counts:PackedInt64Array=data[3]
    if flags.size()!=5 or counts.size()!=BEDS or flags[0] not in [0,1] or flags[4] not in [0,1]:return false
    if flags[1]<0 or flags[1]>RAW_MAX or flags[2]<0 or flags[2]>RIPE_MAX or (flags[1] and flags[2]):return false
    if flags[3]<0 or flags[3]>=(1<<flags[2]) or counts[FIRST_PEN+P.BEE]:return false
    if len(data)==8 and (not data[7] is bool or not data[7] or flags[0]):return false
    if len(data)>=7:
        if not data[4] is int or data[4]<0 or data[4]>MAX_HEADS or (data[4] and (flags[1] or flags[2])):return false
        if not data[5] is PackedVector2Array or len(data[5])>MAX_DROPS:return false
        for q:Vector2 in data[5]:
            if not V.Reach.bounded(q):return false
        if not data[6] is float:return false
        var amount:float=data[6]
        if not is_finite(amount) or amount<0. or amount>1.:return false
    var ledger:PackedInt64Array=stock
    var remaining:=ledger[42]
    for n:int in counts:
        if n<0 or n>remaining:return false
        remaining-=n
    return true
