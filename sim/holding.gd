extends RefCounted
## Small persistent ledgers for the household and the wider valley.
## No off-screen scenes or individual fungal strands enter farm snapshots.
const V:=preload("res://sim/valley.gd")
const S:=preload("res://sim/season.gd")
const P:=preload("res://sim/pasture.gd")
var fields:=P.new()
var roof_time:=0
var groundcover:Dictionary[int,bool]={}
const BIN:=Vector2(-10,14)
const HEARTH:=Vector2(-14,18.8)
const WHEEL:=Vector2(6.0,-32)
const DAY:=1440
const NONE:=0
const NET:=1
const TUNNEL:=2
const LABELS:Array[String]=["Open air","Shade net","Polytunnel"]
const PARTNERS:=["apple","damson","blackcurrant","gooseberry","alpine_strawberry","broad_bean","hazel","climbing_bean","sweetcorn","tomato","potato","rosemary","white_clover","bramble","willow"]
var stamps:=0
var logs:=4
var burn_until:=0
var auto_fire:=false
var green:=2
var brown:=2
var heap:=-1
var extra:=0
# These counts label a subset of the existing green/brown and finished
# stocks. A manure pair never creates a second, spendable pile.
var manure_pairs:=0
var manure_batch:=false
var manure_ready:=0
var batch_length:=0

func heap_record()->PackedInt64Array:
    return PackedInt64Array([manure_pairs,int(manure_batch),manure_ready,batch_length])

static func valid_heap(value:Variant,stock:Variant)->bool:
    var ledger:PackedInt64Array=stock
    if not value is PackedInt64Array or len(value)!=4:return false
    var a:PackedInt64Array=value
    if a[0]<0 or a[0]>mini(ledger[4],ledger[5]) or a[2]<0 or a[2]>ledger[7]:return false
    if a[1] not in [0,1] or a[3] not in [0,90,155]:return false
    return (a[1]==0 and a[3]==0) or (ledger[6]>=0 and a[3]>0)

func restore_heap(a:PackedInt64Array)->void:
    manure_pairs=a[0]
    manure_batch=bool(a[1])
    manure_ready=a[2]
    batch_length=a[3]

var wheel:=false
var remainder_ml:=0
var hydro_wh:=0
var energy:=90
var morale:=65
var health:=70
var effort:=0
var protein_until:=0
var trust:=0
var worker:=0
var spirit:=0
var dog:=false
var herd:=false
var event_week:=-1
var shared:=-1
var cover:=0
var centre:=-1
var money_paid:=0
var last_flow:=0
var last_wet:=-100
var day_meal:=-1
var fragments:=0
var sling:=false
var bow:=false
var targets:=0
var stones:=0
var spent:=0
var work_ready:=0
var pond:=false
var wall:=false
var scans:Dictionary={}
const WALL:=Vector2(10,8)
const FIELDS:Array[String]=["stamps","logs","burn_until","auto_fire","green","brown","heap","extra","wheel","remainder_ml","hydro_wh","energy","morale","health","effort","protein_until","trust","worker","spirit","dog","herd","event_week","shared","cover","centre","money_paid","last_flow","last_wet","day_meal","fragments","sling","bow","targets","stones","spent","work_ready","hens","pigs","ducks","release","hen_days","pig_days","litter","slugs","muck","last_scratched","last_rooted","compacted","duck_auto","pond","wall"]

func pack()->PackedInt64Array:
    var a:=PackedInt64Array()
    for key:String in FIELDS:
        var val:Variant=get(key)
        if val is bool:a.append(1 if val else 0)
        elif val is int:
            var number:int=val
            a.append(number)
    return a

static func valid(data:Variant)->bool:
    if not data is PackedInt64Array:return false
    var a:PackedInt64Array=data
    if a.size()!=FIELDS.size():return false
    for i:int in a.size():
        if a[i]<(-100 if i==27 else (-1 if i in [6,21,22,24,28,36,37,39,45,46] else 0)) or a[i]>9000000000000:return false
    for i:int in [3,8,19,20,30,31,38,48,49,50]:
        if a[i]>1:return false
    for i:int in [11,12,13,18]:
        if a[i]>100:return false
    if a[36]>2 or a[37]>2 or a[43]>100:return false
    if a[23]>0:
        var p:=V.position_of(a[24])
        if maxf(absf(p.x),absf(p.y))>36.:return false
    return a[0]<(1<<30) and a[9]<400000 and a[17]<=2 and a[23]<=2 and a[24]<V.COUNT and (a[23]==0 or a[24]>=0)

func restore(a:PackedInt64Array)->void:
    for i:int in FIELDS.size():
        var k:=FIELDS[i]
        if typeof(get(k))==TYPE_BOOL:set(k,bool(a[i]))
        else:set(k,a[i])

func discoveries()->int:
    var n:=0
    for i:int in 30:n+=int(bool(stamps&(1<<i)))
    return n

func discover(i:int)->bool:
    if i<0 or i>=30 or stamps&(1<<i):return false
    stamps|=1<<i
    morale=mini(100,morale+2)
    return true

func strength()->int:return mini(10,1+floori(effort/18.))
func drill(t:int,shade:bool,hot:bool)->void:
    var cost:=maxi(1,4-floori(strength()/3.)+int(hot and not shade)*2)
    energy=maxi(0,energy-cost)
    effort+=2 if t<protein_until else 1
    if energy==0:morale=maxi(0,morale-1)

func batch_days(t:int)->int:
    if heap<0:return -1
    return maxi(0,ceili((heap-t)/1440.))

func mix(t:int)->String:
    if heap>=0:return "Already breaking down. Give the heap time."
    if green<1 or brown<1:return "Gather greens and dry leaves on a valley walk."
    green-=1
    brown-=1
    var winter:=S.month(t) in [11,0,1]
    manure_batch=manure_pairs>0
    if manure_batch:manure_pairs-=1
    batch_length=155 if winter else 90
    heap=t+batch_length*DAY
    if manure_batch:return "Manure & straw mixed  ·  three portions in %d days"%batch_length
    return "Mixed a heap. Fungi and microbes work more slowly in winter." if winter else "Mixed greens and dry leaves. Check again in 90 days."

func fire(t:int)->bool:
    if logs==0 or burn_until>t:return false
    burn_until=t+8*60
    logs-=1
    return true

func daily(t:int,pennies:int)->int:
    # Once per midnight in both detailed and distant time.
    var cold:=S.month(t) in [11,0,1]
    if cold and auto_fire:fire(t)
    var warm:=not cold or burn_until>t
    var fed:=day_meal==floori(t/1440.)-1
    energy=mini(100,energy+(42 if warm else 24))
    morale=clampi(morale+int(dog)+int(fed)-int(not warm)*2,0,100)
    if worker:
        var paid:=worker==2 and pennies>=3
        if paid:
            pennies-=3
            money_paid+=3
        spirit=clampi(spirit+(-14 if worker==2 and not paid else (-1 if paid else -4))+(-5 if not warm else 0),0,100)
        if spirit<(12 if worker==2 else 30):worker=0
    return pennies

func work_time(t:int,n:int,pennies:int)->int:
    if heap>=0 and t+n>=heap:
        if manure_batch:manure_ready+=3
        manure_batch=false
        batch_length=0
        extra+=3
        heap=-1
    var midnight:=(floori(t/1440.)+1)*DAY
    while midnight<=t+n:
        pennies=daily(midnight,pennies)
        midnight+=DAY
    return pennies

func contains(i:int)->bool:
    if not cover:return false
    var d:=(V.position_of(i)-V.position_of(centre)).abs()
    return d.x<=1. and d.y<=2.

func intercept(surface:PackedInt32Array,rain:int)->void:
    # A 3 x 5 tunnel sheds rain onto the two adjacent banks. The six
    # outside columns land in their nearest gutter. Split the ridge too.
    if cover!=TUNNEL or rain<=0:return
    for z:int in range(-2,3):
        var row:=centre+z*V.N
        for x:int in range(-1,2):surface[row+x]-=rain
        surface[row-2]+=rain+(rain>>1)
        surface[row+2]+=rain*2-(rain>>1)

# 400 litres of outflow per Wh is a coarse illustration of a 2 m drop
# at about 46% overall efficiency. Tanks and standing water never count.
func generate(ml:int,t:int,space:int)->int:
    if not wheel or ml<=0 or space<=0:return 0
    last_flow=ml
    last_wet=t
    var total:=remainder_ml+ml
    var gained:=mini(space,floori(total/400000.))
    remainder_ml=0 if gained==space else total%400000
    hydro_wh+=gained
    return gained

# Household livestock work small strips in the eastern field. Moving the
# chicken tractor or pig hurdles changes the next daily pass, never the past.
const RUNS:Array[Vector2]=[Vector2(13,14),Vector2(19,14),Vector2(25,14)]
const PADDOCKS:Array[Vector2]=[Vector2(13,20),Vector2(19,20),Vector2(25,20)]
const DUCKS:=Vector2(12,2)
const POOL:=Vector2(4,-4)
var hens:=-1
var pigs:=-1
var ducks:=false
var release:=-1
var hen_days:=0
var pig_days:=0
var litter:=0
var slugs:=48
var muck:=0
var last_scratched:=-1
var last_rooted:=-1
var compacted:=0
var duck_auto:=false

func let_out(day:int)->void:
    if not ducks or release==day:return
    release=day
    slugs=maxi(0,slugs-22)
    litter+=1

func in_lane(q:Vector2)->bool:
    return Geometry2D.get_closest_point_to_segment(q,DUCKS,POOL).distance_to(q)<1.8

func improve(t:int,hoe:bool)->void:
    if hoe:hen_days=0
    else:pig_days=0
    work_ready=t

# Activity windows shared by the figures and the pressure model.
func basking(t:int,temp:float)->bool:
    return wall and temp>=10. and posmod(t,DAY)>=480 and posmod(t,DAY)<1080
func hunting(t:int,temp:float)->bool:
    return pond and temp>5. and (posmod(t,DAY)<360 or posmod(t,DAY)>=1140)

# The rota is an opt-in extension. Older ledgers need no padding and
# empty assignments add nothing to farm snapshots or timeline checkpoints.
const JOBS:=["Bedding","Compost","Move hens","Move pigs"]
const RESULTS:=["Waiting for dawn","Bedding collected","Heap started","Hens moved","Pigs moved","No job ready","Taking a break","Pitch blocked","No helper"]
var tasks:=0
var next_task:=0
var last_task:=0
var rounds:=0
func rota()->PackedInt64Array:return PackedInt64Array([tasks,next_task,last_task,rounds])
static func valid_rota(raw:Variant)->bool:
    if not raw is PackedInt64Array:return false
    var data:PackedInt64Array=raw
    return data.size()==4 and data[0] in range(16) and data[1] in range(4) and data[2] in range(RESULTS.size()) and data[3]>=0 and data[3]<9000000000000
func take_bedding()->bool:
    if litter<2:return false
    litter-=2
    manure_pairs+=1
    green+=1
    brown+=1
    return true
