extends RefCounted
## Integer light/temperature proxy shared by the live model and the field guide.
## One fully active growing day is 1440 minutes at rate 10, season 10.
const DAY:=1440
const UNIT:=DAY*100
const START_DAY:=272
const DAYS:Array[int]=[31,28,31,30,31,30,31,31,30,31,30,31]
const RATES:Dictionary[String,Array]={
    "bean":[0,1,5,8,10,10,10,10,9,5,2,0],
    "cool":[1,2,5,8,10,10,10,10,10,7,3,1],
    "warm":[0,0,0,2,7,10,10,10,7,2,0,0],
    "woody":[0,0,3,8,10,10,10,10,8,4,0,0],
    "hardy":[0,1,5,8,10,10,10,10,9,6,2,0]
}

## The farm starts partway through a calendar year. Adding START_DAY lines the story
## up with the season. posmod wraps around after day 364.
static func day_of_year(minute:int) -> int:
    return posmod(floori(float(minute)/DAY)+START_DAY,365)

## Return a month index from 0 for January to 11 for December. The index can go
## straight into a twelve-entry table such as RATES.
static func month(minute:int) -> int:
    var day:=day_of_year(minute)
    for m:int in 12:
        if day<DAYS[m]:return m
        day-=DAYS[m]
    return 11

static func factor(group:String,minute:int) -> int:
    var speed:int=RATES[group][month(minute)]
    return speed

# Split at midnight so the 60-minute forecast agrees with minute playback
# even when a pin falls partway through the final hour of a month.
static func gain(group:String,start:int,minutes:int,rate:int) -> int:
    var total:=0
    while minutes>0:
        var step:=mini(minutes,DAY-posmod(start,DAY))
        total+=step*factor(group,start)*rate
        start+=step
        minutes-=step
    return total

# Jump whole months when predicting a date for the book or Z preview.
static func target(group:String,start:int,amount:int) -> int:
    var day:=day_of_year(start)
    var m:=month(start)
    for i:int in m:day-=DAYS[i]
    var time:=start
    while amount>0:
        var left:=(DAYS[m]-day)*DAY-posmod(time,DAY)
        var speed:int=RATES[group][m]
        if speed>0 and amount<=left*speed*10:
            return time+ceili(float(amount)/(speed*10))
        amount-=left*speed*10
        time+=left
        day=0
        m=(m+1)%12
    return time

# Meteorological seasons on the farm's non-leap Yorkshire calendar.
# Months are zero-based. Late winter has its own nudge, but no extra cue.
static func quarter(t:int)->int:return floori(((month(t)+1)%12)/3.)
const TASKS:Array[String]=[
    "Check log stores, mend the net and look for standing water after rain.",
    "Try a few broad beans under cover. Leave cold, sticky soil to drain.",
    "Compare a sheltered bean row with the open field. Keep an eye on frost.",
    "Sow a short lettuce row. Check moisture under mulch before watering.",
    "Check late frost before moving tender plants outside. Leave flowers for visitors.",
    "Inspect bean tips for aphids. Compare a flowering edge with an open one.",
    "Try shade netting over lettuce. Compare soil moisture outside the net.",
    "Make another small sowing of salad leaves. Watch the tank in dry weather.",
    "Keep roots in the soil. Try a patch of clover beside a harvested bed.",
    "Gather fallen leaves for the heap and take stock of stored food.",
    "Check runoff after storms. Plan a sheltered spot for a fruit tree.",
    "Feed the hearth, mend tools and mark wet ground before planning spring."
]
