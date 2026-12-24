extends RefCounted
## Standalone board exercise. No units correspond to real fire behaviour.
## Each beat visits the frontier once. A new ignition waits until the next
## beat, so array traversal order cannot change the rate of spread.
const MAP:Array[String]=["ggggggg","ggggggg","ggggggg","ggggggg","ggggggg"]
const WIDTH:=7
const STRIKE:=14
const BEATS:=5
var stage:=0
var step:=0
var fire:=PackedInt32Array()
var prepared:=false
var water:=false
var kiln:=false
var notified:=false
var time:=0.
var left:=0

func reset() -> void:
    stage=0
    step=0
    time=0.
    prepared=false
    water=false
    kiln=false
    notified=false
    left=0
    fire.resize(MAP.size()*WIDTH)
    fire.fill(-1)

func action(id:String) -> void:
    if id=="retry" and stage==5:
        reset()
        return
    if stage==0 and id in ["kiln","mulch"]:
        kiln=id=="kiln"
    elif stage==1 and id in ["pump","press"]:
        water=id=="pump"
    elif stage==2 and id in ["plan","beds"]:
        prepared=id=="plan"
    elif stage==3 and id=="alert":
        notified=true
        fire[STRIKE]=0
    else:return
    stage+=1
    time=0.

func tick(delta:float) -> void:
    time+=delta
    if stage!=4:return
    if step<BEATS and time>=(step+1)*.85:spread()
    if step==BEATS and time>=6.:
        stage=5
        time=0.

func spread() -> void:
    step+=1
    for i:int in fire.size():
        if fire[i]!=step-1:continue
        for shift:int in [1,-WIDTH,WIDTH]:
            var dst:=i+shift
            if dst<0 or dst>=fire.size() or fire[dst]>=0:continue
            if shift==1 and dst%WIDTH==0:continue
            # Wind pushes east. The managed strip narrows the front but
            # a single spot can still cross. Human safety is never scored
            # by who stayed to fight a fire.
            if prepared and dst%WIDTH==2 and dst!=16:continue
            if shift!=1 and posmod(dst*11+step*7,5)>2:continue
            fire[dst]=step
    left=fire.count(-1)
