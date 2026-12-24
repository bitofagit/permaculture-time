extends RefCounted
## These are worked examples, like a printed field exercise. Numbers refer
## to the fictional comparison plots. They must never be read as yield
## predictions or elapsed days on the player's farm. Only the two changed
## specimens are active on a revisit. Keep their original indices and world
## positions so the two columns in the casebook always refer to one place.
const Card:=preload("res://sim/field_lesson.gd")
var after:String
var change:String
var question:String
var first:String
var second:String
var claims:Array[String]
var supported:int
var takeaway:String
var next_check:String
var reply:String

func set_trial(interval:String,work:String,ask:String,left:String,right:String)->void:
    after=interval
    change=work
    question=ask
    first=left
    second=right

func infer(answer:int,options:Array[String],result:String,limit:String,prompt:String)->void:
    claims=options
    supported=answer
    takeaway=result
    next_check=limit
    reply=prompt

func _init(key:String)->void:
    match key:
        "hoof":
            set_trial("Three weeks later","Mabel diverted the flock and rested the wet row.","Did the ground recover?",
                "No new hoofprints. After a similar shower the puddle cleared by lunch, a day earlier.",
                "Two new bean leaves are green. The older leaves are still pale.")
            infer(1,["Every part of the bed has fully recovered","Drainage looks better, but recovery is partial","The pale leaves prove the change failed"],
                "A shorter puddle and greener new growth are encouraging. Old leaves can retain a record of earlier stress.",
                "Use the same observation points after another similar shower. Check new leaves separately from old ones.",
                "Do the old leaves and the new ones tell the same story?")
        "hunters":
            set_trial("Eight days later","Kit kept the flowers and marked five bean shoots.","Who has been at the beans?",
                "The same five tips now carry 17 aphids, down from 49. Two new tips are clear.",
                "A ladybird larva is feeding. Kit also recorded a heavy shower on Tuesday.")
            infer(2,["The ladybirds alone caused the entire fall","The aphids have disappeared for good","Numbers fell, but several causes are possible"],
                "A hunter was at work. One count cannot tell us how many aphids it took, or how many the rain dislodged.",
                "Check the same tips again after a dry spell. Record weather and hunters alongside the aphid counts.",
                "Who else visited the bean patch on Tuesday, besides the ladybirds?")
        "heap":
            set_trial("Six weeks later","Mo tried greens and water together on half the heap.","Which ingredient mattered?",
                "The mixed half is soft and darker. The untouched half still contains dry, stiff twigs.",
                "The mature east heap stayed crumbly. Nobody tried water alone or greens alone.")
            infer(0,["The combined change helped in this trial","Water alone must be the answer","Green material alone must be the answer"],
                "Mo changed two things together. The mixture looks promising, but we cannot separate their effects yet.",
                "Try small comparable batches with greens, water, both and neither. Check the texture at the same time.",
                "Can you find a batch where Mo changed just one ingredient?")
        "turn":
            set_trial("Next water turn","Amina mended the broken bank before her usual turn.","Where does the water go now?",
                "The bank holds. Water passes the old break without filling the empty hollow.",
                "The tail basin fills for the first time in weeks. The turn lasted the same 20 minutes.")
            infer(2,["The village has more water to share","Every bed now receives exactly the same amount","More of the same turn reaches the tail"],
                "The change is in delivery. The repair helped the last bed without extending the shared turn.",
                "Measure at several beds next time. A full basin tells you very little about the village’s total supply.",
                "Did the supply change, or did the route change?")
        "mulch":
            set_trial("Two afternoons later","Youssef covered half the bare nursery. Watering stayed the same.","Is straw helping here?",
                "At equal depth the covered half is damp. The uncovered half is already dry.",
                "The old straw bed is damp too. Both mornings had the same watering routine.")
            infer(1,["The roots will never need watering again","The covered soil stayed damper in this test","Twice as much straw would double the effect"],
                "The new split gives us a closer comparison than the two separate beds. Cover helped here on these days.",
                "Repeat in hotter weather and compare emergence too. More cover is not always better for tiny seedlings.",
                "Which two patches share a bed, a watering turn and an observation time?")
        "layers":
            set_trial("At grain fill","Samira tried a small row in a bright gap and kept the inner strip.","Where did grain set best?",
                "On the bright edge, 14 of 20 marked stems carry full heads.",
                "In the dim strip, only 5 of 20 stems carry full heads. Both strips were watered alike.")
            infer(0,["The brighter gap is promising for this grain","Remove the palms across the oasis","This barley will outyield every other crop"],
                "A bright strip gave barley a better chance while the date palms and middle layer kept their place.",
                "Compare more than grain. Count useful fruit and shade before changing the upper layers.",
                "Are we choosing a home for one crop or judging the whole grove?")
        "salt":
            set_trial("After one wet season","Jo marked the pale boundary and planted small cover trials.","Has the salt problem gone?",
                "Six of eight selected shrubs survived along the margin. More soil is covered.",
                "Monitoring still shows shallow saline water and high salinity in the root zone.")
            infer(1,["Surviving shrubs prove the salt has left","Cover improved while the salt risk remains","Every plant can now grow on the low line"],
                "Cover and salinity are different measures. A salt-tolerant plant can protect a patch without removing the cause.",
                "Keep the marked boundary and monitoring records. Compare across seasons with a local adviser.",
                "What did the shrubs measure? What did the monitoring pipe measure?")
        "gust":
            set_trial("A windy fortnight later","Pat put a porous screen across part of the opening.","Did the screen help everywhere?",
                "The centre ribbon now flutters gently. The ribbon at the end still snaps hard.",
                "Fewer young leaves tore in the middle. Two trees near the end have fresh damage.")
            infer(2,["The screen has stopped every gust","One torn leaf means the whole trial failed","Protection varies along the screen"],
                "One comfortable spot can hide a rough edge. Damage and ribbon movement agree on where to look.",
                "Compare the ends and centre in another wind direction before changing the length or angle.",
                "Stand at the end as well as the middle. Would a tree feel the same wind in both places?")
        "rest":
            set_trial("After the next rains","Lee rested the open pen and checked the same marked patches.","Is the whole pen ready?",
                "Grass has regrown across the centre. Ground beside the gate is still mostly bare.",
                "The longer-rested pen has cover even by its gateway. Both received the same rain.")
            infer(0,["Regrowth is patchy. Check the gateway separately","The centre represents the whole pen","A fixed number of days guarantees recovery"],
                "The centre would give us too cheerful a picture on its own. Traffic at the gate matters too.",
                "Mark centre and gate separately. Review feed, water and the condition of both patches before the next move.",
                "Where would you stand to get an overly cheerful impression?")
        "nurse":
            set_trial("One month later","Luz gave the exposed seedling temporary banana shade.","How is the new growth?",
                "The established shaded seedling is upright at noon and has two new leaves.",
                "Under new shade the other plant now stays upright too. Its oldest leaf still has a brown edge.")
            infer(2,["Every cacao tree needs deep shade for life","One brown leaf rules out any benefit","Temporary shade looks useful at this stage"],
                "The new leaves and midday posture matter here. This short visit tells us little about the needs of an older tree.",
                "Track growth and soil moisture as the nurse plant gets bigger. Adjust the canopy as the cacao develops.",
                "Which parts of the plant grew after the banana went in?")
        "rill":
            set_trial("After another storm","Bia moved the path and planted a rooted strip across the old line.","Did erosion stop?",
                "The new strip caught red grains. The old ruts are shallower under young cover.",
                "Only a thin fan formed below. This storm brought half as much rain as the previous one.")
            infer(1,["The new strip stopped all erosion","Less silt arrived, but the storms differed","Rainfall played no part in the change"],
                "The strip caught material and less reached the bend. The smaller storm makes the size of the effect uncertain.",
                "Record rainfall and deposits over several storms. Watch for a new route around the edge of the strip.",
                "Were the two storms anything like the same size?")
        "return":
            set_trial("Three months later","Rui returned clean leaves to one marked strip in the west.","What changed under the leaves?",
                "Fewer bundles leave the bay. The same weight of trimmings is set aside each week for the trial.",
                "More crumbs and small soil animals occur in the covered strip. The swept strip is still hard.")
            infer(0,["The covered strip shows signs of recovery","The whole grove has regained all its fertility","The insects prove a bigger harvest next year"],
                "We followed one material from the collection bay back to the soil. The neighbouring strips now feel different.",
                "Measure the change in more places. Soil life, nutrients and harvest are related but need different observations.",
                "Which measurements did Rui actually make, and how much of the grove did they cover?")

func apply(card:Card)->void:
    card.question=question
    card.notes[card.pair.x]=first
    card.notes[card.pair.y]=second
    card.query=reply
    card.causes=claims
    card.diagnosis=supported
    card.lesson=takeaway
    card.test=next_check
