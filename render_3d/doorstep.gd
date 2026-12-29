extends Node3D
## The lane is a reversible little scene. Evaluate each actor from seconds
## relative to the exchange, including when the player jumps straight to it.
const Visit:=preload("res://sim/lane_visit.gd")
const V:=Visit.V
const W:=Visit.W
const Walker:=preload("res://render_3d/walker.gd")
const Hod:=preload("res://render_3d/hod.gd")
var visit:=Visit.new()
var people:Array[Node3D]=[]
var faces:Array[Node3D]=[]
var sleeves:Array[Node3D]=[]
var feet:Array[Node3D]=[]
var basket:=MeshInstance3D.new()
var cuttings:=MeshInstance3D.new()
var former:=-1
var hoop:=""
var path:=Curve2D.new()
var lanes:Array[Curve2D]=[]
var event:=-1
var start:=Vector2.INF
var source:W.Common
var available:=false
var restore_yaw:=0.
var held_pose:=false

# The original painted GLBs have sleeves and heads but their boots
# share the coat surface. Split only triangles reaching below the hem
# (38 cm). Reuse the original vertex paint, normals and material.
## Split the imported body into two movable boots and the rest of the coat. Each group
## of three indices describes a triangle. If a new model's hem moves with a foot,
## check the height used for this split.
func articulate(body:MeshInstance3D)->void:
    var mesh:=body.mesh
    var arrays:=mesh.surface_get_arrays(0)
    var points:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
    var ids:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
    var parts:Array[PackedInt32Array]=[PackedInt32Array(),PackedInt32Array(),PackedInt32Array()]
    for k:int in range(0,ids.size(),3):
        var p:=points[ids[k]]
        var q:=points[ids[k+1]]
        var r:=points[ids[k+2]]
        var n:=2
        if minf(p.y,minf(q.y,r.y))<.377:n=0 if p.x+q.x+r.x<0. else 1
        for offset:int in 3:parts[n].append(ids[k+offset])
    for j:int in 3:
        var fresh:=ArrayMesh.new()
        arrays[Mesh.ARRAY_INDEX]=parts[j]
        fresh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
        fresh.surface_set_material(0,mesh.surface_get_material(0))
        if j==2:
            body.mesh=fresh
            break
        var hip:=Node3D.new()
        body.get_parent().add_child(hip)
        hip.position=Vector3(-.123 if j==0 else .123,.71,0)
        var boot:=MeshInstance3D.new()
        hip.add_child(boot)
        boot.position=-hip.position
        boot.mesh=fresh
        feet.append(hip)

func setup(guests:Array[Node3D])->void:
    people=guests
    add_child(basket)
    add_child(cuttings)
    basket.hide()
    cuttings.hide()
    for i:int in 2:
        var guest:=people[i]
        faces.append(guest.find_child("Face",true,false) as Node3D)
        for j:int in 2:sleeves.append(guest.find_child("Sleeve"+str(j),true,false) as Node3D)
        articulate(guest.find_child("Coat",true,false) as MeshInstance3D)
        var route:=Curve2D.new()
        route.bake_interval=.08
        route.add_point(Visit.HOME[i],Vector2.ZERO,Vector2(.28,1.84))
        if i==1:route.add_point(Vector2(.35,28.44),Vector2(1.57,-.15),Vector2(-2.,.24))
        route.add_point(Visit.GUEST,Vector2(1.28,-.09))
        lanes.append(route)

func clean(nell:Walker)->void:
    if former>=0:
        var npc:=people[former]
        npc.position=V.point(Visit.HOME[former])
        npc.rotation=Vector3.ZERO
        for j:int in 2:
            sleeves[2*former+j].rotation=Vector3.ZERO
            feet[2*former+j].rotation=Vector3.ZERO
        faces[former].rotation=Vector3.ZERO
        former=-1
    if held_pose:
        nell.rotation.y=restore_yaw
        held_pose=false
    basket.hide()
    cuttings.hide()

## Plan Nell's walk once for this meeting. The grid supplies a path around obstacles.
## A longer straight stretch is safe only if every point along it is free.
func prepare(w:W,nell:Walker)->void:
    source=w.common
    start=w.helper
    event=visit.slot
    available=w.orders.is_empty() and w.live_actor==0
    if not available:return
    var route:=w.net.get_point_path(Vector2i(start.round()),Vector2i(-6,30))
    if route.is_empty():
        available=false
        return
    # Cut only corners whose complete chord is free. This keeps walks
    # through the narrow gate and round a new pen on the navigation grid.
    path.clear_points()
    path.bake_interval=.10
    path.add_point(start)
    var j:=0
    while j+1<route.size():
        var k:=mini(j+10,route.size()-1)
        while k>j+1 and not sight(w,route[j],route[k]):k-=1
        path.add_point(route[k])
        j=k
    path.add_point(Visit.SILL)
    restore_yaw=nell.rotation.y
    if path.get_baked_length()>55.:available=false

func sight(w:W,a:Vector2,b:Vector2)->bool:
    var n:=ceili(a.distance_to(b)*5.)
    for j:int in range(1,n):
        if w.net.is_point_solid(Vector2i(a.lerp(b,float(j)/n).round())):return false
    return true

func make_basket(kind:String)->Mesh:
    var prop:=Hod.new()
    prop.kind=kind
    return prop.bake()

static func yaw(d:Vector2)->float:return atan2(-d.x,-d.y)

## Place a visitor at a distance along the lane. t is seconds relative to the swap. At
## t = 0 the visitor is by the barn. Both the walk in and the walk home use the same
## curve.
func guest_pose(i:int,t:float,w:W)->void:
    var guest:=people[i]
    var route:=lanes[i]
    var length:=route.get_baked_length()
    var remaining:=maxf(0.,maxf(-10.7-t,t-13.8))
    var dist:=maxf(0.,length-remaining*(.88 if i==0 else 1.02))
    var p:=route.sample_baked(dist)
    # Sample a little ahead and behind. Subtracting these points gives a direction
    # along the bend. normalized() keeps the direction but gives it length one.
    var heading:=(route.sample_baked(minf(length,dist+.17))-route.sample_baked(maxf(0.,dist-.17))).normalized()
    if t>13.:heading=-heading
    var gait:=smoothstep(0.,.32,dist)*smoothstep(0.,.38,length-dist)
    # A small sidestep in the open part of the lane leaves room to
    # walk alongside the basket. Keep both end marks fixed for the swap.
    if gait>.05:
        var across:=heading.orthogonal()*(1. if t<13. else -1.)
        var shift:=-1. if (w.player-p).dot(across)>0. else 1.
        var aside:=p+across*shift*.59*gait*(1.-smoothstep(.28,1.25,w.player.distance_to(p)))
        if not V.blocked(aside,true,false):p=aside
    var face:=lerp_angle(yaw(heading),yaw(Visit.NELL-Visit.GUEST),smoothstep(length-.53,length,dist))
    guest.rotation.y=lerp_angle(-2.31 if i==0 else 2.31,face,smoothstep(0.,.5,dist))
    visit.at_gate[i]=p
    # Drive the legs from distance travelled. If the visitor stops, the feet stop too.
    # TAU is a full turn, one complete left and right step cycle.
    var stride:=dist*TAU/(1.01 if i==0 else 1.16)
    var step:=sin(stride)*gait
    guest.position=V.point(p,.006+.027*absf(step))
    faces[i].rotation=Vector3(.04*sin(t*2.3)-.07,.07*sin(t*1.92),.05*step)
    for j:int in 2:
        var side:=-1. if j else 1.
        feet[i*2+j].rotation.x=side*step*(.31 if i==0 else .39)
        sleeves[i*2+j].rotation=Vector3(.03-side*step*.32,0,0)

func host_pose(w:W,nell:Walker,t:float)->void:
    var length:=path.get_baked_length()
    var speed:=clampf(length/21.,1.15,2.28)
    var dist:=clampf(length-maxf(-14.4-t,t-17.)*speed,0.,length)
    var p:=path.sample_baked(dist)
    var to_guest:=smoothstep(-13.6,-10.9,t)*(1.-smoothstep(13.5,16.4,t))
    var dir:=path.sample_baked(minf(length,dist+.28))-path.sample_baked(maxf(0.,dist-.28))
    var yaw_along:=yaw(dir)
    if t>16.5:yaw_along+=PI*smoothstep(16.5,17.55,t)
    var facing:=lerp_angle(restore_yaw,yaw_along,smoothstep(0.,.6,dist))
    var near_shelf:=smoothstep(length-.48,length,dist)
    var turn:=smoothstep(-13.4,-11.4,t)*(1.-smoothstep(14.1,16.1,t))
    var walk:=dist+(Visit.NELL-Visit.SILL).length()*to_guest
    var stride:=walk*TAU/1.24
    var gait:=maxf(smoothstep(0.,.33,dist)*(1.-near_shelf),sin(to_guest*PI))
    p=p.lerp(Visit.NELL,to_guest)
    nell.position=V.point(p,w.water.offset(p))
    nell.rotation.y=lerp_angle(facing,yaw(Visit.GUEST-Visit.NELL),turn)
    nell.rig.position.y=.017+.037*absf(sin(stride))*gait+.006*sin(t*2.9)
    nell.head.rotation=Vector3(.044*sin(t*2.)+.07*turn,.11*sin(t*1.15),0.)
    for j:int in 2:
        var step:=sin(stride)*(1. if j==0 else -1.)*gait
        nell.legs[j].rotation.x=step*.46
        nell.arms[j].rotation=Vector3(-step*.39+.07,0.,0.)
    held_pose=true

## Pose one basket. inbound means the guest is giving it to Nell. Move the handle
## between the hands using the visit clock so the player can scrub backwards through
## the same gesture.
func pass_over(nell:Walker,obj:MeshInstance3D,inbound:bool,t:float)->void:
    # The outgoing and incoming carriers use opposite sides, so the
    # handles never intersect. Touch hands before letting go.
    var i:=visit.person
    var guest_arm:=sleeves[i*2+(0 if inbound else 1)]
    var host_arm:=nell.arms[1 if inbound else 0]
    var reach:=smoothstep(-1.65,-.29,t)*(1.-smoothstep(.29,1.65,t))
    var after:=smoothstep(-.22,.22,t)
    var held:=1.-after if inbound else after
    var carrier:=maxf(held,reach)
    var host:=maxf(1.-held,reach)
    var at_door:=smoothstep(-14.25,-13.55,visit.moment)*(1.-smoothstep(15.6,16.45,visit.moment))
    if carrier>0.:
        guest_arm.rotation.x=lerpf(guest_arm.rotation.x,.27+.8*reach,carrier)
        guest_arm.rotation.z=(-1. if inbound else 1.)*.27*(1.-reach)*carrier
    if host>0.:
        host_arm.rotation.x=lerpf(host_arm.rotation.x,.26+1.13*reach,host*at_door)
        host_arm.rotation.z=(1. if inbound else -1.)*.38*(1.-reach)*host*at_door
    # The hand offsets are measured from different sleeves. Convert both to positions
    # in the same world before blending between them.
    var a:=guest_arm.to_global(Vector3(-.074 if inbound else .074,-.497,-.126))
    var b:=host_arm.to_global(Vector3(.061 if inbound else -.061,-.407,-.12))
    # The basket is picked up/put down at the shelving, never in open air.
    if held<=.01 and at_door<=.001:
        obj.hide()
        return
    obj.show()
    obj.global_position=b.lerp(a,held)
    obj.rotation.y=lerp_angle(nell.rotation.y+PI,people[i].rotation.y,held)
    obj.rotation.x=sin(t*4.2)*.078*(1.-reach)
    obj.rotation.z=.06*cos(t*3.)

## Match the current farm time to a visit, then pose the existing characters. The
## record of the exchange lives in sim/common_table.gd. This function is safe to
## revisit without moving more stock.
func sync(w:W,nell:Walker,fraction:float,hidden:bool)->void:
    visit.sample(w,fraction)
    var i:=visit.person
    if former!=i or i<0 or hidden:clean(nell)
    if i<0 or hidden:return
    if event!=visit.slot or source!=w.common or start!=w.helper:prepare(w,nell)
    former=i
    var t:=visit.moment
    var guest:=people[i]
    if not w.orders.is_empty() or w.live_actor:available=false
    if not available:
        # Let a queued job finish. An unattended basket can still go to
        # or from the shelf. Never conjure a second Nell at the door.
        t=clampf(t*2.,-40.,40.)
    guest_pose(i,t,w)
    var food:=W.Trade.Garden.cards[visit.crop].id
    if food!=hoop:
        hoop=food
        basket.mesh=make_basket(food)
    if not available:
        guest.rotation.x=0.
        cuttings.hide()
        var close:=smoothstep(-10.,-2.,t)*(1.-smoothstep(2.,13.,t))
        var q:=visit.at_gate[i].lerp(Vector2(-4.86,30.65),close)
        guest.position=V.point(q)
        guest.rotation.y=lerp_angle(guest.rotation.y,PI,close)
        visit.at_gate[i]=q
        basket.visible=(t<=0.)==(visit.portions>=0)
        if basket.visible:
            var arm:=sleeves[i*2]
            arm.rotation=Vector3(.35+.57*close,0.,-.24)
            basket.position=arm.to_global(Vector3(-.074,-.497,-.126))
            basket.rotation=guest.rotation
        return
    host_pose(w,nell,t)
    visit.together=t>=-10.5 and t<13.1
    visit.dialogue(w)
    if visit.together:
        var nod:=.085*sin(5.*t)
        if visit.speaker==2:
            nell.head.rotation.x+=nod
            faces[i].rotation.z=.10
        elif visit.speaker==i:
            faces[i].rotation.x+=nod
            nell.head.rotation.z=.09
        var bow:=smoothstep(-1.5,-.25,t)*(1.-smoothstep(.3,1.5,t))
        nell.rig.rotation.x=-.097*bow
        guest.rotation.x=-.067*bow
    else:guest.rotation.x=0.
    var show_farewell:=smoothstep(10.7,11.3,t)*(1.-smoothstep(12.8,13.55,t))
    if show_farewell>0.:
        var free:=sleeves[i*2+(0 if visit.portions<=0 else 1)]
        free.rotation.z=show_farewell*(2.14+.22*cos(8.*t))*(-1. if visit.portions<=0 else 1.)
    pass_over(nell,basket,visit.portions>=0,t)
    cuttings.visible=visit.portions==0
    if visit.portions==0:
        if not cuttings.mesh:cuttings.mesh=make_basket("rosemary")
        # Nell waits for the apple basket to clear before offering the
        # herbs. It reads clearly even from the side at the barn door.
        pass_over(nell,cuttings,false,t-6.9)
    visit.at=visit.at_gate[i] if visit.speaker==i else Visit.NELL
