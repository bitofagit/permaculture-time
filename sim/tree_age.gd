extends RefCounted
## Established farm trees have an estimated age on the first 30 September.
## The values are game parameters, not surveyed dates or forestry predictions.
const Season:=preload("res://sim/season.gd")
const BASE_YEARS:Dictionary[String,int]={"apple":28,"ash":32,"poplar":17,"rowan":23,"fir":20}
const PACE:Dictionary[String,float]={
    "apple":.013,"ash":.021,"poplar":.032,"rowan":.017,"fir":.024,
    "hawthorn":.013,"damson":.015,"alder":.026,"willow":.031}
const YEAR:=365*Season.DAY

static func estimate(kind:String,p:Vector2,size:float) -> int:
    var variation:=.94+.06*sin(p.x*5.7+p.y*2.3)
    return maxi(1,roundi(BASE_YEARS[kind]*variation*clampf(size,.75,1.55)))

# Integral of one short growing season. Zero change in dormant months,
# independent of frame rate, playback speed or how often the player rewinds.
static func seasons(minute:int) -> float:
    var date:=floori(float(minute)/Season.DAY)+Season.START_DAY
    return floorf(date/365.)+smoothstep(75.,265.,posmod(date,365))-1.

static func breadth(kind:String,start_years:int,elapsed:float) -> float:
    # Keep the narrow habit of upright species. Forest age is an estimate.
    var age_ratio:=(start_years+maxf(0.,elapsed))/BASE_YEARS[kind]
    var young:=.91 if kind in ["fir","poplar"] else .78
    return lerpf(young,1.11,smoothstep(.48,1.63,age_ratio))

## Return a scale along each axis. A scale of one leaves the model alone. Compute
## directly from age so that visiting the fifth year once or growing through all five
## years produces the same size.
static func growth(kind:String,start_years:int,elapsed:float) -> Vector3:
    var t:=maxf(0.,elapsed)
    # f(t) = pace*t/(1 + k*t). Older trees begin more slowly and
    # f'(t) = pace/(1 + k*t)^2 gradually falls to zero. No Euler steps,
    # accumulated rounding error or unbounded expansion in long trials.
    var pace:=PACE[kind]/(1.+.021*start_years)
    var extension:=pace*t/(1.+.042*t)
    var width:=1.+extension*.73
    return Vector3(width,1.+extension,width)
