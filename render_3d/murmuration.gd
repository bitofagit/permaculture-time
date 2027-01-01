extends MultiMeshInstance3D
## One continuous flock per roost. The flight line bends over the pool.
## Each bird steers towards it, matches nearby birds and protects its wing room.
const W:=preload("res://sim/walk.gd")
const Wings:=preload("res://render_3d/starling_wings.gd")
const STEP:=1./12.
const STATIONS:=48
const BINS:=16384
const CELLS:=[0,1,47,48,1517,1518,1564,1565]
const MOSS:=Vector3(-1108.,40.,-415.)
const FARM:=Vector3(-14.,36.,-72.)
var feather:ShaderMaterial
var main_roost:=false
var total:=0
var count:=0
var time:=0.
var part:=0.
var here:=PackedVector3Array()
var speed:=PackedVector3Array()
var roll:=PackedFloat32Array()
var old_roll:=PackedFloat32Array()
var seed_points:=PackedVector3Array()
var phase:=PackedVector2Array()
var station:=PackedInt32Array()
var goal:=PackedVector3Array()
var line:=PackedVector3Array()
var span:=PackedVector3Array()
var dip:=PackedVector3Array()
var heads:=PackedInt32Array()
var link:=PackedInt32Array()
var px:=PackedVector3Array()
var vx:=PackedVector3Array()

func build(reserve:bool)->void:
    main_roost=reserve
    total=1152 if reserve else 144
    position=MOSS if reserve else FARM
    name="Reedbed murmuration" if reserve else "Beck starlings"
    var mesh:=Wings.build()
    feather=mesh.surface_get_material(0) as ShaderMaterial
    multimesh=MultiMesh.new()
    multimesh.transform_format=MultiMesh.TRANSFORM_3D
    multimesh.use_custom_data=true
    multimesh.mesh=mesh
    multimesh.instance_count=total
    multimesh.visible_instance_count=0
    cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    custom_aabb=AABB(Vector3(-96.,-40.,-98.),Vector3(192.,101.,196.))
    var dice:=RandomNumberGenerator.new()
    dice.seed=43861 if reserve else 45924
    heads.resize(BINS)
    link.resize(total)
    here.resize(total)
    speed.resize(total)
    roll.resize(total)
    old_roll.resize(total)
    goal.resize(total)
    px.resize(total)
    vx.resize(total)
    line.resize(STATIONS*2)
    span.resize(STATIONS*2)
    dip.resize(STATIONS*2)
    for i:int in total:
        var a:=clampf(dice.randfn(.5,.215),0.,.999)
        station.append(floori(a*STATIONS)+STATIONS*(i%2))
        var cross_section:=Vector2.from_angle(TAU*dice.randf())*pow(dice.randf(),.68)
        seed_points.append(Vector3(cross_section.x,cross_section.y,dice.randf_range(-.7,.7)))
        phase.append(Vector2(dice.randf(),dice.randf()))
    hide()

func flight_line(t:float)->void:
    # A change of course reaches the tail several seconds after the front.
    # The two streams part around the same moving gap and braid back together.
    var depth:=1.95+.34*sin(t*.88)
    for j:int in STATIONS:
        var delay:=depth*(2.*j/(STATIONS-1.)-1.)
        var s:=t+delay
        var a:=s*.316+.20*sin(.39*s)
        var centre:=Vector3(33.*sin(a),7.9*sin(.65*s+.36)+3.1*sin(.96*s),15.8*sin(2.*a-.76)+5.1*cos(.37*s))
        if not main_roost:centre+=Vector3(12.*sin(a),3.,16.*cos(.234*s))
        var ripple:=sin(s*1.35+delay*.87)
        var fold:=.58*sin(s*.77)+.65*ripple
        var across:=Vector3(-sin(a),0.,cos(a))
        var rise:=Vector3.UP*cos(fold)+across*sin(fold)
        var normal:=across*cos(fold)-Vector3.UP*sin(fold)
        var parting:=smoothstep(.36,.96,sin(.321*s-.36))
        var fork:=(rise*(6.5+.9*ripple)+normal*3.6+Vector3(2.,0.,0.))*parting
        var breadth:=(1. if main_roost else .62)*(1.-.30*parting)
        for k:int in 2:
            var slot:=j+STATIONS*k
            line[slot]=centre+fork*(1. if k==0 else -1.)
            span[slot]=normal*(6.4+2.45*sin(.673*s+delay))*breadth
            dip[slot]=rise*(5.6+2.8*ripple)*breadth

func aim(i:int)->Vector3:
    var j:=station[i]
    var q:=seed_points[i]
    return line[j]+span[j]*q.x+dip[j]*q.y+Vector3(q.z,.33*q.z,.76*q.z)

func populate(n:int)->void:
    if n>count:
        flight_line(time-STEP)
        for i:int in range(count,n):goal[i]=aim(i)
        flight_line(time)
        for i:int in range(count,n):
            here[i]=aim(i)
            speed[i]=(here[i]-goal[i])/STEP
            roll[i]=0.
            old_roll[i]=0.
            vx[i]=speed[i]
            goal[i]=here[i]
    count=n
    multimesh.visible_instance_count=count

func step()->void:
    time+=STEP
    flight_line(time)
    # Eight adjacent 4 m cells cover the 2 m perception sphere. Both ends
    # of a pair use the same frozen poses, so array order cannot steer turns.
    heads.fill(-1)
    for i:int in count:
        var p:=here[i]
        var h:=(floori(p.x*.25)+floori(p.y*.25)*47+floori(p.z*.25)*1517)&(BINS-1)
        link[i]=heads[h]
        heads[h]=i
    for i:int in count:
        var p:=here[i]
        var v:=speed[i]
        var start:=floori(p.x*.25-.5)+floori(p.y*.25-.5)*47+floori(p.z*.25-.5)*1517
        var repel:=Vector3.ZERO
        var nearby:=Vector3.ZERO
        var middle:=Vector3.ZERO
        var weight:=0.
        for offset:int in CELLS:
            var j:=heads[(start+offset)&(BINS-1)]
            while j>=0:
                if j!=i:
                    var away:=p-here[j]
                    var d:=away.length_squared()
                    if d<4.:
                        var influence:=1.-.25*d
                        weight+=influence
                        nearby+=(speed[j]-v)*influence
                        middle-=away*influence
                        if d<.81:repel+=away*((.81-d)/maxf(.05,d))
                j=link[j]
        var centre:=aim(i)
        var pull:=(centre-goal[i])/STEP+(goal[i]-p)*1.32
        goal[i]=centre
        var neighbours:=(nearby*2.1+middle*1.3)/maxf(1.,weight)
        var acceleration:=(pull-v)*4.6+neighbours+repel*9.
        # Limit turn rate, including at the tips of a sweep.
        var u:=v+acceleration.limit_length(19.)*STEP
        if u.length_squared()<16.:u=u.normalized()*4.
        u=u.limit_length(19.)
        if p.y< -18.:u.y=maxf(u.y,(-18.-p.y)*1.6)
        vx[i]=u
        px[i]=p+u*STEP
        old_roll[i]=roll[i]
        if v.length_squared()>.01:
            var bank:=clampf(v.normalized().cross(u).y*.80,-1.21,1.21)
            roll[i]=lerpf(roll[i],bank,.38)
    var swap:=here
    here=px
    px=swap
    swap=speed
    speed=vx
    vx=swap

func draw_flock()->void:
    # Render between completed steps, including the bank and wing attitude.
    var alpha:=part/STEP
    feather.set_shader_parameter("flock_seconds",time+part-STEP)
    for i:int in count:
        var v:=vx[i].lerp(speed[i],alpha)
        var angle:=lerpf(old_roll[i],roll[i],alpha)
        var dir:=v.normalized()
        if absf(dir.y)>.999 or dir.length_squared()<.5:dir=Vector3.FORWARD
        var x:=Basis.looking_at(dir,Vector3.UP)*Basis(Vector3.BACK,angle)
        var bias:=phase[i]
        var energy:=clampf(.55+.099*v.y+.22*absf(angle),.04,1.)
        multimesh.set_instance_transform(i,Transform3D(x,here[i]+speed[i]*(part-STEP)))
        multimesh.set_instance_custom_data(i,Color(bias.x,bias.y,absf(angle)*.82,energy))

func population(w:W)->int:
    var local:=float(w.minute%1440)-720.
    var half_day:=w.water.climate.daylight_hours(w.minute)*30.
    var dawn:=smoothstep(-12.,15.,local+half_day)
    var dusk:=local-half_day
    var arrival:=smoothstep(-94.,-19.,dusk)
    var roost:=1.-smoothstep(5.,26.,dusk)
    var midday:=312 if main_roost else 54
    return roundi(lerpf(midday,total,arrival)*dawn*roost)

func sync(w:W,viewer:Vector2,dt:float)->void:
    var near:=viewer.distance_squared_to(Vector2(position.x,position.z))<335.*335.
    if not near:
        hide()
        return
    var n:=population(w)
    var changed:=n!=count or not visible
    if n!=count:populate(n)
    visible=n>0
    if not visible or (dt<=0. and not changed):return
    part+=clampf(dt,0.,.25)
    while part>=STEP:
        step()
        part-=STEP
    draw_flock()

func pack()->Dictionary:
    if count==0:return {}
    return {"time":time,"part":part,"count":count,"here":here.slice(0,count),"speed":speed.slice(0,count),"roll":roll.slice(0,count),"prev":vx.slice(0,count),"bank":old_roll.slice(0,count)}

func restore(raw:Variant)->void:
    hide()
    populate(0)
    part=0.
    time=0.
    if not raw is Dictionary:return
    var d:Dictionary=raw
    if not (d.get("time") is float and d.get("part") is float and d.get("count") is int):return
    if not (d.get("here") is PackedVector3Array and d.get("speed") is PackedVector3Array and d.get("roll") is PackedFloat32Array):return
    if not (d.get("prev") is PackedVector3Array and d.get("bank") is PackedFloat32Array):return
    var u:PackedVector3Array=d.prev
    var b:PackedFloat32Array=d.bank
    var n:int=d.count
    var at:float=d.time
    var dt:float=d.part
    var p:PackedVector3Array=d.here
    var v:PackedVector3Array=d.speed
    var r:PackedFloat32Array=d.roll
    if n<1 or n>total or p.size()!=n or v.size()!=n or r.size()!=n or u.size()!=n or b.size()!=n:return
    if not (at>=0. and at<1.e8 and dt>=0. and dt<STEP):return
    for i:int in n:
        if not p[i].is_finite() or p[i].length()>160. or not v[i].is_finite() or v[i].length()>32. or not absf(r[i])<1.3:return
        if not u[i].is_finite() or u[i].length()>32. or not absf(b[i])<1.3:return
    time=at
    part=dt
    populate(n)
    for i:int in n:
        here[i]=p[i]
        speed[i]=v[i]
        roll[i]=r[i]
        vx[i]=u[i]
        old_roll[i]=b[i]
