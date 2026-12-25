extends "res://render_3d/longhouse.gd"
## Field scenery belongs to the persistent world. A job adds only the
## moving machine, course markers and its camera over those same fields.
const R:=preload("res://sim/reach.gd")
const Hedgerow:=preload("res://render_3d/beckside.gd")
const Detailed:=preload("res://render_3d/valley_iron.gd")
const Seasons:=preload("res://sim/season.gd")
var detailed:=true
const Iron:=preload("res://render_3d/machinery.gd")
const Ledger:=preload("res://sim/beck.gd")
const LANDS:Array[Vector2]=[Vector2(-40,-43),Vector2(40,-43),Vector2(-40,43),Vector2(40,43)]
var eye:Camera3D
var machine:Node3D
var wheels:Array[MeshInstance3D]=[]
var marker:Node3D
var bales:Array[MeshInstance3D]=[]
var track:=PackedVector2Array()
var field_job:=-1
var point:=Vector2.ZERO
var yaw:=0.
var pitch:=-.19
var alternate:=false
var speed:=0.
var stage:=0
var finished:=false
var result:=""
var steer:=0.
var orbit:=0.
var follow_pass:=false

func begin(job:int,book:Ledger,_day:int)->void:
    field_job=job
    position=Vector3(R.FIELDS.x,R.FIELD_Y,R.FIELDS.y)
    eye=Camera3D.new()
    add_child(eye)
    eye.near=.045
    eye.far=460.
    eye.fov=70.
    eye.make_current()
    course()
    stage=book.passes[job]
    for i:int in stage:bales[i].visible=false
    align_vehicle()
    drive(.016,Vector2.ZERO)

func turn(delta:Vector2)->void:
    orbit=wrapf(orbit-delta.x*.0032,-PI,PI)
    pitch=clampf(pitch-delta.y*.0028,-.72,.085)

func tick(dt:float,motion:Vector2)->void:
    drive(dt,motion)

func route(job:int)->PackedVector2Array:
    var origin:Vector2=LANDS[job-3 if job>=3 else [0,1,2][job]]
    var line:=PackedVector2Array()
    for offset:Vector2 in [Vector2(-19,18),Vector2(-19,-5),Vector2(-19,-29),Vector2(17,-29),Vector2(17,-4),Vector2(17,23)]:
        line.append(origin+offset)
    if job==1:line=PackedVector2Array([Vector2(40,-62),Vector2(40,-33),Vector2(40,-6),Vector2(8,0),Vector2(-24,0),Vector2(-66,0)])
    if job==4:
        for i:int in 6:line[i]=Vector2(74,26.-i*20.)
    return line

func build_fields(book:Ledger,day:int)->void:
    var m:=J.new()
    # Soil and wheelings are part of the ground material. Props no longer
    # sit on four floating slabs or a second, perfectly level road.
    var quarter:=Seasons.quarter(day*1440)
    for i:int in 4:
        var land:Vector2=LANDS[i]
        var ratio:=book.progress(i,day)
        recovery[i]=ratio
        cover(land,i,ratio,quarter)
        var stubble:=J.new()
        for strip:int in 37:
            var x:=float(strip)*1.75-31.5
            for j:int in 18:
                if (strip*29+j)%100<ratio*100.:continue
                var a:=land+Vector2(x+.4*sin(j*.36),-34.+j*3.87+.88*sin(x*3.+j))
                var pos:=Vector3(a.x,grade(a)-.025,a.y)
                stubble.cone(pos,pos+Vector3(.036,.14+.057*cos(x*3.+j),.012),.13,.05,"68432B" if j%3 else "AB804D",4)
        if ratio<1.:mesh_at(self,stubble).name="Stubble "+str(i+1)
        if i==1 or i==3:
            for k:int in 25:
                var p:=Vector3(80,0,land.y-39.+k*3.13)
                var amount:=ratio*(1.+.5*sin(k))
                m.rod(p,p+Vector3.UP*(.23+amount*2.),.12,"684933")
                if ratio>.03:
                    for branch:int in 5:
                        var end:=p+Vector3(.9*amount,amount*(2.4+.88*sin(k+branch)),0).rotated(Vector3.UP,branch*2.4)
                        m.rod(p+Vector3.UP*amount,end,.04,"705038",5)
                        if quarter!=0:
                            m.cone(end-Vector3.UP*amount*.31,end+Vector3.UP*amount*.57,amount*.68,.13,"7A963C" if branch%2 else "527837",6)
                            m.cone(end-Vector3.UP*amount*1.32,end-Vector3.UP*amount*.29,.06,amount*.69,"557B3A",6)
    var shed:=J.new()
    if detailed:Detailed.shed(shed,Vector3.ZERO)
    else:Iron.shed(shed,Vector3.ZERO)
    var store:=mesh_at(self,shed)
    store.name="Machinery shed"
    store.position=Vector3(-68,0,-89)
    var drum:=J.new()
    if detailed:Detailed.silo(drum,Vector3.ZERO)
    else:Iron.silo(drum,Vector3.ZERO)
    for x:int in 3:
        var pos:=Vector3(-53.+x*10.,0,-88)
        var tank:=mesh_at(self,drum)
        tank.name="Silo "+str(x+1)
        tank.position=pos
    mesh_at(self,m).name="Willow bank"

var recovery:=Vector4.ZERO

static func grade(p:Vector2)->float:
    return R.rolls(p.x+R.FIELDS.x,p.y+R.FIELDS.y)

func course()->void:
    track=route(field_job)
    tractor()
    marker=Node3D.new()
    add_child(marker)
    var signpost:=J.new()
    signpost.cone(Vector3.UP*1.85,Vector3.UP*3.1,.03,.78,"FFBE37")
    signpost.cone(Vector3.UP*3.1,Vector3.UP*3.95,.78,.015,"FFF1A1")
    for i:int in 24:
        var p:=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/24.)*4.1
        signpost.rod(p+Vector3.UP*.12,p+Vector3.UP*.24,.18,"FFE78A")
    mesh_at(marker,signpost)
    var bale:=J.new()
    if field_job==0:
        bale.rod(Vector3(-.85,.8,0),Vector3(.85,.8,0),.76,"DDA547",12)
        for x:float in [-.43,.43]:bale.rod(Vector3(x,.8,0),Vector3(x+.075,.8,0),.777,"8C5D36",12)
    else:
        for d:float in [-1.,1.]:
            bale.rod(Vector3(d*3.,0.,0),Vector3(d*3.,1.8,0),.075,"D29F51")
            bale.box(Vector3(d*3.,1.6,0.),Vector3(.48,.37,.04),"B6382E" if field_job<3 else "8ADE77")
    for p:Vector2 in track:
        var target:=mesh_at(self,bale)
        target.position=Vector3(p.x,grade(p),p.y)
        bales.append(target)

func align_vehicle()->void:
    if finished:return
    speed=0.
    var forward:=(track[stage]-track[stage-1]).normalized() if stage else (track[1]-track[0]).normalized()
    point=track[stage]-forward*16.
    yaw=-Vector2.UP.angle_to(forward)

func drive(dt:float,motion:Vector2)->void:
    if not finished:
        # In the high view the same tractor can follow the pegged route.
        # Steering always takes over, with identical pass and payment rules.
        if not motion.is_zero_approx():follow_pass=false
        if follow_pass:
            var desired:=-Vector2.UP.angle_to((track[stage]-point).normalized())
            var diff:=angle_difference(yaw,desired)
            yaw=rotate_toward(yaw,desired,dt*2.4)
            steer=0.
            motion.y=-clampf(cos(diff),0.,1.)
        speed=move_toward(speed,-motion.y*12.,dt*(11. if absf(motion.y)<.1 else 7.))
        steer=move_toward(steer,motion.x,dt*6.)
        yaw-=steer*dt*1.85*clampf(speed*.35,-1.,1.)
        var old:=point
        point=(point+Vector2.UP.rotated(-yaw)*speed*dt).clamp(Vector2(-80,-82),Vector2(80,82))
        if old==point:speed=0.
        for i:int in 4:
            wheels[i].rotation.x-=speed*dt/(.48 if i<2 else .78)
        if point.distance_to(track[stage])<4.2:
            bales[stage].visible=false
            stage+=1
            finished=stage==track.size()
            if finished:speed=0.
    machine.position=Vector3(point.x,grade(point)+.065,point.y)
    machine.rotation.y=yaw
    marker.visible=not finished
    if not finished:
        marker.position=Vector3(track[stage].x,grade(track[stage]),track[stage].y)
        marker.rotation.y+=dt
    eye.position=machine.position+Vector3(0,5.9,9.5).rotated(Vector3.UP,yaw+orbit)
    eye.rotation=Vector3(pitch-.17,yaw+orbit,0)
    if alternate:
        eye.position=machine.position+Vector3(0,57,6)
        eye.rotation=Vector3(-1.46,0,0)

# A deterministic patch of foliage is instanced across each parcel. Recovery
# adds coverage without allocating a script, timer or body per plant. The
# different silhouettes are visible from the tractor as well as from above.
func cover(at:Vector2,kind:int,fraction:float,quarter:int)->void:
    if fraction<.01:return
    var sprig:=J.new()
    var rng:=RandomNumberGenerator.new()
    rng.seed=4261+kind
    var winter:=quarter==0
    for i:int in 9:
        var p:=Vector3(rng.randf_range(-.84,.84),0.,rng.randf_range(-.87,.87))
        var height:float=[.26,.42,.57,.83][kind]
        var h:=height*rng.randf_range(.42,1.3)*(.55 if winter else 1.)
        var crown:=p+Vector3(.13,h,.02)
        var colour:="9A8846" if winter else ("92AD46" if i%2 else "557C36")
        sprig.cone(p,crown,.052,.014,colour,4)
        for leaf:int in 3:
            var side:=Vector3.RIGHT.rotated(Vector3.UP,leaf*2.1+i)
            var tip:=crown+side*(.24 if kind<2 else .12)
            if kind>=2:tip.y+=h*.31
            sprig.tri(p.lerp(crown,.45),tip+side.cross(Vector3.UP)*.09,tip,colour)
            sprig.tri(p.lerp(crown,.45),tip,tip-side.cross(Vector3.UP)*.09,colour)
        if i%3==0 and not winter:
            var petal:String=["F4E3DF","EDC456","C6D665","86403A"][kind]
            sprig.cone(crown,crown+Vector3.UP*(.18 if kind>=2 else .09),.057,.035,petal,5)
    var copies:=MultiMesh.new()
    copies.transform_format=MultiMesh.TRANSFORM_3D
    copies.mesh=sprig.bake()
    copies.instance_count=ceili(fraction*(1000 if detailed else 360))
    for i:int in copies.instance_count:
        var p:=Vector3(at.x+rng.randf_range(-32.,32.),0.,at.y+rng.randf_range(-36.,36.))
        p.y=grade(Vector2(p.x,p.z))-.03
        var rotation_y:=Basis(Vector3.UP,rng.randf_range(0.,TAU))
        copies.set_instance_transform(i,Transform3D(rotation_y.scaled(Vector3.ONE*rng.randf_range(.72,1.49)),p))
    var flowers:=MultiMeshInstance3D.new()
    flowers.multimesh=copies
    flowers.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(flowers)

func tractor()->void:
    machine=Node3D.new()
    add_child(machine)
    var body:=J.new()
    if detailed:Detailed.tractor(body)
    else:Iron.tractor(body)
    mesh_at(machine,body)
    for rear:bool in [false,true]:
        var tire:=J.new()
        if detailed:Detailed.wheel(tire,rear)
        else:Iron.wheel(tire,rear)
        for side:float in [-1.,1.]:
            var wheel:=mesh_at(machine,tire)
            wheel.position=Vector3(side*(.85 if rear else .78),.78 if rear else .48,1. if rear else -1.25)
            wheels.append(wheel)
