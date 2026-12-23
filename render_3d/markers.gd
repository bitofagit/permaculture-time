class_name FieldMarks
extends Node3D
const V:=preload("res://sim/valley.gd")
const Walk:=preload("res://sim/walk.gd")
var flag:=Node3D.new()
var cursor:=Node3D.new()
var flows:=MeshInstance3D.new()
var flow_mesh:=ImmediateMesh.new()
var stream:=StandardMaterial3D.new()
var near_ring:MeshInstance3D
var ring_material:=StandardMaterial3D.new()

func post(at:Vector3,dims:Vector3,shade:Color) -> void:
    var block:=BoxMesh.new()
    block.size=dims
    var mat:=StandardMaterial3D.new()
    mat.albedo_color=shade
    var m:=MeshInstance3D.new()
    block.material=mat
    m.mesh=block
    flag.add_child(m)
    m.position=at

func _ready() -> void:
    add_child(flag)
    add_child(cursor)
    add_child(flows)
    flag.visible=false
    post(Vector3(0,.98,0),Vector3(.045,2.03,.045),Color("976132"))
    post(Vector3(0,2.03,0),Vector3(.096,.096,.096),Color("ffe498"))
    post(Vector3(.365,1.76,0),Vector3(.73,.37,.028),Color("ea4815"))
    post(Vector3(.134,1.76,0),Vector3(.085,.37,.040),Color("fce39c"))
    var mesh:=TorusMesh.new()
    mesh.inner_radius=.47
    mesh.outer_radius=.54
    mesh.rings=36
    mesh.ring_segments=6
    ring_material.albedo_color=Color("ffda71")
    ring_material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    ring_material.emission_enabled=true
    ring_material.emission=Color("cc902a")
    mesh.material=ring_material
    near_ring=MeshInstance3D.new()
    near_ring.mesh=mesh
    cursor.add_child(near_ring)
    flows.mesh=flow_mesh
    flows.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    stream.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    stream.albedo_color=Color("aeffff")
    stream.cull_mode=BaseMaterial3D.CULL_DISABLED

func sync(walk:Walk,aim:Vector2,hover:float,elapsed:float,hud:bool) -> void:
    flag.visible=walk.flag>=0
    if flag.visible:flag.position=V.point(V.position_of(walk.flag),walk.water.offset(V.position_of(walk.flag)))
    cursor.visible=hud
    cursor.position=V.point(aim,.21+walk.water.offset(aim)+walk.volume_at(aim))
    var slope:=Vector3(V.height(aim.x-.5,aim.y)-V.height(aim.x+.5,aim.y),1.,V.height(aim.x,aim.y-.5)-V.height(aim.x,aim.y+.5))
    cursor.quaternion=Quaternion(Vector3.UP,slope.normalized())
    cursor.scale=Vector3.ONE*(.94+.043*sin(elapsed*3.)+hover)
    var mat:=ring_material
    mat.albedo_color=Color("ffda71") if walk.flag<0 else Color("aee2dd")
    flows.visible=hover>.55 and hud

func draw_streams(walk:Walk,elapsed:float) -> void:
    flow_mesh.clear_surfaces()
    if not flows.visible:return
    var engaged:=false
    for j:int in range(-36,37,3):
        for i:int in range(-36,37,3):
            var p:=Vector2(i,j)
            var id:=V.cell(p)
            var dest:=walk.water.target[id]
            if walk.survey[id]<1 and walk.mode==Walk.Mode.FARM:continue
            # A downhill slope can be dry. Only show a transfer that actually happened.
            if walk.water.flow[id]<35 or dest<0 or dest==id:continue
            if walk.water.surface[id]>50000 and walk.water.flow[id]<1000:continue
            var d:=(V.position_of(dest)-p).normalized()
            if d.is_zero_approx():continue
            if not engaged:
                flow_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,stream)
                engaged=true
            var point:=p+d*(fposmod(elapsed*.8,1.)-.5)
            for s:float in [-1.,1.]:
                var arm:=point-d*.72+d.orthogonal()*.43*s
                for q:Vector2 in [point,arm,point-d*.32]:
                    flow_mesh.surface_add_vertex(V.point(q,.32+walk.volume_at(q)+walk.water.offset(q)))
    if engaged:flow_mesh.surface_end()
