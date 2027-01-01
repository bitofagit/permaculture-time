extends RefCounted
## Four-metre soil parcels outside the kitchen garden. The origin is an
## integer multiple of the wheat drill's spacing from Ings.ORIGIN. In
## particular, two adjacent combine passes cannot share a soil address.
const R:=preload("res://sim/reach.gd")
const I:=preload("res://sim/ings.gd")
const B:=preload("res://sim/beck.gd")
const ORIGIN:=Vector2(-166,-502)
const WIDTH:=67
const HEIGHT:=143
const SIZE:=WIDTH*HEIGHT
const BIG:=Vector2(-120,-116)
const WHEAT:=Vector2(-92,-408)
const MEADOW:=4
const GRAIN:=5
const LANE:=6
const LIMITS:=[100,100,100,4,100,100,100,35,90,30]
var food:=PackedByteArray()
var stock:=PackedByteArray()
var pores:=PackedByteArray()
var damp_days:=PackedByteArray()
var moisture:=PackedByteArray()
var packing:=PackedByteArray()
var roots:=PackedByteArray()
var dressing:=PackedByteArray()
var clover:=PackedByteArray()
# Stable litter survives the end of a trial or the autumn wheat reset.
var reserve:=PackedByteArray()
var rain_at_dawn:=0
var revision:=0
# Derived topology and scratch buffers never go in a save.
var land:=PackedInt32Array()
var base:=PackedByteArray()
var terrain:=PackedByteArray()
var wheat:=PackedInt32Array()
var across:=PackedInt32Array()
var along:=PackedInt32Array()
var capacity:=PackedInt32Array()
var migrants:=PackedInt32Array()
var seep:=PackedInt32Array()

## Find the address of an outer field parcel. Use this grid outside the garden.
## Valley.cell() would clamp a distant point to the garden fence.
static func index(p:Vector2)->int:
    var q:=Vector2i(((p-ORIGIN)*.25).floor())
    if q.x<0 or q.y<0 or q.x>=WIDTH or q.y>=HEIGHT:return -1
    return q.x+q.y*WIDTH

static func centre(i:int)->Vector2:
    return ORIGIN+Vector2(2.+4.*(i%WIDTH),2.+4.*floorf(float(i)/WIDTH))

static func open(p:Vector2)->bool:
    if not p.is_finite() or R.plot(p) or not I.owns(p) or R.indoors(p,.2) or I.ramp(p)>=0:return false
    if (p-R.BYRE).abs().x<4.2 and absf(p.y-R.BYRE.y)<3.2:return false
    if p.y< -40. and p.y> -262. and absf(p.x-R.bank_x(p.y))<R.width(p.y)+.22:return false
    if absf(p.y+64.)<1.95 and absf(p.x-6.)<6.:return false
    if p.y< -240. and p.y> -300.:
        if absf(p.y-R.T.arm_z(p.x-R.ORIGIN.x)+350.)<2.95:return false
        if absf(p.x+81.)<3.8 and absf(p.y+264.)<8.:return false
    return true

func at(p:Vector2)->int:
    if not open(p):return -1
    var i:=index(p)
    return i if i>=0 and base[i]!=0 else -1

func title(i:int)->String:
    if terrain[i]<4:return B.FIELDS[terrain[i]]
    if terrain[i]==GRAIN:return "Lower Ings · wheat"
    return "Cart track" if terrain[i]==LANE else "Home pasture"

func setup()->void:
    for b:PackedByteArray in [base,terrain]:b.resize(SIZE)
    for b:PackedInt32Array in [wheat,capacity,migrants,seep]:b.resize(SIZE)
    for i:int in SIZE:
        var p:=centre(i)
        # Partial squares at a deed boundary or stream use the first dry
        # point inside the parcel. Hit tests still check the precise tip.
        if not open(p):
            var found:=false
            for d:Vector2 in [Vector2(-1.97,-1.97),Vector2(1.97,-1.97),Vector2(1.97,1.97),Vector2(-1.97,1.97),Vector2(0,-1.97),Vector2(0,1.97),Vector2(1.97,0),Vector2(-1.97,0)]:
                if open(p+d):
                    p+=d
                    found=true
                    break
            if not found:continue
        var parcel:=R.in_field(p)
        wheat[i]=I.cell(p)
        var k:=parcel if parcel>=0 else (GRAIN if wheat[i]>=0 else MEADOW)
        if k==MEADOW and R.lane_distance(p)<1.85:k=LANE
        terrain[i]=k
        var variation:=roundi(3.*sin(.107*p.x+.041*p.y)+2.*cos(.16*p.y))
        var start:int=[23,30,12,27,53,14,21][k]
        base[i]=start+variation
        land.append(i)
    for i:int in land:
        if i%WIDTH<WIDTH-1 and base[i+1] and open(centre(i)+Vector2(2,0)):across.append(i)
        if i<SIZE-WIDTH and base[i+WIDTH] and open(centre(i)+Vector2(0,2)):along.append(i)

func initialise(book:B,ings:I,day:int,rain:int)->void:
    revision+=1
    rain_at_dawn=rain
    for b:PackedByteArray in channels():
        b.resize(SIZE)
        b.fill(0)
    # Old farms keep credit for work already done. Only use this estimate
    # on migration. Subsequent years carry the actual history over harvest.
    for i:int in land:
        var k:=terrain[i]
        var growth:=0
        var gain:=0
        if k<4 and book.active:growth=roundi(60.*book.progress(k,day))
        elif k==GRAIN:
            var j:=wheat[i]
            gain=maxi(0,ings.humus-18)>>1
            if ings.swaths[j]==2:growth=clampi(day-ings.covered_on[j],0,60)
        var pack_level:int=[23,14,34,18,4,28,75][k]
        packing[i]=maxi(0,pack_level-(growth>>1)-(gain>>1))
        food[i]=mini(100,base[i]+gain+(growth*3>>2))
        stock[i]=maxi(2,food[i]-(packing[i]>>2))
        pores[i]=maxi(2,stock[i]-(packing[i]>>3))
        roots[i]=growth
        moisture[i]=39+(base[i]>>2)

func channels()->Array[PackedByteArray]:
    return [food,stock,pores,damp_days,moisture,packing,roots,dressing,clover,reserve]

func pack()->Array:
    var a:Array=[]
    for b:PackedByteArray in channels():a.append(b)
    a.append(rain_at_dawn)
    return a

func restore(a:Array,book:B,ings:I,day:int,rain:int)->void:
    if a.is_empty():
        initialise(book,ings,day,rain)
        return
    food=a[0]
    stock=a[1]
    pores=a[2]
    damp_days=a[3]
    moisture=a[4]
    packing=a[5]
    roots=a[6]
    dressing=a[7]
    clover=a[8]
    reserve=a[9]
    rain_at_dawn=a[10]
    revision+=1

static func valid(raw:Variant)->bool:
    if not raw is Array or len(raw)!=11:return false
    var a:Array=raw
    if not a[10] is int or a[10]<0 or a[10]>9000000000000:return false
    for j:int in LIMITS.size():
        if not a[j] is PackedByteArray or len(a[j])!=SIZE:return false
        var data:PackedByteArray=a[j]
        var bound:int=LIMITS[j]
        for x:int in data:
            if x>bound:return false
    return true

func press(p:Vector2,load_index:int)->void:
    var i:=at(p)
    if i<0:return
    # A footprint is a small part even of one swath. A wheel crosses
    # several contacts per metre, so limit the effect of one pass.
    packing[i]=mini(100,packing[i]+maxi(1,load_index>>4))

func dig(i:int)->void:
    packing[i]=maxi(0,packing[i]-4)
    stock[i]=maxi(0,stock[i]-1)
    pores[i]=maxi(0,pores[i]-2)

# As with the kitchen garden, the blades loosen packed topsoil but break
# old worm channels. Incorporated clover can no longer supply live roots.
func rotavate(i:int)->void:
    packing[i]=maxi(0,packing[i]-20)
    stock[i]=maxi(0,stock[i]-15)
    pores[i]=maxi(0,pores[i]-30)
    food[i]=maxi(0,food[i]-3)
    roots[i]=0
    clover[i]=0
    revision+=1

func wetness(i:int,rain:int)->int:
    # Fast wetting when rain falls between two ecology updates. This is
    # a local wetness index, never a source for the garden water ledger.
    var intake:=clampi(66+(pores[i]>>1)-(packing[i]>>1),15,96)
    var wet:=moisture[i]+mini(95,floori(maxi(0,rain-rain_at_dawn)*intake/26000.))
    return mini(100,wet)

func water_class(i:int,rain:int)->int:
    var wet:=wetness(i,rain)
    return 0 if wet<22 else (1 if wet<68 else (2 if wet<91 else 3))

func exchange(edges:PackedInt32Array,stride:int)->void:
    for i:int in edges:
        var j:=i+stride
        var gap:=moisture[i]-moisture[j]
        if absi(gap)>=16:
            var flow:=signi(gap)*(absi(gap)>>4)
            seep[i]-=flow
            seep[j]+=flow
        var drive:=stock[i]-stock[j]+capacity[j]-capacity[i]
        if absi(drive)<14:continue
        var a:=i if drive>0 else j
        var b:=j if drive>0 else i
        var move:=mini(mini(stock[a],100-stock[b])>>2,mini(2,(absi(drive)+6)>>4))
        migrants[a]-=move
        migrants[b]+=move

## Update the wider valley once per day. A combine pass, the story's repair work and
## the weather can all affect what a later spadeful reveals.
func dawn(day:int,temp:float,rain:int,book:B,ings:I)->void:
    revision+=1
    var mild:=temp>=4. and temp<=26.
    var loss:=clampi(roundi(temp*.34),1,11)
    var targets:=PackedInt32Array([0,0,0,0])
    if book.active:
        for k:int in 4:targets[k]=roundi(67.*book.progress(k,day))
    migrants.fill(0)
    seep.fill(0)
    for i:int in land:
        var k:=terrain[i]
        var target:=0
        var baseline:=int(base[i])
        if k<4:
            target=targets[k]
        elif k==GRAIN:
            var j:=wheat[i]
            baseline+=maxi(-5,(ings.humus-18)>>1)
            if ings.swaths[j]==2:target=clampi(2*(day-ings.covered_on[j]),0,72)
            elif ings.swaths[j]==1:baseline-=5
        if clover[i]:
            target=maxi(target,70)
            clover[i]-=1
        # Roots build slowly, and residues persist through the first
        # weeks of the next crop. There is no annual reset of soil life.
        var wet:=wetness(i,rain)
        var shelter:=mini(4,(roots[i]>>4)+int(dressing[i]>0))
        wet=maxi(0,wet-maxi(1,loss-shelter)-floori(maxi(0,wet-63)/3.))
        moisture[i]=wet
        var good:=wet>=22 and wet<=87
        damp_days[i]=mini(4,damp_days[i]+1) if good else 0
        if good and mild:
            roots[i]=clampi(target, maxi(0,roots[i]-1),mini(100,roots[i]+2))
            if (roots[i]>12 or dressing[i]) and packing[i]>0:packing[i]-=1
            elif day%6==0 and packing[i]>12 and k!=LANE:packing[i]-=1
            # Good seasons leave some food behind. Long spells without
            # cover gradually use it up again. Never count it as added N.
            if day%5==0 and (roots[i]>=18 or dressing[i]):
                reserve[i]=mini(30,reserve[i]+1)
            elif day%45==0 and roots[i]<5 and reserve[i]:reserve[i]-=1
            var supply:=baseline+maxi(reserve[i],roots[i]*3>>2)
            if dressing[i]:
                supply+=32
                dressing[i]-=1
            food[i]=clampi(supply,maxi(2,food[i]-1),mini(100,food[i]+1))
        var score:=food[i]+(roots[i]>>3)-(packing[i]>>2)
        if not good:score-=10 if wet<22 else 22
        capacity[i]=clampi(score,2,100)
    rain_at_dawn=rain
    # Fluxes use old neighbours. Do not allow a pulse to cross an entire
    # field in one tick just because of the order we scanned the rows.
    exchange(across,1)
    exchange(along,WIDTH)
    for i:int in land:
        moisture[i]+=seep[i]
        var pop:=stock[i]+migrants[i]
        if mild and damp_days[i]:
            pop+=signi(capacity[i]-pop)
            if day%2==0:pores[i]=clampi(pores[i]+signi(pop-(packing[i]>>2)-pores[i]),0,100)
        stock[i]=pop
