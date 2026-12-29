extends RefCounted
## One compact ledger per group, independent of the number of visible
## animals. No scene references or frame-based random state enter a save.
const V:=preload("res://sim/valley.gd")
enum {GOAT,PEAFOWL,BEE,CATTLE,SHEEP,HORSE,DONKEY,PIG,HEN,DUCK,GOOSE,TURKEY,QUAIL,
    RABBIT,ALPACA,LLAMA,BUFFALO,YAK,CAMEL,PIGEON,GUINEA}
const NAMES:Array[String]=["Goats","Peafowl","Honey bees","Cattle","Sheep","Horses","Donkeys","Pigs","Chickens","Ducks","Geese","Turkeys","Quail","Rabbits","Alpacas","Llamas","Water buffalo","Yaks","Camels","Pigeons","Guinea fowl"]
const HOMES:Array[String]=["Goat shed","Peafowl roost","Apiary","Cow byre","Sheep fold","Stable","Donkey shelter","Pigsty","Chicken coop","Duck house","Goose house","Turkey roost","Quail house","Rabbit hutch","Alpaca shelter","Llama shelter","Buffalo shed","Yak shelter","Camel shade","Pigeon loft","Guinea roost"]
const GOODS:Array[String]=["milk","feathers","honey","milk","wool","haulage","haulage","bedding","eggs","eggs","eggs","eggs","eggs","bedding","fleece","fibre","milk","fibre","milk","bedding","eggs"]
const FENCES:Array[String]=["Low rails · 0.9 m","Tall mesh · 1.8 m","Roofed run · 2.4 m"]
const HEIGHTS:Array[float]=[.9,1.8,2.4]
const TIPS:Array[String]=[
    "Browses shoots and tests low rails. Tall mesh helps. Keep the climbing block away from a fence.",
    "Flies over rails to forage. Tall mesh helps a little. A roof keeps the birds inside.",
    "No fence. Bees seek nearby bloom in mild weather. Fruit and squash benefit during flowering.",
    "Grazes in pairs. Hooves on wet soil reduce drainage. Rest the field before cover runs out.",
    "Grazes close. Give the pasture a break as cover thins. Sheep follow one another to water.",
    "The pair graze, drink and earn cart hire. Wet ground is prone to hoof damage.",
    "Shares shade with a companion. Cart work brings in hire fees. Keep an eye on cover.",
    "Roots into the topsoil. Heavy traffic on wet soil causes compaction. Bedding feeds the heap.",
    "Scratches for insects. A nearby grazing herd gives the flock more to forage for.",
    "Dabbles at the pool and hunts slugs. A separate duck lane is available under Livestock.",
    "Grazes shoots and paddles at the pool. Young vegetables are vulnerable.",
    "Scratches for food and roosts at night. A roof prevents flights out.",
    "Small ground foragers. Choose a roofed run to contain startled birds.",
    "Nibbles seedlings. Keep the hutch run enclosed. Used bedding can go to the heap.",
    "Grazes with company and contributes fibre. Rest the ground to let grass return.",
    "Browses together and rests in shade. Watch the ground cover and water level.",
    "Uses a wallow and drinks from the trough. Avoid compacting wet ground.",
    "Grazes for fibre. Heavy feet can compact saturated soil.",
    "Browses shrubs and rests in shade. Look for damage to low branches.",
    "Returns to the loft at dusk. Only a roof keeps these birds in the field.",
    "Forages for insects. Flies over open fences and visits neighbouring crops."]
# Save columns. Starts and completions are absolute farm minutes. The first
# work period builds posts, the second framing, the last the roof and gate.
enum {KIND,CELL,FENCE,START,READY,COVER,WATER,REST,LOOSE,GOODS_HELD,LAST,TRIPS,COMPANY,TURN,ROOF,TIMBER,COUNT}
enum {NEW,GRAZED,BROWSED,ROOTED,SCRATCHED,HUNTED,VISITED,DRY,RESTED,COMPACTED,QUIET}
const REPORT:Array[String]=["Settling in","Grazed the sward","Nibbled a crop","Rooted soil","Scratched soil","Hunted slugs","Visited flowers","Empty trough","Resting the field","Wet hoof damage","No bloom or too cold"]
var pens:Array[PackedInt64Array]=[]
var revision:=0
const SOLAR:=1
const GUTTER:=2
const PRICES:Array[int]=[0,12,6,18]
const ROOFS:Array[String]=["Plain roof","Solar panels","Rain gutters","Solar + gutters"]

# Rotation in quarter turns keeps panel, gate, foundation and catchment
# cells on the same grid. All dimensions below are half-extents in metres.
static func axis(turn:int)->float:return turn*PI*.5
static func pivot(k:int)->Vector2:return Vector2.ZERO if k==BEE else Vector2(0,1.-span(k))
static func extent(k:int)->Vector2:return Vector2(.87,.58) if k==BEE else Vector2(1.36,.94)
## Imagine turning the whole drawing until the shed is square to the page. Measuring
## the point q from the building is then the same calculation for all four rotations.
static func local(k:int,p:Vector2,turn:int,q:Vector2)->Vector2:
    return (q-p).rotated(axis(turn))-pivot(k)

## Test the footprint plus half a metre around it. Comparing squared distances saves a
## square root. Half a metre squared is 0.25, with a tiny allowance for rounding.
static func clears(k:int,p:Vector2,turn:int,q:Vector2)->bool:
    # Squared distance to the oriented rectangle also rounds the corners.
    return (local(k,p,turn,q).abs()-extent(k)).max(Vector2.ZERO).length_squared()<=.25001

func removed(q:Vector2)->bool:
    for row:PackedInt64Array in pens:
        if clears(row[KIND],site(row),row[TURN],q):return true
    return false

## Divert rain from finished roofs with gutters into available storage. Subtract it
## from the ground beneath the roof so one shower cannot fill both places twice.
func collect(surface:PackedInt32Array,rain:int,space:int,t:int)->int:
    var filled:=0
    for row:PackedInt64Array in pens:
        if filled>=space:break
        if row[READY]>t or not row[ROOF]&GUTTER:continue
        var k:=row[KIND]
        for x:int in range(-1,2):
            if k==BEE and x!=0:continue
            var q:=site(row)+(pivot(k)+Vector2(x,0)).rotated(-axis(row[TURN]))
            var amount:=mini(space-filled,rain)
            surface[V.cell(q)]-=amount
            filled+=amount
    return filled


static func bird(k:int)->bool:return k in [PEAFOWL,HEN,DUCK,GOOSE,TURKEY,QUAIL,PIGEON,GUINEA]
static func grazes(k:int)->bool:return not bird(k) and k not in [BEE,PIG]
# Loft birds range and return. A goat or sheep needs gathering. Animals
# with more weight get a separate steadying step once inside the gate.
static func heavy(k:int)->bool:return large(k) or k==PIG
static func urgent(k:int)->bool:return heavy(k) or k in [GOAT,SHEEP]
static func ranging(k:int)->bool:return k in [PIGEON,GUINEA,PEAFOWL]
static func nettable(k:int)->bool:return bird(k) or k==RABBIT
static func large(k:int)->bool:return k in [CATTLE,HORSE,DONKEY,ALPACA,LLAMA,BUFFALO,YAK,CAMEL]
static func span(k:int)->int:return 1 if k==BEE else (4 if large(k) else 3)
static func cost(k:int,f:int)->int:return 1 if k==BEE else 1+int(large(k))+f
static func hours(k:int,f:int)->int:return 1 if k==BEE else 2+int(large(k))*2+f
static func site(row:PackedInt64Array)->Vector2:return V.position_of(row[CELL])
static func stage(row:PackedInt64Array,t:int)->int:
    return clampi(floori(3.*(t-row[START])/maxi(1,row[READY]-row[START])),0,3)

# Daily odds are gameplay tuning, not real stocking or fencing advice.
# The draw uses only integer inputs so a rewind cannot reroll an escape.
static func risk(k:int,f:int)->int:
    if k==BEE or f==2:return 0
    if k in [PEAFOWL,PIGEON,GUINEA]:return 130 if f==0 else 63
    if k==GOAT:return 104 if f==0 else 9
    if bird(k):return 36 if f==0 else 6
    return 20 if f==0 else 2

static func breaks_out(row:PackedInt64Array,d:int,seed_value:int)->bool:
    var x:=posmod(d*269+row[CELL]*173+row[KIND]*61+seed_value,10007)
    return posmod(x*x*31+x*19,1000)<risk(row[KIND],row[FENCE])

func index(k:int)->int:
    for j:int in pens.size():
        if pens[j][KIND]==k:return j
    return -1

func overlaps(p:Vector2,r:float)->bool:
    for row:PackedInt64Array in pens:
        var d:=(site(row)-p).abs()
        if maxf(d.x,d.y)<span(row[KIND])+r+.65:return true
    return false

func solid(p:Vector2)->bool:
    for row:PackedInt64Array in pens:
        var q:=(p-site(row)).rotated(axis(row[TURN]))
        var k:=row[KIND]
        if k==BEE:
            if absf(q.x)<.86 and absf(q.y)<.57:return true
            continue
        var r:=span(k)
        if absf(q.x)<1.39 and absf(q.y+r-1.03)<.97:return true
        if absf(q.x-r+.89)<.65 and absf(q.y-.45)<.82:return true
        if absf(absf(q.x)-r)<.19 and absf(q.y)<r+.14:return true
        if absf(absf(q.y)-r)<.19 and absf(q.x)<r+.14 and (q.y<0 or absf(q.x)>.72):return true
    return false

func add(k:int,p:Vector2,f:int,t:int,turn:int=0,roof:int=0,timber:int=0)->void:
    pens.append(PackedInt64Array([k,V.cell(p),f,t,t+60*hours(k,f),90,4,0,0,0,NEW,0,0,turn,roof,timber]))
    revision+=1

func escaped()->int:
    var count:=0
    for row:PackedInt64Array in pens:count+=row[LOOSE]
    return count

func pollen(p:Vector2,t:int)->bool:
    var i:=index(BEE)
    return i>=0 and pens[i][READY]<=t and site(pens[i]).distance_squared_to(p)<=100.

func pack()->PackedInt64Array:
    var data:=PackedInt64Array()
    for row:PackedInt64Array in pens:data.append_array(row)
    return data

static func valid(raw:Variant)->bool:
    if not raw is PackedInt64Array:return false
    var data:PackedInt64Array=raw
    if data.size()%COUNT!=0 or data.size()>COUNT*NAMES.size():return false
    var check:=new()
    for j:int in range(0,data.size(),COUNT):
        var row:=data.slice(j,j+COUNT)
        for v:int in row:
            if v<0 or v>9000000000000:return false
        var k:=row[KIND]
        var f:=row[FENCE]
        if k>=NAMES.size() or f>2 or check.index(k)!=-1:return false
        if (k==BEE and f!=0) or (f==2 and not nettable(k)):return false
        if row[CELL]>=V.COUNT or row[READY]-row[START]<hours(k,0)*60 or row[READY]-row[START]>hours(k,f)*60:return false
        if row[TURN]>3 or row[ROOF]>3 or row[TIMBER]>512:return false
        if row[WATER]>4 or row[COVER]>100 or row[REST]>1 or row[LOOSE]>1 or row[COMPANY]>1:return false
        if row[LAST]>=REPORT.size() or row[GOODS_HELD]>99:return false
        var p:=site(row)
        if maxf(absf(p.x),absf(p.y))+span(k)>37. or check.overlaps(p,span(k)):return false
        check.pens.append(row)
    return true

func restore(data:PackedInt64Array)->void:
    pens.clear()
    for j:int in range(0,data.size(),COUNT):pens.append(data.slice(j,j+COUNT))
    revision+=1
