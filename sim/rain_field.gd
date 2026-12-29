# Follow a drop from liquid() into advance(). In the garden one index identifies the
# same patch of ground in every array. surface[i] is water here now. flow[i] is how
# much passed out in the latest flow step. transport[i] adds those flows up over time.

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

## Update rainfall, absorption and downhill movement. forcing is the incoming amount
## per square metre. A negative value selects the built-in rain demonstration.
func advance(forcing:int=-1,loss:int=45) -> void:
    if forcing<0 and tick>=END:return
    var rain:=forcing if forcing>=0 else rain_at(tick)
    input_ml += rain*V.COUNT
    tick += 1
    if farming:earth.weather(rain,loss if tick%20==0 else 0)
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
        # Take the smaller of what is here and what the soil can accept. A dry cell
        # cannot soak up an imaginary puddle.
        var sink := mini(water,intake(i) if farming else drainage[i])
        absorbed[i] += sink
        stored_ml += sink
        surface[i] = water-sink
    # Read every neighbour from surface and write the result into _next. Changing
    # surface in the loop would let the same drop roll through several cells in one
    # minute just because we visited them in that order.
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
            # Compare the height of the top of the water. A deep pool on low ground
            # can spill over a higher bank.
            var head := grade[j]+surface[j]
            if head < lowest:
                lowest = head
                low = j
        # The shifts divide whole numbers by powers of two. >> 2 divides by four and
        # >> 1 halves. Send at most about three quarters of this cell's water and at
        # most half the difference in water levels.
        var amount := mini((water*3+2)>>2,(grade[i]+water-lowest)>>1)
        _next[low] += amount
        _next[i] += water-amount
        target[i] = low
        flow[i] = amount
        transport[i] += amount
    active=false
    # Swap the two arrays. Next minute we can reuse the old one instead of allocating
    # a new array for thousands of cells.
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

## Check the water budget. Every millilitre that came in should still be somewhere or
## have left by a known route. A result of zero means it all adds up.
func balance_error() -> int:
    var used:=butt+aquifer-INITIAL+vapour if farming else 0
    return input_ml - exported_ml - stored_ml - standing() - used - snow*V.COUNT

const BUTT_CAP:=240000
const WELL_CAP:=2400000
const INITIAL:=1010000
const Life:=preload("res://sim/soil_life.gd")
var life:=Life.new()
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
    life.setup(patch)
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
        if farming and patch.roots[i]>0.:
            var draw:=mini(absorbed[i]-lost,patch.demand(i,loss))
            earth.uptake+=draw
            lost+=draw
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
    earth.pressure[i]=0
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

const Earth:=preload("res://sim/earth.gd")
var earth:=Earth.new()

func intake(i:int)->int:
    # Current drainage already includes the undisturbed pore network.
    # Count only changes to that baseline. This affects the crop preview,
    # the catchment and distant forecasts in the same units (mL/min).
    var rate:=drainage[i]
    if farming:rate=maxi(1,rate+roundi((life.pores[i]-life.base[i])*.54))
    if not earth.pressure[i]:return rate
    return maxi(1,roundi(rate*(1.-earth.compact(i)*.0064)))

func damp(p:Vector2)->float:
    if not V.Reach.plot(p):return minf(1.,earth.film/9500.)
    var i:=V.cell(p)
    return minf(1.,absorbed[i]/12800.+surface[i]/1600.)

# Wheel slip is approximated from throttle and current speed. Spinning up
# on wet ground throws a fan. At cruising speed just a fine spray remains.
const RUN:Array[float]=[1.,11.6,21.,7.5,11.,1.]
const AXLE:Array[float]=[0.,0.,.69,2.04,1.,0.]
func wheel(a:Vector2,b:Vector2,kind:int,yaw:float,speed:float,power:float,landing:bool=false,shear:float=0.)->void:
    var forward:=Vector2.UP.rotated(-yaw)
    var rear:=AXLE[kind]
    var p:=b-forward*rear
    var wet:=damp(p)
    var cruise:=minf(1.,absf(speed)/RUN[kind])
    var throttle:=absf(power)*(.45 if power<0. else 1.)
    var slip:=maxf(0.,throttle-cruise) if speed*power>=0. else throttle
    var push:=clampf(slip*.97+cruise*(.13+wet*.13),.07,1.)
    push=maxf(push,shear*.92)
    if landing:push=1.
    var dir:=forward if speed>=0 else -forward
    earth.roll(a-forward*rear,p,kind,dir,wet,push,landing)
