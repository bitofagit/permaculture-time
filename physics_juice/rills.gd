class_name Rills
extends Node3D
## Flecks follow the most recent cell transfers. No mass is added here.
const V:=preload("res://sim/valley.gd")
const Walk:=preload("res://sim/walk.gd")
var tracer:=MeshInstance3D.new()
var mesh:=ImmediateMesh.new()
var foam:=StandardMaterial3D.new()
var strength:=0.
var centre:=Vector3.ZERO
var streaks:=PackedInt32Array()

func _ready() -> void:
    foam.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    foam.cull_mode=BaseMaterial3D.CULL_DISABLED
    foam.albedo_color=Color("cdebe2")
    tracer.mesh=mesh
    tracer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(tracer)

## Choose nearby shallow flows to mark with streaks. Stronger, nearer flows pull the
## sound towards them. A deep pool can hold water without being drawn as a stream.
func measure(walk:Walk) -> void:
    strength=0.
    centre=Vector3.ZERO
    streaks.clear()
    if not walk.water.active:return
    var f:=walk.water
    for i:int in V.COUNT:
        var to:=f.target[i]
        if f.flow[i]<1600 or to<0 or i==to or f.surface[i]>68000:continue
        var pos:=V.position_of(i)
        var dist:=walk.player.distance_squared_to(pos)
        if dist>400.:continue
        if i%3==0:streaks.append(i)
        if dist>49.:continue
        var weight:=minf(1.,f.flow[i]*.0001)/(1.+dist*.20)
        centre+=V.point(pos,.22)*weight
        strength+=weight
    if strength>0.:centre/=strength
    strength=clampf(strength/7.,0.,1.)

func animate(walk:Walk,lift:float,elapsed:float) -> void:
    mesh.clear_surfaces()
    if streaks.is_empty() or lift>.6:return
    var f:=walk.water
    mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES,foam)
    for i:int in streaks:
        var p:=V.position_of(i)
        var dest:=V.position_of(f.target[i])
        var phase:=fposmod(elapsed*1.68+i*.717,1.)
        var across:=(dest-p).orthogonal()
        var w:=.032*(1.-absf(phase*2.-1.))
        var pos:=p.lerp(dest,phase)+.165*sin(i*23.)*across
        var h:=.035+lerpf(f.surface[i],f.surface[f.target[i]],phase)*.000001
        var tip:=V.point(pos,h)
        var base:=V.point(pos-(dest-p)*w*8.,h)
        var radius:=Vector3(across.x,0.,across.y)*w
        mesh.surface_add_vertex(tip)
        mesh.surface_add_vertex(base-radius)
        mesh.surface_add_vertex(base+radius)
    mesh.surface_end()
