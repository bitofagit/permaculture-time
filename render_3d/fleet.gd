extends Node3D
## A single built model for each ride, shared between parked and active.
## Local forward is -Z. Tyre rotation uses signed distance / radius.
const I:=preload("res://sim/ings.gd")
const J:=preload("res://render_3d/joinery.gd")
const Iron:=preload("res://render_3d/valley_iron.gd")
const Animals:=preload("res://render_3d/stock_animal.gd")
const Walker:=preload("res://render_3d/walker.gd")
const POS:Array[Vector3]=[Vector3(0,.67,.06),Vector3(0,.22,.18),Vector3(0,1.31,-.98),Vector3(0,.39,.72)]
var mounts:Array[Node3D]=[]
var wheels:Array[Array]=[[],[],[],[]]
var radii:Array[Array]=[[],[],[],[]]
var cob:=Animals.new()
var reel:MeshInstance3D
var front:Node3D
var drill:Node3D
var phase:=0.
var rig:Node3D

func part(host:Node3D,m:J,offset:=Vector3.ZERO)->MeshInstance3D:
    var item:=MeshInstance3D.new()
    item.mesh=m.bake()
    item.position=offset
    host.add_child(item)
    return item

func build()->void:
    for title:String in I.NAMES:
        var n:=Node3D.new()
        add_child(n)
        n.name=title
        mounts.append(n)
    mounts[0].add_child(cob)
    cob.make(Animals.P.HORSE,0)
    cob.scale=Vector3(1.64,1.53,1.9)
    cob.rotation.y=PI
    var saddle:=J.new()
    saddle.box(Vector3(0,1.38,.025),Vector3(.74,.15,.89),"34574C")
    saddle.box(Vector3(0,1.49,.055),Vector3(.6,.15,.71),"74412A")
    for s:float in [-1.,1.]:
        saddle.beam(Vector3(.31*s,1.41,.12),Vector3(.4*s,.79,-.09),.043,"382C25")
        saddle.box(Vector3(.4*s,.77,-.07),Vector3(.2,.07,.19),"866642")
        saddle.beam(Vector3(.22*s,1.72,-.31),Vector3(.21*s,1.79,-1.29),.034,"66472E")
    part(mounts[0],saddle)
    quad()
    combine()
    tractor()

func axle(id:int,z:float,width:float,radius:float,thick:float)->void:
    var tyre:=J.new()
    var side:=Vector3.RIGHT*thick
    tyre.rod(-side,side,radius,"212529",16)
    for i:int in 18:
        var dir:=Vector3.UP.rotated(Vector3.RIGHT,i*TAU/18.)
        var tread:=dir*radius
        tyre.prism(-side+tread,side+tread,dir*.032,dir.cross(side.normalized())*radius*.104,"313338")
    for s:float in [-1.,1.]:
        tyre.rod(side*s,side*1.12*s,radius*.6,"D69C46" if id==2 else "C9BBA1",12)
        tyre.rod(side*1.12*s,side*1.23*s,radius*.27,"474541",10)
        wheels[id].append(part(mounts[id],tyre,Vector3(s*width,radius,z)))
        radii[id].append(radius)

func quad()->void:
    var m:=J.new()
    m.box(Vector3(0,.51,0),Vector3(.82,.35,1.6),"2C3539")
    m.box(Vector3(0,.78,-.36),Vector3(.86,.38,.76),"D7512F")
    m.box(Vector3(0,.91,.17),Vector3(.54,.2,1.16),"352824")
    m.box(Vector3(0,.86,.81),Vector3(1.49,.17,.53),"C8472B")
    for s:float in [-1.,1.]:
        for z:float in [-.73,.74]:
            m.box(Vector3(.63*s,.85,z),Vector3(.53,.13,.95),"E65C35")
        m.box(Vector3(.58*s,.35,.0),Vector3(.34,.12,.7),"473D36")
        m.rod(Vector3(.29*s,.78,-.76),Vector3(.29*s,.78,-.93),.145,"FFF4C1",10)
        m.beam(Vector3(.24*s,1.,-.54),Vector3(.39*s,1.25,-.4),.055,"B49F81")
        m.beam(Vector3(.24*s,1.25,-.4),Vector3(.59*s,1.25,-.4),.072,"27242A")
        m.box(Vector3(.49*s,.83,1.09),Vector3(.28,.12,.08),"FF5830")
    for i:int in 5:m.box(Vector3(0,.54+i*.057,-.87),Vector3(.44,.028,.07),"837761")
    for j:int in 6:m.beam(Vector3(-.69,1.,.61+j*.076),Vector3(.69,1.,.61+j*.076),.046,"262827")
    part(mounts[1],m)
    for z:float in [-.77,.74]:axle(1,z,.71,.374,.174)

func combine()->void:
    var host:=mounts[2]
    var m:=J.new()
    m.box(Vector3(0,1.09,.18),Vector3(2.52,.58,5.13),"40403B")
    m.box(Vector3(0,1.97,.8),Vector3(2.92,1.51,4.24),"BE8125")
    m.box(Vector3(0,2.34,.78),Vector3(2.97,.36,4.49),"F3D187")
    m.box(Vector3(0,2.97,1.18),Vector3(2.88,.62,2.92),"DC9E3C")
    m.box(Vector3(0,3.29,1.1),Vector3(2.5,.046,2.54),"654523")
    m.box(Vector3(0,1.79,-1.24),Vector3(2.18,.34,1.81),"DEAA4A")
    m.box(Vector3(0,2.04,-.92),Vector3(.55,.27,.6),"594533")
    m.box(Vector3(0,3.62,-1.18),Vector3(2.42,.18,2.28),"F3DDA3")
    for side:float in [-1.,1.]:
        for z:float in [-2.1,-.34]:m.beam(Vector3(side*.99,1.93,z),Vector3(side*1.08,3.53,z-.1),.11,"393E3D")
        m.box(Vector3(side*.84,3.49,-2.35),Vector3(.47,.15,.1),"FFF7C9")
        for i:int in 9:m.box(Vector3(side*1.47,1.85,1.08+.16*i),Vector3(.07,.63,.066),"5C512E")
        m.box(Vector3(side*1.13,1.96,2.95),Vector3(.24,.16,.09),"DA482B")
    m.rod(Vector3(1.48,2.76,-.07),Vector3(2.32,3.59,2.85),.19,"EAC27D",10)
    m.rod(Vector3(2.32,3.59,2.85),Vector3(2.46,3.23,3.19),.2,"403B33",10)
    for i:int in 6:m.box(Vector3(-1.46,.41+i*.26,-1.4),Vector3(.36,.075,.57),"CCC4AC")
    part(host,m)
    axle(2,-.96,1.39,.88,.295)
    axle(2,2.04,1.28,.54,.214)
    front=Node3D.new()
    host.add_child(front)
    front.position=Vector3(0,.26,-2.91)
    var bar:=J.new()
    bar.box(Vector3.ZERO,Vector3(6.65,.17,1.68),"9A6023")
    for i:int in 46:
        var x:=-3.17+i*.14
        bar.tri(Vector3(x-.067,.06,-.8),Vector3(x+.067,.06,-.8),Vector3(x,.073,-1.23),"D1C5A1")
    for side:float in [-1.,1.]:bar.box(Vector3(side*3.33,.35,0),Vector3(.15,.74,1.95),"E4B647")
    part(front,bar)
    var drum:=J.new()
    for i:int in 6:
        var dir:=Vector3.UP.rotated(Vector3.RIGHT,i*TAU/6.)
        drum.rod(dir*.57-Vector3.RIGHT*3.22,dir*.57+Vector3.RIGHT*3.22,.048,"483B2F",5)
        for x:float in [-3.15,-1.56,0.,1.56,3.15]:drum.beam(Vector3.RIGHT*x,dir*.57+Vector3.RIGHT*x,.064,"665240")
    reel=part(front,drum,Vector3(0,.75,-.14))

func tractor()->void:
    var m:=J.new()
    Iron.tractor(m,false)
    part(mounts[3],m)
    for rear:bool in [false,true]:
        var tyre:=J.new()
        Iron.wheel(tyre,rear)
        for s:float in [-1.,1.]:
            var radius:=.78 if rear else .48
            wheels[3].append(part(mounts[3],tyre,Vector3(s*(.85 if rear else .78),radius,1. if rear else -1.25)))
            radii[3].append(radius)
    drill=Node3D.new()
    mounts[3].add_child(drill)
    var hopper:=J.new()
    hopper.box(Vector3(0,.74,2.1),Vector3(4.75,.48,.62),"387354")
    hopper.box(Vector3(0,1.01,2.1),Vector3(4.81,.09,.72),"DBC26D")
    for i:int in 16:hopper.beam(Vector3(i*.29-2.17,.6,2.12),Vector3(i*.29-2.17,.09,2.5),.087,"4C534C")
    part(drill,hopper)

func animate(id:int,speed:float,air:bool,work:bool,dt:float)->void:
    if id<0:return
    var gait:=clampf(absf(speed)*.26,0.,1.)
    phase+=dt*(4.2+absf(speed)*.41)
    if id==0:
        for j:int in 4:
            var leg:=cob.legs[j]
            leg.rotation.x=(.85 if j<2 else -.65) if air else sin(phase+(1.2 if j%2 else 0.)+(3. if j>=2 else 0.))*.65*gait
        cob.neck.rotation.x=-.36 if air else .09*sin(phase+.5)*gait
        cob.tail.rotation.z=.32*sin(phase*.55)
        return
    for j:int in wheels[id].size():
        var tyre:Node3D=wheels[id][j]
        var radius:float=radii[id][j]
        tyre.rotation.x-=dt*speed/radius
    if id==2:
        if work:reel.rotation.x+=dt*4.8
        front.position.y=move_toward(front.position.y,.18 if work else .63,dt*1.82)
    if id==3:drill.position.y=move_toward(drill.position.y,0. if work else .38,dt*1.4)

func seated(f:Walker,id:int,speed:float,air:bool)->void:
    var bob:=.05*sin(phase*2.)*minf(absf(speed)*.18,1.) if id==0 else 0.
    f.transform=mounts[id].transform.translated_local(POS[id]+Vector3.UP*bob)
    f.visible=true
    f.rig.position.y=0.
    f.rig.rotation.x=-.28 if id==1 or air else -.075
    for j:int in 2:
        f.legs[j].rotation=Vector3(.36 if id==0 else .75,0,(1. if j==0 else -1.)*(.37 if id<2 else .13))
        f.arms[j].rotation=Vector3(.91 if id<2 else 1.1,0.,0.)

func stand(f:Walker)->void:
    f.rotation.x=0.
    f.rotation.z=0.
    for j:int in 2:
        f.legs[j].rotation=Vector3.ZERO
        f.arms[j].rotation=Vector3.ZERO
