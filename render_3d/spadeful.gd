extends Node3D
## The camera draws only nearby exposed spadefuls. No simulated agents,
## rigid bodies or per-segment nodes. Food, pressure, climate and counts
## are sampled by the farm once, before the stroke changes the ground.
const V:=preload("res://sim/valley.gd")
const Life:=preload("res://sim/soil_life.gd")
const SITES:=Life.MAX_SAMPLES
const GRIT:=136
const RINGS:=12
const SIDES:=64
var coil:=MultiMesh.new()
var crumbs:=MultiMesh.new()
var body:=ShaderMaterial.new()
var earth:=MeshInstance3D.new()
var grit:=0
var count:=0
var elapsed:=0.
var revision:=-1
var field_change:=-1
var fine:=true
var near_sites:=PackedInt32Array()
var rng:=RandomNumberGenerator.new()

func setup()->void:
    body.shader=preload("res://render_3d/lumbricid.gdshader")
    var dirt:=ShaderMaterial.new()
    dirt.shader=preload("res://render_3d/turned.gdshader")
    earth.material_override=dirt
    add_child(earth)
    var bits:=SphereMesh.new()
    bits.radius=1.
    bits.height=2.
    bits.radial_segments=6
    bits.rings=3
    var stone:=StandardMaterial3D.new()
    stone.vertex_color_use_as_albedo=true
    stone.roughness=.87
    bits.material=stone
    batch(crumbs,bits,GRIT*SITES,false)
    batch(coil,tube(),Life.MAX_WORMS*SITES,true)
    visible=false

func batch(mm:MultiMesh,mesh:Mesh,limit:int,custom:bool)->void:
    mm.transform_format=MultiMesh.TRANSFORM_3D
    mm.use_colors=not custom
    mm.use_custom_data=custom
    mm.mesh=mesh
    mm.instance_count=limit
    mm.visible_instance_count=0
    var group:=MultiMeshInstance3D.new()
    group.multimesh=mm
    group.extra_cull_margin=.12
    add_child(group)

func tube()->ArrayMesh:
    var st:=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    const STEPS:=73
    const ROUND:=9
    for i:int in range(STEPS+1):
        var u:=float(i)/STEPS
        var taper:=sqrt(minf(1.,minf(u*8.,(1.-u)*12.)))
        var saddle:=smoothstep(.65,.68,u)*(1.-smoothstep(.77,.8,u))
        var thickness:=.0041*(.93+.23*saddle+.09*u)*maxf(.035,taper)
        for j:int in ROUND:
            var angle:=TAU*j/ROUND
            var n:=Vector3(0,cos(angle),sin(angle))
            st.set_normal(n)
            st.set_uv(Vector2(u,0.))
            st.add_vertex(n*thickness+Vector3((u-.5)*.123,0,0))
            if i:
                var a:=i*ROUND+j
                var b:=i*ROUND+(j+1)%ROUND
                for k:int in [a-ROUND,a,b,b,b-ROUND,a-ROUND]:st.add_index(k)
    st.set_material(body)
    return st.commit()

# Match the half-metre terrain vertices and the bilinear grade texture.
# Sampling just the nearest metre cell puts off-centre cuts underground.
static func ground_vertex(p:Vector2,f:RainField)->float:
    var lo:=p.floor()
    var d:=p-lo
    var front:=lerpf(f.offset(lo),f.offset(lo+Vector2.RIGHT),d.x)
    var back:=lerpf(f.offset(lo+Vector2.DOWN),f.offset(lo+Vector2.ONE),d.x)
    return V.height(p.x,p.y)+lerpf(front,back,d.y)

static func ground(p:Vector2,f:RainField)->float:
    # The outfields use the same diagonal on a two-metre mesh.
    var spacing:=.5 if maxf(absf(p.x),absf(p.y))<40. else 2.
    var a:=(p/spacing).floor()*spacing
    var u:=(p-a)/spacing
    var y:=lerpf(ground_vertex(a,f),ground_vertex(a+Vector2.ONE*spacing,f),minf(u.x,u.y))
    var other:=Vector2.RIGHT if u.x>=u.y else Vector2.DOWN
    return y+(ground_vertex(a+other*spacing,f)-ground_vertex(a,f))*absf(u.x-u.y)

static func anchor(p:Vector2,f:RainField)->Vector3:
    # Prevent the rim of a deep or repeated dig clipping through the
    # animals. Sample the ring under the ends of the longest worm.
    var y:=ground(p,f)+.056
    var dx:=(ground(p+Vector2(.17,0),f)-ground(p-Vector2(.17,0),f))/.34
    var dz:=(ground(p+Vector2(0,.17),f)-ground(p-Vector2(0,.17),f))/.34
    for n:int in 12:
        var d:=Vector2.from_angle(TAU*n/12.)*.163
        y=maxf(y,ground(p+d,f)-dx*d.x-dz*d.y+.014)
    return Vector3(p.x,y,p.y)

func clump(st:SurfaceTool,row:Array,f:RainField,high:bool,index:int)->void:
    var p:Vector2=row[Life.POINT]
    var stamp:int=row[Life.WHEN]
    rng.seed=hash(Vector3i(roundi(p.x*100.),roundi(p.y*100.),stamp))
    var q:=anchor(p,f)
    var dx:=(ground(p+Vector2(.17,0),f)-ground(p-Vector2(.17,0),f))/.34
    var dz:=(ground(p+Vector2(0,.17),f)-ground(p-Vector2(0,.17),f))/.34
    var up:=Vector3(-dx,1.,-dz).normalized()
    var x:=Vector3(1.,dx,0).normalized()
    var lifted:=Basis(x,up,x.cross(up))
    var start:=index*(RINGS+1)*SIDES
    var tint_factor:float=row[Life.FOOD]*.009+row[Life.WATER]*.119
    var tone:=Color("956643").lerp(Color("543727"),minf(1.,tint_factor)).srgb_to_linear()
    var seed_phase:=rng.randf_range(0.,TAU)
    for j:int in range(RINGS+1):
        var part:=float(j)/RINGS
        for k:int in SIDES:
            var phi:=TAU*k/SIDES
            var r:=part*(.33+.02*cos(7.*phi+seed_phase)+.015*sin(3.*phi)+.009*sin(13.*phi))
            var edge:=smoothstep(.50,1.,part)
            var bump:=rng.randf_range(-1.,1.)*(.0018+edge*.021)
            var dir:=Vector2.from_angle(phi)*r
            var point:=q+lifted*Vector3(dir.x,bump*minf(1.,part*7.),dir.y)
            if edge>0.:
                point.y=lerpf(point.y,ground(Vector2(point.x,point.z),f)+bump-.013,edge)
            if j==RINGS:point.y-=.064
            st.set_normal((up+Vector3(dir.x,0.,dir.y)*edge*4.).normalized())
            var shade:=tone*rng.randf_range(.52,1.11)
            shade.a=1.
            st.set_color(shade)
            st.add_vertex(point)
            if j:
                var a:=start+j*SIDES+k
                var b:=start+j*SIDES+(k+1)%SIDES
                for idx:int in [a-SIDES,a,b,b,b-SIDES,a-SIDES]:st.add_index(idx)
    var n:int=row[Life.NUMBER]
    for k:int in n:
        # Leave a clear gap around the first worm. Scatter the others
        # across the broken face, with different lengths and headings.
        var alpha:=seed_phase+k*TAU/maxi(1,n-1)+rng.randf_range(-.16,.16)
        var d:=Vector2.from_angle(alpha)*(rng.randf_range(.081,.104) if k else .013)
        var scale_factor:=rng.randf_range(.66,1.05) if k else 1.1
        var rotation_y:=-alpha+PI*.5+rng.randf_range(-.69,.69)
        if k==0:rotation_y=seed_phase-.55
        var axis:=lifted*Basis(Vector3.UP,rotation_y).scaled(Vector3.ONE*scale_factor)
        coil.set_instance_transform(count,Transform3D(axis,q+lifted*Vector3(d.x,.0037*scale_factor,d.y)))
        coil.set_instance_custom_data(count,Color(rng.randf(),rng.randf_range(.32,.95),rng.randf(),1.))
        count+=1
    for k:int in (GRIT if high else 46):
        var r:=sqrt(rng.randf())*.242
        var d:=Vector2.from_angle(rng.randf_range(0.,TAU))*r
        var lump:=rng.randf_range(.001,.004) if r<.14 else rng.randf_range(.004,.016)
        var litter:=k%9==2
        var tint:=tone*rng.randf_range(.32,1.04)
        var shape:=Vector3(1.,rng.randf_range(.43,.86),rng.randf_range(.67,1.53))*lump
        if litter:
            shape=Vector3(.0018,.0017,.013)
            tint=Color("978156").srgb_to_linear()
        elif k%11==0:tint=Color("756151").srgb_to_linear()
        var skew:=Basis(Vector3.UP,rng.randf()*TAU)*Basis(Vector3.RIGHT,.16)
        var pos:=q+lifted*Vector3(d.x,0.,d.y)
        pos.y=lerpf(pos.y,ground(Vector2(pos.x,pos.z),f)-.022,smoothstep(.149,.317,r))
        crumbs.set_instance_transform(grit,Transform3D(lifted*skew*Basis.from_scale(shape),pos))
        crumbs.set_instance_color(grit,tint)
        grit+=1

## Read the exposed samples and draw the nearby ones. The distance comparison uses 5.5
## × 5.5 metres squared. Leaving the area hides the models without erasing the sample.
func sync(f:RainField,player:Vector2,t:int,dt:float,high:bool,enabled:bool)->void:
    var life:=f.life
    if not enabled or life.samples.is_empty():
        visible=false
        return
    var sites:=PackedInt32Array()
    for i:int in life.samples.size():
        var row:Array=life.samples[i]
        if not row[Life.OPEN] or t<row[Life.WHEN] or t-row[Life.WHEN]>=Life.SHOW_MINUTES:continue
        var q:Vector2=row[Life.POINT]
        if q.distance_squared_to(player)>30.25:continue
        sites.append(i)
        if sites.size()>=SITES:break
    visible=not sites.is_empty()
    if not visible:return
    elapsed=fmod(elapsed+dt,4096.)
    body.set_shader_parameter("elapsed",elapsed)
    if revision==life.revision and field_change==f.revision and sites==near_sites and fine==high:return
    fine=high
    near_sites=sites
    revision=life.revision
    field_change=f.revision
    count=0
    grit=0
    var st:=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for idx:int in sites.size():
        var sample:Array=life.samples[sites[idx]]
        clump(st,sample,f,high,idx)
    earth.mesh=st.commit()
    # A newly turned patch can be metres away from the last one. Publish
    # fresh bounds before culling a close-up with a very narrow field of view.
    var region:=earth.mesh.get_aabb().grow(.1)
    coil.custom_aabb=region
    crumbs.custom_aabb=region
    coil.visible_instance_count=count
    crumbs.visible_instance_count=grit
