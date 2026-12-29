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

## Build a mesh of triangles over the height map. Each half-metre step adds a corner.
## Each new square needs two triangles. Land and water start from this same shape.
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

## Send one tiny picture of the farm to both shaders. Each pixel represents a cell.
## Red encodes standing water, green a wetness cue and blue moving water. Keep the
## scales in step with water.gdshader.
func sync(state: Field) -> void:
    for i: int in V.COUNT:
        @warning_ignore("integer_division")
        field_map.set_pixel(i%V.N,i/V.N,Color(state.surface[i]/1600000.0,minf(1.0,state.absorbed[i]/9000.0+state.surface[i]/4000.0),minf(1.0,state.flow[i]/9000.0),1.0))
    texture.update(field_map)

func lens(amount:float) -> void:
    for mat: ShaderMaterial in [ground,water]:
        mat.set_shader_parameter("lens",amount)

# Small groups of ash in sheltered folds, fewer trees on the tops.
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
    fells.set_shader_parameter("drives",V.Reach.Vale.Streets.drives())
    fells.set_shader_parameter("street_plan",V.Reach.Vale.Streets.paint())
    fells.set_shader_parameter("moor_road",V.Reach.Vale.Road.new().paint())
    fells.set_shader_parameter("links",V.Reach.Vale.Links.new().turf())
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
    var pine:=MultiMesh.new()
    var branches:=preload("res://art/fir.glb").instantiate()
    pine.mesh=(branches.get_child(0) as MeshInstance3D).mesh
    branches.free()
    pine.transform_format=MultiMesh.TRANSFORM_3D
    var poses:Array[Transform3D]=[]
    # Scatter round seeds instead of along rows. Keep the old parcels
    # open all year and leave a clear turning circle on both bridgeheads.
    for centre:Vector2 in [Vector2(-88,46),Vector2(-97,-23),Vector2(-158,12),Vector2(-131,-51),Vector2(-118,71),Vector2(-174,-167),Vector2(25,-110),Vector2(28,-151),Vector2(14,-218),Vector2(32,-235),Vector2(75,-48),Vector2(59,5),Vector2(-42,51),Vector2(-30,-50),Vector2(59,64),Vector2(110,-76),Vector2(127,-156),Vector2(-16,72),Vector2(-82,14),Vector2(85,-197),Vector2(-133,-246),Vector2(-20,-254)]:
        for k:int in rng.randi_range(6,19):
            var p:=centre+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(2.,17.)
            if maxf(absf(p.x),absf(p.y))<43. or V.Reach.apron(p)<.1:continue
            if V.Reach.Vale.Links.on_grass(p) or V.Reach.Vale.Road.verge(p):continue
            if V.Reach.lane_distance(p)<4.1 or V.Reach.indoors(p,3.):continue
            if p.distance_to(V.Reach.RUIN)<10. or p.distance_to(V.Reach.BYRE)<8.:continue
            if p.y< -59. and p.x> -168. and p.x<12.:continue
            if absf(p.y+262.)<6. or (p.x>0. and p.y< -53. and absf(p.x-V.Reach.bank_x(p.y))<V.Reach.width(p.y)+1.4):continue
            var v:=V.point(p,-.25)
            if k%4==0 or (p.x<5. and k%3!=0):sites.append(v)
            else:poses.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*rng.randf_range(.62,1.14)),v))
    # Sheltered clumps pick out the water meadows and field gates even
    # before the grass and denser woodland have streamed in. Keep all
    # stems off the towpath, the causeway and the beck itself.
    for anchor:Vector2 in [Vector2(-237,-288),Vector2(-222,-312),Vector2(-263,-323),Vector2(-211,-273),Vector2(-181,-307),Vector2(-195,-233),Vector2(-205,-126),Vector2(-153,-68),Vector2(-146,-257),Vector2(-62,-253),Vector2(-101,-268),Vector2(-41,-269),Vector2(-214,-156),Vector2(-163,-205),Vector2(-162,-105),Vector2(-87,-70),Vector2(-123,32),Vector2(-51,48),Vector2(-78,37),Vector2(67,-117),Vector2(30,-55),Vector2(66,46),Vector2(100,32)]:
        for k:int in rng.randi_range(4,9):
            var p:=anchor+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(1.,7.7)
            var q:=p-V.Reach.ORIGIN
            if V.Reach.lane_distance(p)<3.4 or V.Reach.in_field(p)>=0:continue
            if V.Reach.indoors(p,3.) or V.Reach.BYRE.distance_to(p)<8.:continue
            if absf(q.y-V.Reach.T.arm_z(q.x))<4.2:continue
            if q.x>=16. and q.x<108. and absf(q.y-V.Reach.T.market_path(q.x))<4.:continue
            if p.y< -267. and p.x< -155. and absf(p.y+275.-(p.x+161.)*19./35.)<5.:continue
            if p.y< -279. and p.distance_to(Vector2(-196,-294))<16.:continue
            if p.x< -108. and p.x> -158. and p.y< -240. and p.y> -253.:continue
            if p.x< -70. and p.x> -86. and p.y< -60. and p.y> -77.:continue
            if maxf(absf(p.x),absf(p.y))<43.:continue
            sites.append(V.point(p,-.27))
    pine.instance_count=poses.size()
    for i:int in poses.size():pine.set_instance_transform(i,poses[i])
    var wood:=MultiMeshInstance3D.new()
    wood.multimesh=pine
    wood.material_override=foliage
    wood.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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

## Use a second picture for observations and edits. Its green channel is the
## difference from the original ground, converted from micrometres to metres. Raising
## the soil should also raise the surface a puddle rests on.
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
