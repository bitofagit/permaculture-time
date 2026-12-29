extends RefCounted
## A plug is a nursery-grown young plant. These are separate persistent
## records, so adding a wildflower never renumbers a saved seed or job.
const S:=preload("res://sim/season.gd")
const V:=preload("res://sim/valley.gd")
const NAMES:Array[String]=["Raised bed","Tyre planter","Herb spiral","Hügelkultur","Oxeye daisy","Bird’s-foot trefoil","Common knapweed","Red clover","Yarrow","Meadow buttercup","Cowslip","Harebell","Selfheal","Lady’s bedstraw","Foxglove","Ragged-robin"]
const NOTES:Array[String]=[
    "Timber edges lift the root zone. In this model it drains sooner and can dry out sooner. Try carrots and compare with open soil.",
    "A removable flower pot sits inside a salvaged tyre. Habitat flowers only. Keep food crops in clean soil elsewhere.",
    "A stone curl gives a higher, drier centre and a lower skirt. Compare rosemary near the top with water mint at the foot.",
    "Logs under a soil ridge slowly settle. Water and yield benefits vary. Check this bed against a flat patch over time.",
    "A yellow disc ringed with white rays. Look for tall stems in hay meadows and on verges.",
    "Low spreading shoots and yellow pea flowers. Watch for the group of pods that gives this plant its name.",
    "A purple brush of tiny florets over a dark, rounded base. Compare the flower head with red clover.",
    "Look for leaves in threes and rounded pink heads. A meadow legume visited by long-tongued bees.",
    "Flat clusters of small pale flowers. Look lower down for the finely divided leaves.",
    "Five glossy yellow petals on tall branching stems. Look for it among the grasses of a damp meadow.",
    "Nodding yellow tubes above a low rosette. Look for them in spring on open grassland.",
    "A fine stem carries nodding blue bells. Look on dry grassy banks in summer.",
    "A short violet spike above paired leaves. This is one flower to look for in short turf.",
    "Tiny yellow flowers in sprays. See how the narrow leaves grow in rings around the stem.",
    "Tubular flowers hang down one side of a tall spike. A woodland edge plant. Poisonous, for observation only.",
    "Torn-looking pink petals on slender stems. Look in damp pasture and wet hay meadows."
]
const LATIN:Array[String]=["Leucanthemum vulgare","Lotus corniculatus","Centaurea nigra","Trifolium pratense","Achillea millefolium","Ranunculus acris","Primula veris","Campanula rotundifolia","Prunella vulgaris","Galium verum","Digitalis purpurea","Lychnis flos-cuculi"]
const MONTHS:Array[String]=["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]
const FIRST:Array[int]=[6,5,6,5,6,4,4,7,6,6,6,5]
const LAST:Array[int]=[9,9,9,10,11,10,5,9,10,9,9,8]
const HEIGHT:Array[float]=[.66,.26,.71,.38,.60,.61,.28,.32,.21,.47,1.33,.58]
const RADIUS:Array[float]=[1.31,.53,1.45,1.52]
const WILD:Array[Vector2]=[Vector2(1.55,18.45),Vector2(-2.7,20.1),Vector2(8.2,16.2),Vector2(6.8,18.9),Vector2(4.7,14.4),Vector2(5.8,10.7),Vector2(8.1,15.9),Vector2(-3,8.2),Vector2(-1.4,17.1),Vector2(-3.2,4.1),Vector2(13.6,12.7),Vector2(5.3,6.7)]
const MAX:=72
var rows:Array=[]
var found:=0

static func valid(value:Variant)->bool:
    if not value is Array:return false
    var list:Array=value
    if list.size()!=2 or not list[0] is int or list[0]<0 or list[0]>=4096 or not list[1] is Array:return false
    var all:Array=list[1]
    if all.size()>MAX:return false
    for item:Variant in all:
        if not item is Array:return false
        var row:Array=item
        if row.size()!=3 or not row[0] is Vector2 or not row[1] is int or not row[2] is int:return false
        var at:Vector2=row[0]
        if not at.is_finite() or maxf(absf(at.x),absf(at.y))>37. or row[1]<0 or row[1]>=NAMES.size() or row[2]<0:return false
    return true

static func window(k:int)->String:
    return MONTHS[FIRST[k-4]-1]+" – "+MONTHS[LAST[k-4]-1]

static func flowers(k:int,minute:int)->bool:
    var m:=S.month(minute)+1
    return m>=FIRST[k-4] and m<=LAST[k-4]

static func size_at(k:int,planted:int,minute:int)->float:
    var age:=maxf(0.,(minute-planted)/1440.)
    if k==3:return 1.-.28*smoothstep(45.,860.,age)
    if k<4:return 1.
    return .38+.62*smoothstep(0.,68. if k==14 else 34.,age)

static func profile(k:int,d:Vector2)->float:
    match k:
        0:return .356 if absf(d.x)<1.33 and absf(d.y)<.87 else 0.
        1:return .45 if d.length()<.53 else 0.
        2:return .105+.73*(1.-smoothstep(0.,1.46,d.length())) if d.length()<1.46 else 0.
        3:return .72*(1.-smoothstep(.0,1.,Vector2(d.x/1.55,d.y/.94).length()))
    return 0.

func bed(p:Vector2)->int:
    for i:int in rows.size():
        var row:Array=rows[i]
        var k:int=row[1]
        var at:Vector2=row[0]
        if k<4 and profile(k,p-at)>.001:return i
    return -1

func lift(p:Vector2,time:int)->float:
    var idx:=bed(p)
    if idx<0:return 0.
    var row:Array=rows[idx]
    var at:Vector2=row[0]
    var k:int=row[1]
    var born:int=row[2]
    return profile(k,p-at)*size_at(k,born,time)

func conflict(p:Vector2,tree:bool)->String:
    var idx:=bed(p)
    if idx>=0 and rows[idx][1]==1:return "Tyre pot   ·   Choose a meadow flower from Beds"
    if idx>=0 and tree:return "Leave trees room to root in open ground"
    for row:Array in rows:
        var at:Vector2=row[0]
        if row[1]>=4 and at.distance_squared_to(p)<.16:return "A wildflower is growing here"
    return ""

func space(p:Vector2,k:int)->String:
    if rows.size()>=MAX:return "No more space in the nursery"
    for row:Array in rows:
        var at:Vector2=row[0]
        var other:int=row[1]
        if k>=4 and other<4:continue
        var margin:=(RADIUS[k]+.24 if k<4 else .23)+(RADIUS[other]+.24 if other<4 else .23)
        if p.distance_to(at)<margin:return "Leave room for the other planting"
    return ""

# An illustrative rooting modifier, never extra water in the rain ledger.
# A raised crown trades better aeration for more exposure in a dry spell.
func factor(p:Vector2,time:int,dry:bool,wet:bool)->float:
    if rows.is_empty():return 1.
    var h:=lift(p,time)
    if dry:return 1.-.22*h
    if wet:return 1.+.14*h
    return 1.

func in_flower(p:Vector2,minute:int)->bool:
    for row:Array in rows:
        var k:int=row[1]
        var at:Vector2=row[0]
        var born:int=row[2]
        if k>=4 and flowers(k,minute) and size_at(k,born,minute)>.79 and p.distance_squared_to(at)<6.25:return true
    return false
