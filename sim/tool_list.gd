class_name ShedList
extends RefCounted

const W:=preload("res://sim/walk.gd")
const SIZE:=5
const FILE:="user://mossbeck_tool_rack.json"
const CATEGORIES:Array[String]=["All tools","Favourites","In my kit"]
const DESCRIPTIONS:Array[String]=[
    "",
    "Lift the turf and dig 20 cm per stroke. The deepest cut is 60 cm.",
    "Level the surface back to its original height and break up the topsoil.",
    "Open a shallow furrow to guide rain along your row.",
    "Loosen a wide strip. Hold the mouse button and steer in a gentle curve.",
    "Apply up to 8 L. Water comes from the butt first, then the well."
]
var pins:=PackedInt32Array([1,2,3,4,5])
var selected:=1
var category:=0
var page:=0
var path:=""

func load_preferences(file:String) -> void:
    path=file
    if path=="" or not FileAccess.file_exists(path):return
    var parser:=JSON.new()
    if parser.parse(FileAccess.get_file_as_string(path))!=OK:return
    var data:Variant=parser.data
    if not data is Array:return
    var ids:Array=data
    if ids.size()!=SIZE:return
    var slots:=PackedInt32Array()
    for value:Variant in ids:
        if not value is String:return
        var id:=0 if value=="" else W.TOOLS.find(value)
        if id<0 or (id>0 and slots.has(id)):return
        slots.append(id)
    pins=slots

func toggle(t:int) -> String:
    if t<1 or t>=W.TOOLS.size():return ""
    var pos:=pins.find(t)
    if pos>=0:pins[pos]=0
    else:
        pos=pins.find(0)
        if pos<0:return "All five hooks are full. Unstar a tool first."
        if t<=SIZE and pins[t-1]==0:pos=t-1
        pins[pos]=t
    if path!="":
        var names:Array[String]=[]
        for id:int in pins:names.append(W.TOOLS[id] if id>0 else "")
        var f:=FileAccess.open(path,FileAccess.WRITE)
        if not f:return "Could only save these favourites for this visit."
        f.store_string(JSON.stringify(names))
        f.close()
    return ""

func entries(w:W) -> Array[int]:
    var result:Array[int]=[]
    for t:int in range(1,W.TOOLS.size()):
        if category==1 and not pins.has(t):continue
        if category==2 and not (w.kit&(1<<t)):continue
        result.append(t)
    return result

func refresh(w:W) -> void:
    var all:=entries(w)
    page=clampi(page,0,maxi(0,ceili(all.size()/float(SIZE))-1))
    var row:=all.find(selected)
    if row<page*SIZE or row>=(page+1)*SIZE:
        selected=all[page*SIZE] if not all.is_empty() else 0

func open(w:W,preferred:int) -> void:
    category=0
    selected=preferred if preferred>0 else (w.held if w.held else 1)
    page=floori((selected-1)/float(SIZE))
    refresh(w)

func location(w:W,t:int) -> String:
    if w.held==t:return "Equipped"
    if w.kit&(1<<t):return "In your kit"
    var slot:=pins.find(t)
    return "Hook %d"%(slot+1) if slot>=0 else "In storage"
