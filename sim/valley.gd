class_name Valley
extends RefCounted
## Metres. A continuous surface sampled by both the catchment and the walker.
# The gate is on the high, northern side. Downstream is south.
const NORTH:=PI
const EAST:=Vector3.LEFT
const SOUTH:=Vector3.FORWARD
const HALF := 40
const N := 81
const COUNT := N * N
const TREE := Vector2(6.4, 17.8)
const FIRS:Array[Vector2]=[Vector2(9,-6),Vector2(13,-9)]
const BARN := Vector2(-13.9, 21.3)
const SPAWN := Vector2(0.0, 27.2)
const HOLLOW := Vector2(4.0, -4.0)
const GATE := 23.0
# The original BARN is the inhabited farmhouse. Keep old map references.
const STORE:=Vector2(-5.9,33.75)
const GARAGE:=Vector2(6.1,33.75)
const POST:=Vector2(-1.75,30.65)
const MABEL:=Vector2(-2.38,25.15)
const KIT:=Vector2(3.84,24.32)
const WAGON:=Vector2(4.5,28.62)

# Matched by hill.gdshader. The lane follows the existing surface, preserving
# the terrain samples used by runoff and infiltration.
static func lane(x:float) -> float:
    var bend:=smoothstep(-28.,-25.,x)+smoothstep(36.,40.,-x)
    var lane_z:=28.62+.95*sin(maxf(absf(x)-9.,0.)*.19)
    return lerpf(30.,lane_z,bend) if x< -25. else lane_z

# Distance to the nearest edge of the three runs of stone flags.
# The same metre dimensions drive hill.gdshader, vegetation and the hoe.
static func paved(p:Vector2) -> bool:
    if p.y<17. or p.y>37.:return false
    return (absf(p.x)<9.15 and absf(p.y-30.4)<6.55) or \
        (absf(p.x+12.15)<4.65 and absf(p.y-27.35)<3.25) or \
        (absf(p.x+5.3)<2.12 and absf(p.y-21.3)<3.94)

static func loading_bay(p:Vector2) -> bool:
    return absf(p.y-STORE.y)<2.62 and (absf(p.x-STORE.x)<3.16 or absf(p.x-GARAGE.x)<3.16)

static func cart_body(p:Vector2) -> bool:
    var q:=p-WAGON
    return (absf(q.x)<1.26 and absf(q.y)<1.05) or (q.x>=1.26 and q.x<3.85 and absf(q.y)<.69)

static func channel(z: float) -> float:
    return 3.7 + sin(z * 0.16) * 3.4 + cos(z * 0.32) * 1.2

static func path(z: float) -> float:
    return 2.45 * sin((z - 25.0) * 0.29) - 15.0 * smoothstep(-23.0, 11.0, -z)

static func bell(x: float, z: float, width: float, depth: float) -> float:
    return exp(-x*x/(width*width) - z*z/(depth*depth))

const Reach:=preload("res://sim/reach.gd")

static func height(x:float,z:float)->float:
    if absf(x)<=40. and absf(z)<=40.:return orchard(x,z)
    return Reach.deck(Vector2(x,z),ground(x,z))+Reach.Vale.lift(Vector2(x,z))

# Ground remains the original soil level for walls, crops and drainage.
# Boots and tyres can be higher where the farm track crosses a bank.
const Banks:=preload("res://sim/field_banks.gd")
static func track_height(p:Vector2)->float:
    return height(p.x,p.y)+Banks.rise(p)

const SWIM:=1.12
const SINK:=1.29
static func river_depth(p:Vector2)->float:
    var line:=Reach.waterline(p)
    if not is_finite(line):return 0.
    return maxf(0.,line-height(p.x,p.y))

static func ground(x:float,z:float)->float:
    var margin:=maxf(absf(x),absf(z))-40.
    if margin<=0.:return orchard(x,z)
    var edge:=orchard(clampf(x,-40.,40.),clampf(z,-40.,40.)) if margin<16. else 0.
    return Reach.terrain(Vector2(x,z),edge,margin)

static func orchard(x: float, z: float) -> float:
    var h := 7.5 + 0.179*z + 0.0046*x*x
    h += 0.56*sin(x*0.22+z*0.08) + 0.38*sin(z*0.35-x*0.12)
    h += 1.2*bell(x+13,z-7,9,9) - 2.35*bell(x-4,z+4,7,6)
    h -= 0.56*bell(x-channel(z),0,2.1,1)
    h -= 0.18*bell(x-path(z),0,1.1,1)
    h += 0.08*sin(x*0.85+z*0.72)*sin(z*0.76-x*0.26)
    # One shallow fall through the fold, with a level house and log store.
    # Blend at the verges so the cart can leave without a step in the road.
    var bank:=maxf(absf(x+3.5)-12.,absf(z-28.25)-4.8)
    h=lerpf(12.42+.115*(z-25.),h,smoothstep(0.,3.8,bank))
    # A level threshold stops the foundation of the gate sinking below
    # the uphill approach. The jump solver measures the rail from here.
    var lip:=maxf(absf(x-2.4)-4.6,absf(z-GATE)-1.)
    h=lerpf(12.36,h,smoothstep(0.,1.25,lip))
    var home:=maxf(absf(x-BARN.x+1.35)-6.02,absf(z-BARN.y)-3.86)
    h=lerpf(12.42,h,smoothstep(0.,3.4,home))
    var pad:=maxf(absf(x-SHED.x)/2.48,absf(z-SHED.y)/1.93)
    return lerpf(11.24,h,smoothstep(1.,1.57,pad))

# Keep the worn hillside footpath separate from naturally heavy clay.
# Both restrict drainage, but only the path has a compacted, stony base.
static func wear(x:float,z:float)->float:
    return 1.-smoothstep(.83,1.72,absf(x-path(z))+.18*sin(z*2.3))

static func clay(x: float, z: float) -> float:
    var lane:=wear(x,z)
    var rill := 0.84*(1.0-smoothstep(0.5,1.85,absf(x-channel(z))))
    return maxf(maxf(lane,rill),0.95*bell(x-4,z+4,6,5))

## Turn a map position into a 3D point. Map x and y become world x and z. World y is
## height above the ground plane. A positive lift places the object above the local
## surface.
static func point(p: Vector2, lift: float=0.0) -> Vector3:
    return Vector3(p.x, height(p.x,p.y)+lift, p.y)

## Find the nearest garden cell and flatten its row and column into one number. The
## centre (0, 0) is row 40, column 40, so its address is 40 × 81 + 40 = 3280. Check
## Reach.plot first for points that might be outside this map.
static func cell(p: Vector2) -> int:
    return clampi(roundi(p.y)+HALF,0,N-1)*N+clampi(roundi(p.x)+HALF,0,N-1)

## Return the map centre of a cell. Integer division finds the row. The remainder (%)
## finds the column. Subtract HALF to put the origin back in the middle.
static func position_of(i: int) -> Vector2:
    @warning_ignore("integer_division")
    return Vector2(i%N-HALF,i/N-HALF)

const SHED:=Vector2(-6.2,13.2)
const WELL:=Vector2(-2.4,18.2)
# Keep the half-metre X exact. Adding 2.7 to -6.2 can round the overflow
# into the adjacent catchment cell on the old layout.
const BUTT:=Vector2(-3.5,SHED.y+1.5)
const MINT:=Vector2(3.3,19.5)
const NETTLE:=Vector2(4.45,17.6)
const DOOR:=BARN+Vector2(0,3.3)
# Front of the built-in wardrobe, facing the rug at the foot of the bed.
const WARDROBE:=BARN+Vector2(3.14,.29)
const WARDROBE_CLEARANCE:=.34

static func wardrobe_blocks(p:Vector2)->bool:
    var d:=p-WARDROBE
    return d.x> -WARDROBE_CLEARANCE and d.x<.86 and absf(d.y)<.83

static func inside(p:Vector2) -> bool:
    var q:=(p-BARN).abs()
    return q.x<3.93 and q.y<2.96

static func shed(p:Vector2) -> bool:
    return absf(p.x-SHED.x)<2.52 and absf(p.y-SHED.y)<1.87

static func at_rack(p:Vector2) -> bool:
    var q:=p-SHED
    return absf(q.x)<1.98 and q.y>=-.6 and q.y<=2.55

static func blocked(p:Vector2,furniture:bool=true,fixed_guests:bool=true) -> bool:
    if p.y>24.:
        if loading_bay(p) or cart_body(p):return true
        if p.distance_squared_to(POST)<.19:return true
        if fixed_guests and (p.distance_squared_to(MABEL)<.25 or p.distance_squared_to(KIT)<.25):return true
    var q:=p-BARN
    if absf(q.x)<4.27 and absf(q.y)<3.25:
        if absf(q.x)>3.62 or q.y< -2.62:return true
        if q.y>2.62 and absf(q.x)>.90:return true
        if furniture and absf(q.x)>2.18 and q.y<1.:return true
        # This fitted cabinet reaches the ceiling. A jump cannot pass
        # through it even when low furniture is being tested separately.
        if wardrobe_blocks(p):return true
    var s:=p-SHED
    if absf(s.x)<2.48 and absf(s.y)<1.96 and (absf(s.x)>1.91 or s.x>1.61 or s.y< -.42):return true
    return p.distance_to(WELL)<.66 or p.distance_to(BUTT)<.56
