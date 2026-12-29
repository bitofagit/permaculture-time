extends Node3D
## One transient specimen per planting brush. Nothing here touches farm state.
const Form:=preload("res://render_3d/plant_form.gd")
const G:=preload("res://sim/garden.gd")
var kind:=-1
var plant:Node3D
var seed:=kernel()
var coil:=MeshInstance3D.new()
var last_curve:Array=[]
const Runner:=preload("res://render_3d/runners.gd")
var leaves:=ShaderMaterial.new()
var flowers:=ShaderMaterial.new()

static func kernel() -> MeshInstance3D:
    var mesh:=SphereMesh.new()
    mesh.radial_segments=24
    mesh.rings=12
    var bean:=MeshInstance3D.new()
    bean.mesh=mesh
    bean.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    bean.material_override=preload("res://render_3d/kernel.tres")
    bean.rotation=Vector3(.1,.27,-1.18)
    return bean

func _ready() -> void:
    visible=false
    add_child(seed)
    coil.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    coil.material_override=leaves
    add_child(coil)
    coil.hide()
    for mat:ShaderMaterial in [leaves,flowers]:
        mat.shader=preload("res://render_3d/seedling.gdshader")
    flowers.set_shader_parameter("bloom",true)
    flowers.render_priority=1

func select(id:int,specimen:Node3D) -> void:
    if plant:
        plant.hide()
        plant.queue_free()
    plant=specimen
    kind=id
    add_child(plant)
    for child:Node in plant.find_children("*","MeshInstance3D",true,false):
        var piece:=child as MeshInstance3D
        piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        piece.material_override=flowers if str(piece.name).begins_with("Display") else leaves
    plant.scale=Vector3.ONE*G.cards[kind].height

func place(root:Vector3,distance:float,legal:bool) -> void:
    position=root
    plant.rotation.y=root.x*4.+root.z
    var size:=clampf(distance*.019,.108,.50)
    seed.scale=Vector3(1.16,.86,1.06)*size
    seed.position=Vector3.UP*(.058+size*.5)
    seed.visible=legal
    for mat:ShaderMaterial in [leaves,flowers]:mat.set_shader_parameter("blocked",not legal)
    grow(1.)

## Turn a fraction from zero to one into the six stages numbered zero through five.
## Amount sets maturity, vigour changes size and lean tilts the plant. This changes
## the ghost only.
func grow(amount:float,vigour:float=1.,lean:float=0.) -> void:
    coil.hide()
    plant.visible=amount>.012
    Form.parts(plant,amount*5.)
    plant.rotation.x=lean
    plant.scale=Vector3(vigour,vigour,vigour)*G.cards[kind].height*Form.scale_at(G.cards[kind],amount*5.)
    for mat:ShaderMaterial in [leaves,flowers]:
        mat.set_shader_parameter("growth",amount)
        mat.set_shader_parameter("vigour",vigour)

# Show the actual curve over the bed. X and the book keep the upright
# specimen for comparison. Throttle cursor motion to five-centimetre steps.
func coil_at(g:G,p:Vector2,phase:float,vigour:float)->void:
    plant.hide()
    coil.visible=phase>=1.
    if not coil.visible:return
    var point:=p.snapped(Vector2.ONE*.05)
    var host:=g.support(p)
    var up:=Vector3.INF
    if host>=0:
        var h:=g.card(host).height*Form.scale_at(g.card(host),g.card(host).phase(g.ages[host]))*g.vigour[host]
        up=G.V.point(g.sites[host],h)-G.V.point(point)
    var length:=snappedf(2.2*vigour*Form.scale_at(G.cards[kind],phase),.045)
    var key:=[point,up,length,floori(phase)]
    if key==last_curve:return
    last_curve=key
    coil.mesh=Runner.new().bean(point,phase,length,up)
