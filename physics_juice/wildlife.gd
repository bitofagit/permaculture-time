class_name FellWildlife
extends Node3D
## Grazing, flight and smoke are independent of player input and the farm ledger.
const Garden:=preload("res://sim/garden.gd")
const Motion:=preload("res://render_3d/farm_motion.gd")
const V:=preload("res://sim/valley.gd")
const Grove:=preload("res://render_3d/orchard.gd")
var herding:=0.
var shapes:=ImmediateMesh.new()
var plumage:=StandardMaterial3D.new()
var wings:=MeshInstance3D.new()
var grazers:Array[Transform3D]=[]
var cloudlets:Array[MeshInstance3D]=[]
var heads:Array[Node3D]=[]
var hooves:Array[Node3D]=[]
var tails:Array[Node3D]=[]
var grazing:Array[Node3D]=[]

func setup(grove:Grove) -> void:
    grazing=grove.flocks
    for sheep:Node3D in grazing:
        grazers.append(sheep.transform)
        heads.append(sheep.find_child("Head",true,false) as Node3D)
        tails.append(sheep.find_child("Tail",true,false) as Node3D)
        for leg:int in 4:
            hooves.append(sheep.find_child("Hoof"+str(leg),true,false) as Node3D)
    plumage.vertex_color_use_as_albedo=true
    plumage.cull_mode=BaseMaterial3D.CULL_DISABLED
    plumage.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    wings.mesh=shapes
    add_child(wings)
    var puff:=SphereMesh.new()
    puff.radial_segments=8
    puff.rings=4
    var mat:=StandardMaterial3D.new()
    mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    mat.albedo_color=Color(.81,.85,.81,.29)
    puff.material=mat
    for i:int in 11:
        var n:=MeshInstance3D.new()
        n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        n.mesh=puff
        add_child(n)
        cloudlets.append(n)

func triangle(a:Vector3,b:Vector3,c:Vector3,colour:Color) -> void:
    shapes.surface_set_color(colour.srgb_to_linear())
    shapes.surface_add_vertex(a)
    shapes.surface_add_vertex(b)
    shapes.surface_add_vertex(c)

# Census changes redirect existing individuals to the orchard or to a
# sheltered perch. Positions never depend on the index of a plant or on
# where the player has pointed the camera.
class Flier:
    var p:=Vector3.ZERO
    var velocity:=Vector3.ZERO
    var home:=Vector3.ZERO
    var heading:=0.
    var bank:=0.
    var rest:=0.
    var shelter:=false
    var flower:=Vector2.INF
    var visit:=0.
    var wander:=0.
    var trips:=0

const FLOCK:=7
const BROOD:=14
var birds:Array[Flier]=[]
var insects:Array[Flier]=[]
var live_dt:=0.
var wing_time:=0.
var blooms:Dictionary[Vector2,Vector3]={}
var flowers:Array[Vector2]=[]

func reset_wings()->void:
    birds.clear()
    insects.clear()
    blooms.clear()
    flowers.clear()
    wing_time=0.

const FIELDS:=16

func pack_wings()->PackedFloat64Array:
    if birds.is_empty():return PackedFloat64Array()
    var fields:=PackedFloat64Array([wing_time])
    for b:Flier in birds+insects:
        var visiting:=b.flower.is_finite()
        fields.append_array(PackedFloat64Array([b.p.x,b.p.y,b.p.z,
            b.velocity.x,b.velocity.y,b.velocity.z,b.heading,b.bank,b.rest,
            int(b.shelter),int(visiting),b.flower.x if visiting else 0.,
            b.flower.y if visiting else 0.,b.visit,b.wander,b.trips]))
    return fields

func restore_wings(raw:Variant)->void:
    reset_wings()
    if not raw is PackedFloat64Array:return
    var d:PackedFloat64Array=raw
    if d.size()!=1+FIELDS*(FLOCK+BROOD):return
    for value:float in d:
        if not is_finite(value) or absf(value)>1.e8:return
    for i:int in range(1,d.size(),FIELDS):
        if Vector3(d[i],d[i+1],d[i+2]).length_squared()>200.*200.:return
        if Vector3(d[i+3],d[i+4],d[i+5]).length_squared()>100.:return
        if d[i+8]<0. or d[i+8]>1. or d[i+15]<0.:return
    wing_time=d[0]
    first_flight(0,0,0.,0.)
    var start:=1
    for b:Flier in birds+insects:
        b.p=Vector3(d[start],d[start+1],d[start+2])
        b.velocity=Vector3(d[start+3],d[start+4],d[start+5])
        b.heading=d[start+6]
        b.bank=d[start+7]
        b.rest=d[start+8]
        b.shelter=d[start+9]>0.
        if d[start+10]>0.:b.flower=Vector2(d[start+11],d[start+12])
        b.visit=d[start+13]
        b.wander=d[start+14]
        b.trips=int(d[start+15])
        start+=FIELDS

func patrol(i:int)->Vector3:
    # A shared moving centre with a loose echelon. Slow changes in spacing
    # allow each flier to slip ahead and coast back without intersecting.
    var a:=.265*wing_time-i*.157+.095*sin(wing_time*.45+i)
    var r:=18.+sin(.33*wing_time+i*.83)*1.54
    var x:=-2.+r*sin(a)+2.5*sin(.117*wing_time)
    var z:=1.-15.*cos(a)+2.*cos(wing_time*.18+i*.64)
    return Vector3(x,20.+.67*i+1.17*sin(a*2.4+i*.64),z)

func verge(i:int)->Vector3:
    var a:=wing_time+i*2.46
    var root:=V.TREE if i<7 else V.MINT
    var d:=Vector2(2.16*cos(a*.41)+.61*cos(i*3.),1.73*sin(a*.73))
    return V.point(root+d,1.1+.26*sin(a*2.1))

func first_flight(flock:int,brood:int,rain:float,sun:float)->void:
    for i:int in FLOCK:
        var b:=Flier.new()
        var q:=V.TREE if i%2 else V.FIRS[(i>>1)%2]
        b.home=V.point(q,4.12+.44*(i%3))+Vector3(.94*cos(2.4*i),0.,.94*sin(2.4*i))
        b.shelter=i>=flock or sun<-.07 or rain>.78
        b.p=b.home if b.shelter else patrol(i)
        b.rest=1. if b.shelter else 0.
        b.heading=PI*.5+.157*i
        birds.append(b)
    for i:int in BROOD:
        var b:=Flier.new()
        var q:=(V.NETTLE if i%2 else V.MINT)+Vector2.from_angle(i*2.4)*(.17+.04*(i%6))
        b.home=V.point(q,.082+.029*(i%4))
        b.shelter=i>=brood or sun<=0. or rain>=.33
        b.p=b.home if b.shelter else verge(i)
        b.rest=1. if b.shelter else 0.
        b.heading=i*2.4
        b.wander=i*.23
        insects.append(b)

func collect_flowers(g:Garden)->void:
    blooms.clear()
    flowers.clear()
    var month:=g.Season.month(g.web.today[g.Web.DAY]*1440)
    for i:int in g.sites.size():
        var crop:=g.card(i)
        if not g.Web.flowers(crop.id,g.stage(i),month):continue
        var q:=g.sites[i]
        blooms[q]=V.point(q,clampf(crop.height*.68,.18,2.24))
        flowers.append(q)

func steer(b:Flier,goal:Vector3,land:bool,swift:bool,dt:float)->void:
    var change:=goal-b.p
    var max_speed:=9.4 if swift else 2.18
    var desired:=(change*(2.4 if swift else 3.15)).limit_length(max_speed)
    if not swift and change.length_squared()>.12:
        var next:=b.p+desired*.21
        var lift:=V.height(next.x,next.z)+.31-b.p.y
        if lift>0.:
            desired.y=maxf(desired.y,lift*4.8)
            desired=desired.limit_length(max_speed)
    var response:=4.9 if swift else 8.1
    b.velocity=b.velocity.lerp(desired,1.-exp(-response*dt))
    b.p+=b.velocity*dt
    var drift:=Vector2(b.velocity.x,b.velocity.z)
    var turn:=0.
    if drift.length_squared()>.001:
        var angle:=atan2(drift.x,drift.y)
        turn=angle_difference(b.heading,angle)
        b.heading=rotate_toward(b.heading,angle,dt*(4.6 if swift else 9.))
    b.bank=lerpf(b.bank,clampf(turn*1.2,-.5,.5),1.-exp(-4.*dt))
    var folded:=1.-smoothstep(.026,.31 if swift else .14,change.length()) if land else 0.
    b.rest=move_toward(b.rest,folded,dt*(3.8 if swift else 6.))

func approach(b:Flier,i:int,dt:float)->void:
    if b.shelter:
        b.flower=Vector2.INF
        b.visit=0.
        steer(b,b.home,true,false,dt)
        return
    b.wander=maxf(0.,b.wander-dt)
    if not blooms.has(b.flower):
        b.flower=Vector2.INF
        if b.wander<=0. and not flowers.is_empty():
            b.flower=flowers[(b.trips+i)%flowers.size()]
            b.visit=1.4+.54*((b.trips+i)%5)
            b.trips+=1
    var perched:=blooms.has(b.flower)
    var goal:=verge(i)
    if perched:
        goal=blooms[b.flower]
        var side:=Vector2.from_angle(i*2.4+b.trips)*(.064+.036*(i%5))
        goal+=Vector3(side.x,.028*(i%3),side.y)
        if b.rest>.91:
            b.visit-=dt
            if b.visit<=0.:
                b.flower=Vector2.INF
                b.wander=2.75+.72*((i+b.trips)%4)
    # Flutter dies away at contact. En route allow enough height to cross
    # the changing slope, even when a new plant is on the far bank.
    var d:=b.p.distance_to(goal)
    var gain:=smoothstep(.12,.86,d)
    var a:=wing_time*3.8+i*2.46
    goal+=gain*Vector3(.18*cos(a),.16*sin(1.31*a),.19*sin(a))
    if gain>.01:
        goal.y=maxf(goal.y,V.height(b.p.x,b.p.z)+gain*.69)
    steer(b,goal,perched,false,dt)

func update_wings(g:Garden,rain:float,sun:float)->void:
    var flock:=clampi(1+floori(g.web.today[g.Web.BIRD]/16.),1,FLOCK)
    var brood:=clampi(ceili(g.web.today[g.Web.POLLEN]*.16),0,BROOD)
    if birds.is_empty():first_flight(flock,brood,rain,sun)
    if live_dt<=0.:return
    collect_flowers(g)
    # Small substeps keep the same steering response on fast and slow Macs.
    var steps:=maxi(1,ceili(live_dt*60.))
    var dt:=live_dt/steps
    for j:int in steps:
        wing_time+=dt
        for i:int in birds.size():
            var b:=birds[i]
            var dusk:=-.095+.011*i
            if i>=flock or sun<dusk or rain>.82-.037*i:b.shelter=true
            elif sun>dusk+.032 and rain<.73-.037*i:b.shelter=false
            steer(b,b.home if b.shelter else patrol(i),b.shelter,true,dt)
        for i:int in insects.size():
            var b:=insects[i]
            var dawn:=.007*(i%5)
            if i>=brood or sun<=dawn or rain>.32-.009*(i%6):b.shelter=true
            elif sun>dawn+.024 and rain<.25-.009*(i%6):b.shelter=false
            approach(b,i,dt)

func bird(i:int)->void:
    var b:=birds[i]
    var p:=b.p
    var air:=1.-b.rest
    var v:=Vector3(sin(b.heading),clampf(b.velocity.y*.077,-.4,.4),cos(b.heading)).normalized()
    var side:=v.cross(Vector3.UP).normalized()
    var flap:=.4*sin(17.*wing_time+i)*smoothstep(-.42,.4,sin(wing_time*1.91+i))
    var dark:=Color("283c47")
    var up:=Vector3.UP
    var bank:=b.bank+cos(wing_time*.67+i)*.15
    for s:float in [-1.,1.]:
        var along:=side*s
        var wrist:=p+along*(.075+.155*air)+up*(.058+air*(flap*.36+bank*s*.3))
        var tip:=p+along*(.062+.518*air)-v*.21+up*air*(flap+bank*s*.5)
        triangle(p+v*.18,wrist,p-v*.16,dark)
        triangle(wrist,p-v*.10,tip,dark)
        triangle(p+v*.23,p-v*.22+along*.087,p-v*.14,dark)
        triangle(p,p-v*.4+along*(.048+.102*air),p-v*.24,dark)

func butterfly(i:int)->void:
    var b:=insects[i]
    var p:=b.p
    var a:=wing_time+i*2.46
    var v:=Vector3(sin(b.heading),0.,cos(b.heading))
    var across:=v.cross(Vector3.UP)
    var beat:=lerpf(.39+.83*cos(24.*a),1.26+.096*sin(a*2.13),b.rest)
    var top:=Color("ffba41") if i%2 else Color("fff3c2")
    var low:=Color("f77333") if i%2 else Color("ffd485")
    for s:float in [-1.,1.]:
        var side:=across*s*cos(beat)+Vector3.UP*sin(beat)
        var edge:=p+side*.115
        triangle(p,edge-v*.066,edge+Vector3.UP*.012+v*.065,top)
        triangle(p,edge+v*.035,p+v*.076,low)
        triangle(edge-v*.062,edge+v*.063,edge+side*.017,Color("573627"))

func graze(t:float,i:int) -> void:
    # Walk a short arc, stop and crop the grass. Stagger starts and stride
    # lengths so the flock never marches in step. Keep the feet on the fell.
    var time:=t*(.92+.04*(i%5))+i*2.71
    var cycle:=floorf(time/7.)
    var at:=fposmod(time,7.)
    var step:=smoothstep(.2,2.6,at)
    var walking:=sin(step*PI)
    var bend:=smoothstep(2.2,3.6,at)*(1.-smoothstep(5.9,6.9,at))
    var turn:=(cycle+step)*(.94+.08*(i%3))
    var home:=grazers[i]
    var basis:=home.basis*Basis(Vector3.UP,turn)
    var centre:=home.origin+basis.x*.82
    if i>3 and herding>0.:
        var pen:=Vector3(17.+cos(i*2.4)*2.6,0.,-4.+sin(i*2.4)*2.6)
        centre=centre.lerp(pen,herding)
    centre.y=V.height(centre.x,centre.z)
    var back:=basis.z*.36
    var side:=basis.x*.26
    back.y=V.height(centre.x+back.x,centre.z+back.z)-centre.y
    side.y=V.height(centre.x+side.x,centre.z+side.z)-centre.y
    var up:=back.cross(side).normalized()
    var aligned:=Basis(up.cross(back).normalized(),up,back.normalized())*basis.x.length()
    var phase:=step*TAU*1.5
    grazing[i].transform=Transform3D(aligned,centre+up*(.026*walking*absf(sin(phase))))
    heads[i].rotation=Vector3(.04-bend*(1.45+.066*sin(6.*time)),.25*sin(time*1.24),.035*sin(time*3.))
    tails[i].rotation.z=.51*sin(time*9.)*smoothstep(.58,.91,sin(time*1.73))
    for leg:int in 4:
        var sign_leg:=1. if leg==0 or leg==3 else -1.
        hooves[i*4+leg].rotation.x=sign_leg*walking*.34*cos(phase)

func sync(motion:Motion,rain:float,_lift:float,_eye:Vector3,g:Garden,sun:float) -> void:
    for i:int in grazing.size():graze(motion.activity,i)
    var t:=motion.weather
    var chimney:=V.point(V.BARN,8.)+Vector3(-2.7,0.,-1.5)
    for i:int in cloudlets.size():
        var age:=fposmod(t*.26+i*.091,1.)
        cloudlets[i].position=chimney+Vector3(3.*age*age+.22*age*sin(3.*t-i),age*4.1,-age*.67)
        cloudlets[i].scale=Vector3.ONE*(.19+.98*age)*(1.-smoothstep(.52,1.,age))+.001*Vector3.ONE
    update_wings(g,rain,sun)
    shapes.clear_surfaces()
    shapes.surface_begin(Mesh.PRIMITIVE_TRIANGLES,plumage)
    for i:int in birds.size():bird(i)
    for i:int in insects.size():butterfly(i)
    shapes.surface_end()
