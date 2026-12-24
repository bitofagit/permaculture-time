extends RefCounted
## The wardrobe belongs to this player, outside all farm snapshots.
## Persist small, validated colour/style indices, never nodes or meshes.
## IDs are append-only. Older records inherit defaults for new fields.
const SLOTS:=8
const LIMIT:=16
enum {SKIN,SHAPE,EYES,BROWS,NOSE,DETAIL,STYLE,HAIR,BEARD,HAT,HAT_DYE,SPECS,BUILD,CUT,COAT,SCARF,PANTS,BOOT,GLOVE,PACK,TRIM,PIN,METAL,CARRY,
    SHIRT,CUFF,LOWER,NECK,HAND,SHOE,SOLE,LACES,SOCK,SOCK_DYE,PACK_DYE,ROLL}
enum Garment {RAIN,FIELD,BIB,PUFFER,OVERALLS,WADERS,ARAN,HOODIE,TWEED,CHECK,TEE,BRETON,VEST,LINEN,SUN,TUNIC,CAMP,APRON,SHORT_BIB,WAX,FLEECE,PONCHO,SMOCK,SAFARI,
    NORAGI,GUAYABERA,KURTA,KAMEEZ,SARI,KEBAYA,BARONG,BATIK,AO_DAI,HANBOK,TANG,DJELLABA,THOBE,ABAYA,BOUBOU,AGBADA,DASHIKI,HUIPIL,PULETASI,BANDHGALA,HI_VIS,RUANA,SUIT,DRESS}
enum Bottom {WORK,JEANS,CARGO,ROLLED,BREECHES,SHORTS,POCKET_SHORTS,COTTON,PATCHED,JOGGERS,SARONG,WRAP,PLEATS,SHALWAR,GATHERED,WIDE,SULU}
enum Foot {WELLIES,WORK,HIKING,CHELSEA,RIDING,SNOW,TRAINERS,CANVAS,BROGUES,ESPADRILLES,CLOGS,SANDALS,TRAIL,FLIPS,BARE}
const LABELS:Array[String]=["Skin","Face","Eyes","Brows","Nose","Details","Hair","Hair colour","Facial hair","Headwear","Hat colour","Glasses","Build","Garment","Main colour","Scarf colour","Leg colour","Shoe colour","Glove colour","Backpack","Trim","Lapel","Goggles","Carry",
    "Shirt colour","Cuffs","Bottoms","Neckwear","Handwear","Footwear","Soles","Laces","Socks","Sock colour","Pack colour","Bedroll"]
const TABS:Array[String]=["Face","Hair","Clothes","Kit","Layers","Shoes"]
# Screen order may evolve independently of the on-disk indices.
const PAGES:Array[Array]=[
    [SKIN,SHAPE,EYES,BROWS,NOSE,DETAIL],[STYLE,HAIR,BEARD,HAT,HAT_DYE,SPECS],
    [BUILD,CUT,COAT,SHIRT,LOWER,PANTS],[PACK,PACK_DYE,ROLL,TRIM,METAL,CARRY],
    [CUFF,NECK,SCARF,HAND,GLOVE,PIN],[SHOE,BOOT,SOLE,LACES,SOCK,SOCK_DYE]]
const DYES:=["Marigold","Teal","Hedgerow","Oxblood","Indigo","Plum","Rose","Oat","Peat","Russet","Slate","Ink","Copper","Mist","Chalk","Charcoal"]
const PAINT:=["f5ac21","16645e","476536","972f31","35578b","613f62","ca6261","edd6a5","693c22","b54824","627575","263e44","ce7a19","90b8b2","f8f1df","292932"]
# These are swatches only. Keep their order stable for saved farmers.
const SKIN_SWATCHES:=["cc8a5f","f9d5ba","ecb18e","de9e71","b87449","945332","73422c","583128","3d241c"]
const CHOICES:Array[Array]=[
    SKIN_SWATCHES,
    ["Oval","Round","Long","Square"],["Espresso","Hazel","Pine","Sea","Slate"],
    ["Soft","Arched","Bold","Straight"],["Button","Broad","Fine","Long"],
    ["Plain","Freckles","Dimple","Laugh lines","Scar"],
    ["Tucked","Crop","Bob","Curls","Plaits","Bun","Bare"],
    ["Oak","Black","Chestnut","Ginger","Flax","Silver","Snow","Blue","Berry"],
    ["Clean","Moustache","Short beard","Full beard","Goatee"],
    ["Field hat","Flat cap","Bobble hat","Straw brim","Headband","No hat","Keffiyeh","Sun hat","Sun cap","Bucket hat","Visor","Panama","Hijab","Tied headwrap","Turban","Nón lá","Kufi","Hard hat","Songkok","Chullo"],DYES,
    ["None","Brass rounds","Dark rounds","Readers"],["Regular","Slim","Broad","Stocky"],
    ["Raincoat","Field jacket","Dungarees","Padded vest","Boiler suit","Chest waders",
     "Aran jumper","Hoodie","Tweed blazer","Check shirt","T-shirt","Breton top","Vest top","Linen shirt",
     "Sun shirt","Loose tunic","Camp shirt","Garden apron","Short dungarees","Wax jacket","Fleece","Poncho","Smock","Safari shirt",
     "Noragi","Guayabera","Kurta","Kameez","Sari","Kebaya","Barong Tagalog","Batik shirt","Áo dài","Hanbok","Tang jacket","Djellaba","Thobe","Abaya","Boubou","Agbádá","Dashiki","Huipil","Puletasi","Bandhgala","Reflective jacket","Ruana","Blazer and tie","Wrap dress"],DYES,DYES,DYES,DYES,DYES,
    ["Bedroll","Satchel","Light"],DYES,["None","Daisy","Leaf","Badge"],
    ["Brass","Copper","Nickel","Verdigris","Gunmetal"],["Auto","On head","Around neck"],
    DYES,DYES,["Work trousers","Jeans","Combats","Turn-ups","Breeches","Shorts","Cargo shorts","Loose cotton","Patched knees","Joggers","Sarong","Wrap skirt","Pleated skirt","Shalwar","Gathered trousers","Wide-leg trousers","Tailored sulu"],
    ["Neckerchief","No scarf","Wool scarf","Keffiyeh","Bandana"],
    ["Work gloves","Bare hands","Fingerless","Gauntlets","Mittens"],
    ["Wellies","Work boots","Hiking boots","Chelsea boots","Riding boots","Snow boots","Trainers","Canvas shoes","Brogues","Espadrilles","Clogs","Sandals","Trail sandals","Flip-flops","Bare feet"],
    DYES,DYES,["None","Ankle","Crew","Striped","Knee highs"],DYES,DYES,DYES]
const SWATCH:={SKIN:SKIN_SWATCHES,
    METAL:["edb954","d88250","bdc8ce","5ba595","545d68"],
    EYES:["332523","855126","397055","36658a","637889"],
    HAIR:["513326","241e22","7f4129","b35325","eab85e","9e9892","eee5cf","28545f","903950"],
    HAT_DYE:PAINT,COAT:PAINT,SCARF:PAINT,PANTS:PAINT,BOOT:PAINT,GLOVE:PAINT,TRIM:PAINT,
    SHIRT:PAINT,CUFF:PAINT,SOLE:PAINT,LACES:PAINT,SOCK_DYE:PAINT,PACK_DYE:PAINT,ROLL:PAINT}
const START:Array[int]=[0,0,0,0,0,0,0,0,0,0,12,0,0,0,0,1,11,2,8,0,8,0,0,0,14,8,0,0,0,0,15,7,0,7,8,1]
var names:=PackedStringArray()
var looks:Array[PackedInt32Array]=[]
var active:=0
var file:=""
var warning:=""
var blocked:=false

func _init()->void:
    names.resize(SLOTS)
    looks.resize(SLOTS)
    for i:int in SLOTS:looks[i]=PackedInt32Array(START)
    names[0]="Rowan"

# Hat and eyewear are separate. Auto carries the strap clear of the
# cap's visor and the wide straw brim. The player can override either.
static func around_neck(look:PackedInt32Array)->bool:
    return look[CARRY]==2 or (look[CARRY]==0 and (look[HAT] in [1,3] or look[HAT]>=6))

static func dye(look:PackedInt32Array,key:int)->String:
    key=dye_source(look,key)
    var colours:Array=SWATCH[key]
    return str(colours[look[key]])

static func caption(look:PackedInt32Array,key:int)->String:
    if key==SKIN:return ""
    key=dye_source(look,key)
    return str(CHOICES[key][look[key]])

static func valid_name(value:String)->String:
    var clean:=""
    for i:int in value.length():
        if value.unicode_at(i)>=32 and value.unicode_at(i)!=127:clean+=value[i]
    return clean.left(LIMIT).strip_edges()

func setup(folder:String)->void:
    if folder.is_empty():return
    file=folder.path_join("farmers.json")
    if not FileAccess.file_exists(file):return
    # Don't overwrite a newer or unreadable roster on the next edit.
    blocked=true
    warning="Could not read farmers.json. Saving is disabled."
    var f:=FileAccess.open(file,FileAccess.READ)
    if not f or f.get_length()>32768:return
    var doc:=JSON.new()
    if doc.parse(f.get_as_text())!=OK or not doc.data is Dictionary:return
    var data:Dictionary=doc.data
    if data.get("version")!=1 or not data.get("slots") is Array:return
    var slots:Array=data.slots
    if slots.size()!=SLOTS or not data.get("active") is float:return
    var number:float=data.active
    if number!=floorf(number):return
    var selected:=int(number)
    if selected<0 or selected>=SLOTS:return
    var loaded:=names.duplicate()
    var parts:=looks.duplicate(true)
    for i:int in SLOTS:
        if not slots[i] is Dictionary:return
        var row:Dictionary=slots[i]
        if not row.get("name") is String or not row.get("look") is Array:return
        loaded[i]=valid_name(str(row.name))
        var fields:Array=row.look
        if fields.size()>START.size():return
        for k:int in fields.size():
            if not fields[k] is float:return
            var index:float=fields[k]
            if index!=floorf(index) or index<0 or index>=CHOICES[k].size():return
            parts[i][k]=int(index)
        # Older saves borrowed neckwear for the shirt and trim for the
        # wrists. Copy those colours once, then let each part vary freely.
        if fields.size()<=SHIRT:parts[i][SHIRT]=parts[i][SCARF]
        if fields.size()<=CUFF:parts[i][CUFF]=parts[i][TRIM]
        if fields.size()<=PACK_DYE:parts[i][PACK_DYE]=parts[i][TRIM]
        if fields.size()<=ROLL:parts[i][ROLL]=parts[i][SCARF]
    if loaded[selected].is_empty():return
    active=selected
    names=loaded
    looks=parts
    warning=""
    blocked=false

func store(slot:int,title:String,look:PackedInt32Array,erase:bool=false)->bool:
    if blocked:return false
    var clean:=valid_name(title) if not erase else ""
    if slot<0 or slot>=SLOTS or look.size()!=START.size():return false
    if not erase and clean.is_empty():
        warning="Choose a name for your farmer."
        return false
    var next:=active if erase else slot
    if erase and slot==active:
        for j:int in SLOTS:
            if j!=slot and names[j]!="":
                next=j
                break
        if next==slot:
            warning="Keep at least one farmer."
            return false
    var slots:Array[Dictionary]=[]
    for i:int in SLOTS:
        var row:=look if i==slot else looks[i]
        slots.append({"name":clean if i==slot else names[i],"look":Array(row)})
    warning="Could not save. Your previous farmers are safe."
    if file.is_empty():return false
    var folder:=file.get_base_dir()
    if not DirAccess.dir_exists_absolute(folder) and DirAccess.make_dir_recursive_absolute(folder)!=OK:return false
    var temp:=file+".tmp"
    var f:=FileAccess.open(temp,FileAccess.WRITE)
    if not f:return false
    f.store_string(JSON.stringify({"version":1,"active":next,"slots":slots}))
    f.flush()
    var success:=f.get_error()==OK
    f.close()
    if not success or DirAccess.rename_absolute(temp,file)!=OK:return false
    active=next
    names[slot]=clean
    looks[slot]=look.duplicate()
    warning=""
    return true

# A one-piece garment overrides the visible layers without destroying
# the saved separates. Changing out of it, undo and reload all restore
# those choices. Preview, field mesh, climb rig and UI use these rules.
# Long dresses and robes have a continuous hem on the torso. A skirt
# selected as a separate has the same construction but its own dye.
static func long_cut(cut:int)->bool:
    return cut in [Garment.SARI,Garment.HANBOK,Garment.DJELLABA,Garment.THOBE,Garment.ABAYA,Garment.BOUBOU,Garment.AGBADA,Garment.PULETASI,Garment.DRESS]

static func skirt(bottom:int)->bool:
    return bottom in [Bottom.SARONG,Bottom.WRAP,Bottom.PLEATS,Bottom.SULU]

static func joined(look:PackedInt32Array)->bool:
    return long_cut(look[CUT]) or look[CUT] in [Garment.BIB,Garment.SHORT_BIB,Garment.OVERALLS,Garment.WADERS]

static func layered(look:PackedInt32Array)->bool:
    return look[CUT] in [Garment.BIB,Garment.SHORT_BIB,Garment.PUFFER,Garment.WADERS,Garment.APRON,Garment.PONCHO,Garment.RUANA,Garment.SUIT,Garment.HANBOK,Garment.SARI]

static func sleeve(look:PackedInt32Array)->int:
    if look[CUT]==Garment.VEST:return SKIN
    if look[CUT]==Garment.SUIT:return COAT
    return SHIRT if layered(look) else COAT

static func short_sleeve(look:PackedInt32Array)->bool:
    return look[CUT] in [Garment.TEE,Garment.VEST,Garment.CAMP,Garment.SHORT_BIB,Garment.SARI,Garment.GUAYABERA,Garment.BATIK,Garment.HUIPIL,Garment.PULETASI,Garment.DASHIKI,Garment.DRESS]

static func legs(look:PackedInt32Array)->int:
    if look[CUT]==Garment.SHORT_BIB:return Bottom.SHORTS
    if joined(look):return Bottom.WORK
    return look[LOWER]

static func footwear(look:PackedInt32Array)->int:
    return Foot.WELLIES if look[CUT]==Garment.WADERS else look[SHOE]

static func dye_source(look:PackedInt32Array,key:int)->int:
    if key==PANTS and joined(look):return COAT
    if key==BOOT:
        if look[CUT]==Garment.WADERS:return COAT
        if footwear(look)==Foot.BARE:return SKIN
    if key==GLOVE and look[HAND]==1:return SKIN
    return key

static func socks_visible(look:PackedInt32Array)->bool:
    return footwear(look) not in [Foot.WELLIES,Foot.SNOW,Foot.RIDING,Foot.BARE,Foot.FLIPS] and legs(look) in [Bottom.ROLLED,Bottom.BREECHES,Bottom.SHORTS,Bottom.POCKET_SHORTS,Bottom.PLEATS,Bottom.SULU,Bottom.GATHERED]

static func locked(look:PackedInt32Array,key:int)->String:
    var shoe:=footwear(look)
    match key:
        HAT_DYE:
            if look[HAT]==5:return "No hat"
        LOWER,PANTS:
            if joined(look):return "Part of "+caption(look,CUT).to_lower()
        SHIRT:
            if not layered(look):return "Single layer"
        CUFF:
            if look[CUT]==Garment.VEST:return "Sleeveless"
        SCARF:
            if look[HAT]==12:return "Use hat colour"
            if look[NECK]==1:return "No scarf"
        NECK:
            if look[HAT]==12:return "Covered by hijab"
        GLOVE:
            if look[HAND]==1:return "Bare hands"
        PACK_DYE:
            if look[PACK]==2:return "No backpack"
        ROLL:
            if look[PACK]!=0:return "No bedroll"
        SHOE,BOOT:
            if look[CUT]==Garment.WADERS:return "Built into waders"
            if key==BOOT and shoe==Foot.BARE:return "Bare feet"
        SOLE:
            if shoe==Foot.BARE:return "Bare feet"
        LACES:
            if shoe not in [Foot.WORK,Foot.HIKING,Foot.SNOW,Foot.TRAINERS,Foot.CANVAS,Foot.BROGUES]:return "No laces"
        SOCK,SOCK_DYE:
            if shoe in [Foot.BARE,Foot.FLIPS]:return "No socks"
            if not socks_visible(look):return "Covered"
            if key==SOCK_DYE and look[SOCK]==0:return "No socks"
    return ""

# Outfit recipes change clothing only. Names, body, hair, face and field
# optics survive a fitting, which is one undoable change.
# Browse by use, not by identity. These groups have no bearing on
# eligibility, game rules, climate, farmer profile or save-file order.
const RAILS:Array[String]=["Farm & work","Everyday","Business","Formal"]
const GARMENT_RAILS:Array[Array]=[
    [0,1,2,3,4,5,9,13,14,17,18,19,24,44,45],
    [6,7,10,11,12,15,16,20,21,22,26,35,40,41,47],
    [8,23,25,27,31,34,36,37,43,46],
    [28,29,30,32,33,38,39,42]]
const OUTFIT_RAILS:Array[Array]=[
    [6,7,8,9,11,12,32,33,36,37,38],
    [0,1,2,3,4,5,10,14,23,28,29,35,39],
    [13,15,19,22,24,25,31,34],
    [16,17,18,20,21,26,27,30]]
const OUTFITS:Array[String]=["High summer","Oasis grower","Orchard shade","Tropical market","Coastal walk","Dry season","Potting shed","Hill shepherd","Muddy yard","Repair day","Cold snap","Riverside",
    "Patched noragi","Guayabera","Cotton kurta","Shalwar kameez","Sari","Kebaya","Barong Tagalog","Batik shirt","Áo dài","Hanbok","Tang jacket","Djellaba","Thobe","Abaya","Boubou","Agbádá","Dashiki","Huipil","Puletasi","Bandhgala","Site crew","Hill pasture","Board meeting","Wrap dress","Terrace farmer","Rice field","Nursery shift","Market day"]
const DRESS_KEYS:Array[int]=[CUT,COAT,SHIRT,CUFF,LOWER,PANTS,HAT,HAT_DYE,NECK,SCARF,HAND,GLOVE,SHOE,BOOT,SOLE,LACES,SOCK,SOCK_DYE,PACK,PACK_DYE,TRIM,PIN]
const DRESSING:Array[Array]=[
    [Garment.LINEN,14,14,7,Bottom.SHORTS,4,7,7,1,1,1,8,Foot.SANDALS,8,8,14,0,14,2,8,8,1],
    [Garment.TUNIC,7,14,1,Bottom.COTTON,14,6,15,1,7,1,8,Foot.SANDALS,8,15,14,0,14,1,8,8,0],
    [Garment.SUN,13,14,14,Bottom.ROLLED,2,8,7,4,0,2,8,Foot.TRAIL,2,11,0,0,14,1,8,8,2],
    [Garment.CAMP,1,14,14,Bottom.POCKET_SHORTS,7,11,7,1,14,1,8,Foot.ESPADRILLES,14,7,14,0,14,2,8,3,0],
    [Garment.BRETON,4,14,4,Bottom.ROLLED,7,9,4,4,3,1,8,Foot.CANVAS,3,14,14,1,14,2,8,14,0],
    [Garment.SAFARI,7,14,12,Bottom.CARGO,8,7,7,3,3,1,8,Foot.HIKING,8,15,3,0,14,1,2,8,0],
    [Garment.BIB,4,7,3,Bottom.JEANS,11,0,12,0,3,0,8,Foot.CLOGS,2,8,7,0,14,2,8,8,1],
    [Garment.ARAN,7,7,8,Bottom.BREECHES,2,1,8,2,3,2,8,Foot.WORK,8,15,0,3,7,0,8,8,0],
    [Garment.WAX,2,7,8,Bottom.WORK,8,0,8,0,0,3,8,Foot.WELLIES,2,15,7,0,14,1,8,8,2],
    [Garment.OVERALLS,4,14,11,Bottom.JEANS,11,5,7,1,0,0,8,Foot.WORK,8,15,7,0,7,2,8,12,3],
    [Garment.PUFFER,3,11,7,Bottom.JEANS,11,2,3,2,7,4,8,Foot.SNOW,8,15,0,0,14,0,8,8,0],
    [Garment.WADERS,2,7,11,Bottom.WORK,2,9,7,1,1,0,8,Foot.WELLIES,2,15,7,0,14,1,8,8,0],
    [Garment.NORAGI,4,14,13,Bottom.GATHERED,11,15,7,1,7,1,8,Foot.TRAIL,8,15,7,0,14,2,8,11,0],
    [Garment.GUAYABERA,14,14,8,Bottom.SULU,11,11,7,1,7,1,8,Foot.BROGUES,8,15,7,0,14,2,8,7,0],
    [Garment.KURTA,7,14,2,Bottom.COTTON,14,14,3,1,7,1,8,Foot.SANDALS,8,15,7,0,14,2,8,2,0],
    [Garment.KAMEEZ,6,14,3,Bottom.SHALWAR,7,12,3,1,7,1,8,Foot.CANVAS,8,15,7,0,14,2,8,7,0],
    [Garment.SARI,3,14,7,Bottom.COTTON,7,5,8,1,7,1,8,Foot.SANDALS,8,15,7,0,14,2,8,0,0],
    [Garment.KEBAYA,14,14,6,Bottom.SARONG,4,5,7,1,7,1,8,Foot.ESPADRILLES,7,15,7,0,14,2,8,6,0],
    [Garment.BARONG,14,14,7,Bottom.WORK,15,5,8,1,7,1,8,Foot.BROGUES,15,15,7,0,14,2,8,8,0],
    [Garment.BATIK,4,14,12,Bottom.WORK,11,18,15,1,7,1,8,Foot.BROGUES,8,15,7,0,14,2,8,7,0],
    [Garment.AO_DAI,3,14,0,Bottom.WIDE,14,5,7,1,7,1,8,Foot.CANVAS,7,15,7,0,14,2,8,7,0],
    [Garment.HANBOK,6,14,7,Bottom.WORK,7,5,7,1,7,1,8,Foot.CANVAS,14,15,7,0,14,2,8,3,0],
    [Garment.TANG,11,14,12,Bottom.WIDE,15,5,7,1,7,1,8,Foot.CANVAS,15,15,7,0,14,2,8,3,0],
    [Garment.DJELLABA,10,14,11,Bottom.WORK,7,16,7,1,7,1,8,Foot.SANDALS,8,15,7,0,14,2,8,7,0],
    [Garment.THOBE,14,14,13,Bottom.COTTON,14,16,14,1,7,1,8,Foot.SANDALS,11,15,7,0,14,2,8,10,0],
    [Garment.ABAYA,11,14,2,Bottom.WORK,11,12,2,1,7,1,8,Foot.CHELSEA,15,15,7,0,14,2,8,12,0],
    [Garment.BOUBOU,1,14,7,Bottom.WORK,7,13,1,1,7,1,8,Foot.SANDALS,8,15,7,0,14,2,8,0,0],
    [Garment.AGBADA,4,14,7,Bottom.COTTON,14,16,4,1,7,1,8,Foot.BROGUES,8,15,7,0,14,2,8,14,0],
    [Garment.DASHIKI,0,14,3,Bottom.WIDE,11,13,3,1,7,1,8,Foot.SANDALS,8,15,7,0,14,2,8,2,0],
    [Garment.HUIPIL,14,14,1,Bottom.WRAP,11,5,0,1,7,1,8,Foot.SANDALS,8,15,7,0,14,2,8,3,0],
    [Garment.PULETASI,5,14,6,Bottom.WORK,5,5,8,1,7,1,8,Foot.SANDALS,8,15,7,0,14,2,8,7,0],
    [Garment.BANDHGALA,11,14,8,Bottom.WORK,11,14,7,1,7,1,8,Foot.BROGUES,8,15,7,0,14,2,8,12,0],
    [Garment.HI_VIS,0,14,11,Bottom.CARGO,11,17,14,1,7,0,8,Foot.WORK,8,15,7,0,14,2,8,14,0],
    [Garment.RUANA,7,14,11,Bottom.WORK,8,0,8,1,7,1,8,Foot.WORK,8,15,7,0,14,2,8,8,0],
    [Garment.SUIT,10,14,14,Bottom.PLEATS,15,5,8,1,7,1,8,Foot.BROGUES,15,15,7,0,14,2,8,3,0],
    [Garment.DRESS,2,14,14,Bottom.WORK,7,13,0,1,7,1,8,Foot.ESPADRILLES,8,15,7,0,14,2,8,7,0],
    [Garment.FIELD,8,14,0,Bottom.GATHERED,11,19,3,1,7,0,8,Foot.HIKING,8,15,7,0,14,2,8,7,0],
    [Garment.SUN,13,14,7,Bottom.GATHERED,4,15,7,1,7,0,8,Foot.WELLIES,11,15,7,0,14,2,8,11,0],
    [Garment.APRON,2,14,8,Bottom.CARGO,8,12,13,1,7,0,8,Foot.CLOGS,3,15,7,0,14,2,8,7,0],
    [Garment.LINEN,14,14,3,Bottom.SARONG,1,13,0,1,7,1,8,Foot.SANDALS,8,15,7,0,14,2,8,0,0]]

static func outfit(look:PackedInt32Array,index:int)->PackedInt32Array:
    var result:=look.duplicate()
    for i:int in DRESS_KEYS.size():result[DRESS_KEYS[i]]=DRESSING[index][i]
    return result
