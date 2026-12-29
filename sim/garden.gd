# Read this as a garden notebook. A card describes one species. An entry in sites is
# one actual plant. Two broad beans share a card but can grow at different rates. Look
# at plant() to add one and develop() to follow it over time.

class_name KitchenGarden
extends RefCounted
const V:=preload("res://sim/valley.gd")
const Field:=preload("res://sim/rain_field.gd")
const Season:=preload("res://sim/season.gd")
const Zone:=preload("res://sim/root_zone.gd")
const Flora:=preload("res://sim/field_garden.gd")
var flora:=Flora.new()
var soil:=Zone.new()
var poles:=PackedInt32Array()
const TYPES:=33
const LIMIT:=96
const NAMES:Array[String]=["Orchard Trinity","Shade Garden","Three Sisters","Berry Thicket","Pioneer Blast"]
const GROUPS:Array[Array]=[["apple","broad_bean","daikon"],["lettuce","apple"],["sweetcorn","climbing_bean","squash"],["gooseberry","blackcurrant","comfrey_b14"],["white_clover","daikon","dandelion"]]
const MULT:Array[int]=[20,15,10,18,15]
const BONUS:Array[int]=[2,1,3,2,0]
const STAGES:Array[String]=["Planted","Shoot","Leaves","Growing","Filling out","Mature"]
const FRUIT:Array[String]=["Seed","Shoot","Leaves","Flowers","Fruit set","Harvest"]
const BEAN:Array[String]=["Seed","Shoot","Leaves","Flowers","Pods","Harvest"]
const TREE:Array[String]=["Planted","Shoot","Sapling","Young tree","Established","Mature"]
const ROOT:Array[String]=["Seed","Shoot","Leaves","Swelling","Filling out","Harvest"]
# Structural layers are separate from the original five challenges.
# A low rosette can fill the bottom band without being a spreading mulch.
const STRATA:Array[String]=["Canopy","Understorey","Ground"]
const OPEN_SUN:=["tomato","squash","rosemary","sweetcorn","climbing_bean","broad_bean"]
const EDGE_CROPS:=["blackcurrant","gooseberry","yorkshire_rhubarb","wild_garlic","alpine_strawberry"]
const COVER:=["white_clover","alpine_strawberry","wild_garlic","grass","squash"]
const PLANT:=6
# Legacy job codes keep their original species and stage. A second band
# carries the same planting job with one reserved compost portion.
const BED_OFFSET:=6*TYPES
# Keep old seed codes stable. A top dressing is also a compost reservation.
const SPREAD:=PLANT+2*BED_OFFSET
const JOB_END:=SPREAD+1
const COMPOST_BATCH:=6
var compost_year:=0
var compost_used:=0
const DRY:=1
const WET:=2
const DAMP:=0

class Card:
    var id:String
    var title:String
    var layer:String
    var band:=1
    var observe:String
    var height:float
    var radius:float
    var season:String
    var levels:=PackedInt32Array()
    var labels:Array[String]=STAGES
    var minimum:int
    var maximum:int
    var units:int
    var perennial:bool
    var is_tree:=false
    func _init(row:Dictionary) -> void:
        id=row["id"]
        title=row["title"]
        layer=row["layer"]
        # Keep persistent species IDs and the source catalogue stable.
        if id in ["tomato","himalayan_balsam","nettle","reed","comfrey_b14"]:layer="understory"
        if layer=="ground":band=2
        elif layer=="canopy":band=0
        observe=row["observe"]
        height=row["height"]
        radius=row["spread"]
        season=row["season"]
        # The catalogue gives stage thresholds in growing days. Store progress in
        # smaller units so a cold hour can still count towards the next leaf.
        var stages:Array=row["stages"]
        for day:int in stages:levels.append(day*Season.UNIT)
        if id in ["broad_bean","climbing_bean"]:labels=BEAN
        elif id in ["tomato","squash","alpine_strawberry"]:labels=FRUIT
        elif id in ["carrot","daikon"]:labels=ROOT
        elif row["shape"]=="tree":
            is_tree=true
            labels=TREE
        minimum=row["low"]*1000
        maximum=row["high"]*1000
        units=row["units"]
        perennial=row["perennial"]
    func span() -> int:return levels[5]
    func stage_at(age:int) -> int:
        for k:int in range(1,6):
            if age<levels[k]:return k-1
        return 5
    func phase(age:int) -> float:
        var k:=stage_at(age)
        if k==5:return 5.
        return k+float(age-levels[k])/(levels[k+1]-levels[k])
    func estimate(minute:int,k:int) -> int:
        return Season.target(season,minute,levels[k])

static var cards:Array[Card]=[]
static var ids:Dictionary[String,int]={}
# Indices in the parallel arrays refer to individual plants, basket to species.
const Web:=preload("res://sim/food_web.gd")
var web:=Web.new()
var rules:=preload("res://sim/scenario.gd").new()
var kinds:=PackedInt32Array()
var sites:=PackedVector2Array()
var ages:=PackedInt32Array()
var planted_at:=PackedInt64Array()
var frost:=PackedInt32Array()
var strain:=PackedInt32Array()
# Carry sub-tick fractions and record past growing conditions. Rain or a
# newly cultivated bed cannot instantly resize an already established plant.
var remainder:=PackedInt32Array()
var vigour:=PackedFloat64Array()
var guild:=PackedInt32Array()
var basket:=PackedInt32Array()
var journal:=0
# A disposable cache. Rebuild on emergence, canopy closure, harvest and
# restore. O(n²) on those changes, O(1) per plant in each growing minute.
const Shelter:=preload("res://sim/windbreak.gd")
const HEIGHT_FRACTION:Array[float]=[0.,.12,.35,.67,.90,1.]
var shelters:Array[Shelter]=[]
var structure:=PackedInt32Array()
var margins:=PackedByteArray()
var flower_edge:=PackedByteArray()
class Profile:
    var mask:=0
    var shaded:=false
    var crowded:=false
    var covered:=false
    var change:=0
    var partner:=""
    var flowers:=""
    var canopy:=""
    var anchor:=-1
    func verdict()->String:
        if crowded:return "Crowded roots. Try a wider gap."
        if change<0:return "Needs sun. Try the canopy edge."
        if change>0:return "Sheltered crop with low cover."
        if mask==7 and not covered:return "Three heights. Try spreading cover."
        if mask==7:return "Three layers within reach."
        if not mask&1:return "Open sky. Try an orchard tree."
        if not mask&2:return "Room for a fruit bush."
        return "Room for low cover."

# Use the same root boundary for the map, the forecast and live growth.
static func rivals(c:Card,other:Card,distance_squared:float)->bool:
    var reach:=c.radius+other.radius
    return (other.band==c.band or (c.id=="broad_bean" and other.band==2)) and distance_squared<.25*reach*reach

func profile(c:Card,p:Vector2,skip:int=-1,future:bool=true)->Profile:
    var plan:=Profile.new()
    plan.mask=1<<c.band
    plan.covered=c.id in COVER
    var distance:=INF
    if c.band==0:plan.anchor=skip
    for i:int in sites.size():
        if i==skip or (not future and stage(i)==0):continue
        var other:=card(i)
        var reach:=other.radius+c.radius
        var d:=p.distance_squared_to(sites[i])
        if d>reach*reach:continue
        # A bean sown inside a vigorous ground cover still faces root
        # competition. At its edge the same herb can support pollinators.
        if rivals(c,other,d):
            plan.crowded=true
            plan.partner=other.title
        if c.id=="broad_bean" and other.id in Web.HERBS and (future or stage(i)>=3):
            plan.flowers=other.title
        if other.band==0 and (future or stage(i)>=4) and d<distance and c.band!=0:
            plan.anchor=i
            plan.canopy=other.title
            distance=d
            plan.shaded=d<other.radius*other.radius
    # Every layer must reach the same tree. A chain of remote companions
    # cannot confer a benefit on the opposite end of the field.
    var centre:=p
    var rad:=c.radius
    if plan.anchor>=0:
        centre=sites[plan.anchor]
        rad=card(plan.anchor).radius
    for i:int in sites.size():
        if i==skip or (not future and stage(i)==0):continue
        var other:=card(i)
        if not future and other.band==0 and stage(i)<4:continue
        var reach:=rad+other.radius
        if centre.distance_squared_to(sites[i])<=reach*reach:
            plan.mask|=1<<other.band
            if other.id in COVER:plan.covered=true
    if plan.crowded:plan.change=-12
    elif plan.shaded and c.id in OPEN_SUN:plan.change=-10
    elif plan.mask==7 and plan.covered and c.id in EDGE_CROPS:plan.change=5
    return plan

func shelter_at(p:Vector2,c:Card,phase:int,skip:int=-1)->Shelter:
    var lee:=Shelter.new()
    var h:=maxf(.045,c.height*float(HEIGHT_FRACTION[phase]))
    # Index 0 is already in the permanent terrain wind map. Never count
    # its crown twice. Stage heights keep the cache valid between events.
    for i:int in sites.size():
        if i==skip or (i==0 and kinds[i]==0 and sites[i]==V.TREE):continue
        var age:=stage(i)
        if age==0:continue
        var other:=card(i)
        var top:=other.height*float(HEIGHT_FRACTION[age])
        lee.include(p-sites[i],h,top,other.radius*float(HEIGHT_FRACTION[age])+.3*c.radius)
    lee.opening=lee.opening.limit_length(.14)
    return lee

static func screen(cover:int)->float:
    return .15 if cover==2 else (.75 if cover==1 else 1.)

# A plant can recognise the combination while its neighbours are still
# shoots. Structural benefits arrive later and disappear with the support.
func support(p:Vector2)->int:
    var best:=-1
    var distance:=1.45*1.45
    for j:int in sites.size():
        if card(j).id!="sweetcorn" or stage(j)<2:continue
        var d:=p.distance_squared_to(sites[j])
        if d<distance:best=j;distance=d
    return best

func benefit(i:int)->String:
    var id:=card(i).id
    if id=="climbing_bean":return "Climbing · +10% growth" if poles[i]>=0 else "Trailing · needs tall corn"
    if id=="squash":return "Cover · −15% drying" if stage(i)>=2 else "Cover starts at leaves"
    if guild[i]==2:return "+3 corn at harvest" if yield_count(i)>card(i).units else "Waiting for leaves"
    if guild[i]>=0:return "+%d%% growth · +%d yield"%[(MULT[guild[i]]-10)*10,BONUS[guild[i]]]
    if soil.living.has(V.cell(sites[i])):return "Cover · −15% drying"
    return ""

func refresh_structure()->void:
    poles.resize(sites.size())
    poles.fill(-1)
    soil.living.clear()
    for i:int in sites.size():
        if card(i).id=="climbing_bean":poles[i]=support(sites[i])
        if card(i).id!="squash" or stage(i)<2:continue
        var radius:=card(i).radius*(.54 if stage(i)==2 else 1.)
        for x:int in range(-2,3):
            for z:int in range(-2,3):
                var q:=sites[i].round()+Vector2(x,z)
                if q.distance_squared_to(sites[i])<=radius*radius:soil.living[V.cell(q)]=true
    shelters.resize(sites.size())
    margins.resize(sites.size())
    structure.resize(sites.size())
    flower_edge.resize(sites.size())
    for i:int in sites.size():
        var near:=profile(card(i),sites[i],i,false)
        shelters[i]=shelter_at(sites[i],card(i),stage(i),i)
        margins[i]=margin(sites[i],i)
        structure[i]=near.change
        flower_edge[i]=int(near.flowers!="")

# Existing farm-wide pollen and pest scores remain active. The small
# local visit effect is capped, requires overlapping bloom and affects
# only bean flower → pod progress. No stacking or extra nitrogen bonus.
func visits(near:bool,phase:int,minute:int)->float:
    if not near or phase!=3 or rules.values[rules.WILDLIFE]==0:return 1.
    var month:=Season.month(minute)
    if month<3 or month>8:return 1.
    return 1.+.06*clampf(web.today[Web.POLLEN]*.01,0.,1.)


## Load the catalogue once for all gardens. Array order is used in saves. Editing a
## displayed name is much simpler than moving a species to a different row.
func _init(with_tree:bool=true) -> void:
    if cards.is_empty():
        var raw:Array=JSON.parse_string(FileAccess.get_file_as_string("res://data/plant_book.json"))
        for row:Dictionary in raw:
            var card:=Card.new(row)
            ids[card.id]=cards.size()
            cards.append(card)
    basket.resize(TYPES)
    if with_tree:
        plant(0,V.TREE,5)
        journal=0

## Each plant kind gets six possible starting stages. Store the kind and stage
## together after the hand-tool numbers. species() and initial_stage() reverse the
## calculation.
static func job(kind:int,initial:int) -> int:return PLANT+kind*6+initial
static func with_compost(code:int)->bool:return code>=PLANT+BED_OFFSET and code<JOB_END
static func species(code:int) -> int:return floori(((code-PLANT)%BED_OFFSET)/6.)
static func initial_stage(code:int) -> int:return (code-PLANT)%6
static func recipe(kind:int) -> int:
    for g:int in GROUPS.size():
        if GROUPS[g][0]==cards[kind].id:return g
    return -1

func card(i:int) -> Card:return cards[kinds[i]]
func stage(i:int) -> int:return card(i).stage_at(ages[i])
func progress(i:int) -> int:return floori(100.*ages[i]/card(i).span())
func discoveries() -> int:
    var n:=0
    for g:int in NAMES.size():
        if journal&(1<<g):n+=1
    return n

func in_bed(cell:int)->int:
    for j:int in sites.size():
        if V.cell(sites[j])==cell:return j
    return -1

func nearest(p:Vector2,radius:float) -> int:
    var idx:=-1
    var best:=radius*radius
    for i:int in sites.size():
        var d:=p.distance_squared_to(sites[i])
        if d<=best:
            best=d
            idx=i
    return idx

func allowed(kind:int,p:Vector2) -> bool:
    if kind<0 or kind>=TYPES or sites.size()>=LIMIT or not p.is_finite():return false
    if maxf(absf(p.x),absf(p.y))>37.:return false
    if p.distance_to(V.MINT)<.65 or p.distance_to(V.NETTLE)<.65:return false
    if flora.conflict(p,cards[kind].is_tree)!="":return false
    return has_space(kind,p)

## Check the small planting gap at the moment of sowing. Two plants may fit here and
## still compete later when their canopies overlap.
func has_space(kind:int,p:Vector2)->bool:
    # Interleave different layers more closely than two plants in one layer.
    # Mature reach still sets competition, light and canopy exposure.
    for j:int in sites.size():
        var gap:=.69 if cards[kind].band==card(j).band else .44
        if sites[j].distance_squared_to(p)<gap*gap:return false
    return true

static func overlap(a:int,p:Vector2,b:int,q:Vector2) -> bool:
    return p.distance_to(q)<=cards[a].radius+cards[b].radius+.00001

func has_partner(core:int,kind:int) -> bool:
    for i:int in sites.size():
        if kinds[i]==kind and stage(i)>0 and overlap(kinds[core],sites[core],kind,sites[i]):return true
    return false

func refresh() -> void:
    refresh_structure()
    for i:int in sites.size():
        guild[i]=-1
        var g:=recipe(kinds[i])
        if g<0 or stage(i)==0:continue
        var complete:=true
        for j:int in range(1,GROUPS[g].size()):
            if not has_partner(i,ids[GROUPS[g][j]]):
                complete=false
                break
        if complete:
            guild[i]=g
            journal|=1<<g

## Add one plant to parallel arrays. At the same index i, sites[i] is where it grows,
## kinds[i] tells us which card to use and ages[i] stores growth progress. Keep these
## rows together when removing a plant too.
func plant(kind:int,p:Vector2,initial:int,minute:int=0) -> bool:
    if not allowed(kind,p) or initial<0 or initial>5:return false
    kinds.append(kind)
    sites.append(p)
    ages.append(cards[kind].levels[initial])
    planted_at.append(minute)
    frost.append(0)
    strain.append(0)
    remainder.append(0)
    vigour.append(1.)
    guild.append(-1)
    journal|=1<<5
    refresh()
    return true

func rate(i:int) -> int:
    var base:=MULT[guild[i]] if guild[i]>=0 else 10
    if not rules.active:return base
    return (base+rules.help_count)*rules.speed(card(i).is_tree,card(i).perennial)
func yield_count(i:int) -> int:
    if guild[i]==2:
        # A shoot alone cannot grant a harvest reward. A winding bean
        # must use this stem and the maize roots need squash cover.
        if stage(i)>=2 and soil.living.has(V.cell(sites[i])):
            for j:int in poles.size():
                if poles[j]==i and stage(j)>=2:return card(i).units+BONUS[2]
        return card(i).units
    return card(i).units+(int(BONUS[guild[i]]) if guild[i]>=0 else 0)

# Report the harvest here so a dated replay earns exactly the same
# practice as picking on foot. A failed pick never emits this signal.
signal picked
## Return the quantity picked. A caller needing the old position for an animation
## should read it first because removing an annual can change other plant indices.
func harvest(i:int) -> int:
    if i<0 or i>=sites.size() or stage(i)<5:return 0
    var amount:=yield_count(i)
    if amount<=0:return 0
    if card(i).id in ["broad_bean","climbing_bean"]:soil.leave_roots(V.cell(sites[i]))
    basket[kinds[i]]+=amount
    journal|=1<<6
    if card(i).perennial:
        # Fruit comes off the established framework. A shorter fruit
        # cycle must not make an adult damson a juvenile again.
        var threshold:=4 if card(i).is_tree else 3
        ages[i]=maxi(card(i).levels[threshold],card(i).span()-155*Season.UNIT)
    else:
        lift_plant(i)
    refresh()
    picked.emit()
    return amount

# Call refresh once after any batch of removals, including foundations.
func lift_plant(i:int)->void:
    kinds.remove_at(i)
    sites.remove_at(i)
    ages.remove_at(i)
    planted_at.remove_at(i)
    frost.remove_at(i)
    strain.remove_at(i)
    remainder.remove_at(i)
    vigour.remove_at(i)
    guild.remove_at(i)

func condition(i:int,water:Field) -> int:
    var cell:=V.cell(sites[i])
    if water.surface[cell]>card(i).maximum:return WET
    if water.absorbed[cell]<card(i).minimum:return DRY
    return DAMP

func status(i:int,water:Field,minute:int) -> String:
    if stage(i)==5:return "Ready  ·  %d units"%yield_count(i) if yield_count(i)>0 else "Mature  ·  habitat"
    if frost[i]>0:return "Frost stress  ·  recovering"
    if water.climate.at(minute,water.weather_seed).temp<=0.:return "Frost  ·  growth paused"
    match condition(i,water):
        WET:return "Standing water"
        DRY:return "Dry  ·  waiting for water"
    var seasonal:=Season.factor(card(i).season,minute)
    if seasonal==0:return "Waiting for warmer days"
    return "Growing  ·  %.2f×"%(rate(i)*seasonal*.01*response(i,water,minute))

## Combine the local growing conditions into a multiplier. Follow the individual
## factors here to find out why the same packet behaves differently on two sites.
func response(i:int,water:Field,minute:int) -> float:
    var cell:=V.cell(sites[i])
    var site:=water.patch
    var base:=site.potential(cell,water.intake(cell),card(i))*soil.factor(cell,card(i).id)
    var phase:=stage(i)
    var work:=water.treatment[cell] if water.farming else 0
    var bed:=site.bed_rate(cell,work,card(i),phase<2)
    var roots:=site.moisture(water.absorbed[cell],water.surface[cell],card(i))
    if not flora.rows.is_empty():
        var climate_at_roots:=condition(i,water)
        bed*=flora.factor(sites[i],minute,climate_at_roots==DRY,climate_at_roots==WET)
    var air:=water.climate.at(minute,water.weather_seed)
    var local_temp:=air.temp+(site.sun[cell]-.75)*1.8-site.wind[cell]*.7
    var temp:=minf(air.temp,local_temp)
    var cover:=site.holding.cover if site.holding.contains(cell) else 0
    if cover==1:temp-=maxf(0.,air.temp-20.)*.6
    if cover==2:temp+=2.
    var climate:=water.climate.growth(card(i).season,temp,air.gust*site.wind[cell]*rules.wind()*screen(cover)*shelters[i].factor(air.wind),air.cloud)
    var recovery:=1.-.42*frost[i]/1440.
    var growth:=minf(1.,base*roots*climate*recovery*site.realised(water.weather_seed,cell,minute))
    var pressure:=1.+local_effect(sites[i],card(i).id,phase,minute,water,temp,margins[i])
    # Only local, flowering insect-pollinated crops can gain from a hive.
    # Avoid double counting the separate bean visitor model.
    if phase==3 and rules.values[rules.WILDLIFE]!=0 and card(i).id in ["apple","damson","squash","gooseberry","blackcurrant","alpine_strawberry"]:
        if temp>11. and air.gust<12. and site.holding.fields.pollen(sites[i],minute):
            pressure+=.045
    if poles[i]>=0:growth*=1.10
    return growth*pressure*bed*soil_life(i,water,minute)*(1.+.01*wildlife(i))*(1.+.01*structure[i])*visits(flower_edge[i]!=0 or (phase==3 and flora.in_flower(sites[i],minute)),phase,minute)

func wildlife(i:int)->int:
    var c:=card(i)
    return rules.values[rules.WILDLIFE]*web.effect(c.id,stage(i),c.is_tree)

# Small game index for undisturbed mulch with established roots.
# Fungi on fallen logs do not imply that a root symbiosis is present.
func soil_life(i:int,water:Field,minute:int)->float:
    if not water.farming or stage(i)<2 or card(i).id not in water.patch.holding.PARTNERS:return 1.
    if water.treatment[V.cell(sites[i])]!=water.patch.MULCH:return 1.
    return 1.+.04*clampf((minute-planted_at[i])/86400.,0.,1.)

func census(water:Field,minute:int)->void:
    var day:=floori(minute/1440.)
    if day==web.today[Web.DAY]:return
    var month:=Season.month(minute)
    var bloom:=0
    var hosts:=0
    var cover:=0
    var tips:=0
    for i:int in sites.size():
        var c:=card(i)
        var phase:=stage(i)
        if Web.flowers(c.id,phase,month):bloom+=1
        if c.id in Web.TENDER and phase>0:hosts+=1
        if (c.is_tree or c.id in ["bramble","blackcurrant","gooseberry"]) and phase>=3:cover+=1
        if c.is_tree and phase in [1,2,3]:tips+=1
    var air:=water.climate.at(day*1440+7*60,water.weather_seed)
    web.survey(day,air.temp,air.gust,bloom,hosts,cover,tips)

## Advance one plant through a span of game minutes. Its growth age can lag behind the
## calendar when the soil is dry, the weather is cold or resources are scarce.
func develop(i:int,water:Field,start:int,minutes:int) -> void:
    var c:=card(i)
    while minutes>0 and ages[i]<c.span():
        # Keep a rewind or a jump across a weather boundary reproducible.
        var step:=mini(minutes,60-posmod(start,60))
        var air:=water.climate.at(start,water.weather_seed)
        var prior_frost:=frost[i]
        if ages[i]>=c.levels[1] and air.temp<water.climate.threshold(c.season):
            frost[i]=mini(1440,frost[i]+step*rules.values[rules.FROST])
        elif air.temp>5. and frost[i]>0:
            # Recover by minute so a long jump gives the same growth as
            # stepping through an hour with injured leaves.
            step=1
            frost[i]-=1
        var available:=Season.gain(c.season,start,step,rate(i))
        if available>0 and condition(i,water)==DAMP:
            var factor:=response(i,water,start)
            # Stop on the first whole minute at the next stage. Otherwise
            # an hourly seek can give a seedling an hour of mature rates
            # (or the reverse). Season and weather are constant this hour.
            var scale:=roundi(factor*1000.)
            var ticks:=available*scale+remainder[i]
            var remaining:=(c.levels[stage(i)+1]-ages[i])*1000
            if step>1 and ticks>=remaining:
                var per_minute:=float(available*scale)/step
                var duration:=ceili((remaining-remainder[i])/per_minute)
                if duration<step:
                    if ages[i]>=c.levels[1] and air.temp<water.climate.threshold(c.season):
                        frost[i]=mini(1440,prior_frost+duration*rules.values[rules.FROST])
                    step=duration
                    ticks=roundi(per_minute*step)+remainder[i]
            # Keep the fraction that was too small to turn into a whole unit. Four
            # gains of 250 thousandths must add up to the same progress as one gain of
            # 1000.
            remainder[i]=ticks%1000
            var gain:=mini(floori(ticks*.001),c.span()-ages[i])
            if gain>0:
                var before:=stage(i)
                ages[i]+=gain
                if stage(i)!=before:soil.uptake(V.cell(sites[i]),c.id,stage(i))
                vigour[i]=lerpf(vigour[i],water.patch.stature(factor),float(gain)/ages[i])
        minutes-=step
        start+=step

## Grow the whole garden, splitting the requested time at day boundaries so
## yesterday's wildlife effects stay with yesterday's plants.
func advance(water:Field,start:int,minutes:int=1) -> void:
    # A coarse forecast may start at 23:47. Close the old day with its
    # original food web before sampling the next one, even for long leaps.
    while minutes>0:
        census(water,start)
        var step:=mini(minutes,1440-posmod(start,1440))
        advance_today(water,start,step)
        minutes-=step
        start+=step
    census(water,start)

func advance_today(water:Field,start:int,minutes:int)->void:
    var update:=false
    for i:int in sites.size():
        var was:=stage(i)
        var condition_now:=condition(i,water)
        if condition_now!=DAMP:
            strain[i]=mini(360,strain[i]+minutes)
            if strain[i]>=30:journal|=1<<(7 if condition_now==DRY else 8)
        else:
            if strain[i]>=30:journal|=1<<9
            strain[i]=maxi(0,strain[i]-2*minutes)
        if was==5:continue
        develop(i,water,start,minutes)
        if stage(i)!=was:
            journal|=1<<10
            update=true
    if update:refresh()

func pack() -> Array:return [kinds,sites,ages,strain,guild,basket,journal,remainder,vigour,planted_at,frost]
func restore(a:Array) -> void:
    kinds=a[0]
    sites=a[1]
    ages=a[2]
    strain=a[3]
    guild=a[4]
    basket=a[5]
    journal=a[6]
    remainder=a[7]
    vigour=a[8]
    planted_at=a[9]
    frost=a[10]
    refresh_structure()

# Cache proximity when planting, harvesting or changing stage. A one-year
# forecast must not look up every neighbour for every simulated hour.
const SCENT:=1
const FLOWER:=2
func margin(p:Vector2,skip:int=-1)->int:
    var result:=0
    for j:int in sites.size():
        if j==skip or p.distance_squared_to(sites[j])>6.25:continue
        var id:=card(j).id
        if id in ["rosemary","water_mint"] and stage(j)>=2:result|=SCENT
        if id in Web.HERBS and stage(j)>=3:result|=FLOWER
    return result

# Capped recoveries remove part of a specific penalty. No free growth
# from stacking ten herbs or from a predator with no prey. A mixed margin
# changes host finding, not every individual insect's behaviour.
func local_effect(q:Vector2,id:String,phase:int,t:int,water:Field,temp:float,bits:int)->float:
    if not rules.values[rules.WILDLIFE] or phase<=0 or phase>=5:return 0.
    var h:=water.patch.holding
    var effect:=0.
    if phase<3 and id in Web.TENDER:
        var slugs:=h.slugs*.0014 if h.in_lane(q,t) else (.034 if temp>5. else 0.)
        if h.hunting(t,temp) and q.distance_squared_to(h.POOL)<36.:slugs*=.48
        effect-=slugs
    if phase<3 and temp>=10. and id=="winter_cabbage":
        # Flea beetle loss belongs to the small seedling window.
        var holes:=.066
        if bits&SCENT:holes*=.8
        if h.basking(t,temp) and q.distance_squared_to(h.WALL)<25.:holes*=.7
        effect-=holes
    if bits&FLOWER and id in Web.TENDER and Season.month(t) in [3,4,5,6,7,8]:
        var loss:=roundi(web.today[Web.SAP]*.15)
        effect+=loss*.0025*clampf(web.today[Web.POLLEN]/40.,0.,1.)
    return effect
