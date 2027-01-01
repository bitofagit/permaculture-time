class_name Equipment
extends Node3D
const V:=preload("res://sim/valley.gd")
const Grove:=preload("res://render_3d/orchard.gd")
const Walk:=preload("res://sim/walk.gd")
const Cam:=preload("res://render_3d/field_camera.gd")
const Walker:=preload("res://render_3d/walker.gd")
var rack:=preload("res://render_3d/tool_rack.gd").new()
var spare:Array[Node3D]=[]
var stream:=ImmediateMesh.new()
var ribbon:=MeshInstance3D.new()
var tint:=StandardMaterial3D.new()
var swing:=0.
var meter:=MeshInstance3D.new()
var job_preview:=PackedInt32Array()
var lever:=Node3D.new()
var sowing:=0.
var pitchfork:=MeshInstance3D.new()
const Kit:=preload("res://render_3d/works/yard_kit.gd")
var field_scale:=1.

func _ready() -> void:
    add_child(lever)
    pitchfork.mesh=Kit.new().fork()
    pitchfork.hide()
    add_child(pitchfork)
    var bar_mark:=BoxMesh.new()
    bar_mark.size=Vector3(.104,1.,.045)
    var blue:=StandardMaterial3D.new()
    blue.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    blue.albedo_color=Color("69ddd9")
    bar_mark.material=blue
    meter.mesh=bar_mark
    add_child(meter)
    add_child(rack)
    for i:int in range(1,Walk.TOOLS.size()):
        var spare_n:=Grove.obj("kit"+str(i))
        lever.add_child(spare_n)
        spare.append(spare_n)
    ribbon.mesh=stream
    tint.vertex_color_use_as_albedo=true
    tint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    tint.cull_mode=BaseMaterial3D.CULL_DISABLED
    ribbon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(ribbon)

func bar(a:Vector3,b:Vector3,width:float,c:Color) -> void:
    var side:=(b-a).cross(Vector3.UP).normalized()*width
    if side.length_squared()<.000001:side=Vector3.RIGHT*width
    var other:=side.cross(b-a).normalized()*width
    stream.surface_set_color(c.srgb_to_linear())
    for s:Vector3 in [side,other]:
        for v:Vector3 in [a-s,a+s,b+s,b+s,b-s,a-s]:stream.surface_add_vertex(v)

func hose(w:Walk,hand:Vector3,tip:Vector2) -> void:
    var a:=V.point(V.BUTT,.4)
    var last:=a
    for k:int in range(1,57):
        var t:=k/56.
        var p:=V.BUTT.lerp(w.player,t)
        p+=Vector2(cos(t*19.),sin(t*17.))*minf(w.player.distance_to(V.BUTT)*.1,1.)*sin(t*PI)*.74
        var q:=V.point(p,.07+w.water.offset(p)).lerp(hand,smoothstep(.92,1.,t))
        bar(last,q,.04,Color("218d83"))
        last=q
    if swing>0.:
        for k:int in range(1,17):
            var t:=k/16.
            var q:=hand.lerp(V.point(tip,.17),t)+Vector3.UP*sin(t*PI)*.47
            bar(last,q,.027,Color("8ee4ff"))
            last=q

# Short, seeded-looking arcs share the existing tool mesh and material.
# The animation costs no particles or simulation state when time rewinds.
func scatter(w:Walk,elapsed:float)->void:
    var bed:=Walk.plan_position(Walk.order_cell(w.orders[0]))
    var hand:=pitchfork.to_global(Vector3(0,-.57,-.03))
    for j:int in 19:
        var t:=fposmod(elapsed*1.75+j*.317,1.)
        var p:=bed+Vector2.from_angle(j*2.4)*(.11+.023*j)
        var drop:=V.point(p,.048+w.water.offset(p))
        var grain:=hand.lerp(drop,t)+Vector3.UP*.47*sin(t*PI)
        bar(grain,grain+Vector3(.072,.05,.055)*field_scale,.047*field_scale,Color("a56843") if j%3 else Color("e3b671"))

func sync(w:Walk,cam:Cam,farmer:Walker,mate:Walker,dt:float,_layer:int,elapsed:float) -> void:
    swing=move_toward(swing,0.,dt*1.7)
    var beat:=sin(swing*PI)
    var ratio:=maxf(.005,w.water.butt/240000.)
    meter.scale.y=ratio*.76
    meter.position=V.point(V.BUTT,.28+ratio*.38)+Vector3(.194,0,.463)
    var lift:=cam.eye_height()+w.water.offset(w.player)+V.Banks.rise(w.player)+w.garden.flora.lift(w.player,w.minute)
    # Let the boots settle into ruts. Leave the eye stable as it passes
    # over alternating tread blocks and keep climbing ledges unchanged.
    if cam.on_field():lift-=w.water.earth.depth(w.player)*.68
    farmer.position.y+=lift
    mate.position.y+=w.water.offset(w.helper)
    var blend:=cam.thought
    if blend>0.:
        farmer.head.rotation.x=.27*blend
        farmer.head.rotation.z=.15*blend if cam.pose==1 else 0.
        if cam.pose==0:
            for arm:Node3D in farmer.arms:arm.rotation.x=1.12*blend
            farmer.rig.position.y-=.23*blend
            for leg:Node3D in farmer.legs:leg.rotation.x=-1.2*blend
        else:
            farmer.arms[1].rotation.x=(2.6 if cam.pose==1 else 2.05)*blend
            farmer.arms[1].rotation.z=.51*blend
    else:
        farmer.head.rotation.z=0.
        farmer.arms[1].rotation.z=0.
    if farmer.rig.has_meta("field_glasses"):
        var glasses:Walker.Mount=farmer.rig.get_meta("field_glasses")
        glasses.raise_to_eyes(cam.lens)
    if cam.lens>0. and cam.lens<1.:
        for arm:Node3D in farmer.arms:arm.rotation.x=2.25*sin(cam.lens*PI)
    if cam.feet.pull>0.:
        var t:=cam.feet.pull
        farmer.rotation.y=atan2(cam.feet.origin.x-cam.feet.destination.x,cam.feet.origin.y-cam.feet.destination.y)
        farmer.rig.position.y-=.19*sin(PI*t)
        for j:int in 2:
            farmer.arms[j].rotation.x=lerpf(2.34,.15,smoothstep(.07,1.,t))
            farmer.legs[j].rotation.x=(.97 if j else -.42)*sin(PI*t)
    elif cam.feet.airborne:
        for j:int in 2:
            farmer.arms[j].rotation.x=.6+(1. if j else -.2)*clampf(cam.feet.vertical*.18,-1.,1.)
            farmer.legs[j].rotation.x=.41 if j else -.22
    var hand:=farmer.position+Vector3.UP*1.03+Vector3(cam.right().x,0,cam.right().y)*.43
    var show:=w.held>0 and not V.at_rack(w.player) and not cam.overhead() and cam.kind!=Cam.Kind.LENS and cam.on_field()
    var worker:=farmer if w.live_actor==1 else mate
    # Slightly exaggerate just the active silhouette at map distance.
    # Positions, foot speeds, timers and collision volumes stay in metres.
    field_scale=1.+cam.view*smoothstep(10.,39.,cam.altitude)*.45
    for who:Walker in [farmer,mate]:
        who.scale=Vector3.ONE*(field_scale if who==worker and not w.orders.is_empty() else 1.)
    lever.scale=Vector3.ONE*field_scale
    pitchfork.visible=false
    var working:=not w.orders.is_empty() and w.duty>0
    var task:=Walk.order_tool(w.orders[0]) if working else 0
    var carrying:=w.live_actor==1 and not w.orders.is_empty() and cam.overhead()
    if carrying:task=Walk.order_tool(w.orders[0])
    if working and (w.live_actor or task==w.garden.SPREAD):
        var site:=Walk.plan_position(Walk.order_cell(w.orders[0]))
        var front:=site-Vector2(worker.position.x,worker.position.z)
        if front.length()>.03:worker.rotation.y=atan2(-front.x,-front.y)
    var bringing:=cam.overhead() and not w.orders.is_empty() and Walk.order_tool(w.orders[0])==w.garden.SPREAD
    var planting:=working and not bringing and task>=6
    sowing=move_toward(sowing,1. if planting else 0.,dt*6.5)
    mate.rig.rotation.x=lerpf(mate.rig.rotation.x,-.64,sowing)
    if sowing>0.:
        mate.rig.position.y-=.23*sowing
        mate.head.rotation.x-=.32*sowing
        for i:int in 2:
            mate.legs[i].rotation.x=lerpf(mate.legs[i].rotation.x,.49 if i==0 else 1.21,sowing)
            mate.arms[i].rotation.x=lerpf(mate.arms[i].rotation.x,.78 if i==0 else 1.04+.25*sin(elapsed*7.),sowing)
    lever.visible=show or carrying or (working and not planting and not bringing)
    for t:int in spare.size():
        spare[t].visible=(w.held==t+1) if show else ((carrying or working) and task==t+1)
        spare[t].position.y=-.83
        spare[t].scale.x=1.
    if show:
        farmer.arms[1].rotation.x=.68+.94*beat
        lever.position=hand+Vector3(cam.forward().x,0,cam.forward().y)*(.46+.67*beat)
        lever.rotation=Vector3(.4+.84*beat,cam.yaw,.13)
        if w.held==4:
            # Keep the tines on the ground and the handle pointing back towards the walker.
            var tip:=cam.target(w)
            spare[3].position.y=0.
            spare[3].scale.x=1. if cam.hidden else 1.24
            lever.position=V.point(tip,.058+w.water.offset(tip)+cam.up)
            lever.rotation=Vector3((.73 if cam.hidden else .56)+.026*beat,cam.yaw,.019*sin(cam.stride))
            for arm:Node3D in farmer.arms:arm.rotation.x=1.02+.12*beat
        elif cam.hidden and absf(cam.look_offset)<.01:
            lever.position=farmer.position+Basis(Vector3.UP,cam.yaw)*Vector3(.315,1.-.19*beat,-.34-.16*beat)
            lever.rotation=Vector3(.7+.41*beat,cam.yaw,-.21)
    elif bringing:
        # Show a walking carry, then a low draw, lift and broad sideways
        # cast. Timey-Wimey may jump the whole stroke in a single tick.
        pitchfork.visible=true
        var phase:=w.stroke_time/1.16 if w.live_actor else fposmod(elapsed*1.45,1.)
        var arc:=sin(PI*phase) if working else 0.
        var fling:=smoothstep(.11,.83,phase)*arc if working else 0.
        worker.rig.rotation.x=-.37*arc
        worker.arms[1].rotation.x=.71+arc*.93
        worker.arms[0].rotation.x=.22+arc*1.13
        var tip:=worker.arms[1].to_global(Vector3(0,-.38,-.10))
        var shaft:=worker.basis*Basis.from_euler(Vector3(.66+1.41*fling,-.35+.78*arc,.43*arc))
        pitchfork.basis=shaft
        pitchfork.position=tip-shaft*Vector3(0,.31,0)
    elif (working and not planting) or carrying:
        var plunge:=sin(PI*w.stroke_time/1.16) if w.live_actor else .5+.5*sin(elapsed*9.)
        var reach:=Vector3(.17,.97-.21*plunge,-.29-.22*plunge)
        lever.position=worker.position+worker.basis*reach
        lever.rotation=Vector3(.68-.65*plunge,worker.rotation.y,.1)
        worker.arms[1].rotation.x=.74+.58*plunge
        if working:
            worker.arms[0].rotation.x=.56+.57*plunge
            worker.rig.rotation.x=-.44*plunge
            worker.rig.position.y-=.11*plunge
    stream.clear_surfaces()
    if not (show and w.held==5) and (w.orders.is_empty() or not cam.overhead()):return
    stream.surface_begin(Mesh.PRIMITIVE_TRIANGLES,tint)
    if show and w.held==5:hose(w,lever.position,cam.aim)
    if cam.overhead():
        var bed:=Walk.plan_position(Walk.order_cell(w.orders[0]))
        var progress:=w.stroke_time/1.16 if w.live_actor else fposmod(elapsed,1.)
        if working and bringing and (not w.live_actor or progress>.26):scatter(w,elapsed)
        if working and task in [1,2,3,4,5]:
            for i:int in 11:
                var u:=fposmod(progress*1.68+i*.13,1.)
                var end:=bed+Vector2.from_angle(i*2.4)*(.16+.052*i)
                var wet:=task==5
                var a:=lever.position if wet else V.point(bed,.09+w.water.offset(bed))
                var b:=V.point(end,.035+w.water.offset(end))
                var grain:=a.lerp(b,u)+Vector3.UP*(.41*sin(PI*u))
                bar(grain,grain+Vector3(.052,.065,.079),.041*field_scale,Color("8ce5fb") if wet else Color("95623c"))
        # A broken trail follows the actual bends, rather than crossing
        # through walls on a straight line from the worker to the job.
        var last:=worker.position+Vector3.UP*.41
        var path:=w.live_route if w.live_actor else w.route
        for i:int in mini(64,path.size()):
            var point:=path[i]
            var here:=V.point(point,.27+w.water.offset(point))
            bar(last.lerp(here,.15),last.lerp(here,.81),.049*field_scale,Color("ebcb75"))
            last=here
        for code:int in w.orders:
            var p:=Walk.plan_position(Walk.order_cell(code))
            var pos:=V.point(p,.52+w.water.offset(p))
            var gold:=Color("ffc65d")
            if last.distance_squared_to(pos)<10000.:bar(last,pos,.043,gold)
            bar(pos-Vector3.RIGHT*.39,pos+Vector3.RIGHT*.39,.083,gold)
            bar(pos-Vector3.FORWARD*.39,pos+Vector3.FORWARD*.39,.083,gold)
            last=pos
    stream.surface_end()
