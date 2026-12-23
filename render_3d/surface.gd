class_name FellSurface
extends Node3D
const V := preload("res://sim/valley.gd")
const Field := preload("res://sim/rain_field.gd")
var ground := ShaderMaterial.new()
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

# Distant woods share one draw call with the hills. The two skirts overlap
# below the crown and extend underground on steep slopes.
func fir(mesh:SurfaceTool,foot:Vector3,rnd:RandomNumberGenerator) -> void:
    var size:=rnd.randf_range(3.8,9.6)
    var phase:=rnd.randf()*TAU
    var needle:=Color("0b2731").lerp(Color("234d49"),rnd.randf())
    for tier:int in 2:
        var radius:=size*(.255-.09*tier)
        var tip:=foot+Vector3.UP*size*(.73+.27*tier)
        var base:=foot+Vector3.UP*(size*.50*tier-1.4)
        for i:int in 5:
            var a:=phase+i*TAU/5.
            var b:=a+TAU/5.
            mesh.set_color(needle.lightened(.024*tier))
            mesh.add_vertex(tip)
            mesh.add_vertex(base+Vector3(cos(a),0,sin(a))*radius)
            mesh.add_vertex(base+Vector3(cos(b),0,sin(b))*radius)

func horizon() -> void:
    var mat := StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo=true
    mat.cull_mode=BaseMaterial3D.CULL_DISABLED
    mat.roughness=1.
    var outer := SurfaceTool.new()
    outer.begin(Mesh.PRIMITIVE_TRIANGLES)
    var rnd := RandomNumberGenerator.new()
    rnd.seed=11888
    var trees:=RandomNumberGenerator.new()
    trees.seed=78284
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
                if reach>175:
                    var snow:=smoothstep(55.,71.,points[0].y+sin(i*.13+j*.04)*4.)
                    c=c.lerp(Color("caddec"),snow*.75)
                if reach>48 and reach<202:
                    var cover:=.46*sin(i*.11+j*.061)+.31*cos(j*.19-i*.027)+.23*cos(i*.215+j*.162)
                    if cover>.20 and trees.randf()<(.36 if ring==0 else .93):
                        fir(outer,points[0],trees)
                for idx: int in [0,1,2,0,2,3]:
                    outer.set_color(c)
                    outer.add_vertex(points[idx])
    outer.generate_normals()
    var hills:=MeshInstance3D.new()
    hills.mesh=outer.commit()
    hills.material_override=mat
    hills.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(hills)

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
