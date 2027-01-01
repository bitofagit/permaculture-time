extends RefCounted
## Moor End's fictional maintenance book. A timing policy belongs to this
## club, not to every golf course. Neither a water bill nor a spray record
## is evidence of a particular chemical concentration in the beck.
const Course:=preload("res://sim/links.gd")
const Climate:=preload("res://sim/climate.gd")
const Season:=Climate.S
const DAY:=1440
const JUNE:=151
const SEPTEMBER:=243
const DAILY_MM:=4
const ZONES:=4
enum {GREEN,FAIRWAY,ROUGH,SAND}
const NAMES:Array[String]=["Putting green","Fairway","Rough","Bunker"]
const MONTHS:Array[String]=["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]
# Days after 1 January. Fictional purchases, not application advice.
const FEED:Array[int]=[91,119,147,175,203,231,259]
const WEED:Array[int]=[115,169,213]
const FUNGUS:Array[int]=[110,158,206,254]
static var area:Array[int]=[0,0,0,0]
var weather:=Climate.new()
var cached_day:=-999999
var seed_used:=0
var forced_used:=-1
var start_day:=0
var rain_mm:=0.
var dry:=false
var straw:=0.
var summer:=false
var archive:=false
var period:=""
var fair_litres:=0
var green_litres:=0
var saved_percent:=0
var running:=false
var feed_day:=""
var weed_day:=""
var fungus_day:=""
var flush_risk:=false

static func zone(p:Vector2)->int:
    if not Course.on_grass(p) or p.x<102.:return -1
    if p.y< -146. and p.x>=134. and p.x<=172.:return -1
    if not Course.surface:Course.new().paint_turf()
    var pixel:=Course.surface.get_pixel(floori(p.x)-64,floori(p.y)+168)
    # Match the shader's order. A bunker cut through a green isn't watered.
    if pixel.b>.5:return SAND
    if pixel.g>.5:return GREEN
    if pixel.r>.5:return FAIRWAY
    return ROUGH

static func measure()->void:
    if area[GREEN]>0:return
    for z:int in range(-152,64):
        for x:int in range(96,int(Course.BOUNDS.end.x)):
            var k:=zone(Vector2(x+.5,z+.5))
            if k>=0:area[k]+=1

static func date(day:int)->String:
    day=posmod(day,365)
    for i:int in 12:
        if day<Season.DAYS[i]:return "%d %s"%[day+1,MONTHS[i]]
        day-=Season.DAYS[i]
    return ""

static func latest(days:Array[int],today:int)->int:
    for j:int in range(days.size()-1,-1,-1):
        if days[j]<=today:return days[j]
    return days[-1]-365

# Integrate only minutes inside a weather front. This private climate
# cache never changes the farm's clock, weather generator or water stocks.
func rainfall(day:int)->int:
    var midnight:=day*DAY
    weather.front(midnight,seed_used)
    var ml:=0
    if weather.intensity>0:
        for j:int in weather.duration:
            ml+=Climate.pulse(j,weather.duration,weather.intensity)
    # A manually called storm overlaps a natural one by taking the maximum.
    if forced_used>=0 and forced_used<midnight+DAY and forced_used+144>midnight:
        for t:int in range(maxi(forced_used,midnight),mini(forced_used+144,midnight+DAY)):
            ml+=weather.precip(t,seed_used,forced_used)-weather.precip(t,seed_used)
    return ml

func update(minute:int,weather_seed:int,forced:int)->void:
    var day:=floori(minute/1440.)
    var today:=Season.day_of_year(minute)
    summer=today>=JUNE and today<SEPTEMBER
    var clock:=posmod(minute,DAY)
    running=summer and clock>=360 and clock<540
    if day==cached_day and weather_seed==seed_used and forced==forced_used:return
    cached_day=day
    seed_used=weather_seed
    forced_used=forced
    measure()
    # 1 mm over 1 square metre is 1 litre. Count each pixel only once.
    green_litres=area[GREEN]*7*DAILY_MM
    fair_litres=area[FAIRWAY]*7*DAILY_MM
    saved_percent=roundi(100.*fair_litres/(green_litres+fair_litres))
    feed_day=date(latest(FEED,today))
    weed_day=date(latest(WEED,today))
    fungus_day=date(latest(FUNGUS,today))
    # Compare complete days. Early June and the rest of the year show a
    # clearly dated extract from the most recent completed summer instead.
    archive=not summer or today<JUNE+7
    var jan:=day-today
    if archive and today<SEPTEMBER:jan-=365
    start_day=jan+JUNE if archive else day-7
    var sum:=0
    var totals:Array[int]=[]
    for j:int in 7:
        totals.append(rainfall(start_day+j))
        sum+=totals[j]
    # Ground colour always follows recent rain, even if the player is
    # reading last year's ledger during the first week of June.
    var recent:=sum
    if archive and summer:
        recent=0
        for j:int in 7:recent+=rainfall(day-7+j)
    straw=1.-smoothstep(3500.,14800.,recent) if summer else 0.
    if archive:
        var rolling:=sum
        for end:int in range(jan+JUNE+7,jan+SEPTEMBER):
            var i:=posmod(end-jan-JUNE,7)
            rolling-=totals[i]
            totals[i]=rainfall(end)
            rolling+=totals[i]
            if rolling<sum:
                sum=rolling
                start_day=end-6
    rain_mm=sum*.001
    dry=rain_mm<10.
    period=date(start_day+Season.START_DAY)+" – "+date(start_day+6+Season.START_DAY)
    # A warning about transport, never a measured pollution result.
    flush_risk=today-latest(FEED,today)<6 and (summer or rainfall(day-1)>9000)

static func litres(n:int)->String:
    var s:=str(n)
    var k:=s.length()-3
    while k>0:
        s=s.insert(k,",")
        k-=3
    return s+" L"

func chemical(k:int)->String:
    match k:
        GREEN:return "Fungicide "+fungus_day+"  ·  Nitrogen "+feed_day
        FAIRWAY:return "Weedkiller "+weed_day+"  ·  Nitrogen "+feed_day
        SAND:return "Sand   ·   no spray or irrigation"
        _:return "No spray   ·   rain only"

func water_bill()->String:
    return litres(green_litres+fair_litres)+" pumped"

func advice(k:int)->String:
    if k==SAND:return "Watch where water runs off the lip."
    if k==ROUGH:return "Leave a strip for clover and bees."
    if flush_risk:return "Runoff could carry fresh feed away."
    if k==GREEN:return "Check soil moisture before watering."
    return "Let the fairways go tawny in summer."
