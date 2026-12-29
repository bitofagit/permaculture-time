extends RefCounted
## Fictional upland weather. Calendar time and the farm seed determine the
## air mass. No random generator is advanced by looking ahead or rewinding.
const S:=preload("res://sim/season.gd")
const DAY:=1440
const DIRECTIONS:=["N","NE","E","SE","S","SW","W","NW"]
const SEASONS:=["Winter","Spring","Summer","Autumn"]

class Air:
    var temp:=0.
    var cloud:=0.
    var mist:=0.
    var drying:=0
    var speed:=0.
    var bearing:=0.
    var wind:=Vector2.ZERO
    var gust:=0.
    var day_length:=0.
    var autumn:=0.
    var winter:=0.
    var spring:=0.
    var growth:=Vector4.ZERO
    var season:=""
    func compass() -> String:
        return DIRECTIONS[posmod(roundi(bearing*4./PI),8)]
    func description(precip:float) -> String:
        if precip>0.:
            if temp<=0.:return "Snow"
            if temp<1.5:return "Sleet"
            if precip>.65:return "Downpour"
            return "Rain" if precip>.18 else "Drizzle"
        if mist>.55:return "Fog"
        if temp<=0.:return "Frost"
        if gust>40.:return "Gusty"
        return "Overcast" if cloud>.68 else ("Cloudy" if cloud>.38 else "Clear")

var cached_hour:=-99999
var cached_seed:=0
var current:=Air.new()
var front_day:=-99999
var front_seed:=0
var front_start:=0
var duration:=0
var intensity:=0

## Pick a repeatable number for one weather period. The seed identifies the farm's
## weather, the block identifies the period, and the channel separates one effect from
## another. Rewinding to the same inputs gives the same result.
static func roll(seed_value:int,block:int,channel:int) -> float:
    return float(posmod(hash(Vector3i(seed_value,block,channel)),65536))/65535.

## Blend nearby weather values gradually. smoothstep eases into and out of the change,
## then lerpf mixes the two numbers.
static func drift(seed_value:int,t:int,span:int,channel:int) -> float:
    var block:=floori(float(t)/span)
    var u:=smoothstep(0.,1.,float(posmod(t,span))/span)
    return lerpf(roll(seed_value,block,channel),roll(seed_value,block+1,channel),u)

static func daylight_hours(t:int) -> float:
    return 12.+4.36*cos((S.day_of_year(t)-171.)*TAU/365.)

static func normal(t:int) -> float:
    return 9.0+8.4*cos((S.day_of_year(t)-200.)*TAU/365.)

func front(t:int,seed_value:int) -> void:
    var day:=floori(float(t)/DAY)
    if day==front_day and front_seed==seed_value:return
    front_seed=seed_value
    front_day=day
    # The first demonstration shower remains at 09:00.
    if day==0:
        front_start=540
        duration=144
        intensity=315
        return
    var wet:=roll(seed_value,day,11)
    var cool:=1.-smoothstep(2.,18.,normal(t))
    front_start=day*DAY+75+roundi(1040.*roll(seed_value,day,12))
    duration=roundi(58.+151.*roll(seed_value,day,13))
    intensity=roundi(19.+139.*pow(roll(seed_value,day,14),1.5)) if wet<.53+cool*.23 else 0

static func pulse(age:int,length:int,peak:int) -> int:
    if age<0 or age>=length:return 0
    return mini(peak,mini(35+age*12,(length-age)*10))

func precip(t:int,seed_value:int,forced:int=-1) -> int:
    front(t,seed_value)
    var rain:=pulse(t-front_start,duration,intensity)
    if forced>=0:rain=maxi(rain,pulse(t-forced,144,315))
    return rain

func hour_total(t:int,minutes:int,seed_value:int,forced:int) -> int:
    front(t,seed_value)
    var outside:=intensity==0 or t+minutes<=front_start or t>=front_start+duration
    if outside and (forced<0 or t+minutes<=forced or t>=forced+144):return 0
    var total:=0
    for j:int in minutes:total+=precip(t+j,seed_value,forced)
    return total

## Return the air conditions for a farm hour. Many plants ask about the same hour, so
## we remember the last answer. Treat the returned object as shared.
func at(minute:int,seed_value:int) -> Air:
    var hour:=floori(minute/60.)
    if cached_hour==hour and cached_seed==seed_value:return current
    cached_hour=hour
    cached_seed=seed_value
    current=Air.new()
    var t:=hour*60+30
    front(t,seed_value)
    var a:=current
    var day:=S.day_of_year(t)
    var clock:=posmod(t,DAY)
    var noon:=cos((clock-870.)*TAU/DAY)
    var front_strength:=0.
    if intensity>0:
        front_strength=smoothstep(-180.,0.,t-front_start)*(1.-smoothstep(0.,155.,t-front_start-duration))
    var pressure:=drift(seed_value,t,660,22)
    a.cloud=clampf(.05+.72*pressure+.52*front_strength,0.,1.)
    a.temp=normal(t)+(drift(seed_value,t,2950,43)-.5)*10.+noon*(5.35-a.cloud*2.9)-1.4*front_strength
    a.speed=2.+drift(seed_value,t,530,45)*20.+front_strength*8.+pressure*4.
    a.bearing=deg_to_rad(225.+(drift(seed_value,t,1230,47)-.5)*286.)
    a.gust=a.speed*(1.1+.65*roll(seed_value,hour,53))
    # North is +Z and east is -X. Bearing is the direction wind comes from.
    a.wind=Vector2(sin(a.bearing),-cos(a.bearing))*a.speed
    a.mist=(1.-smoothstep(6.,17.,a.speed))*(1.-smoothstep(45.,220.,absf(clock-365.)))*(.45+.55*pressure)
    a.day_length=daylight_hours(t)
    a.drying=evaporation(a.temp,a.speed,a.cloud,maxf(0.,cos((clock-720.)*PI/(60.*a.day_length))))
    a.season=SEASONS[floori(((S.month(t)+1)%12)/3.)]
    # Scenery follows the calendar in either direction. Crops use Garden.
    a.growth=Vector4(
        smoothstep(75.,124.,day)*(1.-smoothstep(294.,334.,day)), # leaves
        smoothstep(96.,117.,day)*(1.-smoothstep(127.,151.,day)), # blossom
        smoothstep(198.,236.,day)*(1.-smoothstep(306.,349.,day)), # fruit
        smoothstep(86.,134.,day)*(1.-smoothstep(229.,285.,day))) # meadow
    a.autumn=smoothstep(239.,287.,day)*(1.-smoothstep(307.,345.,day))
    a.winter=1.-smoothstep(30.,94.,minf(day,365.-day))
    a.spring=smoothstep(41.,94.,day)*(1.-smoothstep(123.,170.,day))
    return a

# Illustrative root-zone loss per square metre and 20 minutes.
static func evaporation(temp:float,speed:float,cloud:float,sun:float) -> int:
    var warmth:=smoothstep(-3.,23.,temp)
    return roundi(3.+warmth*(16.+speed*.58+sun*(1.-cloud*.62)*49.))

# Game tolerances describe crop families, not hardiness recommendations.
static func threshold(group:String) -> float:
    match group:
        "warm":return 0.
        "bean":return -4.
        "cool":return -3.
        _:return -8.

static func growth(group:String,temp:float,wind:float,cloud:float) -> float:
    var warmth:=smoothstep(.0,7.,temp) if group!="warm" else smoothstep(5.,13.,temp)
    return warmth*(1.-.16*smoothstep(23.,32.,temp))*(1.-.19*smoothstep(14.,44.,wind))*(1.-.08*cloud)
