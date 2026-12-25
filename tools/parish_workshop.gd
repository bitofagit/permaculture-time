extends SceneTree
## A script-free study model. Keep movable objects editable, and keep
## materials and meshes shared. Saving this scene never touches save data.
const Game:=preload("res://main.gd")
var parish:=Node3D.new()
var shapes:=0
func _initialize()->void:build.call_deferred()

func gather(src:Node,group:Node3D)->void:
    if src is Node3D and not (src as Node3D).visible:return
    var clone:Node3D
    if src is MeshInstance3D:
        var old:=src as MeshInstance3D
        if not old.mesh or not old.mesh is ArrayMesh:return
        var item:=MeshInstance3D.new()
        item.mesh=old.mesh
        item.material_override=old.material_override
        clone=item
    elif src is MultiMeshInstance3D:
        var old:=src as MultiMeshInstance3D
        if not old.multimesh or not old.multimesh.mesh:return
        var item:=MultiMeshInstance3D.new()
        item.multimesh=old.multimesh
        item.material_override=old.material_override
        clone=item
    elif src is Label3D:
        clone=src.duplicate(0) as Node3D
    if clone:
        shapes+=1
        clone.name=str(src.name).replace("@","").strip_edges()+" "+str(shapes)
        group.add_child(clone,true)
        clone.owner=parish
        clone.transform=(src as Node3D).global_transform
    for part:Node in src.get_children():gather(part,group)

func section(label:String)->Node3D:
    var group:=Node3D.new()
    group.name=label
    parish.add_child(group)
    group.owner=parish
    return group

func build()->void:
    var g:=Game.new()
    root.add_child(g)
    g.skip_exit_save=true
    g.set_process(false)
    g.present(.016)
    parish.name="Mossbeck Parish"
    var structure:=section("Longhouse")
    var fields:=section("Lower fields")
    var paths:=section("Lane and beck")
    var valley:=section("Reserve and market")
    var farm:=section("Home farm")
    gather(g.land,section("Contours"))
    gather(g.grove,farm)
    gather(g.lane,farm)
    gather(g.rides.fleet,section("Rides"))
    gather(g.estate.precinct,section("High Street and Lower Ings"))
    gather(g.kennel,section("Dogs"))
    gather(g.estate.house,structure)
    gather(g.estate.fields,fields)
    gather(g.estate.intakes,section("Drystone walls"))
    for item:Node in g.estate.get_children():
        if item not in [g.estate.house,g.estate.fields,g.estate.trail,g.estate.intakes,g.estate.precinct]:gather(item,paths)
    var country:=g.estate.trail.country
    country.move(country.TOWN,true)
    for i:int in 48:country.move(country.TOWN)
    gather(country,valley)
    var sun:=DirectionalLight3D.new()
    sun.rotation_degrees=Vector3(-49.,-35.,0.)
    parish.add_child(sun)
    sun.owner=parish
    var camera:=Camera3D.new()
    parish.add_child(camera)
    camera.owner=parish
    camera.position=Vector3(-36,133,83)
    camera.rotation.x=-.84
    var packed:=PackedScene.new()
    var ok:=packed.pack(parish)==OK
    if ok:ok=ResourceSaver.save(packed,"res://Parish.scn",ResourceSaver.FLAG_COMPRESS)==OK
    if ok:
        var check:PackedScene=ResourceLoader.load("res://Parish.scn","PackedScene",ResourceLoader.CACHE_MODE_IGNORE)
        var copy:=check.instantiate()
        ok=copy.get_node("Longhouse").get_child_count()>14 and copy.get_node("Lower fields").get_child_count()>=9 and copy.get_node("Drystone walls").get_child_count()>12 and copy.get_node("Lane and beck").get_child_count()>24
        copy.free()
    print("PARISH WORKSHOP ",ok,"   /   ",shapes," objects")
    parish.free()
    g.free()
    quit(0 if ok else 1)
