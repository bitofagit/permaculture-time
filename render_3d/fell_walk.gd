extends Node3D
## One compact walking area beyond the farm. Generated only when visited.
## The valley is intentionally outside the 81 x 81 water ledger. Its beck
## and vegetation are scenery and do not create water or farm grid cells.
const W:=preload("res://sim/walk.gd")
const Notes:=preload("res://sim/field_notes.gd")
const Season:=preload("res://sim/season.gd")
const Grove:=preload("res://render_3d/orchard.gd")
const Guest:=preload("res://render_3d/visitors.gd")
const Walker:=preload("res://render_3d/walker.gd")
const CIRCLE:=Vector2(-47,-49)
const BEDS:Array[Vector2]=[Vector2(-1.7,29),Vector2(7.2,20),Vector2(-9,15),Vector2(-31,-19),Vector2(21,-23),Vector2(-9,-40)]
const SITES:Array[Vector2]=[Vector2(.31,28),Vector2(-4.,20.),Vector2(9.5,11),Vector2(6,-5),Vector2(-14,18),Vector2(-24,-22),Vector2(26,-36),Vector2(-5,-23),Vector2(18,6),Vector2(43,42),Vector2(-36,7),Vector2(-29,-53),Vector2(8,-47),Vector2(35,-11)]
var actors:Array[Guest]=[]
var shrubs:Array[Node3D]=[]
var eye:=Camera3D.new()
var walker:=Walker.new()
var pos:=Vector2(0,34)
var yaw:=0.
var pitch:=-.215
var binoculars:=false
var zoom:=18.
var journal:=false
var seated:=false
var quiet:=0.
var prompt:=""
var notice:=""
var duration:=0.
var focus:=-1
var patch:=-1
var on_hill:=false
var world:W
var elapsed:=0.

static func channel(z:float)->float:return 14.+sin(z*.054)*6.+sin(z*.15)*2.
static func terrain(p:Vector2)->float:
    var ridge:=smoothstep(70.,143.,p.length())
    var hill:=23.*exp(-p.distance_squared_to(CIRCLE)/880.)
    var field:=2.7+.085*(34.-p.y)+1.6*sin(.082*p.x+.5)*cos(.092*p.y)+.42*sin(p.y*.21)
    var valley:=field+hill+ridge*(23.+9.*cos(p.x*.085)+12.*sin(p.y*.074))
    var bed:=.6+.028*(34.-p.y)
    return lerpf(bed-.19,valley,smoothstep(1.62,17.,absf(p.x-channel(p.y))))

static func point(p:Vector2,lift:float=0.)->Vector3:return Vector3(p.x,terrain(p)+lift,p.y)
static func path(z:float)->float:return -smoothstep(-28.,36.,-z)*31.+2.7*sin(z*.104)

func land()->void:
    var st:=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var rng:=RandomNumberGenerator.new()
    rng.seed=1819
    # One indexed surface. Extra detail close to the walker comes from
    # the meadow instances, never from refining this mesh on each frame.
    for z:int in range(-152,153):
        for x:int in range(-152,153):
            var p:=Vector2(x,z)
            var y:=terrain(p)
            var blend:=.5+.24*sin(x*.19+z*.36)+.26*sin(z*.087+x*.14)
            var tone:=Color("568046").lerp(Color("a3ae50"),blend)
            if y>13.:tone=tone.lerp(Color("986779"),smoothstep(13.,24.,y)*(.31+blend*.65))
            var lane:=1.-smoothstep(.51,1.26,absf(p.x-path(z))+.25*sin(z*.82))
            if z> -38:tone=tone.lerp(Color("b69366"),lane)
            if absf(x-channel(z))<2.:tone=Color("7d7558")
            st.set_color(tone.srgb_to_linear()*rng.randf_range(.93,1.08))
            st.add_vertex(Vector3(x,y,z))
            if x> -152 and z> -152:
                var j:=(z+152)*305+x+152
                for idx:int in [j-306,j-305,j,j-306,j,j-1]:st.add_index(idx)
    st.generate_normals()
    var mat:=StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo=true
    mat.roughness=.96
    var mesh:=MeshInstance3D.new()
    mesh.mesh=st.commit()
    mesh.material_override=mat
    add_child(mesh)
    var water:=SurfaceTool.new()
    water.begin(Mesh.PRIMITIVE_TRIANGLES)
    for z:int in range(-151,152):
        for side:int in [-1,1]:
            water.add_vertex(Vector3(channel(z)+side*1.97,.6+.028*(34.-z),z))
        if z> -151:
            var end:=(z+151)*2+1
            for idx:int in [end-3,end-2,end,end-3,end,end-1]:water.add_index(idx)
    water.generate_normals()
    var beck:=MeshInstance3D.new()
    beck.mesh=water.commit()
    var ripples:=StandardMaterial3D.new()
    ripples.albedo_color=Color("479592")
    ripples.roughness=.19
    ripples.cull_mode=BaseMaterial3D.CULL_DISABLED
    beck.material_override=ripples
    add_child(beck)

func setup(s:W,foliage:ShaderMaterial,meadow:ShaderMaterial)->void:
    world=s
    position.x=4900.
    add_child(eye)
    eye.far=355.
    eye.make_current()
    land()
    var rnd:=RandomNumberGenerator.new()
    rnd.seed=5053
    var stones:=StandardMaterial3D.new()
    stones.albedo_color=Color("716f60")
    for j:int in 9:
        var rock:=MeshInstance3D.new()
        var stone:=CylinderMesh.new()
        stone.radial_segments=5
        stone.rings=1
        stone.height=rnd.randf_range(2.09,3.16)
        stone.top_radius=.48
        stone.bottom_radius=.78
        rock.mesh=stone
        rock.material_override=stones
        rock.rotation=Vector3(rnd.randf_range(-.14,.13),j*2.4,.12)
        rock.position=point(CIRCLE+Vector2.RIGHT.rotated(j*TAU/9.)*4.8,.82)
        add_child(rock)
    var shade:=foliage.duplicate() as ShaderMaterial
    shade.set_shader_parameter("opening",0.)
    for j:int in 171:
        var q:=Vector2(rnd.randf_range(-104.,104.),rnd.randf_range(-104.,104.))
        if q.distance_to(CIRCLE)<12. or absf(q.x-path(q.y))<5. or absf(q.x-channel(q.y))<3.:continue
        var tree:=Grove.obj("fell_ash" if j%6!=0 else "fir")
        tree.rotation.y=j*2.4
        tree.scale=Vector3.ONE*rnd.randf_range(.62,1.18)
        tree.position=point(q,-.12)
        (tree.get_child(0) as MeshInstance3D).material_override=shade
        add_child(tree)
    # One draw batch for meadow clumps, even at the horizon.
    var batch:=MultiMesh.new()
    batch.transform_format=MultiMesh.TRANSFORM_3D
    batch.use_colors=true
    var grass:=Grove.new()
    grass.meadow_mat=meadow
    batch.mesh=grass.grass_mesh(false)
    grass.free()
    batch.instance_count=20500
    var count:=0
    for i:int in batch.instance_count:
        var q:=Vector2(rnd.randf_range(-77.,77.),rnd.randf_range(-76.,63.))
        if absf(q.x-path(q.y))<1.1 or absf(q.x-channel(q.y))<2.3:continue
        batch.set_instance_transform(count,Transform3D(Basis(Vector3.UP,i*2.4).scaled(Vector3.ONE*1.22),point(q,-.042)))
        batch.set_instance_color(count,Color("86a83d").lerp(Color("a1b858"),rnd.randf()).srgb_to_linear())
        count+=1
    batch.visible_instance_count=count
    var blades:=MultiMeshInstance3D.new()
    blades.multimesh=batch
    blades.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(blades)
    for i:int in BEDS.size():
        var item:=Grove.obj("crops/"+Notes.GOODS[i%3])
        item.scale=Vector3.ONE*PackedFloat32Array([1.46,2.46,.64])[i%3]
        for n:Node in item.get_children():
            if n is MeshInstance3D:(n as MeshInstance3D).material_override=preload("res://render_3d/botanical.tres")
        item.position=point(BEDS[i])
        shrubs.append(item)
        add_child(item)
    for i:int in SITES.size():
        var animal:=Guest.new()
        add_child(animal)
        animal.setup(i%7,SITES[i],i*1.792)
        actors.append(animal)
    add_child(walker)
    walker.setup(false)
    walker.hide()
    eye.fov=69.
    update(0.,Vector2.ZERO)

func tell(text:String)->void:
    notice=text
    duration=3.6

func interact()->void:
    if journal:return
    if seated:
        seated=false
        walker.hide()
        return
    if focus>=0 and binoculars:
        var kind:=actors[focus].species
        var fresh:=world.diary.record(kind)
        tell(Notes.NAMES[kind]+(" added to your bestiary" if fresh else "   ·   "+actors[focus].behaviour))
    elif patch>=0:
        var k:=patch%3
        var window:=Notes.INTERVALS[k]
        var today:=Season.day_of_year(world.minute)
        if today<window.x or today>window.y:tell("Out of season   ·   "+Notes.CROP[k])
        elif world.diary.picked[patch]==world.day():tell("Already gathered here today")
        else:
            world.diary.picked[patch]=world.day()
            var index:int=world.garden.ids[Notes.GOODS[k]]
            world.garden.basket[index]+=2
            tell(Notes.CROP[k]+"   ·   +2 in the basket")
    elif on_hill:
        binoculars=false
        seated=true
        quiet=0.
        walker.position=point(pos)
        walker.rotation.y=yaw
        walker.rig.position.y=-.43
        for leg:Node3D in walker.legs:leg.rotation.x=1.38
        for arm:Node3D in walker.arms:arm.rotation.x=.86
        walker.show()
        tell("Sit quietly for a moment")

var edge_contact:=false
func update(dt:float,motion:Vector2,sprint:bool=false)->void:
    edge_contact=false
    if journal:return
    elapsed+=dt
    duration-=dt
    if seated:
        quiet+=dt
        if quiet>=4. and quiet-dt<4.:
            world.diary.rest(world.minute)
            tell("Peace of mind   ·   +1 time point for a day")
    else:
        var speed:=1.9 if binoculars else (7.4 if sprint else 5.1)
        var next:=pos+motion.rotated(-yaw)*dt*speed
        pos=next.clamp(Vector2(-83,-83),Vector2(83,83))
        edge_contact=pos!=next
    eye.position=point(pos,1.61)
    eye.rotation=Vector3(pitch,yaw,0.)
    eye.fov=zoom if binoculars else 69.
    if seated:
        eye.position+=Vector3(sin(yaw+.62)*3.3,1.12,cos(yaw+.62)*3.3)
        eye.look_at(global_position+point(pos,.86))
    on_hill=pos.distance_to(CIRCLE)<4.
    patch=-1
    for i:int in BEDS.size():
        if pos.distance_to(BEDS[i])<2.36:patch=i
    focus=-1
    var closest:=.0
    for i:int in actors.size():
        var guest:=actors[i]
        var height:=guest.advance(dt,pos,seated)
        guest.position=point(guest.place,height)
        var target:=guest.position+Vector3.UP*(.71 if guest.species==5 else .26)
        var ray:=target-eye.position
        if ray.length()>57.:continue
        var match_dot:=-eye.basis.z.dot(ray.normalized())
        if match_dot<maxf(closest,cos(deg_to_rad(zoom*.118 if binoculars else 4.4))):continue
        var clear:=true
        for j:int in range(1,12):
            var check:=eye.position.lerp(target,j/12.)
            if check.y<terrain(Vector2(check.x,check.z)):
                clear=false
                break
        if clear:
            closest=match_dot
            focus=i
    prompt="Follow the winding path   ·   Look for movement near the beck"
    if pos.abs().x>81. or pos.abs().y>81.:prompt="Edge of the walking area   ·   Turn back towards the valley"
    if patch>=0:prompt="E   Gather "+Notes.CROP[patch].to_lower()
    if on_hill:prompt="E   Sit among the stones"
    if focus>=0:
        var animal:=actors[focus]
        if binoculars:prompt="E   Record "+Notes.NAMES[animal.species]+"   ·   "+animal.behaviour
        elif patch<0 and not on_hill:prompt="G   Watch wildlife"
    if seated:prompt="E   Stand up   ·   "+("Peace of mind" if quiet>=4. else "Listening…")
