extends RefCounted
## One short pursuit is a disposable snapshot. Terrain, parked machinery
## and crops are read here, never moved. Only a finished score is saved.
const W:=preload("res://sim/walk.gd")
const V:=W.Ings
const BOUNDS:=Rect2i(-39,-39,79,79)
const WIDTH:=1.64
const SPACING:=.40
enum {BALE,LOG,BARREL,BOARD,STICKS,HOLE}
var map:=AStarGrid2D.new()
var origin:=Vector2.ZERO
var way:=PackedVector2Array()
var left:=PackedFloat32Array()
var right:=PackedFloat32Array()
var furniture:=PackedVector3Array() # distance, offset and kind
var obstacles:=PackedInt32Array()
var course:=0.
var metres:=0.
var side:=0.
var slip:=0.
var speed:=0.
var up:=0.
var air:=0.
var charge:=1.
var burst:=0.
var elapsed:=0.
var rat:=PackedFloat32Array([6.,9.,12.])
var offset:=PackedFloat32Array([0.,0.,0.])
var caught:=0
var driven:=0
var missed:=0
var finish:=false
var ready:=true
var message:=""
var ttl:=0.
var clean:=0
var next_prop:=0
var variant:=0
var passes:=0

func local(p:Vector2)->Vector2i:return Vector2i((p-origin).round())
func is_open(p:Vector2)->bool:
    var cell:=local(p)
    return BOUNDS.has_point(cell) and not map.is_point_solid(cell)

func block(p:Vector2,r:float)->void:
    var c:=local(p)
    var extent:=ceili(r)
    for x:int in range(-extent,extent+1):
        for y:int in range(-extent,extent+1):
            var at:=c+Vector2i(x,y)
            if BOUNDS.has_point(at) and (origin+Vector2(at)).distance_squared_to(p)<=r*r:map.set_point_solid(at)

func nearby(p:Vector2)->Vector2i:
    if is_open(p):return local(p)
    for i:int in range(1,28):
        for j:int in 20:
            var q:=p+Vector2.from_angle(j*TAU/20.)*i
            if is_open(q):return local(q)
    return Vector2i(999,999)

# A bounded local survey lets the same event work in the yard or on the
# other side of the valley. Stamping crop stems once keeps this O(grid+plants).
func plan(w:W,at:Vector2,clear:Callable,seed_id:int)->bool:
    variant=seed_id
    origin=at.round()
    map.region=BOUNDS
    map.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
    map.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
    map.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
    map.update()
    for x:int in range(-39,40):
        for y:int in range(-39,40):
            var id:=Vector2i(x,y)
            var p:=origin+Vector2(id)
            if not V.owns(p) or not clear.call(p):map.set_point_solid(id)
    for j:int in w.garden.sites.size():block(w.garden.sites[j],1.16)
    for i:int in 4:
        var parked:=w.ings.parks[i]
        var facing:=Vector2.UP.rotated(-w.ings.headings[i])
        if i>=2:
            block(parked+facing*(2.9 if i==2 else -2.1),3.98 if i==2 else 3.)
        var r:float=[1.9,1.94,3.3,2.72][i]
        block(parked,r)
    var start:=nearby(origin)
    if not BOUNDS.has_point(start):return false
    var raw:=PackedVector2Array([origin+Vector2(start)])
    var phase:=variant*.89+.26
    # A turning compass sweeps for reachable waypoints. Discount already
    # visited stretches by increasing their travel cost for the next leg.
    for i:int in 10:
        var angle:=phase+(i*1.16 if variant%2==0 else -i*1.16)
        var target:=nearby(origin+Vector2.from_angle(angle)*(32. if i%2==0 else 22.))
        if not BOUNDS.has_point(target) or start.distance_squared_to(target)<112:continue
        var leg:=map.get_id_path(start,target)
        if leg.size()<9:continue
        for j:int in range(1,leg.size()):
            raw.append(origin+Vector2(leg[j]))
            map.set_point_weight_scale(leg[j],7.)
        start=target
        passes+=1
        if raw.size()>184:break
    if raw.size()<48:return false
    # Ease grid corners only where the new line remains in the same clear
    # corridor. Re-sample on distance so a bend never changes race speed.
    for k:int in 4:
        var eased:=raw.duplicate()
        for j:int in range(1,raw.size()-1):
            var mid:=raw[j]*.5+(raw[j-1]+raw[j+1])*.25
            if is_open(mid) and is_open(mid.lerp(raw[j-1],.5)) and is_open(mid.lerp(raw[j+1],.5)):eased[j]=mid
        raw=eased
    way.append(raw[0])
    var remain:=SPACING
    var last:=raw[0]
    for i:int in range(1,raw.size()):
        while last.distance_to(raw[i])>=remain:
            last=last.move_toward(raw[i],remain)
            way.append(last)
            remain=SPACING
        remain-=last.distance_to(raw[i])
        last=raw[i]
    course=(way.size()-1)*SPACING
    for i:int in way.size():
        var side_dir:=direction(i*SPACING).orthogonal()
        left.append(verge(way[i],-side_dir))
        right.append(verge(way[i],side_dir))
    for i:int in 3:rat[i]=course*i/3.+6.4
    decorate()
    return course>=35.

func verge(p:Vector2,dir:Vector2)->float:
    for j:int in range(1,10):
        if not is_open(p+dir*j*.2):return (j-1)*.2
    return WIDTH

func point(s:float)->Vector2:
    var u:=clampf(s/SPACING,0.,way.size()-1.)
    var i:=floori(u)
    return way[i].lerp(way[mini(i+1,way.size()-1)],u-i)

func direction(s:float)->Vector2:
    return point(s-.66).direction_to(point(s+.66))

func lane(s:float,x:float)->float:
    var i:=clampi(roundi(s/SPACING),0,way.size()-1)
    return clampf(x,-left[i],right[i])

func at_lane(s:float,x:float)->Vector2:
    return point(s)+direction(s).orthogonal()*lane(s,x)

func active(i:int)->bool:
    return metres+.001>=course*i/3.

func decorate()->void:
    var stage:=0
    var mark:=9.
    while mark<course-5.:
        var k:int=[STICKS,BOARD,BARREL,LOG,BALE,STICKS,LOG,BOARD][stage%8]
        var sign_side:=1. if (stage+variant)%2 else -1.
        var x:=lane(mark,sign_side*1.08)
        if k==LOG:k=LOG if absf(x)>.7 else STICKS
        if k==LOG:x=0.
        if k in [BALE,BARREL] and absf(x)<.87:k=STICKS
        if k==BOARD and direction(mark-1.).dot(direction(mark+1.))<.85:k=STICKS
        var here:=at_lane(mark,x)
        var ok:=is_open(here)
        # Don't leave a barrel in the middle of a later crossing.
        for j:int in range(0,way.size(),2):
            if absf(j*SPACING-mark)>3. and here.distance_squared_to(way[j])<4.84:
                ok=false
                break
        if ok:
            obstacles.append(furniture.size())
            furniture.append(Vector3(mark,x,k))
        stage+=1
        mark+=7.86+1.12*sin(stage*5.3+variant)
    for i:int in range(1,4):furniture.append(Vector3(course*i/3.,0,HOLE))

func say(line:String)->void:
    ttl=1.45
    message=line

func leap()->void:
    if finish:return
    ready=false
    if air>0.:return
    air=.53
    if charge>=.33:
        charge-=.33
        burst=.64
        say("Pounce!")

func tick(dt:float,stick:Vector2)->void:
    if finish:return
    if ready and stick.length()<.28:return
    ready=false
    var steps:=maxi(1,ceili(dt*90.))
    for j:int in steps:
        if not finish:run_step(dt/steps,stick)

func run_step(dt:float,stick:Vector2)->void:
    elapsed+=dt
    ttl=maxf(0.,ttl-dt)
    air=maxf(0.,air-dt)
    up=sin(PI*air/.53)*.94
    burst=maxf(0.,burst-dt)
    charge=minf(1.,charge+dt*.044)
    var bend:=direction(metres).cross(direction(metres+2.))
    var drive:=7.3-2.75*stick.y+(4. if burst>0. else 0.)
    speed=move_toward(speed,drive,dt*13.)
    slip=lerpf(slip,-stick.x*4.5+bend*speed*.26,1.-exp(-dt*8.))
    var want:=side+slip*dt
    side=lane(metres,want)
    if absf(side-want)>.01 and absf(slip)>1.:speed*=1.-dt*.85
    metres=minf(course,metres+dt*speed)
    if next_prop<obstacles.size():
        var prop:=furniture[obstacles[next_prop]]
        if metres>=prop.x:
            var kind:=int(prop.z)
            var aligned:=absf(side-prop.y)<.68
            if kind in [BOARD,STICKS] and aligned:
                charge=minf(1.,charge+.26)
                burst=.78
                if kind==BOARD:air=.53
                say("Caught the scent   + dash")
            elif kind in [LOG,BARREL,BALE] and (kind==LOG or aligned) and up<.58:
                speed*=.31
                burst=0.
                say("Hop the log" if kind==LOG else "Skim round the outside")
            elif kind in [LOG,BARREL,BALE]:
                clean+=1
                charge=minf(1.,charge+.14)
                say("Clean run   × %d"%clean)
            next_prop+=1
    for i:int in 3:
        if rat[i]<0. or not active(i):continue
        var gap:=rat[i]-metres
        var frightened:=1.-smoothstep(1.6,8.,gap)
        rat[i]+=dt*(7.62+.24*i+frightened*1.66+sin(elapsed*2.1+i)*.52)
        offset[i]=lane(rat[i],sin(rat[i]*.43+i*3.3)*1.18)
        if absf(gap)<(1.54 if burst>0. else .85) and absf(side-offset[i])<(.98 if burst>0. else .56):
            rat[i]=-1.
            caught+=1
            say("Tagged!    %d of 3 clear"%(caught+driven))
        elif gap< -1.65 or rat[i]>=course*(i+1)/3.:
            rat[i]=-1.
            if gap<9.:
                driven+=1
                say("Off to the hedge!    %d of 3 clear"%(caught+driven))
            else:missed+=1
    if caught+driven+missed==3 or metres>=course:
        driven=3-missed-caught
        finish=true
