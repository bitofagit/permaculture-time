class_name RainField
extends RefCounted
## Each sample represents one square metre. One micrometre of water = one mL.
## One step is one farm minute. Playback speed belongs to FarmTime.
const V := preload("res://sim/valley.gd")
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
var transport := PackedInt64Array()
var target := PackedInt32Array()
var strongest := -1
var flow := PackedInt32Array()
var _next := PackedInt32Array()

func _init() -> void:
    transport.resize(V.COUNT)
    for a: PackedInt32Array in [grade,drainage,target,surface,absorbed,peak,flow,_next]:
        a.resize(V.COUNT)
    for i: int in V.COUNT:
        var p := V.position_of(i)
        grade[i] = roundi(1000000 * V.height(p.x,p.y))
        drainage[i] = roundi(lerpf(202.0,27.0,V.clay(p.x,p.y)))
        # Joints in the flagstones admit water at the compacted-path rate.
        if V.paved(p):drainage[i]=27
    reset()

func reset() -> void:
    tick = 0
    snow=0
    stored_ml = 0
    exported_ml = 0
    input_ml = 0
    strongest = -1
    transport.fill(0)
    for a: PackedInt32Array in [surface,absorbed,peak,flow,_next]:
        a.fill(0)
    target.fill(-1)

func rain_at(t: int) -> int:
    if t >= RAIN_END: return 0
    return mini(315,mini(35+t*12,(RAIN_END-t)*10))

func advance(forcing:int=-1,loss:int=45) -> void:
    if forcing<0 and tick>=END:return
    var rain:=forcing if forcing>=0 else rain_at(tick)
    input_ml += rain*V.COUNT
    tick += 1
    if farming and rain==0 and not active:
        if tick%20==0:dry_out(loss)
        return
    if farming and rain>0:
        patch.holding.intercept(surface,rain)
        butt+=patch.holding.fields.collect(surface,rain,BUTT_CAP-butt,patch.holding.roof_time)
        var capture:=mini(BUTT_CAP-butt,rain*roof.size())
        butt+=capture
        for i:int in roof:surface[i]-=rain
        surface[outlet]+=rain*roof.size()-capture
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
    active=false
    var previous := surface
    surface = _next
    _next = previous
    for i: int in V.COUNT:
        if surface[i]>0:active=true
        peak[i] = maxi(peak[i],surface[i])
        if strongest<0 or peak[i]>peak[strongest]: strongest=i
    if farming and tick%20==0:dry_out(loss)

func standing() -> int:
    var total := 0
    for qty: int in surface: total+=qty
    return total

func balance_error() -> int:
    var used:=butt+aquifer-INITIAL+vapour if farming else 0
    return input_ml - exported_ml - stored_ml - standing() - used - snow*V.COUNT

const BUTT_CAP:=240000
const WELL_CAP:=2400000
const INITIAL:=1010000
var farming:=false
var active:=false
var butt:=110000
var aquifer:=900000
var vapour:=0
var irrigated:=0
var recharge:=0
var outlet:=V.cell(V.BUTT+Vector2(1.,0.))
var roof:=PackedInt32Array()
var harvest:=PackedInt32Array()
var treatment:=PackedInt32Array()
var tracks:=preload("res://sim/soil_trace.gd").new()
var base_grade:=PackedInt32Array()
var base_drain:=PackedInt32Array()
var revision:=0
var patch:=preload("res://sim/patch.gd").new()
var weather_seed:=31216
var climate:=preload("res://sim/climate.gd").new()
# Uniform snow water equivalent, in mL per square metre including roofs.
var snow:=0

func liquid(precip:int,temp:float,minutes:int) -> int:
    if temp<=0.:
        snow+=precip
        input_ml+=precip*V.COUNT
        return 0
    var melt:=mini(snow,roundi(minf(temp,12.)*1.6)*minutes)
    snow-=melt
    # The released snow was counted when it fell. The catchment will
    # count it again together with the liquid rain, so transfer that amount.
    input_ml-=melt*V.COUNT
    return precip+melt

func farm() -> void:
    farming=true
    base_grade=grade.duplicate()
    base_drain=drainage.duplicate()
    treatment.resize(V.COUNT)
    harvest.resize(V.COUNT)
    for x:int in range(-2,3):
        for z:int in range(-1,2):roof.append(V.cell(V.SHED+Vector2(x,z)))

func dry_out(loss:int=45) -> void:
    for i:int in V.COUNT:
        if absorbed[i]==0:continue
        var drying:=loss
        if farming and patch.holding.cover==1 and patch.holding.contains(i):drying=roundi(loss*.70)
        if patch.holding.groundcover.has(i):drying=roundi(drying*.85)
        var lost:=mini(absorbed[i],patch.evaporation(treatment[i],drying) if farming else drying)
        vapour+=lost
        var deep:=mini(maxi(0,absorbed[i]-16000)>>3,400)
        deep=mini(deep,WELL_CAP-aquifer)
        aquifer+=deep
        harvest[i]+=deep
        recharge+=deep
        stored_ml-=lost+deep
        absorbed[i]-=lost+deep

func work(i:int,tool:int) -> bool:
    if tool==5:
        var litres:=mini(8000,butt+aquifer)
        if litres<=0:return false
        var draw:=mini(litres,butt)
        butt-=draw
        aquifer-=litres-draw
        surface[i]+=litres
        irrigated+=litres
        active=true
        return true
    if tool<1 or tool>4:return false
    treatment[i]=tool
    match tool:
        1:
            grade[i]=maxi(base_grade[i]-600000,grade[i]-200000)
            drainage[i]=base_drain[i]+25
        2:
            grade[i]=base_grade[i]
            drainage[i]=base_drain[i]+45
        3:
            grade[i]=base_grade[i]-65000
            drainage[i]=base_drain[i]+96
        4:
            grade[i]=base_grade[i]-30000
            drainage[i]=base_drain[i]+155
    revision+=1
    return true

func offset(q:Vector2) -> float:
    if absf(q.x)>40. or absf(q.y)>40.:return 0.
    var i:=V.cell(q)
    return (grade[i]-base_grade[i])*.000001

func depth(q:Vector2) -> float:
    if absf(q.x)>40. or absf(q.y)>40.:return 0.
    return surface[V.cell(q)]*.000001
