extends SceneTree
const W:=preload("res://sim/walk.gd")
const V:=W.V
const G:=preload("res://sim/garden.gd")
const Outlook:=preload("res://sim/outlook.gd")
const Timeline:=preload("res://sim/timeline.gd")
const DAY:=1440
var failed:=false
var count:=0

func check(ok:bool,label:String) -> void:
    if not ok:
        failed=true
        printerr("FAIL ",label)
    count+=1

func _initialize() -> void:
    var w:=W.new()
    var climate:=w.water.climate
    var seed_value:=w.water.weather_seed
    var winter:=climate.at(95*DAY+720,seed_value)
    var summer:=climate.at(265*DAY+720,seed_value)
    check(winter.day_length<8. and summer.day_length>16. and winter.temp<summer.temp,"short winter days")
    check(winter.drying<summer.drying and climate.evaporation(18.,32.,.2,.8)>climate.evaporation(18.,4.,.2,.8),"cold slows evaporation and wind increases it")
    var store:=w.snapshot()
    var frozen_day:=-1
    var last:=Vector2.ZERO
    var swings:=0
    var snowy:=0
    for h:int in 365*24:
        var time:=h*60
        var air:=climate.at(time,seed_value)
        if air.temp< -5. and frozen_day<0:frozen_day=time
        if air.wind.distance_to(last)>1.:swings+=1
        last=air.wind
        check(air.cloud>=0. and air.cloud<=1. and air.speed<=air.gust and air.wind.is_finite(),"air")
        if air.temp<0. and climate.precip(time,seed_value)>0:snowy+=1
    check(frozen_day>=0 and snowy>0 and swings>1500,"winter precipitation and variable wind")
    check(w.snapshot()==store,"weather readout is side-effect free")
    var f:=w.water
    var ice:=f.liquid(2030,-1.,1)
    check(ice==0 and f.snow==2030 and f.balance_error()==0,"frozen water retained")
    var runoff:=f.liquid(0,8.,1)
    f.advance(runoff)
    check(runoff>0 and f.snow<2030 and f.stored_ml>0 and f.balance_error()==0,"thaw enters field once")
    w.restore(store)
    var bed:=G.new(false)
    var patch:=V.cell(Vector2(11.,19.))
    f.absorbed[patch]=12000
    bed.plant(G.ids["tomato"],V.position_of(patch),2)
    var old:=bed.ages[0]
    bed.advance(f,frozen_day,60)
    check(bed.ages[0]==old and bed.frost[0]==60,"frost arrest and injury")
    bed.advance(f,265*DAY+720,180)
    check(bed.ages[0]>old and bed.frost[0]==0,"warm recovery")
    w.restore(store)
    var forecast:=Outlook.new()
    var totals:=0
    var hour:=W.START
    for d:int in 366:
        for m:int in DAY:totals+=w.shower_at(hour+m)
        hour+=DAY
        w.minute=hour
        forecast.soil_day(w)
        check(f.input_ml==totals*V.COUNT and f.balance_error()==0,"day water "+str(d))
        if d<150 and f.snow>11000 and (d%7==0 or w.shower_at(hour+230)>0):
            print("WINTER ",d+1,"  ",W.stamp(hour+230),"  ",climate.at(hour+230,seed_value).temp,"  snow ",f.snow,"  rain ",w.shower_at(hour+230))
    print("YEAR ",totals*.001," mm   ",snowy," snowy hours  ",swings," wind changes")
    w.restore(store)
    var line:=Timeline.new(w)
    line.begin()
    line.days(110)
    while line.waiting:line.seek_step()
    var jan:=w.snapshot()
    line.seek(0.)
    while line.waiting:line.seek_step()
    line.seek(line.end)
    while line.waiting:line.seek_step()
    check(w.snapshot()==jan and w.water.balance_error()==0,"rewind restores snow and weather")
    print(count," climate checks passed" if not failed else " climate checks with failures")
    quit(2 if failed else 0)
