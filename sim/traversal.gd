class_name Traversal
extends RefCounted
const V:=preload("res://sim/valley.gd")
const Walk:=preload("res://sim/walk.gd")
const Grove:=preload("res://render_3d/orchard.gd")
const Steps:=preload("res://sim/footholds.gd")
const GRAVITY:=14.
const Canal:=V.Reach.Vale.Canal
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
    var floor_height:=V.track_height(p)+w.water.offset(p)+w.garden.flora.lift(p,w.minute)
    if w.holding.pond:
        var span:=p.distance_to(w.holding.MERE)
        var bank:=w.holding.bank_y()+.125-.285*(1.-smoothstep(1.42,1.85,span))
        floor_height=maxf(floor_height,lerpf(bank,floor_height,smoothstep(1.91,3.12,span)))
    return floor_height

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
    if support==Steps.NONE and V.shed(p) and not V.blocked(p):return Steps.NONE
    var room:=V.inside(p) and feet<V.height(V.BARN.x,V.BARN.y)+2.65
    # The barrel and the well are close neighbours. A glancing pass along
    # the stone edge should not override a straight reach for the lid.
    var lid:=V.BUTT-p
    var aim_lid:=lid.length_squared()<1.64*1.64 and dir.dot(lid.normalized())>.975 and absf(dir.cross(V.WELL-p))>.67
    var reach:=REACH
    if preview and not airborne:reach+=TAKEOFF*TAKEOFF/(2.*GRAVITY)
    for n:int in range(1,12):
        var q:=p+dir*(n*.10)
        if not V.Reach.plot(q):
            var hold:=g.hold_at(q)
            if not hold.is_finite():continue
            if hold.y-feet>reach or hold.y-feet< -1.18:continue
            if not preview:destination=Vector2(hold.x,hold.z)
            return Steps.OUTSIDE
        if not g.open_air(q):return Steps.NONE
        var id:=Steps.at(q,feet)
        if room:
            if V.blocked(q,false):return Steps.NONE
            if id==Steps.HOUSE:continue
        if not id or id==support:continue
        if aim_lid and id in [Steps.RIM,Steps.BEAM]:continue
        if id==Steps.RIM and support in [Steps.BEAM,Steps.BUTT]:continue
        var end:=Steps.landing(q,id,dir)
        if Steps.at(end,feet)!=id or not g.open_air(end) or p.distance_to(end)>1.64:return Steps.NONE
        var rise:=Steps.height_at(end,id)-feet
        # A tap near the apex may be above a low lip. Let the boots come
        # down on that surface without granting any extra height.
        var low:=-1.18 if airborne and support==Steps.NONE else -.18
        if rise<low or rise>reach:return Steps.NONE
        if not preview:destination=end
        return id
    return Steps.NONE

func mantle(w:Walk,g:Grove,dt:float) -> void:
    pull=minf(1.,pull+dt/DURATION)
    var rise:=smoothstep(0.,.75,pull)
    var across:=smoothstep(.27,1.,pull)
    w.player=origin.lerp(destination,across)
    if ledge==Steps.BUTT and origin.x<V.BUTT.x and origin.y>V.BUTT.y:
        # Draw the boots around the corner before crossing the eaves.
        var corner:=Vector2(destination.x,origin.y)
        w.player=origin.bezier_interpolate(corner,corner,destination,across)
    var end_y:=g.hold_at(destination).y if ledge==Steps.OUTSIDE else Steps.height_at(destination,ledge)
    var y:=lerpf(origin_y,end_y,rise)+.136*sin(PI*pull)
    if end_y<origin_y:y=lerpf(origin_y,end_y,smoothstep(.05,1.,pull))
    up=y-floor_y(w,w.player)
    if pull>=1.:
        pull=0.
        airborne=false
        support=ledge
        settle=.105

func advance(w:Walk,g:Grove,dir:Vector2,dt:float) -> void:
    if pull>0.:
        mantle(w,g,dt)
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
            mantle(w,g,dt)
            return
    # Saves from before the cabinet was fitted can start in its footprint.
    # Move those boots just clear of the doors, never a walker on the roof.
    if up<2.65 and V.inside(w.player) and V.wardrobe_blocks(w.player):
        w.player.x=V.WARDROBE.x-V.WARDROBE_CLEARANCE-.01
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
        # The same X/Z can be a lane or a towpath. Only walkers who
        # entered on a high bank may cross above the piers.
        var route:=Canal.passage(w.player,p,Canal.deck_at(w.player,feet))
        if route!=0:
            if route>0 and not w.holding.barrow.pushing:w.player=p
            else:w.pace[axis]=0.
            continue
        var id:=Steps.at(p,feet)
        var lip:=Steps.height_at(p,id)
        var hold:=g.hold_at(p)
        if hold.is_finite():
            id=Steps.OUTSIDE
            lip=hold.y
        var roof:=id in [Steps.SHED,Steps.HOUSE]
        var under:=roof and feet<lip-1.5
        if under:
            id=Steps.NONE
            lip=-INF
        var gap:=not id and p.distance_squared_to(V.WELL)<.40*.40
        # Permit a player who saved inside the formerly decorative bin
        # to step out. A wheelbarrow has a separate wheel clearance probe.
        var bin_wall:=w.holding.in_bin(p) and not w.holding.in_bin(w.player) and up<1.27
        if bin_wall or w.holding.fields.solid(p) or (not hold.is_finite() and not g.can_walk(p)) or (gap and not airborne and support!=Steps.BEAM):
            w.pace[axis]=0.
        elif under and V.blocked(p,false):
            w.pace[axis]=0.
        elif id and not under and feet<lip-.075 and (id!=support or (id==Steps.OUTSIDE and lip-feet>.23)):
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
    # On a short drop beside the beam, plant the boots on the nearest
    # stone instead of inventing a floor across the open shaft.
    var radial:=w.player-V.WELL
    if airborne and radial.length_squared()<.40*.40 and absf(radial.y)>=Steps.BEAM_HALF_WIDTH:
        if feet<=Steps.height_at(w.player,Steps.RIM):
            w.player=V.WELL+radial.normalized()*.59
            w.pace=Vector2.ZERO
    var floor_height:=floor_y(w,w.player)
    var at:=Steps.at(w.player,feet)
    var top:=Steps.height_at(w.player,at)
    var outer:=g.hold_at(w.player)
    if Canal.span(w.player.y) and Canal.deck_at(w.player,feet):
        top=Canal.PATH
        at=Steps.NONE
    elif outer.is_finite():
        at=Steps.OUTSIDE
        top=outer.y
    # The door and the loft share a footprint. Keep indoor jumps below the beams.
    if at in [Steps.SHED,Steps.HOUSE] and support!=at and feet<top-1.5:
        at=Steps.NONE
        top=-INF
    if at in [Steps.NONE,Steps.TABLE,Steps.BED] and (V.shed(w.player) or V.inside(w.player)):
        var ceiling:=floor_height+(.73 if V.shed(w.player) else 1.27)
        if feet>ceiling:
            feet=ceiling
            vertical=minf(0.,vertical)
    var base:=maxf(floor_height,top)
    if not airborne or (feet<=base and vertical<=0.):
        support=at
        up=base-floor_height
        vertical=0.
        airborne=false
        catch_time=0.
    else:
        up=feet-floor_height
