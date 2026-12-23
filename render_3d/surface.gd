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
    var outer := SurfaceTool.new()
    outer.begin(Mesh.PRIMITIVE_TRIANGLES)
    var rnd := RandomNumberGenerator.new()
    rnd.seed=11888
    var trees:=RandomNumberGenerator.new()
    trees.seed=78284
    var sites:Array[Vector3]=[]
    var broadleaf:Dictionary[Vector2i,bool]={}
    for k:int in COPSES.size():
        var centre:=COPSES[k]
        broadleaf[centre]=true
        broadleaf[centre+Vector2i(4,4 if k%2 else -4)]=true
        if k%3!=1:broadleaf[centre+Vector2i(-6,2)]=true
    # Keep the nearest firs out of each crown and shade the ground at the
    # roots. Bake the footprint once. Leaf cover sets its strength at draw time.
    var shelter:Dictionary[Vector2i,float]={}
    for root:Vector2i in broadleaf:
        for dx:int in range(-4,5,2):
            for dz:int in range(-4,5,2):
                var vertex:=root+Vector2i(dx,dz)
                var previous:float=shelter.get(vertex,0.)
                var density:=1.-smoothstep(0.,4.8,Vector2(dx,dz).length())
                shelter[vertex]=maxf(previous,density)
    for ring: int in 3:
        var step:Array[int] = [2,6,14]
        var inc: int = int(step[ring])
        var end:Array[int] = [100,220,460]
        var limit: int=int(end[ring])
        for i: int in range(-limit,limit,inc):
            for j: int in range(-limit,limit,inc):
                var reach := maxi(absi(i),absi(j))
                if reach<38: continue
                if ring==1 and reach<94: continue
                if ring==2 and reach<211: continue
                var points: Array[Vector3]=[]
                for d: Vector2i in [Vector2i.ZERO,Vector2i(inc,0),Vector2i(inc,inc),Vector2i(0,inc)]:
                    var x:=float(i+d.x)
                    var z:=float(j+d.y)
                    var distance:=maxf(absf(x),absf(z))
                    var h:=7.0+7.1*sin(x*.053+z*.04)+3.55*cos(z*.097+x*.025)+2.0*sin(x*.237+z*.1)
                    h+=smoothstep(68,184,distance)*(13.+8.*sin(x*.02+z*.018)+7.*cos(z*.044))
                    h+=smoothstep(180,360,distance)*(18.+14.*sin(x*.024-z*.012))
                    var original:=V.height(clampf(x,-40,40),clampf(z,-40,40))-.03
                    h=lerpf(original,h,smoothstep(40,74,distance))
                    if distance<40: h-=2.
                    points.append(Vector3(x,h,z))
                var mix:=.5+.24*sin(i*.039+j*.04)+.24*cos(j*.1+i*.02)
                var c:=Color("365941").lerp(Color("94a442"),mix).lightened(rnd.randf_range(0,.035))
                c=c.lerp(Color("395b72"),smoothstep(72,224,reach))
                var ash:=ring==0 and Vector2i(i,j) in broadleaf
                if ash:sites.append(points[0])
                if reach>48 and reach<202:
                    var cover:=.46*sin(i*.11+j*.061)+.31*cos(j*.19-i*.027)+.23*cos(i*.215+j*.162)
                    if cover>.20 and trees.randf()<(.36 if ring==0 else .93):
                        var density:float=shelter.get(Vector2i(i,j),0.)
                        fir(outer,points[0],trees,density>.24)
                outer.set_uv(Vector2.ZERO)
                for idx: int in [0,1,2,0,2,3]:
                    var pt:=points[idx]
                    if ring==0:
                        var density:float=shelter.get(Vector2i(pt.x,pt.z),0.)
                        outer.set_uv(Vector2(0.,density))
                    outer.set_color(c)
                    outer.add_vertex(pt)
    outer.generate_normals()
    var hills:=MeshInstance3D.new()
    hills.mesh=outer.commit()
    hills.material_override=fells
    hills.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(hills)
    plant_ashes(sites,foliage)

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
