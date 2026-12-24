extends SceneTree
## Bake an editable scene per garden in a separate workshop copy. Never
## replace a scene the player may have edited. Only the explicit flag
## --make-field-scenes writes. Run again without the flag to load them all.
const Visit:=preload("res://render_3d/regional_gardens.gd")
const Preview:=preload("res://tools/field_preview.gd")
const Card:=preload("res://sim/field_lesson.gd")
const Library:=preload("res://sim/garden.gd")
const Weather:=preload("res://physics_juice/weather.gd")
const DIR:="res://workshop/Field School"
var scene:Node3D
var groups:Dictionary[String,Node3D]={}
var source:Visit
var meshes:Dictionary[Mesh,String]={}

func _initialize()->void:run.call_deferred()

func group(label:String)->Node3D:
    if not groups.has(label):
        var n:=Node3D.new()
        n.name=label
        scene.add_child(n)
        n.owner=scene
        n.set_display_folded(true)
        groups[label]=n
    return groups[label]

func take(node:Node)->void:
    node.owner=scene
    node.set_display_folded(true)
    # Retain links to GLB scenes. Their imported children belong to the
    # source asset. Procedurally generated children belong to the snapshot.
    if not node.scene_file_path.is_empty():return
    for child:Node in node.get_children():
        if str(child.name).begins_with("@"):child.name="Part "+str(child.get_index()+1)
        take(child)

func transfer(n:Node,label:String,title:String)->void:
    var parent:=group(label)
    n.get_parent().remove_child(n)
    n.name=title
    parent.add_child(n,true)
    take(n)

func capture(view:Preview,site:int)->void:
    var target:=source.owl_point if site==4 else source.sites[site]
    var offset:=Vector3(.54,1.18,3.25)
    for j:int in 16:
        var dir:=Vector2.DOWN.rotated(j*PI/8.)
        var delta:=Vector3(dir.x,0.,dir.y)*(2.27 if site==4 else 2.8)+Vector3.UP*(.2 if site==4 else 1.12)
        var q:=target+delta
        if source.free_at(Vector2(q.x,q.z)) and source.clear_line(q,target):
            offset=delta
            break
    var title:="Professor Lint" if site==4 else source.lesson.names[site]
    var marker:=Marker3D.new()
    marker.name=str(site+1)+" "+title
    marker.position=target
    marker.gizmo_extents=.25
    group("Survey points").add_child(marker)
    marker.owner=scene
    view.bookmarks.append(target)
    view.offsets.append(offset)

func build(index:int,path:String)->bool:
    if FileAccess.file_exists(path):
        printerr("Existing field scene retained ",path)
        return false
    scene=Node3D.new()
    root.add_child(scene)
    source=Visit.new()
    root.add_child(source)
    source.build_site(index,true)
    source.vegetation.focus(Vector3(0,1,1),10.)
    source.idle_site(2.5,Vector2(0,9))
    var weather:=Weather.new()
    root.add_child(weather)
    weather.setup()
    weather.sync(0.,.18,Vector3.ZERO,.91)
    weather.daylight(Vector3(.53,.64,.39).normalized())
    weather.environment.fog_density=.00265
    weather.drops.emitting=false
    await process_frame
    await process_frame
    for child:Node in weather.get_children():
        if child is WorldEnvironment:transfer(child,"Light and sky","Sky")
        elif child==weather.sun:transfer(child,"Light and sky","Sun")
    weather.free()
    var c:=source.lesson
    scene.name=c.place
    scene.set_meta("grower",c.owner)
    scene.set_meta("letter",c.question)
    var view:=Preview.new()
    view.name="Field camera"
    view.fov=54.
    view.bookmarks=PackedVector3Array([Vector3(0,.27,-1.)])
    view.offsets=PackedVector3Array([Vector3(5.,24.,24.)])
    scene.add_child(view)
    view.owner=scene
    view.bookmark(0)
    for i:int in 5:capture(view,i)
    for name:String in source.florals:meshes[source.florals[name]]=name.trim_prefix("flora_").capitalize()
    for child:Node in source.get_children():
        if not child is Node3D or not (child as Node3D).visible:continue
        var item:=child as Node3D
        if child==source.resident:transfer(child,"Tutor","Professor Lint")
        elif child==source.turf:transfer(child,"Landscape","Grasses")
        elif child==source.centre_bug:transfer(child,"Plants and wildlife","Ladybird")
        elif child==source.stream or (child is MeshInstance3D and (child in source.tick_water or child in source.trickles)):transfer(child,"Landmarks","Water")
        elif child is MeshInstance3D and child in source.streamers:transfer(child,"Landmarks","Ribbon")
        elif str(child.name).begins_with("Detail_"):
            transfer(child,"Kitchen garden",str(child.name).trim_prefix("Detail_").capitalize())
        elif item.scene_file_path!="":
            var name:=item.scene_file_path.get_file().get_basename().capitalize()
            transfer(child,"Imported models",name)
        elif child is Label3D:transfer(child,"Landmarks","Bed label")
        elif child is MeshInstance3D:
            var mesh:=(child as MeshInstance3D).mesh
            if meshes.has(mesh):transfer(child,"Plants and wildlife",meshes[mesh])
            elif child.get_index()==0 and not groups.has("Landscape"):transfer(child,"Landscape","Skyline")
            else:transfer(child,"Landscape","Ground and hand-built details")
    source.free()
    var packed:=PackedScene.new()
    var ok:=packed.pack(scene)==OK
    if ok:ok=ResourceSaver.save(packed,path,ResourceSaver.FLAG_COMPRESS)==OK
    print("BAKED ",index," ",scene.name," ",ok)
    groups.clear()
    meshes.clear()
    scene.free()
    return ok

func inspect(index:int,path:String)->bool:
    var packed:=load(path) as PackedScene
    if packed==null:return false
    var garden:=packed.instantiate() as Node3D
    root.add_child(garden)
    var cam:=garden.get_node("Field camera") as Preview
    var ready:=cam!=null and cam.bookmarks.size()==6 and garden.get_node("Survey points").get_child_count()==5 and garden.has_node("Tutor/Professor Lint")
    var count:=0
    for item:Node in garden.find_children("*","MultiMeshInstance3D",true,true):
        var data:=(item as MultiMeshInstance3D).multimesh
        if not data or not data.mesh or data.instance_count<1:ready=false
        count+=1
    if index<3 and count==0:ready=false
    var shots:=OS.get_environment("MOSSBECK_SHOTS")
    for n:int in 6:
        cam.bookmark(n)
        if cam.position.distance_squared_to(cam.bookmarks[n])<1.:ready=false
        if shots and DisplayServer.get_name()!="headless" and (n==0 or n==5 or index==0):
            for tick:int in 4:await process_frame
            root.get_texture().get_image().save_png(shots.path_join("workshop%d_%d.png"%[index,n]))
    print("VIEW ",index," ",garden.name," ",count," crop batches ",ready)
    garden.free()
    return ready

func run()->void:
    var bake:=OS.get_cmdline_user_args().has("--make-field-scenes")
    if bake and DisplayServer.get_name()=="headless":
        printerr("Bake with a renderer to capture crop buffers")
        quit(1)
        return
    var _library:=Library.new(false)
    if Library.ids.is_empty():quit(1);return
    if bake:DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
    for i:int in Card.COUNT:
        var path:=DIR.path_join("%02d "%(i+1)+Card.new(i).place+".scn")
        var passed:=await build(i,path) if bake else await inspect(i,path)
        if not passed:quit(1);return
        await process_frame
    print("WORKSHOP OK ",Card.COUNT)
    quit()
