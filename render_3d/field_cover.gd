extends MultiMeshInstance3D
## The outfield tint costs a 19 KB upload on a change of day or edit.
## Close to the viewer, a single instanced trefoil mesh rises through it.
const F:=preload("res://sim/field_soil.gd")
const J:=preload("res://render_3d/joinery.gd")
const Cut:=preload("res://render_3d/spadeful.gd")
const LIMIT:=4096
var last:=-1
var origin:=Vector2.INF
var marks:ImageTexture
var map:=Image.create(F.WIDTH,F.HEIGHT,false,Image.FORMAT_RG8)
var trials:=PackedInt32Array()
var old:F

func setup(surface:ShaderMaterial)->void:
    marks=ImageTexture.create_from_image(map)
    surface.set_shader_parameter("nursing",marks)
    var plant:=J.new()
    var bud:=Vector3(.02,.23,-.01)
    plant.tri(Vector3.LEFT*.009,Vector3.RIGHT*.009,bud,"648A35")
    for j:int in 3:
        var d:=Vector3.RIGHT.rotated(Vector3.UP,j*TAU/3.)
        var across:=d.cross(Vector3.UP)*.062
        var centre:=bud+d*.102+Vector3.UP*.028
        var tip:=centre+d*.054
        for side:float in [-1.,1.]:
            var edge:=centre+side*across
            plant.tri(bud,centre,edge,"519036")
            plant.tri(centre,tip,edge,"85B84C")
            plant.tri(centre,tip,centre+side*across*.95+d*.024,"96C85F")
    multimesh=MultiMesh.new()
    multimesh.transform_format=MultiMesh.TRANSFORM_3D
    multimesh.mesh=plant.bake()
    multimesh.instance_count=LIMIT
    multimesh.visible_instance_count=0
    cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func sync(soil:F,water:RainField,p:Vector2,macro:bool)->void:
    visible=not macro
    var changed:=last!=soil.revision or old!=soil
    if changed:
        old=soil
        last=soil.revision
        trials.clear()
        map.fill(Color.BLACK)
        for i:int in soil.land:
            if not soil.clover[i] and not soil.dressing[i]:continue
            var foliage:=minf(1.,soil.roots[i]/54.)*minf(1.,soil.clover[i]/12.)
            map.set_pixel(i%F.WIDTH,floori(float(i)/F.WIDTH),Color(soil.dressing[i]/35.,foliage,0))
            if foliage>.045:trials.append(i)
        marks.update(map)
    if not changed and p.distance_squared_to(origin)<144.:return
    origin=p
    var n:=0
    var rng:=RandomNumberGenerator.new()
    for i:int in trials:
        if n>=LIMIT:break
        var spot:=F.centre(i)
        if p.distance_squared_to(spot)>2116.:continue
        rng.seed=i*1009
        var growth:=minf(1.,soil.roots[i]/54.)*minf(1.,soil.clover[i]/12.)
        for j:int in 336:
            if n>=LIMIT:break
            var q:=spot+Vector2(rng.randf_range(-1.89,1.89),rng.randf_range(-1.89,1.89))
            var scale_up:=rng.randf_range(.62,1.3)*sqrt(growth)
            var facing:=Basis(Vector3.UP,rng.randf_range(0.,TAU))
            if soil.at(q)!=i:continue
            var base:=Vector3(q.x,Cut.ground(q,water)+.014,q.y)
            multimesh.set_instance_transform(n,Transform3D(facing.scaled(Vector3.ONE*scale_up),base))
            n+=1
    multimesh.visible_instance_count=n
