extends RefCounted
## Mossbeck's outlying fields use a daily budget per parcel. These are game
## pressure indices, never readings of contaminants or safe-to-eat thresholds.
## Keep the whole book in the world snapshot. A forecast must not touch disk.
# The four entries in each of FIELDS, FIX and WHY correspond by position. For example,
# index 2 links the Big Field, a cover crop and the explanation that describes it.
const FIELDS:Array[String]=["Kiln Close","Beck Pasture","The Big Field","Lower Ings"]
const FIX:Array[String]=["Sow a clover ley","Lay a willow margin","Drill a cover crop","Replant the wet meadow"]
const WHY:Array[String]=["Bare wheelings shed rain. Keep living roots in the soil.","Slow runoff before it reaches the beck.","Take up surplus nitrogen and cover the fallow rows.","Give floodwater room to spread amongst the rushes."]
const WORK:Array[String]=["Bale the last straw","Haul feed to the mill","Lift the last beet"]
const GROSS:Array[int]=[21,27,32]
const FUEL:Array[int]=[3,5,6]
const BILL:=8
const CENTRE:=Vector2(6.7,18.5)
var active:=false
# Optional foot survey. Stable bit order is independent of prop creation.
const SURVEY:Array[String]=["Soil window","Willow hurdle","Beck samples","Plug nursery"]
const TESTS:Array[Vector2]=[Vector2(-48,-8),Vector2(-34,-67),Vector2(-1,-72),Vector2(-72,-67)]
var samples:=0
## Treat samples as a set of switches. The expression 1 << i selects just switch i.
## The & checks whether that switch is already on.
func next_sample()->int:
    for i:int in SURVEY.size():
        if not samples&(1<<i):return i
    return -1

func record(tag:String)->String:
    var i:=SURVEY.find(tag)
    if not active or i<0 or samples&(1<<i):return ""
    samples|=1<<i
    if next_sample()==-1:
        bundles+=1
        return "Four notes! Nell leaves a seed kit at the nursery.   +1 kit"
    return "Beck walk   ·   %d / 4   ·   %s"%[count_notes(),tag]

func count_notes()->int:
    var result:=0
    for i:int in SURVEY.size():result+=1 if samples&(1<<i) else 0
    return result

var inspected:=false
var sown:=false
var pages:=0
var arrears:=54
var due:=28
var payments:=0
var income:=0
var fuel:=0
var dividend:=0
var timber:=2
var bundles:=1
var crates:=0
var sold:=0
var pressure:=89
var nitrogen:=92
var residues:=86
var orders:=PackedInt64Array([0,0,0])
var start:=PackedInt64Array([-1,-1,-1,-1])
var passes:=PackedInt64Array([0,0,0,0,0,0,0])

func in_plot(p:Vector2)->bool:
    return active and CENTRE.distance_to(p)<4.25

## Return a fraction from zero to one for the repair. Day 14 of a 28-day recovery is
## halfway. A negative start means nobody has begun that job.
func progress(i:int,day:int)->float:
    if start[i]<0:return 0.
    return clampf(float(day-start[i])/28.,0.,1.)

func share(day:int)->int:
    var sum_paid:=0
    for i:int in 4:
        if progress(i,day)>=1.:sum_paid+=4
    return sum_paid

func dawn(day:int,cash:int)->int:
    # Repayment of inherited arrears is voluntary. Unpaid upkeep has a
    # ceiling so a year of experimentation cannot put a farm beyond reach.
    if day>=due:
        var rent:=share(day)
        dividend+=rent
        cash+=rent
        var paid:=mini(cash,BILL)
        arrears=mini(96,arrears+BILL-paid)
        payments+=paid
        cash-=paid
        due+=28
    if day%3==0 and start[2]>=0:nitrogen=maxi(12,nitrogen-2)
    if day%6==0 and start[0]>=0:residues=maxi(16,residues-2)
    var load_index:=roundi((nitrogen+residues)*.5-24.*progress(1,day)-15.*progress(3,day))
    pressure=int(move_toward(pressure,maxi(5,load_index),1.))
    return cash

func price(i:int)->int:
    return [5,8,7,10][i]

func ready(job:int,day:int,cash:int)->bool:
    if job<0 or job>=7:return false
    if job<3:return day>=orders[job]
    return inspected and sown and start[job-3]<0 and bundles>0 and cash>=price(job-3)

func finish(job:int,day:int,cash:int)->int:
    if not ready(job,day,cash):return cash
    passes[job]=0
    if job<3:
        orders[job]=day+7
        income+=GROSS[job]
        fuel+=FUEL[job]
        timber+=1
        return cash+GROSS[job]-FUEL[job]
    bundles-=1
    start[job-3]=day
    return cash-price(job-3)

func pack()->PackedInt64Array:
    var a:=PackedInt64Array([1,int(inspected),int(sown),pages,arrears,due,payments,income,fuel,dividend,timber,bundles,crates,sold,pressure,nitrogen,residues])
    a.append_array(orders)
    a.append_array(start)
    a.append_array(passes)
    # Write the previous form until a player actually records a sample.
    if samples>0:
        a[0]=2
        a.append(samples)
    return a

static func valid(raw:Variant)->bool:
    if not raw is PackedInt64Array:return false
    var a:PackedInt64Array=raw
    if not ((a.size()==31 and a[0]==1) or (a.size()==32 and a[0]==2 and a[31]<=15)):return false
    if a[1]>1 or a[2]>1 or a[3]>=1024 or a[4]>96 or a[5]<1:return false
    for i:int in a.size():
        if a[i]<(-1 if i>=20 and i<24 else 0) or a[i]>2147483647:return false
        if i>=14 and i<=16 and a[i]>100:return false
        if i>=24 and i<31 and a[i]>=6:return false
    return true

func restore(a:PackedInt64Array)->void:
    active=true
    inspected=a[1]==1
    sown=a[2]==1
    pages=a[3]
    arrears=a[4]
    due=a[5]
    payments=a[6]
    income=a[7]
    fuel=a[8]
    dividend=a[9]
    timber=a[10]
    bundles=a[11]
    crates=a[12]
    sold=a[13]
    pressure=a[14]
    nitrogen=a[15]
    residues=a[16]
    orders=a.slice(17,20)
    start=a.slice(20,24)
    passes=a.slice(24,31)
    samples=a[31] if a.size()==32 else 0
