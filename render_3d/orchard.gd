class_name Orchard
extends Node3D
const V := preload("res://sim/valley.gd")
const WALLS: Array[float]=[V.GATE,-20.,8.,-32.]
const CHANCES := ["ash","poplar","ash","rowan"]
var rnd := RandomNumberGenerator.new()
var solids: Array[Vector3] = []
var flocks: Array[Node3D] = []
var tree_source := "built-in"
var oak: Node3D
var props:Array[Node3D]=[]
var stones_group:MultiMeshInstance3D
var cutaway:=false
var meadow_mat := ShaderMaterial.new()
var vegetation: Array[MultiMeshInstance3D]=[]

static func obj(asset:String) -> Node3D:
    var scene := load("res://art/"+asset+".glb") as PackedScene
    return scene.instantiate() as Node3D

func place(asset:String,p:Vector2,size:float=1.,angle:float=0.) -> Node3D:
    var n := obj(asset)
    add_child(n)
    props.append(n)
    n.position=V.point(p)
    n.rotation.y=angle
    n.scale=Vector3.ONE*size
    return n

func replacement(root:String) -> Node3D:
    var path:=root.path_join("apple.glb")
    if not FileAccess.file_exists(path): return null
    var doc:=GLTFDocument.new()
    var state:=GLTFState.new()
    if doc.append_from_file(path,state)!=OK: return null
    var node:=doc.generate_scene(state) as Node3D
    if not node: return null
    var wrapper:=Node3D.new()
    add_child(wrapper)
    wrapper.add_child(node)
    var bounds:=AABB()
    for child:Node in wrapper.find_children("*","MeshInstance3D",true,false):
        var mesh:=child as MeshInstance3D
        var local:Transform3D=wrapper.global_transform.affine_inverse()*mesh.global_transform
        var box:=local*mesh.get_aabb()
        bounds=box if not bounds.has_volume() else bounds.merge(box)
    if bounds.size.y < .01 or not bounds.is_finite():
        wrapper.queue_free()
        return null
    var center:=bounds.get_center()
    node.position-=Vector3(center.x,bounds.position.y,center.z)
    wrapper.scale=Vector3.ONE*(6.4/bounds.size.y)
    wrapper.position=V.point(V.TREE)
    tree_source=path
    return wrapper

func setup(custom:String) -> void:
    rnd.seed=31216
    oak=replacement(custom)
    if not oak: oak=place("apple",V.TREE,1.10,.18)
    if not props.has(oak):props.append(oak)
    print("Orchard asset: ",tree_source)
    solids.append(Vector3(V.TREE.x,V.TREE.y,.7))
    place("gate",Vector2(0,V.GATE),1.,0)
    place("home",V.BARN)
    place("shed",V.SHED)
    place("well",V.WELL)
    place("butt",V.BUTT)
    place("nettle",V.NETTLE)
    place("mint",V.MINT)
    for spot:Vector2 in [V.BARN,V.SHED]:
        var lamp:=OmniLight3D.new()
        lamp.light_color=Color("ffcf83")
        lamp.light_energy=2.1
        lamp.omni_range=5.
        lamp.position=V.point(spot,2.32)
        add_child(lamp)
    for p: Vector2 in [Vector2(-9,21),Vector2(-17,6),Vector2(-24,-8),Vector2(-25,-14),Vector2(-7,-18),Vector2(14,-1),Vector2(21,11),Vector2(9,-18),Vector2(14,-22),Vector2(-11,33)]:
        var size:=rnd.randf_range(.84,1.26)
        place("ash" if p.x!=-17 else "rowan",p,size,rnd.randf()*TAU)
        solids.append(Vector3(p.x,p.y,size*.6))
    for i:int in 84:
        var p:=Vector2(rnd.randf_range(-38,38),rnd.randf_range(-38,38))
        if absf(p.x)<23. and p.y > -24.: continue
        if absf(p.x-V.channel(p.y))<4.:continue
        var name_index:=rnd.randi_range(0,3) if i%6==1 else i%3
        place(str(CHANCES[name_index]),p,rnd.randf_range(.74,1.55),i*2.4)
        solids.append(Vector3(p.x,p.y,.65))
    for i:int in 13:
        var p:=Vector2(rnd.randf_range(13,24),rnd.randf_range(-16,9)) if i>3 else Vector2(-rnd.randf_range(7,12),rnd.randf_range(3,11))
        flocks.append(place("sheep",p,rnd.randf_range(.7,1.05),rnd.randf()*TAU))
    make_walls()
    sow()
    print("Fell planted, trees ",solids.size())

func instances(mesh:Mesh,transforms:Array[Transform3D],colors:PackedColorArray,shade:bool=false) -> MultiMeshInstance3D:
    var group:=MultiMeshInstance3D.new()
    var batch:=MultiMesh.new()
    batch.transform_format=MultiMesh.TRANSFORM_3D
    batch.use_colors=true
    batch.mesh=mesh
    batch.instance_count=transforms.size()
    for i:int in transforms.size():
        batch.set_instance_transform(i,transforms[i])
        batch.set_instance_color(i,colors[i])
    group.multimesh=batch
    group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shade else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(group)
    return group

func make_walls() -> void:
    var colored:=StandardMaterial3D.new()
    colored.vertex_color_use_as_albedo=true
    colored.roughness=.94
    var stones:Array[Transform3D]=[]
    var colors:=PackedColorArray()
    for line:int in 4:
        var z:float=WALLS[line]
        for tier:int in 5:
            var x:=-39.
            while x<39.:
                var width:=rnd.randf_range(.35,.8) if tier<4 else rnd.randf_range(.16,.31)
                var dz:=(0. if line==0 else sin(.16*x)*2.8)
                var p:=Vector2(x,z+dz)
                if wall_at(line,x):
                    var h:=.28 if tier<4 else .39
                    var t:=Basis.from_euler(Vector3(rnd.randf_range(-.11,.11),rnd.randf_range(-.19,.19),rnd.randf_range(-.21,.21)))
                    t=t.scaled_local(Vector3(width*1.03,h*rnd.randf_range(.86,1.23),(.52-.043*tier)*rnd.randf_range(.95,1.21)))
                    var at:=V.point(p,tier*.216-.012+rnd.randf_range(-.038,.038))
                    stones.append(Transform3D(t,at))
                    var c:=Color("655846").lerp(Color("b7b69e"),rnd.randf())
                    if rnd.randf()<.16:c=Color("6f7745")
                    colors.append(c.srgb_to_linear())
                x+=width
    var block:=BoxMesh.new()
    block.material=colored
    instances(block,stones,colors,true)
    var pebbles:=SphereMesh.new()
    pebbles.radial_segments=6
    pebbles.rings=3
    pebbles.material=colored
    stones.clear()
    colors.clear()
    for i:int in 1150:
        var z:=rnd.randf_range(-35,36)
        var x:=(V.path(z) if i%2==0 else V.channel(z))+rnd.randf_range(-2.4,2.4)
        var s:=rnd.randf_range(.03,.25) if i%2==0 else rnd.randf_range(.05,.63)
        stones.append(Transform3D(Basis(Vector3.UP,rnd.randf()*TAU).scaled_local(Vector3(s,s*.35,s*.82)),V.point(Vector2(x,z))))
        colors.append(Color("524737").lerp(Color("c6b48e"),rnd.randf()).srgb_to_linear())
    stones_group=instances(pebbles,stones,colors)

static func wall_at(line:int,x:float) -> bool:
    match line:
        0:return absf(x)>6.85
        1:return x < -19 or (x > -5 and x<1) or x>7
        2:return x < -21 or x>15
        _:return (absf(x)>9)

func clear_position(p:Vector2) -> bool:
    if absf(p.x)>37.5 or absf(p.y)>37.5:return false
    if V.blocked(p):return false
    if absf(p.y-V.GATE)<.54 and absf(p.x)>1.39:return false
    if absf(p.x+1.56)<.37 and p.y>V.GATE-3.58 and p.y<V.GATE:return false
    for j:int in range(1,4):
        var z:float=WALLS[j]
        if absf(p.y-z-sin(p.x*.16)*2.8)<.58 and wall_at(j,p.x):return false
    for c:Vector3 in solids:
        if p.distance_squared_to(Vector2(c.x,c.y))<c.z*c.z:return false
    return true

func tool_clear(from:Vector2,tip:Vector2,wide:bool) -> bool:
    var front:=tip-from
    var span:=front.length()
    if is_zero_approx(span):return false
    front/=span
    # Stop a moving implement at the first fence, even if the aimed point is clear.
    var end:=span+(1.2 if wide else 0.)
    var steps:=ceili(end/.21)
    for k:int in range(1,steps+1):
        if not clear_position(from+front*(end*k/steps)):return false
    if wide:
        for k:int in 10:
            if not clear_position(tip+Vector2.from_angle(k*TAU/10.)*1.14):return false
    return true

func grass_mesh(flora:bool) -> ArrayMesh:
    var s:=SurfaceTool.new()
    s.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i:int in (5 if flora else 14):
        var a:=i*2.399
        var pos:=Vector3(cos(a),0,sin(a))*rnd.randf_range(.015,.33)
        var h:=rnd.randf_range(.18,.45)* (1.55 if flora else 1.)
        var side:=Vector3(-sin(a),0,cos(a))*(.015 if flora else .040)
        var tip:=pos*1.39+Vector3.UP*h
        s.set_normal(Vector3.UP)
        s.set_color(Color(.06,.22,.03) if flora else Color.WHITE)
        s.set_uv(Vector2.ZERO)
        s.add_vertex(pos-side)
        s.add_vertex(pos+side)
        s.set_uv(Vector2(0.,1.))
        s.add_vertex(tip)
        if flora:
            s.set_color(Color(1.8,1.6,1.2))
            for j:int in 5:
                var a2:=j*TAU/5.
                var arm:=Vector3(sin(a2),.51,cos(a2))*.057
                var edge:=Vector3(-arm.z,0,arm.x)*.41
                s.add_vertex(tip)
                s.add_vertex(tip+arm-edge)
                s.add_vertex(tip+arm+edge)
    var mesh:=s.commit()
    mesh.surface_set_material(0,meadow_mat)
    return mesh

func sow() -> void:
    meadow_mat.shader=preload("res://render_3d/grass.gdshader")
    for kind:int in 2:
        var plant:=grass_mesh(kind==1)
        var ts:Array[Transform3D]=[]
        var colors:=PackedColorArray()
        for i:int in (51500 if kind==0 else 5300):
            var x:=rnd.randf_range(-39,39)
            var z:=rnd.randf_range(-39,39)
            var p:=Vector2(x,z)
            var grain:=sin(x*1.42+z*.77)+sin(z*1.8+x*.42)
            if V.shed(p) or p.distance_to(V.MINT)<.64 or p.distance_to(V.NETTLE)<.64:continue
            if V.clay(x,z)>rnd.randf_range(.36,.9) or p.distance_to(V.BARN)<5: continue
            if kind and grain<.38:continue
            var s:=rnd.randf_range(.5,1.35)+grain*.19
            ts.append(Transform3D(Basis(Vector3.UP,i*2.39).scaled_local(Vector3(1,s,1)),V.point(p,-.043)))
            var c:=Color("557d35").lerp(Color("c9c557"),clampf(.1*grain+rnd.randf_range(.05,.80),0.,1.))
            if kind:c=(Color("fff4cb") if grain>1. else (Color("f5af1d") if cos(z*.8)<0 else Color("a368bb")))
            colors.append(c.srgb_to_linear())
        vegetation.append(instances(plant,ts,colors))

func obstructed(q:Vector3) -> bool:
    var p:=Vector2(q.x,q.z)
    var h:=q.y-V.height(q.x,q.z)
    if h<.31:return true
    # The gate is a rigid model on one foundation, even where the hill falls away.
    if absf(p.y-V.GATE)<3.7 and q.y<V.height(0,V.GATE)+2.05:
        if absf(p.y-V.GATE)<.38 and absf(p.x)>1.52 and absf(p.x)<7.17:return true
        if absf(p.x+1.56)<.33 and p.y<=V.GATE:return true
    var house:=(p-V.BARN).abs()
    if V.shed(p) and h<3.6:return true
    if house.x<4.8 and house.y<3.88 and h<6.25:return true
    for c:Vector3 in solids:
        var r:=c.z+.24 if h<2.31 else c.z*3.56
        if h<8. and p.distance_squared_to(Vector2(c.x,c.y))<r*r:return true
    return false

func reveal(section:bool,at:Vector2) -> void:
    if not section and not cutaway:return
    cutaway=section
    stones_group.visible=not section
    for v:MultiMeshInstance3D in vegetation:v.visible=not section
    for node:Node3D in props:
        var d:=(Vector2(node.position.x,node.position.z)-at).abs()
        node.visible=not section or maxf(d.x,d.y)>8.
