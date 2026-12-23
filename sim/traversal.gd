class_name Traversal
extends RefCounted
const V:=preload("res://sim/valley.gd")
const Walk:=preload("res://sim/walk.gd")
const Grove:=preload("res://render_3d/orchard.gd")
const Steps:=preload("res://sim/footholds.gd")
const GRAVITY:=14.
const TAKEOFF:=5.65
const REACH:=1.20
const DURATION:=.47
var support:=Steps.NONE
var up:=0.
var vertical:=0.
var airborne:=false
var catch_time:=0.
var pull:=0.
var origin:=Vector2.ZERO
var origin_y:=0.
var destination:=Vector2.ZERO
var ledge:=Steps.NONE
var settle:=0.

func on_field() -> bool:
    return not airborne and support==Steps.NONE

func floor_y(w:Walk,p:Vector2) -> float:
    return V.height(p.x,p.y)+w.water.offset(p)

func jump() -> void:
    if pull>0.:return
    if airborne:
        # Keep a quick second tap until the hands reach the lip. Never add velocity.
        catch_time=.40
        return
    vertical=TAKEOFF
    airborne=true
    settle=0.

func find_hold(w:Walk,g:Grove,dir:Vector2,preview:bool=false) -> int:
    var p:=w.player
    var feet:=floor_y(w,p)+up
    if support==Steps.NONE and (V.shed(p) or V.inside(p)):return Steps.NONE
    var reach:=REACH
    if preview and not airborne:reach+=TAKEOFF*TAKEOFF/(2.*GRAVITY)
    for n:int in range(1,12):
        var q:=p+dir*(n*.10)
        if not g.open_air(q) or q.distance_to(V.WELL)<.66:return Steps.NONE
        var id:=Steps.at(q)
        if not id or id==support:continue
        var end:=Steps.landing(q,id,dir)
        if Steps.at(end)!=id or not g.open_air(end) or p.distance_to(end)>1.64:return Steps.NONE
        var rise:=Steps.height_at(end,id)-feet
        if rise<-.18 or rise>reach:return Steps.NONE
        if not preview:destination=end
        return id
    return Steps.NONE

func mantle(w:Walk,dt:float) -> void:
    pull=minf(1.,pull+dt/DURATION)
    var rise:=smoothstep(0.,.75,pull)
    var across:=smoothstep(.27,1.,pull)
    w.player=origin.lerp(destination,across)
    var y:=lerpf(origin_y,Steps.height_at(destination,ledge),rise)+.136*sin(PI*pull)
    up=y-floor_y(w,w.player)
    if pull>=1.:
        pull=0.
        airborne=false
        support=ledge
        settle=.105

func advance(w:Walk,g:Grove,dir:Vector2,dt:float) -> void:
    if pull>0.:
        mantle(w,dt)
        return
    if settle>0.:
        settle-=dt
        w.pace=Vector2.ZERO
        return
    if catch_time>0.:
        catch_time-=dt
        ledge=find_hold(w,g,dir)
        if ledge:
            catch_time=0.
            vertical=0.
            origin=w.player
            origin_y=floor_y(w,w.player)+up
            w.pace=Vector2.ZERO
            mantle(w,dt)
            return
    # Substep horizontal contacts and integrate gravity in world space. A change
    # of terrain below a jump must not change the height of its arc.
    var count:=maxi(1,ceili(dt*90.))
    for i:int in count:move(w,g,dt/count)

func move(w:Walk,g:Grove,dt:float) -> void:
    var feet:=floor_y(w,w.player)+up
    if airborne:
        feet+=(vertical-.5*GRAVITY*dt)*dt
        vertical-=GRAVITY*dt
    for axis:int in 2:
        if is_zero_approx(w.pace[axis]):continue
        var p:=w.player
        p[axis]+=w.pace[axis]*dt
        var id:=Steps.at(p)
        var lip:=Steps.height_at(p,id)
        var roof:=id in [Steps.SHED,Steps.HOUSE]
        var under:=roof and feet<lip-1.5
        if not g.open_air(p) or p.distance_to(V.WELL)<.66:
            w.pace[axis]=0.
        elif under and V.blocked(p):
            w.pace[axis]=0.
        elif id and not under and feet<lip-.075 and id!=support:
            w.pace[axis]=0.
        else:
            w.player=p
            if not airborne and support:
                if id!=support and lip<feet-.10:
                    airborne=true
                    support=Steps.NONE
                else:
                    support=id
                    feet=lip
    var floor_height:=floor_y(w,w.player)
    var at:=Steps.at(w.player)
    var top:=Steps.height_at(w.player,at)
    # The door and the loft share a footprint. Keep indoor jumps below the beams.
    if at in [Steps.SHED,Steps.HOUSE] and support!=at and feet<top-1.5:
        if V.shed(w.player) or V.inside(w.player):
            var ceiling:=floor_height+(.73 if at==Steps.SHED else 1.27)
            if feet>ceiling:
                feet=ceiling
                vertical=minf(0.,vertical)
        at=Steps.NONE
        top=-INF
    var base:=maxf(floor_height,top)
    if not airborne or (feet<=base and vertical<=0.):
        support=at
        up=base-floor_height
        vertical=0.
        airborne=false
        catch_time=0.
    else:
        up=feet-floor_height
