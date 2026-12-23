class_name GroundSection
extends Node3D
const V:=preload("res://sim/valley.gd")
const W:=preload("res://sim/walk.gd")
var last:=Vector2.INF
var count:=-1
var beds:=ImmediateMesh.new()
var soil:=StandardMaterial3D.new()

func _ready() -> void:
    var mesh:=MeshInstance3D.new()
    mesh.mesh=beds
    mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    soil.cull_mode=BaseMaterial3D.CULL_DISABLED
    soil.vertex_color_use_as_albedo=true
    soil.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    soil.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    add_child(mesh)

func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color) -> void:
    beds.surface_set_color(col.srgb_to_linear())
    for p:Vector3 in [a,b,c,a,c,d]:beds.surface_add_vertex(p)

func sync(w:W,focus:Vector2,display:bool) -> void:
    visible=display
    if not visible:
        count=-1
        return
    var centre:=focus.round()
    if centre==last and count==w.minute:return
    last=centre
    count=w.minute
    beds.clear_surfaces()
    beds.surface_begin(Mesh.PRIMITIVE_TRIANGLES,soil)
    var water:=w.water
    var saturation:=float(water.aquifer)/water.WELL_CAP
    var down:=Vector3.DOWN
    for j:int in range(-7,7):
        for i:int in range(-7,7):
            var p:=centre+Vector2(i,j)
            var id:=V.cell(p)
            var known:=w.survey[id]>0 or w.mode!=W.Mode.FARM
            var damp:=clampf(water.absorbed[id]*.000042,0.,1.)
            var a:=V.point(p)
            var b:=V.point(p+Vector2.RIGHT)
            var c:=V.point(p+Vector2.ONE)
            var d:=V.point(p+Vector2.DOWN)
            var chalk:=Color("806446")
            var lake:=Color("084966").lerp(Color("057ba7"),saturation)
            var bed:=Color("bc8246").lerp(Color("28b9ad"),damp)
            if not known:
                chalk=Color("344441")
                lake=Color("203634")
                bed=Color("46534c")
            var depth:=down*(4.55-saturation*1.48)
            quad(a+down*5.,b+down*5.,c+down*5.,d+down*5.,chalk)
            quad(a+depth,b+depth,c+depth,d+depth,Color(lake,.84))
            if j==-7 or i==-7 or j==6 or i==6:
                var e:=a if j==-7 or i==-7 else c
                var f:=b if j==-7 or i==6 else d
                for band:int in 5:
                    var offset:=down*(.24+band*.485)
                    var tint:=bed.lerp(chalk,band/4.)
                    quad(e+offset,f+offset,f+offset+down*.39,e+offset+down*.39,Color(tint,.91))
            if i%3==0:
                quad(a,a+down*4.9,d+down*4.9,d,Color(chalk,.35))
                quad(a+depth,a+down*4.95,d+down*4.95,d+depth,Color(lake,.8))
            if (i+j)%2==0:bed=bed.lightened(.09)
            quad(a+down*.6,b+down*.6,c+down*.6,d+down*.6,Color(bed,.19))
            if i==-7 or j==-7 or i==6 or j==6:
                var lo:=a if j==-7 or i==-7 else c
                var hi:=b if j==-7 or i==6 else d
                quad(lo,hi,hi+down*5.,lo+down*5.,Color(chalk,.71))
            if known and water.harvest[id]>0 and (i+j)%4==0:
                var v:=Vector3(.04,0,.02)
                quad(a-v,a+v,a+depth+v,a+depth-v,Color("b3ffec"))
    beds.surface_end()
