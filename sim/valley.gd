class_name Valley
extends RefCounted
## Metres. A continuous surface sampled by both the catchment and the walker.
const HALF := 40
const N := 81
const COUNT := N * N
const TREE := Vector2(6.4, 17.8)
const BARN := Vector2(-16.0, -12.0)
const SPAWN := Vector2(0.0, 27.2)
const HOLLOW := Vector2(4.0, -4.0)
const GATE := 23.0

static func channel(z: float) -> float:
    return 3.7 + sin(z * 0.16) * 3.4 + cos(z * 0.32) * 1.2

static func path(z: float) -> float:
    return 2.45 * sin((z - 25.0) * 0.29) - 15.0 * smoothstep(-23.0, 11.0, -z)

static func bell(x: float, z: float, width: float, depth: float) -> float:
    return exp(-x*x/(width*width) - z*z/(depth*depth))

static func height(x: float, z: float) -> float:
    var h := 7.5 + 0.179*z + 0.0046*x*x
    h += 0.56*sin(x*0.22+z*0.08) + 0.38*sin(z*0.35-x*0.12)
    h += 1.2*bell(x+13,z-7,9,9) - 2.35*bell(x-4,z+4,7,6)
    h -= 0.56*bell(x-channel(z),0,2.1,1)
    h -= 0.18*bell(x-path(z),0,1.1,1)
    h += 0.08*sin(x*0.85+z*0.72)*sin(z*0.76-x*0.26)
    h = lerpf(h, 7.15, 1.0-smoothstep(1.0,1.8,maxf(absf(x+16.0)/5.5,absf(z+12.0)/3.9)))
    return h

static func clay(x: float, z: float) -> float:
    var lane := 1.0-smoothstep(0.83,1.72,absf(x-path(z))+0.18*sin(z*2.3))
    var rill := 0.84*(1.0-smoothstep(0.5,1.85,absf(x-channel(z))))
    return maxf(maxf(lane,rill),0.95*bell(x-4,z+4,6,5))

static func point(p: Vector2, lift: float=0.0) -> Vector3:
    return Vector3(p.x, height(p.x,p.y)+lift, p.y)

static func cell(p: Vector2) -> int:
    return clampi(roundi(p.y)+HALF,0,N-1)*N+clampi(roundi(p.x)+HALF,0,N-1)

static func position_of(i: int) -> Vector2:
    @warning_ignore("integer_division")
    return Vector2(i%N-HALF,i/N-HALF)
