extends RefCounted
## Moor End, in the same metres as the orchard. The two terrain builders
## share this survey. A mower, a rival and the minimap follow the same curve.
const BOUNDS:=Rect2(96,-152,374,216)
# The two loops overlap near the ridge path. Keep a run-out beside
# each fairway, leaving the clubhouse and the bus road out of play.
const LOWER:=Rect2(113,-141,161,172)
const RIDGE:=Rect2(259,-142,202,197)
const HEIGHTS:Array[float]=[23.5,31.5,15.7]
const MASK:=Vector2i(416,256)
const TEE:=Vector2(144,36)
const GATES:Array[Vector2]=[
    TEE,Vector2(202,36),Vector2(249,31),Vector2(272,0),
    Vector2(253,-32),Vector2(215,-48),Vector2(208,-78),Vector2(229,-109),
    Vector2(196,-130),Vector2(149,-130),Vector2(113,-111),Vector2(113,-70),
    Vector2(150,-52),Vector2(160,-24),Vector2(126,0),Vector2(121,26)]
const GREENS:Array[Vector2]=[Vector2(194,18),Vector2(246,-13),Vector2(228,-67),Vector2(194,-108),Vector2(132,-84),Vector2(178,-39),Vector2(403,-121),Vector2(437,23),Vector2(308,-40)]
## Walk from the pavilion, out to the highest green, then back home.
## Keep pin indices stable so the old bunker and jump layouts still fit.
# Leave the valley after the second pin for a climb, a ridge carry
# and a downhill return. No race gates or original pins need to move.
const ORDER:Array[int]=[3,2,6,7,8,1,0,5,4]
const NAMES:Array[String]=["Gully","Hollow","Beck","Pavilion","Home","Fold","Brae","Ridgeline","Harebell"]
const TEES:Array[Vector2]=[Vector2(234,-4),Vector2(241,-54),Vector2(208,-101),Vector2(156,-139),Vector2(168,-49),Vector2(183,9),Vector2(269,-98),Vector2(431,-108),Vector2(414,38)]
const SAND:Array[Vector2]=[Vector2(185,25),Vector2(257,-8),Vector2(222,-60),Vector2(204,-114),Vector2(124,-76),Vector2(169,-33),Vector2(139,19),Vector2(226,-27),
    Vector2(316,-114),Vector2(367,-108),Vector2(393,-128),
    Vector2(428,-61),Vector2(442,-19),Vector2(448,18),
    Vector2(375,17),Vector2(358,-11),Vector2(314,-48)]
# The lip sits at the high end of each turf bank. Keep wide shoulders
# so a hesitant rider can skirt a jump and still make the next flags.
const LIPS:Array[Vector2]=[Vector2(172,36),Vector2(174,-132),Vector2(109,-90)]
const HEAD:Array[Vector2]=[Vector2.RIGHT,Vector2.LEFT,Vector2.DOWN]
const HEIGHT:Array[float]=[2.55,2.9,2.1]
const SUB:=20
var points:=PackedVector2Array()
var metres:=PackedFloat32Array()
var length:=0.

static func on_grass(p:Vector2)->bool:
    return BOUNDS.has_point(p) and (p.x>111. or p.y<0. or p.y>29.)

static func bunker(p:Vector2)->bool:
    if not on_grass(p):return false
    for q:Vector2 in SAND:
        if ((p-q)*Vector2(.68,1.)).length_squared()<21.:return true
    return false

static func grade(p:Vector2,old:float)->float:
    if p.x<=96. or p.x>=524. or p.y<=-181. or p.y>=94.:return old
    var weight:=smoothstep(96.,118.,p.x)*(1.-smoothstep(465.,524.,p.x))
    weight*=smoothstep(-181.,-143.,p.y)*(1.-smoothstep(58.,94.,p.y))
    var h:=16.+.066*p.y+4.35*cos((p.x-167.)*.049)+3.85*sin(p.y*.062+p.x*.027)+1.9*cos(p.y*.113-p.x*.039)
    if p.x>267.:
        var ridge:=13.+.061*(p.y+83.)+13.*smoothstep(290.,426.,p.x)
        ridge+=2.18*sin(p.x*.077+p.y*.049)+1.29*cos(p.y*.102-p.x*.031)
        h=lerpf(h,ridge,smoothstep(267.,317.,p.x))
        # Level the last few metres of each green and the high tees.
        for i:int in range(6,9):
            var falloff:=p.distance_squared_to(GREENS[i])
            if falloff<400.:h=lerpf(HEIGHTS[i-6],h,smoothstep(36.,400.,falloff))
        h=lerpf(24.8,h,smoothstep(8.,225.,p.distance_squared_to(TEES[7])))
        h=lerpf(33.,h,smoothstep(8.,225.,p.distance_squared_to(TEES[8])))
    # The first tee has a level stance. The slope returns gradually
    # beyond the grid so racers can still see over the first crest.
    var tee_distance:=((p-TEE)*Vector2(.9,1.)).length()
    h=lerpf(20.9,h,smoothstep(7.,25.,tee_distance))
    for k:int in LIPS.size():
        var d:=p-LIPS[k]
        if d.length_squared()>290.:continue
        var s:=d.dot(HEAD[k])
        var flank:=absf(d.cross(HEAD[k]))
        var run:=clampf((s+13.)/13.,0.,1.)
        h+=HEIGHT[k]*run*run*(1.-smoothstep(0.,5.,s))*(1.-smoothstep(5.,10.,flank))
    return lerpf(old,h,weight)

## A closed Catmull-Rom spline passes through every flag. Store cumulative
## distance so riders travel at a speed in metres, even on short bends.
func _init()->void:
    var n:=GATES.size()
    for i:int in n:
        for k:int in SUB:
            var p:=GATES[i].cubic_interpolate(GATES[(i+1)%n],GATES[posmod(i-1,n)],GATES[(i+2)%n],float(k)/SUB)
            if not points.is_empty():length+=p.distance_to(points[-1])
            points.append(p)
            metres.append(length)
    length+=points[-1].distance_to(TEE)
    points.append(TEE)
    metres.append(length)

func at(s:float)->Vector2:
    var t:=fposmod(s,length)
    var j:=clampi(metres.bsearch(t),1,metres.size()-1)
    return points[j-1].lerp(points[j],inverse_lerp(metres[j-1],metres[j],t))

func tangent(s:float)->Vector2:
    return (at(s+1.)-at(s-1.)).normalized()

func gate(g:int)->float:
    return metres[posmod(g,GATES.size())*SUB]

## Only project onto the current stretch. A shortcut across the middle
## cannot tick off a flag or put a rider a whole lap ahead.
func project(p:Vector2,passed:int)->float:
    var a:=posmod(passed,GATES.size())*SUB
    var best:=INF
    var along:=metres[a]
    for j:int in range(a,a+SUB):
        var d:=points[j+1]-points[j]
        var t:=clampf((p-points[j]).dot(d)/d.length_squared(),0.,1.)
        var distance:=p.distance_squared_to(points[j]+t*d)
        if distance<best:
            best=distance
            along=lerpf(metres[j],metres[j+1],t)
    return along+floorf(float(passed)/GATES.size())*length

## Painted once per world. Each channel is a separate material mask.
## The shader softens edges and adds mowing stripes, frost and tyre ruts.
# Keep the CPU image for the goggles. A texel is a square metre in plan.
# Sharing it keeps survey boundaries aligned even when a designer moves a pin.
static var surface:Image
func turf()->ImageTexture:
    return ImageTexture.create_from_image(paint_turf())

func paint_turf()->Image:
    if surface:return surface
    var img:=Image.create(MASK.x,MASK.y,false,Image.FORMAT_RGBA8)
    for i:int in points.size():stamp(img,points[i],Vector2.ONE*(9.8+1.4*sin(metres[i]*.103)),0)
    for i:int in TEES.size():
        # Mown landing strips widen towards the pin, with rough between.
        var steps:=32 if i<6 else ceili(TEES[i].distance_to(GREENS[i])*.65)
        for j:int in steps:
            var f:=float(j)/steps
            stamp(img,TEES[i].lerp(GREENS[i],f),Vector2(5.3,5.)*(1.+f*.69),0)
    for p:Vector2 in GREENS:stamp(img,p,Vector2(12.,9.),1)
    for p:Vector2 in SAND:stamp(img,p,Vector2(6.8,4.6),2)
    surface=img
    return surface

static func stamp(img:Image,p:Vector2,r:Vector2,channel:int)->void:
    var c:=p-Vector2(64,-168)
    for z:int in range(floori(c.y-r.y),ceili(c.y+r.y)):
        for x:int in range(floori(c.x-r.x),ceili(c.x+r.x)):
            if ((Vector2(x+.5,z+.5)-c)/r).length_squared()>1.:continue
            var ink:=img.get_pixel(x,z)
            ink[channel]=1.
            img.set_pixel(x,z,ink)
