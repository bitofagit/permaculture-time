extends RefCounted
## The house fronts, stonework and collisions are checked against these
## centre lines. Coordinates are in metres. The flagstone width includes
## the pavement. A dead end is rounded off where the last address ends.
const WIDTH:=3.1
const ORIGIN:=Vector2(-280,-450)
const SIZE:=Vector2i(240,320)
const RUNS:Array[Vector4]=[
    Vector4(-268,-426,-268,-325),Vector4(-230,-426,-230,-307),
    Vector4(-176,-426,-176,-325),Vector4(-214,-352,-214,-325),
    Vector4(-268,-426,-176,-426),Vector4(-268,-409,-230,-409),
    Vector4(-268,-374,-176,-374),Vector4(-268,-352,-176,-352),
    Vector4(-268,-325,-176,-325)]
const POST:=[Vector2(-268,-352),Vector2(-230,-352),Vector2(-230,-374),
    Vector2(-176,-374),Vector2(-176,-426),Vector2(-268,-426)]

static func distance_to_road(p:Vector2)->float:
    var d:=INF
    for l:Vector4 in RUNS:
        var a:=Vector2(l.x,l.y)
        var b:=Vector2(l.z,l.w)
        d=minf(d,p.distance_squared_to(p.clamp(a,b)))
    return sqrt(d)

## Bake once per landscape. The shader samples this small distance map
## rather than repeating the loop for every pixel every frame.
static func paint()->ImageTexture:
    return raster(RUNS,ORIGIN,SIZE)

# The northern drive bows through a clear arch instead of the pier. End
# the circuit before the old boundary turns back towards the viaduct.
static func north(x:float)->float:
    return lerpf(-391.+9.*sin(x*.026),-382.,1.-smoothstep(5.,42.,absf(x-234.)))

static func south(x:float)->float:
    return -436.+8.*sin(maxf(0.,x-253.)*.043)

static func on_drive(p:Vector2)->bool:
    if p.x> -176. and p.x< -152. and absf(p.y+426.)<2.:return true
    if p.x< -30. or p.x>288.:return false
    if p.x>284. and p.y>south(286.) and p.y<north(286.):return true
    return minf(absf(p.y-south(p.x)),absf(p.y-north(p.x)))<2.

static func drives()->ImageTexture:
    var paths:Array[Vector4]=[Vector4(-176,-426,-152,-426),Vector4(286,south(286.),286,north(286.))]
    for x:int in range(-28,286,2):
        paths.append(Vector4(x,south(x),x+2,south(x+2)))
        paths.append(Vector4(x,north(x),x+2,north(x+2)))
    return raster(paths,Vector2(-184,-454),Vector2i(984,176))

static func raster(paths:Array[Vector4],origin:Vector2,dimensions:Vector2i)->ImageTexture:
    var img:=Image.create(dimensions.x,dimensions.y,false,Image.FORMAT_R8)
    img.fill(Color.WHITE)
    for l:Vector4 in paths:
        var a:=Vector2(l.x,l.y)
        var b:=Vector2(l.z,l.w)
        var lo:=Vector2i((a.min(b)-origin)*2.)-Vector2i(12,12)
        var hi:=Vector2i((a.max(b)-origin)*2.)+Vector2i(12,12)
        for y:int in range(lo.y,hi.y):
            for x:int in range(lo.x,hi.x):
                var p:=origin+Vector2(x+.5,y+.5)*.5
                var d:=minf(img.get_pixel(x,y).r,p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,b))/6.)
                img.set_pixel(x,y,Color(d,0,0))
    return ImageTexture.create_from_image(img)
