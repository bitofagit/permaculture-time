extends RefCounted
## A short, local game on a gate-aligned patch. Left/right are always
## across the gate. Only a successful return changes the persistent pen.
const P:=preload("res://sim/pasture.gd")
const GATE:=-2.43
const OPEN:=1.23
enum {GATHER,STEADY,HOME}
var phase:=GATHER
var kind:=0
var practice:=false
var dog:=false
var worker:=false
var player:=Vector2(0,2.9)
var animal:=Vector2(1.56,.41)
var collie:=Vector2(4.5,2.)
var hand:=Vector2(-4.5,-1.65)
var flank:=1.
var pressure:=0.
var time:=0.
var balance:=0.
var back_inside:=0.
var beats:=0
var cycle:=0.
var touched:=false
var note:=""
var flash:=0.
var slow:=false

func _init(k:int,drill:bool,bracken:bool,crew:bool)->void:
    kind=k
    practice=drill
    dog=bracken or drill
    worker=crew or drill
    if k%2:animal.x*=-1.
    flank=signf(animal.x)
    if k==P.SHEEP:
        animal=Vector2(.78,-.16)
        followers=PackedVector2Array([Vector2(-.64,.5),Vector2(1.74,1.),Vector2(-1.75,.02)])

func sweet()->float:
    return (.55 if beats%2==0 else -.55)+.075*sin(time*2.)

func window()->float:return .35 if worker else .29
func on_beat()->bool:return absf(cycle-.74)<(.19 if slow else .145)

func tap()->void:
    if phase==GATHER:
        if dog:
            flank*=-1.
            down=false
        return
    if phase!=STEADY or touched:return
    touched=true
    flash=.59
    if absf(balance-sweet())>window():note="Lean into the green"
    elif not on_beat():note="Wait for the rings to meet" if cycle<.74 else "A little earlier"
    else:
        beats+=1
        note="Steady…"
        if beats==3:phase=HOME

func tick(dt:float,input:Vector2)->void:
    time+=dt
    flash=maxf(0.,flash-dt)
    if phase==HOME:
        back_inside+=dt
        animal=animal.move_toward(Vector2(0,-3.16),dt*2.)
        return
    if phase==STEADY:
        cycle+=dt/(2.45 if slow else 1.55)
        if cycle>=1.:
            cycle-=1.
            touched=false
        balance=move_toward(balance,input.x*.61,dt*2.35)
        return
    if penned:
        animal=animal.move_toward(Vector2(0,-4.15),dt*1.64)
        flock_step(dt)
        return
    player=(player+input.limit_length()*dt*4.7).clamp(Vector2(-6.,-2.09),Vector2(6.,3.62))
    # The animal moves away from each nearby body. Team members occupy
    # real positions, so the animal can slip past a late flank change.
    var away:=animal-player
    pressure=1.-smoothstep(1.25,3.46,away.length())
    var force:=away.normalized()*pressure*2.48
    if dog:
        var guard:=animal+Vector2(flank*1.31,.64)
        crouch=move_toward(crouch,1. if down or collie.distance_to(guard)<.39 else 0.,dt*3.4)
        if not down:collie=collie.move_toward(guard.clamp(Vector2(-6.,-2.3),Vector2(6.,3.5)),dt*4.8)
        var gap:=animal-collie
        var cover:=1.-smoothstep(1.4,2.28,gap.length())
        force+=gap.normalized()*cover*(.08 if down else 1.)*(.24+pressure*.87)
    if worker:
        var edge:=signf(animal.x) if absf(animal.x)>1. else -flank
        hand=hand.move_toward(Vector2(edge*maxf(1.83,absf(animal.x)+.89),minf(animal.y+.28,-.28)),dt*3.2)
        var gap:=animal-hand
        force+=gap.normalized()*(1.-smoothstep(1.,2.65,gap.length()))*1.48
    var milling:=Vector2(.29*sin(time*1.72+kind),.13*cos(time*1.54))
    var steer:=Vector2(-animal.x,0.)*(.42 if dog else .15)
    if animal.y<-.95:steer.x-=animal.x*(.93 if worker else .39)
    animal+=dt*(force+steer+milling).limit_length(2.35)
    animal=animal.clamp(Vector2(-4.96,GATE),Vector2(4.96,1.92))
    if kind==P.SHEEP:flock_step(dt)
    if animal.y<=GATE and absf(animal.x)<.69:
        if kind==P.SHEEP:
            penned=true
            return
        phase=STEADY if P.heavy(kind) else HOME
        cycle=0.
        touched=false

# The lead ewe responds to the same pressure as a single goat. The rest
# have their own pace, space and turn. At the threshold the group narrows
# into a file. The return is only booked after the tail ewe gets through.
var followers:=PackedVector2Array()
var penned:=false
var down:=false
var crouch:=0.
func lie_down()->void:
    if dog and phase==GATHER:down=not down

func flock_step(dt:float)->void:
    var lead:=animal
    var all_in:=true
    for i:int in followers.size():
        var point:=followers[i]
        var side:=1. if i%2 else -1.
        var queue:=smoothstep(.0,2.1,-point.y)
        var spread:=Vector2(side*(.96-.78*queue),.74)
        var target:=lead+spread
        if penned:target=Vector2((i-1)*.64,-3.51-.18*(i%2))
        var drift:=point.direction_to(target)*minf(1.72+float(i)*.11,point.distance_to(target)*3.)
        if not penned:
            for source:Vector2 in [player,collie if dog and not down else player]:
                drift+=source.direction_to(point)*(1.-smoothstep(.45,1.46,source.distance_to(point)))*1.41
            for j:int in followers.size():
                if i==j:continue
                var gap:=point-followers[j]
                drift+=gap.normalized()*(1.-smoothstep(.39,.91,gap.length()))*1.13
        point+=drift.limit_length(2.41)*dt
        if point.y<GATE and absf(point.x)>.69:point.y=GATE
        if point.y>=GATE-.21:all_in=false
        followers[i]=point
        lead=point
    if all_in and penned:phase=HOME
