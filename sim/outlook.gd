extends RefCounted
## Distant, illustrative playback. Fixed pulses ensure that how often a
## player stops to look does not change the forecast.
const Walk:=preload("res://sim/walk.gd")
const V:=preload("res://sim/valley.gd")
const DAY:=1440
func weather_day(w:Walk,start:int) -> Vector2i:
    # A pin can start mid-hour. Split at actual weather boundaries. Include
    # frozen precipitation in storage until thaw, exactly as in live play.
    var f:=w.water
    var t:=start
    var total:=0
    var drying:=0
    while t<start+DAY:
        var n:=mini(start+DAY-t,60-posmod(t,60))
        var precip:=f.climate.hour_total(t,n,f.weather_seed,w.forced)
        var air:=f.climate.at(t,f.weather_seed)
        total+=f.liquid(precip,air.temp,n)
        drying+=air.drying*n
        t+=n
    return Vector2i(total,roundi(drying/20.))

func soil_day(w:Walk) -> void:
    var f:=w.water
    var weather:=weather_day(w,w.minute-DAY)
    var rain:=weather.x
    f.earth.weather(rain,weather.y)
    f.patch.root_map(w.garden)
    f.patch.holding.intercept(f.surface,rain)
    f.butt+=w.holding.fields.collect(f.surface,rain,f.BUTT_CAP-f.butt,w.minute-DAY)
    var roof_total:=rain*f.roof.size()
    var collected:=mini(f.BUTT_CAP-f.butt,roof_total)
    f.butt+=collected
    f.input_ml+=rain*V.COUNT
    f.surface[f.outlet]+=roof_total-collected
    for i:int in f.roof:f.surface[i]-=rain
    f.active=false
    f.flow.fill(0)
    f.target.fill(-1)
    # A daily soil bucket for each square metre. Drainage governs how
    # much of a shower enters the root zone. No invented minute fluxes.
    var exported:=0
    var vapour:=0
    var recharge:=0
    var stored:=0
    var room:=f.WELL_CAP-f.aquifer
    for i:int in V.COUNT:
        var available:=rain+f.surface[i]
        var soak:=mini(available,f.intake(i)*144)
        var soil:=soak+f.absorbed[i]
        var drying:=weather.y
        if w.holding.cover==1 and w.holding.contains(i):drying=roundi(drying*.70)
        if w.holding.groundcover.has(i):drying=roundi(drying*.85)
        var lost:=mini(soil,f.patch.evaporation(f.treatment[i],drying))
        if f.patch.roots[i]>0.:
            var draw:=mini(soil-lost,f.patch.demand(i,weather.y))
            f.earth.uptake+=draw
            lost+=draw
        soil-=lost
        var deep:=mini(maxi(soil-16000,0),room)
        room-=deep
        recharge+=deep
        f.harvest[i]+=deep
        soil-=deep
        exported+=available-soak+maxi(soil-24000,0)
        f.absorbed[i]=mini(soil,24000)
        stored+=f.absorbed[i]
        vapour+=lost
    f.surface.fill(0)
    f.aquifer+=recharge
    f.recharge+=recharge
    f.exported_ml+=exported
    f.stored_ml=stored
    f.vapour+=vapour

func step(w:Walk,minutes:int,age:int) -> void:
    # Orders keep minute resolution. Once Nell finishes, skip her idle time.
    var left:=minutes
    while left>0 and not w.orders.is_empty():
        w.crew()
        w.home.advance(w.minute+minutes-left,1,w.water.climate,w.water.weather_seed)
        left-=1
    if left>0:
        w.home.advance(w.minute+minutes-left,left,w.water.climate,w.water.weather_seed)
        w.pace_helper=Vector2.ZERO
        w.stamina=mini(100,w.stamina+left)
        w.common.recover(left)
    w.chores(w.minute,minutes)
    w.minute+=minutes
    w.water.tick+=minutes
    if age%DAY==0:
        var prior:=w.water.exported_ml
        soil_day(w)
        # Daily runoff is an estimate. Spread its visible wheel impulse over this hour.
        w.home.charge+=w.holding.generate(w.water.exported_ml-prior,w.minute,w.home.CAPACITY-w.home.charge)
    if age%60==0:w.garden.advance(w.water,w.minute-60,60)
    w.tick_rain=w.shower_at(w.minute)
    if w.flag>=0:w.flag_flow=0
