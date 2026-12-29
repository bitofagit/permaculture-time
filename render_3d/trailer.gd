extends Node3D
## A light two-wheel timber cart. Draw the load again only when the
## contents change, never on every turn of the tyres.
const H:=preload("res://sim/haul.gd")
const J:=preload("res://render_3d/clothes.gd")
const V:=H.V
var wheels:Array[MeshInstance3D]=[]
var load_mesh:=MeshInstance3D.new()
var last:=PackedInt32Array()
var height:=0.
var vy:=0.
var previous:=Vector2.INF
var shadow_y:=0.

func build()->void:
    var m:=J.new()
    m.rod(Vector3(-.74,.34,0),Vector3(.74,.34,0),.063,"353E3F")
    for j:int in 7:
        m.box(Vector3((j-3)*.166,.471,0),Vector3(.16,.091,1.56),"956131" if j%2 else "AE7846")
    for side:float in [-1.,1.]:
        for j:int in 2:
            m.box(Vector3(.591*side,.581+j*.158,0),Vector3(.053,.14,1.54),"AD763D")
            m.box(Vector3(0,.581+j*.158,.754*side),Vector3(1.22,.141,.054),"8F5731")
        for z:float in [-.73,.0,.73]:
            m.box(Vector3(.602*side,.627,z),Vector3(.086,.447,.084),"385250")
            m.rod(Vector3(.62*side,.746,z),Vector3(.659*side,.746,z),.017,"E4B156")
        m.beam(Vector3(.51*side,.411,-.38),Vector3(0,.413,-H.TONGUE),.087,"363D3B")
        m.box(Vector3(.43*side,.606,.796),Vector3(.178,.095,.044),"DD5836")
        m.box(Vector3(.718*side,.702,0),Vector3(.266,.058,.64),"335750")
        var tyre:=J.new()
        tyre.rod(Vector3.LEFT*.1,Vector3.RIGHT*.1,.33,"252925",16)
        tyre.rod(Vector3.ZERO,Vector3.RIGHT*side*.113,.201,"D6BF88",14)
        for j:int in 6:
            var stud:=Vector3(0,.133,0).rotated(Vector3.RIGHT,TAU*j/6.)
            tyre.rod(stud,stud+Vector3.RIGHT*side*.123,.026,"514A3D",6)
        var wheel:=MeshInstance3D.new()
        wheel.mesh=tyre.bake()
        add_child(wheel)
        wheel.position=Vector3(.735*side,.332,0)
        wheels.append(wheel)
    m.oval(Vector3(0,.422,-H.TONGUE),Vector3(.084,.058,.113),"CCAF6C")
    m.box(Vector3(0,.604,.801),Vector3(.33,.107,.03),"E9C16D")
    var body:=MeshInstance3D.new()
    body.mesh=m.bake()
    add_child(body)
    add_child(load_mesh)

func stack(h:H)->void:
    if last==h.items:return
    last=h.items.duplicate()
    load_mesh.visible=h.total()>0
    if not load_mesh.visible:return
    var m:=J.new()
    var slot:=0
    for kind:int in h.items.size():
        for j:int in h.items[kind]:
            var p:=Vector3((slot%2-.5)*.51,.649+.26*floorf(slot/6.),(floorf(float(slot%6)/2.)-1.)*.46)
            if kind==0:
                for n:int in 3:
                    var q:=p+Vector3((n-1)*.141,.046*float(n%2),0)
                    m.rod(q-Vector3.BACK*.21,q+Vector3.BACK*.21,.081,"623E2C",8)
                    m.rod(q+Vector3.BACK*.21,q+Vector3.BACK*.217,.065,"DAB478",8)
            elif kind==1:
                m.oval(p,Vector3(.23,.17,.188),"81817A",6)
            else:
                m.box(p,Vector3(.452,.212,.413),"C39255")
                for n:int in 4:
                    var veg:=p+Vector3((n%2-.5)*.193,.121,(floorf(n*.5)-.5)*.17)
                    var tint:String=["AD3D26","80A849","EDA446","ABC561","7D4837"][(kind-2)%5]
                    m.oval(veg,Vector3(.104,.101,.099),tint,7)
                    m.rod(veg+Vector3.UP*.07,veg+Vector3.UP*.12,.025,"56733A")
            slot+=1
    load_mesh.mesh=m.bake()

func pose(h:H,p:Vector2,mount:Node3D,dt:float,backwards:bool)->void:
    visible=h.axle.distance_squared_to(p)<170.*170.
    if not visible:return
    stack(h)
    var ground:=V.point(h.axle,V.Banks.rise(h.axle))
    var f:=Vector2.UP.rotated(-h.yaw)
    var side:=f.orthogonal()*.68
    var forward:=V.point(h.axle+f*.68,V.Banks.rise(h.axle+f*.68))
    var rear:=V.point(h.axle-f*.68,V.Banks.rise(h.axle-f*.68))
    var pin:=mount.transform*Vector3(0,.406,H.PIN)
    var reset:=previous.distance_squared_to(h.axle)>12. or not h.hitched or backwards or h.lost
    if reset:
        height=ground.y
        vy=0.
    else:
        vy-=13.*dt
        height+=vy*dt
        if height<ground.y:
            height=ground.y
            vy=maxf(0.,(ground.y-shadow_y)/maxf(.001,dt))
    if h.hitched and previous.distance_squared_to(h.axle)<12.:
        for wheel:MeshInstance3D in wheels:wheel.rotation.x-=(h.axle-previous).dot(f)/.33
    if h.hitched:
        height=clampf(height,pin.y-1.16,pin.y+.26)
    shadow_y=ground.y
    previous=h.axle
    var slope:=atan((forward.y-rear.y)/1.36)
    if h.hitched:slope=asin(clampf((pin.y-height-.412)/H.TONGUE,-.61,.61))
    var bank:=atan((V.point(h.axle-side).y-V.point(h.axle+side).y)/1.36)
    position=Vector3(ground.x,height,ground.z)
    rotation=Vector3(slope,h.yaw,clampf(bank,-.48,.48))
