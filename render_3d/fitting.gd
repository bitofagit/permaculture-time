extends SubViewport
## A private, transparent portrait stage. Two soft lights keep dyes
## comparable even when the farm behind the pause screen is in darkness.
const Tailor:=preload("res://render_3d/tailor.gd")
var model:=preload("res://render_3d/walker.gd").new()
var camera:=Camera3D.new()
var yaw:=.24
var close:=false
var shoes:=false
var pose:=0
var elapsed:=0.
var last:=PackedInt32Array()

func _ready()->void:
    own_world_3d=true
    transparent_bg=true
    size=Vector2i(660,840)
    msaa_3d=Viewport.MSAA_2X
    render_target_update_mode=SubViewport.UPDATE_ALWAYS
    add_child(camera)
    var env:=Environment.new()
    env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color=Color("f7ede2")
    env.ambient_light_energy=.74
    camera.environment=env
    camera.projection=Camera3D.PROJECTION_ORTHOGONAL
    camera.current=true
    var lamp:=DirectionalLight3D.new()
    lamp.rotation=Vector3(-.54,2.44,0)
    lamp.light_color=Color("fff2d6")
    lamp.light_energy=1.36
    add_child(lamp)
    var edge:=DirectionalLight3D.new()
    edge.rotation=Vector3(-.33,-1.,0.)
    edge.light_color=Color("ffdc9a")
    edge.light_energy=1.65
    add_child(edge)
    add_child(model)
    model.setup(false)

func tick(dt:float,look:PackedInt32Array)->void:
    if last!=look:
        Tailor.wear(model.rig,Tailor.sew(look))
        last=look.duplicate()
    elapsed+=dt
    var focus:=Vector3.UP*(1.451 if close else .954)
    camera.size=1.07 if close else 2.14
    if shoes and close:
        focus=Vector3(0,.288,-.028)
        camera.size=.82
    camera.position=focus+Vector3(0,1.36 if shoes and close else (.25 if close else .55),-4.)
    camera.look_at(focus)
    model.move_to(Vector2.ZERO,Vector2(0,-1.8) if pose==1 else Vector2.ZERO,dt)
    model.position=Vector3.ZERO
    model.rotation.y=yaw
    if pose==2:
        model.arms[0].rotation=Vector3(1.19,0,-1.58+.18*sin(5.*elapsed))
        model.head.rotation.z=.1
    else:
        model.arms[0].rotation.z=-.06
        model.head.rotation.z=0.
