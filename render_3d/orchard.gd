class_name Orchard
extends Node3D
const V := preload("res://sim/valley.gd")
const Steps:=preload("res://sim/footholds.gd")
const WALLS:=Steps.WALLS
const CHANCES := ["ash","poplar","ash","rowan"]
var rnd := RandomNumberGenerator.new()
var trees:Dictionary[Vector2,Node3D]={}
const Age:=preload("res://sim/tree_age.gd")
const Walk:=preload("res://sim/walk.gd")
var base_scale:Dictionary[Vector2,Vector3]={}
var last_tree_day:=-1
var last_season:=-1.
var crown_height:Dictionary[Vector2,float]={}
var cleared_by:=preload("res://sim/pasture.gd").new()
var solids: Array[Vector3] = []
var flocks: Array[Node3D] = []
var tree_source := "built-in"
var oak: Node3D
var panels:Node3D
var wand:Node3D
var props:Array[Node3D]=[]
var stones_group:MultiMeshInstance3D
var cutaway:=false
var lanterns:=preload("res://render_3d/lanterns.gd").new()
var meadow_mat := ShaderMaterial.new()
var powder:=ShaderMaterial.new()
# Minimum local height exposed to snowfall for each fixed model.
const OUTDOORS:Dictionary[String,float]={
    "produce_barn":3.15,"cart_house":3.15,"home":3.9,"shed":2.8,"gate":0.,"well":.72,"butt":1.1,"logstore":1.
}
var vegetation: Array[MultiMeshInstance3D]=[]

static func obj(asset:String) -> Node3D:
    var scene := load("res://art/"+asset+".glb") as PackedScene
    return scene.instantiate() as Node3D

static func crown_asset(asset:String,p:Vector2) -> String:
    var choice:=0
    if asset in ["ash","poplar","rowan"]:
        choice=posmod(roundi(p.x*731.+p.y*179.-p.x*p.y*11.7),4 if asset=="ash" else 2)
    elif asset=="fir" and p==V.FIRS[1]:choice=1
    return asset if choice==0 else asset+"_"+str(choice)

func place(asset:String,p:Vector2,size:float=1.,angle:float=0.) -> Node3D:
    # Choose a crown without drawing from the valley RNG. The same tree
    # must still cast the same simulated shelter and validate old saves.
    var n := obj(crown_asset(asset,p))
    if asset in OUTDOORS:
        for piece:Node in n.get_children():
            var mesh:=piece as MeshInstance3D
            if mesh:
                mesh.material_override=powder
                mesh.set_instance_shader_parameter("shelter_below",OUTDOORS[asset])
    if asset.begins_with("crops/"):
        for part:Node in n.get_children():
            if part is MeshInstance3D:
                (part as MeshInstance3D).material_override=preload("res://render_3d/botanical.tres")
                (part as MeshInstance3D).set_instance_shader_parameter("exposure",.53)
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

func register_tree(w:Walk,p:Vector2,kind:String,node:Node3D,radius:float) -> void:
    trees[p]=node
    solids.append(Vector3(p.x,p.y,radius))
    base_scale[p]=node.scale
    # Measure each original crown once, including the optional custom apple.
    # The imported mesh bounds stay in local units as the tree grows.
    var peak:=0.
    for child:Node in node.find_children("*","MeshInstance3D",true,false):
        var piece:=child as MeshInstance3D
        var relative:=node.global_transform.affine_inverse()*piece.global_transform
        peak=maxf(peak,(relative*piece.get_aabb()).end.y)
    crown_height[p]=peak
    w.tree_species[p]=kind
    w.tree_years_at_start[p]=Age.estimate(kind,p,1.1 if p==V.TREE else node.scale.y)

func grip_height(p:Vector2) -> float:
    # Boots remain below the crown. Keep the strongest fork within reach
    # of a person hanging alongside the trunk, even on the shortest trees.
    return maxf(2.1,crown_height[p]*trees[p].scale.y-1.74)

## Refresh established crowns when the farm date changes. sim/tree_age.gd computes the
## size from the original age so a rewind can make the tree small again.
func age_trees(w:Walk,minute:int) -> void:
    var day:=floori(minute/1440.)
    if day==last_tree_day:return
    last_tree_day=day
    # O(1) on ordinary frames and throughout dormancy. For a changed
    # season evaluate each tree once, regardless of how far the pin moved.
    # Rebuild from the original scales to avoid drift on repeated rewinds.
    var elapsed:=Age.seasons(minute)
    if elapsed==last_season:return
    last_season=elapsed
    for p:Vector2 in trees:
        var gain:=Age.growth(w.tree_species[p],w.tree_years_at_start[p],elapsed)
        # A young crown gains spread relative to its leader as it fills
        # out. This is absolute from the original age, including on rewind.
        var shape:=Age.breadth(w.tree_species[p],w.tree_years_at_start[p],elapsed)
        trees[p].scale=base_scale[p]*gain*Vector3(shape,1.,shape)

func setup(custom:String,w:Walk) -> void:
    rnd.seed=31216
    oak=replacement(custom)
    powder.shader=preload("res://render_3d/settling.gdshader")
    if not oak: oak=place("apple",V.TREE,1.10,.18)
    if not props.has(oak):props.append(oak)
    print("Orchard asset: ",tree_source)
    register_tree(w,V.TREE,"apple",oak,.7)
    var gate:=place("gate",Vector2(0,V.GATE),1.,0)
    # Span the existing stores with an open cart passage. The stone is
    # part of the wall, inside the existing collision envelope.
    var link:=place("ginnel",Vector2(.1,32.5))
    link.position.y=V.height(-5.9,31.35)
    place("watcher",Vector2(-8.6,V.GATE+.255))
    var house:=place("home",V.BARN)
    panels=obj("solar")
    wand=obj("storm_wand")
    house.add_child(panels)
    house.add_child(wand)
    house.add_child(obj("workstation"))
    house.add_child(preload("res://render_3d/wardrobe.gd").new().cabinet())
    wand.hide()
    var shed:=place("shed",V.SHED)
    lanterns.setup(gate,house,shed)
    place("well",V.WELL)
    place("butt",V.BUTT)
    place("logstore",Steps.LOG_STORE)
    place("butt",Steps.BARREL,1.,PI)
    place("crops/nettle",V.NETTLE,.89,.4)
    place("crops/water_mint",V.MINT,.54,-.3)
    for spot:Vector2 in [V.BARN,V.SHED]:
        var lamp:=OmniLight3D.new()
        lamp.light_color=Color("ffcf83")
        lamp.light_energy=2.1
        lamp.omni_range=5.
        lamp.position=V.point(spot,2.32)
        add_child(lamp)
    for p: Vector2 in [Vector2(-9,21),Vector2(-17,6),Vector2(-24,-8),Vector2(-25,-14),Vector2(-7,-18),Vector2(14,-1),Vector2(21,11),Vector2(9,-18),Vector2(14,-22),Vector2(-11,33)]:
        var size:=rnd.randf_range(.84,1.26)
        var kind:="ash" if p.x!=-17 else "rowan"
        register_tree(w,p,kind,place(kind,p,size,rnd.randf()*TAU),size*.6)
    for i:int in 84:
        var p:=Vector2(rnd.randf_range(-38,38),rnd.randf_range(-38,38))
        if absf(p.x)<23. and p.y > -24.: continue
        if absf(p.x-V.channel(p.y))<4.:continue
        var name_index:=rnd.randi_range(0,3) if i%6==1 else i%3
        var kind:=str(CHANCES[name_index])
        register_tree(w,p,kind,place(kind,p,rnd.randf_range(.74,1.55),i*2.4),.65)
    for p:Vector2 in V.FIRS:
        var size:=1.14 if p==V.FIRS[0] else .95
        register_tree(w,p,"fir",place("fir",p,size,p.x*.77),.59*size)
    for i:int in 13:
        var p:=Vector2(rnd.randf_range(13,24),rnd.randf_range(-16,9)) if i>3 else Vector2(-rnd.randf_range(7,12),rnd.randf_range(3,11))
        flocks.append(place("sheep",grazing_patch(p),rnd.randf_range(.7,1.05),rnd.randf()*TAU))
    make_walls()
    sow()
    print("Fell planted, trees ",solids.size())

func grazing_patch(seed_point:Vector2) -> Vector2:
    # Leave room for a whole grazing arc without changing the valley RNG.
    for j:int in 96:
        var p:=seed_point+Vector2.RIGHT.rotated(j*2.4)*sqrt(float(j))*.8
        if seed_point.x<0.:
            if p.x< -14. or p.x> -5. or p.y<1. or p.y>11.:continue
        elif p.x<12. or p.x>21. or p.y< -15. or p.y>7.:continue
        if not clear_position(p) or absf(p.x-V.path(p.y))<1.6:continue
        if p.x>13. and p.y>6.+2.8*sin(p.x*.16):continue
        var clear:=true
        for other:Node3D in flocks:
            if p.distance_to(Vector2(other.position.x,other.position.z))<3.1:clear=false
        for tree:Vector3 in solids:
            if p.distance_to(Vector2(tree.x,tree.y))<tree.z+1.55:clear=false
        if clear:return p
    return seed_point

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
                if Steps.wall_at(line,x):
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
    block.material=powder
    instances(block,stones,colors,true)
    var pebbles:=SphereMesh.new()
    pebbles.radial_segments=6
    pebbles.rings=3
    pebbles.material=powder
    stones.clear()
    colors.clear()
    for i:int in 1150:
        var z:=rnd.randf_range(-35,36)
        var x:=(V.path(z) if i%2==0 else V.channel(z))+rnd.randf_range(-2.4,2.4)
        var s:=rnd.randf_range(.03,.25) if i%2==0 else rnd.randf_range(.05,.63)
        if V.paved(Vector2(x,z)) or V.inside(Vector2(x,z)):continue
        stones.append(Transform3D(Basis(Vector3.UP,rnd.randf()*TAU).scaled_local(Vector3(s,s*.35,s*.82)),V.point(Vector2(x,z))))
        colors.append(Color("524737").lerp(Color("c6b48e"),rnd.randf()).srgb_to_linear())
    stones_group=instances(pebbles,stones,colors)

# The old courtyard reserved just one whole grid cell for the two
# neighbours. Keep that exact mask for save validation, independently
# of where either actor starts today. Live movement uses lane_walkers.
const DELIVERY_TILE:=Vector2(-2,25)
func clear_position(p:Vector2,saved_layout:bool=false) -> bool:
    if saved_layout and p==DELIVERY_TILE:return false
    if V.blocked(p,true,not saved_layout):return false
    if Steps.at(p) not in [Steps.NONE,Steps.SHED,Steps.HOUSE]:return false
    return open_air(p,false)

# Never let a passer-by change the saved navigation mask. Only live foot
# and wheel collision follows the moving neighbours.
var lane_walkers:=PackedVector2Array([V.MABEL,V.KIT])
var traffic_clear:Callable
var outer_clear:Callable
var outer_lip:Callable

func hold_at(p:Vector2)->Vector3:
    if V.Reach.plot(p) or not outer_lip.is_valid():return Vector3.INF
    var ledge:Vector3=outer_lip.call(p)
    return ledge

func can_walk(p:Vector2)->bool:
    if traffic_clear.is_valid() and not traffic_clear.call(p):return false
    if V.Reach.plot(p):return open_air(p)
    return outer_clear.is_valid() and (outer_clear.call(p,.29)==true)

## Can the farmer stand here now? A moving visitor can block the way for a moment.
## Keep them out of the permanent map used to plan routes.
func open_air(p:Vector2,moving:bool=true) -> bool:
    if not V.Reach.plot(p):return false
    # Foot movement and mantle probes both call open_air, while the path
    # planner calls clear_position. Neither may cut through the loading bay.
    if p.y>24.:
        if V.blocked(p,true,false):return false
        if moving:
            for person:Vector2 in lane_walkers:
                if person.distance_squared_to(p)<.25:return false
    for c:Vector3 in solids:
        if p.distance_squared_to(Vector2(c.x,c.y))<c.z*c.z and not cleared_by.removed(Vector2(c.x,c.y)):return false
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
        var sample:=from+front*(end*k/steps)
        if not (clear_position(sample) if V.Reach.plot(sample) else can_walk(sample)):return false
    if wide:
        for k:int in 10:
            var rim:=tip+Vector2.from_angle(k*TAU/10.)*1.14
            if not (clear_position(rim) if V.Reach.plot(from) else can_walk(rim)):return false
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
        s.set_uv(Vector2(float(flora),0.))
        s.add_vertex(pos-side)
        s.add_vertex(pos+side)
        s.set_uv(Vector2(float(flora),1.))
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
            var strip:=absf(z-V.lane(x))
            if (strip<1.52 and (strip>.29 or absf(x)<9.)) or V.loading_bay(p):continue
            if V.paved(p):continue
            if V.shed(p) or p.distance_to(V.MINT)<.64 or p.distance_to(V.NETTLE)<.64:continue
            if V.clay(x,z)>rnd.randf_range(.36,.9) or p.distance_to(V.BARN)<5: continue
            if kind and grain<.38:continue
            var s:=rnd.randf_range(.5,1.35)+grain*.19
            ts.append(Transform3D(Basis(Vector3.UP,i*2.39).scaled_local(Vector3(1,s,1)),V.point(p,-.043)))
            var c:=Color("557d35").lerp(Color("c9c557"),clampf(.1*grain+rnd.randf_range(.05,.80),0.,1.))
            if kind:c=(Color("fff4cb") if grain>1. else (Color("f5af1d") if cos(z*.8)<0 else Color("a368bb")))
            colors.append(c.srgb_to_linear())
        vegetation.append(instances(plant,ts,colors))

# Finite clearance beside a roof edge lets the camera ease inward before
# its sightline hits the building. Use the physical eaves, not the larger
# collision footprint that keeps boots outside the walls.
var eaves:=Steps.height_at(V.SHED,Steps.SHED)
var beam_top:=Steps.height_at(V.WELL,Steps.BEAM)
var lid:=Steps.height_at(V.BUTT,Steps.BUTT)
var rail_top:=V.height(0.,V.GATE)+1.78
func yard_clearance(q:Vector3) -> float:
    var x:=absf(q.x-V.SHED.x)
    var z:=absf(q.z-V.SHED.y)
    var roof:=maxf(x-2.46,maxf(z-2.05,q.y-(eaves+.03-.366*minf(x,2.46))))
    var dx:=absf(q.x-V.WELL.x)
    var dz:=absf(q.z-V.WELL.y)
    var beam:=maxf(dx-.88,maxf(dz-.135,q.y-beam_top))
    var barrel:=maxf(Vector2(q.x,q.z).distance_to(V.BUTT)-.48,q.y-lid)
    var span:=minf(maxf(1.6-q.x,q.x-7.1),absf(q.x+1.91)-.26)
    var rail:=maxf(absf(q.z-V.GATE)-.22,maxf(span,q.y-rail_top))
    var gate:=maxf(absf(q.x+1.56)-.16,maxf(absf(q.z-V.GATE+1.71)-1.71,q.y-rail_top+.20))
    return minf(minf(rail,gate),minf(roof,minf(beam,barrel)))

func obstructed(q:Vector3,soft_yard:bool=false) -> bool:
    var p:=Vector2(q.x,q.z)
    var h:=q.y-V.height(q.x,q.z)
    if h<.31:return true
    if outer_clear.is_valid() and not V.Reach.plot(p):
        if V.Reach.indoors(p) and h>3.13:return true
        return not (outer_clear.call(p,.14,h)==true)
    if p.y>26. and ((V.loading_bay(p) and h<5.4) or (V.cart_body(p) and h<2.32)):return true
    # The gate is a rigid model on one foundation, even where the hill falls away.
    if not soft_yard and absf(p.y-V.GATE)<3.7 and q.y<V.height(0,V.GATE)+2.05:
        if absf(p.y-V.GATE)<.38 and ((p.x>1.52 and p.x<7.17) or absf(p.x+1.91)<.31):return true
        if absf(p.x+1.56)<.33 and p.y<=V.GATE:return true
    var ledge:=Steps.at(p)
    if soft_yard and ledge in [Steps.SHED,Steps.RIM,Steps.BEAM,Steps.BUTT,Steps.FENCE,Steps.LEAF]:ledge=Steps.NONE
    if ledge and q.y<Steps.height_at(p,ledge)+.11:return true
    var chimney:=(p-Steps.CHIMNEY).abs()
    if chimney.x<.7 and chimney.y<.8 and h<8.2:return true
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
    for p:Vector2 in trees:
        if cleared_by.removed(p):trees[p].hide()
