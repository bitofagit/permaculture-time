extends SceneTree
## Bake an inspection copy of the furnished house. The live scene is still
## assembled by EstateWalk.setup() so the post can respond to actual bills.
const House:=preload("res://render_3d/longhouse.gd")

func _initialize()->void:
    var scene:=Node3D.new()
    scene.name="Mossbeck farmhouse"
    var src:=House.new()
    src.build_house()
    src.mail(54)
    var count:=0
    for node:Node in src.get_children():
        if node in src.bobbers:continue
        src.remove_child(node)
        scene.add_child(node,true)
        node.owner=scene
        count+=1
        if node is Label3D:node.name=(node as Label3D).text+" sign"
        elif node==src.roof_node:node.name="Slate roof"
        elif node==src.bills:node.name="Overdue bills"
        elif count<=12 and count%2==0:node.name=House.Rooms[floori(count/2.)-1]+" details"
        elif count==13:node.name="Beams floors and partitions"
        elif count>=14:node.name=House.At[count-14]
    var lamp:=DirectionalLight3D.new()
    lamp.rotation_degrees=Vector3(-55.,27.,0.)
    lamp.name="Workshop light"
    scene.add_child(lamp)
    lamp.owner=scene
    var camera:=Camera3D.new()
    camera.name="Passage camera"
    camera.position=Vector3(0,1.64,.83)
    camera.rotation.x=-.14
    scene.add_child(camera)
    camera.owner=scene
    var packed:=PackedScene.new()
    var ok:=packed.pack(scene)==OK
    var result:="res://Farmhouse.tscn"
    if FileAccess.file_exists(result):
        push_error("Farmhouse.tscn already exists. Keep it or move it before baking a fresh copy.")
        ok=false
    if ok:ok=ResourceSaver.save(packed,result)==OK
    if ok:
        var test:=(load(result) as PackedScene).instantiate()
        for item:String in House.At:ok=ok and test.has_node(item)
        test.free()
    src.free()
    scene.free()
    print("FARMHOUSE WORKSHOP ",ok,"   /   ",count," fixtures and surfaces")
    quit(0 if ok else 1)
