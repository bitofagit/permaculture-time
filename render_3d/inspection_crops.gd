extends RefCounted
## Static planting in an inspector case is separate from the growing farm.
## Group plants with the same anatomy and stress by small patch. Distant
## flowers and foliage share a low-poly mesh. Near the eye, or through
## magnification, use the actual crop and its original leaf materials.
const Joinery:=preload("res://render_3d/joinery.gd")
const Crop:=preload("res://render_3d/crops.gd")
const G:=preload("res://sim/garden.gd")
const Form:=preload("res://render_3d/plant_form.gd")

class Patch:
    var id:String
    var damage:float
    var poses:Array[Transform3D]=[]
    var close:=Node3D.new()
    var far:=MultiMeshInstance3D.new()
    var centre:=Vector3.ZERO
    var radius:=0.
    var near:=false
    var switch_at:=8.

    func _init(name:String,d:float)->void:
        id=name
        damage=d

    func update(eye:Vector3,mag:float)->void:
        # Two thresholds avoid shuttling between meshes as the eye bobs
        # near a boundary. The entire patch upgrades with its nearest edge.
        var r:=radius+switch_at*mag+(1.25 if near else 0.)
        var next:=eye.distance_squared_to(centre)<r*r
        if next==near:return
        near=next
        close.visible=near
        far.visible=not near

var patches:Dictionary[String,Patch]={}
var coarse:Dictionary[String,ArrayMesh]={}
var last_eye:=Vector3.INF
var last_mag:=-1.

func plant(id:String,p:Vector3,h:float,yaw:float,damage:float)->void:
    var tile:=Vector2i(floori((p.x+2.25)/4.5),floori((p.z+.65)/4.5))
    var group:=id+str(tile)+str(damage)
    if not patches.has(group):patches[group]=Patch.new(id,damage)
    var pose:=Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*h),p)
    patches[group].poses.append(pose)

static func batch(mesh:Mesh,poses:Array[Transform3D],offset:Transform3D)->MultiMesh:
    var mm:=MultiMesh.new()
    mm.transform_format=MultiMesh.TRANSFORM_3D
    mm.mesh=mesh
    mm.instance_count=poses.size()
    for i:int in poses.size():mm.set_instance_transform(i,poses[i]*offset)
    return mm

func build(parent:Node3D,full:bool)->void:
    var prototypes:Dictionary[String,Node3D]={}
    for key:String in patches:
        var group:=patches[key]
        var id:=group.id
        if not prototypes.has(id):
            var node:=Crop.model(G.ids[id])
            if id=="broad_bean":Form.parts(node,3.)
            prototypes[id]=node
        var template:=prototypes[id]
        group.close.name="Detail_"+id
        group.far.name="Distant_"+id
        parent.add_child(group.close,true)
        parent.add_child(group.far,true)
        for child:Node in template.get_children():
            var part:=child as MeshInstance3D
            if not part or not part.visible or not part.mesh:continue
            var detail:=MultiMeshInstance3D.new()
            detail.multimesh=batch(part.mesh,group.poses,part.transform)
            detail.material_override=part.material_override
            group.close.add_child(detail)
            detail.set_instance_shader_parameter("exposure",.49)
            detail.set_instance_shader_parameter("damage",group.damage)
        group.close.visible=false
        var mesh_key:=id+str(group.damage)
        if not coarse.has(mesh_key):coarse[mesh_key]=outline(id,group.damage)
        group.far.multimesh=batch(coarse[mesh_key],group.poses,Transform3D.IDENTITY)
        group.far.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        for pose:Transform3D in group.poses:group.centre+=pose.origin
        group.centre/=group.poses.size()
        for pose:Transform3D in group.poses:
            group.radius=maxf(group.radius,pose.origin.distance_to(group.centre))
        group.switch_at=(10.5 if full else 7.) if id=="broad_bean" else (6.5 if full else 4.8)
        group.poses.clear()
    for id:String in prototypes:prototypes[id].free()

func focus(eye:Vector3,mag:float)->void:
    if patches.is_empty():return
    if last_eye.distance_squared_to(eye)<.16 and absf(last_mag-mag)<.04:return
    last_eye=eye
    last_mag=mag
    for key:String in patches:patches[key].update(eye,mag)

static func leaflet(j:Joinery,p:Vector3,d:Vector3,w:float,tint:String)->void:
    var side:=d.cross(Vector3.UP).normalized()*w
    var mid:=p+d*.54+Vector3.UP*w*.28
    j.tri(p,mid+side,p+d,tint)
    j.tri(p,p+d,mid-side,tint)

static func outline(id:String,damage:float)->ArrayMesh:
    var j:=Joinery.new()
    match id:
        "broad_bean":
            var tint:="37744D" if damage<.2 else ("77853F" if damage<.6 else "9B9138")
            for i:int in 3:
                var t:=i*2.094
                var direction:=Vector3(cos(t),0,sin(t))
                var stem:=direction*.092+Vector3.UP*(1.03-i*.084)
                j.rod(Vector3.ZERO,stem,.015,tint,4)
                for n:int in 9:
                    var face:=direction.rotated(Vector3.UP,n*2.4)
                    var q:=stem*(.22+n*.092)
                    leaflet(j,q,face*.17+Vector3.UP*.057,.057,tint)
                    if n in [4,5,7]:
                        j.cone(q+face*.025,q+face*.079+Vector3.UP*.04,.026,.033,"F2EACF",4)
        "rosemary","blackcurrant","comfrey_b14":
            var herb:=id=="rosemary"
            var fruit:=id=="blackcurrant"
            var h:=.69 if herb else (1.02 if fruit else .61)
            var w:=.26 if herb else (.49 if fruit else .38)
            for i:int in 11:
                var dir:=Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
                var top:=dir*w*(.24+.23*(i%4))+Vector3.UP*h*(.87+.124*sin(i))
                var tone:="477147" if herb else ("49742A" if fruit else "54813A")
                j.rod(Vector3.ZERO,top,.012 if herb else .02,tone,4)
                for n:int in 6:
                    var side:=dir.rotated(Vector3.UP,n*2.26)
                    var q:=top*(.24+n*.119)
                    leaflet(j,q,side*(.076 if herb else .195)+Vector3.UP*.07,.019 if herb else .077,tone)
                if not fruit and i%2==0:j.cone(top,top+Vector3.UP*.073,.042,.03,"8A82BD",5)
        "reed","carrot":
            var reed:=id=="reed"
            for i:int in 37:
                var dir:=Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
                var length:=(.93 if reed else .32)*(.94+.31*sin(i))
                leaflet(j,Vector3.ZERO,dir*.19+Vector3.UP*length,.018 if reed else .029,"56833B" if i%2 else "719E46")
        _:
            var head:=id in ["white_clover","dandelion"]
            var h:=.13 if head else .29
            var tone:="699839" if id!="winter_cabbage" else "76A978"
            for i:int in 34:
                var dir:=Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
                var base:=dir*.087
                leaflet(j,base,dir*.184+Vector3.UP*h*(.81+.49*sin(i)),.037 if head else .081,tone)
                if head and i%6==0:
                    var p:=base*2.+Vector3.UP*(.22+.07*cos(i))
                    j.rod(base,p,.006,"56843A",4)
                    j.cone(p,p+Vector3.UP*.046,.029,.039,"FFCA36" if id=="dandelion" else "FFFDE1",5)
    return j.bake()
