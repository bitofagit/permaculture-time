extends SubViewport
const Form:=preload("res://render_3d/plant_form.gd")
const Crops:=preload("res://render_3d/crops.gd")
var camera:=Camera3D.new()
var magnification:=1.
var height_m:=0.
var model_height:=0.
var spinning:=true
var plant:Node3D
var pivot:=Node3D.new()
var current:=-1
var full_size:=Vector3.ONE
var centre:=Vector3.ZERO

func _ready() -> void:
    size=Vector2i(600,600)
    own_world_3d=true
    transparent_bg=true
    msaa_3d=Viewport.MSAA_4X
    render_target_update_mode=SubViewport.UPDATE_DISABLED
    add_child(pivot)
    camera.current=true
    camera.projection=Camera3D.PROJECTION_ORTHOGONAL
    camera.size=2.28
    camera.environment=Environment.new()
    camera.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    camera.environment.ambient_light_color=Color("edf1da")
    camera.environment.ambient_light_energy=.41
    camera.position=Vector3(0,1.35,4.)
    add_child(camera)
    camera.look_at(Vector3.ZERO)
    for i:int in 2:
        var light:=DirectionalLight3D.new()
        light.rotation_degrees=Vector3(-44.,-46.+155.*i,0.)
        light.light_energy=1.23 if i==0 else .49
        light.shadow_enabled=i==0
        add_child(light)

func show_plant(id:int) -> void:
    if id==current:return
    current=id
    if plant:
        plant.queue_free()
        plant=null
    render_target_update_mode=SubViewport.UPDATE_DISABLED if id<0 else SubViewport.UPDATE_ALWAYS
    if id<0:return
    plant=Crops.model(id)
    pivot.add_child(plant)
    fit()
    pivot.rotation.y=.45

func fit() -> void:
    plant.position=Vector3.ZERO
    plant.scale=Vector3.ONE
    var bounds:=AABB()
    for child:Node in plant.find_children("*","MeshInstance3D",true,false):
        var piece:=child as MeshInstance3D
        if not piece.visible:continue
        var box:=(plant.global_transform.affine_inverse()*piece.global_transform)*piece.get_aabb()
        bounds=bounds.merge(box) if bounds.has_volume() else box
    model_height=bounds.size.y
    var ratio:=1.82/maxf(.01,bounds.size[bounds.get_longest_axis_index()])
    plant.scale=Vector3.ONE*ratio
    plant.position=-bounds.get_center()*ratio
    full_size=plant.scale
    centre=plant.position

func grow(age:float,vigour:float=1.,lean:float=0.) -> void:
    if not plant:return
    plant.visible=age>.012
    plant.rotation.x=lean
    var amount:=vigour*Form.scale_at(Crops.G.cards[current],age*5.)
    plant.scale=full_size*amount
    plant.position=centre*amount+Vector3.DOWN*.87*(1.-amount)
    Form.parts(plant,age*5.)

func _process(delta:float) -> void:
    if current>=0 and spinning:pivot.rotation.y+=delta*.37

func study_stage(phase:int) -> void:
    Form.parts(plant,float(phase))
    fit()
    var card:=Crops.G.cards[current]
    var fraction:=Form.scale_at(card,phase)
    height_m=model_height*card.height*fraction
    # Keep small shoots legible while preserving a sense of growing height.
    var framing:=.47+.53*fraction
    plant.scale=full_size*framing
    plant.position=centre*framing+Vector3.DOWN*.67*(1.-framing)
    zoom_to(1.)

func zoom_to(value:float) -> void:
    magnification=clampf(value,1.,3.4)
    camera.size=2.28/magnification

func turn(by:Vector2) -> void:
    spinning=false
    pivot.rotation.y+=by.x*.012
    pivot.rotation.x=clampf(pivot.rotation.x+by.y*.009,-.65,1.15)

func study_mode(active:bool) -> void:
    size=Vector2i(1024,1024) if active else Vector2i(600,600)
    spinning=true
    pivot.rotation=Vector3(0,.45,0)
    study_stage(5)
