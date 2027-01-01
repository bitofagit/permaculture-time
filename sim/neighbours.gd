extends RefCounted
## The parish minutes are a little finite state machine. Only a visit in
## person puts a voice in the record. Looking at the book is always free.
## Keep speaker numbers stable. They are bits in a player's saved notebook.
enum {DAIRY,ORCHARD,PIGS,FOLD,BANK,FALLOW,VET,DOCTOR,LINT,GRAN,WOOD,MEETING,HOME}
const AT:Array[Vector2]=[Vector2(36,-426),Vector2(73,-426),Vector2(112,-426),
    Vector2(152,-426),Vector2(188,-426),Vector2(270,-421),
    Vector2(-195,-385),Vector2(-202,-380),Vector2(61,-414),
    Vector2(-324,-330),Vector2(-335,-350),Vector2(-198,-392),Vector2(-109,15)]
const PLACES:Array[String]=["Spindle Dairy","Pear Tree Croft","Rooting End","Whin Fold","Bare Bank","Last Acre",
    "The vet","The doctor","Badger walk","Gran’s kitchen","Birch Wood","Chapel steps","Mossbeck byre"]
const WHO:Array[String]=["Len • dairy farmer","Rani • forest gardener","Joe • pig keeper","Kit • shepherd",
    "Fay • tenant farmer","Asha • last tenant","Mo • farm vet","Dr Ellis • village GP",
    "Professor Lint","Gran • Red Shawl Cottage","Robin • reserve warden","Edie • chair","Kit’s yard book"]
const VOICES:Array[String]=[
    "I know each cow by her nose. Now we’ve got bovine TB. They want my name on a badger cull. I’m sorely tempted. Look at that queue in the shed, though. That’s a lot of noses in one place.",
    "We leave a few windfalls under the pears. A strip of long grass joins our hedges to the wood. Come back at dusk and you’ll see who uses it.",
    "See that bare patch? Pigs root with their snouts. Lovely if you wanted a seedbed. Less lovely if it rains and half your field ends up on the road. I left them here too long.",
    "I move the ewes on while there’s still something green underfoot. The next field has to last them. So does the fence. I’d like to know what happens to my lambs under this wolf plan.",
    "That brown stripe was topsoil. Two harvests paid my rent. Then the water took the good stuff. We could sow a cover crop if someone lent us the drill.",
    "The old tenancy’s up. You can buy the land, but what about the folk who worked it? I’d take paid work planting a wood if we kept a patch for grazing.",
    "I’m against this cull. Look at all those cows pressed nose to nose at one rail. That crowding gives TB a chance to spread between cattle. We can fix that. I’ll help Len open the second yard and keep testing.",
    "Cattle and badgers can pass TB to each other. We don’t know how it got to Spindle. What we do know is that Mo’s got a plan for that crowded shed. Len could do with a hand.",
    "Those five little toes! Badgers dig for worms, eat fruit and sometimes prey on hedgehogs. Changing one population can affect others. Keep the sett quiet. A footprint can’t diagnose disease.",
    "They’ve drawn a wolf on a map and coloured my lane green. That’s where I walk home after choir. Little Red Riding Hood was my bedtime story. Ask me before you put it outside my kitchen.",
    "See those nipped shoots beside the tall ones in the guard? Deer browse young trees. A predator could change where deer feed and what survives. That’s a possible trophic cascade. Rain and soil matter too.",
    "Nobody’s going home with a matching pan lid until we’ve heard both sides. Pull up a chair.",
    "Three of our cattle are staying here while we mend the roof at Whin Fold. Your dad’s dairy bell is still upstairs. The sheep have the next close. Mind the pigs behind the wooden gate."]
const REQUIRED:=(1<<DAIRY)|(1<<VET)|(1<<DOCTOR)|(1<<LINT)
const LATER:=(1<<GRAN)|(1<<WOOD)|(1<<FOLD)|(1<<FALLOW)
# Each field observation has a durable address. Before and after
# photographs of the same feeding yard must not overwrite one another.
const OBSERVATIONS:=10
static func patch(p:Vector2)->int:
    if p.y> -330. or p.y< -432.:return -1
    if p.distance_squared_to(AT[WOOD]+Vector2(0,-5))<43.:return 8
    if p.distance_squared_to(AT[LINT])<19.:return 7
    if p.x<25.:return -1
    for k:int in 6:
        var d:=p-AT[k]
        if d.x>1.5 and d.x<11.3 and d.y>0. and d.y<13.:return k
    return -1

func observation(p:Vector2)->int:
    var k:=patch(p)
    if k==DAIRY and badgers:return 6
    if k==8 and future:return 9
    return k

func clues(k:int,life:bool,day:int)->Array[String]:
    match k:
        0:return ["Spindle Dairy","8 cows   /   1 feed rail","Close contact in the queue" if life else "Mo wants a second yard"]
        1:return ["Pear Tree Croft","Windfalls in long grass","Food for nocturnal visitors" if life else "The hedge links two fields"]
        2:return ["Rooting End","Exposed soil after rooting","Pigs turned the sward" if life else "Rain could carry soil away"]
        3:return ["Whin Fold","Grass left after grazing","Rest lets leaves recover"]
        4:
            if helped:return ["Bare Bank","Living cover sown","Roots hold the surface"]
            return ["Bare Bank","Bare furrows on a slope","Fay could use a drill"]
        5:return ["Last Acre","Young scrub on idle land","Who will tend this place?"]
        6:return ["Spindle Dairy","8 cows   /   2 feed rails","More room between cows" if life else "Herd testing continues"]
        7:return ["Badger walk","Five toes in the earth","Follow the windfalls" if life else "Tracks alone cannot show TB"]
        8,9:
            var count:=1 if future==2 and day-started>=14 else 3
            return ["Birch Wood","%d deer   /   12 saplings"%count,"Compare the nipped tips" if not future else "Check the new growth"]
    return []

var visits:=0
var replies:=0
var badgers:=0
var agreed:=-1
var future:=0
var started:=-1
var muck_day:=-1
var meals:=0
var helped:=0

static func near(p:Vector2)->int:
    var best:=3.18*3.18
    var hit:=-1
    for i:int in AT.size():
        var d:=AT[i].distance_squared_to(p)
        if d<best:
            best=d
            hit=i
    return hit

static func arrival(i:int)->Vector2:
    return AT[i]+Vector2(0,-2.28 if i<6 else 2.28)

func second(day:int)->bool:return badgers!=0 and day>agreed
func heard(i:int)->bool:return bool(visits&(1<<i))
func need(day:int)->int:
    if future or (badgers and not second(day)):return -1
    var mask:=LATER if badgers else REQUIRED
    for i:int in AT.size():
        if (mask&(1<<i)) and not ((replies if badgers else visits)&(1<<i)):return i
    return MEETING

func visit(i:int,day:int)->void:
    if i<0 or i>=AT.size():return
    visits|=1<<i
    if second(day):replies|=(1<<i)&LATER

func title(day:int)->String:
    return "Gran and the wolf" if second(day) else "Five toes in the mud"

func next_step(day:int)->String:
    if future:return "Revisit Birch Wood to see the changes."
    var i:=need(day)
    if i<0:return "A letter for Gran arrives tomorrow."
    if i==MEETING:return "Meet Edie beside the chapel to decide."
    return "Next stop    /    "+PLACES[i]

func voice(i:int,day:int)->String:
    if i==MEETING:
        if future:return outcome(day)
        if badgers and not second(day):return "Len has withdrawn his support. The contractor has collected the unused cages. There’s a letter coming for your gran tomorrow."
        if need(day)!=MEETING:return VOICES[i]+"  "+next_step(day)
        if not badgers:return "Mo’s got Len to unlock the spare yard. “Give the cows more room and leave those badgers be,” she says. Len will withdraw the cull proposal if we help. Which job will you take?"
        return "Two idle farms are up for sale to the UN fund. Volunteers want wolves back on the moor. Gran wants a say. What should we put in the minutes?"
    if i==VET and badgers:
        if badgers==1:return "There’s your timber in the second rail. See how the cows can spread out? The badgers are still here. I’ll be back to review the herd with Len."
        return "We’ve opened the yard and booked a wildlife vaccination team with the village fund. There goes a badger under the pears. That’s a sight worth keeping."
    if i==DAIRY and badgers:
        return "No cull here. I rang the contractor myself. Look at that second yard! Mo’s still helping us with herd testing. Thank you for staying to wash the mugs."
    if i==GRAN and future:
        return ["","I can live with a study. I want those meetings here, with a chair for every shepherd.","That stew fed half the choir. I’ll have another word with the ranger when the next count comes in.","You kept my lane open. I’ve got a box of tree guards in the scullery if you’ll take them down."][future]
    if i==WOOD and future:return outcome(day)
    if i==BANK and helped:return "The drill did the rounds. We’ve green leaves when we used to have bare ground. Next rain, let’s check the ditch."
    if i==GRAN:
        if not second(day):return "Hang that coat by the stove. They’re talking about a land offer up on the moor. If I hear anything you’ll be the first to know."
        return "The UN land offer has arrived. "+VOICES[i]
    if i==FALLOW and future:return "We took the offer on empty land. The working farms still belong to the families. I’ve a job counting shoots now."
    return VOICES[i]

func outcome(day:int)->String:
    var text:String=["","The village asked for a feasibility study. No wolves have been released. Gran and Kit sit on the panel. Browsing continues while they count deer.",
        "Rangers are managing deer numbers. There’s venison for the village kitchen. Keep checking the shoots for signs of recovery.",
        "We put guards around young birches. Deer still range on the open ground. The protected shoots have a head start, but the guards will need tending."][future]
    return text+"   Day %d of the woodland watch."%maxi(0,day-started)

## These are illustrative game outcomes. No disease transmission or
## predator population is being estimated. Compute the wood from elapsed
## days so that long forecasts don't allocate an object per day per deer.
func sapling(day:int,protected:bool)->float:
    if not future:return .79 if protected else .33
    var weeks:=clampf((day-started)/112.,0.,1.)
    var gain:=.62 if protected else (.47 if future==2 else .06)
    if future==3 and protected:gain=.87
    return (.79 if protected else .33)+gain*weeks

func vote(option:int,day:int)->bool:
    if need(day)!=MEETING:return false
    if not badgers:
        if option not in [1,2]:return false
        badgers=option
        agreed=day
        # Early visits stay in the book. Ask for a fresh response
        # after Gran has received the letter.
        replies=0
    else:
        if option not in [1,2,3]:return false
        future=option
        started=day
        if option==2:meals=3
    return true

func pack()->PackedInt32Array:
    var saved:=PackedInt32Array([visits,badgers,agreed,future,started,muck_day,meals,helped,replies])
    if enrolled:saved.append(course)
    return saved

func restore(a:PackedInt32Array)->void:
    visits=a[0]
    badgers=a[1]
    agreed=a[2]
    future=a[3]
    started=a[4]
    muck_day=a[5]
    meals=a[6]
    helped=a[7]
    replies=a[8]
    enrolled=a.size()==10
    course=a[9] if enrolled else 0

static func valid(value:Variant,day:int)->bool:
    if not value is PackedInt32Array:return false
    var a:PackedInt32Array=value
    if a.size() not in [9,10] or a[0]<0 or a[0]>=1<<AT.size():return false
    if a.size()==10 and (not (a[0]&(1<<ORCHARD)) or a[9]<0 or a[9]>STATIONS.size()):return false
    if a[1] not in [0,1,2] or a[3] not in [0,1,2,3] or a[7] not in [0,1]:return false
    for i:int in [2,4,5]:
        if a[i]< -1 or a[i]>day:return false
    if (a[1]==0)!=(a[2]==-1) or (a[3]==0)!=(a[4]==-1):return false
    if a[1] and (a[0]&REQUIRED)!=REQUIRED:return false
    if a[8]!=(a[8]&a[0]&LATER) or (a[8] and (not a[1] or day<=a[2])):return false
    if a[3] and (not a[1] or a[4]<=a[2] or a[8]!=LATER):return false
    return a[6]>=0 and a[6]<=3 and (a[3]==2 or a[6]==0)

# Rani's teaching loop. All points are walking positions relative to her gate.
const STATIONS:Array[Vector2]=[Vector2(0,3.6),Vector2(4.4,3.3),Vector2(9,3.6),Vector2(9.1,9),Vector2(5,11.3),Vector2(.35,9)]
const LESSONS:Array[String]=["Observe","Soil","Water","Layers","Habitat","Harvest"]
const INTRO:="I’m Rani. My first herb bed was a lovely long walk from the kitchen. In the rain I never picked a thing. Come round my food forest and design a patch you’ll actually use."
const QUESTIONS:Array[String]=[
    "Stand under the arch. You’re fetching herbs in the rain and checking the hens twice a day. Where should the herbs go?",
    "Lift the mulch. Damp crumbs underneath, dry leaves on top. The green heap is packing down. What would you mix in?",
    "Look at the roof and the little pool. The barrel is full before the next storm. Where will the overflow go?",
    "See the light between the pear branches? I want another crop here and room to pick it. What fits below the currants?",
    "That old hedge shelters the blossom. I need poles and the birds need cover. How would you cut it over several winters?",
    "The neighbours want pears and I want next year’s crop. I have two baskets, bruised fruit and sound fruit. What’s the plan?"]
const FIRST:Array[String]=["By the far boundary","Dry leaves and shredded stems","Over the path by the door","Another row of tall pears","Take one section each winter","Store everything together"]
const SECOND:Array[String]=["Beside the path to the hens","Another heavy layer of wet grass","Into a planted hollow with a safe outlet","Alpine strawberries by the path","Cut the whole hedge at once","Share sound fruit and compost spoiled fruit"]
const RIGHT:Array[int]=[1,0,1,1,0,1]
const WHY:Array[String]=[
    "A daily trip does two jobs. Watch where you already walk before drawing a path. That’s how I plan my zones.",
    "The dry stems make air spaces. I put the heap a fork’s reach from the beds. A smaller load carried often beats one huge trip.",
    "Trace the overflow before building a store. Watch the next storm and check where the excess actually goes.",
    "Leave a gap in the canopy. Shrubs can catch side light and strawberries cover the soil. Keep a path to pick both.",
    "One section supplies poles while the rest shelters the crop. Leave undisturbed cover and check for active nests before work.",
    "That’s earth care, people care and fair shares at one table. Leave a little for wildlife too. Now draw a plan for your own gate."]
const TRY_AGAIN:Array[String]=[
    "Count the extra trips to the boundary on a wet morning. Could you combine two chores?",
    "Press a handful together. More wet grass will close the last air spaces. What could hold them open?",
    "Imagine carrying a full basket across that path in a downpour. Look for ground that can hold water.",
    "Stand under a full crown and look up. How much light would the currants lose to a second canopy?",
    "Where would the birds go in the first winter? Think about a harvest that moves along the hedge.",
    "A bruised pear won’t keep as long. Who could use the sound surplus today?"]
const PRACTICE:Array[String]=[
    "Press M at home. Pin the gate, then find where two daily journeys cross. Use that meeting point for a bed.",
    "Open F9 and find compost. Bring plant cuttings and bedding to the heap. Return the finished compost to a bed.",
    "Use G for goggles and 3 for hydration. Compare a ridge with a hollow after rain. Press T to try a forecast.",
    "Open K for Plants. Start beside the apple with one lower crop. Check its light in the goggles before adding more.",
    "At the tool shed press I for Cutting. Try a vertical cut on hazel. Leave the next clump standing for shelter.",
    "Pick a patch near home. Plan water, three heights of planting, a picking path and a share for someone else. Revisit it after rain."]
var enrolled:=false
var course:=0

static func stop_at(p:Vector2)->int:
    for i:int in STATIONS.size():
        if p.distance_squared_to(AT[ORCHARD]+STATIONS[i])<2.05*2.05:return i
    return -1

func answer(p:Vector2,i:int,choice:int)->bool:
    if not enrolled or i!=course or stop_at(p)!=i or i<0 or i>=LESSONS.size():return false
    if choice!=RIGHT[i]:return false
    course+=1
    return true
