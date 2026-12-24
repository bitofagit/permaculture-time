extends RefCounted
## The wardrobe belongs to this player, outside all farm snapshots.
## Persist small, validated colour/style indices, never nodes or meshes.
## IDs are append-only. Older records inherit defaults for new fields.
const SLOTS:=8
const LIMIT:=16
enum {SKIN,SHAPE,EYES,BROWS,NOSE,DETAIL,STYLE,HAIR,BEARD,HAT,HAT_DYE,SPECS,BUILD,CUT,COAT,SCARF,PANTS,BOOT,GLOVE,PACK,TRIM,PIN,METAL,CARRY}
const LABELS:Array[String]=["Skin","Face","Eyes","Brows","Nose","Details","Hair","Hair colour","Facial hair","Headwear","Hat colour","Glasses","Build","Jacket","Jacket dye","Neckerchief","Trousers","Wellies","Gloves","Backpack","Trim","Lapel","Goggles","Carry"]
const TABS:Array[String]=["Face","Hair & hats","Clothes","Kit"]
const BREAKS:Array[int]=[0,6,12,18,24]
const DYES:=["Marigold","Teal","Hedgerow","Oxblood","Indigo","Plum","Rose","Oat","Peat","Russet","Slate","Ink","Copper","Mist"]
const PAINT:=["f5ac21","16645e","476536","972f31","35578b","613f62","ca6261","edd6a5","693c22","b54824","627575","263e44","ce7a19","90b8b2"]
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
    ["Field hat","Flat cap","Bobble hat","Straw brim","Headband","No hat"],DYES,
    ["None","Brass rounds","Dark rounds","Readers"],["Regular","Slim","Broad","Stocky"],
    ["Raincoat","Field jacket","Dungarees","Padded vest"],DYES,DYES,DYES,DYES,DYES,
    ["Bedroll","Satchel","Light"],DYES,["None","Daisy","Leaf","Badge"],
    ["Brass","Copper","Nickel","Verdigris","Gunmetal"],["Auto","On head","Around neck"]]
const SWATCH:={SKIN:SKIN_SWATCHES,
    METAL:["edb954","d88250","bdc8ce","5ba595","545d68"],
    EYES:["332523","855126","397055","36658a","637889"],
    HAIR:["513326","241e22","7f4129","b35325","eab85e","9e9892","eee5cf","28545f","903950"],
    HAT_DYE:PAINT,COAT:PAINT,SCARF:PAINT,PANTS:PAINT,BOOT:PAINT,GLOVE:PAINT,TRIM:PAINT}
const START:Array[int]=[0,0,0,0,0,0,0,0,0,0,12,0,0,0,0,1,11,2,8,0,8,0,0,0]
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
    return look[CARRY]==2 or (look[CARRY]==0 and look[HAT] in [1,3])

static func dye(look:PackedInt32Array,key:int)->String:
    var colours:Array=SWATCH[key]
    return str(colours[look[key]])

static func caption(look:PackedInt32Array,key:int)->String:
    if key==SKIN:return ""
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
