extends SceneTree
## Make a separate set of editable display models. F6 lets you study the
## models with an orbit camera. F5 and the live campaigns are independent.
const Garden:=preload("res://sim/legacy_garden.gd")
const Stage:=preload("res://render_3d/legacy_stage.gd")
const Preview:=preload("res://tools/field_preview.gd")
const DIR:="res://workshop/Gardens"
const LABELS:Array[String]=["Upper dale","Draa oasis","WA wheatbelt","Bahia","Worm Food","Night watch","Village kiln"]
func _initialize()->void:run.call_deferred()
func run()->void:
    var write:="--make-gardens" in OS.get_cmdline_user_args()
    if write:DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
    for n:int in LABELS.size():
        var path:=DIR.path_join(LABELS[n]+".scn")
        if write and (FileAccess.file_exists(path) or not bake(n,path)):
            printerr("Could not create ",path,". Existing scenes are kept.")
            quit(1)
            return
        var packed:=load(path) as PackedScene
        if not packed:quit(2);return
        var group:=packed.instantiate() as Node3D
        root.add_child(group)
        var cam:=group.get_node("Study camera") as Preview
        var ok:=cam!=null and cam.bookmarks.size()==6 and group.get_child_count()>12
        if ok:
            for i:int in 6:
                cam.bookmark(i)
                if not cam.position.is_finite():ok=false
        print(group.name,"   ",group.get_child_count()," pieces   ",ok)
        group.free()
        if not ok:quit(3);return
    print("GARDENS WORKSHOP OK ",LABELS.size())
    quit()
func bake(n:int,path:String)->bool:
    var g:=Garden.new()
    g.open(g.WORM if n==5 else n,"")
    for k:int in [0,1,2,3,4,6,7,9]:
        g.plots[k][3]=1+k%2
        g.plots[k][4]=3 if k<4 else 2
    if n==5:
        g.watch=1
        g.watch_round=1
    var stage:=Stage.new()
    root.add_child(stage)
    stage.refresh(g,0.)
    var base:=Node3D.new()
    base.name=LABELS[n]
    root.add_child(base)
    var light:=stage.sun.duplicate() as DirectionalLight3D
    light.name="Light"
    base.add_child(light)
    light.owner=base
    var camera:=Preview.new()
    camera.name="Study camera"
    camera.environment=stage.eye.environment
    camera.environment.background_mode=Environment.BG_COLOR
    camera.environment.background_color=Color("173339")
    camera.fov=53.
    camera.bookmarks=PackedVector3Array([Vector3.ZERO])
    camera.offsets=PackedVector3Array([Vector3(.1,13,9)])
    for child:Node in stage.world.get_children():
        if child==stage.flame or child==stage.wand:continue
        var node:=child as Node3D
        var label:="Beds and borders"
        if node is MeshInstance3D:
            var mesh:=(node as MeshInstance3D).mesh
            for key:String in stage.cache:
                if stage.cache[key]==mesh:label=key.trim_prefix("flora_").capitalize()
        else:label="Lantern light"
        stage.world.remove_child(node)
        node.name=label
        base.add_child(node,true)
        node.owner=base
    if n==5:
        for key:String in ["ratking","shambler"]:
            var model:=stage.prop(key,Vector3(3.72 if key=="ratking" else -3.72,.09,0),1.94)
            stage.world.remove_child(model)
            model.name=key.capitalize()
            base.add_child(model,true)
            model.owner=base
    var points:Array[Vector3]=[Vector3(-6.32,1.18,.13),Vector3(6.36,.88,.28),Vector3(6.28,.87,3.09),Vector3(-1.31,1.17,-2.7),Vector3(-6.18,.9,-3.35)]
    if n==5:points=[Vector3(-3.72,1.,0),Vector3(0,1.,0),Vector3(3.72,1.,0),Vector3(-1.86,.9,-.42),Vector3(0,2.,-4.93)]
    for target:Vector3 in points:
        camera.bookmarks.append(target)
        camera.offsets.append(Vector3(.7,1.02,3.29))
    base.add_child(camera)
    camera.owner=base
    camera.bookmark(0)
    var packed:=PackedScene.new()
    var result:=packed.pack(base)==OK and ResourceSaver.save(packed,path,ResourceSaver.FLAG_COMPRESS)==OK
    base.free()
    stage.free()
    return result
