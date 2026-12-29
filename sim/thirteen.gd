extends RefCounted
## Thimble End. All local coordinates are metres from the path junction.
## The camera faces down the page (-Z) on arrival, so negative X is left.
## Keep the indices stable. A bit in heard remembers each individual visit.
const CENTRE:=Vector2(-230,-457)
const GATE:=CENTRE+Vector2(0,22.85)
const RIVALS:="The Allotmenati"
enum {SAL,BERT,MINA,VERA,BOOK,STONE,SKEP,TAP}
const SITE:Array[Vector2]=[Vector2(-2.06,9),Vector2(2.06,9),Vector2(-2.06,1),Vector2(2.06,1),
    Vector2(-9.55,11.18),Vector2(-9.55,-8.75),Vector2(9.55,-8.75),Vector2(0,-11.35)]
const NAMES:Array[String]=["Sal","Bert","Mina","Vera","Potting ledger","Carved stone","Straw skep","The cistern"]
const MARKS:Array[String]=["Key","Spiral","Bee"]
const INSCRIPTIONS:Array[String]=["1941   /   Key","Before writing   /   Spiral","1286   /   Bee"]
const TEXT:Array[String]=[
    "We put a box of beans by the gate. Free to a good pan. Bert put a padlock on it. Says we’ve broken an oath older than the town. Look in the ledger by the gate.",
    "Those were the last of our Thimble End beans. Eat the lot and what do you sow next year? The Allotmenati have kept seed here since the stone was cut. Ask Vera about the bees.",
    "Six plots our side. Six theirs. So why does the ledger charge us rent on thirteen? Look behind my beans. There’s a spiral on a stone, worn smooth where a thumb would fit.",
    "The black and gold bee is our seal. Every Keeper learns the oath in the dark, behind the rhubarb. I learnt it from my mam. She learnt it off a tea towel. Try the old skep.",
    "A brass key falls out of the wartime seed ledger. Under the entry for 1941 two hands have signed for the same plot. One name is still on a waiting list folded into the spine.",
    "A groove spirals down to a little cup. Rain spilling over its lip runs towards the centre path. Beside it someone has chalked ‘Here before letters. Here before fences.’",
    "Under the empty straw hive sits a wax bee. The priory’s rent roll is pressed into its back. ‘In the year 1286, the Keeper owes one measure of seed to a stranger.’",
    "Three seals turn in the brass. ‘Eldest first. Youngest last. Two witnesses, one from each side.’ Someone has added ‘Kindly return the pencil.’"]
const AFTER:Array[String]=[
    "Bert’s brought the box back. Same padlock. He’s put it through his own belt loop so he can’t lose the thing.",
    "I’m teaching our new tenant to save beans. They’ve asked if the cloak’s compulsory. It is on Thursdays.",
    "That extra rent? Turns out we’ve been paying the new tenant’s first year between us. I’ve asked for a receipt. For the last eight centuries.",
    "My mam’s tea towel has a second verse. It mentions a tunnel under the jam tent. You didn’t hear that from me."]
var heard:=0
var turns:=0
var pact:=0
var wrong:=false # Momentary feedback, no need to keep this in a save.

static func point(i:int)->Vector2:return CENTRE+SITE[i]
static func near(p:Vector2)->int:
    if p.distance_squared_to(CENTRE)>21.*21.:return -1
    var best:=2.75*2.75
    var at:=-1
    for i:int in SITE.size():
        var d:=p.distance_squared_to(point(i))
        if d<best:
            at=i
            best=d
    return at

# Close inspection is optional. The exact same impressions can be
# obtained on foot so a player without goggles can also solve the case.
static func aim(p:Vector2,forward:Vector3)->int:
    var k:=near(p)
    if k<BOOK or k>TAP-1:return -1
    var d:=point(k)-p
    var delta:=Vector3(d.x,-.6,d.y)
    return k if delta.normalized().dot(forward)>.92 else -1

func known(k:int)->bool:return (heard&(1<<k))!=0
func mark(k:int)->void:
    heard|=1<<k
    wrong=false

static func ready(bits:int)->bool:
    # One witness from each society and all three marks.
    return (bits&5)!=0 and (bits&10)!=0 and (bits&112)==112

func next()->int:
    if pact:return -1
    if not heard&5:return SAL
    if not heard&10:return BERT
    for i:int in [BOOK,STONE,SKEP]:
        if not known(i):return i
    return TAP

func lead()->String:
    var k:=next()
    if k<0:return "The new tenant has a key. Ask around the plots."
    return ["Hear a grower on the green side.","Hear a keeper on the gold side.","","","Inside the gate on the left   /   Read the ledger.","Far left path   /   Find the stone.","Far right path   /   Find the straw hive.","Back of the middle path   /   Try the cistern."][k]

func words(k:int)->String:
    if k<TAP:
        if k<BOOK and pact:return AFTER[k]
        return TEXT[k]
    if pact==1:return "The spare key hangs on the open seed box. The first packet stays back for sowing. The new tenant sends two portions of broad beans home with you."
    if pact==2:return "The key changes hands at every equinox. Vera and Sal have agreed to share the first shift. They send you home with an apple and a portion of broad beans."
    if turns==3:return "The lid lifts. Inside is the missing line. ‘The thirteenth plot belongs to the next person waiting for land.’ Both societies have been guarding an empty plot for generations. Who will look after the spare key?"
    if wrong:return "A hollow clunk. A woodlouse backs out of the lock. The seals spring free. Read the three dates again and try the oldest mark first."
    return TEXT[TAP]

func turn(k:int)->bool:
    if not ready(heard) or not known(TAP) or turns>=3 or k<0 or k>2:return false
    wrong=k!=[1,2,0][turns]
    turns=0 if wrong else turns+1
    return true

func settle(choice:int)->bool:
    if turns!=3 or pact!=0 or choice not in [1,2]:return false
    pact=choice
    return true

func pack()->PackedInt32Array:return PackedInt32Array([heard,turns,pact])

static func valid(input:Variant)->bool:
    if not input is PackedInt32Array:return false
    var a:PackedInt32Array=input
    if a.size()!=3:return false
    if a[0]<0 or a[0]>255 or a[1]<0 or a[1]>3 or a[2]<0 or a[2]>2:return false
    if a[1] and (not ready(a[0]) or not (a[0]&(1<<TAP))):return false
    return not a[2] or a[1]==3

func restore(a:PackedInt32Array)->void:
    heard=a[0]
    turns=a[1]
    pact=a[2]
