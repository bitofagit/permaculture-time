extends Node3D
## Pure presentation. Dirt, crop feeding and manure transfer have already
## been booked by the action before any of these short gestures run.
const Kit:=preload("res://render_3d/works/yard_kit.gd")
const Heap:=preload("res://render_3d/works/heap.gd")
const W:=preload("res://sim/walk.gd")
const V:=preload("res://sim/valley.gd")
const H:=preload("res://sim/holding.gd")
const C:=H.Cart
const Cam:=preload("res://render_3d/field_camera.gd")
const Wheel:=preload("res://render_3d/walker.gd")
const Body:=preload("res://render_3d/first_person.gd")
var compost:Array[ArrayMesh]=[]
var pens:Array[MeshInstance3D]=[]
var left:MeshInstance3D
var right:MeshInstance3D
var waiting:MeshInstance3D
var truck:=Node3D.new()
var tray:MeshInstance3D
var tyre:MeshInstance3D
var fork:MeshInstance3D
var load_mesh:MeshInstance3D
var scoop:MeshInstance3D
var dust:Array[MeshInstance3D]=[]
var gesture:=""
var elapsed:=0.
var destination:=Vector3.ZERO
var prior:=Vector2.INF
var prior_raw:=0
var prior_ripe:=0
var batch_was:=-1
var gloves:Array[MeshInstance3D]=[]
var wheel_angle:=0.
var aside:=0.
const Head:=preload("res://render_3d/works/greens.gd")
var greens:Array[MeshInstance3D]=[]
var drops:Array[MeshInstance3D]=[]
var head_mesh:=Head.new().bake()

func piece(parent:Node3D,m:Mesh,at:Vector3=Vector3.ZERO)->MeshInstance3D:
    var part:=MeshInstance3D.new()
    part.mesh=m
    part.position=at
    parent.add_child(part)
    return part

func _ready()->void:
    var bin:=Heap.new()
    bin.frame_only=true
    var frame:=piece(self,bin.bake(),V.point(H.BIN,.04))
    for j:int in 5:compost.append(Kit.new().compost(j))
    left=piece(frame,compost[0],Vector3(-.57,.07,0.))
    right=piece(frame,compost[4],Vector3(.57,.07,0.))
    waiting=piece(frame,compost[0],Vector3(-.54,.03,.86))
    for j:int in C.BEDS:
        var pile:=piece(self,compost[0])
        pile.visible=false
        pens.append(pile)
    add_child(truck)
    tray=piece(truck,Kit.new().tray())
    for i:int in C.MAX_HEADS:
        var food:=piece(tray,head_mesh)
        food.hide()
        greens.append(food)
    for i:int in C.MAX_DROPS:
        var food:=piece(self,head_mesh)
        food.hide()
        drops.append(food)
    tyre=piece(truck,Kit.new().wheel(),Kit.AXLE)
    fork=piece(tray,Kit.new().fork())
    load_mesh=piece(tray,compost[0],Vector3(0,.50,-.066))
    scoop=piece(fork,compost[0],Vector3(0,-.64,-.08))
    scoop.scale=Vector3(.153,.096,.123)
    scoop.hide()
    for sign_x:int in [-1,1]:
        var glove:=piece(self,Kit.new().glove(sign_x))
        glove.hide()
        gloves.append(glove)
    var crumb:=Kit.new()
    crumb.box(Vector3.ZERO,Vector3(.032,.024,.042),"805136")
    for n:int in 26:
        var speck:=piece(self,crumb.bake())
        speck.hide()
        dust.append(speck)

func start(action:String,spot:Vector2,h:H)->void:
    gesture=action
    elapsed=0.
    prior_raw=h.barrow.raw
    prior_ripe=h.barrow.ripe
    batch_was=h.heap
    destination=V.point(spot,.13)

func reset()->void:
    gesture=""
    elapsed=0.
    prior=Vector2.INF

func piles(w:W,t:float)->void:
    var h:=w.holding
    var cart:=h.barrow
    var active:=h.heap>=0
    var degree:=h.heap_progress(w.minute)
    # The bays settle continuously. Only the material changes in steps.
    var stage:=mini(4,floori(degree*5.))
    left.visible=active or h.manure_pairs>0 or cart.waiting>0
    left.mesh=compost[stage if active else 0]
    var fill:=1.08-.49*degree if active else (.62 if h.manure_pairs else .39)
    if gesture=="tip" and batch_was<0:fill*=maxf(.01,smoothstep(.35,.69,t))
    left.scale=Vector3(.508,fill,.469)
    var available:=w.compost_left(false) if w.mode==W.Mode.FARM else 6+h.extra
    if gesture=="load" and t<.48:available+=1
    right.visible=available>0
    right.scale=Vector3(.508,.195+minf(.89,.089*available),.47)
    waiting.visible=active and (h.manure_pairs>0 or cart.waiting>0)
    waiting.scale=Vector3(.385,.16+.09*mini(3,h.manure_pairs),.27)
    for i:int in C.BEDS:
        var n:=cart.bedding[i]
        var pile:=pens[i]
        pile.visible=n>0
        if not n:continue
        var p:=h.bed_at(i,w.minute)
        if not p.is_finite():
            pile.hide()
            continue
        pile.position=V.point(p,w.water.offset(p)+.021)
        pile.scale=Vector3(.32+.04*mini(4,n),.119+.073*mini(n,5),.30+.04*mini(4,n))

func grip(arm:Node3D,p:Vector3,side:float)->void:
    var rig:=arm.get_parent_node_3d()
    var delta:=rig.to_local(p)-arm.position
    # At eye level the hidden shoulder can travel with the torso. The
    # third-person rig stays at its authored joint offsets.
    if rig is Body:
        arm.position+=delta-delta.limit_length(.58)
        delta=rig.to_local(p)-arm.position
    var length:=clampf(sqrt(maxf(.02,delta.length_squared()-.018))/.407,.75,1.47)
    var axis:=Vector3(side*.06,-.407*length,-.12)
    if delta.length_squared()>.0001:
        arm.basis=Basis(Quaternion(axis.normalized(),delta.normalized()))*Basis.from_scale(Vector3(1.,length,1.))

func sync(w:W,cam:Cam,farmer:Wheel,body:Body,dt:float,hidden:bool)->void:
    var c:=w.holding.barrow
    visible=not hidden
    if not c.pushing or cam.overhead():gesture=""
    for arm:Node3D in farmer.arms:
        if arm.scale!=Vector3.ONE:arm.scale=Vector3.ONE
    if gesture!="":
        elapsed+=dt
        if elapsed>.82:gesture=""
    var t:=clampf(elapsed/.82,0.,1.)
    piles(w,t)
    # Park on the left when the farmer stops. Keep the working side and
    # the tips of the fork clear of the centre ray, including in goggles.
    var working:=gesture in ["muck","load","spread","mix"]
    var casting:=gesture=="spread"
    var stance:=c.pushing and not c.heads and gesture!="tip" and (w.pace.length()<.22 or working)
    var step:=dt*3.9
    aside=move_toward(aside,1. if stance else 0.,step) if c.pushing else 0.
    var loosen:=smoothstep(0.,1.,aside)
    var angle:=c.yaw+.35*loosen
    var f:=Vector2.UP.rotated(-angle)
    var p:=c.location+Vector2(-.723,.188).rotated(-c.yaw)*loosen
    var a:=p+f*.572
    var b:=p-f*.36
    var level:=V.height(a.x,a.y)+w.water.offset(a)
    var slope:=atan2(level-V.height(b.x,b.y)-w.water.offset(b),.932)
    truck.rotation=Vector3(slope,angle,0.)
    truck.position=Vector3(p.x,level-.572*sin(slope),p.y)
    if prior.is_finite() and p.distance_to(prior)<.61:wheel_angle-=(p-prior).dot(f)/.267
    prior=p
    tyre.rotation.x=wheel_angle
    var tip:=sin(PI*smoothstep(.02,.98,t)) if gesture=="tip" else 0.
    tray.rotation.x=-1.24*tip
    tray.position=Kit.AXLE-tray.basis*Kit.AXLE
    var raw:=c.raw
    var ripe:=c.ripe
    if (gesture in ["load","muck"] and t<.72) or (gesture=="tip" and t<.49) or (gesture=="spread" and t<.27):
        raw=prior_raw
        ripe=prior_ripe
    load_mesh.visible=raw+ripe>0
    load_mesh.mesh=compost[0 if raw else 4]
    load_mesh.scale=Vector3(.298,.128+.35*(raw/2. if raw else ripe/3.),.323)
    for i:int in greens.size():
        var head:=greens[i]
        head.visible=i<c.heads
        if not head.visible:continue
        var sway:=sin(c.miles*4.+i)*(.015+.044*c.wobble)
        head.position=Head.seat(i)+Vector3(sway,absf(sway)*.52,0.)
        head.rotation=Vector3(i*.14,2.36*i,-sway*4.)
    c.roll_time=minf(1.,c.roll_time+dt*1.2)
    for i:int in drops.size():
        var veg:=drops[i]
        veg.visible=i<c.fallen.size()
        if not veg.visible:continue
        var landed:=c.fallen[i]
        var dest:=V.point(landed,w.water.offset(landed)+.121)
        if i==c.fallen.size()-1 and c.roll_time<1.:
            if not c.roll_from.is_finite():c.roll_from=tray.to_global(Head.seat(c.heads))
            var u:=c.roll_time
            var hop:=1.57*u*(1.-u/.7) if u<.7 else .084*sin((u-.7)*PI/.3)
            veg.position=c.roll_from.lerp(dest,minf(1.,u/.7))+Vector3.UP*hop
            veg.rotation=Vector3(3.1*u,i,-5.6*u*c.last_side)
        else:veg.position=dest
    fork.position=Vector3(.393,.862,.163)
    fork.rotation=Vector3(1.32,0.,.06)
    var swing:=sin(t*PI) if working else 0.
    if loosen>0.:
        var axis:=Basis(Vector3.UP,c.yaw)
        var origin:=V.point(w.player,w.water.offset(w.player))
        var hand:=origin+axis*Vector3(.339-.12*swing,.966+.13*swing,-.342-.2*swing)
        var goal:=hand+axis*Vector3(.20,-.272,-1.15)
        if working:
            var a1:=load_mesh.global_position+Vector3.UP*.308
            var b1:=destination+Vector3.UP*(.74 if gesture in ["mix","load"] else .03)
            var u:=smoothstep(.28,.69,t)
            if casting:u=1.-smoothstep(.19,.52,t)
            var path:=b1.lerp(a1,u)+Vector3.UP*(.475*sin(PI*u))
            goal=goal.lerp(path,smoothstep(.0,.22,t)*(1.-smoothstep(.74,1.,t)))
            hand.y-=.172*swing
            hand.x+=.26*(goal.x-hand.x)*swing
            hand.z+=.26*(goal.z-hand.z)*swing
        var down:=hand.direction_to(goal)
        var tool_pose:=Transform3D(Basis(Quaternion(Vector3.DOWN,down)),hand+.486*down)
        fork.global_transform=fork.global_transform.interpolate_with(tool_pose,loosen)
    scoop.visible=working and ((casting and t>.14 and t<.52) or (not casting and t>.31 and t<.73))
    scoop.mesh=compost[0 if gesture=="muck" else 4]
    for glove:MeshInstance3D in gloves:glove.visible=false
    if c.pushing and cam.kind==Cam.Kind.WALK and not cam.overhead():
        for i:int in 2:
            var side:=1. if i else -1.
            var target:=tray.to_global(Vector3(Kit.HAND.x*side,Kit.HAND.y,Kit.HAND.z))
            if i:target=target.lerp(fork.to_global(Vector3(0,.486,0)),loosen)
            elif working:target=target.lerp(fork.to_global(Vector3(0,.16,0)),swing)
            var arm:Node3D=body.arms[i] if body.visible else farmer.arms[i]
            grip(arm,target,side)
            if body.visible:
                var glove:=gloves[i]
                glove.visible=true
                glove.global_position=target
                var toward:=arm.global_position-target
                if toward.length_squared()>.0001:
                    glove.global_basis=Basis(Quaternion(Vector3.BACK,toward.normalized()))
    var pouring:=gesture=="tip"
    for i:int in dust.size():
        var flake:=dust[i]
        var k:=(t-.38-.007*i)/.36
        flake.visible=(casting or pouring) and k>0. and k<1.
        if not flake.visible:continue
        var origin:=tray.to_global(Vector3(0,.8,-.5)) if pouring else scoop.global_position
        var target:=destination+Vector3(cos(i*2.4),0,sin(i*2.4))*(.07+.016*i)
        if pouring:target.y+=.61
        flake.position=origin.lerp(target,k)+Vector3.UP*(.31*4.*k*(1.-k))
        flake.rotation=Vector3(i,8.*k,i*7.)
