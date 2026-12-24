extends "res://render_3d/longhouse.gd"
## The tile solver remains centred on the orchard. Stream this district
## in only for visits and rebuild it from the current day's four indices.
const Hedgerow:=preload("res://render_3d/beckside.gd")
const Detailed:=preload("res://render_3d/valley_iron.gd")
const Seasons:=preload("res://sim/season.gd")
var detailed:=true
var surveying_land:=false
var section:=-1
const Iron:=preload("res://render_3d/machinery.gd")
const Guest:=preload("res://render_3d/walker.gd")
const Ledger:=preload("res://sim/beck.gd")
const LANDS:=[Vector2(-40,-43),Vector2(40,-43),Vector2(-40,43),Vector2(40,43)]
var eye:=Camera3D.new()
var actor:Guest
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
var chase:=2.25
var follow_pass:=false

func begin(job:int,book:Ledger,day:int)->void:
    field_job=job
    position=Vector3(2300,0,0)
    add_child(eye)
    eye.near=.045
    eye.far=460.
    eye.fov=70.
    var sky:=get_world_3d().environment
    var env:=sky.duplicate() as Environment if sky else Environment.new()
    env.fog_enabled=false
    env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color=Color("FFF1DA")
    env.ambient_light_energy=.84 if job<0 else .56
    eye.environment=env
    eye.make_current()
    surveying_land=job==7
    if surveying_land:
        point=Vector2(4,13)
        pitch=-.19
        actor=Guest.new()
        add_child(actor)
        actor.setup(false)
        build_fields(book,day)
    elif job<0:
        build_house()
        mail(book.arrears if book.active else 0)
        actor=Guest.new()
        add_child(actor)
        actor.setup(false)
        for i:int in 6:
            var globe:=OmniLight3D.new()
            globe.position=Vector3(float(i%3-1)*7.,2.55,-4.6 if i<3 else 4.6)
            globe.light_color=Color("FFD299")
            globe.light_energy=1.25
            globe.omni_range=5.8
            add_child(globe)
    else:
        build_fields(book,day)
        stage=book.passes[job]
        for i:int in stage:bales[i].visible=false
        align_vehicle()
    tick(.016,Vector2.ZERO)

func turn(delta:Vector2)->void:
    if field_job>=0 and not surveying_land:return
    yaw-=delta.x*.0032
    pitch=clampf(pitch-delta.y*.0032,-1.14 if alternate else -.71,.76 if alternate else .37)

func tick(dt:float,motion:Vector2)->void:
    if surveying_land:
        point=(point+motion.rotated(-yaw)*dt*6.).clamp(Vector2(-80,-82),Vector2(80,82))
        section=(1 if point.x>0 else 0)+(2 if point.y>0 else 0)
        actor.move_to(point,motion.rotated(-yaw)*3.,dt)
        actor.position.y=.09
        var target:=Vector3(point.x,1.42,point.y)
        var high:=Vector3(0,61.,8.)
        var normal:=Vector3(1.45,clampf(-pitch*4.+.21,.12,3.8),4.3).rotated(Vector3.UP,yaw)
        eye.position=target+(high if alternate else normal)
        eye.rotation=Vector3(-1.44,0.,0.) if alternate else Vector3(pitch,yaw+.17,0)
        return
    if field_job>=0:
        drive(dt,motion)
        return
    var delta:=motion.rotated(-yaw)*3.45*dt
    var prev:=point
    if free_at(point+Vector2(delta.x,0),.29):point.x+=delta.x
    if free_at(point+Vector2(0,delta.y),.29):point.y+=delta.y
    actor.move_to(point,(point-prev)/maxf(.001,dt),dt)
    actor.position.y=.02
    var forward:=Vector2.UP.rotated(-yaw)
    find_station(point,forward,dt)
    # A short swept camera arm retracts immediately at jambs then eases
    # back out. The last 45 cm blend into an unobstructed head view.
    var reach:=0.
    var boom:=-forward+Vector2.RIGHT.rotated(-yaw)*.39
    if not alternate:
        for i:int in 39:
            var d:=(i+1)*.06
            if not free_at(point+boom*d,.17):break
            reach=d
    chase=minf(reach,move_toward(chase,reach,dt*4.8))
    actor.visible=chase>.48
    var pos:=point+boom*chase
    eye.position=Vector3(pos.x,clampf(1.57+chase*(.18-pitch*.58),1.1,2.79),pos.y)
    eye.rotation=Vector3(pitch-.12*minf(1.,chase),yaw+.107*minf(1.,chase),0.)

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
    m.box(Vector3(0,-.36,0),Vector3(410,.58,380),"7D874E")
    m.box(Vector3(0,-.055,0),Vector3(186,.12,6),"BB9664")
    m.box(Vector3(0,-.055,0),Vector3(6,.12,184),"B0895A")
    var quarter:=Seasons.quarter(day*1440)
    for k:int in 30:
        var x:=-80.+k*5.5
        Hedgerow.oak(m,Vector3(x,-.25,95.+6.*sin(k)),k,quarter)
        Hedgerow.oak(m,Vector3(98.+3.*cos(k),-.2,x),30+k,quarter)
        if k%2==0:Hedgerow.oak(m,Vector3(-92.,-.25,x),50+k,quarter)
        if x> -44.:Hedgerow.oak(m,Vector3(x,-.5,-94.+4.*cos(k)),k+1,quarter)
    for k:int in 30:
        Hedgerow.reeds(m,Vector3(82.3,0.,k*5.4-76.))
        Hedgerow.reeds(m,Vector3(91.4,0.,k*5.6-79.))
    var river:=Color("438EA2").lerp(Color("7C8042"),book.pressure*.01)
    for i:int in 98:
        var p:=Vector3(86.9+sin(i*87.34)*3.4,.034,-92+i*1.9)
        m.box(p,Vector3(.046,.012,1.26+sin(i*6.7)),river.lightened(.28).to_html(false))
    m.box(Vector3(87,-.035,0),Vector3(9,.12,330),river.to_html(false))
    for i:int in 4:
        var land:Vector2=LANDS[i]
        var ratio:=book.progress(i,day)
        var tone:String=["668344","707E40","83A448","517F48"][i]
        var recovered:=Color(tone)
        if quarter==0:recovered=recovered.lerp(Color("8C7957"),.55)
        var tint:=Color("976341").lerp(recovered,ratio)
        cover(land,i,ratio,quarter)
        var base:=Vector3(land.x,-.035,land.y)
        m.box(base,Vector3(72,.1,80),tint.to_html(false))
        for strip:int in 44:
            var x:=float(strip)*1.61-34.8
            m.box(base+Vector3(x,.065,0),Vector3(1.13,.06,79.7),tint.darkened((.13+sin(x)*.05)*(1.-ratio*.83)).to_html(false))
            for j:int in 21:
                if (strip*29+j)%100<ratio*100.:continue
                var pos:=base+Vector3(x+.23*sin(j),.1,-38.+j*3.74+.88*sin(x*3.+j))
                m.cone(pos,pos+Vector3(.036,.08+.057*cos(x*3.+j),.012),.16,.08,"73442B" if j%3 else "C59151",4)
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
    for i:int in 40:
        var v:=Vector2(170,0).rotated(float(i)*TAU/40.)
        var p:=Vector3(v.x,-6,v.y)
        m.cone(p,p+Vector3.UP*(30.+13.*cos(float(i)*1.72)),54.,8.,"596C4B" if i%2 else "6B774E",9)
    if detailed:Detailed.shed(m,Vector3(-74,0,-92))
    else:Iron.shed(m,Vector3(-74,0,-92))
    for x:int in 3:
        var pos:=Vector3(-53.+x*10.,0,-94)
        if detailed:Detailed.silo(m,pos)
        else:Iron.silo(m,pos)
    var stone:=J.new()
    Hedgerow.wall(stone,Vector3.ZERO)
    for i:int in 33:
        var span:=mesh_at(self,stone)
        span.position=Vector3(-82.,0.,-80.+i*5.)
        span.rotation.y=PI*.5
        if i>=16:
            var edge:=mesh_at(self,stone)
            edge.position=Vector3(-80.+i*5.,0.,-85.)
    for i:int in 70:
        var p:=Vector3(-83.+(i%35)*4.86,0,-85. if i<35 else 85.)
        m.box(p+Vector3.UP*.65,Vector3(.17,1.3,.17),"694E2C")
        m.box(p+Vector3(2.43,.94,0),Vector3(4.88,.18,.1),"8E7143")
    mesh_at(self,m)
    if surveying_land:return
    track=route(field_job)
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
        target.position=Vector3(p.x,0,p.y)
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
    machine.position=Vector3(point.x,.09,point.y)
    machine.rotation.y=yaw
    marker.visible=not finished
    if not finished:
        marker.position=Vector3(track[stage].x,0,track[stage].y)
        marker.rotation.y+=dt
    eye.position=machine.position+Vector3(0,5.9,9.5).rotated(Vector3.UP,yaw)
    eye.rotation=Vector3(-.36,yaw,0)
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
        var p:=Vector3(at.x+rng.randf_range(-35.,35.),.075,at.y+rng.randf_range(-39.,39.))
        var rotation_y:=Basis(Vector3.UP,rng.randf_range(0.,TAU))
        copies.set_instance_transform(i,Transform3D(rotation_y.scaled(Vector3.ONE*rng.randf_range(.72,1.49)),p))
    var flowers:=MultiMeshInstance3D.new()
    flowers.multimesh=copies
    flowers.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(flowers)
