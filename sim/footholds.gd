class_name Footholds
extends RefCounted
## The same footprints block ground movement and support the walker's boots.
const V:=preload("res://sim/valley.gd")
enum { NONE, FENCE, LEAF, STONE, BUTT, CASK, LOGS, SHED, HOUSE, RIM, BEAM, TABLE, BED, STACK, OUTSIDE }
const NAMES:Array[String]=["","fence","gate","wall","barrel","barrel","log stack","shed roof","house roof","well rim","well beam","table","bed","chimney cap","wall or ledge"]
const WALLS:Array[float]=[V.GATE,-20.,8.,-32.]
const LOG_STORE:=V.BARN+Vector2(-5.16,.55)
const BARREL:=V.BARN+Vector2(-6.58,.55)
const TABLE_CENTRE:=V.BARN+Vector2(-3.1,-1.5)
const BED_CENTRE:=V.BARN+Vector2(3.,-1.51)
const WELL_RADIUS:=.76
const BEAM_HALF_WIDTH:=.20
const WELL_TOP:=2.235
const CHIMNEY:=V.BARN+Vector2(-2.7,-1.5)

static func wall_at(line:int,x:float) -> bool:
    match line:
        0:return x>6.85 or x< -21.8 or (x> -9.57 and x< -7.55)
        1:return x < -19 or (x > -5 and x<1) or x>7
        2:return x < -21 or x>15
        _:return absf(x)>9

# A roof, a room and its furniture can occupy the same point on the plan.
# An omitted height queries the outside surface for cameras and map geometry.
static func at(p:Vector2,feet:float=INF) -> int:
    if absf(p.x)>40. or absf(p.y)>40.:return NONE
    if absf(p.y-V.GATE)<.54 and absf(p.x)>1.39:
        if wall_at(0,p.x):return STONE
        if p.x> -2.19:return FENCE
    if absf(p.x+1.56)<.37 and p.y>V.GATE-3.58 and p.y<V.GATE:return LEAF
    for j:int in range(1,4):
        if absf(p.y-WALLS[j])>3.39:continue
        if wall_at(j,p.x) and absf(p.y-WALLS[j]-sin(p.x*.16)*2.8)<.58:return STONE
    var d:=(p-V.SHED).abs()
    if p.distance_squared_to(V.BUTT)<.57*.57 and (d.x>2.32 or d.y>1.96):return BUTT
    if d.x<2.48 and d.y<1.96:return SHED
    var well:=(p-V.WELL).abs()
    if well.x<.88 and well.y<BEAM_HALF_WIDTH:return BEAM
    if well.length_squared()<WELL_RADIUS*WELL_RADIUS and well.length_squared()>=.40*.40:return RIM
    d=(p-V.BARN).abs()
    if d.x<4.38 and d.y<3.52:
        if feet<V.height(V.BARN.x,V.BARN.y)+2.65:
            var desk:=(p-TABLE_CENTRE).abs()
            var bed:=(p-BED_CENTRE).abs()
            if desk.x<.68 and desk.y<1.10:return TABLE
            if bed.x<.69 and bed.y<1.12:return BED
        else:
            var cap:=(p-CHIMNEY).abs()
            if cap.x<.58 and cap.y<.65:return STACK
        return HOUSE
    d=(p-LOG_STORE).abs()
    if d.x<.78 and d.y<1.04:return LOGS
    if p.distance_squared_to(BARREL)<.62*.62:return CASK
    return NONE

static func height_at(p:Vector2,id:int) -> float:
    match id:
        FENCE:
            var x:=absf(p.x)
            var h:=1.42-.039*(x-3.16)
            if absf(x-1.91)<.22:h=1.76
            elif absf(x-4.41)<.15:h=1.56
            return V.height(0.,V.GATE)+h
        LEAF:return V.height(0.,V.GATE)+1.34
        STONE:return V.height(p.x,p.y)+1.055
        BUTT:return V.height(V.BUTT.x,V.BUTT.y)+1.21
        RIM:return V.height(V.WELL.x,V.WELL.y)+.915
        BEAM:return V.height(V.WELL.x,V.WELL.y)+WELL_TOP
        TABLE:return V.height(V.BARN.x,V.BARN.y)+.90
        BED:return V.height(V.BARN.x,V.BARN.y)+.91
        STACK:return V.height(V.BARN.x,V.BARN.y)+7.61
        CASK:return V.height(BARREL.x,BARREL.y)+1.21
        LOGS:return V.height(LOG_STORE.x,LOG_STORE.y)+2.57
        SHED:return V.height(V.SHED.x,V.SHED.y)+3.77-.366*absf(p.x-V.SHED.x)
        HOUSE:return V.height(V.BARN.x,V.BARN.y)+6.90-.60*absf(p.x-V.BARN.x)
    return -INF

static func landing(p:Vector2,id:int,direction:Vector2) -> Vector2:
    match id:
        FENCE:return Vector2(p.x,V.GATE)
        LEAF:return Vector2(-1.555,p.y)
        STONE:
            var z:=V.GATE
            for j:int in range(1,4):
                var line:=WALLS[j]+sin(p.x*.16)*2.8
                if absf(line-p.y)<.58:z=line
            return Vector2(p.x,z)
        BUTT:return V.BUTT
        CASK:return BARREL
        RIM:
            var radial:=(p-V.WELL).normalized()
            radial.y=signf(radial.y)*maxf(.41,absf(radial.y))
            return V.WELL+radial.normalized()*.61
        BEAM:return Vector2(clampf(p.x,V.WELL.x-.69,V.WELL.x+.69),V.WELL.y)
        TABLE:return TABLE_CENTRE+(p-TABLE_CENTRE).clamp(Vector2(-.36,-.77),Vector2(.36,.77))
        BED:return BED_CENTRE+(p-BED_CENTRE).clamp(Vector2(-.37,-.77),Vector2(.37,.77))
        STACK:return Vector2(clampf(p.x,CHIMNEY.x-.34,CHIMNEY.x+.34),CHIMNEY.y)
    return p+direction*.43
