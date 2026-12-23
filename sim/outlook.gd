extends RefCounted
## Distant, illustrative playback. Fixed pulses ensure that how often a
## player stops to look does not change the forecast.
const Walk:=preload("res://sim/walk.gd")
const V:=preload("res://sim/valley.gd")
const DAY:=1440
var rain_totals:Dictionary[int,int]={}

func rain_for_day(w:Walk,start:int) -> int:
    var key:=posmod(start-Walk.STORM,DAY*2)
    var extra:=w.forced>=0 and start<=w.forced+144 and start+DAY>w.forced
    if not extra and rain_totals.has(key):return rain_totals[key]
    var total:=0
    for i:int in DAY:total+=w.shower_at(start+i)
    if not extra:rain_totals[key]=total
    return total

func soil_day(w:Walk) -> void:
    var f:=w.water
    var rain:=rain_for_day(w,w.minute-DAY)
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
        var soak:=mini(available,f.drainage[i]*144)
        var soil:=soak+f.absorbed[i]
        var lost:=mini(soil,3240)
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
        left-=1
    if left>0:
        w.pace_helper=Vector2.ZERO
        w.stamina=mini(100,w.stamina+left)
    w.minute+=minutes
    w.water.tick+=minutes
    if age%DAY==0:soil_day(w)
    if age%60==0:w.garden.advance(w.water,w.minute-60,60)
    w.tick_rain=w.shower_at(w.minute)
    if w.flag>=0:w.flag_flow=0
