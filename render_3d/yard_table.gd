extends Node3D
## A second camera in this same farm. Local -Z points through the gate,
## or up the length of the parked barrow. No loading screen or new world.
const V:=preload("res://sim/valley.gd")
const P:=preload("res://sim/pasture.gd")
const W:=preload("res://sim/walk.gd")
var farm:W
var built:=false
var hidden:Array[Node3D]=[]

func conceal(n:Node3D)->void:
    if n.visible:
        n.hide()
        hidden.append(n)

func restore_view()->void:
    for n:Node3D in hidden:
        if is_instance_valid(n):n.show()
    hidden.clear()
    hide()

const Head:=preload("res://render_3d/works/greens.gd")
const Sheepdog:=preload("res://render_3d/works/collie.gd")
const Animal:=preload("res://render_3d/stock_animal.gd")
const Round:=preload("res://sim/roundup.gd")
const Person:=preload("res://render_3d/walker.gd")
const J:=preload("res://render_3d/joinery.gd")
const TUB:=Vector3(.535,0.,.138)
var eye:=Camera3D.new()
var heads:Array[MeshInstance3D]=[]
var dog:=Node3D.new()
var dog_legs:Array[MeshInstance3D]=[]
var coat:MeshInstance3D
var tail:MeshInstance3D
var flock:Array[Animal]=[]
var farmer:=Person.new()
var helper:=Person.new()
var escaped:=Animal.new()
var last_body:=Vector2.ZERO
var last_dog:=Vector2.ZERO
var last_hand:=Vector2.ZERO
var game:Round
const Drive:=preload("res://sim/shepherd.gd")
const Uplands:=preload("res://render_3d/uplands.gd")
var drive:Drive
var hillside:Uplands
var previous_centre:=Vector2.ZERO
var bell:MeshInstance3D
var bounce:=0.
var arrival:=-1

func prop(m:Mesh,p:Vector3,parent:Node3D=null)->MeshInstance3D:
    var n:=MeshInstance3D.new()
    n.mesh=m
    n.position=p
    if parent:parent.add_child(n)
    else:add_child(n)
    return n

func _init(w:W,roundup:Round=null)->void:
    farm=w
    game=roundup
    eye.projection=Camera3D.PROJECTION_ORTHOGONAL
    eye.size=11.5 if game else 1.88
    eye.rotation.x=-1.18 if game else -1.32
    eye.position=Vector3.UP*(.32 if game else .65)+eye.basis.z*(10. if game else 2.16)
    add_child(eye)
    if game is Drive:
        drive=game
        # A neighbouring field, spatially separated so the paused farm
        # casts no shadows or stray weather through this camera.
        position=Vector3(-190,160,125)
        eye.environment=Environment.new()
        eye.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
        eye.environment.ambient_light_color=Color("f4f3ff")
        eye.environment.ambient_light_energy=.69
        eye.far=67.
        eye.size=19.8
        eye.rotation.x=-1.025
        eye.position=eye.basis.z*30.
        hillside=Uplands.new()
        add_child(hillside)
        hillside.build(drive)
        meadow()
        dog.scale*=1.41
        escaped.scale*=1.19
        for ewe:Animal in flock:ewe.scale*=1.34
        farmer.rotation.y=1.4
        helper.rotation.y=-1.4
        return
    if game:
        var n:=farm.holding.fields.index(game.kind)
        built=n>=0 and farm.holding.fields.pens[n][P.READY]<=farm.minute
        var centre:=Vector2(10.,10.)
        if built:
            var row:=farm.holding.fields.pens[n]
            rotation.y=P.axis(row[P.TURN])
            centre=P.site(row)+Vector2(0,P.span(game.kind)-Round.GATE).rotated(-rotation.y)
        else:
            # A temporary hurdle on open grass for a practice visit.
            for q:Vector2 in [Vector2(-19,5),Vector2(17,-5),Vector2(-9,-10),Vector2(22,-11)]:
                if not farm.holding.fields.overlaps(q,5.):
                    centre=q
                    break
        position=V.point(centre)
        meadow()
    else:packing()

func terrain(p:Vector2)->Vector3:
    if drive:return Uplands.ground(p.x,p.y)
    var q:=Vector2(position.x,position.z)+p.rotated(-rotation.y)
    return Vector3(p.x,V.height(q.x,q.y)+farm.water.offset(q)-position.y,p.y)

func screen(p:Vector2)->Vector2:
    return eye.unproject_position(to_global(terrain(p)))

func packing()->void:
    for unused:Node in [dog,farmer,helper,escaped]:unused.free()
    var crate:=J.new()
    for x:float in [-.95,-.09]:
        for z:float in [-.28,.28]:
            crate.box(Vector3(x,.168,z),Vector3(.069,.51,.069),"6d4026")
    for j:int in 8:
        crate.box(Vector3(-.96+j*.125,.42,0),Vector3(.122,.045,.78),"c18b50" if j%2 else "ae6f39")
    for side:int in [-1,1]:
        crate.box(Vector3(-.52,.524,.373*side),Vector3(1.05,.239,.041),"e0aa68")
        crate.box(Vector3(-.52+.502*side,.524,0),Vector3(.043,.235,.73),"be8749")
        for end:int in [-1,1]:
            var q:=Vector3(-.52+end*.481,.639,.35*side)
            crate.box(q,Vector3(.086,.031,.094),"70462e")
            crate.rod(q,q+Vector3.UP*.021,.018,"e5b264")
    prop(crate.bake(),Vector3.ZERO)
    var mesh:=Head.new().bake()
    for i:int in 13:heads.append(prop(mesh,Vector3.ZERO))

func seat(i:int)->Vector3:return to_global(local_seat(i))

func local_seat(i:int)->Vector3:
    if i>=6:return TUB+Head.seat(i-6)
    return Vector3(-.823+.304*(i%3),.593,-.148+.298*(i>>1))

func stock(count:int,cart:int,pos:Vector2,grab:int,dt:float)->void:
    bounce=maxf(0.,bounce-dt*2.88)
    for i:int in 12:
        var h:=heads[i]
        h.visible=(i<count if i<6 else i-6<cart) and grab!=i
        h.position=local_seat(i)
        h.rotation=Vector3(.25*sin(i),2.4*i,.12*cos(i))
        if i==arrival:h.position.y+=absf(sin(bounce*TAU))*bounce*.165
    var held:=heads[12]
    held.visible=grab>=0
    if held.visible:
        var ray:=to_local(eye.project_ray_origin(pos))
        var dir:=global_basis.inverse()*eye.project_ray_normal(pos)
        held.position=ray+dir*((1.18-ray.y)/dir.y)
        held.rotation=Vector3(.25,grab*2.4+pos.x*.005,-.31)
        held.scale=Vector3.ONE*1.18

func meadow()->void:
    if not built and not drive:
        var land:=J.new()
        for side:int in [-1,1]:
            for i:int in 5:
                var q:=terrain(Vector2(side*(Round.OPEN+i*1.18),Round.GATE))
                var b:=terrain(Vector2(side*(Round.OPEN+(i+1)*1.18),Round.GATE))
                land.box(q+Vector3.UP*.48,Vector3(.13,1.1,.13),"664128")
                for y:float in [.34,.81]:land.beam(q+Vector3.UP*y,b+Vector3.UP*y,.094,"bc8053")
        prop(land.bake(),Vector3.ZERO)
    add_child(farmer)
    farmer.setup(false)
    add_child(helper)
    helper.setup(true)
    helper.visible=game.worker
    add_child(escaped)
    escaped.make(game.kind,0)
    escaped.scale*=1.17
    add_child(dog)
    dog.visible=game.dog
    for i:int in game.followers.size():
        var ewe:=Animal.new()
        add_child(ewe)
        ewe.make(P.SHEEP,i+1)
        ewe.position=terrain(game.followers[i])
        flock.append(ewe)
    coat=prop(Sheepdog.new().bake(),Vector3.ZERO,dog)
    bell=prop(Sheepdog.bell(),Vector3.ZERO,coat)
    bell.visible=farm.holding.leys.rounds>0
    var plume:=J.new()
    plume.cone(Vector3.ZERO,Vector3(0,-.15,-.34),.064,.077,"222123")
    plume.cone(Vector3(0,-.15,-.34),Vector3(0,-.18,-.58),.077,.029,"faf1dc")
    tail=prop(plume.bake(),Vector3.ZERO,dog)
    var paw:=J.new()
    paw.cone(Vector3.ZERO,Vector3.DOWN,.066,.037,"efebde")
    var upper:=J.new()
    upper.cone(Vector3.ZERO,Vector3.DOWN,.077,.056,"343039")
    for i:int in 4:
        dog_legs.append(prop(upper.bake(),Vector3.ZERO,dog))
        dog_legs.append(prop(paw.bake(),Vector3.ZERO,dog))
    last_body=game.player
    last_dog=game.collie
    last_hand=game.hand
    pose(0.)

func on_grass(p:Vector2)->Vector2:
    # Invert the orthographic camera against the same shallow relief.
    var origin:=to_local(eye.project_ray_origin(p))
    var dir:=eye.project_ray_normal(p)
    var v:=origin
    for i:int in 4:v=origin+dir*((Uplands.level(v.x,v.z)-origin.y)/dir.y)
    return Vector2(v.x,v.z).clamp(Vector2(-Drive.WIDTH,Drive.FENCE),Vector2(Drive.WIDTH,Drive.MAX_Z))

func pose(dt:float)->void:
    var r:=game
    bell.visible=farm.holding.leys.rounds>0
    if drive:
        hillside.animate(drive,dt)
        var aim_at:=Vector2.ZERO
        var field_size:=19.8
        if drive.home_gate():
            aim_at=drive.entry()+Vector2(0,-1.11)
            field_size=10.2
        elif drive.stage==Drive.Stage.DRIVE:
            aim_at=Vector2(0.,-.25)
            field_size=18.1
        var smooth:=1.-exp(-dt*2.36)
        previous_centre=previous_centre.lerp(aim_at,smooth)
        eye.size=lerpf(eye.size,field_size,smooth)
        eye.rotation.x=lerpf(eye.rotation.x,-1.025 if not drive.home_gate() else -.79,smooth)
        eye.position=terrain(previous_centre)+eye.basis.z*30.
    farmer.move_to(r.player,(r.player-last_body)/maxf(.001,dt),dt)
    farmer.position=terrain(r.player)
    helper.move_to(r.hand,(r.hand-last_hand)/maxf(.001,dt),dt)
    helper.position=terrain(r.hand)
    var step:=r.collie-last_dog
    dog.position=terrain(r.collie)
    var c:=smoothstep(0.,1.,r.crouch)
    var look:=step if step.length()>.001 and c<.15 else r.animal-r.collie
    if drive and step.length()<.001 and not drive.home_gate():look=drive.centroid-r.collie
    dog.rotation.y=lerp_angle(dog.rotation.y,atan2(look.x,look.y),minf(1.,dt*9.))
    coat.position.y=-.22*c+.012*sin(r.time*5.)
    coat.rotation.x=.237*c
    tail.position=coat.transform*Vector3(0,.53,-.39)
    tail.rotation.y=.36*sin(r.time*8.)*(1.-c*.85)
    tail.rotation.x=-.31*c
    for i:int in 4:
        var front:=i<2
        var side:=.13 if i%2 else -.13
        var stride_phase:=r.time*15.+(PI if i in [0,3] else 0.)
        var walk:=1.-c if step.length()>.001 else 0.
        var shoulder:=coat.transform*Vector3(side,.45,.266 if front else -.276)
        var paw:=Vector3(side,.018+walk*.105*maxf(0.,sin(stride_phase)),(.29+c*.24 if front else -.26-c*.18)+walk*.14*cos(stride_phase))
        var bend:=shoulder.lerp(paw,.5)+Vector3(0.,.025,(-1. if front else 1.)*(.064+.127*c))
        dog_bone(i*2,shoulder,bend)
        dog_bone(i*2+1,bend,paw)
    for i:int in flock.size():
        var target:=terrain(r.followers[i])
        var ewe:=flock[i]
        var diff:=target-ewe.position
        if diff.length()>.001:ewe.heading=lerp_angle(ewe.heading,atan2(diff.x,diff.z),minf(1.,dt*8.))
        ewe.animate(target,dt,drive!=null and drive.passed[i+1]!=0 and diff.length()<.009,false,false)
        ewe.position=target
        if diff.length()>.001:
            for j:int in ewe.legs.size():ewe.legs[j].rotation.x=sin(ewe.phase*9.)*(.56 if j in [0,3] else -.56)
    var p:=terrain(r.animal)
    # The tactical step is authoritative. Animate from its displacement
    # even when the animal moves less than the free-roaming dead zone.
    var stride:=p-escaped.position
    if stride.length_squared()>.000001:
        escaped.heading=lerp_angle(escaped.heading,atan2(stride.x,stride.z),minf(1.,dt*9.))
    escaped.animate(p,dt,drive!=null and drive.passed[0]!=0 and stride.length()<.009,false,false)
    if stride.length_squared()>.000001:
        for i:int in escaped.legs.size():
            escaped.legs[i].rotation.x=sin(r.time*9.)*(.57 if i in [0,3] else -.57)
    escaped.position=p
    if r.phase==Round.STEADY:
        # The animal shifts weight inside the gate as the cue changes.
        escaped.rotation.z=-r.sweet()*.185*sin(r.cycle*PI)
        escaped.position.x+=r.sweet()*.34
        farmer.rig.rotation.z=-r.balance*.37
    else:
        escaped.rotation.z=0.
        farmer.rig.rotation.z=0.
    last_hand=r.hand
    last_body=r.player
    last_dog=r.collie

func dog_bone(i:int,a:Vector3,b:Vector3)->void:
    var bone:=dog_legs[i]
    bone.position=a
    bone.basis=Basis(Quaternion(Vector3.DOWN,a.direction_to(b)))*Basis.from_scale(Vector3(1.,a.distance_to(b),1.))
