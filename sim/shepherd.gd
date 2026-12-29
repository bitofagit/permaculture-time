extends "res://sim/roundup.gd"
## A borrowed collie on Kit's hill. Only book() can touch the farm.
## The gate and both wings use these same dimensions for rendering, path
## selection and collision. Coordinates are metres and seconds, +Z downhill.
const W:=preload("res://sim/walk.gd")
const Grass:=preload("res://sim/leys.gd")
const SIZE:=6
const FENCE:=-3.85
const MID:=.65
const GAP:=2.32
const MOUTH:=1.60
const WIDTH:=12.
const MAX_Z:=7.05
const FIELD_X:Array[float]=[-7.7,0.,7.7]
enum Stage {CHOOSE,DRIVE,FINISHED}
var stage:=Stage.CHOOSE
var day:=0
var date:=""
var wet:PackedByteArray=PackedByteArray([0,0,0])
var cover:=PackedInt32Array()
var after:=PackedInt32Array()
var week:=PackedInt32Array()
var choice:=0
var slot:=0.
var badges:=0
var circuits:=0
var previous:=-1
var rehearsal:=false
var voluntary:=false
var spring:=false
var winter:=false
var paid:=false
var outcome:=""
var detail:=""
var aim:=Vector2.INF
var help:=false
var elapsed:=0.
var count:=0
var passed:=PackedByteArray()
var ewes:=PackedVector2Array()
var pace:=PackedVector2Array()
var centroid:=Vector2.ZERO
var approach:=Vector2.ZERO
var goal:=Vector2.ZERO
var distance:=0.
var speed:=Vector2.ZERO
var drive_force:=0.
var burst:=0.
var stir:=0.
var narrow:=false
var idle:=0.
var calm_time:=0.
var open_length:=0.
var chime:=0.
var saved_moves:=0

func _init(w:W)->void:
    super(P.SHEEP,true,true,true)
    var l:=w.holding.leys
    day=w.day()
    date=W.stamp(w.minute).get_slice("   ",0)
    badges=l.circuit
    circuits=l.rounds
    previous=l.last
    saved_moves=l.moves
    rehearsal=not l.available(day) or not w.garden.rules.neighbours()
    var month:=W.Season.month(w.minute)
    spring=month in [3,4,5,6,7]
    winter=month in [11,0,1]
    # Recent precipitation makes the hollow soft for longer than the bank.
    # A game proxy for lost cover, independent of the farm's water balance.
    var rain:=0
    for sample:int in 12:rain+=w.shower_at(maxi(0,w.minute-sample*60))
    var best:=-1000
    for i:int in 3:
        var limit:int=[258,510,65][i]
        wet[i]=int(rain>limit or (i==2 and winter))
        cover.append(l.cover(i,day))
        after.append(maxi(0,cover[i]-Grass.bite(wet[i]!=0)))
        week.append(Grass.rest(i,after[i],day,day+7,wet[i]!=0))
        var rank:=after[i]-int(wet[i])*19-int(spring and i==0)*20-int(bool(badges&(1<<i)))*34
        if rank>best:
            choice=i
            best=rank
    passed.resize(SIZE)
    pace.resize(SIZE)
    followers.resize(SIZE-1)
    collie=Vector2(0,6.32)
    hand=Vector2(-10.7,1.36)
    player=Vector2(10.4,2.15)
    lay_out()

func lay_out()->void:
    # A different hurdle for each successful day's work, repeatable on reload.
    var way:int=[0,-1,1,0,1,-1][saved_moves%6]
    slot=way*3.13
    var x:=(-.9 if saved_moves%2 else .9)-way*1.78
    ewes=PackedVector2Array([Vector2(-1.52,2.85),Vector2(-.37,2.46),Vector2(.87,2.79),Vector2(1.98,3.42),Vector2(-1.16,4.04),Vector2(.43,3.99)])
    for i:int in SIZE:ewes[i].x+=x
    update_targets()

func choose(k:int)->void:
    if stage!=Stage.CHOOSE:return
    choice=posmod(k,3)
    update_targets()

func start()->void:
    if stage!=Stage.CHOOSE:return
    stage=Stage.DRIVE
    aim=Vector2.INF
    elapsed=0.
    update_targets()

func quiet()->void:
    if stage!=Stage.DRIVE:return
    down=not down
    help=false
    aim=Vector2.INF
    speed=Vector2.ZERO

func entry()->Vector2:return Vector2(FIELD_X[choice],FENCE)
func destination(i:int)->Vector2:
    return entry()+Vector2((i%3-1)*1.38+(i%2)*.13,-1.14-floorf(i/3.)*1.41)
func practice_only()->bool:return rehearsal or voluntary
func preserved()->bool:return after[choice]>=Grass.SAFE
func is_quiet()->bool:return stir<1.6
func home_gate()->bool:return stage==Stage.FINISHED

func update_targets()->void:
    animal=ewes[0]
    for i:int in range(1,SIZE):followers[i-1]=ewes[i]
    var sum:=Vector2.ZERO
    var units:=0
    narrow=false
    for i:int in SIZE:
        if passed[i]:continue
        if ewes[i].y>MID-.38:
            if not narrow:
                sum=Vector2.ZERO
                units=0
                narrow=true
        elif narrow:continue
        sum+=ewes[i]
        units+=1
    centroid=sum/maxi(1,units)
    goal=Vector2(slot,MID-.96) if narrow else entry()+Vector2(0,-.44)
    approach=centroid+goal.direction_to(centroid)*2.33
    if narrow:approach.y=maxf(approach.y,MID+.51)
    approach=approach.clamp(Vector2(-WIDTH+.46,FENCE+.66),Vector2(WIDTH-.46,MAX_Z-.35))
    distance=collie.distance_to(centroid)

func tick(dt:float,input:Vector2)->void:
    # Bound integration steps to keep small openings impermeable at 24 fps.
    var sub:=maxi(1,ceili(dt*60.))
    for step:int in sub:
        var part:=dt/sub
        time+=part
        if stage==Stage.CHOOSE:continue
        elapsed+=part
        chime=maxf(0.,chime-part)
        open_length=move_toward(open_length,0. if home_gate() else 1.,part*1.65)
        if stage==Stage.DRIVE:run_dog(part,input)
        move_stock(part)
        update_targets()
        if count==SIZE and stage==Stage.DRIVE:
            stage=Stage.FINISHED
            elapsed=0.
            help=false
            down=true
            speed=Vector2.ZERO
        if home_gate():crouch=move_toward(crouch,1.,part*3.)

func dog_target(p:Vector2)->Vector2:
    # A click on the far side routes Bracken via the open gap.
    if (collie.y-MID)*(p.y-MID)<0. and absf(collie.x-slot)>GAP-.34:
        return Vector2(slot,MID+signf(collie.y-MID)*.39)
    return p

func constrain(p:Vector2,before:Vector2,r:float)->Vector2:
    var point:=p.clamp(Vector2(-WIDTH+r,FENCE+r),Vector2(WIDTH-r,MAX_Z-r))
    if absf(point.y-MID)<r and absf(point.x-slot)>GAP-r:
        point.y=MID+(-r if before.y<MID else r)
    return point

func run_dog(dt:float,input:Vector2)->void:
    var v:=input.limit_length()
    if not v.is_zero_approx():
        aim=Vector2.INF
    if help or (v.is_zero_approx() and aim.is_finite()):
        var target:=dog_target(approach if help else aim)
        v=((target-collie)*1.55).limit_length()
    if help:down=false
    var low:=down or (distance<2.95 and v.length()<.35)
    crouch=move_toward(crouch,1. if low else 0.,dt*4.5)
    var wanted:=v*(2.2 if down else (5.22 if help else 6.55))
    speed=speed.move_toward(wanted,dt*24.)
    var at:=constrain(collie+speed*dt,collie,.25)
    speed=(at-collie)/dt if dt>0. else Vector2.ZERO
    collie=at
    drive_force=clampf(1.-smoothstep(2.2,4.75,distance),0.,1.)
    if down:drive_force*=.09
    if help:drive_force=maxf(.63,drive_force)
    if speed.length()>.1:idle=0.
    else:idle+=dt

func move_stock(dt:float)->void:
    var alarm:=0.
    var positions:=ewes.duplicate()
    for i:int in SIZE:
        var p:=positions[i]
        if passed[i]:
            ewes[i]=p.move_toward(destination(i),dt*1.9)
            continue
        var lower:=p.y>=MID-.1
        var gap:=p-collie
        var d:=gap.length()
        var pressure_here:=(1.-smoothstep(1.46,4.43,d))*(.08 if down else 1.)
        if d<1.04 and not down and not help:alarm=maxf(alarm,1.-smoothstep(.52,1.04,d))
        var toward:=Vector2(slot,MID-.81) if lower else entry()+Vector2(0,-.96)
        # Each ewe steers around the solid shoulders of a gap. In the upper
        # lane they wait for the back markers instead of racing the dog.
        if lower and absf(p.x-slot)>GAP-.38:toward.y=MID+.56
        if not lower and absf(p.x-entry().x)>MOUTH-.43:toward.y=FENCE+.97
        var lead:=p.direction_to(toward)
        var pull:=maxf(pressure_here,drive_force)
        var heading:=gap.normalized()*pressure_here*1.23+lead*pull*1.88
        if help:heading=lead*2.1
        elif not lower and narrow:heading*=.49
        var flow:=Vector2.ZERO
        var crowd:=Vector2.ZERO
        var mates:=0
        for j:int in SIZE:
            if i==j or passed[j]:continue
            var rel:=positions[j]-p
            var length:=rel.length()
            if length<1.19:crowd-=rel.normalized()*(1.-smoothstep(.4,1.19,length))*2.05
            if length<3.9:
                flow+=rel
                mates+=1
        if mates>0:heading+=(flow/mates).limit_length()*.42
        if pull<.07:heading+=Vector2(cos(time*.88+i),sin(time*.8+i*3.))*.18
        heading+=crowd*(.67 if help else 1.)
        if lower:heading.y=minf(.78,heading.y)
        elif heading.y>0. and p.y>MID-.58:heading.y=0.
        pace[i]=pace[i].move_toward(heading.limit_length(2.41+alarm*.8),dt*5.6)
        var next:=p+pace[i]*dt
        if next.y<FENCE+.31 and absf(next.x-entry().x)<MOUTH-.3 and open_length>.82:
            passed[i]=1
            count+=1
            chime=.42
            ewes[i]=Vector2(next.x,FENCE+.24)
        else:
            ewes[i]=constrain(next,p,.31)
    burst=move_toward(burst,alarm,dt*6.)
    stir+=alarm*dt
    if drive_force>.18 and alarm<.1:calm_time+=dt

func book(w:W)->void:
    if not home_gate() or paid:return
    paid=true
    var h:=w.holding
    var l:=h.leys
    if practice_only() or not w.garden.rules.neighbours() or day!=w.day() or not l.graze(choice,day,wet[choice]!=0):
        outcome="Practice complete   ·   All six in"
        detail="The grass and your supplies are just as you left them."
        return
    h.brown+=1
    var tally:="+1 straw for compost"
    if w.garden.rules.market():
        w.trade.pennies+=2
        tally+="    ·    +2 p"
    if l.rounds>circuits:
        h.trust+=1
        tally+="    ·    Kit will remember that"
    if is_quiet() and h.morale<100:
        h.morale+=1
        tally+="    ·    A good day out"
    outcome=tally
    detail="You left %d%% cover. After seven days of rest, expect %d%%."%[after[choice],week[choice]]
    if l.rounds>circuits:detail="Three fields with cover left on each. Kit’s put in a good word for you."
    elif not preserved():detail="Just %d%% left. The short grass needs extra rest before another visit."%after[choice]
