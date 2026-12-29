extends RefCounted
## The terrain and permanent shelter are shared between all timelines. These
## are game indices (0..1), not laboratory measurements or weather readings.
const V:=preload("res://sim/valley.gd")
var holding:=preload("res://sim/holding.gd").new()
var clay:=PackedFloat32Array()
enum { TURF, PATH, BANK, BARE }
const MULCH:=5 # field treatment only, never the hose tool ID
const BEDS:=["","Dug soil","Raked bed","Hoed row","Rotavated soil","No-dig bed"]
var ground:=PackedByteArray()
var sun:=PackedFloat32Array()
var wind:=PackedFloat32Array()

func _init() -> void:
    roots.resize(V.COUNT)
    ground.resize(V.COUNT)
    for data:PackedFloat32Array in [clay,sun,wind]:data.resize(V.COUNT)
    for i:int in V.COUNT:
        var p:=V.position_of(i)
        clay[i]=V.clay(p.x,p.y)
        if V.wear(p.x,p.y)>=.48:ground[i]=PATH
        elif clay[i]>.68:ground[i]=BANK
        elif p.distance_squared_to(V.BARN)<25.:ground[i]=BARE
        # South faces downhill (-Z). Flat and north-facing ground gets less light.
        var rise:=V.height(p.x,p.y+1.)-V.height(p.x,p.y-1.)
        sun[i]=clampf(.88+.26*rise,.46,1.)
        var height:=V.height(p.x,p.y)
        var ridge:=height-V.height(p.x+4.,p.y-4.)
        wind[i]=clampf(.32+.034*(height-6.)+.13*ridge,.05,1.)
    screen(V.BARN,4.3,5.)
    screen(V.SHED,2.5,3.4)
    screen(V.TREE,2.4,4.6)

var bare_sun:=PackedFloat32Array()
var bare_wind:=PackedFloat32Array()
var crowns:Dictionary[Vector2,float]={}

func trees(grove:Dictionary) -> void:
    bare_sun=sun.duplicate()
    bare_wind=wind.duplicate()
    for p:Vector2 in grove:
        if p==V.TREE:continue
        var node:Node3D=grove[p]
        crowns[p]=node.scale.y
    rescreen()

# Never subtract shade. Overlapping canopies combine by minimum, so
# replay the original sizes on a clean slope when the skyline changes.
## Start with the uncovered hillside and cast each remaining tree's shelter again.
## Removing one tree may still leave its neighbour shading exactly the same grass.
func rescreen()->void:
    root_revision+=1
    if bare_sun.is_empty():return
    sun=bare_sun.duplicate()
    wind=bare_wind.duplicate()
    for p:Vector2 in crowns:
        if holding.fields.removed(p):continue
        var height:=7.18 if p in V.FIRS else 5.1
        screen(p,2.1*crowns[p],height*crowns[p])

func screen(at:Vector2,radius:float,height:float) -> void:
    var reach:=ceili(radius+height*2.4)
    for x:int in range(maxi(-40,roundi(at.x)-reach),mini(40,roundi(at.x)+reach)+1):
        for z:int in range(maxi(-40,roundi(at.y)-reach),mini(40,roundi(at.y)+reach)+1):
            var delta:=Vector2(x,z)-at
            var i:=V.cell(Vector2(x,z))
            # Approximate obstruction of the southern sky and SW wind shelter.
            var south:=Vector2(delta.x,maxf(0.,absf(delta.y-height*.39)-height*.39))
            var shade:=1.-smoothstep(radius*.42,radius+height*.48,south.length())
            sun[i]=minf(sun[i],1.-shade*.69)
            var down:=delta.dot(Vector2(-.707107,.707107))
            var side:=absf(delta.x+delta.y)*.707107
            var shelter:=(1.-smoothstep(radius*.6,radius*1.65,side))*smoothstep(-radius,0.,down)
            wind[i]=minf(wind[i],1.-shelter*.92*(1.-smoothstep(.0,height*2.4,down)))

func texture(i:int) -> String:
    return "Heavy clay" if clay[i]>.65 else ("Clay loam" if clay[i]>.27 else "Loam")

func light(i:int) -> String:
    if holding.cover==holding.NET and holding.contains(i):return "Shade net"
    if holding.cover==holding.TUNNEL and holding.contains(i):return "Tunnel"
    return "Shade" if sun[i]<.5 else ("Part sun" if sun[i]<.8 else "Open sun")

func breeze(i:int) -> String:
    return "Exposed" if wind[i]>.65 else ("Sheltered" if wind[i]<.34 else "Breezy")

static func drain_label(drain:int) -> String:
    return "Slow" if drain<80 else ("Moderate" if drain<155 else "Free")

# The same crop response is used for the envelope and the growing plant.
func potential(i:int,drain:int,crop:KitchenGarden.Card) -> float:
    var understory:bool=crop.id in ["wild_garlic","lettuce","water_mint","bracken","alpine_strawberry","nettle"]
    var wetland:bool=crop.id in ["reed","willow","water_mint","alder"]
    var light_here:=sun[i]
    if holding.contains(i):light_here*=.62 if holding.cover==holding.NET else .88
    var shade_loss:=(1.-light_here)*(.19 if understory else (.72 if crop.season=="warm" else .54))
    var exposure_loss:=wind[i]*clampf(.06+.075*crop.height,.075,.21)
    if holding.contains(i) and holding.cover==holding.TUNNEL:exposure_loss*=.4
    var restriction:=1.-smoothstep(23.,202.,float(drain))
    var soil_loss:=(.075*clay[i]+.26*restriction)*(.35 if wetland else 1.)
    return maxf(.22,(1.-shade_loss)*(1.-exposure_loss)*(1.-soil_loss))

static func moisture(soil:int,pool:int,crop:KitchenGarden.Card) -> float:
    if soil<crop.minimum or pool>crop.maximum:return 0.
    var margin:=smoothstep(float(crop.minimum),crop.minimum+4600.,float(soil))
    return (.72+.28*margin)*(1.-.2*smoothstep(crop.maximum*.45,float(crop.maximum),float(pool)))

static func stature(factor:float) -> float:
    return clampf(.26+.74*factor,.38,1.)

# A farm's seed is recorded in the time pin. A change of month can bring
# better or worse growing conditions. Looking ahead never samples this.
static func realised(seed_value:int,i:int,minute:int) -> float:
    var period:=floori(minute/43200.)
    var season_roll:=posmod(hash(Vector2i(seed_value,period)),101)
    var local_roll:=posmod(hash(Vector3i(i,period,seed_value)),101)
    return .86+.002*season_roll+.0008*local_roll

# Relative establishment rates for play, not germination probabilities.
# The host terrain is immutable, while working a bed changes its cover.
# Young roots compete most with intact turf. The existing clay, wind,
# shade, frost and moisture terms are applied separately, exactly once.
func bed_name(i:int,work:int)->String:
    if work==6:return "Hen scratch"
    if work==7:return "Rooted soil"
    if work==8:return "Poached soil"
    if work==MULCH and ground[i]==PATH:return "Mulched path"
    if work in [1,2,3,4] and ground[i]==PATH:return "Worked path"
    if work>0 and work<BEDS.size():return str(BEDS[work])
    return str(["Meadow grass","Stony path","Clay bank","Bare soil"][ground[i]])

## Estimate one part of establishment. A value of 0.66 means 66% of the usual progress
## for this factor. It does not mean a 66% chance of survival. Compare a young bean in
## untouched turf with a mulched bed.
func bed_rate(i:int,work:int,crop:KitchenGarden.Card,young:bool)->float:
    if work==8:return .53
    if work==6:return .85 if young else .95
    if work==7:return .91
    if ground[i]==PATH:
        if work==4:return .82
        if work in [1,2,3]:return .69
        return .53 if work==MULCH else .42
    if work==4 or work==MULCH:return 1.
    if work==3:return .97
    if work==1:return .92
    if work==2:return .86 if young else .96
    if ground[i]!=TURF or crop.id=="grass":return 1.
    if crop.id in ["white_clover","dandelion","nettle","bracken","reed","water_mint"]:return .88 if young else .98
    if crop.perennial:return .78 if young else .97
    return .66 if young else .93

# Mulch reduces only evaporative losses. It cannot add water or cure
# compaction. Use integer mL in live, time-lapse and local projections.
static func evaporation(work:int,loss:int)->int:
    return roundi(loss*.72) if work==MULCH else loss

# Root competition is an index, not a claim about litres for a real tree.
# Rebuild only on a changed crown, growth stage or plant position.
var roots:=PackedFloat32Array()
var root_revision:=0
var previous_roots:=PackedInt32Array()
func root_map(garden:KitchenGarden)->void:
    var signature:=PackedInt32Array([root_revision])
    for j:int in garden.sites.size():
        var p:=garden.sites[j]
        signature.append(roundi(p.x*100.))
        signature.append(roundi(p.y*100.))
        signature.append(garden.kinds[j]*10+garden.stage(j))
    # If the list of locations, kinds and stages is unchanged, the old root map still
    # works. Include new influences in the signature if they can change root demand.
    if previous_roots==signature:return
    previous_roots=signature
    roots.fill(0.)
    for p:Vector2 in crowns:
        if not holding.fields.removed(p):root_fan(p,clampf(3.45*crowns[p],1.55,5.45),.69)
    for j:int in garden.sites.size():
        var stage:=garden.stage(j)
        if stage<1:continue
        var woody:=garden.card(j).is_tree
        root_fan(garden.sites[j],.57+stage*(.65 if woody else .14),(.16 if woody else .067)*stage)

func root_fan(p:Vector2,radius:float,demand:float)->void:
    for x:int in range(maxi(-40,floori(p.x-radius)),mini(40,ceili(p.x+radius))+1):
        for z:int in range(maxi(-40,floori(p.y-radius)),mini(40,ceili(p.y+radius))+1):
            var at:=Vector2(x,z)
            if V.paved(at) or V.inside(at) or V.shed(at):continue
            var i:=V.cell(at)
            var near:=1.-smoothstep(.15,radius,at.distance_to(p))
            roots[i]=minf(1.,roots[i]+near*demand)

func demand(i:int,loss:int)->int:
    return roundi(maxi(0,loss)*roots[i]*.71)
