extends RefCounted
## A separate *reading order* for each garden. Indices point to the actual
## four specimens in field_lesson.gd. Keep the proof pair independent of
## the suggested walk. A discerning visitor can make a shorter argument.
var order:Array[int]
var questions:Array[String]
var link:String
var subject:String
var stock:String
var inflow:String
var outflow:String
var lever:String
var prediction:String
var caution:String
var exemplar:Vector3i
var change:Vector2i

# A sketch with counters, never a crop model. Start, arrivals, departures
# and a change to one rate illustrate one interval at this particular site.
# No simulated units, precision, real-world rates or farm state are implied.
func sketch(what:String,enters:String,leaves:String,counts:Vector3i,action:String,delta:Vector2i,result:String,limit:String)->void:
    stock=what
    inflow=enters
    outflow=leaves
    exemplar=counts
    lever=action
    change=delta
    prediction=result
    caution=limit

func trace(ids:Array[int],steps:Array[String],connection:String)->void:
    order=ids
    questions=steps
    link=connection

func balance(changed:bool)->Vector3i:
    var values:=exemplar
    if changed:
        values.y+=change.x
        values.z+=change.y
    return values

## Inspector Gardener's stock-and-flow lesson. Start with x, add what came in (y),
## then subtract what left (z). For example, 5 + 3 − 2 leaves 6. Switching changed on
## tests the proposed remedy.
func after(changed:bool)->int:
    var b:=balance(changed)
    return b.x+b.y-b.z

# Name the mechanism depicted in blue. A navigation arrow is never
# evidence of the actual direction of a transfer.
func motion()->String:
    match subject:
        "hoof":return "Rain collecting"
        "hunters":return "Sap feeding"
        "heap":return "Trimmings leaving"
        "turn":return "Water flow"
        "mulch":return "Evaporation"
        "layers":return "Incoming light"
        "salt":return "Water evaporating"
        "gust":return "Wind through the gap"
        "rest":return "New leaf growth"
        "nurse":return "Water leaving leaves"
        "rill":return "Runoff carrying soil"
        "return":return "Sweepings leaving"
    return ""

func _init(key:String)->void:
    subject=key
    match key:
        "hoof":
            trace([3,2,0,1],[
                "Where does the yellow strip begin?",
                "What colour are beans in the same sun?",
                "Follow the wet marks. Who passed through?",
                "Could water be backing up at the trough?"
            ],"Hooves press wet soil together. Puddles linger and less air reaches the roots.")
            sketch("Water in the rut","Rain","Soaking away",Vector3i(2,4,1),"Let the soil recover",Vector2i(0,3),
                "If the soil takes in rain faster, less water stands in the rut. Watch the puddle after another storm.",
                "A running trough can’t tell us how fast this bed drains.")
        "hunters":
            trace([3,2,0,1],[
                "Look under the curled tips. Who’s there?",
                "Are tips curling everywhere in this light?",
                "Look for a hunter in the flower margin.",
                "Could the beans be thirsty too?"
            ],"Aphids feed on the shoots. A ladybird feeding on aphids changes how fast the colony grows.")
            sketch("Aphids on a tip","Young born","Eaten by hunters",Vector3i(4,3,1),"Add more hunters",Vector2i(0,3),
                "If hunters eat aphids faster than new ones appear, the colony shrinks. Check again on fresh tips.",
                "Moist soil makes drought less likely. It tells us little about the number of hunters.")
        "heap":
            trace([0,1,2,3],[
                "What survived the winter in the west bin?",
                "Where do the soft trimmings end up?",
                "Compare the other heap of the same age.",
                "Is there any water for a small trial?"
            ],"A dry heap of twigs changes slowly. The mixed, damp heap is already turning to crumbs.")
            sketch("Unrotted stems","New cuttings","Breaking down",Vector3i(5,2,1),"Try a damp mixed heap",Vector2i(0,3),
                "If decay speeds up, fewer stems stay recognisable. Keep the comparison pile the same age.",
                "Stored rain is useful. Drenching a heap can still leave too little air.")
        "turn":
            trace([2,0,1,3],[
                "Check the last bed during its water turn.",
                "Dry here. Did water arrive at the inlet?",
                "Follow the water. Where does it leave the channel?",
                "Do both ends get the same shade?"
            ],"The inlet runs, but a side pool fills instead of the last bed. Follow the split at the broken bank.")
            sketch("Water in the last bed","Channel delivery","Water used or lost",Vector3i(2,0,2),"Close the side leak",Vector2i(4,0),
                "With the same inlet supply, the water that fed the hollow can reach the bed. Check the next turn.",
                "Similar shade helps us compare the beds. It cannot show where the water went.")
        "mulch":
            trace([1,2,3,0],[
                "Feel the surface under the small seedlings.",
                "Was one nursery given more water?",
                "Same water. What’s on the other bed?",
                "Does one bed get more midday shade?"
            ],"The two beds get equal water. Straw shades the surface, slowing the loss of moisture.")
            sketch("Water in the topsoil","Watering","Evaporation",Vector3i(4,2,4),"Cover the bare half",Vector2i(0,-3),
                "A cover can slow evaporation. Use the same water and check at the same depth on both halves.",
                "Matching shade makes surface cover a better lead. Check more than one morning.")
        "layers":
            trace([0,3,2,1],[
                "Find the spindly barley under the palms.",
                "Is there moisture at both sets of roots?",
                "Compare hours of light at the outer edge.",
                "How are the fruit trees doing underneath?"
            ],"The same seed grows differently across a light boundary. The upper leaves intercept light before it reaches the grain.")
            sketch("Barley dry matter","New growth","Tissue lost",Vector3i(3,1,1),"Try the brighter edge",Vector2i(3,0),
                "More light may mean more growth. Keep seed and watering alike and compare the grain at harvest.",
                "Flowering under palms says something about this fruit tree. Barley has different needs.")
        "salt":
            trace([0,1,3,2],[
                "Trace the pale line through the weak plants.",
                "How do trees fare on higher ground?",
                "Check the low strip against the pipe log.",
                "What survives at the edge of the strip?"
            ],"Salt is high near the roots. Shallow water can bring dissolved salt up. Evaporating water leaves it behind.")
            sketch("Salt near the roots","Salt carried up","Salt carried away",Vector3i(4,3,1),"Try less salt coming up",Vector2i(-2,0),
                "Equal flows stop the increase. Salt already in the soil remains. Repeat the measurements across the strip.",
                "A living saltbush is evidence of survival, not proof of falling salt levels.")
        "gust":
            trace([3,0,1,2],[
                "Which way do the torn shoots lean?",
                "Compare the row behind the screen.",
                "What direction does the ribbon point?",
                "Are the roots equally moist?"
            ],"The ribbon and damage point the same way. The gap exposes one row to wind while the screen shelters the other.")
            sketch("Intact leaves","Leaves opening","Leaves torn off",Vector3i(5,2,4),"Try a porous screen",Vector2i(0,-3),
                "If the screen softens gusts, more new leaves may stay intact. Look for damage at the ends too.",
                "Similar moisture weakens a drought explanation. Watch where the next gust hits.")
        "rest":
            trace([0,2,1,3],[
                "Can you find a second leaf in the open pen?",
                "Is a leaking trough making the bare patches?",
                "Compare the grass beyond the other gate.",
                "Where could the flock feed in the meantime?"
            ],"Repeated bites take new growth before grass can replace it. Rest leaves more green surface to catch light.")
            sketch("Grass cover","Regrowth","Grazing",Vector3i(4,2,4),"Give this pen a rest",Vector2i(0,-4),
                "With grazing paused, new leaves can add to the cover. Those leaves help fuel the next round of growth.",
                "A feed rack helps with a rest period. It doesn’t tell us when the grass is ready.")
        "nurse":
            trace([1,0,2,3],[
                "Look for burnt edges on the drooping cacao.",
                "Has the soil dried out under the litter?",
                "Compare a seedling beneath banana leaves.",
                "What might cast shade after the bananas?"
            ],"Both planting holes are moist. Midday exposure can make a seedling lose water faster than its roots can replace it.")
            sketch("Water in the seedling","Root uptake","Leaf water loss",Vector3i(4,2,4),"Try light nurse shade",Vector2i(0,-2),
                "Shade may ease water loss in the heat. Check new leaves as the young cacao grows into the canopy.",
                "A future canopy takes time. The seedling needs shelter during its first hot days.")
        "rill":
            trace([2,3,0,1],[
                "Where did the red grains settle?",
                "Did the rooted strip wash away too?",
                "Walk uphill. Where do the grooves begin?",
                "What’s missing between the cassava plants?"
            ],"The ruts funnel runoff. It picks up bare soil, then drops grains in a fan where the flow spreads out.")
            sketch("Soil on the track","Soil deposited","Soil washed off",Vector3i(6,0,4),"Trial a rooted strip",Vector2i(0,-3),
                "Slower runoff may take less soil. Even a smaller loss still leaves less soil than you began with.",
                "Intact cassava leaves help locate the loss on the ground between the plants.")
        "return":
            trace([3,2,1,0],[
                "What’s left on the hard grove floor?",
                "Lift the loose leaves on the other side.",
                "Follow the sweepings. Where do they go?",
                "Is the west side getting different light?"
            ],"The west loses leaves in bundles. On the east side, litter stays long enough to feed decomposers.")
            sketch("Loose leaf litter","Leaves falling","Decay and removal",Vector3i(4,3,5),"Leave some clean litter",Vector2i(0,-3),
                "Less sweeping leaves more litter for soil life. Decay still transfers some of it into other forms.",
                "Matching canopy cover makes management of fallen leaves worth comparing.")
    assert(order.size()==4 and questions.size()==4 and not stock.is_empty())
