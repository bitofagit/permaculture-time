extends RefCounted
## Site plan in metres (+Z north). The longhouse, beck and fields have
## addresses, not scene IDs. The 48 m walking tiles use an older local
## grid. Keep their coordinates and diary bit order intact on disk.
const T:=preload("res://sim/trails.gd")
const ORIGIN:=Vector2(-304,-350)
const DROP:=-4.
const MIN:=ORIGIN-Vector2.ONE*T.LIMIT
const MAX:=ORIGIN+Vector2.ONE*T.LIMIT
const HOUSE:=Vector2(-61,28)
const HOUSE_Y:=19.5
const FIELDS:=Vector2(-81,-159)
const FIELD_Y:=-2.
const BRIDGE:=Vector2(6,-64)
const MILL:=Vector2(-3.6,-85)
const PARK:=Vector2(-76,-70)
const TAIL:=Vector2(-161,-262)
const RUIN:=Vector2(60,-88)
const CORNER:=Vector2(-45,28)
const WEST:=Vector2(-184,-278)
const EAST:=Vector2(152,106)
const PLACES:Array[Vector2]=[HOUSE,Vector2(0,28),PARK,BRIDGE,MILL,Vector2(-81,-159),ORIGIN+T.HOME,ORIGIN+Vector2(108,56),ORIGIN+T.CIRCLE,RUIN]
const LABELS:Array[String]=["Longhouse","Courtyard","Tractor","Packhorse bridge","Watermill","Four fields","Nature reserve","Market town","Stone circle","Clough ruin"]

static func bounded(p:Vector2)->bool:
    return p.is_finite() and p.x>=MIN.x and p.x<=MAX.x and p.y>=MIN.y and p.y<=MAX.y

static func plot(p:Vector2)->bool:
    return absf(p.x)<=37.5 and absf(p.y)<=37.5

static func apron(p:Vector2)->float:
    return minf(minf(p.x-WEST.x,EAST.x-p.x),minf(p.y-WEST.y,EAST.y-p.y))

static func indoors(p:Vector2,gap:=0.)->bool:
    return absf(p.x-HOUSE.x)<10.65+gap and absf(p.y-HOUSE.y)<8.15+gap

static func in_field(p:Vector2)->int:
    var d:=p-FIELDS
    if absf(absf(d.x)-40.)>36. or absf(absf(d.y)-43.)>40.:return -1
    return (1 if d.x>0. else 0)+(2 if d.y>0. else 0)

static func track(z:float)->float:
    return lerpf(-81.,-45.,smoothstep(-70.,-27.,z))

static func towpath(z:float)->float:
    return lerpf(-5.,-15.1,smoothstep(-65.,-40.,z))

static func lane_distance(p:Vector2)->float:
    var a:=absf(p.y-28.) if p.x<0. and p.x> -111. else 999.
    if p.y>=-161. and p.y<29.:a=minf(a,absf(p.x-track(p.y)))
    if p.y<=-39. and p.y>=-87.:a=minf(a,absf(p.x-towpath(p.y)))
    if p.x> -86. and p.x<74.:a=minf(a,absf(p.y+64.))
    if p.y< -248. and p.y> -265. and p.x<0.:a=minf(a,absf(p.y+257.))
    return a

static func water(z:float)->float:
    return -.14-1.33*smoothstep(40.,63.,-z)-1.01*smoothstep(64.,92.,-z)-.55*smoothstep(90.,262.,-z)

static func bank_x(z:float)->float:
    return 6.-1.35*smoothstep(-56.,-40.,z)

static func width(z:float)->float:
    return 1.32+2.98*smoothstep(40.,63.,-z)

static func terrain(p:Vector2,edge:float,margin:float)->float:
    var rim:=apron(p)
    if rim<=0.:return T.deck(p-ORIGIN)+DROP
    # A graded drive, with level pads under the longhouse and the four
    # parcels. Away from it the shoulder rolls up again into the moors.
    var x:=p.x
    var z:=p.y
    var d:=p-FIELDS
    var plain:=maxf(absf(d.x)-100.,absf(d.y)-101.)
    var h:=9.+.214*z+minf(absf(x)*.114,12.)+3.*sin(.072*x)*cos(.075*z)
    h+=6.*smoothstep(62.,105.,absf(x))*sin(.08*z+.043*x)
    h=maxf(h,2.+5.*sin(.051*x)*cos(z*.048)+3.*cos(.09*z))
    h=lerpf(FIELD_Y-.085,h,smoothstep(0.,27.,plain))
    h=lerpf(h,edge,1.-smoothstep(0.,16.,margin))
    var pad:=maxf(absf(x-HOUSE.x)-11.,absf(z-HOUSE.y)-8.5)
    h=lerpf(HOUSE_Y-.055,h,smoothstep(0.,8.,pad))
    if z<=-40. and z>=-264.:
        var lateral:=absf(x-bank_x(z))
        var bed:=water(z)-.44
        var flat:=lerpf(bed,FIELD_Y-.085,smoothstep(width(z)-.9,width(z)+.7,lateral))
        if z> -90.:flat=lerpf(bed,maxf(water(z)+.37,FIELD_Y-.085),smoothstep(width(z)-.6,width(z)+.56,lateral))
        h=lerpf(h,flat,(1.-smoothstep(width(z)+.65,width(z)+7.,lateral))*smoothstep(40.,45.,-z))
    if z< -248. and x<10.:
        h=lerpf(h,T.cut_bank(p-ORIGIN,h-DROP)+DROP,1.-smoothstep(6.,10.,x))
    var ruin_pad:=maxf(absf(x-RUIN.x)-5.4,absf(z-RUIN.y)-4.6)
    if ruin_pad<19.:h=lerpf(6.8,h,smoothstep(0.,19.,ruin_pad))
    if rim<18.:h=lerpf(T.deck(p-ORIGIN)+DROP,h,smoothstep(0.,18.,rim))
    if z< -249. and z> -278. and absf(x+161.)<17.:
        # Flatten both bridgeheads. Cut a channel under the clear span.
        var side:=absf(x+161.)
        var approach:=lerpf(-2.1,T.countryside(Vector2(x+304.,72.))+DROP,smoothstep(270.,278.,-z))
        var bed:=lerpf(-4.64,approach,smoothstep(2.,5.,absf(z+262.)))
        h=lerpf(h,bed,(1.-smoothstep(4.,17.,side))*smoothstep(249.,254.,-z))
    return h

static func deck(p:Vector2,h:float)->float:
    if absf(p.x+161.)<=1.9 and absf(p.y+262.)<=6.:return -2.08
    if indoors(p):return HOUSE_Y
    if absf(p.y+64.)<=1.9 and absf(p.x-6.)<=6.:return -.96
    if in_field(p)>=0:return FIELD_Y+.045
    return h
