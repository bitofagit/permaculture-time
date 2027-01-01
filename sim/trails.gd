extends RefCounted
## Stable stamp IDs follow book order. Add sites at the end to keep old saves.
## Coordinates are metres, +Z north and -X east as on the farm compass.
const Bed:=preload("res://sim/river_bed.gd")
const LIMIT:=1008.
const Vale:=preload("res://sim/ings.gd")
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
    Vector2(96,45),Vector2(102,122),Vector2(205,52),Vector2(259,1),Vector2(341,-55),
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

# Water from the south parcels bends into Low Beck at local Z 88.
# Both meshes sample this same cut through the shoulder of the hill.
static func arm_y(x:float)->float:
    return lerpf(water_y(88.),.97,clampf((x-channel(88.))/(310.-channel(88.)),0.,1.))

# Keep the river mouth and bridge piers fixed. Elsewhere follow low
# hollows, widening and narrowing instead of slicing a straight ditch.
static func market_path(x:float)->float:
    var z:=56.*smoothstep(18.,108.,x)+6.*sin((x-18.)*.0698)
    return z-6.5*smoothstep(88.,99.,x)*(1.-smoothstep(101.,108.,x))

static func arm_z(x:float)->float:
    var bends:=sin((x-12.)*.058)*4.4+sin(x*.143)*1.23
    var west:=smoothstep(16.,41.,x)*(1.-smoothstep(112.,138.,x))
    var east:=smoothstep(151.,188.,x)*(1.-smoothstep(278.,306.,x))
    return 88.+bends*west-(2.4+sin(.111*x)*1.9)*east

static func cut_bank(p:Vector2,h:float)->float:
    if p.x<channel(88.) or absf(p.y-88.)>55.:return h
    var edge:=absf(p.y-arm_z(p.x))
    var shoulder:=lerpf(13.,41.+5.*sin(.065*p.x),smoothstep(7.,31.,arm_z(p.x)-p.y+14.))
    shoulder=lerpf(13.,shoulder,smoothstep(6.,42.,p.x-channel(88.)))
    var bank:=lerpf(-Bed.branch(p.x-304.),.46,smoothstep(.76,2.97,edge))
    return lerpf(arm_y(p.x)+bank,h,smoothstep(3.7,shoulder,edge))

static func terrain(p:Vector2)->float:
    return cut_bank(p,uncut(p))

static func uncut(p:Vector2)->float:
    # A single continuous height function drives landmarks, actor feet,
    # visibility and both sides of every mesh seam. No noise state to save.
    var outer:=smoothstep(74.,149.,p.length())
    var hill:=23.*exp(-p.distance_squared_to(CIRCLE)/880.)
    var field:=2.7+.085*(34.-p.y)+1.6*sin(.082*p.x+.5)*cos(.092*p.y)+.42*sin(p.y*.21)
    var waves:=13.+9.*sin(.024*p.x)*cos(.019*p.y)+3.*sin(.047*p.x+.029*p.y)+.38*sin(.13*p.y)
    var ridge:=25.*smoothstep(167.,370.,-p.x)*smoothstep(98.,320.,p.y)
    var outer_land:=waves+ridge+8.*sin(.011*p.x-.015*p.y)+.009*p.y
    var valley:=lerpf(field,outer_land,outer)+hill
    var rim:=maxf(absf(p.y)+13.*sin(.027*p.x),absf(p.x)+16.*cos(.034*p.y))
    if rim>912.:
        var crest:=31.+9.*sin(.023*p.x+.016*p.y)+6.*cos(.036*p.y-.02*p.x)
        valley+=crest*smoothstep(912.,1053.,rim)*(1.-smoothstep(1053.,1233.,rim))
        valley+=smoothstep(1127.,1305.,rim)*(59.+24.*cos(.013*p.x-.012*p.y)+14.*sin(.032*p.x+.027*p.y))
    var bed:=water_y(p.y)
    var low:=absf(p.x-channel(p.y))
    var bank:=lerpf(bed-.23,maxf(bed+.35,valley),smoothstep(1.5,17.+14.*outer,low))
    if low<2.7:
        bank-=(Bed.reserve(p.y)-.23)*(1.-smoothstep(.72,2.43,low))
    # Ease the land into the two abutments. Leave the channel open below.
    var bridge:=1.-smoothstep(2.,7.,absf(p.y))
    return lerpf(bank,bed-.23+1.23*smoothstep(1.7,4.45,absf(p.x-14.)),bridge*(1.-smoothstep(4.7,12.,absf(p.x-14.))))

static func water_y(z:float)->float:return .6+.028*(34.-z)
static func countryside(p:Vector2)->float:
    var h:=terrain(p)
    var town:=Vector2(108,56)
    # Leave a broad shoulder either side of the road. Taper the
    # approach before the tributary, so the water stays in its bed.
    if p.x>71. and p.x<184. and p.y>15. and p.y<87.:
        var t:=smoothstep(120.,144.,p.x)
        var dz:=absf(p.y-(56.+clampf((p.x-108.)/35.,0.,1.)*19.))
        var path_y:=lerpf(terrain(town),1.86,t)
        var width:=(1.-smoothstep(6.,33.,dz))*smoothstep(71.,96.,p.x)*(1.-smoothstep(148.,184.,p.x))
        h=lerpf(h,path_y,width*smoothstep(15.,31.,p.y)*(1.-smoothstep(77.,87.,p.y)))
        var square:=maxf(absf(p.x-town.x),absf(p.y-town.y))
        h=lerpf(terrain(town),h,smoothstep(13.,24.,square))
    return Vale.terrace(p+Vector2(-304,-350),h-4.)+4.

static func deck(p:Vector2)->float:
    var d:=absf(p.x-14.)
    if d<=4.6 and absf(p.y)<=1.35:return water_y(0.)+1.+.65*(1.-(d/4.6)*(d/4.6))
    return countryside(p)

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
