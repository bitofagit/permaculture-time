extends RefCounted
## Nutrients are bounded gameplay indices per square metre, never chemical
## concentrations. A bed only needs storage after the first change.
const V:=preload("res://sim/valley.gd")
const BEANS:=["broad_bean","climbing_bean","white_clover"]
const HUNGRY:=["sweetcorn","winter_cabbage","squash","potato","tomato"]
const MAXIMUM:=Vector3i(100,100,100)
const ELEMENTS:=["N","P","K"]
var available:Dictionary[int,Vector3i]={}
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
    change(i,Vector3i(2,6,8))
    residue[i]=mini(100,(residue[i] if residue.has(i) else 0)+8)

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
    var need:=Vector3i(30,22,27)
    if id in HUNGRY:need=Vector3i(42,30,38)
    elif id in BEANS:need.x=12
    return (need-at(i)).max(Vector3i.ZERO)

func factor(i:int,id:String)->float:
    if not available.has(i):return 1.
    var gap:=limiting(i,id)
    return 1.-minf(.52,gap[gap.max_axis_index()]*.014)

func reading(i:int)->String:
    var n:=at(i)
    return "N %d   P %d   K %d"%[n.x,n.y,n.z]

func limit_note(i:int,id:String)->String:
    var gap:=limiting(i,id)
    if gap==Vector3i.ZERO:return "No nutrient limit"
    return "Low %s · −%d%% growth"%[ELEMENTS[gap.max_axis_index()],roundi(100.*(1.-factor(i,id)))]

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
