extends SubViewport
## The cabinet renders once per exhibit.
const J:=preload("res://render_3d/joinery.gd")
var eye:=Camera3D.new()
var exhibit:=MeshInstance3D.new()
var last:=""
func _ready()->void:
    size=Vector2i(560,560)
    own_world_3d=true
    transparent_bg=true
    render_target_update_mode=SubViewport.UPDATE_DISABLED
    add_child(eye)
    add_child(exhibit)
    eye.current=true
    eye.projection=Camera3D.PROJECTION_ORTHOGONAL
    eye.environment=Environment.new()
    eye.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    eye.environment.ambient_light_color=Color("fcf3df")
    eye.environment.ambient_light_energy=.59
    var sun:=DirectionalLight3D.new()
    sun.rotation_degrees=Vector3(-58,-34,0)
    add_child(sun)

func display(id:String)->void:
    if last==id:return
    last=id
    var src:=load("res://render_3d/works/"+id+".gd") as GDScript
    var model:J=src.new()
    exhibit.mesh=model.bake()
    var box:=exhibit.mesh.get_aabb()
    exhibit.position=-box.get_center()
    eye.position=Vector3(.52,.74,1.)*14.
    eye.look_at(Vector3.ZERO)
    var extent:=Vector2.ZERO
    for j:int in 8:
        var p:=eye.to_local(exhibit.position+box.get_endpoint(j))
        extent=extent.max(Vector2(p.x,p.y).abs())
    eye.size=maxf(extent.x,extent.y)*2.18
    render_target_update_mode=SubViewport.UPDATE_ONCE
