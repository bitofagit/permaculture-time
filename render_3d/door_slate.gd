extends Node3D
## Hung on the left-hand sliding door. Small enough to leave all nine
## shelves usable. Labels only re-rasterise when the writing changes.
const W:=preload("res://sim/walk.gd")
const OFFSET:=Vector2(2.17,-2.54)
const HAND:=preload("res://art/Caveat.ttf")
var writing:Array[Label3D]=[]
var last:=""
var previous:W.Common
var recent:PackedInt32Array
var visible_rows:=-1
var status:=-1

func timber(at:Vector3,span:Vector3,dye:String)->void:
    var plank:=MeshInstance3D.new()
    var box:=BoxMesh.new()
    box.size=span
    var m:=StandardMaterial3D.new()
    m.albedo_color=Color(dye)
    box.material=m
    plank.mesh=box
    plank.position=at
    add_child(plank)

func mark(y:float,px:float,tint:String)->Label3D:
    var script_label:=Label3D.new()
    script_label.font=HAND
    script_label.font_size=68
    script_label.pixel_size=px/68.
    script_label.rotation.y=PI
    script_label.position=Vector3(0,y,-.059)
    script_label.modulate=Color(tint)
    script_label.outline_size=0
    script_label.visibility_range_end=18
    add_child(script_label)
    return script_label

func setup()->void:
    position=Vector3(OFFSET.x,1.67,OFFSET.y)
    timber(Vector3.ZERO,Vector3(1.26,1.31,.077),"955635")
    timber(Vector3(0,0,-.041),Vector3(1.154,1.196,.02),"163534")
    for side:int in [-1,1]:
        timber(Vector3(.602*side,0,-.049),Vector3(.047,1.304,.038),"c79053")
        timber(Vector3(0,.612*side,-.045),Vector3(1.158,.026,.029),"efbf72")
        for end:int in [-1,1]:
            timber(Vector3(.602*side,end*.586,-.071),Vector3(.021,.023,.012),"552f1e")
    timber(Vector3(0,-.638,-.096),Vector3(1.32,.049,.196),"b97942")
    timber(Vector3(.33,-.598,-.113),Vector3(.126,.026,.025),"f7f2d6")
    timber(Vector3(-.32,-.58,-.117),Vector3(.23,.055,.099),"563323")
    timber(Vector3(-.32,-.545,-.117),Vector3(.221,.018,.094),"ac9d7b")
    mark(.461,.161,"ffe298").text="The sharing shelf"
    timber(Vector3(0,.337,-.055),Vector3(.89,.008,.005),"afc8b5")
    for i:int in 3:writing.append(mark(.205-i*.199,.101,"fff6d8"))
    writing.append(mark(-.434,.112,"b9ead9"))

func sync(w:W)->void:
    var b:=w.common
    var code:=b.mode if w.trade.rules.neighbours() else 3
    var top:=b.lines[0] if b.lines.size() else PackedInt32Array()
    if previous==b and recent==top and status==code and visible_rows==b.lines.size():return
    visible_rows=b.lines.size()
    previous=b
    recent=top
    status=code
    for i:int in 3:
        var s:=""
        if i<b.lines.size():
            var row:=b.lines[i]
            var crop:=W.Common.food_name(row[2],absi(row[3]))
            s="%s %s    %d %s"%["From" if row[3]>0 else "To",W.Trade.NAMES[row[1]],absi(row[3]),crop.to_lower()]
        elif i==0:s="Spare a little?"
        elif i==1 and b.lines.is_empty():s="Leave it on the shelf"
        writing[i].pixel_size=minf(.101/68.,1.04/maxf(1.,HAND.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,68).x))
        writing[i].text=s
    last=str(["Open to neighbours","By hand","Closed for now","Solo farm"][code])
    writing[3].text=last
