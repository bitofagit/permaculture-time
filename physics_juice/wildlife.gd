class_name FellWildlife
extends Node3D
## Cosmetic movement is derived from the walk clock. It never advances the field.
const V:=preload("res://sim/valley.gd")
const Grove:=preload("res://render_3d/orchard.gd")
var shapes:=ImmediateMesh.new()
var plumage:=StandardMaterial3D.new()
var wings:=MeshInstance3D.new()
var grazers:Array[Transform3D]=[]
var cloudlets:Array[MeshInstance3D]=[]
var grazing: Array[Node3D]=[]

func setup(grove:Grove) -> void:
    grazing=grove.flocks
    for sheep:Node3D in grazing:grazers.append(sheep.transform)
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

func bird(t:float,i:int) -> void:
    var angle:=t*.29+i*.21
    var p:=Vector3(19.*sin(angle)-2.,18.+i*1.24+2.*sin(angle*3.+i),-5.-14.*cos(angle)+2.*i)
    var v:=Vector3(19.*cos(angle),6.*cos(angle*3.+i),14.*sin(angle)).normalized()
    var side:=v.cross(Vector3.UP).normalized()
    var flap:=.4*sin(17.*t+i)*smoothstep(-.42,.4,sin(t*1.91+i))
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

func butterflies(t:float,eye:Vector3) -> void:
    for i:int in 14:
        var a:=t+i*2.46
        var pivot:=V.TREE if i<7 else Vector2(-4,17)
        var q:=pivot+Vector2(2.8*cos(.7*a)+cos(i*3.),2.2*sin(1.32*a))
        var p:=V.point(q,1.13+.28*sin(a*3.2))
        if p.distance_squared_to(eye)<.36:continue
        var up:=Vector3.UP*cos(24.*a)
        for s:float in [-1.,1.]:
            var side:=(up+Vector3(s,.22,.05)).normalized()
            var tip:=p+side*.122
            triangle(p,tip+Vector3(0,0,-.066),tip+Vector3(0,.012,.065),Color("ffba41") if i%2 else Color("fff3c2"))
            triangle(p,tip+Vector3(0,0,.035),p+Vector3(0,0,.076),Color("f77333") if i%2 else Color("ffd485"))

func sync(t:float,rain:float,lift:float,eye:Vector3) -> void:
    for i:int in grazing.size():
        var tr:=grazers[i]
        var slow:=cos(.41*t+i*3.)*.5+.5
        var bend:=smoothstep(.14,.77,slow)*.23
        tr.basis=tr.basis.rotated(Vector3.UP,.32*sin(t*.56+2.*i))
        tr.basis=tr.basis.rotated(tr.basis.x.normalized(),-bend)
        tr.origin.y+=sin(1.93*t+i)*.012
        grazing[i].transform=tr
    var chimney:=V.point(V.BARN,8.)+Vector3(-2.7,0.,-1.5)
    for i:int in cloudlets.size():
        var age:=fmod(t*.26+i*.091,1.)
        cloudlets[i].position=chimney+Vector3(3.*age*age+.22*age*sin(3.*t-i),age*4.1,-age*.67)
        cloudlets[i].scale=Vector3.ONE*(.19+.98*age)*(1.-smoothstep(.52,1.,age))+.001*Vector3.ONE
    wings.visible=lift<.55
    if not wings.visible:return
    shapes.clear_surfaces()
    shapes.surface_begin(Mesh.PRIMITIVE_TRIANGLES,plumage)
    for i:int in 4:bird(t,i)
    if rain<.33:butterflies(t,eye)
    shapes.surface_end()
