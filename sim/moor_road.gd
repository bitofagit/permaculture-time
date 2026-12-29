extends RefCounted
## West Riding service 6. The road surface, the wheels and the shelter
## all use these addresses. Positive Z is uphill towards Mossbeck Farm.
const STOPS:Array[Vector2]=[Vector2(-180,-359),Vector2(136,-155)]
const NAMES:Array[String]=["Mossbeck","Moor End"]
const CLUB:=Vector2(154,-159)
const MEET:=Vector2(155,49)
const BUS:=Vector2(-176,-359)
const END:=Vector2(140,-155)
const OFFSET:=Vector2(-288,-464)
var line:=Curve2D.new()
var length:=0.

## Blend out the natural cliff behind the last green to make a level
## forecourt, then ease the gradient down to the valley floor.
static func hill_x(z:float)->float:
    return 66.+74.*smoothstep(-292.,-165.,z)+6.*sin((z+292.)*.099)*smoothstep(-292.,-251.,z)*(1.-smoothstep(-218.,-165.,z))

static func grade(p:Vector2,h:float)->float:
    if p.y> -137. or p.x< -5. or p.x>193. or p.y< -348.:return h
    var yard:=maxf(absf(p.x-148.)-21.,absf(p.y+158.)-10.)
    var band:=absf(p.x-hill_x(p.y))
    if p.y< -292.:
        var bend:=p-Vector2(38,-292)
        band=absf(bend.length()-28.) if p.x>38. else absf(p.y+320.)
    var grade_y:=-1.92+11.92*smoothstep(-301.,-169.,p.y)
    var influence:=(1.-smoothstep(4.,23.,band))*smoothstep(-5.,27.,p.x)*(1.-smoothstep(-160.,-140.,p.y))
    h=lerpf(h,grade_y,influence)
    return lerpf(h,10.,1.-smoothstep(0.,11.,yard))

static func verge(p:Vector2)->bool:
    if p.y> -138. or p.y< -343.:return false
    if p.y>=-292.:return absf(p.x-hill_x(p.y))<9. or (absf(p.x-148.)<28. and absf(p.y+158.)<16.)
    if p.x>38.:return absf(p.distance_to(Vector2(38,-292))-28.)<10.
    return p.x> -180. and p.y< -311.

func _init()->void:
    line.bake_interval=.5
    line.add_point(BUS)
    for j:int in 25:
        var a:=PI-j*PI/48.
        line.add_point(Vector2(-164,-345)+Vector2.from_angle(a)*12.)
    # Cross through the eleven-metre opening at the field headland.
    for x:int in range(-162,39,2):
        line.add_point(Vector2(x,-333.+13.*smoothstep(-140.,-97.,x)))
    for j:int in range(1,41):
        var a:=-PI*.5+j*PI/80.
        line.add_point(Vector2(38,-292)+Vector2.from_angle(a)*28.)
    for z:int in range(-291,-154):line.add_point(Vector2(hill_x(z),z))
    length=line.get_baked_length()

func at(s:float)->Vector2:
    return line.sample_baked(clampf(s,0.,length))

func direction(s:float)->Vector2:
    return at(s-1.6).direction_to(at(s+1.6))

# Where the footpath crosses a fairway the sprinkler still waters the
# full width. Keep the footpath clear of the clover models either way.
static func path_x(z:float)->float:
    var t:=(z+149.)/184.
    return 159.+16.*sin(t*PI)+10.*sin(t*TAU)

## One metre per texel. Painted once at startup, never per frame.
## R = carriageway, G = path to the club, B = bus lay-by and forecourt.
func paint()->ImageTexture:
    var mask:=Image.create(512,512,false,Image.FORMAT_RGBA8)
    for j:int in ceili(length*2.):
        disc(mask,at(j*.5),3.65,0)
    for q:Vector2 in [BUS,END]:disc(mask,q,5.,0)
    for x:int in range(139,169):disc(mask,Vector2(x,-151),3.48,2)
    for x:int in range(146,167):disc(mask,Vector2(x,-154),2.1,2)
    for j:int in 165:
        var t:=j/164.
        var z:=-149.+184.*t
        disc(mask,Vector2(path_x(z),z),1.18,1)
    return ImageTexture.create_from_image(mask)

static func disc(img:Image,q:Vector2,r:float,k:int)->void:
    var p:=q-OFFSET
    for y:int in range(floori(p.y-r),ceili(p.y+r)):
        for x:int in range(floori(p.x-r),ceili(p.x+r)):
            var a:=clampf(r+.48-p.distance_to(Vector2(x+.5,y+.5)),0.,1.)
            var c:=img.get_pixel(x,y)
            var old:float=c[k]
            c[k]=maxf(old,a)
            img.set_pixel(x,y,c)
