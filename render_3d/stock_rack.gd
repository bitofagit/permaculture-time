extends Node3D
## One draw for the contents of the nine wooden bins in tools/market.py.
## Fruit is symbolic. The tally on each lip is the exact number of units.
const Trade:=preload("res://sim/trade.gd")
const SLOTS:=9
const HEIGHT:=3.83
const CENTRE:=Vector3(0,1.585,-2.09)
const ROW:=.76
const GAP:=.828
var page:=-1
var shown:Array[int]=[]
var prior:=PackedInt32Array()
var labels:Array[Label3D]=[]
var batch:=MultiMesh.new()
var lamp:=OmniLight3D.new()

func setup() -> void:
    var fruit:=SphereMesh.new()
    fruit.radial_segments=9
    fruit.rings=5
    var mat:=StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo=true
    mat.roughness=.76
    fruit.material=mat
    var contents:=MultiMeshInstance3D.new()
    batch.transform_format=MultiMesh.TRANSFORM_3D
    batch.use_colors=true
    batch.mesh=fruit
    contents.multimesh=batch
    add_child(contents)
    lamp.position=Vector3(.3,2.07,-3.13)
    lamp.light_color=Color("ffdfae")
    lamp.light_energy=2.5
    lamp.omni_range=4.6
    add_child(lamp)
    lamp.hide()
    for i:int in SLOTS:
        var l:=Label3D.new()
        l.font=preload("res://art/DMSans.ttf")
        l.font_size=42
        l.pixel_size=.0023
        l.position=lip(i)
        l.rotation.y=PI
        l.modulate=Color("ffecb2")
        l.outline_size=0
        l.hide()
        add_child(l)
        labels.append(l)

# Godot looks down local -Z. On this side of the yard screen right is -X.
static func lip(i:int) -> Vector3:
    return Vector3((1-i%3)*GAP,2.105-floori(i/3.)*ROW,-2.09)

static func frame_height(screen:Vector2)->float:
    # Leave room for both ledgers on a narrow or portrait window.
    return maxf(HEIGHT,screen.y*1.37/maxf(350.,screen.x*.5-352.))

func inspect(eye:Camera3D) -> void:
    lamp.show()
    eye.set_orthogonal(frame_height(get_viewport().get_visible_rect().size),.05,9.)
    eye.global_position=global_position+CENTRE-Vector3(0.,0.,2.85)
    eye.look_at(global_position+CENTRE)
    eye.make_current()

func part(p:Vector3,scale_m:Vector3,tone:Color,roll:float=0.) -> void:
    pieces.append(Transform3D(Basis(Vector3.BACK,roll).scaled_local(scale_m),p))
    paints.append(tone.srgb_to_linear())

var pieces:Array[Transform3D]=[]
var paints:=PackedColorArray()
func fill(i:int,k:int,amount:int) -> void:
    var id:=Trade.Garden.cards[k].id
    var at:=lip(i)+Vector3(0,.135,.225)
    if id in ["rosemary","white_clover","nettle","alder","water_mint","heather","grass","willow","bracken","reed","dandelion","comfrey_b14","himalayan_balsam"]:
        # Upright bundles of nursery stock. Vary the tips with the crop.
        var tips:=Color("bc86ac") if id in ["heather","comfrey_b14","himalayan_balsam"] else Color("95b956")
        for j:int in 9:
            var x:=(j-4)*.067
            var lean:=x*.9
            var p:=at+Vector3(x,.018+.074*sin(j*4.),-.04*(j%2))
            part(p,Vector3(.027,.42,.03),Color("73904b"),lean)
            for side:int in [-1,1]:
                part(p+Vector3(.039*side,.05,.0),Vector3(.085,.17,.07),Color("668441"),side*.56)
            part(p+Vector3(.17*lean,.184,0.),Vector3(.083,.158,.077),tips,lean)
        return
    if id in ["winter_cabbage","lettuce","squash"]:
        var tone:=Color("e59436") if id=="squash" else Color("94bb4e")
        var count:=1 if amount<2 else 2
        for j:int in count:
            var p:=at+Vector3((j-.5)*.33 if count==2 else 0.,j*.05,0.)
            part(p,Vector3(.32,.356,.32),tone.lightened(.22))
            for n:int in 7:
                var a:=TAU*n/7.
                part(p+Vector3(.107*sin(a),-.021,.102*cos(a)),Vector3(.139,.32,.138),tone.darkened(.11*(n%3)),sin(a)*.48)
        return
    var color:=Color("8cbd45")
    match id:
        "apple","tomato","alpine_strawberry":color=Color("cf452b")
        "damson","blackcurrant","bramble":color=Color("724384")
        "potato","hazel":color=Color("ca8e52")
        "carrot","sweetcorn":color=Color("ff9b29")
        "daikon","wild_garlic":color=Color("f7e5bf")
        "yorkshire_rhubarb":color=Color("da5764")
    for j:int in mini(amount,9):
        var row:=floori(j/3.)
        var p:=at+Vector3(((j+1)%3-1)*.202,.112*row-.046,.055*(row%2))
        var tint:=color.lightened(.07*(j%3))
        if id in ["carrot","sweetcorn","daikon","yorkshire_rhubarb","broad_bean","climbing_bean"]:
            part(p,Vector3(.131,.37,.121),tint,.29)
            part(p+Vector3(.049,.182,0.),Vector3(.09,.123,.087),Color("85ad48"),-.21)
        else:
            part(p,Vector3(.22,.209,.21),tint)
            part(p+Vector3(.024,.11,0.),Vector3(.11,.047,.065),Color("769537"),.51)

func update(barn:PackedInt32Array,list:Array[int]=[],offset:int=-1) -> void:
    # Outside, only stored crops occupy the rack. Inside, include the
    # basket in the same order so a transfer never shifts the active bin.
    if prior==barn and page==offset and (offset<0 or shown==list):return
    prior=barn.duplicate()
    page=offset
    shown=list.duplicate()
    if page<0:
        for k:int in barn.size():
            if barn[k]>0:shown.append(k)
    pieces.clear()
    paints.clear()
    for l:Label3D in labels:l.hide()
    for i:int in SLOTS:
        var index:=maxi(0,page)+i
        if index>=shown.size():break
        var k:=shown[index]
        if barn[k]>0:
            fill(i,k,barn[k])
            if page<0:
                labels[i].text=str(barn[k])
                labels[i].show()
    batch.instance_count=pieces.size()
    for n:int in pieces.size():
        batch.set_instance_transform(n,pieces[n])
        batch.set_instance_color(n,paints[n])
