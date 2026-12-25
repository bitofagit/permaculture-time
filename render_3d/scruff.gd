extends Node3D
## +Z is nose. The terrier, local dogs and rats share joints, but not
## silhouettes. Keeping the stride in distance avoids skating at speed.
const J:=preload("res://render_3d/joinery.gd")
var trunk:=Node3D.new()
var head:=Node3D.new()
var tail:=Node3D.new()
var feet:Array[Node3D]=[]
var phase:=0.
var mouse:=false

func part(host:Node3D,m:J)->void:
    var n:=MeshInstance3D.new()
    host.add_child(n)
    n.mesh=m.bake()

func build(coat:String,small:=false)->void:
    mouse=small
    add_child(trunk)
    trunk.add_child(head)
    trunk.add_child(tail)
    head.position=Vector3(0,.055 if small else .143,.204)
    tail.position=Vector3(0,.047,-.237)
    var cream:="EBDCC3" if not small else "9E817A"
    var dark:="392728"
    var m:=J.new()
    m.cone(Vector3(0,0,-.254),Vector3(0,.022,.204),.133,.124,coat,9)
    m.cone(Vector3(0,.016,.13),Vector3(0,.119,.264),.146,.103,cream)
    m.cone(Vector3(0,.0,-.241),Vector3(0,0,-.315),.136,.06,coat)
    if not small:
        m.cone(Vector3(0,0,-.098),Vector3(0,.01,.042),.139,.129,cream)
        m.rod(Vector3(0,.089,.195),Vector3(0,.135,.234),.135,"19747A",10)
        m.box(Vector3(0,.064,.361),Vector3(.068,.073,.042),"F4B951")
        for j:int in 7:
            m.cone(Vector3(0,.111,j*.052-.22),Vector3(0,.164,j*.052-.27),.039,.004,coat)
    part(trunk,m)
    m=J.new()
    m.cone(Vector3(0,0,-.058),Vector3(0,.025,.127),.114,.13,coat,10)
    m.cone(Vector3(0,.018,.089),Vector3(0,-.024,.286),.118,.043 if small else .07,cream)
    m.rod(Vector3(0,-.005,.271),Vector3(0,0,.302),.039,dark)
    for s:float in [-1.,1.]:
        m.rod(Vector3(.085*s,.058,.155),Vector3(.089*s,.058,.177),.028,"241B1B")
        m.box(Vector3(.092*s,.069,.197),Vector3.ONE*.012,"FFF4D2")
        if small:
            m.rod(Vector3(.111*s,.133,.045),Vector3(.111*s,.137,.07),.079,"C6857F",9)
            m.beam(Vector3(0,-.018,.28),Vector3(s*.19,-.04,.259),.008,cream)
        else:
            var tip:=Vector3(s*.147,.216 if s<0 else .082,-.047)
            m.cone(Vector3(.077*s,.089,0),tip,.074,.023,dark)
            for j:int in 4:
                m.cone(Vector3(.067*s,.008,.172+j*.022),Vector3(.132*s,-.06,.172+j*.018),.034,.007,cream)
    part(head,m)
    m=J.new()
    if small:
        m.cone(Vector3.ZERO,Vector3(0,-.106,-.36),.023,.013,"C28D7D")
        m.cone(Vector3(0,-.106,-.36),Vector3(.074,-.124,-.56),.013,.006,"C28D7D")
    else:
        m.cone(Vector3.ZERO,Vector3(0,.135,-.16),.057,.042,coat)
        m.cone(Vector3(0,.135,-.16),Vector3(0,.197,-.207),.044,.016,cream)
    part(tail,m)
    for i:int in 4:
        var n:=Node3D.new()
        trunk.add_child(n)
        n.position=Vector3(.082 if i%2 else -.082,-.035,.155 if i<2 else -.19)
        var leg:=J.new()
        leg.cone(Vector3.ZERO,Vector3(0,-.205,0),.055,.03,coat)
        leg.box(Vector3(0,-.218,.023),Vector3(.081,.044,.115),cream)
        part(n,leg)
        feet.append(n)
    if small:scale=Vector3(.63,.53,.66)

func pose(dt:float,t:float,pace:float,mode:String,hop:=0.)->void:
    var moving:=minf(1.,pace*.52)
    phase+=dt*(5.+minf(14.,pace*1.96))
    var lying:=mode=="rest"
    var sniff:=mode in ["sniff","greet"]
    var sit:=mode=="sit"
    var play:=mode=="play"
    trunk.position.y=(.153 if lying else (.208 if sit else .276))+.009*sin(t*3.)+moving*.053*absf(sin(phase))
    trunk.rotation.x=(.26 if play or sniff else (-.34 if sit else 0.))+moving*.09*cos(phase)
    head.rotation.x=(.79 if sniff or lying else -.15)+.08*sin(t*4.)
    head.rotation.z=.26*sin(t*2.) if sit else 0.
    tail.rotation.y=sin(t*(15. if play or sniff else 8.))*(.02 if lying else .49)
    for j:int in 4:
        var bias:=1. if j<2 else -1.
        feet[j].rotation.x=-bias*1.16 if lying or (sit and j>=2) else (bias*.65 if hop>.11 else sin(phase+(.48 if j%2 else 0.))*.83*moving*bias)
