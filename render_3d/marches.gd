extends Node3D
## One bounded window over the walking country. A tile key completely
## determines its geometry. Visiting a region does not allocate farm cells.
const T:=preload("res://sim/trails.gd")
const J:=preload("res://render_3d/joinery.gd")
const Grove:=preload("res://render_3d/orchard.gd")
const SIDE:=48
const DIV:=24
const SPOTS:=["heath","thorn","windtree","fair","shop","shop","shop","thorn","windtree","thorn"]
const PINS: Array[Vector2]=[Vector2(-365,396),Vector2(-370,395),Vector2(-355,380),Vector2(108,51),Vector2(102,46),Vector2(109,46),Vector2(116,46),Vector2(33,-336),Vector2(-73,-128),Vector2(-379,402)]
const TOWN:=Vector2(108,56)
var cells:Dictionary[Vector2i,Node3D]={}
var queue:Array[Vector2i]=[]
var core:=Vector2i(-999,-999)
var radius:=2
var meadow:Mesh
var foliage:ShaderMaterial
var winter:=false
var month:=8
var snow:=0.
var cache:Dictionary[String,ArrayMesh]={}
var trees:Dictionary[String,Mesh]={}
var water:=StandardMaterial3D.new()
var ground:=StandardMaterial3D.new()
var shared_site:=false
var built:=0
var worst:=0

static func tile(p:Vector2)->Vector2i:return Vector2i(((p+Vector2.ONE*24.)/48.).floor())
static func centre(k:Vector2i)->Vector2:return Vector2(k)*48.
static func level(p:Vector2)->float:
    return T.countryside(p)

func init(high:bool,shade:ShaderMaterial,grass_mat:ShaderMaterial,m:int,settled:float)->void:
    radius=3 if high else 2
    month=m
    snow=settled
    winter=m in [11,0,1]
    var grass:=Grove.new()
    grass.rnd.seed=334
    grass.meadow_mat=grass_mat
    meadow=grass.grass_mesh(false)
    grass.free()
    if shared_site:
        # Same autumn colour, snow and wind on both sides of the tile seam.
        foliage=shade
    else:
        foliage=shade.duplicate() as ShaderMaterial
        foliage.set_shader_parameter("opening",0.)
    for name_:String in ["fell_ash","fir"]:
        var n:=Grove.obj(name_)
        trees[name_]=(n.get_child(0) as MeshInstance3D).mesh
        n.free()
    ground.vertex_color_use_as_albedo=true
    ground.roughness=.94
    water.albedo_color=Color("458e8b")
    water.roughness=.17
    water.cull_mode=BaseMaterial3D.CULL_DISABLED

func asset(id:String)->MeshInstance3D:
    if not cache.has(id):
        var source:=load("res://render_3d/works/"+id+".gd") as GDScript
        var builder:J=source.new()
        cache[id]=builder.bake()
    var n:=MeshInstance3D.new()
    n.mesh=cache[id]
    n.visibility_range_end=135. if radius==3 else 89.
    return n

func move(p:Vector2,immediate:bool=false)->void:
    var key:=tile(p)
    if key!=core:
        core=key
        queue.clear()
        for k:Vector2i in cells.keys():
            var d:=(k-core).abs()
            if maxi(d.x,d.y)>radius:
                var old:=cells[k]
                remove_child(old)
                old.queue_free()
                cells.erase(k)
        # Nearest first. Walking across a seam only schedules the new
        # outer strip. No eviction can touch the occupied tile.
        for ring:int in radius+1:
            for z:int in range(-ring,ring+1):
                for x:int in range(-ring,ring+1):
                    var q:=core+Vector2i(x,z)
                    if maxi(absi(x),absi(z))==ring and not cells.has(q):queue.append(q)
    var count:=9 if immediate else 1
    while not queue.is_empty() and count>0:
        var start:=Time.get_ticks_usec()
        var k:Vector2i=queue.pop_front()
        build(k)
        worst=maxi(worst,Time.get_ticks_usec()-start)
        count-=1

func add_batch(parent:Node3D,mesh:Mesh,poses:Array[Transform3D],grass:bool=false)->void:
    if poses.is_empty():return
    var mm:=MultiMesh.new()
    mm.transform_format=MultiMesh.TRANSFORM_3D
    mm.use_colors=grass
    mm.mesh=mesh
    mm.instance_count=poses.size()
    for n:int in poses.size():
        mm.set_instance_transform(n,poses[n])
        if grass:mm.set_instance_color(n,Color("82a53e").lerp(Color("bbac60"),fposmod(n*.313,1.)).srgb_to_linear())
    var inst:=MultiMeshInstance3D.new()
    inst.multimesh=mm
    inst.visibility_range_end=(57. if radius==3 else 36.) if grass else (126. if radius==3 else 83.)
    if not grass:inst.material_override=foliage
    if grass or radius==2:inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    parent.add_child(inst)

func build(k:Vector2i)->void:
    var node:=Node3D.new()
    add_child(node)
    cells[k]=node
    built+=1
    var base:=centre(k)-Vector2.ONE*24.
    # Seven by eight tiles are supplied by the farm. Leave the seam
    # vertices on both sides. Neither side draws a face inside the other.
    if shared_site and k.x>=3 and k.x<=9 and k.y>=2 and k.y<=9:return
    var rnd:=RandomNumberGenerator.new()
    rnd.seed=hash(Vector3i(k.x,k.y,22431))
    if not shared_site:isolated_ground(node,k,base)
    var ash:Array[Transform3D]=[]
    var pine:Array[Transform3D]=[]
    var grass:Array[Transform3D]=[]
    var woodland:=k.y>=2 and k.x>=-2 or k.x==0 and k.y< -1
    var moor:=k.y< -1 and k.x!=0 or k.y>=3 and k.x< -2
    var trees_here:=22 if woodland else (2 if moor else 9)
    for i:int in (960 if radius==3 else 440):
        var p:=base+Vector2(rnd.randf(),rnd.randf())*48.
        if shared_site and p.x>=108. and p.x<=144. and absf(p.y-56.-(p.x-108.)*19./35.)<4.:continue
        if shared_site and p.x>18. and p.x<108. and absf(p.y-T.market_path(p.x))<2.3:continue
        if shared_site and p.x>8. and absf(p.y-T.arm_z(p.x))<3.7:continue
        if shared_site and T.Vale.clear_land(p+Vector2(-304,-350)):continue
        var gap:=absf(p.x-T.channel(p.y))
        if gap<2.6 or absf(p.x-T.path(p.y))<1.2 or p.distance_to(TOWN)<12. or p.distance_to(T.CIRCLE)<6.:continue
        var tree:=i<trees_here
        if tree and (p.distance_to(T.SITES[0])<6. or p.distance_to(T.HOME)<5.):continue
        if tree:
            var clear:=true
            for a:Vector2 in T.SITES:
                if p.distance_squared_to(a)<30.:clear=false;break
            if not clear:continue
        var scale_:=rnd.randf_range(.75,1.21)
        var pose:=Transform3D(Basis(Vector3.UP,i*2.4).scaled(Vector3.ONE*scale_),Vector3(p.x,level(p)-(.14 if tree else .045),p.y))
        if not tree:grass.append(pose)
        elif i%4==1:pine.append(pose)
        else:ash.append(pose)
    add_batch(node,trees["fell_ash"],ash)
    add_batch(node,trees["fir"],pine)
    add_batch(node,meadow,grass,true)
    for j:int in T.SITES.size()+PINS.size():
        var a:=j-T.SITES.size()
        var p:=PINS[a] if a>=0 else T.SITES[j]
        if tile(p)!=k:continue
        var prop:=asset(str(SPOTS[a]) if a>=0 else T.MODELS[j])
        var y:=T.water_y(0.)+1. if j==1 else level(p)
        prop.position=Vector3(p.x,y,p.y)
        node.add_child(prop)

# Standalone valley studies still need their own ground. The parish
# uses the same levels with permanent terrain and a continuous beck.
func isolated_ground(node:Node3D,k:Vector2i,base:Vector2)->void:
    var st:=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    # Fixed two-metre shared edges on both mesh budgets. The terrain
    # costs 1,152 triangles per tile regardless of distance travelled.
    for j:int in DIV+1:
        var z:=base.y+2.*j
        var bed:=T.channel(z)
        var trail:=T.path(z)
        for i:int in DIV+1:
            var x:=base.x+2.*i
            var p:=Vector2(x,z)
            var h:=level(p)
            var blend:=.5+.24*sin(x*.19+z*.36)+.26*sin(z*.087+x*.14)
            var tone:=Color("5a8144").lerp(Color("adac53"),blend)
            if z>82.:tone=tone.lerp(Color("375c3a"),.42)
            if z< -90. or (z>130. and x< -125.):tone=Color("73534b").lerp(Color("b79075") if month!=8 else Color("9a6786"),blend)
            if absf(x-bed)<3.:tone=Color("796b56")
            elif absf(x-trail)<1.2 or p.distance_to(TOWN)<12.:tone=Color("bd9465")
            if shared_site and x>=108. and x<=144. and absf(z-56.-(x-108.)*19./35.)<2.:tone=Color("B6956D")
            if winter:tone=tone.lerp(Color("dce6e7"),maxf(snow,.19 if h<20. else .57))
            st.set_color(tone.srgb_to_linear()*(.94+.055*sin(x*1.73+z)))
            st.add_vertex(Vector3(x,h,z))
            if i and j:
                var idx:=j*(DIV+1)+i
                for a:int in [idx-DIV-2,idx-DIV-1,idx,idx-DIV-2,idx,idx-1]:st.add_index(a)
    st.generate_normals()
    var land:=MeshInstance3D.new()
    land.mesh=st.commit()
    land.material_override=ground
    land.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    node.add_child(land)
    if k.x==0:
        var s:=SurfaceTool.new()
        s.begin(Mesh.PRIMITIVE_TRIANGLES)
        for j:int in SIDE+1:
            var z:=base.y+j
            for sign_:int in [-1,1]:s.add_vertex(Vector3(T.channel(z)+sign_*2.45,T.water_y(z),z))
            if j:
                var a:=2*j
                for n:int in [a-2,a-1,a+1,a-2,a+1,a]:s.add_index(n)
        s.generate_normals()
        var r:=MeshInstance3D.new()
        r.mesh=s.commit()
        r.material_override=water
        node.add_child(r)
