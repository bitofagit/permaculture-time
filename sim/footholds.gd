class_name Footholds
extends RefCounted
## The same footprints block ground movement and support the walker's boots.
const V:=preload("res://sim/valley.gd")
enum { NONE, FENCE, LEAF, STONE, BUTT, CASK, LOGS, SHED, HOUSE }
const NAMES:Array[String]=["","fence","gate","wall","barrel","barrel","log stack","shed roof","house roof"]
const WALLS:Array[float]=[V.GATE,-20.,8.,-32.]
const LOG_STORE:=V.BARN+Vector2(-5.16,.55)
const BARREL:=V.BARN+Vector2(-6.58,.55)
const CHIMNEY:=V.BARN+Vector2(-2.7,-1.5)

static func wall_at(line:int,x:float) -> bool:
    match line:
        0:return absf(x)>6.85
        1:return x < -19 or (x > -5 and x<1) or x>7
        2:return x < -21 or x>15
        _:return absf(x)>9

static func at(p:Vector2) -> int:
    if absf(p.y-V.GATE)<.54 and absf(p.x)>1.39:
        return STONE if wall_at(0,p.x) else FENCE
    if absf(p.x+1.56)<.37 and p.y>V.GATE-3.58 and p.y<V.GATE:return LEAF
    for j:int in range(1,4):
        if absf(p.y-WALLS[j])>3.39:continue
        if wall_at(j,p.x) and absf(p.y-WALLS[j]-sin(p.x*.16)*2.8)<.58:return STONE
    var d:=(p-V.SHED).abs()
    if d.x<2.48 and d.y<1.96:return SHED
    if p.distance_squared_to(V.BUTT)<.62*.62:return BUTT
    d=(p-V.BARN).abs()
    if d.x<4.38 and d.y<3.52:return HOUSE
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
    return p+direction*.43
