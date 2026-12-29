extends RefCounted
## Build a vertex-painted prop once. The caller reuses one surface across
## all copies. No per-plank nodes, physics bodies or separate materials.
var st:=SurfaceTool.new()
var tones:Dictionary[String,Color]={}
var cache:ArrayMesh

func _init()->void:st.begin(Mesh.PRIMITIVE_TRIANGLES)
func build()->void:pass

## Turn a prop's drawing instructions into a mesh, a collection of triangles Godot can
## display. For a small example, open build() in render_3d/hod.gd.
func bake()->ArrayMesh:
    if cache:return cache
    build()
    st.index()
    cache=st.commit()
    var mat:=StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo=true
    mat.cull_mode=BaseMaterial3D.CULL_DISABLED
    mat.roughness=.89
    cache.surface_set_material(0,mat)
    return cache

## A triangle needs three corners. The normal points away from its surface so the
## light knows which way it faces. Three corners on a line have no area, so skip them.
func tri(a:Vector3,b:Vector3,c:Vector3,hex:String)->void:
    # Front faces wind clockwise in Godot.
    var n:=(c-a).cross(b-a)
    if n.length_squared()<1.e-14:return
    if not tones.has(hex):tones[hex]=Color(hex).srgb_to_linear()
    st.set_color(tones[hex])
    st.set_normal(n.normalized())
    st.add_vertex(a)
    st.add_vertex(b)
    st.add_vertex(c)

func box(centre:Vector3,size:Vector3,hex:String)->void:
    var a:=centre-Vector3.UP*size.y*.5
    var b:=centre+Vector3.UP*size.y*.5
    prism(a,b,Vector3.RIGHT*size.x*.5,Vector3.BACK*size.z*.5,hex)

func prism(a:Vector3,b:Vector3,x:Vector3,z:Vector3,hex:String)->void:
    var corners:Array[Vector3]=[-x-z,x-z,x+z,-x+z]
    for j:int in 4:
        var u:=corners[j]
        var v:=corners[(j+1)%4]
        tri(b+v,b+u,a+u,hex)
        tri(a+v,b+v,a+u,hex)
    tri(a+corners[0],a+corners[2],a+corners[1],hex)
    tri(a+corners[0],a+corners[3],a+corners[2],hex)
    tri(b+corners[0],b+corners[1],b+corners[2],hex)
    tri(b+corners[0],b+corners[2],b+corners[3],hex)

func beam(start:Vector3,end:Vector3,width:float,hex:String)->void:
    var axis:=(end-start).normalized()
    var x:=axis.cross(Vector3.UP if absf(axis.y)<.97 else Vector3.BACK).normalized()*width*.5
    prism(start,end,x,x.cross(axis),hex)

func rod(start:Vector3,end:Vector3,radius:float,hex:String,sides:int=7)->void:
    cone(start,end,radius,radius,hex,sides)

func cone(start:Vector3,end:Vector3,r1:float,r2:float,hex:String,sides:int=8)->void:
    var axis:=(end-start).normalized()
    var x:=axis.cross(Vector3.UP if absf(axis.y)<.97 else Vector3.BACK).normalized()
    var z:=x.cross(axis)
    var u:=x
    for j:int in sides:
        var v:=x*cos(TAU*(j+1)/sides)+z*sin(TAU*(j+1)/sides)
        tri(end+v*r2,end+u*r2,start+u*r1,hex)
        tri(start+v*r1,end+v*r2,start+u*r1,hex)
        tri(start,start+v*r1,start+u*r1,hex)
        tri(end,end+u*r2,end+v*r2,hex)
        u=v
