extends RefCounted
## Only discoveries and rewards persist on the farm. Animals and mesh
## transforms belong to the excursion, never to a farm replay checkpoint.
const NAMES:Array[String]=["Robin","Lapwing","Curlew","Kestrel","Brown hare","Roe deer","Red fox"]
const MODELS:Array[String]=["robin","lapwing","curlew","kestrel","hare","roe","fox"]
const SIGNS:Array[String]=[
    "Orange breast. Pause by the hedge and watch it hop down to feed.",
    "Look for a fine crest and dark, greenish wings on the open meadow.",
    "A long downcurved bill dips towards the damp margin of the beck.",
    "Watch the beating wings as it holds position above the grass.",
    "Long ears, a low crouch, then a bounding dash across the field.",
    "Browses near the trees. Its head lifts when you approach.",
    "Look for a pale-tipped brush moving along the boundary."
]
const GOODS:Array[String]=["bramble","hazel","alpine_strawberry"]
const CROP:Array[String]=["Blackberries","Hazelnuts","Wild strawberries"]
const INTERVALS:Array[Vector2i]=[Vector2i(222,291),Vector2i(237,303),Vector2i(151,222)]
var seen:=0
var until:=-1
var picked:=PackedInt32Array([-1,-1,-1,-1,-1,-1])
var daybook:=0
func pack()->Array:return [seen,until,picked,daybook]
static func valid(raw:Variant)->bool:
    if not raw is Array:return false
    var a:Array=raw
    if a.size()!=4 or not a[0] is int or not a[1] is int or not a[2] is PackedInt32Array or not a[3] is int:return false
    return a[0]>=0 and a[0]<128 and a[1]>=-1 and len(a[2])==6 and a[3]>=0
func restore(a:Array)->void:
    seen=a[0]
    until=a[1]
    picked=a[2]
    daybook=a[3]
func count()->int:
    var n:=0
    for i:int in NAMES.size():n+=int(bool(seen&(1<<i)))
    return n
func record(index:int)->bool:
    if index not in range(NAMES.size()) or seen&(1<<index):return false
    seen|=1<<index
    return true
func calm(minute:int)->bool:return minute<until
func rest(minute:int)->void:
    until=minute+1440
    daybook|=1
