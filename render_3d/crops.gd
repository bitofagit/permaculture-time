extends Node3D
const Age:=preload("res://sim/tree_age.gd")
const Form:=preload("res://render_3d/plant_form.gd")
const V:=preload("res://sim/valley.gd")
const W:=preload("res://sim/walk.gd")
const G:=preload("res://sim/garden.gd")
const GOLD:=Color("ffd14f")
const MINT:=Color("6ceec1")
const CORAL:=Color("f08a62")
const Runner:=preload("res://render_3d/runners.gd")
var wall_plants:Dictionary[Vector2,MeshInstance3D]={}
var models:Array[Node3D]=[]
var lines:=ImmediateMesh.new()
var ink:=StandardMaterial3D.new()
var trail:=MeshInstance3D.new()
var lift:=.15
const SeedPreview:=preload("res://render_3d/seed_preview.gd")
var preview:=SeedPreview.new()
var seeds:Array[MeshInstance3D]=[]
var runner_shapes:Dictionary[Vector2i,ArrayMesh]={}

# A whole row can open at once. Share at most eight runner meshes rather
# than rebuilding individual stems on every date change. Site-specific
# shapes and terrain detail return with the completed forecast.
func show_runner(vine:MeshInstance3D,bean:bool,h:float,reach:float,phase:int,support:Vector3,angle:float)->void:
    var upright:=bean and support.is_finite()
    var band:=2 if phase<3 else mini(phase,4 if bean else 3)
    var key:=Vector2i((2 if upright else 1) if bean else 0,band)
    if not runner_shapes.has(key):
        if bean:
            var pole:=Vector3.UP*h/.93 if upright else Vector3.INF
            runner_shapes[key]=Runner.new().bean(Vector2.ZERO,band,h,pole)
        else:runner_shapes[key]=Runner.new().trail(Vector2.ZERO,1.,0.,false,band>=3)
    if vine.mesh!=runner_shapes[key]:
        vine.set_meta("shape",[])
        vine.mesh=runner_shapes[key]
        vine.material_override=preload("res://render_3d/botanical.tres")
    var amount:=reach/h
    var basis:=Basis(Vector3.UP,angle).scaled(Vector3.ONE*amount)
    if upright:
        # Lean the stem towards the available support as the bean grows.
        var across:=Vector3(support.x,0.,support.z)
        var top:=across*smoothstep(0.,maxf(.26,across.length()*.81),reach)
        top.y=maxf(.01,minf(support.y*.93,reach))
        basis=Basis(Vector3.RIGHT*amount,top/h,Vector3.BACK*amount)
    var parent:=vine.get_parent() as Node3D
    vine.transform=Transform3D(parent.transform.basis.inverse()*basis,Vector3.ZERO)

# Only real field trees follow the calendar. The plant book shows the
# identifying features in leaf so a player can study them in any season.
var nursery:=ShaderMaterial.new()

## Use the catalogue ID to locate the 3D file. A broad_bean entry needs
## art/crops/broad_bean.glb. The player-facing name can change independently.
static func model(kind:int,field:ShaderMaterial=null) -> Node3D:
    var entry:=G.cards[kind]
    var packed:=load("res://art/crops/"+entry.id+".glb") as PackedScene
    var node:=packed.instantiate() as Node3D
    var surface:=preload("res://render_3d/botanical.tres")
    if entry.is_tree:
        node.set_meta("crown",-1)
        surface=field if field else preload("res://render_3d/tree_study.tres")
    for part:Node in node.get_children():
        if part is MeshInstance3D:
            (part as MeshInstance3D).material_override=surface
    if entry.is_tree:Form.parts(node,5.)
    node.set_meta("kind",kind)
    return node

func _ready() -> void:
    nursery.shader=preload("res://render_3d/canopy.gdshader")
    nursery.set_shader_parameter("nursery",true)
    ink.vertex_color_use_as_albedo=true
    ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    ink.cull_mode=BaseMaterial3D.CULL_DISABLED
    ink.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    trail.mesh=lines
    trail.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(trail)
    add_child(preview)

## Match visible plants to the current garden, including after harvest and rewind.
## Garden entry zero is the existing apple, so the first extra model represents garden
## entry one.
const Sprouts:=preload("res://sim/sprouts.gd")
func tend(w:W,sprouts:Sprouts=null) -> void:
    var projected:=sprouts!=null and sprouts.active
    var when:=sprouts.minute(w.minute) if projected else w.minute
    var g:=w.garden
    tend_ivy(g)
    var kernels:=0
    var wind:=w.air().wind
    var holding:=w.water.patch.holding
    # The established apple is already modelled by the orchard.
    while models.size()>g.sites.size()-1:
        var gone:Node3D=models.pop_back()
        gone.queue_free()
    for i:int in range(1,g.sites.size()):
        var p:=g.sites[i]
        var k:=g.kinds[i]
        if i>models.size():models.append(null)
        var plant:=models[i-1]
        if not plant or plant.get_meta("kind")!=k:
            if plant:plant.queue_free()
            if g.card(i).id=="climbing_bean":
                plant=Node3D.new()
                plant.set_meta("kind",k)
            else:plant=model(k,nursery)
            models[i-1]=plant
            add_child(plant)
        var age:=sprouts.age(g,i,w.minute) if projected else g.ages[i]
        if age<0:
            plant.visible=false
            continue
        plant.position=V.point(p,w.water.offset(p)+g.flora.lift(p,when)-.008)
        plant.rotation=Vector3(0.,p.x*4.+p.y,0.)
        var phase:=g.card(i).stage_at(age)
        var h:=g.card(i).height
        var growth:=g.card(i).phase(age)
        var scale_y:=h*g.vigour[i]*Form.scale_at(g.card(i),growth)
        # The cutting rig owns mature, separable crowns and their stubs.
        plant.visible=phase>0 and not (phase>=4 and w.holding.Pollard.species(g.card(i).id))
        if phase==0:
            if kernels==seeds.size():
                var bean:=SeedPreview.kernel()
                seeds.append(bean)
                add_child(bean)
                bean.scale=Vector3(.085,.064,.08)
            seeds[kernels].position=plant.position+Vector3.UP*.084
            seeds[kernels].visible=true
            kernels+=1
        var cell:=V.cell(p)
        var lee:=g.shelters[i]
        var exposed:=w.water.patch.wind[cell]*lee.factor(wind)
        # Variation is rooted in the site, so the same seed keeps its
        # silhouette through a reload. Keep tree trunk ratios intact.
        var seed_form:=sin(17.31*p.x+7.16*p.y+k*5.11)
        var shade:=1.-w.water.patch.sun[cell]
        var stress:=g.strain[i]/360.
        var wide:=1.+.117*seed_form-.137*stress-.083*shade
        var height:=1.-.046*seed_form-.09*exposed+.083*shade
        plant.scale=Vector3(wide,height,wide-.082*seed_form)*scale_y
        var id:=g.card(i).id
        if g.card(i).is_tree:plant.scale=Vector3.ONE*scale_y
        if id in ["climbing_bean","squash"] and phase>0:
            var vine:=plant.get_node_or_null("Runner") as MeshInstance3D
            if not vine:
                vine=MeshInstance3D.new()
                vine.name="Runner"
                plant.add_child(vine)
            var support:=Vector3.INF
            var host:=g.poles[i]
            if host>=0:
                var base:=g.sites[host]
                var host_age:=maxi(0,sprouts.age(g,host,w.minute)) if projected else g.ages[host]
                var top:=g.card(host).height*g.vigour[host]*Form.scale_at(g.card(host),g.card(host).phase(host_age))
                support=V.point(base,top+w.water.offset(base))-plant.position
                support.y=snappedf(support.y,.08)
            if projected:
                var angle:=p.x*1.37+p.y*3.2
                if id=="squash":angle=-lee.opening.angle() if lee.opening.length_squared()>.0004 else -seed_form*PI
                show_runner(vine,id=="climbing_bean",h,scale_y,phase,support,angle)
            else:
                # Quantise stem length, never rebuild a mesh per wind tick.
                var length:=snappedf(scale_y,.035)
                var tag:=[p,support,length,phase,roundi(growth*6.),lee.opening]
                if vine.get_meta("shape",[])!=tag:
                    vine.set_meta("shape",tag)
                    if id=="climbing_bean":vine.mesh=Runner.new().bean(p,growth,length,support)
                    else:
                        var dir:=lee.opening.angle() if lee.opening.length_squared()>.0004 else seed_form*PI
                        vine.mesh=Runner.new().trail(p,length/h,dir,false,phase>=3)
                    vine.material_override=preload("res://render_3d/botanical.tres")
                if id=="climbing_bean":
                    vine.transform=Transform3D.IDENTITY
                    plant.scale=Vector3.ONE
                    plant.rotation=Vector3.ZERO
                else:
                    vine.transform=Transform3D(plant.transform.basis.inverse(),Vector3.ZERO)
        # Newly planted trees already have juvenile stages. Give their
        # established crowns the same slow, age-limited secondary growth.
        if g.card(i).is_tree and phase>0:
            var seasons:=Age.seasons(when)-Age.seasons(g.planted_at[i])
            plant.scale*=Age.growth(g.card(i).id,0,seasons)
        # One shared world-space root for every GLB submesh including
        # flowers and pods with their own growth pivots. Only upload a
        # changed set of per-instance parameters, never rebuild geometry.
        if holding.contains(cell):exposed*=G.screen(holding.cover)
        var root:=Vector4(p.x,plant.position.y,p.y,scale_y if id=="climbing_bean" else plant.scale.y)
        if g.poles[i]>=0:exposed*=.46
        var air:=Vector4(exposed,g.frost[i]/1440.,g.strain[i]/360.,.58 if h<.48 else 1.)
        if plant.get_meta("root",Vector4.ZERO)!=root or plant.get_meta("air",Vector4.ZERO)!=air or plant.get_meta("opening",Vector2.INF)!=lee.opening:
            plant.set_meta("root",root)
            plant.set_meta("air",air)
            plant.set_meta("opening",lee.opening)
            for part:Node in plant.get_children():
                if part is MeshInstance3D:
                    var piece:=part as MeshInstance3D
                    piece.set_instance_shader_parameter("exposure",exposed)
                    piece.set_instance_shader_parameter("damage",air.y)
                    if not g.card(i).is_tree:
                        piece.set_instance_shader_parameter("crown_origin",root)
                        piece.set_instance_shader_parameter("habit",Vector4(lee.opening.x,lee.opening.y,air.z,air.w))
        Form.parts(plant,growth)

    for j:int in range(kernels,seeds.size()):seeds[j].visible=false

func tend_ivy(g:G)->void:
    for p:Vector2 in wall_plants.keys():
        if not g.soil.ivy.has(V.cell(p)):
            wall_plants[p].queue_free()
            wall_plants.erase(p)
    for i:int in g.soil.ivy:
        var p:=V.position_of(i)
        if not wall_plants.has(p):
            var plant:=MeshInstance3D.new()
            plant.position=V.point(p)
            add_child(plant)
            wall_plants[p]=plant
        var vine:=wall_plants[p]
        var band:=floori(g.soil.ivy[i]*.04)
        if vine.get_meta("band",-1)==band:continue
        vine.set_meta("band",band)
        vine.mesh=Runner.new().trail(p,.11+.89*band/40.,sin(i)*PI,true,false)

func vertex(p:Vector2,c:Color,w:W) -> void:
    lines.surface_set_color(c)
    lines.surface_add_vertex(V.point(p,w.water.offset(p)+w.volume_at(p)+lift))

func strip(a:Vector2,b:Vector2,width:float,tone:Color,w:W) -> void:
    var d:=(b-a).normalized().orthogonal()*width
    for p:Vector2 in [a+d,a-d,b+d,a-d,b-d,b+d]:vertex(p,tone,w)

func ring(p:Vector2,r:float,c:Color,w:W,wide:bool=false) -> void:
    var a:=p+Vector2.RIGHT*r
    for j:int in range(1,49):
        var b:=p+Vector2.from_angle(TAU*j/48.)*r
        strip(a,b,.024 if wide else .014,c,w)
        a=b

func link(a:Vector2,b:Vector2,w:W,tone:Color=GOLD) -> void:
    for j:int in 12:
        strip(a.lerp(b,j/12.),a.lerp(b,(j+.72)/12.),.03,tone,w)

func roots(w:W,aim:Vector2,kind:int,enabled:bool,legal:bool,overhead:bool) -> void:
    lines.clear_surfaces()
    var g:=w.garden
    if not enabled or (kind<0 and not overhead and g.nearest(aim,5.)<0):return
    lift=.31 if overhead else .14
    lines.surface_begin(Mesh.PRIMITIVE_TRIANGLES,ink)
    if kind>=0 and g.nearest(aim,.69)<0:
        ring(aim,G.cards[kind].radius,MINT if legal else CORAL,w,true)
        ring(aim,.18,GOLD if legal else CORAL,w)
    for i:int in g.sites.size():
        var p:=g.sites[i]
        if not overhead and aim.distance_to(p)>5.:continue
        var candidate:=false
        var competing:=false
        if kind>=0 and G.overlap(kind,aim,g.kinds[i],p):
            var a:=G.recipe(kind)
            var b:=G.recipe(g.kinds[i])
            candidate=(a>=0 and g.card(i).id in G.GROUPS[a] and kind!=g.kinds[i]) or (b>=0 and G.cards[kind].id in G.GROUPS[b] and kind!=g.kinds[i])
            var crop:=G.cards[kind]
            var other:=g.card(i)
            competing=G.rivals(crop,other,aim.distance_squared_to(p))
            if crop.id=="broad_bean" and other.id in G.Web.HERBS and g.rules.values[g.rules.WILDLIFE]>0:
                candidate=true
        if legal and (candidate or competing):link(aim,p,w,CORAL if competing else GOLD)
        var active:=g.guild[i]>=0
        var tint:=GOLD if active or candidate else Color("93d8d8ae")
        ring(p,g.card(i).radius,CORAL if competing else tint,w,active or competing)
        if active:
            for j:int in g.sites.size():
                if i==j or g.kinds[j]==g.kinds[i] or g.stage(j)==0:continue
                if g.card(j).id in G.GROUPS[g.guild[i]] and G.overlap(g.kinds[i],p,g.kinds[j],g.sites[j]):
                    link(p,g.sites[j],w)
    lines.surface_end()
