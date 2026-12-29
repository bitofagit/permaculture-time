extends RefCounted
## One trailer per farm. Stock physically leaves the source on loading.
## Slots 0 and 1 are firewood and stones. Harvest uses the same unit
## and crop index as the basket, including custom growth settings.
const Garden:=preload("res://sim/garden.gd")
const V:=preload("res://sim/valley.gd")
const HOME:=Vector2(1.24,30.02)
const LIMIT:=12
const PIN:=1.36
const TONGUE:=1.57
var axle:=HOME
var yaw:=0.
var hitched:=false
var lost:=false
var items:=PackedInt32Array()
var changed:=false

func _init()->void:items.resize(Garden.TYPES+2)

func total()->int:
    var n:=0
    for count:int in items:n+=count
    return n

func mass()->float:
    if not hitched:return 0.
    return .18+.82*float(total())/LIMIT

func label(i:int)->String:
    if i==0:return "Firewood"
    if i==1:return "Stones"
    if i==2:return "Apples"
    return Garden.cards[i-2].title

func pack()->Array:return [axle,yaw,hitched,lost,items]
func restore(a:Array)->void:
    axle=a[0]
    yaw=a[1]
    hitched=a[2]
    lost=a[3]
    items=a[4]
    changed=true

static func valid(value:Variant)->bool:
    if not value is Array:return false
    var a:Array=value
    if a.size()!=5 or not a[0] is Vector2 or not a[1] is float or not a[2] is bool or not a[3] is bool or not a[4] is PackedInt32Array:return false
    var p:Vector2=a[0]
    var y:float=a[1]
    var counts:PackedInt32Array=a[4]
    if not V.Reach.bounded(p) or not is_finite(y) or counts.size()!=Garden.TYPES+2:return false
    var n:=0
    for amount:int in counts:
        if amount<0 or amount>LIMIT:return false
        n+=amount
    return n<=LIMIT

func hitch(q:Vector2,heading:float)->void:
    hitched=true
    changed=true
    yaw=heading
    # Angle the tongue into the free space between the starting cart
    # and the garage, leaving the foot of the gate clear.
    if q.distance_to(Vector2(1.85,25.49))<.6:yaw=-.24
    # Keep the bed on the orchard side of the stone wall at Inheritance.
    if q.distance_to(Vector2(11.46,19.34))<.6:yaw=1.19
    axle=q+Vector2.DOWN.rotated(-heading)*PIN+Vector2.DOWN.rotated(-yaw)*TONGUE

func follow(q:Vector2,heading:float)->void:
    # Constrain the drawbar at each physics step. The axle follows
    # its own arc and cuts inside the quad on a bend.
    var pin:=q+Vector2.DOWN.rotated(-heading)*PIN
    var to_pin:=pin-axle
    var target:=atan2(-to_pin.x,-to_pin.y)
    yaw=wrapf(heading+clampf(angle_difference(heading,target),-1.27,1.27),-PI,PI)
    axle=pin+Vector2.DOWN.rotated(-yaw)*TONGUE
