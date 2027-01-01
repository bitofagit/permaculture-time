extends RefCounted
## Local river residents. The walker and noise affect their decisions.
## No camera state, world random numbers or simulation ticks are consumed.
const V:=preload("res://sim/valley.gd")
const R:=V.Reach
const W:=preload("res://sim/walk.gd")
const J:=preload("res://render_3d/joinery.gd")
const Fowl:=preload("res://render_3d/waterbirds.gd")
const STEP:=1./60.
const NEST:=Vector2(9.78,-97.)
const BACKWATER:=Vector2(9.68,-133.)
const HISTORY:=150
var observer:=Vector2.INF
var time:=0.
var remainder:=0.
var brood_alarm:=0.
var heron_alarm:=0.
var heron_flight:=0.
var fisher_alarm:=0.
var alarm:=0.
var lift:=0.
var bearings:=PackedFloat64Array()
var shoal:=PackedVector2Array()
var velocities:=PackedVector2Array()
var wake:=PackedVector2Array()
var cursor:=0
var escape:=1.
var reach:=0.
var heron_way:=0
var fishing:=0.
var waiting:=3.6
var away:=false
var wings:Array[MeshInstance3D]=[]
var snags:Array[MeshInstance3D]=[]
var legs:Node3D
var neck:Node3D
var skull:Node3D

func reset()->void:
    time=0.
    remainder=0.
    brood_alarm=0.
    heron_alarm=0.
    heron_flight=0.
    fisher_alarm=0.
    alarm=0.
    lift=0.
    escape=1.
    reach=0.
    heron_way=0
    fishing=0.
    waiting=3.6
    away=false
    cursor=0
    bearings=PackedFloat64Array([0.,0.,0.,0.,0.,-.31,-.8])
    shoal.clear()
    velocities.clear()
    wake.resize(HISTORY)
    for i:int in HISTORY:
        wake[i]=Vector2(R.bank_x(-112.),-112.-.8*i*STEP)
    for i:int in 5:
        shoal.append(wake[25*i]+Vector2(.28*sin(i*2.3),0))
        velocities.append(Vector2(0,.8))

func swim(p:Vector2,loud:float)->void:
    var gap:=shoal[0]-p
    if gap.length()<5.+7.*loud:
        if brood_alarm<=0.:
            escape=1. if gap.y>=0. else -1.
            if shoal[0].y> -99.:escape=-1.
            if shoal[0].y< -129.:escape=1.
        brood_alarm=5.+loud*2.
    else:brood_alarm=maxf(0.,brood_alarm-STEP)
    if shoal[0].y> -93.:escape=-1.
    if shoal[0].y< -137.:escape=1.
    var urgency:=smoothstep(0.,2.8,brood_alarm)
    var a:=time*.078+.29*sin(time*.18)
    var z:=-112.+10.6*sin(a)
    var centre:=Vector2(R.bank_x(z)+1.32*sin(time*.32),z)
    var direction:=(centre-shoal[0]).limit_length(1.)
    var flee:=Vector2(.46*signf(gap.x),escape)
    var drift:=.7+.24*cos(time*.52)
    var drive:=(direction*drift).lerp(flee*1.96,urgency)
    for i:int in shoal.size():
        var q:=shoal[i]
        var aim:=drive
        if i:
            # Seek the hen's previous track. Shorten the lag under threat.
            var lag:=roundi(i*(26.-urgency*7.5)+3.*sin(i*4.+time*.83))
            var target:=wake[posmod(cursor-lag,HISTORY)]
            target+=Vector2(.42*sin(i*2.3+time*.78),.19*cos(i+time*.59))
            aim=((target-q)*2.7+drive*.58).limit_length(1.56+urgency*1.15)
            for j:int in shoal.size():
                if j==i:continue
                var d:=q-shoal[j]
                var radius:=.44 if j==0 else .315
                if d.length_squared()<radius*radius:aim+=d.normalized()*(radius-d.length())*6.
        velocities[i]=velocities[i].move_toward(aim,STEP*(2.2+.21*i+urgency*2.))
        q+=velocities[i]*STEP
        q.y=clampf(q.y,-138.,-92.)
        var bank:=R.bank_x(q.y)
        var width:=R.width(q.y)*.56
        q.x=clampf(q.x,bank-width,bank+width)
        shoal[i]=q
        var v:=velocities[i]
        if v.length_squared()>.002:bearings[i]=rotate_toward(bearings[i],atan2(v.x,v.y),STEP*4.)
    cursor=(cursor+1)%HISTORY
    wake[cursor]=shoal[0]

static func flight(i:int,t:float)->Vector3:
    # The kite climbs in a thermal while three lapwings wheel above the Ings.
    if i==0:
        var angle:=.223*t+.33*sin(.19*t)
        return Vector3(-40.+27.*cos(angle)+6.*sin(t*.09),32.+4.3*sin(t*.145),-30.+19.*sin(angle)+8.*sin(.17*t))
    var a:=.41*t+.19*sin(.51*t)+.34*i
    var phase:=.67*t+2.1*i
    return Vector3(-29.+(10.+i)*cos(a)+4.5*sin(.27*t),5.45+.96*sin(phase)+1.56*sin(t*.33),-109.+(18.-i)*sin(a)+1.38*cos(phase))

static func perch(other:bool)->Vector3:
    var z:=-89.2 if other else -121.7
    var side:=1. if other else -1.
    return Vector3(R.bank_x(z)+side*R.width(z)*.72,R.water(z)+1.21,z)

func fishing_spot()->Vector3:
    var a:=perch(away)
    var b:=perch(not away)
    var u:=smoothstep(0.,1.,fishing)
    var z:=lerpf(a.z,b.z,u)
    var x:=lerpf(a.x-R.bank_x(a.z),b.x-R.bank_x(b.z),u)
    var dip:=smoothstep(0.,.4,u)*(1.-smoothstep(.41,.6,u))
    return Vector3(R.bank_x(z)+x,R.water(z)+1.21-.97*dip,z)

func respond(p:Vector2,loud:float)->void:
    alarm=maxf(0.,alarm-STEP)
    if p.distance_squared_to(Vector2(-29.,-109.))<45.*45.:
        var leader:=flight(2,time)
        if p.distance_to(Vector2(leader.x,leader.z))<8.+12.*loud:alarm=7.
    lift=move_toward(lift,smoothstep(0.,5.,alarm),STEP*.61)
    fisher_alarm=maxf(0.,fisher_alarm-STEP)
    var disturbed:=false
    if p.distance_squared_to(Vector2(8.,-106.))<30.*30.:
        var k:=fishing_spot()
        disturbed=p.distance_to(Vector2(k.x,k.z))<3.2+6.*loud
        if disturbed:fisher_alarm=3.
    waiting-=STEP
    if waiting<=0. or disturbed or fishing>0.:
        fishing+=STEP*(.35 if fisher_alarm>0. else .28)
        if fishing>=1.:
            fishing=0.
            away=not away
            waiting=4.5+2.3*cos(time*.7)
    # A slow takeoff, one long flight, then wait in the other shallows.
    # An observer staying near its original fishing spot delays the return.
    var at_home:=p.distance_to(NEST)<6.+8.*loud
    var at_pool:=p.distance_to(BACKWATER)<6.+8.*loud
    heron_alarm=maxf(0.,heron_alarm-STEP)
    if at_home:heron_alarm=12.+loud*3.
    if heron_way==0:
        if reach==0. and at_home:heron_way=1
        elif reach==1. and (at_pool or heron_alarm==0.):heron_way=-1
    if heron_way!=0:
        heron_flight=minf(1.,heron_flight+STEP/5.2)
        var u:=smoothstep(0.,1.,heron_flight)
        reach=u if heron_way==1 else 1.-u
        if heron_flight==1.:
            heron_flight=0.
            heron_way=0

    var direction:=perch(not away)-perch(away)
    bearings[5]=rotate_toward(bearings[5],atan2(direction.x,direction.z),STEP*5.5)
    var bearing:=-.8+.11*sin(time*.91)
    if heron_way!=0:bearing=atan2(BACKWATER.x-NEST.x,BACKWATER.y-NEST.y)+(PI if heron_way<0 else 0.)
    bearings[6]=rotate_toward(bearings[6],bearing,STEP*3.)

func joint(parent:Node3D,make:Callable,anchor:Vector3,base:=Vector3.ZERO)->Node3D:
    var pivot:=Node3D.new()
    var geometry:=J.new()
    make.call(geometry)
    var part:=MeshInstance3D.new()
    part.mesh=geometry.bake()
    part.position=-anchor
    pivot.position=anchor-base
    parent.add_child(pivot)
    pivot.add_child(part)
    return pivot

func details(heron:MeshInstance3D)->void:
    var shoulder:=Vector3(0,.612,.168)
    legs=joint(heron,Fowl.heron_legs,Vector3(0,.503,.02))
    neck=joint(heron,Fowl.heron_neck,shoulder)
    skull=joint(neck,Fowl.heron_head,Vector3(0,.992,.078),shoulder)
    for i:int in 2:
        var side:=1. if i==0 else -1.
        var wing:=MeshInstance3D.new()
        var st:=SurfaceTool.new()
        st.begin(Mesh.PRIMITIVE_TRIANGLES)
        var tip:=Vector3(1.04,0,-.27)
        var wrist:=Vector3(.49,.14,.155)
        var tail:=Vector3(.57,.07,-.338)
        var root:=Vector3(.02,0,-.26)
        for v:Vector3 in [Vector3(0,0,.14),wrist,root,root,wrist,tail,wrist,tip,tail]:
            wing_vertex(st,v,side)
        for feather:int in 6:
            var u:=float(feather)/6.
            var edge:=tip.lerp(tail,u)
            var end:=edge+Vector3(.114-u*.058,-.019,-.05-.047*u)
            for v:Vector3 in [wrist,end,tip.lerp(tail,u+.18)]:wing_vertex(st,v,side)
        st.generate_normals()
        wing.mesh=st.commit()
        var plumage:=StandardMaterial3D.new()
        plumage.cull_mode=BaseMaterial3D.CULL_DISABLED
        plumage.vertex_color_use_as_albedo=true
        wing.material_override=plumage
        wing.position.y=.602
        heron.add_child(wing)
        wings.append(wing)
        var snag:=MeshInstance3D.new()
        var stump:=CylinderMesh.new()
        stump.height=2.76
        stump.top_radius=.055
        stump.bottom_radius=.115
        stump.radial_segments=6
        snag.mesh=stump
        var bark:=StandardMaterial3D.new()
        bark.albedo_color=Color("735440")
        snag.material_override=bark
        snag.position=perch(i==1)-Vector3.UP*1.44
        if heron.get_parent()!=null:heron.get_parent().add_child(snag)
        else:heron.add_child(snag)
        snags.append(snag)

static func wing_vertex(st:SurfaceTool,v:Vector3,side:float)->void:
    st.set_color(Color("313b4a" if v.x>.7 else "899aa7").srgb_to_linear())
    st.add_vertex(Vector3(v.x*side,v.y,v.z))

func sync(w:W,ducks:Array[MeshInstance3D],sky:Array[MeshInstance3D],heron:MeshInstance3D,dt:float,noise:float)->void:
    if shoal.is_empty():reset()
    if wings.is_empty():details(heron)
    remainder+=clampf(dt,0.,1.)
    var ticks:=floori(remainder/STEP+.000001)
    remainder-=ticks*STEP
    var loud:=clampf(noise,0.,1.)
    var viewer:=observer if observer.is_finite() else w.player
    for tick:int in ticks:
        time+=STEP
        swim(viewer,loud)
        respond(viewer,loud)
    for i:int in ducks.size():
        var q:=shoal[i]
        var v:=velocities[i]
        var beat:=time*(4.+.39*i)+2.*i
        var duck:=ducks[i]
        duck.position=Vector3(q.x,R.water(q.y)+.012+.011*sin(beat),q.y)
        duck.rotation.y=bearings[i]
        duck.rotation.z=.048*cos(beat)
        duck.rotation.x=.036*sin(beat)+.38*maxf(0.,sin(.75*time+i*1.81))**8*(1.-smoothstep(.1,.44,v.length()))
    for i:int in 4:
        var b:=sky[i]
        var q:=flight(i,time)
        var ahead:=flight(i,time+.125)-q
        var before:=q-flight(i,time-.125)
        var turn:=Vector2(before.x,before.z).angle_to(Vector2(ahead.x,ahead.z))
        b.position=q+Vector3.UP*(lift*(3.85+i*.53) if i else 0.)
        b.rotation=Vector3(-atan2(ahead.y,Vector2(ahead.x,ahead.z).length()),atan2(ahead.x,ahead.z),clampf(turn*5.,-.52,.52))
    var fisher:=sky[4]
    fisher.position=fishing_spot()
    fisher.rotation.y=bearings[5]
    fisher.rotation.z=.16*sin(TAU*fishing)
    var path:=NEST.lerp(BACKWATER,reach)
    var rise:=sin(PI*heron_flight)
    var foot:=Vector3(path.x,R.water(path.y)-.12,path.y)
    if rise<.18:
        var shore:=maxf(foot.y,V.height(path.x,path.y))
        foot.y=lerpf(shore,foot.y,smoothstep(0.,.18,rise))
    heron.position=foot+Vector3.UP*rise*5.36
    heron.rotation.y=bearings[6]
    # Sweep the legs behind the body and fold the neck. The bill stays level.
    var tuck:=smoothstep(.015,.52,rise)
    var fish:=maxf(0.,sin(time*.53))**10*(1.-tuck)
    legs.rotation.x=1.46*tuck
    neck.rotation.x=1.32*tuck+.58*fish
    skull.rotation.x=-neck.rotation.x+.76*fish+.044*cos(time*2.1)
    heron.rotation.x=-.054*tuck+.045*fish
    for i:int in wings.size():
        wings[i].visible=rise>.01
        wings[i].scale.x=clampf(rise*5.,.001,1.)
        wings[i].rotation.z=(.15+.68*cos(time*14.))*(1. if i==0 else -1.)

# The history is part of the family. A reload during a turn must keep
# the rear duckling following the bend the hen rounded two seconds ago.
func pack()->PackedFloat64Array:
    if shoal.is_empty():return PackedFloat64Array()
    var a:=PackedFloat64Array([1.,time,remainder,brood_alarm,heron_alarm,heron_flight,
        fisher_alarm,alarm,lift,cursor,escape,reach,heron_way,fishing,waiting,int(away)])
    a.append_array(bearings)
    for i:int in 5:
        a.append(shoal[i].x)
        a.append(shoal[i].y)
        a.append(velocities[i].x)
        a.append(velocities[i].y)
    for q:Vector2 in wake:
        a.append(q.x)
        a.append(q.y)
    return a

static func on_beck(x:float,z:float)->bool:
    return z>=-138. and z<=-92. and absf(x-R.bank_x(z))<=R.width(z)*.57

static func valid(a:PackedFloat64Array)->bool:
    if a.size()!=43+HISTORY*2 or a[0]!=1.:return false
    for n:float in a:
        if not is_finite(n):return false
    if a[1]<0. or a[1]>1.e10 or absf(a[2])>STEP:return false
    for i:int in [3,4,6,7]:
        if a[i]<0. or a[i]>15.:return false
    for i:int in [5,8,11,13]:
        if a[i]<0. or a[i]>1.:return false
    if a[9]<0. or a[9]>=HISTORY or a[9]!=floorf(a[9]):return false
    if absf(a[10])!=1. or a[12] not in [-1.,0.,1.] or a[15] not in [0.,1.] or absf(a[14])>12.:return false
    if a[12]==0. and (a[5]!=0. or a[11] not in [0.,1.]):return false
    for i:int in range(16,23):
        if absf(a[i])>1.e8:return false
    for i:int in range(23,43,4):
        if not on_beck(a[i],a[i+1]) or absf(a[i+2])>9. or absf(a[i+3])>9.:return false
    for i:int in range(43,a.size(),2):
        if not on_beck(a[i],a[i+1]):return false
    return true

func restore(a:PackedFloat64Array)->void:
    reset()
    if not valid(a):return
    time=a[1]
    remainder=a[2]
    brood_alarm=a[3]
    heron_alarm=a[4]
    heron_flight=a[5]
    fisher_alarm=a[6]
    alarm=a[7]
    lift=a[8]
    cursor=int(a[9])
    escape=a[10]
    reach=a[11]
    heron_way=int(a[12])
    fishing=a[13]
    waiting=a[14]
    away=a[15]==1.
    bearings=a.slice(16,23)
    for i:int in 5:
        var at:=23+4*i
        shoal[i]=Vector2(a[at],a[at+1])
        velocities[i]=Vector2(a[at+2],a[at+3])
    for i:int in HISTORY:wake[i]=Vector2(a[43+2*i],a[44+2*i])
