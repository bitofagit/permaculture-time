extends SubViewport
const Crops:=preload("res://render_3d/crops.gd")
var plant:Node3D
var pivot:=Node3D.new()
var current:=-1
var full_size:=Vector3.ONE
var centre:=Vector3.ZERO

func _ready() -> void:
    size=Vector2i(600,600)
    own_world_3d=true
    transparent_bg=true
    msaa_3d=Viewport.MSAA_2X
    render_target_update_mode=SubViewport.UPDATE_DISABLED
    add_child(pivot)
    var camera:=Camera3D.new()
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
        light.light_energy=1.48 if i==0 else .82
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
    var bounds:=AABB()
    for child:Node in plant.find_children("*","MeshInstance3D",true,false):
        var piece:=child as MeshInstance3D
        var box:=(plant.global_transform.affine_inverse()*piece.global_transform)*piece.get_aabb()
        bounds=bounds.merge(box) if bounds.has_volume() else box
    var ratio:=1.82/maxf(.01,bounds.size[bounds.get_longest_axis_index()])
    plant.scale=Vector3.ONE*ratio
    plant.position=-bounds.get_center()*ratio
    pivot.rotation.y=.45
    full_size=plant.scale
    centre=plant.position

func grow(age:float) -> void:
    if not plant:return
    plant.visible=age>.012
    var amount:=maxf(age,.01)
    plant.scale=full_size*Vector3(amount*amount,amount,amount*amount)
    plant.position=centre*amount+Vector3.DOWN*.87*(1.-amount)
    for child:Node in plant.get_children():
        if child is Node3D and str(child.name).begins_with("Display"):
            (child as Node3D).visible=age>=.72

func _process(delta:float) -> void:
    if current>=0:pivot.rotation.y+=delta*.37
