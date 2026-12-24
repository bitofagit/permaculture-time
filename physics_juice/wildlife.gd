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

func bird(t:float,beat:float,i:int) -> void:
    var angle:=t*.29+i*.21
    var p:=Vector3(19.*sin(angle)-2.,18.+i*1.24+2.*sin(angle*3.+i),-5.-14.*cos(angle)+2.*i)
    var v:=Vector3(19.*cos(angle),6.*cos(angle*3.+i),14.*sin(angle)).normalized()
    var side:=v.cross(Vector3.UP).normalized()
    var flap:=.4*sin(17.*beat+i)*smoothstep(-.42,.4,sin(t*1.91+i))
    var dark:=Color("283c47")
    var up:=Vector3.UP
    var bank:=cos(angle*2.3+i)*.29
    for s:float in [-1.,1.]:
        var along:=side*s
        var wrist:=p+along*.23+up*(.058+flap*.36+bank*s*.3)
        var tip:=p+along*.58-v*.21+up*(flap+bank*s*.5)
        triangle(p+v*.18,wrist,p-v*.16,dark)
        triangle(wrist,p-v*.10,tip,dark)
        triangle(p+v*.23,p-v*.22+along*.087,p-v*.14,dark)
        triangle(p,p-v*.4+along*.15,p-v*.24,dark)

func butterflies(t:float,beat:float,eye:Vector3,g:Garden) -> void:
    # A small number of representatives, independent of frame rate and
    # the ledger. Let the first few insects seek actual flowering beds.
    var flowers:=PackedInt32Array()
    var month:=g.Season.month(g.web.today[0]*1440)
    for i:int in g.sites.size():
        if g.Web.flowers(g.card(i).id,g.stage(i),month):flowers.append(i)
    var count:=clampi(ceili(g.web.today[g.Web.POLLEN]*.16),0,14)
    for i:int in count:
        var a:=t+i*2.46
        var pivot:=V.TREE if i<7 else Vector2(-4,17)
        var q:=pivot+Vector2(2.8*cos(.7*a)+cos(i*3.),2.2*sin(1.32*a))
        var p:=V.point(q,1.13+.28*sin(a*3.2))
        if i<flowers.size():
            var index:=flowers[i]
            var height:=clampf(g.card(index).height*.68,.32,2.2)
            p=V.point(g.sites[index]+Vector2(.42*cos(a),.35*sin(a*1.65)),height+.15*sin(a*3.2))
        if p.distance_squared_to(eye)<.36:continue
        var up:=Vector3.UP*cos(24.*(beat+i*2.46))
        for s:float in [-1.,1.]:
            var side:=(up+Vector3(s,.22,.05)).normalized()
            var tip:=p+side*.122
            triangle(p,tip+Vector3(0,0,-.066),tip+Vector3(0,.012,.065),Color("ffba41") if i%2 else Color("fff3c2"))
            triangle(p,tip+Vector3(0,0,.035),p+Vector3(0,0,.076),Color("f77333") if i%2 else Color("ffd485"))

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

func sync(motion:Motion,rain:float,lift:float,eye:Vector3,g:Garden,sun:float) -> void:
    for i:int in grazing.size():graze(motion.activity,i)
    var t:=motion.weather
    var chimney:=V.point(V.BARN,8.)+Vector3(-2.7,0.,-1.5)
    for i:int in cloudlets.size():
        var age:=fposmod(t*.26+i*.091,1.)
        cloudlets[i].position=chimney+Vector3(3.*age*age+.22*age*sin(3.*t-i),age*4.1,-age*.67)
        cloudlets[i].scale=Vector3.ONE*(.19+.98*age)*(1.-smoothstep(.52,1.,age))+.001*Vector3.ONE
    wings.visible=lift<.55
    if not wings.visible:return
    shapes.clear_surfaces()
    shapes.surface_begin(Mesh.PRIMITIVE_TRIANGLES,plumage)
    for i:int in (1+floori(g.web.today[g.Web.BIRD]/16.)):bird(motion.activity,motion.flaps,i)
    if sun>0. and rain<.33:butterflies(motion.activity,motion.flaps,eye,g)
    shapes.surface_end()
