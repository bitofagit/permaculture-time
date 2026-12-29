extends RefCounted
## All distances are metres and all timers are real seconds. A heat is
## transient. Only earned produce, records and wheel marks enter a save.
const Course:=preload("res://sim/links.gd")
const LAPS:=2
const FIELD:=3
const NAMES:Array[String]=["Ned","Bea","Sol"]
const COATS:Array[String]=["316963","D08A2E","A54731"]
const PLACES:Array[String]=["1st","2nd","3rd","4th"]
const WIDTH:=9.6
var map:=Course.new()
var running:=false
var done:=false
var ready:=0.
var elapsed:=0.
var gate:=0
var progress:=0.
var place:=4
var line:=0.
var slip:=0.
var burst:=0.
var jumps:=0
var note:=""
var notice:=0.
var prize:=""
var record:=false
var wrong:=false
var trail:=PackedFloat32Array([0.,0.,0.])
var dodge:=PackedFloat32Array([0.,0.,0.])
var pace:=PackedFloat32Array([0.,0.,0.])
var riders:=PackedVector2Array()
var finishes:=PackedFloat32Array([0.,0.,0.])
var results:=0.
var trim:=0.
var assist_left:=0.

func say(text:String)->void:
    note=text
    notice=1.45

func cancel()->void:
    running=false
    done=false
    ready=0.
    burst=0.
    slip=0.
    trim=0.
    assist_left=0.
    notice=0.

func start()->void:
    cancel()
    running=true
    ready=3.
    elapsed=0.
    gate=0
    progress=0.
    place=4
    line=0.
    jumps=0
    wrong=false
    prize=""
    record=false
    results=0.
    riders.resize(FIELD)
    for i:int in FIELD:
        trail[i]=2.7 if i!=1 else 6.
        dodge[i]=0.
        pace[i]=0.
        finishes[i]=0.
        riders[i]=position(i)

func position(i:int)->Vector2:
    var t:=trail[i]
    # Different lines through the turns leave a quick inside route.
    var lane:=(i-1)*3.65+sin(t*.048+i*1.46)*1.15*smoothstep(5.,38.,t)
    return map.at(t)+map.tangent(t).orthogonal()*(lane+dodge[i])

func target()->Vector2:
    return Course.GATES[(gate+1)%Course.GATES.size()]

func reset_gate()->float:
    # Settle facing the next bend, behind the last valid line. The time
    # spent getting back up to speed is the cost of recovery.
    var mark:=map.gate(gate)
    burst=0.
    slip=0.
    trim=0.
    assist_left=0.
    say("Back on the fairway")
    return mark

## Update the other riders on the same distance scale. Anticipating a
## bend slows them before turn-in. No one teleports to catch the player.
func field(dt:float,p:Vector2,dir:Vector2,speed:float)->void:
    var tow:=false
    var finish:=map.length*LAPS
    for i:int in FIELD:
        if finishes[i]>0.:continue
        var s:=trail[i]
        var bend:=1.-map.tangent(s+2.).dot(map.tangent(s+21.))
        var desired:=22.4-.93*i+sin(i*3.3+s*.038)*.81-minf(7.8,bend*(8.4+.7*i))
        # Ned sprints the opening straight. Bea saves a gear for lap
        # two. Their pace is tied to the course, never to player rank.
        if i==0:desired+=2.8*(1.-smoothstep(90.,350.,s))-.61*smoothstep(395.,550.,s)
        if i==1:desired+=1.42*smoothstep(515.,740.,s)
        var delta:=riders[i]-p
        var side:=map.tangent(s).orthogonal()
        var unshifted:=delta.dot(side)-dodge[i]
        var move:=0.
        if absf(unshifted)<2.25 and absf(delta.dot(map.tangent(s)))<5.:
            var way:=1. if unshifted>=0. else -1.
            if absf(dodge[i])>.5:way=signf(dodge[i])
            move=clampf(2.3*way-unshifted,-2.75,2.75)
        dodge[i]=move_toward(dodge[i],move,dt*(5.8 if move else 1.8))
        var ahead:=delta.dot(dir)
        var width:=absf(delta.cross(dir))
        if ahead>1.5 and ahead<11. and width<2.15 and speed>11.:tow=true
        if ahead<0. and ahead> -4. and width<1.7:desired=minf(desired,maxf(8.,speed-1.))
        pace[i]=move_toward(pace[i],desired,dt*(15. if desired<pace[i] else 13.4-.42*i))
        trail[i]+=pace[i]*dt
        if trail[i]>=finish:
            finishes[i]=elapsed-(trail[i]-finish)/maxf(.1,pace[i])
            trail[i]=finish+5.+i*2.
        riders[i]=position(i)
    slip=move_toward(slip,1. if tow else 0.,dt*(1.55 if tow else .83))
    if slip>=1. and burst<=0.:
        burst=1.75
        slip=0.
        say("Slipstream   +   Pull past!")

## Aim a little way ahead. Release the stick and the rider steadies
## towards the line. Steering always wins, including on the rough.
func steer(p:Vector2,dir:Vector2,x:float,speed:float,dt:float)->float:
    var aim:=(map.at(progress+clampf(speed*.64,7.,17.))-p).normalized()
    var err:=dir.angle_to(aim)
    var help:=0.
    # A small recent steering input earns a little follow-through.
    # Holding the throttle alone should never take the corners for you.
    assist_left=.90 if absf(x)>.055 else maxf(0.,assist_left-dt)
    if absf(err)<1.25 and line<13. and speed>3.:
        help=clampf(err*1.3,-.23,.23)*(1.-absf(x)*.87)*smoothstep(0.,.44,assist_left)
    trim=move_toward(trim,x,dt*6.1)
    return clampf(trim*.84+help,-1.,1.)

func landing(span:float,dir:Vector2)->void:
    jumps+=1
    if dir.dot(map.tangent(progress))>.82 and line<8.:
        burst=1.65
        say("Clean landing   ·   %.1f m   +   Burst"%span)
    else:say("Airtime   ·   %.1f m"%span)

func clock(dt:float)->float:
    var warm:=minf(ready,dt)
    ready=maxf(0.,ready-warm)
    return dt-warm

func advance(before:Vector2,p:Vector2,dir:Vector2,speed:float,dt:float)->bool:
    elapsed+=dt
    notice=maxf(0.,notice-dt)
    burst=maxf(0.,burst-dt)
    field(dt,p,dir,speed)
    # Count only a forward crossing of the segment between the rags.
    # Sweeping the last motion catches crossings between display frames.
    var forward:=map.tangent(map.gate(gate+1))
    var a:=(before-target()).dot(forward)
    var b:=(p-target()).dot(forward)
    if a<=0. and b>0.:
        var where:=before.lerp(p,-a/(b-a))
        if where.distance_to(target())<WIDTH:
            gate+=1
            if gate==Course.GATES.size():say("Last lap   ·   Give it some!")
            if gate>=Course.GATES.size()*LAPS:
                elapsed-=dt*b/(b-a)
                running=false
                done=true
                results=7.
                place=1
                for t:float in finishes:
                    if t>0. and t<=elapsed:
                        place+=1
                return true
        else:say("Missed the rags   ·   Recover to try again")
    progress=map.project(p,gate)
    line=p.distance_to(map.at(progress))
    wrong=(b>2. and forward.dot(p-target())>2.) or (speed>2. and dir.dot(map.tangent(progress))<-.27)
    place=1
    for s:float in trail:
        if s>progress:place+=1
    return false
