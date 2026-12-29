extends RefCounted
## One farm-scale observation per calendar day. The five scores index
## activity (0..100), never head counts. Flight, browsing and feeding are
## deliberately gentle. Coefficients are game tuning, not field measurements.
const S:=preload("res://sim/season.gd")
enum { DAY, POLLEN, SAP, BEETLE, BIRD, ROE, BLOOM, HOSTS, COVER, TIPS, EATEN, WIDTH }
const KEEP:=14
const CROPS:=["apple","damson","gooseberry","blackcurrant","alpine_strawberry","bramble","broad_bean","squash"]
const HERBS:=["white_clover","comfrey_b14","rosemary","heather","water_mint","dandelion"]
const TENDER:=["broad_bean","climbing_bean","lettuce","winter_cabbage","blackcurrant","apple","potato"]
const HEADINGS:Array[String]=["Pollinators","Aphids","Ladybirds","Feeding birds","Roe deer"]
var history:=PackedInt32Array()
var today:=PackedInt32Array([-1,0,12,4,18,12,0,0,0,0,0])

static func flowers(id:String,phase:int,month:int)->bool:
    # Mature woody crops have a separate seasonal blossom window. Their
    # stored age does not cycle back to stage three after fruit is picked.
    if id in ["apple","damson","blackcurrant","gooseberry"]:return phase>=4 and month in [3,4]
    if id in ["bramble","alpine_strawberry"]:return phase>=3 and month in [4,5,6,7]
    if id in HERBS:return phase>=3 and month>=3 and month<=8
    return id in CROPS and phase==3 and month>=2 and month<=8

## Build one day's wildlife scores. Several views can ask for the survey on the same
## day. The guard below stops each extra look from advancing the food web again.
func survey(day:int,temp:float,gust:float,bloom:int,hosts:int,cover:int,tips:int)->void:
    if day==today[DAY]:return
    var warmth:=clampf((temp-4.)/13.,0.,1.)
    var flight:=warmth*clampf(1.2-gust/55.,.15,1.)
    var pollen:=roundi(flight*minf(100.,24.+bloom*17.))
    # Yesterday's aphids draw in today's beetles. Keep a small wild margin
    # even on an empty farm. Predation removes pressure, never entire species.
    var beetle:=roundi(lerpf(today[BEETLE],warmth*(4.+today[SAP]*1.03+bloom*2.),.39))
    var bird:=roundi(lerpf(today[BIRD],14.+cover*8.+today[SAP]*.61,.32))
    var roe:=roundi(lerpf(today[ROE],9.+tips*14.+cover*2.5,.33))
    var potential:=roundi(lerpf(today[SAP],warmth*(15.+hosts*19.),.38))
    var eaten:=mini(potential,roundi((beetle*.19+bird*.086)*warmth))
    today=PackedInt32Array([day,pollen,potential-eaten,beetle,bird,roe,bloom,hosts,cover,tips,eaten])
    for i:int in range(1,WIDTH):today[i]=clampi(today[i],0,100)
    if history.size()>=WIDTH*KEEP:history=history.slice(WIDTH)
    history.append_array(today)

## Return the signed effect on this crop at this stage. Follow TENDER for feeding
## damage or CROPS for a flowering benefit. An insect score is a clue about activity.
func effect(id:String,phase:int,tree:bool)->int:
    if phase<=0 or phase>=5:return 0
    var points:=0
    if id in TENDER:points-=roundi(today[SAP]*.15)
    if tree and phase<=3:points-=roundi(today[ROE]*.12)
    # During flowering, flight helps progress towards fruit set. Keep the
    # base harvest, moisture gate, frost and dormancy rules independent.
    if id in CROPS and flowers(id,phase,S.month(today[DAY]*S.DAY)):
        points+=roundi(today[POLLEN]*.14)
    return points

static func valid(raw:Variant,day:int)->bool:
    if not raw is PackedInt32Array:return false
    var data:PackedInt32Array=raw
    if data.is_empty() or data.size()%WIDTH or data.size()>KEEP*WIDTH:return false
    for i:int in data.size():
        if i%WIDTH==DAY:
            if data[i]<0 or data[i]>day or (i>0 and data[i]<=data[i-WIDTH]):return false
        elif data[i]<0 or data[i]>100:return false
    return true

func restore(data:PackedInt32Array)->void:
    history=data.duplicate()
    today=history.slice(history.size()-WIDTH)
