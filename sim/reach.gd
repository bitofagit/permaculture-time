extends RefCounted
## Site plan in metres (+Z north). The longhouse, beck and fields have
## addresses, not scene IDs. The 48 m walking tiles use an older local
## grid. Keep their coordinates and diary bit order intact on disk.
const Vale:=preload("res://sim/ings.gd")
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
const BYRE:=Vector2(-111,8)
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
    if p.y>=-255. and p.y<29.:a=minf(a,absf(p.x-track(p.y)))
    if p.x>=-163. and p.x<=-3.:a=minf(a,absf(p.y+159.))
    if p.x>39. and p.x<128.:a=minf(a,absf(p.y-east_lane(p.x)))
    if p.y> -86. and p.y< -63.:a=minf(a,absf(p.x-60.))
    if p.x< -100. and p.x> -112. and p.y>9. and p.y<29.:a=minf(a,absf(p.x+106.))
    if p.x< -73. and p.x> -111.:a=minf(a,absf(p.y-28.-3.*sin((p.x+73.)*.12)))
    if p.y<=-39. and p.y>=-87.:a=minf(a,absf(p.x-towpath(p.y)))
    if p.x> -86. and p.x<74.:a=minf(a,absf(p.y+64.))
    if p.x>=-164. and p.x< -80.:a=minf(a,absf(p.y+254.))
    if p.y< -253. and p.y>=-275.:a=minf(a,absf(p.x+161.))
    return a

static func east_lane(x:float)->float:
    return 28.62+.95*sin((x-9.)*.19)+10.*smoothstep(41.,98.,x)

# Long glacial undulations, gentler towards the beck. The grade is shared
# by soil, tractor, walking feet and restored vegetation. Keep the old
# parcel coordinates for saved contracts, and ease off under the silos.
static func rolls(x:float,z:float)->float:
    var fold:=.87*sin(x*.058+z*.018)+.46*cos(z*.071+.028*x)+.18*sin(z*.16-.02*x)
    var west:=smoothstep(4.,134.,-x)
    return (1.4*west+fold)*smoothstep(16.,48.,-x)*smoothstep(66.,97.,-z)*(1.-smoothstep(224.,244.,-z))

static func water(z:float)->float:
    return -.14-1.33*smoothstep(40.,63.,-z)-1.01*smoothstep(64.,92.,-z)-.55*smoothstep(90.,262.,-z)

static func bank_x(z:float)->float:
    var slack:=smoothstep(96.,139.,-z)*(1.-smoothstep(228.,261.,-z))
    return 6.-1.35*smoothstep(-56.,-40.,z)+(3.9+3.2*sin(.087*z)+.85*cos(.183*z))*slack

static func width(z:float)->float:
    return 1.32+2.98*smoothstep(40.,63.,-z)+.69*sin(.106*z)*smoothstep(92.,111.,-z)

static func terrain(p:Vector2,edge:float,margin:float)->float:
    var rim:=apron(p)
    if rim<=0.:return T.deck(p-ORIGIN)+DROP
    # A graded drive, with level pads under the longhouse and the four
    # parcels. Away from it the shoulder rolls up again into the moors.
    var x:=p.x
    var z:=p.y
    var d:=p-FIELDS
    var plain:=maxf(absf(d.x)-82.,absf(d.y)-90.)
    # Round the shoulders of the old enclosure. The road falls steadily
    # down to the headland instead of tipping off a rectangular shelf.
    var bank:=Vector2(maxf(absf(d.x)-72.,0.),maxf(absf(d.y)-81.,0.)).length()-13.
    var h:=9.+.214*z+minf(absf(x)*.114,12.)+3.*sin(.072*x)*cos(.075*z)
    h+=6.*smoothstep(62.,105.,absf(x))*sin(.08*z+.043*x)
    h=maxf(h,2.+5.*sin(.051*x)*cos(z*.048)+3.*cos(.09*z))
    var apron_mix:=smoothstep(0.,39.,maxf(bank,plain-2.)+1.5*sin(x*.056+z*.092))
    h=lerpf(FIELD_Y+rolls(x,z),h,apron_mix)
    h=lerpf(h,edge,1.-smoothstep(0.,16.,margin))
    if z> -68. and z<30.:
        var lane:=absf(x-track(z))
        var drive:=lerpf(-1.9,19.45,smoothstep(-67.,32.,z))
        # Ease into the fixed orchard edge without touching its catchment.
        var shoulder:=(1.-smoothstep(2.6,12.,lane))*smoothstep(0.,4.6,margin)
        h=lerpf(h,drive,shoulder*smoothstep(-68.,-62.,z)*(1.-smoothstep(24.,30.,z)))
    if x< -71. and z> -26.:
        var close:=maxf(absf(x-BYRE.x)-5.7,absf(z-BYRE.y)-5.)
        h=lerpf(17.65,h,smoothstep(0.,24.,close))
    if x< -70. and x> -136. and z> -10. and z<60.:
        var side:=maxf(absf(x+91.)-18.,absf(z-24.)-9.)
        var height:=lerpf(17.65,HOUSE_Y-.055,smoothstep(-106.,-72.,x))
        h=lerpf(h,height,(1.-smoothstep(0.,20.,side))*smoothstep(-136.,-117.,x))
    var pad:=maxf(absf(x-HOUSE.x)-11.,absf(z-HOUSE.y)-8.5)
    h=lerpf(HOUSE_Y-.055,h,smoothstep(0.,8.,pad))
    if z<=-40. and z>=-264.:
        var lateral:=absf(x-bank_x(z))
        var bed:=water(z)-T.Bed.main(z)
        var flat:=lerpf(bed,FIELD_Y-.085,smoothstep(width(z)*.47,width(z)+.37,lateral))
        if z> -90.:flat=lerpf(bed,maxf(water(z)+.37,FIELD_Y-.085),smoothstep(width(z)*.53,width(z)+.38,lateral))
        h=lerpf(h,flat,(1.-smoothstep(width(z)+.65,width(z)+7.,lateral))*smoothstep(40.,45.,-z))
    if z< -248. and x<10.:
        h=lerpf(h,T.cut_bank(p-ORIGIN,h-DROP)+DROP,1.-smoothstep(6.,10.,x))
    var ruin_pad:=maxf(absf(x-RUIN.x)-5.4,absf(z-RUIN.y)-4.6)
    if ruin_pad<19.:h=lerpf(6.8,h,smoothstep(0.,19.,ruin_pad))
    # Blend along a wide irregular collar on the high side. Near the
    # Ings, slope towards the water instead of lifting the farm buildings.
    if x>96.:h=Vale.Links.grade(p,h)
    h=Vale.Road.grade(p,h)
    var feather:=lerpf(18.,53.+8.*sin(z*.06+x*.07),smoothstep(2.,48.,plain))
    if rim<feather:h=lerpf(T.deck(p-ORIGIN)+DROP,h,smoothstep(0.,feather,rim))
    if z< -249. and z> -278. and absf(x+161.)<17.:
        # Flatten both bridgeheads. Cut a channel under the clear span.
        var side:=absf(x+161.)
        var approach:=lerpf(-2.1,T.countryside(Vector2(x+304.,72.))+DROP,smoothstep(270.,278.,-z))
        var bed:=lerpf(-4.64,approach,smoothstep(2.,5.,absf(z+262.)))
        h=lerpf(h,bed,(1.-smoothstep(4.,17.,side))*smoothstep(249.,254.,-z))
    if x> -110. and x< -70. and z< -243. and z>=-278.:
        var dist:=absf(z-T.arm_z(x+304.)+350.)
        var bank_y:=lerpf(T.arm_y(x+304.)+DROP-T.Bed.branch(x),-2.,smoothstep(1.,3.34,dist))
        var mix_y:=smoothstep(-110.,-103.,x)*(1.-smoothstep(-77.,-70.,x))
        h=lerpf(h,bank_y,mix_y*smoothstep(-278.,-272.,z)*(1.-smoothstep(-248.,-243.,z)))
    return h

# Match the extents of the three meshes in estate_walk.gd. A deck
# belongs to the road, even when there is a deep pool beneath it.
static func waterline(p:Vector2)->float:
    if p.x> -10. and p.x<23. and p.y<=-40. and p.y>=-263.:
        if absf(p.y+64.)<=1.9 and absf(p.x-6.)<=6.:return -INF
        if absf(p.x-bank_x(p.y))<width(p.y):return water(p.y)
    if p.y> -274. and p.y< -251. and p.x>=-296. and p.x<=8.:
        if absf(p.x+161.)<=1.9 or absf(p.x+81.)<3.72:return -INF
        if absf(p.y-ORIGIN.y-T.arm_z(p.x+304.))<2.6:return T.arm_y(p.x+304.)+DROP
    if p.x< -278. and p.x> -304.:
        var q:=p-ORIGIN
        if absf(q.y)>1.35 and absf(q.x-T.channel(q.y))<2.45:return T.water_y(q.y)+DROP
    return -INF

static func deck(p:Vector2,h:float)->float:
    if Vale.Canal.on_bank(p):return Vale.Canal.PATH
    if absf(p.x+161.)<=1.9 and absf(p.y+262.)<=6.:return -2.08
    if absf(p.x+81.)<3.72 and absf(p.y+264.)<8.:return -1.86
    if indoors(p):return HOUSE_Y
    if absf(p.y+64.)<=1.9 and absf(p.x-6.)<=6.:return -.96
    return h

static func crossings()->Array[Vector2]:
    # Same order as the survey marks on the three watercourses.
    var list:Array[Vector2]=[]
    for z:float in T.Bed.BECK:list.append(Vector2(bank_x(z),z))
    for x:float in T.Bed.ARM:list.append(Vector2(x,T.arm_z(x+304.)-350.))
    for z:float in T.Bed.LOW:list.append(Vector2(T.channel(z)-304.,z-350.))
    return list
