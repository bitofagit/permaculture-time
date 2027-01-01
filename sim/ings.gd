extends RefCounted
## Parish coordinates, in metres. The new bottom is two linked places,
## with the civic streets on the east bank and the farm to their west.
const Streets:=preload("res://sim/streets.gd")
const Road:=preload("res://sim/moor_road.gd")
const Links:=preload("res://sim/links.gd")
enum {HORSE,QUAD,COMBINE,TRACTOR}
const NAMES:Array[String]=["Sorrel","Quad bike","Combine","Tractor"]
# These are the recovery points. The quad’s point also marks the start of
# Miller’s Run, so moving its parking space must never move this line.
const START:Array[Vector2]=[Vector2(-41,-310),Vector2(-28,-310),Vector2(-122,-341),Vector2(-137,-341)]
const CENTRE:=Vector2(-90,-410)
const ORIGIN:=Vector2(-138,-470)
const COLS:=24
const ROWS:=30
const COUNT:=COLS*ROWS
const ORCHARD:=Vector2(-218,-415)
const CHAPEL:=Vector2(-207,-390)
const PANS:Array[int]=[18,22,26]
const FOLK:Array[String]=["Edie","Sam & Kit","Len & Jean"]
const GROUP_NAME:="Unknowable Growable"
const GROUP:=Vector2(-215,-357)
const BREW:=Vector2(-199,-358)
const LIBRARY:=Vector2(-207,-359)
const BAKERY:=Vector2(-258,-355)
const PATCHES:Array[Vector2]=[Vector2(-209,-356),Vector2(-236,-347),Vector2(-253,-379),Vector2(-187,-392),Vector2(-241,-414),Vector2(-207,-419),Vector2(-185,-347),Vector2(-259,-421)]
const PLACES:Array[String]=["Library steps","Station railings","Mill courtyard","School gate","Canal bench","Orchard green","Post office","Weavers’ row"]
const REQUESTS:Array[String]=[
    "Jo • Readers asked for herbs they can pick on the way home. Shall we put chives by the steps?",
    "Mo • Commuters can water a trough while they wait. We’ve agreed on strawberries.",
    "Nell • The mill throws shade all afternoon. We’ve a deep tub ready for mint.",
    "Pip • The school wants to watch peas find their way up a trellis. Give me a hand?",
    "Kit • This bench gets the afternoon sun. Shall we try thyme in the gravel bed?",
    "Sal • The old apple has bare feet. Would you help tuck some wild garlic underneath?",
    "Mabel • We’ve saved a bright spot for runner beans. I’ve brought the poles.",
    "Idris • The neighbours fancy a barrel of cut-and-come-again salad leaves."
]
# Ramp centre at the foot, travel direction, run, rise and half width.
# Keep approach, physics, visible planks and landing marks in one survey.
const FEET:Array[Vector2]=[Vector2(-28,-330),Vector2(-96,-281),Vector2(-237,-385),Vector2(208,-454)]
const DIR:Array[Vector2]=[Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]
const LENGTH:Array[float]=[9.,10.,7.,10.]
const RISE:Array[float]=[1.92,2.45,1.44,2.18]
const WIDTH:Array[float]=[3.25,3.45,2.7,3.1]
const RUNS:Array[String]=["Bale leap","Beck flight","Mill steps","Nine arches"]
const VIADUCT:=Vector2(223,-454)
const LOOP:Array[Vector2]=[Vector2(-28,-356),Vector2(-28,-461),Vector2(-68,-489),Vector2(-151,-480),Vector2(-154,-399),Vector2(-106,-329),Vector2(-96,-289),Vector2(-96,-252),Vector2(-81,-276),Vector2(-42,-300)]
var parks:=PackedVector2Array(START)
var headings:=PackedFloat32Array([0.,0.,0.,0.])
var swaths:=PackedByteArray()
# A tilled parcel is drillable like stubble, but has no stalks. The
# combine's cut count is independent: burying standing wheat earns no pay.
var tilled:=PackedByteArray()
var helper_home:=Vector2.INF
var covered_on:=PackedInt32Array()
var cut:=0
var sown:=0
var jumps:=0
var best:=0
var cup_best:=0 # hundredths of a second, zero until the first finish
var cup_wins:=0
# Left, centre and right tables plus the player's hand. No money
# changes hands. Every state is a permutation of the same four items.
var lids:=PackedInt32Array([26,18,22,0])
var dogs:=true
var wins:=0
var joined:=false
var plots:=0
var consent:=0
var changes:=0
var season:=0
var humus:=18

func _init()->void:
    swaths.resize(COUNT)
    tilled.resize(COUNT)
    covered_on.resize(COUNT)

## Only a new farm chooses a parking space. Continue and time travel
## restore both the position and the direction saved with the vehicle.
func park_for_start(in_orchard:bool)->void:
    # Sorrel stands along the yard fence, clear of the through lane.
    # The hay jump, recovery points and saved parking are independent.
    parks[HORSE]=Vector2(7.33,25.48)
    headings[HORSE]=1.74
    if in_orchard:
        parks[QUAD]=Vector2(11.46,19.34)
        headings[QUAD]=.27
    else:
        # Park beyond Mabel on the edge of the lane, facing past the house.
        parks[QUAD]=Vector2(-4.75,26.35)
        headings[QUAD]=1.62

static func town(p:Vector2)->bool:
    return (p.x< -169. and p.x> -277. and p.y< -283. and p.y> -454.) or Rect2(-250,-475,40,34).has_point(p)

# The deed follows the field walls and the neck of land at the bridge.
# Project the map focus onto the nearest rectangle of the holding.
const DEED:Array[Rect2]=[Rect2(-132,-62,234,131),Rect2(-166,-255,170,195),Rect2(-106,-295,47,42),Rect2(-161,-501,153,211)]
static func owns(p:Vector2)->bool:
    for box:Rect2 in DEED:
        if box.has_point(p):return true
    return false

static func within(p:Vector2)->Vector2:
    var result:=Vector2.ZERO
    var score:=INF
    for box:Rect2 in DEED:
        var q:=p.clamp(box.position,box.end-Vector2.ONE*.01)
        var d:=p.distance_squared_to(q)
        if d<score:
            score=d
            result=q
    return result

# Below the market the old river terrace opens onto a broad floodplain.
# Bound the blend before reaching Low Beck on the east and keep the
# village approach on the exact old bridgehead.
const Canal:=preload("res://sim/canal.gd")
static func terrace(p:Vector2,h:float)->float:
    return Canal.grade(p,lower_valley(p,h))

static func lower_valley(p:Vector2,h:float)->float:
    if p.y> -267.:return Road.grade(p,Links.grade(p,h) if p.x>96. else h)
    if p.distance_squared_to(Vector2(-324,-330))<196.:
        # One level pad. The physical floor, the doorway and the same
        # continuous terrain all meet the path without a jump.
        return lerpf(-.035,h,smoothstep(7.,14.,p.distance_to(Vector2(-324,-330))))
    if p.y< -610. or p.x< -286. or p.x>403.:return h
    var across:=smoothstep(-286.,-267.,p.x)*(1.-smoothstep(291.,403.,p.x))
    var north:=lerpf(-302.,-267.,smoothstep(-192.,-140.,p.x))
    var weight:=across*smoothstep(0.,36.,north-p.y)*smoothstep(-610.,-510.,p.y)
    var undulation:=smoothstep(-12.,120.,p.x)*(.87*sin(p.x*.055)+1.44*cos(p.y*.049))
    var plain:=-1.92+undulation+smoothstep(-22.,163.,p.x)*4.8
    # Municipal square is on a slightly higher terrace than the fields.
    plain+=smoothstep(163.,191.,-p.x)*1.32
    return Road.grade(p,lerpf(h,plain,weight))

static func clear_land(p:Vector2)->bool:
    if Canal.reserved(p):return true
    if p.x< -300. and p.x> -346. and p.y> -361. and p.y< -319.:
        if absf(p.y+323.)<2.4 or p.distance_squared_to(Vector2(-324,-330))<81. or p.distance_squared_to(Vector2(-335,-350))<121.:return true
        if absf(p.x+335.)<2.1:return true
    if Links.on_grass(p) or Road.verge(p):return true
    return (p.x> -272. and p.x< -8. and p.y< -296. and p.y> -506.) or (p.x> -32. and p.x<323. and p.y< -348. and p.y> -481.)

static func cell(p:Vector2)->int:
    var a:=Vector2i(((p-ORIGIN)*.25).floor())
    if a.x<0 or a.y<0 or a.x>=COLS or a.y>=ROWS:return -1
    return a.x+a.y*COLS

static func centre(i:int)->Vector2:
    return ORIGIN+Vector2(2.+4.*(i%COLS),2.+4.*floorf(float(i)/COLS))

func till(i:int)->bool:
    if i<0 or i>=COUNT or tilled[i]:return false
    if swaths[i]==2:sown-=1
    swaths[i]=1
    tilled[i]=1
    covered_on[i]=0
    changes+=1
    return true

func work(kind:int,p:Vector2,dir:Vector2,day:int)->int:
    var before:=cut
    var offset:=2.9 if kind==COMBINE else -1.9
    # Sample the swept bar. A cell can only be paid once per growing year.
    for j:int in range(-3,4):
        var i:=cell(p+dir*offset+dir.orthogonal()*j)
        if i<0:continue
        if kind==COMBINE and swaths[i]==0:
            swaths[i]=1
            cut+=1
            changes+=1
        elif kind==TRACTOR and swaths[i]==1:
            swaths[i]=2
            tilled[i]=0
            covered_on[i]=day
            sown+=1
            changes+=1
    var rate:=1+floori(humus/45.)
    return (floori(cut/20.)-floori(before/20.))*rate

func quality(day:int)->int:
    var settled:=0.
    if sown:
        for i:int in COUNT:
            if swaths[i]==2:settled+=clampf((day-covered_on[i])/42.,0.,1.)
    return mini(96,humus+roundi(34.*settled/COUNT))

func next_crop(day:int)->void:
    var year:=floori(day/365.)
    if year<=season:return
    # The co-op drills next year's wheat. Living roots improve the next
    # crop, while repeatedly taking straw off the ground has a cost.
    humus=clampi(quality(season*365+365)-roundi(6.*swaths.count(1)/COUNT),9,96)
    season=year
    cut=0
    sown=0
    swaths.fill(0)
    tilled.fill(0)
    covered_on.fill(0)
    changes+=1

func count_plots()->int:
    var total:=0
    for i:int in PATCHES.size():total+=(plots>>i)&1
    return total

static func table_near(p:Vector2)->int:
    var q:=p-CHAPEL
    if absf(q.y+1.4)>2.7:return -1
    var i:=roundi(q.x/4.)+1
    return i if i>=0 and i<3 and absf(q.x-(i-1)*4.)<1.91 else -1

func all_fit()->bool:
    return lids[0]==18 and lids[1]==22 and lids[2]==26

func exchange(i:int)->String:
    if i<0 or i>=3:return ""
    if all_fit():return "Every pan has a lid. Edie’s off to put the soup on."
    if lids[i]==PANS[i]:return "That one sits snugly. Try the next table."
    if lids[3]!=0 and lids[3]!=PANS[i]:
        return "Too small. Try a narrower pan." if lids[3]<PANS[i] else "It rattles on the rim. Try a wider pan."
    var take:=lids[i]
    lids[i]=lids[3]
    lids[3]=take
    if all_fit():return "Three snug fits! Nobody has to buy a thing. See you at the next swap."
    if lids[i]==0:return "You’ve picked up the %d cm lid. Who has a pan that size?"%take
    if take==0:return "A perfect fit. Pick up another spare."
    return "That fits! You’ve got the spare %d cm lid now."%take

func pack()->Array:
    # Keep the earlier record layout until a rider actually finishes.
    var data:Array=[parks,headings,swaths,covered_on,jumps,best,joined,plots,consent,season,humus,dogs,wins,lids]
    var cultivated:=tilled.has(1) or cut!=COUNT-swaths.count(0)
    if cup_best>0 or cultivated:data.append_array([cup_best,cup_wins])
    if cultivated:data.append_array([tilled,cut])
    return data

func unpack(a:Array)->void:
    parks=a[0]
    headings=a[1]
    swaths=a[2]
    covered_on=a[3]
    jumps=a[4]
    best=a[5]
    joined=a[6]
    plots=a[7]
    consent=a[8]
    season=a[9]
    humus=a[10]
    dogs=true if a.size()==11 else a[11]
    wins=0 if a.size()==11 else a[12]
    lids=PackedInt32Array([26,18,22,0]) if a.size()<14 else a[13]
    cup_best=0 if a.size()<16 else a[14]
    cup_wins=0 if a.size()<16 else a[15]
    tilled.fill(0)
    if a.size()==18:tilled=a[16]
    cut=a[17] if a.size()==18 else swaths.count(1)+swaths.count(2)
    sown=swaths.count(2)

static func valid(data:Variant,low:Vector2,high:Vector2)->bool:
    if not data is Array:return false
    var a:Array=data
    if a.size() not in [11,13,14,16,18]:return false
    if a.size()>=16:
        for j:int in [14,15]:
            if not a[j] is int or a[j]<0:return false
    if a.size()>=14:
        if not a[13] is PackedInt32Array:return false
        var spare:PackedInt32Array=a[13]
        if spare.size()!=4 or not (0 in spare and 18 in spare and 22 in spare and 26 in spare):return false
    if a.size()>=13 and (not a[11] is bool or not a[12] is int or a[12]<0):return false
    if not a[0] is PackedVector2Array or not a[1] is PackedFloat32Array:return false
    if not a[2] is PackedByteArray or not a[3] is PackedInt32Array:return false
    var p:PackedVector2Array=a[0]
    var y:PackedFloat32Array=a[1]
    var slots:PackedByteArray=a[2]
    var dates:PackedInt32Array=a[3]
    if p.size()!=4 or y.size()!=4 or slots.size()!=COUNT or dates.size()!=COUNT:return false
    for i:int in 4:
        if not p[i].is_finite() or p[i]!=p[i].clamp(low,high) or not is_finite(y[i]):return false
    for i:int in COUNT:
        if slots[i]>2 or dates[i]<0:return false
    if a.size()==18:
        if not a[16] is PackedByteArray or len(a[16])!=COUNT or not a[17] is int:return false
        var worked:PackedByteArray=a[16]
        if a[17]<slots.count(1)-worked.count(1) or a[17]>COUNT-slots.count(0):return false
        for i:int in COUNT:
            if worked[i]>1 or (worked[i] and slots[i]!=1):return false
    if not a[6] is bool:return false
    for i:int in [4,5,7,8,9,10]:
        if not a[i] is int or a[i]<0:return false
    return a[4]<16 and a[7]<256 and a[8]<256 and a[10]<=96

static func ramp(p:Vector2)->int:
    for i:int in FEET.size():
        var q:=p-FEET[i]
        var s:=q.dot(DIR[i])
        if s>=0. and s<=LENGTH[i] and absf(q.cross(DIR[i]))<=WIDTH[i]:return i
    return -1

static func lift(p:Vector2)->float:
    var i:=ramp(p)
    if i<0:return 0.
    return RISE[i]*(p-FEET[i]).dot(DIR[i])/LENGTH[i]
