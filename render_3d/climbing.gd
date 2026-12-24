extends Node3D
## A climbing pose uses articulated sleeves, gloves and boots in the walker's rig.
## Targets are tied to the branch spacing, so reversing the climb retraces each grip.
const Cam:=preload("res://render_3d/field_camera.gd")
const Walker:=preload("res://render_3d/walker.gd")
const Grove:=preload("res://render_3d/orchard.gd")
const V:=preload("res://sim/valley.gd")
const STEP:=.33
var body:=Node3D.new()
var stem:Node3D
var leader:Node3D
var fork:Node3D
var tree_parts:Array[MeshInstance3D]=[]
var foliage:=ShaderMaterial.new()
var apple_mat:=ShaderMaterial.new()
var limbs:Array[Node3D]=[]
var joints:Array[Node3D]=[]
var hands:Array[Node3D]=[]
var boots:Array[Node3D]=[]

func part(shade:String,shape:PrimitiveMesh) -> MeshInstance3D:
    var mat:=StandardMaterial3D.new()
    mat.albedo_color=Color(shade)
    mat.roughness=.86
    shape.material=mat
    var piece:=MeshInstance3D.new()
    piece.mesh=shape
    body.add_child(piece)
    return piece

func joint(shade:String,size:Vector3) -> Node3D:
    var ball:=SphereMesh.new()
    ball.radial_segments=9
    ball.rings=5
    var piece:=part(shade,ball)
    piece.scale=size
    return piece

func bone(shade:String,width:float) -> void:
    var mesh:=CylinderMesh.new()
    mesh.height=1.
    mesh.radial_segments=9
    mesh.rings=1
    mesh.bottom_radius=width
    mesh.top_radius=width*.87
    limbs.append(part(shade,mesh))

func setup(farmer:Walker,grove:Grove) -> void:
    farmer.rig.add_child(body)
    body.visible=false
    stem=Grove.obj("tree_perch")
    add_child(stem)
    leader=stem.find_child("Leader",true,false) as Node3D
    fork=stem.find_child("Fork",true,false) as Node3D
    stem.visible=false
    foliage.shader=preload("res://render_3d/canopy.gdshader")
    for p:Vector2 in grove.trees:
        if p==V.TREE:continue
        for mesh:Node in grove.trees[p].find_children("*","MeshInstance3D",true,false):
            (mesh as MeshInstance3D).material_override=foliage
    if grove.tree_source=="built-in":
        apple_mat.shader=foliage.shader
        apple_mat.set_shader_parameter("orchard",true)
        for piece:Node in grove.oak.find_children("*","MeshInstance3D",true,false):
            (piece as MeshInstance3D).material_override=apple_mat
    for i:int in 2:
        bone("f5ac21",.102)
        bone("30545a",.086)
        bone("263e44",.112)
        bone("304639",.099)
        joints.append(joint("de8d1a",Vector3(.18,.18,.18)))
        joints.append(joint("263e44",Vector3(.196,.2,.197)))
        hands.append(joint("854526",Vector3(.16,.203,.176)))
        boots.append(joint("354938",Vector3(.215,.2,.35)))

func link(piece:Node3D,a:Vector3,b:Vector3) -> void:
    var axis:=b-a
    piece.position=(a+b)*.5
    piece.basis=Basis(Quaternion(Vector3.UP,axis.normalized())).scaled_local(Vector3(1.,axis.length()+.032,1.))

func bend(index:int,a:Vector3,end:Vector3,pole:Vector3,length:float) -> void:
    var axis:=end-a
    var direction:=pole.slide(axis.normalized()).normalized()
    var elbow:=(a+end)*.5+direction*sqrt(maxf(.0,length*length-axis.length_squared()*.25))
    link(limbs[index*2],a,elbow)
    link(limbs[index*2+1],elbow,end)
    joints[index].position=elbow

func animate(farmer:Walker,cam:Cam) -> void:
    var height:=farmer.position.y-stem.position.y
    var cycle:=height/(2.*STEP)
    var brace:=smoothstep(.79,.975,cam.clamber)
    var sway:=sin(cycle*TAU)*.035*(1.-brace)
    farmer.rotation.y=cam.climb_angle
    farmer.rig.position=Vector3(sway,.008,-.018)
    farmer.head.rotation.x=lerpf(.22,-.10,brace)
    # The hand and foot targets below correspond to the fork in
    # tools/homestead.py. The body stays on the near side of the trunk.
    var facing:=wrapf(cam.yaw-cam.climb_angle,-PI,PI)
    farmer.head.rotation.y=1.9*sway+brace*clampf(facing,-.8,.8)
    for i:int in 2:
        var s:=2.*i-1.
        # One glove stays on its branch while the other reaches past it.
        var phase:=fposmod(cycle+.18/(2.*STEP)+.5*i,1.)
        var release:=smoothstep(.49,1.,phase)
        var grip:=1.51+2.*STEP*(release-phase)
        var wrist:=Vector3(.213*s-sway,grip,-.345+.14*sin(PI*release))
        # Offset of the leader in rig space is -.48 + .018 = -.462.
        # Staggered hands, elbows out, one high knee, weight on the low boot.
        wrist=wrist.lerp(Vector3(.14*s,1.482-.26*i,-.368),brace)
        var shoulder:=Vector3(s*.232,1.147,0.)
        bend(i*2,shoulder,wrist,Vector3(s,-1.,.56),.278)
        hands[i].position=wrist
        var stride:=fposmod(phase+.5,1.)
        var lift:=smoothstep(.55,1.,stride)
        var sole:=.55+2.*STEP*(lift-stride)+.104*sin(PI*lift)
        var ankle:=Vector3(.151*s-sway,sole,-.248+.096*sin(PI*lift))
        ankle=ankle.lerp(Vector3(.165*s,.182+.29*i,-.228),brace)
        bend(i*2+1,Vector3(.118*s,.683,0.),ankle,Vector3(s*.66,.1,-1.),.305)
        boots[i].position=ankle+Vector3.FORWARD*.054

func sync(farmer:Walker,cam:Cam,grove:Grove,ripe:bool,roots:bool) -> void:
    # Maintain a clear view from the fork into the valley and through
    # the goggles. The branch mesh below supplies the visible handholds.
    var opening:=smoothstep(0.,.125,cam.clamber)*(1.-cam.lift)
    var observer:=cam.position
    var eyes:=(cam.first and cam.clamber>.95) or cam.lens>.82
    if eyes:observer-=cam.global_basis.z*3.2
    if apple_mat.shader:
        apple_mat.set_shader_parameter("harvested",not ripe)
        apple_mat.set_shader_parameter("trace_roots",roots)
        apple_mat.set_shader_parameter("boots",farmer.position)
        apple_mat.set_shader_parameter("observer",observer)
        apple_mat.set_shader_parameter("opening",opening if cam.tree==V.TREE else 0.)
    var active:=cam.clamber>0.
    if active!=stem.visible:
        stem.visible=active
        if active:
            stem.position=V.point(cam.tree)
            stem.rotation.y=cam.climb_angle
            var target:=grove.trees[cam.tree]
            if target:
                for node:Node in target.find_children("*","MeshInstance3D",true,false):
                    var mesh:=node as MeshInstance3D
                    if mesh.material_override:continue
                    mesh.material_override=foliage
                    tree_parts.append(mesh)
        else:
            for mesh:MeshInstance3D in tree_parts:mesh.material_override=null
            tree_parts.clear()
    if active!=body.visible:
        body.visible=active
        farmer.rig.position.x=0.
        farmer.rig.position.z=0.
        for i:int in 2:
            farmer.arms[i].visible=not active
            farmer.legs[i].visible=not active
    if not active:
        foliage.set_shader_parameter("opening",0.)
        return
    foliage.set_shader_parameter("boots",farmer.position)
    foliage.set_shader_parameter("observer",observer)
    foliage.set_shader_parameter("opening",opening)
    # Only the lower 5 m section is scaled. Scaling the fork too would
    # pull it away from the gloves and boots on taller specimens.
    fork.position.y=grove.grip_height(cam.tree)
    leader.scale.y=fork.position.y/5.
    fork.visible=not eyes
    animate(farmer,cam)

const Wardrobe:=preload("res://sim/farmers.gd")
func dress(look:PackedInt32Array)->void:
    var sleeve:=Wardrobe.sleeve(look)
    var lower:=Wardrobe.legs(look)
    var short:=lower in [Wardrobe.Bottom.SHORTS,Wardrobe.Bottom.POCKET_SHORTS]
    var shoe:=Wardrobe.footwear(look)
    var tall:=shoe in [Wardrobe.Foot.WELLIES,Wardrobe.Foot.SNOW,Wardrobe.Foot.RIDING]
    var wrist:=Wardrobe.SKIN if Wardrobe.short_sleeve(look) or look[Wardrobe.CUT] in [Wardrobe.Garment.LINEN,Wardrobe.Garment.APRON,Wardrobe.Garment.SAFARI,Wardrobe.Garment.CHECK] else Wardrobe.CUFF
    var shin:=Wardrobe.BOOT if tall else Wardrobe.PANTS
    if not tall and short:shin=Wardrobe.SOCK_DYE if Wardrobe.socks_visible(look) and look[Wardrobe.SOCK]>1 else Wardrobe.SKIN
    var keys:Array[int]=[sleeve,wrist,Wardrobe.PANTS,shin,sleeve,Wardrobe.SKIN if short else Wardrobe.PANTS,Wardrobe.GLOVE,Wardrobe.BOOT]
    for i:int in body.get_child_count():
        var item:=body.get_child(i) as MeshInstance3D
        var mat:=item.get_active_material(0) as StandardMaterial3D
        mat.albedo_color=Color(Wardrobe.dye(look,keys[i%8]))
