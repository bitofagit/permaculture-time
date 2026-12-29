extends RefCounted
## A card is an authored comparison. The casebook, scenery and conversation
## share the same four records. A record's point is the actual scan target.
## Keep keys stable across releases. The player's file stores keys, not rows.
const REGIONS:Array[String]=["Yorkshire","Drâa, Morocco","WA Wheatbelt","Bahia, Brazil"]
const COUNT:=12
var key:String
var place:String
var owner:String
var question:String
var topic:String
var brief:String
var region:int
var perch:Vector2
# Pick a clue number and follow that same index through these lists. Its point, 3D
# form, name, lens and field note should all describe the same object.
var spots:Array[Vector3]=[]
var forms:Array[String]=[]
var names:Array[String]=[]
var lenses:Array[int]=[]
var notes:Array[String]=[]
var causes:Array[String]
var choices:Array[String]
var diagnosis:int
var remedy:int
var pair:Vector2i
var query:String
var test:String
var lesson:String

func open(id:String,title:String,client:String,issue:String,subject:String,task:String,x:float,z:float)->void:
    key=id
    place=title
    owner=client
    question=issue
    topic=subject
    brief=task
    perch=Vector2(x,z)

func see(x:float,y:float,z:float,form:String,lens:int,label:String,note:String)->void:
    spots.append(Vector3(x,y,z))
    forms.append(form)
    names.append(label)
    lenses.append(lens)
    notes.append(note)

func discuss(a:int,b:int,why:int,ideas:Array[String],how:int,plans:Array[String],hint:String,conclusion:String,trial:String)->void:
    pair=Vector2i(a,b)
    diagnosis=why
    remedy=how
    causes=ideas
    choices=plans
    query=hint
    lesson=conclusion
    test=trial

func _init(id:int)->void:
    region=floori(id/3.)
    match id:
        0:
            open("hoof","Harebell Fold","Mabel","One row went yellow after the rain.","Read the ground","Follow the route through a gateway. Compare the crop on either side of the path.",2.3,-4.2)
            see(7.22,.08,3.43,"hoofprints",5,"Trampled gateway","Hoofprints run into the bed. Rain still sits in the shiny hollows.")
            see(-8.57,.74,-1.83,"trough",2,"Spring trough","Water is flowing through the trough. Its outlet is clear.")
            see(3.28,1.15,-1.87,"beans",7,"Far row","Beans on higher, crumbly soil are green in the same sunlight.")
            see(-3.12,.68,1.82,"pale",5,"Pale beans","Yellow leaves follow a wet rut. The soil underneath feels sodden.")
            discuss(0,3,0,["Water sits in trampled soil","The entire plot is too shady","The trough has run dry"],1,["Thin the orchard canopy","Rest the wet bed and reroute feet","Water both rows more often"],"Where do the hoofprints lead? Look at the soil below the pale leaves.","The damage follows the wet, compacted strip. Roots need air as well as water.","Move the route, then compare how long puddles linger after the next rain.")
        1:
            open("hunters","Foxglove Croft","Kit","My bean tips are curled and sticky.","Notice the hunters","Inspect new growth, then look for a second animal among the herbs.",-2.3,-4.2)
            see(-7.22,.82,3.43,"ladybird",8,"Rosemary edge","A ladybird is hunting in the flowers. Its larvae eat aphids too.")
            see(9.2,.74,-4.65,"trough",2,"Watering trough","The trough is full. The neighbouring beds are evenly moist.")
            see(-8.9,1.15,-1.55,"beans",7,"Far row","Upright shoots here get much the same light as the curled ones.")
            see(3.12,1.07,1.82,"aphids",8,"Curled bean tips","Black aphids crowd the tender tips. The leaves below are sticky.")
            discuss(3,0,1,["Dry soil has halted growth","Aphids are feeding on new shoots","Ladybirds are eating the leaves"],2,["Water every evening","Strip out the flower margin","Keep the hunters and check new tips"],"Who is feeding on the bean tips? Who might feed on them in turn?","The sticky tips carry aphids. A ladybird at the edge gives Kit a reason to keep the flowers.","Mark a few tips. Count both aphids and hunters again before choosing another intervention.")
        2:
            open("heap","Fell End","Mo","My west heap still looks like twigs.","Close a nutrient loop","Visit the compost court. Compare two heaps made at the same time and find an input nearby.",-7,-6)
            see(-8,.65,1.4,"wood",5,"West heap","Dry twigs and straw still snap. There is very little fine material.")
            see(2,.4,-7,"greens",5,"Trimming bench","Soft green trimmings are being carted out of the garden.")
            see(8,.66,1,"compost",5,"East heap","The same age, but moist, mixed and crumbly beneath the surface.")
            see(-1,.72,-2,"trough",2,"Rain store","A little collected rainwater is available beside the court.")
            discuss(0,2,2,["Both heaps are too young","The shaded heap needs direct sun","A dry, woody mix is breaking down slowly"],0,["Mix in greens and moisten a small batch","Add another layer of dry twigs","Pack the whole heap down tightly"],"Both heaps started on the same day. How do they feel inside?","One heap has stayed dry and woody. Soft trimmings and moisture are already close at hand.","Leave space for air. Compare the texture of a mixed batch with the original heap in a few weeks.")
        3:
            open("turn","The Last Basin","Amina","Water’s due. My last bed is bone dry.","Trace a flow","Walk the shared channel from its inlet to the tail basin. Locate the change before asking for more water.",8,-6)
            see(-10,.34,-2,"inlet",2,"Stone inlet","A full turn arrives here, right on time.")
            see(-3.7,.28,-2,"breach",2,"Channel bend","Water is escaping through a broken bank into an empty hollow.")
            see(3.6,.16,-2,"dryrun",2,"Tail basin","The bed beyond the bend stays dry during the same turn.")
            see(8,.93,3.8,"date_palm",7,"Palm court","The palm shade reaches the head and the tail at similar times.")
            discuss(1,2,0,["A leak interrupts delivery","The agreed turn never arrived","Heavy shade stops water reaching roots"],2,["Request a longer turn straight away","Replace the palms with grain","Mend the bank and watch the next turn"],"Start at the bend. Can you find water going somewhere nobody planted?","A side pool fills as the tail dries. Extending the turn would spend more shared water on that leak.","Compare flow at the inlet and the last basin during another equal turn.")
        4:
            open("mulch","Fig Court","Youssef","My east seedlings wilt before lunch.","Keep moisture in place","Find two nursery beds given equal water. Compare the soil surface and what lies beneath it.",0,-7.5)
            see(8.8,.94,-3.7,"fig",7,"Fig walk","Both nurseries get morning light and afternoon shade.")
            see(3.8,.47,.8,"bare",5,"East nursery","Bare, hot soil. Beneath the seedlings the surface has crusted.")
            see(-8,.65,-4,"inlet",2,"Measuring basin","The ledger shows equal watering and the same sowing date.")
            see(-4.5,.48,1.7,"mulched",5,"West nursery","Under straw, the topsoil is still cool and damp at midday.")
            discuss(1,3,2,["The west bed gets a double turn","Only the east bed is in sun","Exposed soil loses moisture faster"],1,["Spread the seedlings further apart","Trial a loose cover on half the bare bed","Give both beds a longer turn"],"Lift the loose surface layer on each nursery. Which one feels cooler?","The covered soil is cooler and damper under equal watering. Evaporation is a good first suspect.","Keep the water turn fixed. Compare covered and uncovered soil at the same depth tomorrow.")
        5:
            open("layers","The Palm Arcade","Samira","My inner row of barley is spindly.","Arrange the layers","Inspect both grain strips. Use the shade records to work out where a light-demanding annual belongs.",-8,1.5)
            see(-6,.42,-6,"thin",7,"Inner grain","Long pale stems. The logged light window is barely two hours.")
            see(7.9,.84,4,"pomegranate",8,"Fruit edge","Fruit trees flower under the palms. No chewing marks on the barley.")
            see(6.1,.7,-1.25,"barley",7,"Outer grain","Same seed lot, stocky stems. This strip gets six hours of light.")
            see(-1,.22,-3,"inlet",2,"Cross channel","Both strips received their usual share. Root zones are moist.")
            discuss(2,0,1,["The seed lot failed everywhere","The inner grain gets too little light","An insect is cutting the stems"],0,["Trial barley along a brighter edge","Remove every date palm","Replant under the thickest canopy"],"One seed lot, two strips. How much light reaches each?","Tall palms and middle fruit trees leave a very dim strip. Grain in the brighter gap is stronger.","Try a short row at the edge. Keep the useful upper layers and compare seed heads at harvest.")
        6:
            open("salt","White Ribbon","Jo","Nothing thrives on that white strip.","Read a salt pattern","Cross a Wheatbelt paddock. Match the pale line on the surface to readings from a monitoring point.",7,2)
            see(-9,.23,2,"salt",5,"White margin","A pale crust follows a low strip of stunted plants. Colour alone is inconclusive.")
            see(3,.73,-6,"mallee",7,"Upper trees","The higher strip is sunny too. Young trees here put on new leaves.")
            see(10,.61,-5.6,"saltbush",8,"Shrub trial","Some locally selected saltbush survives on the edge of the strip.")
            see(-2.7,.85,-3,"gauge",2,"Monitoring pipe","The field log shows shallow saline groundwater and high root-zone salinity here.")
            discuss(0,3,1,["A shadow follows the low line","Shallow saline water stresses roots","Every patch needs more nitrogen"],2,["Fertilise the whole paddock","Assume saltbush will cure the source","Map the salt edge and trial suitable cover"],"A white line can fool us. What do the measurements near it say?","The low strip and measured salinity agree. Tolerant cover may protect soil while the catchment is assessed.","Compare readings across the boundary with a local adviser. A healthy shrub alone cannot show the salt has gone.")
        7:
            open("gust","Whistling Gap","Pat","One row of trees is torn and leaning.","Design for wind","Follow the ribbons across the shelter line. Compare two groups of young trees after the same windy week.",6.6,-6.2)
            see(8,.72,2.4,"protected",7,"Sheltered row","Behind a porous screen the leaves are intact and shoots stand upright.")
            see(-8.3,.95,-2.3,"streamer",7,"Western opening","The ribbon at the gap snaps east almost all afternoon.")
            see(-1.6,.25,-5,"mulched",5,"Mulch check","Both planting holes have the same mulch and similar soil moisture.")
            see(-3.8,.79,1.6,"bent",7,"Open row","Shoots lean east and leaves are torn on the windward side.")
            discuss(1,3,2,["The nursery sent weak stock","Wildlife has eaten every tip","Wind funnelling through a gap"],0,["Test a permeable wind screen at the gap","Add fertiliser to both rows","Build a solid wall around every tree"],"Follow the ribbon. Does the direction of the damage match?","The torn shoots lean downwind of a gap. The protected group gives you a comparison.","Try a permeable screen and keep a comparison row. Watch for fresh tears and turbulence at the ends.")
        8:
            open("rest","Two Gates","Lee","My open pen is going bald.","Plan a rest period","Visit the pens on either side of the lane. Use the grazing records to explain the difference in regrowth.",-2,-5.6)
            see(8.2,.34,-3.7,"barepen",5,"Open pen","New shoots are cropped again as soon as they appear. Bare patches are spreading.")
            see(-8.5,.55,-2.4,"grass",5,"Rested pen","Same rain and soil. This pen has had several weeks without grazing and has new leaf cover.")
            see(6.4,.7,4.1,"trough",2,"Stock trough","Water is available and the trough is holding. There is no muddy leak.")
            see(-7,.75,5.6,"hay",8,"Feed rack","The flock has a separate feed area while a paddock rests.")
            discuss(0,1,0,["Grazing returns before plants recover","The trough floods the pen","Both pens lost their seed bank"],1,["Leave both gates open all season","Rest that pen and monitor new leaves","Resow and graze it immediately"],"Compare the two pens. What happened to each new leaf after rain?","The continuously grazed patch loses its new leaf area, while the rested patch recovers under the same rain.","Plan alternative feed and water before moving stock. Judge recovery by cover and regrowth rather than a fixed date.")
        9:
            open("nurse","Banana Crescent","Luz","One cacao seedling wilts at noon.","Use temporary shade","Walk from open pasture into a banana crescent. Compare two cacao seedlings from the same nursery.",-7.5,-5.6)
            see(-9.2,.35,3.1,"mulched",5,"Soil check","Both planting holes are moist under their leaf litter.")
            see(5.4,.79,-4,"scorched",7,"Open cacao","This exposed seedling has scorched margins. It wilts in the midday sun.")
            see(-4,.87,.75,"cacao",7,"Nursed cacao","Same planting date. The cacao beneath banana leaves is upright at noon.")
            see(10,.91,3,"inga",8,"Older canopy","A young inga on the boundary may provide longer-lived shelter.")
            discuss(2,1,2,["All roots are dry","Both plantings are too shaded","Young cacao is exposed at midday"],1,["Clear the banana crescent","Test temporary nurse shade","Double watering across the plot"],"Two seedlings, one planting day. Stand where each one stands at noon.","The open cacao is stressed while its shaded neighbour stays upright in equally moist soil.","Try a small nurse canopy. Watch new leaves and plan longer-lived shade before the bananas decline.")
        10:
            open("rill","Red Earth Bend","Bia","After rain, red silt piles up downhill.","Slow a moving flow","Trace the red silt to its source. Compare a bare access line with a covered strip after rain.",8.6,-2)
            see(-5.7,.16,-7,"rill",2,"Upper wheel line","Thin channels begin on a bare track where rain runs straight along the ruts.")
            see(6,.83,-6.4,"cassava",8,"Cassava strip","The leaves are intact. The missing material is soil between the rows.")
            see(-1,.16,1.9,"silt",2,"Lower fan","A fan of fresh red silt spreads out where the ruts finish.")
            see(-8.5,.35,4,"grass",5,"Covered edge","The adjacent rooted strip has no fresh rills after the same rain.")
            discuss(0,2,0,["Runoff is concentrating on the track","Leaf insects are removing the soil","The whole field is short of rain"],2,["Make the ruts straighter","Remove the remaining cover","Reroute traffic and trial a planted strip"],"Where does the fan of red grains begin? Trace it back along the wheel line.","The ruts join a deposit of the same red earth. Concentrated runoff can carry bare soil away.","Compare sediment after similar storms. Keep water routes under review so the problem does not move next door.")
        11:
            open("return","The Basket Grove","Rui","The west grove floor is hard and bare.","Follow organic matter","Find where prunings go after harvest. Compare two ways of caring for the floor under the same canopy.",0,-4.6)
            see(9.5,.85,-5.3,"inga",7,"Canopy check","The two sections have similar overhead cover. Both get mottled light.")
            see(-8.7,.63,3.5,"bundles",5,"Collection bay","Every week the fallen leaves and prunings from the west go out in bundles.")
            see(5.8,.42,1.5,"litter",8,"East grove","Leaf fragments, small soil animals and crumbs lie under a thin blanket of litter.")
            see(-4.4,.22,-3.3,"swept",5,"West grove","Repeated sweeping has left a bare hard surface with little organic material.")
            discuss(1,3,1,["All canopy trees have disappeared","Organic material leaves without return","Deep leaf litter smothers the west"],0,["Return suitable clean trimmings in a trial","Sweep both sides every day","Remove the remaining shade trees"],"What goes into those bundles? Go back and feel the ground they came from.","The hard section exports its leaves each week. The other side retains a layer that feeds decomposers.","Return a little suitable litter on a marked strip. Compare surface crumbs, moisture and soil life over time.")

## In an independent interview the player presents a comparison. A useful
## control is still valuable. Explain exactly what remains to be shown,
## and let the visitor swap observations or go back into the field.
func question_for(i:int)->String:
    if i==pair.x or i==pair.y:return ""
    match key:
        "hoof":
            return "The outlet is clear. Can that tell us how air reaches the roots in the bed itself?" if i==1 else "The far row helps us check the light. What pattern does the damage follow on the ground?"
        "hunters":
            return "Moist soil weakens the drought theory. Who is actually on the shoots, and who might eat them?" if i==1 else "Similar light is a useful check. Can you show me both sides of a feeding relationship?"
        "heap":
            return "We could keep those greens. How does the west heap compare with another heap of the same age?" if i==1 else "Water is available. How can we tell whether the heap needs it? Bring me two heaps to compare."
        "turn":
            return "The supply arrived. Can you show me where it leaves the channel and which bed misses out?" if i==0 else "The shade is similar. Trace the water itself. Where does it go, and where does it fail to arrive?"
        "mulch":
            return "The light sounds similar. How does the soil feel in each nursery at the same time?" if i==0 else "Equal watering makes the comparison fairer. Can you show me both surfaces afterwards?"
        "layers":
            return "Fruit and grain have different needs. How does this same barley fare in two light conditions?" if i==1 else "Both got water. What happened to the stems in the two different light windows?"
        "salt":
            return "The upper strip looks healthy. Which reading could you put beside the pattern on the ground?" if i==1 else "A surviving shrub is interesting. Can we check what is in the ground beneath the failing strip?"
        "gust":
            return "Shelter looks promising. What links the damage outside it to a particular break in the screen?" if i==0 else "That helps rule out dry soil. Which way does the damage point, and what comes from that direction?"
        "rest":
            return "The trough is sound. How do shoots fare under two different grazing schedules?" if i==2 else "A feed rack could help us rest a paddock. Can you show what resting has done to the grass?"
        "nurse":
            return "Moist soil makes drought less likely. How are two seedlings of the same age coping with noon?" if i==0 else "That tree may help in future. Can we compare cacao under two different conditions today?"
        "rill":
            return "I’m glad the leaves are intact. Where does the soil start moving, and where does it come to rest?" if i==1 else "Cover is a useful comparison. Let’s connect the start of one erosion trail with its end."
        "return":
            return "Matching shade makes this a good comparison. What leaves the west side, and what is left on the soil?" if i==0 else "The east side shows us a possibility. Can you trace what happens to the west side’s own litter?"
    return ""

func theme()->String:
    match key:
        "hoof","salt":return "Under the surface"
        "hunters","gust":return "Who marked this leaf?"
        "heap","mulch":return "Straw in two places"
        "turn","rill":return "Follow one drop"
        "layers","nurse":return "A place in the light"
        "rest","return":return "What comes back?"
    return ""

func thread()->String:
    match key:
        "hoof":return "What can a puddle tell you about the route through a bed?"
        "salt":return "A pale line could mean several things. Which reading would you trust?"
        "hunters":return "Look at a single tip. Is there a visitor small enough to miss?"
        "gust":return "Stand back from the leaf. Does the damage point in one direction?"
        "heap":return "How would you help a handful of dry stems disappear into the heap?"
        "mulch":return "What if we wanted those same stems to last a little longer?"
        "turn":return "Which part of a water turn could we recover without asking for more?"
        "rill":return "What else might a drop collect as it crosses the garden?"
        "layers":return "Where would you stand to collect enough sun for a head of grain?"
        "nurse":return "Would a young tree choose the same place at noon?"
        "rest":return "What does a plant need between one bite and the next?"
        "return":return "Follow a basket out of the grove. What would have used those leaves?"
    return ""
