class_name FellSurface
extends Node3D
const V := preload("res://sim/valley.gd")
const Field := preload("res://sim/rain_field.gd")
var ground := ShaderMaterial.new()
var fells := ShaderMaterial.new()
var water := ShaderMaterial.new()
var field_map := Image.create(V.N,V.N,false,Image.FORMAT_RGBAH)
var texture := ImageTexture.new()
var edge := 0.0

func build() -> void:
    texture = ImageTexture.create_from_image(field_map)
    ground.shader = preload("res://render_3d/hill.gdshader")
    water.shader = preload("res://render_3d/water.gdshader")
    for mat: ShaderMaterial in [ground,water]:
        mat.set_shader_parameter("field",texture)
    var n := V.HALF*4+1
    var mesh := SurfaceTool.new()
    mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
    for j: int in n:
        var z := -V.HALF+j*0.5
        for i: int in n:
            var x := -V.HALF+i*0.5
            mesh.set_color(Color(V.clay(x,z),0,0))
            mesh.set_normal(Vector3(V.height(x-.25,z)-V.height(x+.25,z),.5,V.height(x,z-.25)-V.height(x,z+.25)).normalized())
            mesh.add_vertex(Vector3(x,V.height(x,z),z))
            if i*j>0:
                var a := j*n+i
                for index: int in [a-n-1,a-n,a,a-n-1,a,a-1]:
                    mesh.add_index(index)
    var terrain := mesh.commit()
    for mat: ShaderMaterial in [ground,water]:
        var surface := MeshInstance3D.new()
        surface.mesh=terrain
        surface.material_override=mat
        surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(surface)
        if mat==ground: surface.create_trimesh_collision()

func sync(state: Field) -> void:
    for i: int in V.COUNT:
        @warning_ignore("integer_division")
        field_map.set_pixel(i%V.N,i/V.N,Color(state.surface[i]/1600000.0,minf(1.0,state.absorbed[i]/9000.0+state.surface[i]/4000.0),minf(1.0,state.flow[i]/9000.0),1.0))
    texture.update(field_map)

func lens(amount:float) -> void:
    for mat: ShaderMaterial in [ground,water]:
        mat.set_shader_parameter("lens",amount)

# Distant woods share one draw call with the hills. The skirts overlap
# below the crown and extend underground on steep slopes.
func fir(mesh:SurfaceTool,foot:Vector3,rnd:RandomNumberGenerator,reserved:bool) -> void:
    var size:=rnd.randf_range(3.8,9.6)
    var phase:=rnd.randf()*TAU
    var needle:=Color("0b2731").lerp(Color("234d49"),rnd.randf())
    # Preserve the seeded layout of the surrounding evergreen woods.
    if reserved:return
    for tier:int in 3:
        var radius:=size*(.25-.062*tier)
        var tip:=foot+Vector3.UP*size*(.56+.22*tier)
        var base:=foot+Vector3.UP*(size*.275*tier-(1.4 if tier==0 else 0.))
        for i:int in 5:
            var a:=phase+i*TAU/5.
            var b:=a+TAU/5.
            mesh.set_color(needle.lightened(.024*tier))
            mesh.set_uv(Vector2.ONE)
            mesh.add_vertex(tip)
            mesh.set_uv(Vector2.RIGHT)
            mesh.add_vertex(base+Vector3(cos(a),0,sin(a))*radius)
            mesh.add_vertex(base+Vector3(cos(b),0,sin(b))*radius)

# Small groups of ash on the lower slopes. Coordinates are vertices of
# the two-metre skirt, so roots start at its actual terrain elevation.
const COPSES:Array[Vector2i]=[
    Vector2i(-46,-58),Vector2i(-20,-66),Vector2i(8,-54),Vector2i(36,-68),
    Vector2i(64,-70),Vector2i(62,-14),Vector2i(76,32),Vector2i(46,58),
    Vector2i(6,60),Vector2i(-24,76),Vector2i(-56,80),Vector2i(-80,12),Vector2i(-64,-30)]
var ashes:=MultiMesh.new()

func plant_ashes(sites:Array[Vector3],foliage:ShaderMaterial) -> void:
    var scene:=preload("res://art/fell_ash.glb").instantiate()
    var canopy:=scene.get_child(0) as MeshInstance3D
    ashes.mesh=canopy.mesh
    scene.free()
    ashes.transform_format=MultiMesh.TRANSFORM_3D
    ashes.instance_count=sites.size()
    var rnd:=RandomNumberGenerator.new()
    rnd.seed=61184
    for i:int in sites.size():
        var scale_m:=rnd.randf_range(.85,1.32)
        var basis_m:=Basis(Vector3.UP,rnd.randf()*TAU).scaled(Vector3.ONE*scale_m)
        ashes.set_instance_transform(i,Transform3D(basis_m,sites[i]))
    var stand:=MultiMeshInstance3D.new()
    stand.multimesh=ashes
    stand.material_override=foliage
    stand.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(stand)

func horizon(foliage:ShaderMaterial) -> void:
    fells.shader=preload("res://render_3d/fells.gdshader")
    var outer:=SurfaceTool.new()
    outer.begin(Mesh.PRIMITIVE_TRIANGLES)
    var rng:=RandomNumberGenerator.new()
    rng.seed=11888
    var sites:Array[Vector3]=[]
    # Nested grids. Match the half-metre farm boundary with a fan of
    # triangles, and the two-metre reserve boundary vertex for vertex.
    for z:int in range(-278,106,2):
        for x:int in range(-184,152,2):
            if x>=-40 and x<40 and z>=-40 and z<40:continue
            var p:=Vector2(x,z)
            var ring:=PackedVector2Array([p,p+Vector2(2,0),p+Vector2(2,2),p+Vector2(0,2)])
            var edge:=-1
            if x>=-40 and x<40:
                if z==40:edge=0
                if z== -42:edge=2
            if z>=-40 and z<40:
                if x== -42:edge=1
                if x==40:edge=3
            if edge<0:
                for i:int in [0,1,2,2,3,0]:soil_vertex(outer,ring[i])
            else:
                for i:int in 4:
                    var count:=4 if i==edge else 1
                    for j:int in count:
                        soil_vertex(outer,p+Vector2.ONE)
                        soil_vertex(outer,ring[i].lerp(ring[(i+1)%4],float(j)/count))
                        soil_vertex(outer,ring[i].lerp(ring[(i+1)%4],float(j+1)/count))
    outer.index()
    outer.generate_normals()
    var hills:=MeshInstance3D.new()
    hills.mesh=outer.commit()
    hills.material_override=fells
    hills.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(hills)
    var needles:=SurfaceTool.new()
    needles.begin(Mesh.PRIMITIVE_TRIANGLES)
    for k:int in 1680:
        var p:=Vector2(rng.randi_range(-90,74)*2,rng.randi_range(-137,50)*2)
        if maxf(absf(p.x),absf(p.y))<43. or V.Reach.indoors(p,5.) or V.Reach.lane_distance(p)<4.5:continue
        if p.distance_to(V.Reach.RUIN)<10.:continue
        if p.x<18. and p.y< -49. and p.y> -265.:continue
        if p.y< -255. and p.x<18.:continue
        if sin(.09*p.x+.06*p.y)+sin(p.y*.18)<.31:continue
        var v:=V.point(p,-.18)
        if k%3==0:sites.append(v)
        else:fir(needles,v,rng,false)
    needles.generate_normals()
    var wood:=MeshInstance3D.new()
    wood.mesh=needles.commit()
    wood.material_override=fells
    add_child(wood)
    plant_ashes(sites,foliage)

func soil_vertex(st:SurfaceTool,p:Vector2)->void:
    var h:=V.ground(p.x,p.y)
    var green:=.48+.26*sin(.158*p.x+.083*p.y)+.18*sin(.19*p.y)
    var tint:=Color("567340").lerp(Color("A6AA52"),green)
    if p.y< -40. and absf(p.x-V.Reach.bank_x(p.y))<V.Reach.width(p.y)+.9:tint=Color("746349")

    st.set_color(tint.srgb_to_linear()*(.98+.061*sin(2.2*p.x+p.y)))
    st.add_vertex(Vector3(p.x,h,p.y))

var edits:=Image.create(V.N,V.N,false,Image.FORMAT_RGBAH)
var mask:=ImageTexture.new()
var traces:=ImageTexture.new()
var trace_version:=-1
var parcel:=preload("res://render_3d/section.gd").new()
var installed:=false
var edited:=-1

func map_data(state:Field,known:PackedByteArray,all:bool) -> void:
    for i:int in V.COUNT:
        @warning_ignore("integer_division")
        edits.set_pixel(i%V.N,i/V.N,Color(1. if all else known[i]/3.,(state.grade[i]-state.base_grade[i])*.000001,state.treatment[i]*.2,minf(1.,state.absorbed[i]*.000043)))
    if trace_version!=state.tracks.version:
        if trace_version<0:
            traces=ImageTexture.create_from_image(state.tracks.pixels)
            ground.set_shader_parameter("tracks",traces)
        else:traces.update(state.tracks.pixels)
        trace_version=state.tracks.version
    if not installed:
        mask=ImageTexture.create_from_image(edits)
        for mat:ShaderMaterial in [ground,water]:mat.set_shader_parameter("parcels",mask)
        add_child(parcel)
        installed=true
    else:mask.update(edits)
    edited=state.revision

func survey(amount:float,layer:int,focus:Vector2) -> void:
    lens(amount)
    for mat:ShaderMaterial in [ground,water]:
        mat.set_shader_parameter("layer",layer)
        mat.set_shader_parameter("cut",focus.round())
