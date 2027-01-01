extends RefCounted
## Metres in the valley sheet and minutes on the farm clock. Each position
## stores a planting date followed by four independent last-cut dates.
const REGROW:=180*1440
const COUNT:=4
const HIGH:=1.49
const LOW:=.38
var dates:Dictionary[Vector2,PackedInt64Array]={}

static func species(id:String)->bool:return id in ["hazel","willow","alder"]

static func valid(raw:Variant,minute:int)->bool:
    if not raw is Dictionary:return false
    var records:Dictionary=raw
    if records.size()>120:return false
    for key:Variant in records:
        if not key is Vector2 or not records[key] is PackedInt64Array:return false
        var p:Vector2=key
        var a:PackedInt64Array=records[key]
        if not p.is_finite() or maxf(absf(p.x),absf(p.y))>40. or a.size()!=5:return false
        if a[0]< -1 or a[0]>minute:return false
        for i:int in range(1,5):
            if a[i]< -1 or a[i]>minute or (a[i]>=0 and a[i]<a[0]):return false
    return true

static func direction(p:Vector2,i:int)->Vector2:
    return Vector2.from_angle(p.x*.71+p.y*.32+i*PI*.5)

static func union_height(i:int)->float:return HIGH+i*.091

func fraction(p:Vector2,born:int,i:int,minute:int)->float:
    if not dates.has(p):return 1.
    var row:=dates[p]
    if row[0]!=born or row[i+1]<0:return 1.
    return clampf(float(minute-row[i+1])/REGROW,0.,1.)

func next_limb(p:Vector2,born:int,minute:int,side:Vector2)->int:
    var best:=-INF
    var limb:=-1
    for i:int in COUNT:
        if fraction(p,born,i,minute)<1.:continue
        var alignment:=direction(p,i).dot(side)
        if alignment>best:
            limb=i
            best=alignment
    return limb

func prune(p:Vector2,born:int,i:int,minute:int)->void:
    if not dates.has(p) or dates[p][0]!=born:
        dates[p]=PackedInt64Array([born,-1,-1,-1,-1])
    dates[p][i+1]=minute

func living(sites:PackedVector2Array)->Dictionary[Vector2,PackedInt64Array]:
    var records:Dictionary[Vector2,PackedInt64Array]={}
    for p:Vector2 in dates:
        if dates[p][0]<0 or sites.has(p):records[p]=dates[p]
    return records

func forget(p:Vector2)->void:
    dates.erase(p)
