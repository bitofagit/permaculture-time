extends RefCounted
## Nutrients are bounded gameplay indices per square metre, never chemical
## concentrations. A bed only needs storage after the first change.
const V:=preload("res://sim/valley.gd")
const BEANS:=["broad_bean","climbing_bean","white_clover"]
const HUNGRY:=["sweetcorn","winter_cabbage","squash","potato","tomato"]
const MAXIMUM:=Vector3i(100,100,100)
const ELEMENTS:=["N","P","K"]
# Vector3i groups three whole numbers. Here x is nitrogen, y is phosphorus and z is
# potassium. These are scores for play. A missing cell uses the baseline value.
var available:Dictionary[int,Vector3i]={}
# Last application per bed. The saved before reading is historical, while
# current nutrient pools also reflect subsequent uptake and decomposition.
var dressings:Dictionary[int,PackedInt64Array]={}
const STAMP:=0
const MANURE:=1
const OLD_N:=2
const OLD_P:=3
const OLD_K:=4
const CROP:=5
const PLANTED:=6
const PROGRESS:=7
const RECORD:=8
const FAST:=Vector3i(2,6,8)
const SLOW:=8
var residue:Dictionary[int,int]={}
var living:Dictionary[int,bool]={} # derived from emerged squash, never saved
var ivy:Dictionary[int,int]={} # cell → effective growth, 0..1000
const Stone:=preload("res://sim/footholds.gd")

static func baseline(i:int)->Vector3i:
    var p:=V.position_of(i)
    var clay:=V.clay(p.x,p.y)
    return Vector3i(52+roundi(16.*clay),58+roundi(8.*clay),51+roundi(23.*clay))

func at(i:int)->Vector3i:
    return available[i] if available.has(i) else baseline(i)

func change(i:int,amount:Vector3i)->void:
    available[i]=(at(i)+amount).clamp(Vector3i.ZERO,MAXIMUM)

func feed(i:int)->void:
    change(i,FAST)
    residue[i]=mini(100,(residue[i] if residue.has(i) else 0)+SLOW)

func dress(i:int,t:int,manure:bool,kind:int,planted:int,progress:int)->void:
    var old:=at(i)
    dressings[i]=PackedInt64Array([t,int(manure),old.x,old.y,old.z,kind,planted,progress])
    feed(i)

func pack_dressings()->PackedInt64Array:
    var out:=PackedInt64Array()
    var keys:=dressings.keys()
    keys.sort()
    for i:int in keys:
        out.append(i)
        out.append_array(dressings[i])
    return out

static func valid_dressings(value:Variant,types:int)->bool:
    if not value is PackedInt64Array:return false
    var a:PackedInt64Array=value
    var stride:=1+RECORD
    if a.size()%stride or a.size()>V.COUNT*stride:return false
    for j:int in range(0,a.size(),stride):
        if a[j]<0 or a[j]>=V.COUNT or (j and a[j]<=a[j-stride]):return false
        var k:=j+1
        if a[k]<0 or a[k]>9000000000000 or a[k+MANURE] not in [0,1]:return false
        if a[k+CROP]<-1 or a[k+CROP]>=types or a[k+PLANTED]>a[k]:return false
        for n:int in [OLD_N,OLD_P,OLD_K,PROGRESS]:
            if a[k+n]<0 or a[k+n]>100:return false
    return true

func restore_dressings(data:PackedInt64Array)->void:
    dressings.clear()
    for j:int in range(0,data.size(),1+RECORD):
        dressings[data[j]]=data.slice(j+1,j+1+RECORD)

## Subtract the cost of reaching a new growth stage. The negative sign in change(i,
## -demand) means the plant takes nutrients out of the available supply.
func uptake(i:int,id:String,step:int)->void:
    # Charge a newly reached stage exactly once, even under hourly replay.
    var demand:=Vector3i(3,1,2)
    if id in HUNGRY:demand=Vector3i(6,2,4)
    elif id in BEANS:demand=Vector3i(1,1,2)
    # A shoot has only a fraction of its eventual leaf area. Charge the
    # small establishment cost once, then use the crop demand at Leaves.
    if step==1:demand=Vector3i.ONE
    if step>=4:demand.z+=2
    change(i,-demand)

## Leave a small store of residue when a legume is harvested. The next function
## releases nitrogen gradually on suitable mornings, so a neighbour does not receive
## it all at planting time.
func leave_roots(i:int)->void:
    residue[i]=mini(100,(residue[i] if residue.has(i) else 0)+10)

func dawn(soil:PackedInt32Array,temp:float,season:int)->void:
    if temp>=5.:
        for i:int in residue.keys():
            if soil[i]<2500 or soil[i]>20000 or at(i).x>=100:continue
            change(i,Vector3i(1,0,0))
            residue[i]-=1
            if not residue[i]:residue.erase(i)
    if temp>3.:
        for i:int in ivy:
            if soil[i]>23000:continue
            ivy[i]=mini(1000,ivy[i]+(season if soil[i]>=2800 else floori(season*.3)))

static func wall(p:Vector2)->Vector2:
    var out:=Vector2.INF
    var reach:=1.56
    for j:int in Stone.WALLS.size():
        if not Stone.wall_at(j,p.x):continue
        var z:=Stone.WALLS[j]+(0. if not j else 2.8*sin(.16*p.x))
        if absf(z-p.y)<reach:
            reach=absf(z-p.y)
            out=Vector2(j,signf(p.y-z) if p.y!=z else 1.)
    return out

func limiting(i:int,id:String)->Vector3i:
    return deficiency(at(i),id)

static func deficiency(stock:Vector3i,id:String)->Vector3i:
    var need:=Vector3i(30,22,27)
    if id in HUNGRY:need=Vector3i(42,30,38)
    elif id in BEANS:need.x=12
    return (need-stock).max(Vector3i.ZERO)

static func loss_fraction(stock:Vector3i,id:String)->float:
    var gap:=deficiency(stock,id)
    return minf(.52,gap[gap.max_axis_index()]*.014)

static func penalty(stock:Vector3i,id:String)->int:
    return roundi(100.*loss_fraction(stock,id))

func factor(i:int,id:String)->float:
    if not available.has(i):return 1.
    return 1.-loss_fraction(at(i),id)

func reading(i:int)->String:
    var n:=at(i)
    return "N %d   P %d   K %d"%[n.x,n.y,n.z]

func limit_note(i:int,id:String)->String:
    var gap:=limiting(i,id)
    if gap==Vector3i.ZERO:return "No nutrient limit"
    return "Low %s · −%d%% growth"%[ELEMENTS[gap.max_axis_index()],penalty(at(i),id)]

func pack()->PackedInt32Array:
    var data:=PackedInt32Array()
    var keys:=available.keys()
    for i:int in residue:
        if not available.has(i):keys.append(i)
    for i:int in ivy:
        if not available.has(i) and not residue.has(i):keys.append(i)
    keys.sort()
    for i:int in keys:
        var n:=at(i)
        data.append_array(PackedInt32Array([i,n.x,n.y,n.z,residue.get(i,0),ivy.get(i,-1)]))
    return data

static func valid(value:Variant)->bool:
    if not value is PackedInt32Array:return false
    var data:PackedInt32Array=value
    if data.size()%6 or data.size()>6*V.COUNT:return false
    var vines:=0
    for j:int in range(0,data.size(),6):
        if data[j]<0 or data[j]>=V.COUNT or (j>0 and data[j]<=data[j-6]):return false
        for n:int in range(1,5):
            if data[j+n]<0 or data[j+n]>100:return false
        if data[j+5]<-1 or data[j+5]>1000:return false
        if data[j+5]>=0:vines+=1
    return vines<=16

func restore(data:PackedInt32Array)->void:
    available.clear()
    residue.clear()
    ivy.clear()
    for j:int in range(0,data.size(),6):
        var cell:=data[j]
        available[cell]=Vector3i(data[j+1],data[j+2],data[j+3])
        if data[j+4]:residue[cell]=data[j+4]
        if data[j+5]>=0:ivy[cell]=data[j+5]
