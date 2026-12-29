extends RefCounted
## A read-only view of the lane at a second of farm time. Nothing waits on
## an animation callback. Seeking directly to the handover is valid.
const W:=preload("res://sim/walk.gd")
const C:=W.Common
const V:=W.V
const SPAN:=43.
const GUEST:=Vector2(-4.88,29.48)
const NELL:=Vector2(-5.98,29.59)
const SILL:=Vector2(-6,30.68)
const HOME:Array[Vector2]=[V.MABEL,V.KIT]
const NAMES:Array[String]=["Mabel","Kit"]
var person:=-1
var crop:=0
var portions:=0 # Zero means a private swap, not the household's stock.
var moment:=0.
var slot:=-1
var words:=""
var speaker:=-1
var opacity:=0.
var at:=Vector2.ZERO
var hearing:=false
var at_gate:=PackedVector2Array([V.MABEL,V.KIT])
var together:=false

## Return the time of a private visit in seconds. Most farm code uses minutes, so the
## meeting can happen between ticks. A negative result means a quiet day.
static func tea_time(day:int)->int:
    # An early visit in a new game. Later calls drift between mid-morning
    # and teatime, with some quiet days. Missing one has no penalty.
    if day==0:return W.START*60+48
    if day%3==2:return -1
    return (day*1440+556+posmod(day*137,429))*60+22

## Work out who should be here right now. Reading the same moment twice must show the
## same basket and leave the barn unchanged.
func sample(w:W,fraction:float)->void:
    var b:=w.common
    person=-1
    speaker=-1
    words=""
    hearing=false
    together=false
    at_gate[0]=V.MABEL
    at_gate[1]=V.KIT
    if b.mode==C.OFF or not w.trade.rules.neighbours():return
    var now:=(w.minute+fraction)*60.
    # After the clock tick, rely on the receipt even if the just-arrived
    # food was collected or sold. Before it, test what is actually spare.
    if not b.receipt.is_empty() and absf(now-b.receipt[0]*60.)<=SPAN:
        read(b.receipt,now)
        return
    if b.mode!=C.AUTO:return
    var next:=b.invitation if b.invitation>=0 else w.day()*1440+420
    if next>w.minute and next*60.-now<=SPAN:
        # A last-minute change of reserve, an accepted order or taking
        # food off the shelf can still change which basket leaves.
        var expected:=b.expected(w.trade,next)
        if not expected.is_empty():
            read(expected,now)
            return
    var visit:=tea_time(w.day())
    if visit<0 or absf(now-visit)>SPAN:return
    if b.invitation>=0 and absf(b.invitation*60.-visit)<2.*SPAN:return
    slot=visit
    moment=now-visit
    person=posmod(w.day()+floori(w.day()/3.),2)
    portions=0
    crop=W.Trade.Garden.ids["apple" if person==0 else "carrot"]

func read(row:PackedInt32Array,now:float)->void:
    slot=row[0]*60
    moment=now-slot
    person=row[1]
    crop=row[2]
    portions=row[3]

# Only one person speaks at a time. Each thought has a quiet gap, with
# both heads visible during the actual transfer.
## Choose one nearby caption. moment is signed seconds from the handoff, so negative
## times are the greeting. The two speakers take turns with a little breathing room.
func dialogue(w:W)->void:
    if not together or moment< -10.5 or moment>=13.:return
    var line:=0 if moment< -5.6 else (1 if moment<0. else (2 if moment<5. else (3 if moment<9.5 else 4)))
    var begin:float=[-10.5,-5.6,1.2,5.,9.5][line]
    var end:float=[-5.9,-1.3,4.8,9.25,13.][line]
    if moment<begin or moment>end:return
    opacity=smoothstep(begin,begin+.22,moment)*(1.-smoothstep(end-.25,end,moment))
    speaker=person if line%2==0 else 2
    var food:=C.food_name(crop,absi(portions))
    var d:=w.day()
    var chat:Array[String]
    if portions<0:
        var ready:=C.food_name(w.common.parcel,1)
        # Before settlement the parcel has yet to be chosen. These last
        # two lines are only heard after the gift was actually recorded.
        chat=["What’s going spare, Nell?","I saved the "+food+" for you.","Oh, lovely. That’s tea sorted.","Bring the basket back when you’re passing.","Aye. I’ll put something in it."]
        if person==1:chat=["Morning, Nell. Pip’s looking hopeful.","The "+food+" came up well, Kit.","Ta. I’ll tell her gently.","I’ve saved her a scratch behind the ears.","That’ll do nicely."]
        if w.common.due>=0 and moment>5.:chat[4]="I’ll bring a little "+ready+" back." if ready in ["rosemary","wild garlic","water mint"] else "I’ll bring something from mine."
    elif portions>0:
        chat=["Brought you some "+food+", Nell.","And the basket! I’d forgotten that.","Kept it by the door for you.","Next time, stay for a brew.","You’ve twisted my arm."]
        if person==1:chat=["Mind the handle. I’ve mended it.","Is that "+food+" under there?","Straight out of our garden.","Tell Pip I’ve still got her ribbon.","She’ll be wanting it back!"]
    elif person==0:
        # Try changing just the last reply. Keep all five lines in order so the words
        # still match the two handovers. Rain can replace the opening line below.
        chat=["Windfalls, Nell. From my old cooker.","The one that leans over the wall?","Aye. Best side’s on the pavement.","Have some rosemary for your roast.","Ooh, that smells like Sundays."]
        if d%4==2:chat=["There’s a robin in my bean row.","Foreman, is he?","Inspects every forkful.","Pay him in worms, then.","He’s helping himself!"]
    else:
        chat=["A few carrots from our patch.","Have you left any for Pip?","She had the straight ones.","Take a bit of rosemary for the pot.","Ta. I’ll walk the long way back."]
        if d%4==3:chat=["That compost of yours is steaming.","You should see the cat on it.","Warmest seat in the parish.","And not a penny for heating.","I might join her."]
    if w.rain()>.05 and line==0 and portions>0:chat[0]="Kept the basket dry, Nell!"
    if w.rain()>.05 and line==0 and portions==0 and person==0:chat[0]="Wind shook my apple tree again, Nell."
    words=chat[line]
