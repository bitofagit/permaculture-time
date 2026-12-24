extends RefCounted
## Only the dates of verge cuts are saved. A planted bush keeps its own
## existing growth record. Scenery and the original apple are never targets.
const V:=preload("res://sim/valley.gd")
const W:=preload("res://sim/walk.gd")
enum {NONE,SCYTHE,TRIM,CLIP,SAW}
const NAMES:Array[String]=["","Scythe","Strimmer","Hedge trimmer","Chainsaw"]
const HINTS:Array[String]=["","Wide sweep through soft growth","Tight cut around beds","Shape established bushes","Hold on a mature woody stem"]
const TYPES:Array[String]=["bracken","grass","himalayan_balsam","bramble","hazel"]
const LABELS:Array[String]=["Bracken","Grass","Himalayan balsam","Bramble","Hazel"]
const DAYS:Array[int]=[41,14,220,65,365]
const VERGES:Array[Vector2]=[Vector2(-11,10),Vector2(-8,10),Vector2(10,-3),Vector2(-5,10)]
const SOFT:=["bracken","grass","nettle","himalayan_balsam","reed","dandelion"]
const HEDGES:=["bramble","hazel","blackcurrant","gooseberry","willow","heather"]
const TIMES:Array[float]=[0.,.68,.19,.33,1.05]
var tool:int=NONE
var target:=Vector2.INF
var label:=""
var progress:=0.
var contact:=Vector2.INF
var stroke:=0.
var strike:=Vector2.INF
var wood:=false
var sites:=PackedVector2Array()
var kinds:=PackedInt32Array()
var near:=Vector2.INF

func _init()->void:
    for index:int in VERGES.size():
        for j:int in 6:
            sites.append(VERGES[index]+Vector2((j%3-1)*.79,(j>>1)*.71))
            var kind:int=([0,1,2,3,3,4][j] if index==2 else ([0,1,0,0,1,1][j] if index<2 else [3,3,4,3,4,3][j]))
            kinds.append(kind)

func regrowth(w:W,i:int)->float:
    if not w.holding.cut_dates.has(i):return 1.
    return clampf(float(w.minute-w.holding.cut_dates[i])/(1440.*DAYS[kinds[i]]),.035,1.)

func standing(w:W,i:int)->bool:
    var p:=sites[i]
    return w.practicable(V.cell(p)) and not w.holding.fields.removed(p) and w.garden.nearest(p,.68)<0

func supports(id:String)->bool:
    if tool==SAW:return id in ["hazel","willow","alder"]
    if tool==CLIP:return id in HEDGES
    return id in SOFT or (id=="bramble" and tool==TRIM)

func arc(p:Vector2,origin:Vector2,f:Vector2)->float:
    var gap:=p-origin
    var depth:=gap.dot(f)
    var width:=absf(gap.cross(f))
    if depth<.35 or depth>2.25 or width>(1.29 if tool==SCYTHE else (.34 if tool==SAW else .54)):return INF
    return absf(depth-1.51)*.57+width

func select(w:W,f:Vector2)->Array[int]:
    var targets:Array[int]=[]
    var best:=INF
    var nearest:=INF
    var index:=0
    target=Vector2.INF
    near=Vector2.INF
    label=""
    # Negative keys are wild tufts. Positive keys are cultivated stems.
    for i:int in range(-sites.size(),w.garden.sites.size()):
        if i==0:continue
        var j:=-i-1
        var id:=TYPES[kinds[j]] if i<0 else w.garden.card(i).id
        if not supports(id):continue
        var p:=sites[j] if i<0 else w.garden.sites[i]
        if i<0:
            if regrowth(w,j)<.56 or not standing(w,j):continue
        elif w.garden.stage(i)<(4 if tool==SAW else 3):continue
        var dist:=p.distance_squared_to(w.player)
        if dist<nearest:
            nearest=dist
            near=p
        var score:=arc(p,w.player,f)
        if not is_finite(score):continue
        if tool==SCYTHE:targets.append(i)
        if score<best:
            best=score
            index=i
            target=p
            label=LABELS[kinds[j]] if i<0 else w.garden.card(i).title
    if tool!=SCYTHE and index:targets.append(index)
    return targets

func reset()->void:
    progress=0.
    contact=Vector2.INF
    stroke=0.

func work(w:W,targets:Array[int],dt:float)->String:
    if contact!=target:
        progress=0.
        contact=target
    if targets.is_empty():
        if stroke<=0.:stroke=1.
        return ""
    if tool==SAW:
        progress+=dt/TIMES[SAW]
        if progress<1.:return ""
    elif stroke>.06:return ""
    strike=target
    progress=0.
    stroke=1.
    wood=tool==SAW
    var logs:=0
    var greens:=0
    var contained:=0
    # Descending indices keep annual removals from shifting later targets.
    targets.sort()
    targets.reverse()
    for i:int in targets:
        var id:=TYPES[kinds[-i-1]] if i<0 else w.garden.card(i).id
        if i<0:w.holding.cut_dates[-i-1]=w.minute
        elif id=="himalayan_balsam":w.garden.lift_plant(i)
        else:
            w.garden.ages[i]=w.garden.card(i).levels[2 if tool==CLIP else 1]
            w.garden.remainder[i]=0
        if id=="himalayan_balsam":contained+=1
        elif wood:logs+=1
        else:greens+=1
    w.garden.refresh()
    w.holding.logs+=logs
    w.holding.green+=greens
    var result:="Coppiced   ·   +%d wood"%logs if wood else ("Trimmed" if tool==CLIP else "Cut")
    if greens:result+="   ·   +%d greens for the heap"%greens
    if contained:result+="   ·   Balsam kept separate"
    return result
