extends RefCounted
## Short, read-only estimate at one root zone. The range compares two
## plausible seasons, not a confidence interval. No farm RNG or timeline.
const G:=preload("res://sim/garden.gd")
const S:=G.Season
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

func _init(water:G.Field,i:int,card:G.Card,now:int,stage:int=0,garden:G=null,index:int=-1) -> void:
    annual=not card.perennial
    origin=now
    season_end=now+365*DAY
    initial_age=card.levels[stage]
    var health:=1.
    if garden and index>=0:
        initial_age=garden.ages[index]
        health=garden.vigour[index]
        multiplier=garden.rate(index)*.1
        season_end=garden.planted_at[index]+365*DAY
    first=card.stage_at(initial_age)
    phase_start=card.phase(initial_age)
    var site:=water.patch
    var drain:=water.drainage[i]
    var potential:=site.potential(i,drain,card)
    location="%s  ·  %s  ·  %s"%[site.texture(i),site.light(i),site.breeze(i)]
    roots="Roots %.1f mm  ·  %s drainage"%[water.absorbed[i]*.001,site.drain_label(drain).to_lower()]
    if water.surface[i]>card.maximum:advice="Standing water  ·  let it drain"
    elif water.absorbed[i]<card.minimum:advice="Dry roots  ·  water or wait for rain"
    elif S.factor(card.season,now)==0:advice="Cold spell  ·  growth on hold"
    elif drain<80:advice="Slow drainage  ·  try a raised spot"
    elif site.sun[i]<.62:advice="Shade  ·  compare a brighter site"
    elif site.wind[i]>.65:advice="Wind  ·  look for shelter"
    else:advice="Roots moist  ·  watch for dry spells"
    for k:int in 6:
        best.append(S.target(card.season,now,ceili(maxi(0,card.levels[k]-initial_age)/multiplier)))
    early=project(water,i,card,potential,1)
    late=project(water,i,card,potential,-1)
    lean=site.wind[i]*.14
    var start_water:=site.moisture(water.absorbed[i],water.surface[i],card)
    for k:int in 6:
        # An early shortage has a greater effect on shoots than on the final plant.
        var stress:=(1.-start_water)*.11/maxf(1.,k-first)
        var projected:=site.stature(potential*(1.-stress))
        var grown:=float(initial_age)/maxi(1,card.levels[k]) if index>=0 else 0.
        sizes.append(lerpf(projected,health,clampf(grown,0.,1.)))
        if at_risk(k) and (early[k]<0 or early[k]>season_end):
            last_viable=maxf(phase_start,minf(last_viable,k-.55))

func at_risk(k:int) -> bool:
    return annual and k>first and (late[k]<0 or late[k]>season_end)

func size_at(phase:float) -> float:
    var a:=floori(phase)
    return lerpf(sizes[a],sizes[mini(a+1,5)],phase-a)

func project(water:G.Field,i:int,card:G.Card,potential:float,scenario:int) -> PackedInt32Array:
    var result:=PackedInt32Array()
    result.resize(6)
    result.fill(origin)
    var k:=first+1
    var age:=initial_age
    var t:=origin
    var soil:=water.absorbed[i]
    var pool:=water.surface[i]
    var drain:=water.drainage[i]
    var rate:=minf(1.,potential*(1.+scenario*.107))*multiplier
    # Use today's water first. Alternate the valley's heavy and light
    # showers, varying capture and dry spells with the weather scenario.
    var steady:=0.
    for d:int in WINDOW:
        if k==6:return result
        var wet:=water.patch.moisture(soil,pool,card)
        if d>=WINDOW-14:steady+=wet/14.
        var ticks:=roundi(S.gain(card.season,t,DAY,10)*rate*wet)
        while k<6 and age+ticks>=card.levels[k]:
            result[k]=S.target(card.season,t,ceili((card.levels[k]-age)/(rate*wet)))
            k+=1
        age+=ticks
        t+=DAY
        var rain:=37147 if (d+floori(origin/float(DAY)))%2==0 else 18573
        if scenario<0 and d%9==5:rain=0
        var soak:=mini(pool+rain,drain*(144+scenario*12))
        soil=clampi(soil+soak-3240,0,24000)
        pool=0
    # Jump whole months for perennials, using the recent water response.
    # A missing upper bound means the poorer season has stalled.
    for j:int in range(k,6):
        result[j]=-1 if steady<.01 else S.target(card.season,t,ceili((card.levels[j]-age)/(rate*steady)))
    return result
