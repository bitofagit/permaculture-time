extends SubViewport
## The cabinet renders once per exhibit. Only the landing sequence animates.
const J:=preload("res://render_3d/joinery.gd")
var eye:=Camera3D.new()
var exhibit:=MeshInstance3D.new()
var chute:=MeshInstance3D.new()
var last:=""
func _ready()->void:
    size=Vector2i(560,560)
    own_world_3d=true
    transparent_bg=true
    render_target_update_mode=SubViewport.UPDATE_DISABLED
    add_child(eye)
    add_child(exhibit)
    add_child(chute)
    eye.current=true
    eye.projection=Camera3D.PROJECTION_ORTHOGONAL
    eye.environment=Environment.new()
    eye.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    eye.environment.ambient_light_color=Color("fcf3df")
    eye.environment.ambient_light_energy=.59
    var sun:=DirectionalLight3D.new()
    sun.rotation_degrees=Vector3(-58,-34,0)
    add_child(sun)
    var kit:=J.new()
    for j:int in 12:
        var a:=TAU*j/12.
        var b:=TAU*(j+1)/12.
        var p:=Vector3(cos(a),1.7,sin(a))
        var q:=Vector3(cos(b),1.7,sin(b))
        kit.tri(p,q,Vector3.UP*2.24,"DE653D" if j%2 else "FFE7A6")
        kit.rod(p,Vector3.UP*.62,.012,"FCE4AF")
    kit.box(Vector3.UP*.4,Vector3(.4,.55,.32),"384D55")
    kit.rod(Vector3.UP*.66,Vector3.UP*.9,.19,"DBAC7A")
    for side:int in [-1,1]:
        kit.beam(Vector3.UP*.52,Vector3(side*.43,.87,0),.12,"395C58")
        kit.beam(Vector3(side*.12,.31,0),Vector3(side*.14,.06,.22),.15,"593933")
    chute.mesh=kit.bake()

func display(id:String,landing:float)->void:
    if last==id and not chute.visible and landing<=0.:return
    if last!=id:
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
    chute.visible=landing>0.
    if chute.visible:
        var f:=clampf(landing/3.,0.,1.)
        chute.position=Vector3(sin(9.*f)*.57,7.*f+.65,1.4)
        chute.scale=Vector3.ONE*minf(1.,landing*3.)
        chute.rotation.z=sin(f*8.)*.13
    render_target_update_mode=SubViewport.UPDATE_ONCE
