extends RefCounted
## Course credit is independent of a farm, including its timeline and mode.
## A stable key holds the best clue count and a separate return stamp.
const Card:=preload("res://sim/field_lesson.gd")
var cards:Array[Card]=[]
var grades:Dictionary[String,int]={}
var returns:Dictionary[String,bool]={}
var independent:Dictionary[String,bool]={}
var path:=""
var warning:=""
var selected:=0

func _init()->void:
    for i:int in Card.COUNT:cards.append(Card.new(i))

## Read Inspector Gardener progress from the player's course file. This is why
## rewinding one farm never undoes an inspection in another garden.
func setup(folder:String)->void:
    if folder=="":return
    var file:=folder.path_join("field-course.cfg")
    if path==file:return
    path=file
    grades.clear()
    returns.clear()
    independent.clear()
    warning=""
    var record:=ConfigFile.new()
    if FileAccess.file_exists(path):
        if record.load(path)!=OK or record.get_value("course","version",0)!=1:
            warning="Unreadable record kept. Progress is temporary."
            path=""
            return
        for card:Card in cards:
            var value:Variant=record.get_value("visits",card.key,0)
            if value is int and value in range(2,5):
                grades[card.key]=value
                var mark:Variant=record.get_value("returns",card.key,false)
                if mark is bool and mark:returns[card.key]=true
                var seal:Variant=record.get_value("independent",card.key,false)
                if seal is bool and seal:independent[card.key]=true
    selected=next(0)

func next(start:int)->int:
    for i:int in cards.size():
        var idx:=posmod(start+i,cards.size())
        if not grades.has(cards[idx].key):return idx
    return posmod(start,cards.size())

func record_return(id:int)->void:
    var key:=cards[id].key
    if not grades.has(key):return
    if returns.has(key) and warning.is_empty():return
    returns[key]=true
    persist()

func record_visit(id:int,count:int,own_evidence:bool=false)->void:
    if count<2 or count>4:return
    var key:=cards[id].key
    if own_evidence and not independent.has(key):independent[key]=true
    elif count<=grades.get(key,0) and warning.is_empty():return
    grades[key]=maxi(count,grades[key] if grades.has(key) else 0)
    persist()

func persist()->void:
    if path=="":return
    var record:=ConfigFile.new()
    record.set_value("course","version",1)
    for k:String in grades:record.set_value("visits",k,grades[k])
    for k:String in returns:record.set_value("returns",k,true)
    for k:String in independent:record.set_value("independent",k,true)
    var temp:=path+".new"
    warning="Couldn’t save this mark. Kept for this session."
    if DirAccess.make_dir_recursive_absolute(path.get_base_dir())!=OK:return
    if record.save(temp)!=OK:return
    if DirAccess.rename_absolute(temp,path)==OK:warning=""

# Resolve the partner at page turn, never per frame of the 3D walk.
# Stable lesson keys keep links intact if the catalogue is reordered.
const PAIRS:=[["hoof","salt"],["hunters","gust"],["heap","mulch"],["turn","rill"],["layers","nurse"],["rest","return"]]
func partner()->int:
    var key:=cards[selected].key
    for pair:Array in PAIRS:
        if key not in pair:continue
        for i:int in cards.size():
            if i!=selected and cards[i].key in pair:return i
    return selected
