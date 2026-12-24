class_name SoilTrace
extends RefCounted

# Only the drawing uses this finer resolution. R measures distance in from
# the edge of a swept tool. G identifies the implement that made the mark.
const V:=preload("res://sim/valley.gd")
const PPM:=12
const SIDE:=V.N*PPM
const RADII:Array[float]=[0.,.54,.66,.46,1.2,.63]
const MARGIN:=.24
var pixels:=Image.create(SIDE,SIDE,false,Image.FORMAT_RG8)
var version:=0
var cached:=PackedByteArray()
var dirty:=false

func sweep(a:Vector2,b:Vector2,tool:int) -> void:
    var width:=RADII[tool]+MARGIN
    var origin:=Vector2.ONE*(V.N*.5)
    var start:=(a+origin)*PPM-Vector2.ONE*.5
    var finish:=(b+origin)*PPM-Vector2.ONE*.5
    var r:=width*PPM
    var lo:=Vector2i((start.min(finish)-Vector2.ONE*r).floor()).max(Vector2i.ZERO)
    var hi:=Vector2i((start.max(finish)+Vector2.ONE*r).ceil()).min(Vector2i.ONE*(SIDE-1))
    var axis:=finish-start
    var span:=maxf(axis.length_squared(),.00001)
    var touched:=false
    for y:int in range(lo.y,hi.y+1):
        for x:int in range(lo.x,hi.x+1):
            var offset:=Vector2(x,y)-start
            var u:=clampf(offset.dot(axis)/span,0.,1.)
            var depth:=1.-(offset-axis*u).length()/r
            if depth<=0.:continue
            var old:=pixels.get_pixel(x,y)
            if roundi(old.g*5.)==tool and depth<=old.r+.002:continue
            if old.r>.05 and depth<MARGIN/width:continue
            pixels.set_pixel(x,y,Color(depth,tool*.2,0.))
            touched=true
    if touched:
        version+=1
        dirty=true

# Unchanged checkpoints share the same compressed bytes. Never re-run a
# player's gesture when revisiting a past minute.
func pack() -> PackedByteArray:
    if dirty:
        cached=pixels.get_data().compress(FileAccess.COMPRESSION_ZSTD)
        dirty=false
    return cached

func restore(bytes:PackedByteArray) -> void:
    if not dirty and bytes==cached:return
    cached=bytes
    dirty=false
    if bytes.is_empty():pixels.fill(Color.BLACK)
    else:pixels.set_data(SIDE,SIDE,false,Image.FORMAT_RG8,bytes.decompress(SIDE*SIDE*2,FileAccess.COMPRESSION_ZSTD))
    version+=1
