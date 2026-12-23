class_name RainField
extends RefCounted
## Each sample represents one square metre. One micrometre of water = one mL.
## Simulated storm time is compressed for the walk. No wall clock or RNG here.
const V := preload("res://sim/valley.gd")
const DT := 0.25
const END := 192
const RAIN_END := 144
var tick := 0
var input_ml := 0
var exported_ml := 0
var stored_ml := 0
var surface := PackedInt32Array()
var absorbed := PackedInt32Array()
var peak := PackedInt32Array()
var grade := PackedInt32Array()
var drainage := PackedInt32Array()
var transport := PackedInt32Array()
var target := PackedInt32Array()
var strongest := -1
var flow := PackedInt32Array()
var _next := PackedInt32Array()

func _init() -> void:
    for a: PackedInt32Array in [grade,drainage,target,surface,absorbed,peak,transport,flow,_next]:
        a.resize(V.COUNT)
    for i: int in V.COUNT:
        var p := V.position_of(i)
        grade[i] = roundi(1000000 * V.height(p.x,p.y))
        drainage[i] = roundi(lerpf(202.0,27.0,V.clay(p.x,p.y)))
    reset()

func reset() -> void:
    tick = 0
    stored_ml = 0
    exported_ml = 0
    input_ml = 0
    strongest = -1
    for a: PackedInt32Array in [surface,absorbed,peak,transport,flow,_next]:
        a.fill(0)
    target.fill(-1)

func rain_at(t: int) -> int:
    if t >= RAIN_END: return 0
    return mini(315,mini(35+t*12,(RAIN_END-t)*10))

func advance() -> void:
    if tick >= END: return
    var rain := rain_at(tick)
    input_ml += rain*V.COUNT
    tick += 1
    for i: int in V.COUNT:
        var water := surface[i]+rain
        var sink := mini(water,drainage[i])
        absorbed[i] += sink
        stored_ml += sink
        surface[i] = water-sink
    _next.fill(0)
    flow.fill(0)
    # Simultaneous flux. Four neighbours, one open boundary at the lower beck.
    for i: int in V.COUNT:
        var water := surface[i]
        if water == 0: continue
        if i < V.N:
            exported_ml += water
            flow[i] = water
            transport[i] += water
            continue
        var low := i
        var lowest := grade[i]+water
        var col := i%V.N
        for j: int in [i-V.N,i+V.N,i-1,i+1]:
            if j >= V.COUNT or (j==i-1 and col==0) or (j==i+1 and col==V.N-1): continue
            var head := grade[j]+surface[j]
            if head < lowest:
                lowest = head
                low = j
        var amount := mini((water*3+2)>>2,(grade[i]+water-lowest)>>1)
        _next[low] += amount
        _next[i] += water-amount
        target[i] = low
        flow[i] = amount
        transport[i] += amount
    var previous := surface
    surface = _next
    _next = previous
    for i: int in V.COUNT:
        peak[i] = maxi(peak[i],surface[i])
        if strongest<0 or peak[i]>peak[strongest]: strongest=i

func standing() -> int:
    var total := 0
    for qty: int in surface: total+=qty
    return total

func balance_error() -> int:
    return input_ml - exported_ml - stored_ml - standing()
