extends RefCounted
## Contact relief and compression live in the farm, not in the renderer.
## Eight metre squares are allocated only on contact. A byte per sample
## holds a signed profile, 128 level, darker raised, brighter depressed.
## The sparse relief never enters the 1 m water budget as extra water.
const V:=preload("res://sim/valley.gd")
const I:=V.Reach.Vale
const M:=8
const PPM:=12
const SIDE:=M*PPM
const LEVEL:=128./255.
const FLAT:=Color(LEVEL,0,0)
const HEIGHT:=.068
const WASH:=36000 # cumulative liquid precipitation in mL per square metre
const SIZE:=SIDE*SIDE
enum {BOOT,HOOF,QUAD,COMBINE,TRACTOR,BARROW}
const GAUGE:Array[float]=[.095,.166,.58,1.28,.85,0.]
const WIDTH:Array[float]=[.111,.113,.157,.31,.283,.084]
const LOAD:Array[int]=[7,16,21,42,35,9]
var tiles:Dictionary[Vector2i,Image]={}
var since:Dictionary[Vector2i,int]={}
var frozen:Dictionary[Vector2i,PackedByteArray]={}
const Pasture:=preload("res://sim/pasture.gd")
var foundations:Pasture
const Outer:=preload("res://sim/field_soil.gd")
var outer:Outer
var pressure:=PackedInt32Array()
var rain:=0
var film:=0
var version:=0
var uptake:=0
var presses:=0
var soles:=0
var stride:=0.
var rolling:=0.
var source:=-1
var last:=Vector2.INF

func _init()->void:
    pressure.resize(V.COUNT)

static func square(p:Vector2)->Vector2i:
    return Vector2i((p/M).floor())

func soft(p:Vector2)->bool:
    # The golf club permits tyre marks, never farm management rights.
    if I.Links.on_grass(p):return true
    if not I.owns(p) or V.paved(p) or V.inside(p) or V.shed(p) or V.Reach.indoors(p):return false
    if V.Reach.plot(p) and foundations and not foundations.pens.is_empty() and foundations.solid(p):return false
    if I.ramp(p)>=0 or (absf(p.x+81.)<4. and absf(p.y+264.)<8.3):return false
    if absf(p.y+64.)<2.2 and absf(p.x-6.)<6.:return false
    if absf(p.x+161.)<2.2 and absf(p.y+262.)<6.:return false
    return true

func weather(liquid:int,drying:int)->void:
    # This small reservoir is a dampness proxy outside the detailed plot.
    # It is never booked as water and cannot supply a plant or a pump.
    film=clampi(film+liquid-drying,0,12500)
    if liquid<=0:return
    var prior:=rain
    rain+=liquid
    if floori(prior/2400.)==floori(rain/2400.):return
    for key:Vector2i in tiles.keys():
        if rain-since[key]>=WASH:
            tiles.erase(key)
            since.erase(key)
            frozen.erase(key)
    version+=1

func strength(key:Vector2i)->float:
    if not tiles.has(key):return 0.
    return maxf(0.,1.-float(rain-since[key])/WASH)

func compact(i:int)->int:
    # Successive passes pack a bed. Weather softens the crust far more
    # slowly than it rounds a tread. No map-wide update on a rainy minute.
    return maxi(0,pressure[i]-floori(rain/800.))

# The riding camera can undo only the last few seconds of wheel contacts.
# Remember the pre-contact bytes once per changed 8 m tile. Never copy the
# entire valley (or its crops and weather) into each video frame.
var recording:=false
var previous_tiles:Dictionary={}
var previous_pressure:Dictionary={}
var previous_packing:Dictionary={}

func record_wheels(delta:Array)->void:
    recording=true
    previous_tiles=delta[0]
    previous_pressure=delta[1]
    previous_packing=delta[2]

func reverse_wheels(delta:Array)->void:
    var prior:Dictionary=delta[0]
    for key:Vector2i in prior:
        var entry:Array=prior[key]
        if entry.is_empty():
            tiles.erase(key)
            since.erase(key)
        else:
            var pixels:PackedByteArray=entry[0]
            tiles[key]=Image.create_from_data(SIDE,SIDE,false,Image.FORMAT_L8,pixels)
            since[key]=entry[1]
        frozen.erase(key)
    for i:int in delta[1]:pressure[i]=delta[1][i]
    if outer:
        for i:int in delta[2]:outer.packing[i]=delta[2][i]
    if not prior.is_empty():version+=1
    reset_stride()

func touch(key:Vector2i)->Image:
    var img:Image=tiles.get(key)
    if recording and not previous_tiles.has(key):
        previous_tiles[key]=[img.get_data(),since[key]] if img else []
    if not img:
        img=Image.create(SIDE,SIDE,false,Image.FORMAT_L8)
        img.fill(FLAT)
        tiles[key]=img
        since[key]=rain
    elif rain-since[key]>=2400:
        # Age an old tile once when a new track crosses it. Do not
        # resurrect the faint ruts beside the fresh tyre.
        var a:=strength(key)
        var bytes:=img.get_data()
        for j:int in bytes.size():
            if bytes[j]!=128:bytes[j]=roundi(128.+(bytes[j]-128)*a)
        img.set_data(SIDE,SIDE,false,Image.FORMAT_L8,bytes)
        since[key]=rain
    frozen.erase(key)
    return img

func depth(p:Vector2)->float:
    var key:=square(p)
    if not tiles.has(key):return 0.
    var at:=Vector2i((p*PPM).floor())-key*SIDE
    return (tiles[key].get_pixel(at.x,at.y).r-LEVEL)*2.*HEIGHT*strength(key)

# Both tyres, hooves and boots use the same small contact ellipse. Raised
# shoulders accumulate on the edges. Diagonal lugs alternate along a tyre.
## Shape a footprint or wheel mark. The dot product measures distance along the
## direction of travel, and the cross product measures distance across it. This lets
## the same shape turn with the boot.
func imprint(p:Vector2,forward:Vector2,kind:int,wet:float,force:float,phase:int)->void:
    if not soft(p):return
    var rolling_contact:=kind>=QUAD
    var width:=WIDTH[kind]
    var length:=.194 if kind==BOOT else (.132 if kind==HOOF else .237)
    var power:=(.34+wet*.66)*(.75+force*.25)
    if V.Reach.plot(p):
        var i:=V.cell(p)
        if recording and not previous_pressure.has(i):previous_pressure[i]=pressure[i]
        var load:=ceili(LOAD[kind]*power)
        pressure[i]=floori(rain/800.)+mini(100,compact(i)+load)
    elif outer:
        if recording:
            var i:=outer.at(p)
            if i>=0 and not previous_packing.has(i):previous_packing[i]=outer.packing[i]
        outer.press(p,ceili(LOAD[kind]*power))
    var extent:=(width+length)*1.19
    var a:=Vector2i(((p-Vector2.ONE*extent)*PPM).floor())
    var b:=Vector2i(((p+Vector2.ONE*extent)*PPM).ceil())
    var key:=Vector2i(9999,9999)
    var img:Image
    for z:int in range(a.y,b.y+1):
        for x:int in range(a.x,b.x+1):
            var delta:=(Vector2(x,z)+Vector2.ONE*.5)/PPM-p
            var across:=delta.cross(forward)/width
            var along:=delta.dot(forward)/length
            # Leave a narrow waist between the ball of the boot and its
            # squarer heel. Keep the same pressure budget at every pace.
            if kind==BOOT:
                across*=1.26 if along<-.11 else 1.
            var radius:=across*across+along*along
            if radius>1.78:continue
            var tile:=Vector2i(floori(float(x)/SIDE),floori(float(z)/SIDE))
            if key!=tile:
                key=tile
                img=touch(tile)
            var px:=x-key.x*SIDE
            var py:=z-key.y*SIDE
            var prev:=img.get_pixel(px,py).r-LEVEL
            var stamp:=.0
            if radius<1.:
                var tread:=.88
                if rolling_contact:
                    tread=.68+.29*cos(5.*along+3.8*absf(across)+phase*PI)
                elif kind==BOOT:
                    tread=(.29 if along<-.13 and along>-.38 else 1.)*(.89+.11*cos(12.*along))
                else:tread=.5+.5*smoothstep(.12,.57,sqrt(radius))
                stamp=(.23 if kind<QUAD else .4)*power*tread*(1.-smoothstep(.65,1.,radius))
            else:stamp=-.116*power*sin((radius-1.)*4.02)
            var combined:=prev+stamp*(1.-absf(prev)*1.67)
            img.set_pixel(px,py,Color(clampf(LEVEL+combined,.05,.99),0.,0.))
    presses+=1
    version+=1

func reset_stride()->void:
    source=-1
    soles=0
    last=Vector2.INF
    stride=0.
    rolling=0.

# Tools and foundations remove fine impressions over their actual area.
func disturb(p:Vector2,r:float)->void:
    if not p.is_finite():return
    var low:=square(p-Vector2.ONE*r)
    var high:=square(p+Vector2.ONE*r)
    for z:int in range(low.y,high.y+1):
        for x:int in range(low.x,high.x+1):
            var key:=Vector2i(x,z)
            if not tiles.has(key):continue
            var img:=tiles[key]
            var q:=p*PPM-Vector2(key*SIDE)
            var rad:=r*PPM
            for row:int in range(maxi(0,floori(q.y-rad)),mini(SIDE,ceili(q.y+rad))):
                var dy:=row+.5-q.y
                var dx:=sqrt(maxf(0.,rad*rad-dy*dy))
                var start:=maxi(0,roundi(q.x-dx))
                var width:=mini(SIDE,roundi(q.x+dx))-start
                if width>0:img.fill_rect(Rect2i(start,row,width,1),FLAT)
            frozen.erase(key)
            version+=1
    for x:int in range(floori(p.x-r),ceili(p.x+r)+1):
        for z:int in range(floori(p.y-r),ceili(p.y+r)+1):
            var q:=Vector2(x,z)
            if absf(q.x)<=40. and absf(q.y)<=40. and p.distance_to(q)<=r+.29:pressure[V.cell(q)]=0
    if absf(p.x)<=40. and absf(p.y)<=40.:pressure[V.cell(p)]=0

# Only touched blocks need recompressing at a checkpoint. Keep stride and
# spray out of snapshots. Reloading or scrubbing cannot stamp a long line.
func pack()->Array:
    var records:Dictionary={}
    for key:Vector2i in tiles:
        if not frozen.has(key):frozen[key]=tiles[key].get_data().compress(FileAccess.COMPRESSION_ZSTD)
        records[key]=[since[key],frozen[key]]
    return [rain,film,pressure,records,uptake]

func restore(a:Array)->void:
    reset_stride()
    tiles.clear()
    since.clear()
    frozen.clear()
    version+=1
    if a.is_empty():
        pressure.fill(0)
        rain=0
        film=0
        uptake=0
        return
    rain=a[0]
    film=a[1]
    pressure=a[2]
    uptake=a[4]
    var records:Dictionary=a[3]
    for key:Vector2i in records:
        var entry:Array=records[key]
        since[key]=entry[0]
        var data:PackedByteArray=entry[1]
        frozen[key]=data
        tiles[key]=Image.create_from_data(SIDE,SIDE,false,Image.FORMAT_L8,data.decompress(SIZE,FileAccess.COMPRESSION_ZSTD))

static func valid(value:Variant)->bool:
    if not value is Array:return false
    var a:Array=value
    if a.size()!=5 or not a[0] is int or a[0]<0 or not a[1] is int or a[1]<0 or a[1]>12500:return false
    if not a[2] is PackedInt32Array or len(a[2])!=V.COUNT or not a[3] is Dictionary or not a[4] is int or a[4]<0:return false
    var cells:PackedInt32Array=a[2]
    var rainfall:int=a[0]
    var limit:=floori(rainfall/800.)+100
    for v:int in cells:
        if v<0 or v>limit:return false
    var records:Dictionary=a[3]
    if records.size()>3000:return false
    for token:Variant in records:
        if not token is Vector2i:return false
        var key:Vector2i=token
        if key.x< -22 or key.x>13 or key.y< -64 or key.y>9:
            # Also allow the outermost tyre pixels on a tile boundary.
            var tile:=Rect2(Vector2(key)*M,Vector2.ONE*M)
            if not I.Links.BOUNDS.grow(1.).intersects(tile):return false
        if not records[key] is Array:return false
        var entry:Array=records[key]
        if entry.size()!=2 or not entry[0] is int or entry[0]<0 or entry[0]>a[0] or not entry[1] is PackedByteArray:return false
        var data:PackedByteArray=entry[1]
        if data.size()>SIZE+512 or data.decompress(SIZE,FileAccess.COMPRESSION_ZSTD).size()!=SIZE:return false
    return true

signal spray(point:Vector2,direction:Vector2,wetness:float,impulse:float,width:float)

# Distance sampling is independent of frame rate. The caller supplies the
# actual segment, never a requested velocity. A blocked tyre makes no trench.
func roll(a:Vector2,b:Vector2,kind:int,direction:Vector2,wet:float,impulse:float,land:bool=false)->void:
    var distance:=a.distance_to(b)
    if distance>3. or distance<.00001 or not direction.is_finite():return
    if source!=kind or last.distance_to(a)>.15:
        reset_stride()
        source=kind
    last=b
    var walking:=kind<=HOOF
    var step:=.68 if kind==BOOT else (.49 if kind==HOOF else .228)
    var along:=stride
    var right:=-direction.orthogonal()
    if land:along=0.
    while along<distance:
        var mid:=a.lerp(b,along/distance)
        var sign_side:=1. if soles%2 else -1.
        if walking:
            var foot:=mid+right*sign_side*GAUGE[kind]
            if soft(foot):
                imprint(foot,direction.rotated(sign_side*.066),kind,wet,impulse,soles)
                if wet>.26 or impulse>.51:spray.emit(foot,-direction,wet,impulse*.41,.11)
        else:
            for side:float in [-1.,1.]:
                var centre:=mid+right*side*GAUGE[kind]
                if soft(centre):
                    imprint(centre,direction,kind,wet,impulse,soles)
                    if impulse>.28 or (wet>.58 and soles%3==0):
                        spray.emit(centre,(-direction+right*side*.21).normalized(),wet,impulse,WIDTH[kind])
                if kind==BARROW:break
        along+=step
        soles+=1
    stride=along-distance
