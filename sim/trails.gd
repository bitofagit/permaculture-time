extends RefCounted
## Stable stamp IDs follow book order. Add sites at the end to keep old saves.
## Coordinates are metres, +Z north and -X east as on the farm compass.
const LIMIT:=480.
const BITS:=30
const ROUTES:Array[String]=["Beckside","North woods","East pastures","South moor","West fold","High ridge"]
const PLACES:Array[String]=["Log garden","Packhorse bridge","Willow beds","Low Beck mill","Bird hide",
    "Old oak","Charcoal clearing","Bat roost","Birch bank","Hawthorn lane",
    "Bee boles","Hay meadow","Field barn","Dipping pond","Laid wall",
    "Shepherd’s hut","Peat pools","Limekiln","Lichen crag","High cairn",
    "Seed exchange","Turf shelter","Damson close","Rain garden","Flax yard",
    "Wind pump","Contour garden","Spring house","Bee hotel","The last bell"]
const MODELS:Array[String]=["fungus","bridge","willow","mill","lookout","oak","charcoal","bat","birch","haw",
    "apiary","hay","barn","scrape","wall","shepherd","bog","ruins","lichen","cairn",
    "seed","cob","orchard","bottle","loom","windmill","swale","spring","nest","bell"]
const SITES:Array[Vector2]=[Vector2(3,24),Vector2(14,0),Vector2(29,-68),Vector2(4,-118),Vector2(23,-196),
    Vector2(-45,108),Vector2(-86,174),Vector2(-21,229),Vector2(63,294),Vector2(96,365),
    Vector2(-97,22),Vector2(-158,-34),Vector2(-235,31),Vector2(-312,7),Vector2(-391,82),
    Vector2(-67,-118),Vector2(-103,-195),Vector2(-59,-267),Vector2(29,-329),Vector2(86,-414),
    Vector2(96,45),Vector2(146,96),Vector2(205,52),Vector2(259,1),Vector2(341,-55),
    Vector2(-165,228),Vector2(-207,283),Vector2(-263,314),Vector2(-307,353),Vector2(-394,408)]
const HINTS:Array[String]=[
    "Fungi break down fallen wood. Look under the bark.",
    "Cross above the beck. Follow the water downhill.",
    "Cut willow regrows in rods for weaving.",
    "A wheel needs flowing water and a drop.",
    "Reeds give birds cover along the water.",
    "Root fungi can trade soil nutrients for plant sugars.",
    "Deadwood also feeds fungi. Leave some behind.",
    "Hollows and loose bark can shelter bats.",
    "A mushroom is a fruiting body. Most threads stay hidden.",
    "Laid hedges make sheltered wildlife corridors.",
    "Stagger flowering times to feed more visitors.",
    "Cutting dates affect which flowers set seed.",
    "A high dry loft keeps hay out of the rain.",
    "Pond margins offer shallow water and cover.",
    "Stone gaps make cool, sheltered refuges.",
    "Moveable shelter lets pasture rest between grazings.",
    "Slow the flow to keep peat wet.",
    "Soil pH affects which nutrients roots can reach.",
    "A lichen pairs a fungus with a partner that uses light.",
    "Watch the wind. The lee of a ridge offers shelter.",
    "Save seeds from several healthy parent plants.",
    "A living roof slows some rain before it drains.",
    "Try low fruit at the bright edge of a tree crown.",
    "Store rain at the roof. Give overflow a route.",
    "A mixed farm can grow fibres alongside food.",
    "Wind can lift water into storage for a calm day.",
    "Water slows behind a bank that follows the contour.",
    "Water soaking uphill can reappear lower down.",
    "Different nesting cavities suit different insects.",
    "Compare the sheltered fold with this exposed crest."]
const HOME:=Vector2(0,34)
const CIRCLE:=Vector2(-47,-49)

static func channel(z:float)->float:
    return 14.+sin(z*.054)*6.+sin(z*.15)*2.

static func path(z:float)->float:
    return -smoothstep(-28.,36.,-z)*31.+2.7*sin(z*.104)

static func terrain(p:Vector2)->float:
    # A single continuous height function drives landmarks, actor feet,
    # visibility and both sides of every mesh seam. No noise state to save.
    var outer:=smoothstep(74.,149.,p.length())
    var hill:=23.*exp(-p.distance_squared_to(CIRCLE)/880.)
    var field:=2.7+.085*(34.-p.y)+1.6*sin(.082*p.x+.5)*cos(.092*p.y)+.42*sin(p.y*.21)
    var waves:=13.+9.*sin(.024*p.x)*cos(.019*p.y)+3.*sin(.047*p.x+.029*p.y)+.38*sin(.13*p.y)
    var ridge:=25.*smoothstep(167.,370.,-p.x)*smoothstep(98.,320.,p.y)
    var outer_land:=waves+ridge+8.*sin(.011*p.x-.015*p.y)+.009*p.y
    var valley:=lerpf(field,outer_land,outer)+hill
    var bed:=water_y(p.y)
    var low:=absf(p.x-channel(p.y))
    var bank:=lerpf(bed-.23,maxf(bed+.35,valley),smoothstep(1.5,17.+14.*outer,low))
    # Ease the land into the two abutments. Leave the channel open below.
    var bridge:=1.-smoothstep(2.,7.,absf(p.y))
    return lerpf(bank,bed-.23+1.23*smoothstep(1.7,4.45,absf(p.x-14.)),bridge*(1.-smoothstep(4.7,12.,absf(p.x-14.))))

static func water_y(z:float)->float:return .6+.028*(34.-z)
static func deck(p:Vector2)->float:
    var d:=absf(p.x-14.)
    if d<=4.6 and absf(p.y)<=1.35:return water_y(0.)+1.+.65*(1.-(d/4.6)*(d/4.6))
    return terrain(p)

static func bearing(delta:Vector2)->String:
    var i:=posmod(roundi(atan2(-delta.x,delta.y)*4./PI),8)
    return str(["N","NE","E","SE","S","SW","W","NW"][i])

static func habitat(p:Vector2)->String:
    if absf(p.x-channel(p.y))<14.:return "Beckside"
    if p.y>145. and p.x< -130.:return "High ridge"
    if p.y>82.:return "North woods"
    if p.y< -82.:return "South moor"
    if p.x< -82.:return "East pastures"
    return "West fold" if p.x>82. else "Upper Beck"
