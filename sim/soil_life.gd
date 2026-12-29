extends RefCounted
## Topsoil at the same addresses as the water ledger. A cell is a square
## metre of land, with several stocks at different depths, not a mesh cube.
## Only the camera needs to know about individual bodies or crumbs.
const V:=preload("res://sim/valley.gd")
const Zone:=preload("res://sim/root_zone.gd")
const Beds:=preload("res://sim/patch.gd")
const Yard:=preload("res://sim/pasture.gd")
const Legacy:=preload("res://sim/field_soil.gd")
const N:=V.COUNT
const MAX_SAMPLES:=12
const SHOW_MINUTES:=90
const MAX_WORMS:=6
# [precise tip, minute, visible count, moisture class, packing before
# digging, food index, worm stock index, still exposed, temperature class]
enum { POINT, WHEN, NUMBER, WATER, PACKED, FOOD, STOCK, OPEN, TEMP, FIELDS }
const WETNESS:=["Dry","Damp","Wet","Waterlogged"]
const HEAT:=["Cold","Mild","Hot"]
var samples:Array=[]
var revision:=0
# Each persistent index occupies a byte. Food includes old organic material.
# Recent litter N is already in RootZone, so we do not award nitrogen here.
var food:=PackedByteArray()
var stock:=PackedByteArray()
var pores:=PackedByteArray()
var damp_days:=PackedByteArray()
var base:=PackedByteArray()
var permeable:=PackedByteArray()
var cells:=PackedInt32Array()
var east:=PackedInt32Array()
var south:=PackedInt32Array()
# Scratch buffers and derived graph are deliberately excluded from saves.
var quality:=PackedInt32Array()
var water_delta:=PackedInt32Array()
var migration:=PackedInt32Array()

func setup(patch:Beds)->void:
    for b:PackedByteArray in [food,stock,pores,damp_days,base,permeable]:b.resize(N)
    for b:PackedInt32Array in [quality,water_delta,migration]:b.resize(N)
    for i:int in N:
        var p:=V.position_of(i)
        if V.paved(p) or V.inside(p) or V.shed(p) or V.loading_bay(p):continue
        # Continuous terrain variation. Sampling and camera movement must
        # never change the result, including in an old farm without this layer.
        var meadow:=53.+9.*sin(.18*p.x+.09*p.y)+6.*cos(.24*p.y)
        if patch.ground[i]==Beds.PATH:meadow*=.48
        elif patch.ground[i]==Beds.BARE:meadow*=.72
        base[i]=roundi(meadow)
    restore([],patch.holding.fields)

## Find patches that can exchange water and soil life. Save each pair just once. A
## pair touching along an edge shares a boundary, a diagonal pair only touches at a
## corner.
func graph(yards:Yard)->void:
    cells.clear()
    east.clear()
    south.clear()
    for i:int in N:
        permeable[i]=int(base[i]>0 and (yards.pens.is_empty() or not yards.removed(V.position_of(i))))
        if permeable[i]:cells.append(i)
    # Store only positive directions. Every shared face is visited once.
    for i:int in cells:
        if i%V.N<V.N-1 and permeable[i+1]:east.append(i)
        if i<N-V.N and permeable[i+V.N]:south.append(i)

func cover(i:int)->void:
    for row:Array in samples:
        var point:Vector2=row[POINT]
        if row[OPEN] and V.Reach.plot(point) and V.cell(point)==i:row[OPEN]=false
    revision+=1

func build(yards:Yard)->void:
    graph(yards)
    for row:Array in samples:
        var point:Vector2=row[POINT]
        if V.Reach.plot(point) and not permeable[V.cell(point)]:row[OPEN]=false
    revision+=1

func dress(i:int)->void:
    if not permeable[i]:return
    cover(i)
    food[i]=mini(100,food[i]+19)

func disturb(i:int,tool:int)->void:
    if not permeable[i]:return
    # Tools may open the soil immediately while losing old biopores. The
    # water model already grants the short-term cultivation benefit.
    if tool!=1:cover(i)
    var loss:int=[0,5,1,2,15,0,1,6,10][tool]
    stock[i]=maxi(0,stock[i]-loss)
    pores[i]=maxi(0,pores[i]-loss*2)
    if tool in [1,4,7,8]:food[i]=maxi(0,food[i]-(3 if tool==4 else 1))

func inspect(i:int,tip:Vector2,t:int,f:RainField,temp:float)->void:
    if not permeable[i]:return
    var pack_before:=f.earth.compact(i)
    var store:=f.absorbed[i]
    var water:=0 if store<2600 else (1 if store<14500 else 2)
    if f.surface[i]>3000 or store>21600:water=3
    cover(i)
    record(tip,t,water,pack_before,food[i],stock[i],damp_days[i],temp)

func cover_outer(i:int)->void:
    for row:Array in samples:
        var p:Vector2=row[POINT]
        if row[OPEN] and not V.Reach.plot(p) and Legacy.index(p)==i:row[OPEN]=false
    revision+=1

func record(tip:Vector2,t:int,water:int,pack_before:int,litter:int,pop:int,days:int,temp:float)->void:
    var season:=0 if temp<4. else (2 if temp>26. else 1)
    # Visibility responds quickly to weather. Resident numbers change
    # slowly. A dry spadeful is weak evidence about the resident stock.
    var seen:float=[.31,.87,.73,.23][water]
    if water in [1,2]:seen+=.045*days
    if season!=1:seen*=.34
    seen*=1.-pack_before*.007
    var count:=clampi(roundi(pop*seen*.066),0,MAX_WORMS)
    if temp<=0.:count=0
    samples.push_front([tip,t,count,water,pack_before,litter,pop,true,season])
    if samples.size()>MAX_SAMPLES:samples.pop_back()
    revision+=1

## Find the nearest spadeful still exposed within the time window. Looking again reads
## the existing sample, so moving the camera cannot reroll the number of worms.
func recent(p:Vector2,t:int,radius:float)->Array:
    var chosen:Array=[]
    var best:=radius*radius
    for row:Array in samples:
        if not row[OPEN] or t<row[WHEN] or t-row[WHEN]>=SHOW_MINUTES:continue
        var site:Vector2=row[POINT]
        var distance:=site.distance_squared_to(p)
        if distance<best:
            best=distance
            chosen=row
    return chosen

static func count_text(row:Array)->String:
    var n:int=row[NUMBER]
    return "No worms in view" if not n else ("1 earthworm" if n==1 else "%d earthworms"%n)

static func clue(row:Array)->String:
    if row[TEMP]==0:return "Cold soil · try a milder day"
    if row[TEMP]==2:return "Hot soil · try a cool morning"
    if row[WATER]==0:return "Dry · check again after rain"
    if row[WATER]==3:return "Sodden · check drainage"
    if row[PACKED]>=45:return "Packed · compare off the track"
    if row[FOOD]<38:return "Little litter · try a mulch"
    return "Compare a second spadeful"

# Cross a face using the two OLD states. 1/16 of a gradient at most per
# neighbour, never more than a quarter of any donor in one day. Equal and
# opposite integer millilitres leave stored_ml and balance_error unchanged.
# Worm movement also favours the better habitat. Bound both destination
# headroom and donor stock to 1/4 so no clamp loses movers at a four-way join.
## Imagine two adjacent cells with different moisture. Whatever amount leaves one must
## enter the other. Gather the changes first and apply them together so the order of
## the loop has no advantage.
func exchange(edges:PackedInt32Array,step:int,water:PackedInt32Array)->void:
    for i:int in edges:
        var j:=i+step
        var gap:=water[i]-water[j]
        if absi(gap)>=16:
            var flow:=mini(420,absi(gap)>>4)*signi(gap)
            water_delta[i]-=flow
            water_delta[j]+=flow
        var drive:=stock[i]-stock[j]+quality[j]-quality[i]
        if absi(drive)<10:continue
        var a:=i if drive>0 else j
        var b:=j if drive>0 else i
        var movers:=mini(mini(stock[a],100-stock[b])>>2,mini(4,(absi(drive)+6)>>4))
        migration[a]-=movers
        migration[b]+=movers

func dawn(f:RainField,zone:Zone,temp:float)->void:
    var water:=f.absorbed
    var sheet:=f.surface
    var work:=f.treatment
    var roots:=f.patch.roots
    var pressure:=f.earth.pressure
    var softened:=floori(f.earth.rain/800.)
    var mild:=temp>=4. and temp<=26.
    var litter:=zone.residue
    var living:=zone.living
    water_delta.fill(0)
    migration.fill(0)
    for i:int in cells:
        var moisture:=water[i]
        var compact:=maxi(0,pressure[i]-softened)
        var good:=moisture>=2600 and moisture<19500 and sheet[i]<=3000
        damp_days[i]=mini(4,damp_days[i]+1) if good else 0
        var support:=base[i]+int(roots[i]*14.)
        if work[i]==Beds.MULCH:support+=8
        if living.has(i):support+=7
        if litter.has(i):support+=12
        if work[i]==8:support-=16
        if good and mild:food[i]+=signi(mini(100,support)-food[i])
        var home:=food[i]+int(roots[i]*7.)-(compact>>1)
        if not good:home-=15 if moisture<2600 else 32
        quality[i]=clampi(home,0,100)
    exchange(east,1,water)
    exchange(south,V.N,water)
    for i:int in cells:
        water[i]+=water_delta[i]
        var population:=stock[i]+migration[i]
        # One index point per suitable day. Dormancy is not extinction.
        if mild and (damp_days[i]>0 or sheet[i]>3000):
            population+=signi(quality[i]-population)
            var tunnels:=population-maxi(0,pressure[i]-softened)
            pores[i]=clampi(pores[i]+signi(tunnels-pores[i]),0,100)
        stock[i]=population
    revision+=1

func pack()->Array:
    return [food,stock,pores,damp_days,samples]

func restore(record:Array,yards:Yard)->void:
    if record.is_empty():
        food=base.duplicate()
        stock=base.duplicate()
        pores=base.duplicate()
        damp_days.fill(0)
        samples=[]
    else:
        food=record[0]
        stock=record[1]
        pores=record[2]
        damp_days=record[3]
        samples=record[4]
    graph(yards)
    revision+=1

static func valid(value:Variant)->bool:
    if not value is Array:return false
    var a:Array=value
    if a.size()!=5 or not a[4] is Array or len(a[4])>MAX_SAMPLES:return false
    for j:int in 4:
        if not a[j] is PackedByteArray or len(a[j])!=N:return false
        var bytes:PackedByteArray=a[j]
        var bound:=4 if j==3 else 100
        for v:int in bytes:
            if v>bound:return false
    var limits:=[0,9000000000000,MAX_WORMS,3,100,100,100,0,2]
    for item:Variant in a[4]:
        if not item is Array:return false
        var row:Array=item
        if row.size()!=FIELDS or not row[POINT] is Vector2 or not row[OPEN] is bool:return false
        var p:Vector2=row[POINT]
        if not p.is_finite() or (maxf(absf(p.x),absf(p.y))>40. and not Legacy.open(p)):return false
        for j:int in [WHEN,NUMBER,WATER,PACKED,FOOD,STOCK,TEMP]:
            if not row[j] is int or row[j]<0 or row[j]>limits[j]:return false
    return true
