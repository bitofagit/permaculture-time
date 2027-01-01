extends Node3D
## The crop, loose heads and gifts change ownership in the simulation immediately.
## This temporary prop bridges the gap between the bed and the farmer's hands.
const V:=preload("res://sim/valley.gd")
const Walker:=preload("res://render_3d/walker.gd")
const Body:=preload("res://render_3d/first_person.gd")
const Cam:=preload("res://render_3d/field_camera.gd")
const Yard:=preload("res://render_3d/muck_yard.gd")
const Kit:=preload("res://render_3d/joinery.gd")
const Head:=preload("res://render_3d/works/greens.gd")
enum Action { IDLE, PULL, PICK_UP, PUT, GIVE }
const DURATION:=[0.,1.09,.76,.77,.84]
var action:=Action.IDLE
var t:=0.
var ground:=Vector3.ZERO
var head:=MeshInstance3D.new()
var roots:=MeshInstance3D.new()
var crumbs:Array[MeshInstance3D]=[]
var pose:Dictionary[Node3D,Transform3D]={}

func _ready()->void:
    add_child(head)
    head.hide()
    # Fibrous roots are visible just as the stem breaks clear of the bed.
    var root:=Kit.new()
    root.cone(Vector3.DOWN*.103,Vector3.DOWN*.186,.027,.009,"ab9160",7)
    for i:int in 7:
        var ray:=Vector3(sin(i*2.4),0.,cos(i*2.4))
        var elbow:=Vector3.DOWN*(.15+.007*i)+ray*(.028+.005*i)
        root.cone(Vector3.DOWN*.124,elbow,.006,.003,"c6a66d",4)
        root.cone(elbow,elbow+Vector3.DOWN*.043+ray*.012,.003,.0008,"ddbd7d",4)
    roots.mesh=root.bake()
    head.add_child(roots)
    for colour:String in ["513421","856040","705032"]:
        var clod:=Kit.new()
        clod.box(Vector3.ZERO,Vector3(.037,.028,.032),colour)
        for j:int in 5:
            var speck:=MeshInstance3D.new()
            speck.mesh=clod.bake()
            speck.hide()
            add_child(speck)
            crumbs.append(speck)

func pull(site:Vector2,fresh:bool=true,offset:float=0.)->void:
    ground=V.point(site,offset+.121)
    action=Action.PULL if fresh else Action.PICK_UP
    t=0.

func put(site:Vector2)->void:
    ground=V.point(site,.121)
    action=Action.PUT
    t=0.

func give()->void:
    action=Action.GIVE
    t=0.

func busy()->bool:
    return action!=Action.IDLE

# Undo our offsets before the walker updates its gait, equipment and fitness.
func restore_pose()->void:
    for part:Node3D in pose:
        if is_instance_valid(part):part.transform=pose[part]
    pose.clear()

func reset()->void:
    restore_pose()
    action=Action.IDLE
    t=0.
    head.hide()
    for speck:MeshInstance3D in crumbs:speck.hide()

func scatter()->void:
    for i:int in crumbs.size():
        var bit:=crumbs[i]
        var age:=(t-.465)*DURATION[Action.PULL]-.009*(i%5)
        var height:=age*(1.54+.19*(i%6)-5.7*age)
        bit.visible=action==Action.PULL and age>0. and height>0.
        if not bit.visible:continue
        var dir:=Vector3(sin(i*2.4),0.,cos(i*2.4))
        bit.position=ground+dir*(.063+age*(.49+.17*(i%4)))+Vector3.UP*(height-.088)
        bit.rotation=Vector3(i+age*12.,i*.58,age*18.)
        bit.scale=Vector3.ONE*(.54+.16*(i%5))*(1.-smoothstep(.24,.48,age))

# Tilt from the hips. Keep the soles on the ground as the back bends.
func stoop(farmer:Walker,dip:float,turn:float)->void:
    var rig:=farmer.rig
    var gap:=ground-farmer.position
    gap.y=0.
    pose[farmer]=farmer.transform
    pose[rig]=rig.transform
    pose[farmer.head]=farmer.head.transform
    if gap.length()>.025:
        farmer.rotation.y=lerp_angle(farmer.rotation.y,atan2(-gap.x,-gap.z),turn)
        var footing:=farmer.position.y-V.height(farmer.position.x,farmer.position.z)
        farmer.position+=gap.normalized()*clampf(gap.length()-.68,-.36,1.23)*dip
        farmer.position.y=V.height(farmer.position.x,farmer.position.z)+footing
    var hips:=Vector3.UP*.665
    var drop:=clampf(.193+(farmer.position.y-ground.y+.121)*.65,.072,.326)
    rig.rotation.x=lerpf(rig.rotation.x,-1.18-(drop-.193)*.82,dip)
    rig.position+=hips-rig.basis*hips-Vector3.UP*drop*dip
    farmer.head.rotation.x+=.41*dip
    for i:int in farmer.legs.size():
        var leg:=farmer.legs[i]
        pose[leg]=leg.transform
        leg.rotation.x=lerpf(leg.rotation.x,.17 if i else -.18,dip)-rig.rotation.x
        leg.scale.y=1.-(drop/.665-.015)*dip

# Use the same hand centre as the barrow handles. Ease from the current
# walking pose instead of snapping both sleeves straight out on contact.
func grasp(arm:Node3D,goal:Vector3,side:float,weight:float,eyes:bool)->void:
    pose[arm]=arm.transform
    var start:=arm.transform
    var offset:=arm.get_parent_node_3d().to_local(goal)-arm.position
    var reach:=offset.limit_length(.59 if eyes else .612)
    arm.position+=offset-reach if eyes else (offset-reach).limit_length(.08)
    var length:=clampf(sqrt(maxf(.02,reach.length_squared()-.018))/.407,.62,1.47)
    var cuff:=Vector3(side*.06,-.407*length,-.12)
    var size:=arm.scale
    if reach.length_squared()>.0001:
        var turn:=Quaternion(cuff.normalized(),reach.normalized())
        arm.basis=Basis(turn)*Basis.from_scale(Vector3(size.x,length,size.z))
    arm.transform=start.interpolate_with(arm.transform,weight)

func sync(farmer:Walker,body:Body,cam:Cam,carried:bool,places:PackedVector2Array,dt:float,enabled:bool=true,yard:Yard=null)->void:
    if busy():
        t+=dt/DURATION[action]
        if t>=1.:reset()
    if not enabled or (not carried and not busy()) or (not farmer.visible and not body.visible):
        hide()
        return
    show()
    if not head.mesh:head.mesh=yard.head_mesh if yard else Head.new().bake()
    var fresh:=action==Action.PULL
    var taking:=fresh or action==Action.PICK_UP
    var placing:=action==Action.PUT
    var offering:=action==Action.GIVE
    var eyes:=body.visible
    var hand:=1.
    var weight:=1.
    var pull_back:=0.
    var twist:=0.
    var pass_to:=0.
    var settled:=false
    if taking or placing:
        var release:=.465 if fresh else .36
        var rise:=smoothstep(release,.82,t)
        var bend:=smoothstep(.01,.32,t)*(1.-rise)
        if fresh:
            # Tug, a little resistance, and then the roots give way.
            twist=sin(TAU*smoothstep(.265,.535,t))
            bend-=.081*sin(PI*smoothstep(.30,.455,t))
            pull_back=sin(PI*smoothstep(release,.91,t))*(1.-smoothstep(.79,.91,t))
        if taking:
            hand=rise
            weight=smoothstep(.07,.32,t)
        else:
            hand=1.-smoothstep(.04,.57,t)
            bend=(1.-hand)*(1.-smoothstep(.61,.98,t))
            weight=1.-smoothstep(.61,.94,t)
            # The yard already has the new head. Use its terrain height
            # and reveal that exact instance as the farmer lets go.
            var last:=places.size()-1
            if yard and last>=0 and last<yard.drops.size():
                var drop:=yard.drops[last]
                ground=drop.global_position
                settled=t>=.58
                if not settled:drop.hide()
        if not eyes:
            stoop(farmer,bend,smoothstep(.0,.226,t)*(1.-smoothstep(.813,1.,t)))
    elif offering:
        pass_to=smoothstep(.035,.51,t)
        weight=1.-smoothstep(.615,.96,t)
    head.visible=not settled and (not offering or t<.63)
    var facing:=body.global_basis if eyes else farmer.global_basis
    var step:=sin(farmer.phase)*farmer.gait
    var bob:=.009*sin(farmer.breath)+.031*absf(step)
    # Tuck the head under the right arm so its leaves show from the chase camera.
    # Bring both hands round to the centre when passing it to a neighbour.
    var hip:=lerpf(.329,.042,pass_to)+.012*step
    var cradle:=farmer.global_position+facing*Vector3(hip,.963+bob+.17*pass_to,-.329-.293*pass_to)
    if eyes:
        # Stay below the sightline even when looking straight down.
        cradle=cam.to_global(Vector3(.136+.013*step,-.279+bob*.33+.074*pass_to,-.714-.177*pass_to))
    var bed:=ground+Vector3.UP*(.055 if fresh else .0)
    var centre:=bed.lerp(cradle,hand)+Vector3.UP*(.146*pull_back+.02*twist)
    head.global_position=centre
    head.global_basis=facing*Basis(Vector3.FORWARD,.24*twist+.039*step)*Basis(Vector3.RIGHT,.18*hand+.34*pull_back)
    head.scale=Vector3.ONE*lerpf(1.38 if fresh else 1.,1.105,hand)
    roots.visible=fresh and t<.89
    if roots.visible:roots.scale.y=1.-.98*smoothstep(.72,.89,t)
    for i:int in 2:
        var side:=1. if i else -1.
        var support:=hand*(1.-pass_to) if not eyes else 0.
        var target:=centre+facing*Vector3(side*.143,-.051,.027+side*.059*support)
        var arm:Node3D=body.arms[i] if eyes else farmer.arms[i]
        grasp(arm,target,side,weight,eyes)
    if fresh:scatter()
