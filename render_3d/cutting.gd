extends Node3D
const J:=preload("res://render_3d/joinery.gd")
const Cut:=preload("res://sim/cutting.gd")
const W:=preload("res://sim/walk.gd")
const V:=preload("res://sim/valley.gd")
const Cam:=preload("res://render_3d/field_camera.gd")
const Person:=preload("res://render_3d/walker.gd")
var handle:=MeshInstance3D.new()
var shears:Array[ArrayMesh]=[]
var border:Array[MeshInstance3D]=[]
var flecks:Array[MeshInstance3D]=[]
var head:=MeshInstance3D.new()
var spray:=0.
var hit:=Vector3.ZERO
var cutting:=Cut.new()
var timber:=preload("res://render_3d/timber.gd").new()
var spin:=0.
var fall:Array[MeshInstance3D]=[]
var lengths:=PackedFloat32Array()
var leans:=PackedFloat32Array()

func grasps()->Array[Vector3]:
    if cutting.tool==Cut.AXE:return [Vector3(0,0,-.25),Vector3(0,.05,.14)]
    if cutting.tool==Cut.LOPPERS:return [Vector3(-.18,0,.11),Vector3(.18,0,.11)]
    if cutting.tool in [Cut.SECATEURS,Cut.SICKLE]:return [Vector3(-.56,.12,.23),Vector3(0,0,.08)]
    if cutting.tool in [Cut.SAW,Cut.CLIP]:
        return [Vector3(-.12,.165,-.166),Vector3(.071,.03,.17)]
    return [Vector3(-.19,-.12,-.41),Vector3(.04,.09,.172)]

func prop(mesh:ArrayMesh)->MeshInstance3D:
    var m:=MeshInstance3D.new()
    m.mesh=mesh
    add_child(m)
    return m

static func blade(kind:int)->ArrayMesh:
    var part:=J.new()
    if kind==Cut.AXE:
        part.rod(Vector3(0,.06,.21),Vector3(0,-.034,-.85),.033,"a75c2e")
        part.rod(Vector3(0,.06,.22),Vector3(0,.05,.13),.039,"572d1c")
        part.box(Vector3(0,-.034,-.78),Vector3(.10,.18,.134),"45575a")
        for s:float in [-1.,1.]:
            var a:=Vector3(s*.049,-.07,-.709)
            var b:=Vector3(s*.049,-.07,-.849)
            var d:=Vector3(0,-.288,-.948)
            var e:=Vector3(0,-.253,-.644)
            part.tri(a,b,d,"889896")
            part.tri(a,d,e,"9faca9")
            part.rod(a,e,.009,"687878")
            part.rod(b,d,.009,"687878")
            part.rod(d,e,.012,"dfeae9")
    elif kind in [Cut.LOPPERS,Cut.SECATEURS]:
        var factor:=1. if kind==Cut.LOPPERS else .39
        var pivot:=Vector3(0,0,-.51*factor)
        for s:float in [-1.,1.]:
            var end:=Vector3(s*.2,0,.21)*factor
            part.rod(end,pivot,.018,"a0acac")
            part.rod(end,end.lerp(pivot,.36),.03,"b94822")
            var tip:=pivot+Vector3(-s*.089,0,-.21)*factor
            part.tri(pivot,tip,pivot+Vector3(-s*.113,0,-.11)*factor,"d9e4e1")
            part.rod(pivot,tip,.012,"526664")
        part.rod(pivot+Vector3.UP*.029,pivot+Vector3.DOWN*.029,.039,"d9a84d")
    elif kind==Cut.SICKLE:
        part.rod(Vector3(0,0,.18),Vector3(0,0,-.19),.036,"93542a")
        part.rod(Vector3(0,0,-.13),Vector3(0,0,-.2),.038,"c3a171")
        var hub:=Vector3(-.218,0,-.194)
        for j:int in 12:
            var a:=Vector3.RIGHT.rotated(Vector3.UP,j*.268)
            var b:=Vector3.RIGHT.rotated(Vector3.UP,(j+1)*.268)
            var tip:=hub+.22*b
            var prev:=hub+.22*a
            var inner:=hub+(.15+.07*pow((j+1)/12.,3))*b
            part.tri(prev,tip,hub+a*.16,"cedcdb")
            part.tri(hub+a*.16,inner,tip,"8b9b9d")
            part.rod(prev,tip,.01,"536869")
    elif kind in [Cut.TRIM,Cut.SCYTHE]:
        var tip:=Vector3(0,-.65,-1.24)
        part.rod(Vector3(0,.098,.22),tip,.031,"b88049" if kind==1 else "8a9897")
        part.rod(Vector3(-.25,-.12,-.41),Vector3(.24,-.12,-.41),.041,"66432a")
        if kind==Cut.SCYTHE:
            for i:int in 14:
                var a:=i/14.
                var b:=(i+1)/14.
                var p:=tip+Vector3(-a*1.12,.025*a,-.39*a*a)
                var q:=tip+Vector3(-b*1.12,.025*b,-.39*b*b)
                var v:=Vector3.BACK*.138
                part.tri(p,q,q+v*(1.-b),"d3e0de")
                part.tri(p,q+v*(1.-b),p+v*(1.-a),"a7bcc5")
                part.rod(p,q,.012,"5b7278")
        else:
            part.box(Vector3.ZERO,Vector3(.242,.2,.32),"ca6832")
            part.rod(tip,tip+Vector3.UP*.085,.125,"293333")
            part.box(tip+Vector3.BACK*.141,Vector3(.37,.06,.12),"dd772a")
    else:
        part.box(Vector3.ZERO,Vector3(.274,.246,.41),"bd5320")
        part.box(Vector3(.026,.126,0),Vector3(.214,.058,.33),"dd8631")
        for i:int in 5:part.box(Vector3(-.138,0,.122-i*.041),Vector3(.012,.105,.015),"253530")
        part.rod(Vector3(-.226,.167,-.166),Vector3(.206,.167,-.166),.031,"202f31")
        for s:float in [-1.,1.]:part.rod(Vector3(s*.19,.167,-.166),Vector3(s*.114,-.057,-.184),.034,"344345")
        var saw:=kind==Cut.SAW
        part.box(Vector3(0,0,-.611),Vector3(.042,.144,.93) if saw else Vector3(.096,.031,.926),"a3b1ae")
        for j:int in 19:
            var p:=Vector3(0,0,-.208-.046*j)
            part.box(p,Vector3(.045,.171,.026) if saw else Vector3(.225,.029,.027),"435151")
    return part.bake()

func plant(kind:int)->ArrayMesh:
    var m:=J.new()
    for j:int in (16 if kind<2 else 7):
        var angle:=j*2.4
        var d:=Vector3(cos(angle),0,sin(angle))
        var heights:Array[float]=[.88,.61,1.41,1.13,1.88]
        var h:=(.87+.18*sin(j*9.))*heights[kind]
        var prior:=Vector3.ZERO
        for n:int in 6:
            var u:=(n+1)/6.
            var q:=d*(.4*u)+Vector3.UP*h*(sin(u*1.99) if kind in [0,3] else u)
            m.rod(prior,q,.022 if kind>=3 else .009,"775330" if kind>=3 else "779048",5)
            for s:float in [-1.,1.]:
                var tip:=q+(d*.06+d.cross(Vector3.UP)*s*.19+Vector3.UP*.073)*(1.2-u*.74)
                var side:=d*(.026 if kind==0 else .069)
                var dye:="619344" if (j+n)%2 else "497839"
                m.tri(q,tip,q.lerp(tip,.59)+side,dye)
                m.tri(q,q.lerp(tip,.59)-side,tip,"83a342")
            prior=q
        if kind==2 or kind==3:m.rod(prior,prior+Vector3.UP*.094,.056 if kind==2 else .027,"d7679d" if kind==2 else "42284a")
    return m.bake()

func _ready()->void:
    add_child(timber)
    add_child(handle)
    for i:int in range(1,Cut.NAMES.size()):shears.append(blade(i))
    var reel:=J.new()
    reel.rod(Vector3(-.293,0,0),Vector3(.293,0,0),.012,"f9bf56")
    head.mesh=reel.bake()
    head.position=Vector3(0,-.665,-1.24)
    handle.add_child(head)
    var plants:Array[ArrayMesh]=[]
    for i:int in 5:plants.append(plant(i))
    for i:int in cutting.kinds:border.append(prop(plants[i]))
    # Reuse a small pool of offcuts even when scything a dense stand.
    for i:int in 9:
        fall.append(prop(plants[0]))
        fall[i].visible=false
    for i:int in 30:
        var leaf:=J.new()
        leaf.box(Vector3.ZERO,Vector3(.04,.024,.118),"cea467" if i%3==0 else ("8da640" if i%2 else "58773c"))
        flecks.append(prop(leaf.bake()))

func scatter(p:Vector2,targets:Array[int],yaw:float)->void:
    lengths.clear()
    leans.clear()
    for index:int in targets:
        if cutting.wood or index>=0 or lengths.size()==fall.size():continue
        var plant_node:=border[-index-1]
        var part:=fall[lengths.size()]
        part.mesh=plant_node.mesh
        part.position=plant_node.position
        lengths.append(plant_node.scale.y)
        leans.append(yaw+.36*sin(index*5.7))

    hit=V.point(p,.38)
    spray=1.

func sync(w:W,cam:Cam,actor:Person,dt:float)->void:
    var c:=cutting
    var k:=c.tool
    for i:int in border.size():
        var node:=border[i]
        var p:=c.sites[i]
        node.visible=c.kinds[i]!=4 and c.standing(w,i)
        node.position=V.point(p,w.water.offset(p))
        var size:=c.regrowth(w,i)
        node.scale=Vector3(.44+size*.56,size,.44+size*.56)
    spray=move_toward(spray,0.,dt*1.42)
    for i:int in fall.size():
        var m:=fall[i]
        m.visible=i<lengths.size() and spray>0.
        if not m.visible:continue
        var portion:=1.-spray
        var tilt:=pow(minf(1.,portion*1.36),1.8)
        var axis:=Vector3.RIGHT.rotated(Vector3.UP,leans[i])
        m.basis=Basis(axis,-1.42*tilt).scaled(Vector3.ONE*lengths[i]*(1.-smoothstep(.61,1.,portion)))
    for i:int in flecks.size():
        var leaf:=flecks[i]
        var u:=(1.-spray)*1.3-.009*i
        leaf.visible=spray>0. and u>=0. and u<=1. and (not c.wood or i%3==0)
        if leaf.visible:
            var r:=u*(.41+.062*(i%13))
            leaf.position=hit+Vector3(r*cos(i*2.4),sin(u*PI)*(.31+.134*(i%6))-.32*u,r*sin(i*2.4))
            leaf.rotation=Vector3(u*8.,i*2.4,u*13.)
    handle.visible=k>0 and cam.kind==Cam.Kind.WALK and cam.view<.2
    if not handle.visible:return
    handle.mesh=shears[k-1]
    c.stroke=move_toward(c.stroke,0.,dt/c.TIMES[k])
    var active:=c.stroke>0. or c.progress>0.
    var swing:=sin(c.stroke*PI)
    spin+=dt*(35. if active else 2.)
    var pitch:=.16 if k==Cut.SCYTHE else .22
    var yaw:=.25
    if k==Cut.SCYTHE:yaw+=.79*sin(c.stroke*TAU)
    if k==Cut.TRIM:yaw+=.19*sin(spin*.25)*swing
    if k==Cut.CLIP:pitch+=.38*swing
    if k==Cut.SAW:
        yaw=.28 if c.vertical else lerpf(-.14,.58,c.progress)
        pitch=lerpf(-.64,.12,c.progress) if c.vertical else .28
    var offset:=Vector3(.41-.27*swing,.929+.09*swing,-.411-.161*swing)
    if k==Cut.SAW:
        offset=Vector3(.29,1.28-.14*c.progress if c.vertical else .70,-.46-.23*c.progress)
    if k==Cut.AXE:
        var chop:=sin(PI*fposmod(c.progress*3.,1.))
        pitch=.51-1.41*chop
        yaw=.18
        offset=Vector3(.22,.925+.27*chop,-.38)
        swing=chop
    elif k in [Cut.SECATEURS,Cut.SICKLE,Cut.LOPPERS]:
        var short:=k!=Cut.LOPPERS
        offset=Vector3(.25 if short else .11,.96-.19*swing,-.48-.22*swing)
        yaw=.27+(.57*swing if k==Cut.SICKLE else .06*swing)
        pitch=.37+.34*swing
    if k!=Cut.SCYTHE and active:offset.y+=sin(spin*2.)*.019
    handle.position=actor.position+Basis(Vector3.UP,cam.yaw)*offset
    handle.rotation=Vector3(-pitch,cam.yaw+yaw,-.084+.11*swing)
    if k==Cut.SAW and not c.vertical:handle.rotation.z=PI*.5
    head.visible=k==Cut.TRIM
    head.rotation.y=spin
    for arm:Node3D in actor.arms:arm.rotation.x=.67+.56*swing
