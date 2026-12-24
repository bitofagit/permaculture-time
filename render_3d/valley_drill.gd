extends SubViewport
## The drill is a tabletop model with a separate World3D. No simulated
## flame ever writes an ignition event into a saved Mossbeck farm.
const Drill:=preload("res://sim/drill.gd")
const Grove:=preload("res://render_3d/orchard.gd")
const Person:=preload("res://render_3d/walker.gd")
var eye:=Camera3D.new()
var world:=Node3D.new()
var person:=Person.new()
var grove:Array[Node3D]=[]
var plumes:Array[Node3D]=[]
var flash:=Node3D.new()
var iron:=Node3D.new()
var pilot:=Node3D.new()
var glow:=OmniLight3D.new()
var lid:=Node3D.new()
var power:=Node3D.new()
var marks:Array[Node3D]=[]
var past:=-1

static func piece(parent:Node3D,mesh:PrimitiveMesh,p:Vector3,tone:String,light:float=0.) -> MeshInstance3D:
    var item:=MeshInstance3D.new()
    var mat:=StandardMaterial3D.new()
    mat.albedo_color=Color(tone)
    if light>0.:
        mat.emission_enabled=true
        mat.emission=Color(tone)
        mat.emission_energy_multiplier=light
    mesh.material=mat
    item.mesh=mesh
    item.position=p
    parent.add_child(item)
    return item

func block(parent:Node3D,p:Vector3,span:Vector3,tone:String) -> MeshInstance3D:
    var cube:=BoxMesh.new()
    cube.size=span
    return piece(parent,cube,p,tone)

func drum(parent:Node3D,p:Vector3,bottom:float,top:float,h:float,tone:String,light:float=0.) -> MeshInstance3D:
    var mesh:=CylinderMesh.new()
    mesh.radial_segments=10
    mesh.rings=1
    mesh.height=h
    mesh.bottom_radius=bottom
    mesh.top_radius=top
    return piece(parent,mesh,p,tone,light)

func plume(base:Node3D) -> void:
    # The outer envelope and the shorter bright core lean on different beats.
    for i:int in 3:
        var tone:String=["cf4115","ff9124","ffd252"][i]
        var at:=Vector3(.14*(i-1),.4-i*.026,.11*i)
        var cone:=drum(base,at,.23-.033*i,.012,.98-.08*i,tone,.54)
        cone.rotation.z=.17*(1-i)

func _ready() -> void:
    size=Vector2i(960,786)
    own_world_3d=true
    msaa_3d=Viewport.MSAA_2X
    transparent_bg=true
    add_child(world)
    world.add_child(eye)
    eye.projection=Camera3D.PROJECTION_ORTHOGONAL
    eye.environment=Environment.new()
    eye.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    eye.environment.ambient_light_color=Color("ffefd8")
    eye.environment.ambient_light_energy=.58
    var sun:=DirectionalLight3D.new()
    world.add_child(sun)
    sun.rotation_degrees=Vector3(-48.,37.,0.)
    sun.shadow_enabled=true
    sun.light_energy=1.36
    block(world,Vector3(0,-.46,0),Vector3(10,.8,8.4),"7f5538")
    block(world,Vector3(0,-.09,0),Vector3(10,.18,8.4),"b5a752")
    block(world,Vector3(-.4,.012,2.28),Vector3(9.2,.045,3.1),"c9b982")
    block(world,Vector3(.42,.05,3.38),Vector3(8.8,.084,.74),"9e7646")
    var leaves:=ShaderMaterial.new()
    leaves.shader=preload("res://render_3d/canopy.gdshader")
    leaves.set_shader_parameter("growth",Vector4(1,0,0,1))
    leaves.set_shader_parameter("season",Vector4(.32,0,0,0))
    for i:int in 35:
        var t:=Grove.obj("fell_ash")
        world.add_child(t)
        (t.get_child(0) as MeshInstance3D).material_override=leaves
        t.position=Vector3(-4.+1.29*(i%7)+.19*sin(i*18.),0.,-3.55+floorf(i/7.)*.91+.18*cos(i*9.))
        t.rotation.y=i*2.48
        t.scale=Vector3.ONE*(.166+sin(i*4.23)*.042)
        grove.append(t)
        var flame:=Node3D.new()
        world.add_child(flame)
        flame.position=t.position
        plume(flame)
        plumes.append(flame)
        if i%7==2:
            var strip:=block(world,Vector3(-1.42,.04,t.position.z),Vector3(.91,.1,1.15),"d4ba84")
            marks.append(strip)
    world.add_child(flash)
    flash.position=grove[14].position
    for i:int in 6:
        var segment:=block(flash,Vector3(.14+(i%2)*.09,.78+.73*i,0.),Vector3(.073,.91,.065),"feffc4")
        segment.rotation.z=.38 if i%2 else -.38
    # Village allotment, shared power unit, tank and a small earth block wall.
    for i:int in 2:
        block(world,Vector3(-3.55+i*1.05,.155,1.95),Vector3(.92,.21,2.05),"704929")
        for k:int in 6:
            var x:=-3.55+i*1.05+.21*(1. if k%2 else -1.)
            drum(world,Vector3(x,.32,1.25+floorf(k/2.)*.57),.14,.26,.28,"658638")
    drum(world,Vector3(3.85,.67,1.31),.63,.65,1.26,"31747a")
    drum(world,Vector3(3.85,1.35,1.31),.69,.62,.14,"83beb7")
    for i:int in 3:
        for j:int in 3:
            block(world,Vector3(2.48+.67*j,.19+.29*i,2.82),Vector3(.65,.274,.57),"ac6642")
    world.add_child(power)
    block(power,Vector3.ZERO,Vector3(.76,.58,.68),"d1a028")
    for x:float in [-.32,.32]:
        block(power,Vector3(x,.04,.0),Vector3(.057,.74,.78),"354441")
    world.add_child(iron)
    iron.position=Vector3(-.33,.045,1.78)
    drum(iron,Vector3(0,.52,0),.61,.52,1.03,"435458")
    for h:float in [.15,.91]:drum(iron,Vector3(0,h,0),.645,.621,.07,"a2aea2")
    iron.add_child(lid)
    lid.position=Vector3(0,1.07,-.55)
    drum(lid,Vector3(0,0,.55),.63,.44,.18,"344347")
    block(lid,Vector3(0,.138,.52),Vector3(.33,.095,.1),"b28a41")
    iron.add_child(pilot)
    pilot.position=Vector3(0,1.,0)
    plume(pilot)
    pilot.add_child(glow)
    glow.light_color=Color("ff7328")
    glow.position.y=.32
    glow.omni_range=2.8
    world.add_child(person)
    person.setup(false)
    person.position=Vector3(.65,.063,2.22)
    person.rotation.y=1.2

func show_step(d:Drill) -> void:
    var early:=d.stage<=1
    var ignite:=d.kiln and d.stage==1
    var t:=d.time
    if past!=d.stage:
        past=d.stage
        eye.size=5.9 if early else 14.7
        eye.position=Vector3(2.3,3.75,8.) if early else Vector3(4.,10.,16.)
        eye.look_at(Vector3(0,1.01,1.69) if early else Vector3(0,.31,0))
        power.position=Vector3(2.6,.4,1.4) if d.water else Vector3(1.68,.4,2.69)
        for strip:Node3D in marks:strip.visible=d.prepared
    person.visible=d.stage<3
    var reach:=smoothstep(.02,.71,t)*(1.-smoothstep(1.1,1.8,t)) if ignite else 0.
    person.arms[0].rotation.x=reach*1.29
    person.rig.rotation.x=-.18*reach
    lid.rotation.x=-1.33*(smoothstep(.08,.53,t)-smoothstep(1.32,2.,t)) if ignite else 0.
    pilot.visible=ignite and t>.47 and t<2.
    var size_y:=.025+.78*(smoothstep(.44,.86,t)-smoothstep(1.29,1.92,t))
    pilot.scale=Vector3(.68,maxf(.01,size_y*(1.+.12*sin(t*19.))),.68)
    pilot.rotation.z=.1*sin(t*12.)
    flash.visible=d.stage==4 and t<.63
    for i:int in grove.size():
        var at:=d.fire[i]
        grove[i].visible=at<0 and not (d.prepared and i%7==2)
        var elapsed:=t-at*.85
        plumes[i].visible=at>=0 and elapsed<2.3 and d.stage==4
        if plumes[i].visible:
            var fall:=1.-smoothstep(.94,2.32,elapsed)
            plumes[i].scale=Vector3(.95,maxf(.02,fall*(1.57+.34*sin(t*14.+i))),1.)
            plumes[i].rotation.z=-.28+.085*cos(7.*t+i)
