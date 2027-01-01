extends RefCounted
## Display only. A scrub can choose a new date every frame. Use the
## garden's seasonal growth curve immediately while the weather, soil and
## edits are replayed separately. Never write a predicted age to a plant.
const G:=preload("res://sim/garden.gd")
const S:=G.Season
const YEAR:=365*S.DAY

# Prefix sums mean that even a jump of several years takes two lookups
# per season group. The last cell is one whole year's growing minutes.
var sums:Dictionary[String,PackedInt32Array]={}
var active:=false
var moved:=false
var target:=0
var anchor:=0
var origin:=0
var pin:Dictionary[Vector2,Vector3i]={}
var start:Dictionary[Vector2,Vector3i]={}
var span:Dictionary[String,int]={}
var prior:Dictionary[String,int]={}

func _init()->void:
    for group:String in S.RATES:
        var total:=0
        var prefix:=PackedInt32Array([0])
        for month:int in 12:
            var weight:int=S.RATES[group][month]
            for day:int in S.DAYS[month]:
                total+=weight*S.DAY
                prefix.append(total)
        sums[group]=prefix

func elapsed(group:String,at:int)->int:
    var date:=at+S.START_DAY*S.DAY
    var day:=S.day_of_year(at)
    var weights:=sums[group]
    return floori(float(date)/YEAR)*weights[365]+weights[day]+posmod(date,S.DAY)*S.factor(group,at)

func capture(g:G,into:Dictionary[Vector2,Vector3i])->void:
    into.clear()
    for i:int in g.sites.size():
        into[g.sites[i]]=Vector3i(g.kinds[i],g.planted_at[i],g.ages[i])

func begin(g:G,at:int)->void:
    clear()
    anchor=at
    capture(g,pin)

func clear()->void:
    stop()
    pin.clear()

func stop()->void:
    active=false
    moved=false
    start.clear()

func show(g:G,now:int,at:int)->void:
    if active and target==at:return
    if not active:
        origin=now
        capture(g,start)
    target=at
    moved=true
    active=true
    for group:String in sums:
        var initial:=elapsed(group,origin)
        span[group]=elapsed(group,target)-initial
        prior[group]=initial-elapsed(group,anchor)

func minute(actual:int)->int:
    return target if active else actual

func age(g:G,i:int,now:int)->int:
    if not active or target==now:return g.ages[i]
    if target<g.planted_at[i]:return -1
    var c:=g.card(i)
    var p:=g.sites[i]
    var estimate:=g.ages[i]
    # Jobs may add or replace a plant while the replay catches up.
    # Only use a recorded age for the very same planting.
    if start.has(p) and start[p].x==g.kinds[i] and start[p].y==g.planted_at[i]:
        var first:=start[p].z
        var steps:=span[c.season]
        if target<origin and pin.has(p) and pin[p].x==g.kinds[i] and pin[p].y==g.planted_at[i]:
            # If the real progress over this interval is known, rewind
            # through that amount, leaving dormant months flat.
            var base:=pin[p].z
            var fraction:=1.+float(steps)/maxi(1,prior[c.season])
            estimate=roundi(lerpf(base,first,clampf(fraction,0.,1.)))
            if target==anchor:estimate=base
        else:
            estimate=clampi(first+steps*g.rate(i),0,c.span())
    elif target>now:
        var gain:=elapsed(c.season,target)-elapsed(c.season,now)
        estimate=mini(c.span(),g.ages[i]+gain*g.rate(i))
    return estimate
