extends RefCounted
const Leys:=preload("res://sim/leys.gd")
var leys:=Leys.new()
const Lambing:=preload("res://sim/lambing.gd")
var lambing:=Lambing.new()
## Small persistent ledgers for the household and the wider valley.
## No off-screen scenes or individual fungal strands enter farm snapshots.
const V:=preload("res://sim/valley.gd")
const S:=preload("res://sim/season.gd")
const P:=preload("res://sim/pasture.gd")
var fields:=P.new()
const Cart:=preload("res://sim/barrow.gd")
var barrow:=Cart.new()
const Pollard:=preload("res://sim/pollard.gd")
var pollards:=Pollard.new()
var cut_dates:Dictionary[int,int]={}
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

## Start a compost batch and remember its finish time in farm minutes. This lets the
## heap keep maturing even if nobody is watching it.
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
        # Warm lodgings and fair wages let the household look after itself.
        # Volunteers tire faster. Cold nights and missed wages still matter.
        var change:=-14 if worker==2 and not paid else (-1 if paid else -4)
        if warm and (worker==1 or paid):change+=1 if paid else 3
        spirit=clampi(spirit+change+(-5 if not warm else 0),0,100)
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
# Centre the open water just downslope of the old wildlife marker.
const MERE:=POOL+Vector2(-.86,-.23)
static func bank_y()->float:return V.height(POOL.x,POOL.y)+.42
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

# Derived on construction/load. Only pen position and rotation are saved.
const LANE:=1.8
var walk_to_water:=PackedVector2Array()
func housed(t:int)->bool:
    var j:=fields.index(P.DUCK)
    return j>=0 and t>=fields.pens[j][P.READY]

func lane(t:int)->PackedVector2Array:
    return walk_to_water if housed(t) else PackedVector2Array([DUCKS,MERE])

static func on_path(q:Vector2,path:PackedVector2Array)->bool:
    for i:int in range(1,path.size()):
        if Geometry2D.get_closest_point_to_segment(q,path[i-1],path[i]).distance_squared_to(q)<LANE*LANE:return true
    return false

static func follow(path:PackedVector2Array,distance:float)->Vector2:
    if path.is_empty():return DUCKS
    for i:int in range(1,path.size()):
        var step:=path[i-1].distance_to(path[i])
        if step>=distance:return path[i-1].move_toward(path[i],distance)
        distance-=step
    return path[-1]

func let_out(day:int,t:int=-1)->void:
    var ready:=housed(t)
    if (not ducks and not ready) or release==day:return
    if ready and walk_to_water.is_empty():return
    release=day
    slugs=maxi(0,slugs-22)
    # Housed flocks already contribute on the pasture round.
    if not ready:add_litter(Cart.DUCKS,1)

func in_lane(q:Vector2,t:int=-1)->bool:
    if housed(t):return on_path(q,walk_to_water)
    return Geometry2D.get_closest_point_to_segment(q,DUCKS,MERE).distance_to(q)<LANE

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
# Legacy runs and player-built pens each have a distinct source ID.
# Built pens are keyed by species, so reordering a save cannot move a pile.
static func in_bin(p:Vector2)->bool:
    var gap:=(p-BIN).abs()
    return gap.x<1.29 and gap.y<.65

func bed_at(source:int,t:int)->Vector2:
    match source:
        Cart.HENS:return RUNS[hens]+Vector2(.15,1.62) if hens>=0 else Vector2.INF
        Cart.PIGS:return PADDOCKS[pigs]+Vector2(0.,1.86) if pigs>=0 else Vector2.INF
        Cart.DUCKS:return DUCKS+Vector2(0.,1.28) if ducks else Vector2.INF
    var k:=source-Cart.FIRST_PEN
    var index:=fields.index(k)
    if index<0 or k==P.BEE:return Vector2.INF
    var row:=fields.pens[index]
    if t<row[P.READY]:return Vector2.INF
    return P.site(row)+Vector2(0,P.span(k)-.35).rotated(-P.axis(row[P.TURN]))

func recover_bedding(t:int)->void:
    # Older farms saved a shared count only. Distribute that one count
    # over present livestock gates so it can be mucked out by hand. With
    # no occupied gate, it stays in the original shared store.
    if not litter:return
    var gates:Array[int]=[]
    for k:int in Cart.BEDS:
        if bed_at(k,t).is_finite():gates.append(k)
    if gates.is_empty():return
    @warning_ignore("integer_division")
    var share:=litter/gates.size()
    for k:int in gates.size():
        barrow.bedding[gates[k]]=share+int(k<litter%gates.size())

func bed_title(source:int)->String:
    if source<Cart.FIRST_PEN:return str(["Hen run","Pig hurdles","Duck run"][source])
    return P.HOMES[source-Cart.FIRST_PEN]

func add_litter(source:int,n:int)->void:
    litter+=n
    barrow.bedding[source]+=n

func muck_out(source:int,t:int)->bool:
    if litter<1 or source<0 or source>=Cart.BEDS or not bed_at(source,t).is_finite():return false
    if not barrow.collect(source):return false
    litter-=1
    return true

func bag_pair()->void:
    manure_pairs+=1
    green+=1
    brown+=1

func take_bedding()->bool:
    if litter<2:return false
    litter-=2
    barrow.use_shared(barrow.assigned()-litter)
    bag_pair()
    return true

# A tipped half-load waits under the left-hand slats. A full pair starts
# a free heap. Later pairs stay bagged rather than restarting its clock.
## Count forkfuls delivered. A single forkful waits. A pair can feed a new batch or be
## saved while the current batch finishes. Follow mix() to see how winter affects the
## wait.
func tip_barrow(t:int)->String:
    if not barrow.raw:return ""
    barrow.waiting+=barrow.raw
    barrow.raw=0
    if barrow.waiting<2:return "One forkful in the bay   ·   Bring one more"
    barrow.waiting-=2
    bag_pair()
    if heap<0:return mix(t)
    return "Next batch bagged   ·   This heap keeps its original ready date"

func heap_progress(t:int)->float:
    if heap<0:return 0.
    var days:=batch_length if batch_length else (155 if batch_days(t)>90 else 90)
    return clampf(1.-float(heap-t)/(days*DAY),0.,1.)
