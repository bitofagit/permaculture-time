extends RefCounted
## Short, read-only estimate at one root zone. The range compares two
## plausible seasons, not a confidence interval. No farm RNG or timeline.
const G:=preload("res://sim/garden.gd")
const S:=G.Season
const Climate:=preload("res://sim/climate.gd")
const DAY:=S.DAY
const WINDOW:=42
var early:=PackedInt32Array()
var late:=PackedInt32Array()
var best:=PackedInt32Array()
var location:=""
var advice:=""
var sizes:=PackedFloat32Array()
var last_viable:=5.
var annual:=false
var roots:=""
var lean:=0.
var first:=0
var phase_start:=0.
var initial_age:=0
var multiplier:=1.
var origin:=0
var season_end:=0

var wind_factor:=1.
var bed_name:=""
var treatment:=0
var budget:=PackedInt32Array()
var young_rate:=1.
var settled_rate:=1.
var flower_help:=1.
var local_farm:G
var boundary:=0
var planted:=Vector2.ZERO

func _init(water:G.Field,i:int,card:G.Card,now:int,stage:int=0,garden:G=null,index:int=-1,raised_age:int=0,where:Vector2=Vector2.INF,mulch:bool=false) -> void:
    annual=not card.perennial
    origin=now
    season_end=now+365*DAY
    initial_age=maxi(card.levels[stage],raised_age)
    if garden:
        multiplier=garden.rules.speed(card.is_tree,card.perennial)*(1.+.1*garden.rules.help_count)
        wind_factor=garden.rules.wind()
    var wind_screen:=1.
    var health:=1.
    if garden and index>=0:
        initial_age=garden.ages[index]
        health=garden.vigour[index]
        multiplier=garden.rate(index)*.1
        season_end=garden.planted_at[index]+365*DAY
    first=card.stage_at(initial_age)
    # X uses only the calendar, starting age and scenario pace. Z also
    # takes local neighbours into account at the actual planting point.
    var ideal_speed:=garden.rules.speed(card.is_tree,card.perennial) if garden else 1
    if garden:multiplier*=1.+.01*garden.rules.values[garden.rules.WILDLIFE]*garden.web.effect(card.id,first,card.is_tree)
    if garden:
        # The forecast freezes current neighbours for this quick preview.
        # A time trial, by contrast, lets canopies actually close.
        if not where.is_finite():where=garden.sites[index] if index>=0 else G.V.position_of(i)
        local_farm=garden
        planted=where
        boundary=garden.margin(where,index)
        var shelter:=garden.shelter_at(where,card,first,index)
        var holding:=water.patch.holding
        wind_screen=shelter.factor(water.climate.at(now,water.weather_seed).wind)
        if holding.contains(i):wind_screen*=garden.screen(holding.cover)
        wind_factor*=wind_screen
        if card.id=="climbing_bean" and garden.support(where)>=0:multiplier*=1.10
        var near:=garden.profile(card,where,index,false)
        multiplier*=1.+.01*near.change
        # Freeze present blooms and measured flight for the pod interval.
        # Live play resamples weather and neighbours through the season.
        if first<=3:flower_help=garden.visits(near.flowers!="",3,now)
    phase_start=card.phase(initial_age)
    var site:=water.patch
    var drain:=water.intake(i)
    var potential:=site.potential(i,drain,card)
    if garden:
        # A proposed compost application must not mutate the real bed.
        var food:=garden.soil.factor(i,card.id)
        if mulch and index<0 and water.treatment[i]!=site.MULCH and food<1.:
            var sample:=G.Zone.new()
            sample.available[i]=garden.soil.at(i)
            sample.feed(i)
            food=sample.factor(i,card.id)
        potential*=food
    treatment=water.treatment[i] if water.farming else 0
    if mulch and index<0:treatment=site.MULCH
    bed_name=site.bed_name(i,treatment)
    young_rate=site.bed_rate(i,treatment,card,true)
    settled_rate=site.bed_rate(i,treatment,card,false)
    location="%s  ·  %s  ·  %s"%[site.texture(i),site.light(i),site.breeze(i) if wind_screen>.94 else "Wind −%d%%"%roundi(100.*(1.-wind_screen))]
    roots="Roots %.1f mm  ·  %s drainage"%[water.absorbed[i]*.001,site.drain_label(drain).to_lower()]
    var current:=water.climate.at(now,water.weather_seed)
    if index>=0 and garden.frost[index]>0:advice="Frost injury  ·  waiting for warmth"
    elif current.temp<Climate.threshold(card.season):advice="Frost risk  ·  shelter tender leaves"
    elif current.temp<=0.:advice="Frost  ·  growth on hold"
    elif water.surface[i]>card.maximum:advice="Standing water  ·  let it drain"
    elif water.absorbed[i]<card.minimum:advice="Dry roots  ·  water or wait for rain"
    elif S.factor(card.season,now)==0:advice="Cold spell  ·  growth on hold"
    elif drain<80:advice="Slow drainage  ·  try a raised spot"
    elif site.sun[i]<.62:advice="Shade  ·  compare a brighter site"
    elif site.wind[i]*wind_screen>.65:advice="Wind  ·  look for shelter"
    else:advice="Roots moist  ·  watch for dry spells"
    # Integrate the two root phases once, in equivalent growth ticks.
    # Later steps can skip whole months without charging the stronger
    # seedling penalty to a mature transplant, or repeating flower help.
    var cumulative:=0.
    for k:int in 6:
        best.append(S.target(card.season,now,ceili(float(maxi(0,card.levels[k]-initial_age))/ideal_speed)))
        if k>first:
            var need:=card.levels[k]-maxi(card.levels[k-1],initial_age)
            cumulative+=need/((young_rate if k<=2 else settled_rate)*(flower_help if k==4 else 1.))
        budget.append(ceili(cumulative))
    early=project(water,i,card,potential,1)
    late=project(water,i,card,potential,-1)
    lean=site.wind[i]*wind_screen*.14
    var start_water:=site.moisture(water.absorbed[i],water.surface[i],card)
    for k:int in 6:
        # An early shortage has a greater effect on shoots than on the final plant.
        var stress:=(1.-start_water)*.11/maxf(1.,k-first)
        var projected:=site.stature(potential*(1.-stress)*(young_rate if k<=2 else lerpf(young_rate,settled_rate,.72)))
        var grown:=float(initial_age)/maxi(1,card.levels[k]) if index>=0 else 0.
        sizes.append(lerpf(projected,health,clampf(grown,0.,1.)))
        if at_risk(k) and (early[k]<0 or early[k]>season_end):
            last_viable=maxf(phase_start,minf(last_viable,k-.55))

func at_risk(k:int) -> bool:
    return annual and k>first and (late[k]<0 or late[k]>season_end)

func size_at(phase:float) -> float:
    var a:=floori(phase)
    return lerpf(sizes[a],sizes[mini(a+1,5)],phase-a)

## Estimate the dates when a crop at this site could reach each of six stages. Start
## from local conditions and try a plausible season. Live plants use develop() in
## sim/garden.gd and can surprise the player.
func project(water:G.Field,i:int,card:G.Card,potential:float,scenario:int) -> PackedInt32Array:
    var result:=PackedInt32Array()
    result.resize(6)
    result.fill(origin)
    var k:=first+1
    var age:=0
    var t:=origin
    var soil:=water.absorbed[i]
    var pool:=water.surface[i]
    var drain:=water.intake(i)
    var rate:=minf(1.,potential*(1.+scenario*.107))*multiplier
    # Use current stores and calendar normals, never the future weather seed.
    # A colder, drier or windier start puts the late bound further out.
    var snow:=water.snow
    var shelter:=water.patch.holding.cover if water.patch.holding.contains(i) else 0
    var speed:=rate
    var steady:=0.
    for d:int in WINDOW:
        if k==6:return result
        var wet:=water.patch.moisture(soil,pool,card)
        if d>=WINDOW-14:steady+=wet/14.
        var temp:=Climate.normal(t)+scenario*3.
        var inside:=temp+(2. if shelter==2 else 0.)
        if shelter==1:inside-=maxf(0.,temp-20.)*.6
        speed=rate*Climate.growth(card.season,inside,water.patch.wind[i]*(23.-scenario*7.)*wind_factor,.4-scenario*.25)
        # Two representative observation windows avoid treating a
        # midnight planting as permanent night for the whole forecast.
        if local_farm and k>1 and card.id in G.Web.TENDER:
            var morning:=t-posmod(t,DAY)+660
            var day_effect:=local_farm.local_effect(planted,card.id,k-1,morning,water,inside+3.,boundary)
            var night_effect:=local_farm.local_effect(planted,card.id,k-1,morning+660,water,inside-3.,boundary)
            speed*=1.+.5*(day_effect+night_effect)
        var ticks:=floori(S.gain(card.season,t,DAY,10)*speed*wet)
        while k<6 and age+ticks>=budget[k]:
            result[k]=S.target(card.season,t,ceili((budget[k]-age)/(speed*wet)))
            k+=1
        age+=ticks
        t+=DAY
        var rain:=12200 if d%3==0 else 5900
        if scenario<0 and d%5 in [2,3]:rain=0
        if temp<=0.:
            snow+=rain
            rain=0
        else:
            var melt:=mini(snow,roundi(temp*1.6)*DAY)
            rain+=melt
            snow-=melt
        if shelter==2:rain=0
        var soak:=mini(pool+rain,drain*(144+scenario*12))
        var loss:=water.patch.evaporation(treatment,72*Climate.evaporation(temp,18.-scenario*5.,.5,.35))
        if shelter==1:loss=roundi(loss*.70)
        loss+=water.patch.demand(i,loss)
        soil=clampi(soil+soak-loss,0,24000)
        pool=0
    # Extend with a seasonal envelope. Dry or frozen weeks in the
    # starting window do not imply permanent drought through spring.
    steady=maxf(steady,.91 if scenario>0 else .67)
    rate*=.99 if scenario>0 else .86
    # Jump whole months for perennials, using the recent water response.
    # A missing upper bound means the poorer season has stalled.
    for j:int in range(k,6):
        result[j]=-1 if steady<.01 else S.target(card.season,t,ceili((budget[j]-age)/(rate*steady)))
    return result
