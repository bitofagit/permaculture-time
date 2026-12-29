extends RefCounted
## Kit's three grazing plots. All dates are whole farm days. A visit stores
## the grass LEFT on that day. Reading next week never advances the model.
const S:=preload("res://sim/season.gd")
const NAMES:Array[String]=["Clover Bank","High Lea","Rush End"]
const INK:Array[String]=["dc946e","f2cc76","8cd1c7"]
const INITIAL:Array[int]=[84,67,95]
const SAFE:=35
const FULL_SET:=7
var left:=PackedInt32Array(INITIAL)
var used:=PackedInt32Array([-1,-1,-1])
var soft:=PackedInt32Array([0,0,0])
var moves:=0
var circuit:=0
var rounds:=0
var last:=-1

func pack()->PackedInt32Array:
    return PackedInt32Array([left[0],left[1],left[2],used[0],used[1],used[2],
        soft[0],soft[1],soft[2],moves,circuit,rounds,last])

static func valid(raw:Variant,day:int)->bool:
    if not raw is PackedInt32Array:return false
    var a:PackedInt32Array=raw
    if a.size()!=13 or a[9]<1 or a[9]>day+1 or a[10]<0 or a[10]>=FULL_SET or a[11]<0 or a[11]*3>a[9] or a[12] not in [0,1,2]:return false
    var newest:=a[3+a[12]]
    if newest<0 or newest>day:return false
    var marks:=0
    for i:int in 3:
        var d:=a[3+i]
        if a[i]<0 or a[i]>100 or d< -1 or d>newest or a[6+i] not in [0,1]:return false
        if d<0:
            if a[i]!=INITIAL[i] or a[6+i]!=0 or a[10]&(1<<i):return false
        else:
            if a[i]>(62 if a[6+i] else 68):return false
            for j:int in i:
                if a[3+j]==d:return false
            marks+=1
    return marks<=a[9]

func restore(a:PackedInt32Array)->void:
    left=a.slice(0,3)
    used=a.slice(3,6)
    soft=a.slice(6,9)
    moves=a[9]
    circuit=a[10]
    rounds=a[11]
    last=a[12]

func available(day:int)->bool:return day>=0 and (last<0 or used[last]<day)

# The three coefficients and penalties are game rules, not measured yields.
# Integrate the shared growing calendar by day, even across a year jump.
static func rest(i:int,after:int,start:int,day:int,wet:bool)->int:
    if day<=start:return after
    if day-start>=365:return 100
    var lag:=(3 if wet else 0)+(3 if after<SAFE else 0)
    var days:=maxi(0,day-start-lag)
    var speed:int=[6,5,7][i]
    return mini(100,after+floori(S.gain("hardy",(start+lag)*1440,days*1440,speed)/14400.))

## Rebuild the grass cover from the last visit. Fields that have never been grazed use
## their starting cover. The rest calculation includes a wait after grazing on soft
## ground.
func cover(i:int,day:int)->int:
    if used[i]<0:return INITIAL[i]
    return rest(i,left[i],used[i],day,soft[i]!=0)

static func bite(wet:bool)->int:return 38 if wet else 32

func graze(i:int,day:int,wet:bool)->bool:
    if i<0 or i>2 or not available(day):return false
    left[i]=maxi(0,cover(i,day)-bite(wet))
    used[i]=day
    soft[i]=int(wet)
    moves+=1
    last=i
    if left[i]>=SAFE:
        circuit|=1<<i
        if circuit==FULL_SET:
            rounds+=1
            circuit=0
    return true
