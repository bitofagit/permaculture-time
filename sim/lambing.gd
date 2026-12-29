extends RefCounted
## One ewe, one visiting tup, no population loop. The date alone is enough
## to reconstruct the family in both directions, even on a long seek.
const P:=preload("res://sim/pasture.gd")
const Season:=preload("res://sim/season.gd")
const DAY:=1440
const TERM:=147*DAY
const INTERVAL:=365*DAY
var joined:=-1

func due()->int:
    return joined+TERM

## Return whole days since the due date. A negative answer means there is no lamb yet.
## Zero means the day of birth, so callers should ask whether age is below zero.
func age(now:int)->int:
    if joined<0 or now<due():return -1
    return floori((now-due())/float(DAY))

func count(now:int)->int:
    if age(now)<0:return 0
    # Stable game variety, not odds or a recommendation for real flocks.
    return 2 if posmod(floori(joined/float(DAY))*7+1,5)<2 else 1

func stature(now:int)->float:
    var d:=age(now)
    if d<0:return 0.
    return .43+.22*minf(d/42.,1.)+.29*clampf((d-42.)/168.,0.,1.)

func grazing(now:int)->int:
    return count(now)*(2 if age(now)>=120 else 1) if age(now)>=42 else 0

func issue(yard:P,now:int)->String:
    var n:=yard.index(P.SHEEP)
    if n<0:return "Place a sheep fold to give the ewe a home."
    var pen:=yard.pens[n]
    if pen[P.READY]>now:return "Finish the fold before inviting the ram."
    if joined>=0 and now<due():return "The ewe is expecting."
    if joined>=0 and now<joined+INTERVAL:return "Give the ewe the rest of the year off."
    if pen[P.LOOSE]:return "Bring the stray back through the gate first."
    if pen[P.WATER]==0:return "Fill the trough before the ram visits."
    if pen[P.COVER]<35:return "Rest the ground until at least 35% cover returns."
    return ""

func invite(yard:P,now:int)->bool:
    if issue(yard,now)!="":return false
    joined=now
    return true

static func valid(raw:Variant,now:int,pens:PackedInt64Array)->bool:
    if not raw is int:return false
    var visit:int=raw
    if visit<0 or visit>now:return false
    # The caller has already validated the layout of each pen.
    for i:int in range(0,pens.size(),P.COUNT):
        if pens[i+P.KIND]==P.SHEEP:return pens[i+P.READY]<=visit
    return false
