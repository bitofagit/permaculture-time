extends RefCounted
## The optional scenario block is part of a world snapshot, separate from UI
## preferences. Indices are stable on disk. Add new fields at the end and
## supply a migration before changing BOUNDS or the meaning of a value.
enum { ANNUALS, PERENNIALS, TREES, FROST, WIND, PRICES, NEIGHBOURS, MARKET, SKILLS, TANK, SOLAR, LIGHTNING, WILDLIFE }
# Read the same position across the tables. START is the first selection, BOUNDS is
# the largest allowed index and LABELS supplies the question. For example Neighbours
# starts at index 1, Local.
const BOUNDS:Array[int]=[5,5,5,2,2,2,2,1,1,2,1,1,2]
const RATES:Array[int]=[1,2,5,10,30,100]
const START:Array[int]=[0,0,0,1,1,1,1,1,0,1,1,0,1]
const LABELS:Array[String]=["Annual crops","Other perennials","Fruit and forest trees","Frost injury","Wind stress","Market prices","Neighbours","Market access","Tool practice","Starting water butt","Rooftop solar","Lightning • fantasy","Wildlife effects"]
const OPTIONS:Array[Array]=[[],[],[],["Off","Normal","Double"],["Sheltered","Normal","Exposed"],["Low","Normal","High"],["Solo","Local","Mutual aid"],["Closed","Open"],["Earn tools","All trained"],["Empty","Usual","Full"],["Off","On"],["Off","On"],["Observe only","Gentle","Double"]]
var values:=PackedInt32Array(START)
var active:=false
var help_count:=0

static func valid(raw:Variant) -> bool:
    if not raw is PackedInt32Array:return false
    var settings:PackedInt32Array=raw
    if settings.size()!=BOUNDS.size():return false
    for i:int in BOUNDS.size():
        if settings[i]<0 or settings[i]>BOUNDS[i]:return false
    return true

func choose(raw:PackedInt32Array) -> void:
    active=valid(raw)
    values=raw.duplicate() if active else PackedInt32Array(START)
    help_count=0

func speed(tree:bool,perennial:bool) -> int:
    if not active:return 1
    return RATES[values[TREES if tree else (PERENNIALS if perennial else ANNUALS)]]

func wind() -> float:
    return float(values[WIND])

func neighbours() -> bool:return values[NEIGHBOURS]!=0
func market() -> bool:return values[MARKET]!=0
func mutual() -> bool:return values[NEIGHBOURS]==2
func status(i:int) -> String:
    if i<=TREES:return str(RATES[values[i]])+"×"
    return str(OPTIONS[i][values[i]])
