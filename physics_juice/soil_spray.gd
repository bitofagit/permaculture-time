extends Node3D
## Mud, water and dust have different trajectories, not separate nodes.
## Integrate only the short-lived visible fragments. The ledger receives
## contact once from the wheel or tool, never from decorative particles.
const V:=preload("res://sim/valley.gd")
const Field:=preload("res://sim/rain_field.gd")
const MAX:=196
const LIGHT:=58
const DUST:=60
var lumps:=MultiMesh.new()
var plumes:=MultiMesh.new()
var rng:=RandomNumberGenerator.new()
var points:=PackedVector3Array()
var velocities:=PackedVector3Array()
var radius:=PackedFloat32Array()
var damp:=PackedFloat32Array()
var age:=PackedFloat32Array()
var limit:=PackedFloat32Array()
var tones:=PackedColorArray()
var active:=0
var high:=true
var permitted:=true
var spawned:=0
var impacts:=0
var dust_count:=0

func batch(data:MultiMesh,mesh:Mesh,cap:int)->void:
    data.transform_format=MultiMesh.TRANSFORM_3D
    data.use_colors=true
    data.mesh=mesh
    data.instance_count=cap
    data.visible_instance_count=0
    var node:=MultiMeshInstance3D.new()
    node.multimesh=data
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(node)

func setup(f:Field)->void:
    rng.seed=8327
    for array:PackedFloat32Array in [radius,damp,age,limit]:array.resize(MAX)
    points.resize(MAX)
    velocities.resize(MAX)
    tones.resize(MAX)
    var soil:=StandardMaterial3D.new()
    soil.vertex_color_use_as_albedo=true
    soil.roughness=.67
    var pebble:=SphereMesh.new()
    pebble.radial_segments=5
    pebble.rings=2
    pebble.radius=1.
    pebble.height=2.
    pebble.material=soil
    batch(lumps,pebble,MAX)
    var sprite:=QuadMesh.new()
    sprite.size=Vector2.ONE
    var s:=ShaderMaterial.new()
    s.shader=preload("res://physics_juice/earth_dust.gdshader")
    sprite.material=s
    batch(plumes,sprite,DUST)
    f.earth.spray.connect(kick)

func clear()->void:
    active=0
    dust_count=0
    lumps.visible_instance_count=0
    plumes.visible_instance_count=0

func kick(at:Vector2,throw_dir:Vector2,wet:float,force:float,width:float)->void:
    if not permitted or not is_inside_tree():return
    var cap:=MAX if high else LIGHT
    if active>=cap:return
    var dir:=throw_dir if throw_dir.length_squared()>.25 else Vector2.UP
    var count:=ceili((1.2+force*4.8+wet*1.6)*clampf(width*4.,.45,1.35)*(1. if high else .53))
    var start:=V.point(at,.105)
    for j:int in mini(cap-active,count):
        var i:=active
        var plume:=j==0 and wet<.48 and dust_count<(DUST if high else 14)
        var droplet:=wet>.64 and j%3==1
        var d:=dir.rotated(rng.randf_range(-.81,.81))
        var impulse:=rng.randf_range(.42,1.21)*(.44+force)
        points[i]=start+Vector3(dir.y,0,-dir.x)*rng.randf_range(-width,width)
        velocities[i]=Vector3(d.x*2.72,rng.randf_range(1.72,3.31),d.y*2.72)*impulse
        damp[i]=wet
        age[i]=0.
        limit[i]=1.43
        radius[i]=rng.randf_range(.019,.057)*(.48+.8*force)*clampf(width*5.,.5,1.1)
        var hue:=Color("B78048").lerp(Color("4D3023"),wet)
        if plume:
            dust_count+=1
            hue=Color("D4B181")
            velocities[i]*=.31
            radius[i]=-rng.randf_range(.24,.51)
            limit[i]=rng.randf_range(.58,1.27)
        elif droplet:
            radius[i]*=.59
            hue=Color("AAC5CB")
            velocities[i]*=1.25
        tones[i]=hue*rng.randf_range(.81,1.16)
        active+=1
        spawned+=1

func remove(i:int)->void:
    if radius[i]<0.:dust_count-=1
    active-=1
    if i==active:return
    points[i]=points[active]
    velocities[i]=velocities[active]
    radius[i]=radius[active]
    damp[i]=damp[active]
    age[i]=age[active]
    limit[i]=limit[active]
    tones[i]=tones[active]

func tick(dt:float,field:Field,breeze:Vector2)->void:
    if not permitted:
        if active:clear()
        return
    if not active:return
    while not high and active>LIGHT:remove(active-1)
    var i:=0
    var solid:=0
    var smoke:=0
    var wind:=Vector3(breeze.x,0,breeze.y)
    while i<active:
        age[i]+=dt
        if age[i]>limit[i]:
            remove(i)
            continue
        var p:=points[i]
        var u:=velocities[i]
        var tint:=tones[i]
        var r:=radius[i]
        if r<0.:
            var fraction:=age[i]/limit[i]
            u=u.lerp(wind*2.43+Vector3.UP*.49,1.-exp(-dt*2.8))
            p+=u*dt
            tint.a=.26*pow(1.-fraction,1.3)*(1.-damp[i])
            plumes.set_instance_color(smoke,tint)
            plumes.set_instance_transform(smoke,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*(-r)*(.48+fraction*3.36)),p))
            smoke+=1
        else:
            # Analytic gravity, with one inelastic bounce for dry clods.
            var gravity:=Vector3.DOWN*9.81
            p+=u*dt+gravity*(dt*dt*.5)
            u+=gravity*dt+wind*(dt*.48)
            if u.y<0.:
                var q:=Vector2(p.x,p.z)
                var floor_level:=V.height(p.x,p.z)+field.offset(q)-field.earth.depth(q)
                if p.y<=floor_level+r:
                    impacts+=1
                    if damp[i]>.46 or u.y> -1.35:
                        remove(i)
                        continue
                    p.y=floor_level+r
                    u*=Vector3(.43,-.24,.43)
                    damp[i]=1.
            var rot:=Basis(Vector3(1,.82,.34).normalized(),i+age[i]*13.)
            lumps.set_instance_color(solid,tint)
            lumps.set_instance_transform(solid,Transform3D(rot.scaled(Vector3(1.34,.83,1.)*r),p))
            solid+=1
        points[i]=p
        velocities[i]=u
        i+=1
    lumps.visible_instance_count=solid
    plumes.visible_instance_count=smoke
