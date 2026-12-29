extends RefCounted
## A survey of the same roads drawn by hill and fells. This determines
## tyre grip. The deeper soil model still owns compaction and tread.
const V:=preload("res://sim/valley.gd")
const I:=V.Reach.Vale
enum {ROAD,GRAVEL,GRASS,MUD,SAND,FORD,PLANKS}
const LABEL:=["Road","Gravel","Grass","Mud","Sand","Shallows","Timber"]
# Throttle, amount of lateral slip, and rate of grip recovery.
const POWER:=[1.13,.97,.91,.68,.62,.63,1.02]
const SLIDE:=[.23,.58,.77,1.,.51,.67,.31]
const GRIP:=[10.8,7.5,6.1,4.8,5.7,5.8,9.]
const GRAVITY:=12.8
const HALF_AXLE:=.76

static func ground(p:Vector2,wet:float,bus:I.Road)->int:
    if V.river_depth(p)>.045:return FORD
    var bank:=V.Banks.near(p)
    if bank and bank.timber:return PLANKS
    if I.ramp(p)>=0:return PLANKS
    if I.Links.bunker(p):return SAND
    var x:=p.x
    var z:=p.y
    if I.town(p) and I.Streets.distance_to_road(p)<I.Streets.WIDTH:return ROAD
    if I.Road.verge(p) or (absf(x+176.)<5. and absf(z+349.)<11.):
        if p.distance_squared_to(bus.line.get_closest_point(p))<3.65*3.65:return ROAD
    if V.Reach.plot(p):
        if V.paved(p):return ROAD
        if absf(z-V.lane(x))<1.9 or V.wear(x,z)>.45:return GRAVEL
    if V.Reach.lane_distance(p)<1.65:return GRAVEL
    if z< -254.:
        if z> -330. and absf(x+81.)<2.:return GRAVEL
        if z> -341. and absf(x+96.)<2.:return GRAVEL
        if x> -155. and x< -26. and minf(absf(z+310.),absf(z+489.))<2.:return GRAVEL
        if z> -490. and z< -314. and minf(absf(x+154.),absf(x+28.))<1.95:return GRAVEL
        if I.Streets.on_drive(p):return GRAVEL
    return MUD if wet>.68 else GRASS

# Sample the tangent over a wheelbase, then the fall away beyond the
# front wheels. A convex bend requires downward acceleration v² / radius.
# If that exceeds gravity there is no normal force to hold us down.
# Predict short-term clearance as well, to filter ripples smaller than
# tyre travel. delta time only enters the flight integrator, not this test.
static func launch(p:Vector2,dir:Vector2,speed:float,board:bool)->float:
    if speed<7.2 or V.river_depth(p)>.025:return -INF
    # Where the deck is straight, a small dip under the boards must
    # not count as the lip. Wait for the wheelbase to reach the ridge.
    var bank:=V.Banks.near(p)
    if bank and bank.timber and absf((p-bank.at).dot(bank.normal))>.24:return -INF
    var h:=V.track_height(p)
    var rear:=p-dir*HALF_AXLE
    var back:=V.track_height(rear)
    var front:=p+dir*HALF_AXLE
    var ahead:=V.track_height(front)
    var slope:=(ahead-back)/(2.*HALF_AXLE)
    # The front tyre can see a crest before the axle has cleared it.
    # At a sharp break keep the uphill velocity of the rear contact.
    if board or (h-back)>(ahead-h)+.041:slope=(h-back)/HALF_AXLE
    if absf(slope)>.89 or absf(h-back)>.82:return -INF
    var vertical:=clampf(speed*slope,-6.2,8.6)
    var radius_drop:=(2.*h-ahead-back)/(HALF_AXLE*HALF_AXLE)
    if not board and radius_drop*speed*speed<GRAVITY*1.07:return -INF
    var reach:=clampf(speed*.175,1.85,4.35)
    var t:=reach/speed
    var ahead_pos:=p+dir*reach
    var clearance:=h+vertical*t-.5*GRAVITY*t*t-V.track_height(ahead_pos)
    if clearance<.092 or (not board and absf(h-ahead)>.84):return -INF
    # An edge can launch a level or even descending vehicle. Negative
    # vertical velocity is valid as long as the ground falls faster.
    return vertical
