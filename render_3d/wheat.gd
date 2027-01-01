extends Node3D
## Each four-metre patch is an instance, never a node per ear. Cultivation
## swaps the instance transform. One mask supplies the distant field colour.
const I:=preload("res://sim/ings.gd")
const J:=preload("res://render_3d/joinery.gd")
var previous:I
var stamp:=-1
var last_day:=-1
var rows:Array[MultiMesh]=[]
var surface:ShaderMaterial
var photo:=Image.create(I.COLS,I.ROWS,false,Image.FORMAT_RGBA8)
var marks:=ImageTexture.new()

func build()->void:
    var grain:=J.new()
    var stubble:=J.new()
    var green:=J.new()
    var seed:=RandomNumberGenerator.new()
    seed.seed=251
    for k:int in 88:
        var base:=Vector3(seed.randf_range(-1.97,1.97),0.,seed.randf_range(-1.97,1.97))
        var h:=seed.randf_range(.61,1.08)
        var stem:=base+Vector3(.065,h*.76,0.)
        var tip:=stem+Vector3(.072,.22,.02)
        var colour:="E7B852" if k%2 else "D49334"
        for axis:Vector3 in [Vector3.RIGHT,Vector3.BACK]:
            grain.tri(base-axis*.047,base+axis*.047,stem,"B68B32")
            grain.tri(stem-axis*.057,stem+axis*.057,tip,colour)
            grain.tri(base+axis*.18+Vector3.UP*h*.58,base+Vector3.UP*.25,stem,"CDAB42")
            if k%2:stubble.tri(base-axis*.043,base+axis*.043,base+Vector3.UP*.21,"B79245")
            green.tri(base-axis*.11,base+axis*.11,base+axis*.12+Vector3.UP*h*.59,"679447" if k%3 else "97B553")
    # One small ridged mesh tiles across the whole pass. Keep furrows
    # parallel even though neighbouring wheat meshes rotate for variety.
    var soil:=J.new()
    for i:int in 12:
        var start:=Vector3(-2.+i/3.,.023,-2.)
        var crest:=start+Vector3(.15,.05+.013*sin(i*2.5),0)
        var end:=start+Vector3(1./3.,0,0)
        var span:=Vector3.BACK*4.
        soil.tri(start,crest,crest+span,"785033")
        soil.tri(start,crest+span,start+span,"805437")
        soil.tri(crest,end,end+span,"492f21")
        soil.tri(crest,end+span,crest+span,"583622")
    for model:J in [grain,stubble,green,soil]:
        var data:=MultiMesh.new()
        data.transform_format=MultiMesh.TRANSFORM_3D
        data.mesh=model.bake()
        data.instance_count=I.COUNT
        data.custom_aabb=AABB(Vector3(-140,-3,-472),Vector3(100,4,124))
        rows.append(data)
        var node:=MultiMeshInstance3D.new()
        node.multimesh=data
        node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        node.visibility_range_end=165.
        add_child(node)
    marks=ImageTexture.create_from_image(photo)
    if surface:surface.set_shader_parameter("wheat",marks)

func restate(book:I,day:int)->void:
    if book==previous and last_day==day and stamp==book.changes:return
    stamp=book.changes
    previous=book
    last_day=day
    var counts:PackedInt32Array=[0,0,0,0]
    for k:int in I.COUNT:
        var id:=3 if book.tilled[k] else book.swaths[k]
        var site:=I.centre(k)
        var h:=.82+.17*sin(site.x*.23+site.y*.18)+.002*book.humus
        if id==2:h=.07+.93*smoothstep(0.,42.,float(day-book.covered_on[k]))
        photo.set_pixel(k%I.COLS,floori(float(k)/I.COLS),Color(float(id==0),h if id==2 else 0.,float(id==3)))
        var scale_y:=1. if id in [1,3] else h
        var pose:=Transform3D(Basis(Vector3.UP,0. if id==3 else 1.57*(k%4)).scaled(Vector3(1,scale_y,1)),Vector3(site.x,-1.927,site.y))
        rows[id].set_instance_transform(counts[id],pose)
        counts[id]+=1
    for i:int in rows.size():rows[i].visible_instance_count=counts[i]
    marks.update(photo)
