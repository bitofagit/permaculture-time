extends RefCounted
## Two generations per file. Replacing a slot never writes to its last
## readable generation. Both sides of a time hop share one file and serial.
const W:=preload("res://sim/walk.gd")
const Clock:=preload("res://sim/timeline.gd")
const V:=preload("res://sim/valley.gd")
const G:=preload("res://sim/garden.gd")
const Trace:=preload("res://sim/soil_trace.gd")
const MAGIC:=0x46533450
const VERSION:=1
const LIMIT:=16*1024*1024
const KEYS:Array[String]=["resume","before","after","one","two","three"]
const TITLES:Array[String]=["Autosave","Before hop","After hop","Farm 1","Farm 2","Farm 3"]
const GROUPS:Array[String]=["resume","hop","one","two","three"]
var folder:=""
var schema:Dictionary={}
var view_schema:Dictionary={}
var pose_schema:Array=[]
var rows:Dictionary={}
var latest:=""
var last_serial:=0
var message:=""
var incompatible:=false

static func location() -> String:
    # Adjacent versioned T7 playtests share a single directory. A standalone
    # copy or editor keeps saves in the OS user-data directory.
    var parent:=OS.get_executable_path().get_base_dir()
    if OS.get_name()=="macOS":parent=parent.path_join("../../..").simplify_path()
    var shelf:=parent.get_base_dir()
    if not OS.has_feature("editor") and shelf.get_file()=="Playtests" and parent.get_file().begins_with("Mossbeck "):
        return shelf.path_join("Farm saves")
    return ProjectSettings.globalize_path("user://farms")

func setup(root:String,w:W,view:Dictionary,posture:PackedByteArray) -> void:
    folder=root
    # Use the running version's actual properties as allowlists. Restore()
    # must never set arbitrary Node properties supplied by a saved file.
    schema={"walk":w.values(w),"field":w.values(w.water),"trade":w.values(w.trade),"garden":w.garden.pack()}
    view_schema=view
    pose_schema=bytes_to_var(posture)
    scan()

static func same_shape(value:Variant,example:Dictionary) -> bool:
    if not value is Dictionary:return false
    var d:Dictionary=value
    if d.size()!=example.size():return false
    for k:String in example:
        if not d.has(k) or typeof(d[k])!=typeof(example[k]):return false
        if d[k] is float:
            var num:float=d[k]
            if not is_finite(num):return false
    return true

static func length_of(a:Variant) -> int:
    # All callers check the array type against the schema first.
    return len(a)

func valid_world(raw:PackedByteArray) -> bool:
    var decoded:Variant=bytes_to_var(raw)
    if not decoded is Dictionary:return false
    var data:Dictionary=decoded
    if data.has("diary") and not W.Notes.valid(data.diary):return false
    if data.has("home") and not W.Home.valid(data.home):return false
    if data.has("scenario") and not preload("res://sim/scenario.gd").valid(data.scenario):return false
    for section:String in ["walk","field","trade"]:
        var expected_section:Dictionary=schema[section]
        if not same_shape(data.get(section),expected_section):return false
    var walk:Dictionary=data.walk
    var field:Dictionary=data.field
    var trade:Dictionary=data.trade
    if walk.minute<0 or walk.mode not in [0,1,2] or walk.held not in range(6):return false
    var saved_minute:int=walk.minute
    if data.has("web") and not G.Web.valid(data.web,floori(saved_minute/1440.)):return false
    if walk.flag< -1 or walk.flag>=V.COUNT or len(walk.experience)!=6:return false
    if len(walk.survey)!=V.COUNT or walk.valid!=schema.walk.valid:return false
    if walk.tree_species!=schema.walk.tree_species or walk.tree_years_at_start!=schema.walk.tree_years_at_start:return false
    for point:Vector2 in [walk.player,walk.helper]:
        if not point.is_finite() or maxf(absf(point.x),absf(point.y))>40.:return false
    if len(walk.orders)>120:return false
    for code:int in walk.orders:
        if code<V.COUNT or code>=(G.PLANT+6*G.TYPES)*V.COUNT:return false
    for k:String in field:
        if typeof(field[k]) in [TYPE_PACKED_INT32_ARRAY,TYPE_PACKED_INT64_ARRAY] and length_of(field[k])!=length_of(schema.field[k]):return false
    if field.roof!=schema.field.roof or field.outlet!=schema.field.outlet:return false
    if len(trade.requests)!=2 or len(trade.barn)!=G.TYPES or len(trade.cart)!=G.TYPES:return false
    if not data.get("garden") is Array or not data.get("traces") is PackedByteArray:return false
    var garden:Array=data.garden
    var model:Array=schema.garden
    if garden.size()!=model.size():return false
    for i:int in model.size():
        if typeof(garden[i])!=typeof(model[i]):return false
    var count:=len(garden[0])
    if count<1 or count>G.LIMIT or len(garden[5])!=G.TYPES:return false
    for i:int in garden.size():
        if i not in [5,6] and len(garden[i])!=count:return false
    for kind:int in garden[0]:
        if kind<0 or kind>=G.TYPES:return false
    for site:Vector2 in garden[1]:
        if not site.is_finite() or maxf(absf(site.x),absf(site.y))>40.:return false
    for group:int in garden[4]:
        if group< -1 or group>=G.GROUPS.size():return false
    var marks:PackedByteArray=data.traces
    var pixels:=Trace.SIDE*Trace.SIDE*2
    return marks.is_empty() or marks.decompress(pixels,FileAccess.COMPRESSION_ZSTD).size()==pixels

func valid_record(value:Variant) -> bool:
    if not value is Dictionary:return false
    var d:Dictionary=value
    if not d.get("world") is PackedByteArray or not d.get("actor") is PackedByteArray:return false
    if not d.get("rate") is int or not d.get("paused") is bool or not d.get("part") is float:return false
    if d.rate not in range(Clock.RATES.size()) or not (d.part>=0. and d.part<1.):return false
    if not same_shape(d.get("view"),view_schema):return false
    var view:Dictionary=d.view
    if view.kind not in range(4) or view.optic not in range(5) or view.layer not in range(4):return false
    if view.packet< -1 or view.packet>=G.TYPES or view.stage not in range(6):return false
    if view.brush<0 or view.brush>=G.PLANT+G.TYPES*6:return false
    if view.previous not in [0,1,2]:return false
    var pose:PackedByteArray=d.actor
    var actor:Variant=bytes_to_var(pose)
    if not actor is Array or len(actor)!=2:return false
    var parts:Array=actor
    for i:int in 2:
        var shape:Dictionary=pose_schema[i]
        if not same_shape(parts[i],shape):return false
    var trees:Dictionary=schema.walk.tree_species
    if parts[1].clamber>0. and not trees.has(parts[1].tree):return false
    var raw:PackedByteArray=d.world
    return valid_world(raw)

static func digest(bytes:PackedByteArray) -> PackedByteArray:
    var ctx:=HashingContext.new()
    ctx.start(HashingContext.HASH_SHA256)
    ctx.update(bytes)
    return ctx.finish()

static func members(group:String) -> Array:
    return ["before","after"] if group=="hop" else [group]

func path(group:String,bank:int) -> String:
    return folder.path_join("%s-%d.moss"%[group,bank])

func read_bank(filename:String,group:String) -> Dictionary:
    if not FileAccess.file_exists(filename):return {}
    var f:=FileAccess.open(filename,FileAccess.READ)
    if not f or f.get_length()<44 or f.get_length()>LIMIT+44 or f.get_32()!=MAGIC:return {}
    if f.get_32()!=VERSION:
        incompatible=true
        return {}
    var n:=f.get_32()
    if n<=0 or n+44!=f.get_length():return {}
    var expected:=f.get_buffer(32)
    var bytes:=f.get_buffer(n)
    f.close()
    if bytes.size()!=n or digest(bytes)!=expected:return {}
    # bytes_to_var without object support only. No ResourceLoader, scripts
    # or object deserialisation are involved in reading a farm.
    var payload:Variant=bytes_to_var(bytes)
    if not payload is Dictionary:return {}
    var data:Dictionary=payload
    if not data.get("serial") is int or not data.get("saved") is String or not data.get("records") is Dictionary:return {}
    var items:Dictionary=data.records
    if items.size()!=members(group).size():return {}
    for key:String in members(group):
        if not valid_record(items.get(key)):return {}
    return data

func newest(group:String) -> Dictionary:
    var best:Dictionary={}
    incompatible=false
    var damage:=false
    for bank:int in 2:
        var filename:=path(group,bank)
        if not FileAccess.file_exists(filename):continue
        var data:=read_bank(filename,group)
        if data.is_empty():
            damage=true
            continue
        if data.serial>best.get("serial",-1):
            best=data
            best.bank=bank
    if not best.is_empty():best.recovered=damage
    return best

func scan() -> void:
    rows.clear()
    latest=""
    var high:=-1
    for group:String in GROUPS:
        var data:=newest(group)
        if data.is_empty():
            if FileAccess.file_exists(path(group,0)) or FileAccess.file_exists(path(group,1)):
                for key:String in members(group):rows[key]={"error":"Different save version" if incompatible else "Unreadable save"}
            continue
        var serial:int=data.serial
        last_serial=maxi(last_serial,serial)
        for key:String in members(group):
            var save:Dictionary=data.records[key]
            var raw:PackedByteArray=save.world
            var snapshot:Dictionary=bytes_to_var(raw)
            var minute:int=snapshot.walk.minute
            var part:float=save.part
            var stamp:="%s:%02d"%[W.stamp(minute),floori(part*60.+Clock.EPS)]
            var label:="Year %d   ·   %s   ·   %s   ·   %d p"%[1+floori(minute/Clock.YEAR),stamp,W.MODES[snapshot.walk.mode],snapshot.trade.pennies]
            rows[key]={"label":label,"saved":data.saved,"recovered":data.recovered,"serial":serial}
            if key!="before" and serial>high:
                high=serial
                latest=key

func open_record(key:String) -> Dictionary:
    if not KEYS.has(key):return {}
    var data:=newest("hop" if key in ["before","after"] else key)
    if data.is_empty():return {}
    # If the file changed since the menu was drawn, refresh the listing
    # instead of loading a different moment under the old date.
    var row:Dictionary=rows.get(key,{})
    if data.serial!=row.get("serial",-1):return {}
    return data.records[key]

func write(group:String,records:Dictionary) -> bool:
    message="Couldn’t save. Check free space and that the save folder is writable."
    if folder.is_empty() or not GROUPS.has(group):return false
    if FileAccess.file_exists(folder) or FileAccess.file_exists(folder.get_base_dir()):return false
    if not DirAccess.dir_exists_absolute(folder) and DirAccess.make_dir_recursive_absolute(folder)!=OK:return false
    var prior:=newest(group)
    if incompatible:
        message="These saves need another version of Mossbeck. They have been left alone."
        return false
    var bank:int=prior.get("bank",1)
    var target:=path(group,1-bank)
    var part:=target+".part"
    var when:=Time.get_datetime_string_from_system(false,true)
    var old:int=prior.get("serial",0)
    var serial:=maxi(maxi(last_serial,old)+1,int(Time.get_unix_time_from_system()*1000000.))
    var bytes:=var_to_bytes({"records":records,"serial":serial,"saved":when})
    if bytes.size()>LIMIT:return false
    var f:=FileAccess.open(part,FileAccess.WRITE)
    if not f:return false
    f.store_32(MAGIC)
    f.store_32(VERSION)
    f.store_32(bytes.size())
    f.store_buffer(digest(bytes))
    f.store_buffer(bytes)
    f.flush()
    var ok:=f.get_error()==OK
    f.close()
    if not ok or read_bank(part,group).get("serial",-1)!=serial:return false
    if DirAccess.rename_absolute(part,target)!=OK:return false
    last_serial=serial
    message=""
    return true
