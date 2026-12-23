class_name WalkState
extends RefCounted
const V:=preload("res://sim/valley.gd")
const Field:=preload("res://sim/rain_field.gd")
enum Phase { SCOUT, RAIN, RESULT }
var water:=Field.new()
var phase:=Phase.SCOUT
var flag:=-1
var speed:=1
var paused:=false
var accumulator:=0.
var last_tick:=-1
var attempts:=0
var best_mm:=0.
var elapsed:=0.
var player:=V.SPAWN
var pace:=Vector2.ZERO
var helper:=Vector2(-3.1,14)
var pace_helper:=Vector2.ZERO
var helper_time:=0.0
var notes:=0
# One representative patch for each field observation. These stay local to the walk.
var samples: Array[int]=[-1,-1,-1]
var sample_names: Array[String]=["Soak","Runoff","Pool"]
var found_new:=false

func plant(p:Vector2) -> void:
    flag=V.cell(p)
    water.reset()
    phase=Phase.RAIN
    accumulator=0.
    last_tick=-1
    speed=1
    paused=false

func scout() -> void:
    phase=Phase.SCOUT
    flag=-1
    speed=1
    accumulator=0.
    paused=false
    water.reset()
    last_tick=-1

func run_time(delta:float) -> bool:
    if paused:return false
    elapsed+=delta
    helper_time+=delta
    var prev:=helper
    helper=Vector2(-3.1+2.51*sin(helper_time*.34),14.-3.0*sin(helper_time*.34))
    pace_helper=(helper-prev)/maxf(.0001,delta)
    if phase!=Phase.RAIN:return false
    accumulator+=delta*speed
    while accumulator>=Field.DT and water.tick<Field.END:
        accumulator-=Field.DT
        water.advance()
    if water.tick==Field.END:
        phase=Phase.RESULT
        speed=1
        attempts+=1
        best_mm=maxf(best_mm,marked_mm())
        var kind:=outcome()
        found_new=samples[kind]<0
        samples[kind]=flag
        return true
    return false

func rain() -> float:
    return water.rain_at(water.tick)/315. if phase==Phase.RAIN else 0.

func marked_mm() -> float:
    return water.peak[flag]*.001 if flag>=0 else 0.

func volume_at(p:Vector2) -> float:
    return water.surface[V.cell(p)]/1000000.

func outcome() -> int:
    if flag<0:return -1
    if marked_mm()>=100.:return 2
    if water.absorbed[flag]*2*V.COUNT<water.input_ml or water.transport[flag]>40000:return 1
    return 0

func count() -> int:
    return samples.size()-samples.count(-1)

func verdict() -> String:
    return ["It soaked in.","The rain moved on.","You found a pool."][outcome()]

func reason() -> String:
    if flag<0:return ""
    match outcome():
        2:return "Runoff from higher ground feeds this pool. Which side would spill first if it filled to the brim?"
        1:return "Water passed through this patch. Follow the flow downhill to a place where it slows."
    return "More than half a shower soaked in here. A dry-looking surface can hide damp soil."

func next_challenge() -> String:
    if count()==0:return "Aim the ring where rain might pool 100 mm deep."
    if samples[2]<0:return "Seek a hollow where water pools 100 mm deep."
    if samples[0]<0:return "Find a patch of grass where water can soak in."
    if samples[1]<0:return "Find a patch where water runs off down the slope."
    return "All three found. Can you beat your deepest pool?"
