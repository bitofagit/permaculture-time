extends Node3D
## Visible evidence for the woodland walk. Each animal has one shared
## body mesh and a few light joints. No navigation runs across the map.
const V:=preload("res://sim/valley.gd")
const N:=preload("res://sim/neighbours.gd")
const J:=preload("res://render_3d/joinery.gd")
var deer:Array[Node3D]=[]
var badgers:Array[Node3D]=[]
var shoots:Array[MeshInstance3D]=[]
var guards:MeshInstance3D
var lint:MeshInstance3D
var t:=0.
var old_day:=-1
var old_plan:=-1

func make(m:J,parent:Node3D,p:Vector3)->MeshInstance3D:
    var part:=MeshInstance3D.new()
    part.mesh=m.bake()
    parent.add_child(part)
    part.position=p
    return part

func beast(is_deer:bool,buck:bool)->Node3D:
    var root:=Node3D.new()
    add_child(root)
    var m:=J.new()
    var face:=J.new()
    var leg:=J.new()
    var coat:="A16941" if is_deer else "686967"
    var height:=.77 if is_deer else .215
    var span:=.44 if is_deer else .307
    var r:=.201 if is_deer else .164
    var ink:="282B2B"
    var cream:="F0E6D0"
    m.cone(Vector3(0,0,-span),Vector3(0,0,-span*.65),.108,r,coat,12)
    m.cone(Vector3(0,0,-span*.65),Vector3(0,.012,span*.53),r,.89*r,coat,12)
    m.cone(Vector3(0,.012,span*.53),Vector3(0,.014,span),.89*r,.082,coat,12)
    var top:=Vector3(0,.369,.207) if is_deer else Vector3(0,.02,.08)
    var nose:=top+Vector3(0,-.072,.208 if is_deer else .18)
    face.cone(Vector3.ZERO,top,r*.65,.089,coat,11)
    face.cone(top-Vector3.BACK*.04,nose,.115,.041,coat if is_deer else cream,11)
    face.cone(nose,nose+Vector3.BACK*.043,.043,.024,ink,9)
    m.cone(Vector3(0,.055,-span*.77),Vector3(0,-.068,-span*1.32),.084,.035,cream if is_deer else coat)
    for s:float in [-1.,1.]:
        var ear:=top+Vector3(.071*s,.069,.0)
        face.cone(ear,ear+Vector3(.064*s,.18 if is_deer else .052,-.025),.046,.011,coat if is_deer else ink)
        if is_deer and buck:
            var point:=ear+Vector3(s*.094,.272,-.083)
            face.cone(ear,point,.031,.019,"BA966A")
            face.cone(point.lerp(ear,.48),point+Vector3(0,.022,.134),.023,.006,"DAC698")
            face.cone(point,point+Vector3(.037*s,.094,-.056),.019,.005,"DAC698")
        if not is_deer:
            face.cone(ear+Vector3(.012*s,0,-.023),nose+Vector3(.026*s,0,0),.057,.014,"1D2226",9)
            face.rod(ear+Vector3(.015*s,.027,0),ear+Vector3(.015*s,.035,0),.039,cream)
        var eye:=top+Vector3(.086*s,.016,.064)
        face.rod(eye,eye+Vector3(.018*s,0,0),.018,"161717",8)
        face.rod(eye+Vector3(.019*s,.005,0),eye+Vector3(.022*s,.006,0),.005,cream,6)
    make(m,root,Vector3.UP*height)
    make(face,root,Vector3(0,height,span*.68))
    leg.cone(Vector3.ZERO,Vector3.DOWN*height*.57,.063,.03,coat if is_deer else ink)
    leg.cone(Vector3.DOWN*height*.57,Vector3.DOWN*height,.03,.021,ink)
    leg.box(Vector3(0,-height+.018,.023),Vector3(.053,.043,.084),ink)
    for i:int in 4:make(leg,root,Vector3(.097 if i%2 else -.097,height,span*(.59 if i<2 else -.64)))
    return root

func build()->void:
    for i:int in 3:
        var stag:=beast(true,i==0)
        stag.scale*=1.-i*.118
        deer.append(stag)
    for i:int in 2:
        var cub:=beast(false,false)
        if i:cub.scale*=.74
        badgers.append(cub)
    var sett:=J.new()
    var bank:=N.AT[N.LINT]
    var at:=V.point(bank)
    sett.cone(at-Vector3.UP*.3,at+Vector3.UP*1.43,.156,.128,"68513A",9)
    sett.beam(at+Vector3.UP*1.1,at+Vector3(.77,1.45,0),.14,"774F35")
    lint=make(preload("res://render_3d/works/owl.gd").new(),self,at+Vector3.UP*1.43)
    for j:int in 16:
        var spot:=bank+Vector2(-1.56+j*.335,1.+sin(.43*j)*.45+(j%2)*.14)
        var foot:=V.point(spot,.028)
        sett.rod(foot,foot+Vector3.UP*.008,.054,"5C422F",8)
        for k:int in 5:
            var tip:=foot+Vector3(.069-.007*absi(k-2),0,(k-2)*.029)
            sett.rod(tip,tip+Vector3.UP*.008,.012,"483224",6)
    for j:int in 6:
        var p:=V.point(bank+Vector2(j*.86-2.5,-3.7+.3*sin(j)))
        sett.cone(p-Vector3.UP*.22,p+Vector3.UP*(.8+.25*sin(j)),1.52,.58,"676735" if j%2 else "716441",9)
    sett.cone(at+Vector3(0,.17,-3.8),at+Vector3(0,.17,-2.41),.5,.29,"292418",11)
    make(sett,self,Vector3.ZERO)
    var hoops:=J.new()
    var tree:=J.new()
    tree.cone(Vector3(0,-.22,0),Vector3.UP*1.41,.053,.013,"A69074",7)
    for j:int in 9:
        var from:=Vector3.UP*(.4+j*.117)
        var tip:=from+Vector3(.26*sin(j*2.4),.23,.26*cos(j*2.4))
        tree.beam(from,tip,.026,"A09368")
        tree.cone(tip-Vector3.UP*.104,tip+Vector3.UP*.14,.143,.034,"78974A" if j%2 else "98AE49",7)
    for i:int in 12:
        var q:=V.point(N.AT[N.WOOD]+Vector2((i%6)*1.87-4.7,-3.5-floorf(i/6.)*2.72+sin(i)*.58))
        shoots.append(make(tree,self,q))
        if i%2:continue
        for j:int in 5:
            var rod:=q+Vector3(.32*sin(TAU*j/5.),0,.32*cos(TAU*j/5.))
            hoops.beam(rod-Vector3.UP*.15,rod+Vector3.UP*.94,.04,"A28A67")
        for j:int in 10:
            var u:=Vector3(.32*sin(TAU*j/5.),.43+.32*floorf(j/5.),.32*cos(TAU*j/5.))
            hoops.beam(q+u,q+u.rotated(Vector3.UP,TAU/5.),.024,"615741")
    guards=make(hoops,self,Vector3.ZERO)

func amble(a:Node3D,p:Vector2,phase:float,yaw:float,browse:float,walk:float)->void:
    a.position=V.point(p,.007)
    a.rotation.y=yaw
    (a.get_child(1) as Node3D).rotation.x=browse+.061*sin(phase*3.)
    for j:int in 4:(a.get_child(j+2) as Node3D).rotation.x=walk*(1. if j in [0,3] else -1.)*sin(phase*6.)

func update(book:N,p:Vector2,day:int,minute:int,dt:float)->void:
    t+=dt
    if old_day!=day or old_plan!=book.future:
        old_day=day
        old_plan=book.future
        guards.visible=true
        for i:int in shoots.size():
            var size:=book.sapling(day,i%2==0)
            shoots[i].scale=Vector3(.74+.26*size,size,.74+.26*size)
    var by_wood:=p.distance_squared_to(N.AT[N.WOOD])<70.*70.
    var by_sett:=p.distance_squared_to(N.AT[N.LINT])<59.*59.
    for i:int in deer.size():
        var a:=deer[i]
        a.visible=by_wood and (book.future!=2 or i==0 or day-book.started<14)
        if a.visible:
            var u:=t*.23+i*2.1
            var q:=N.AT[N.WOOD]+Vector2(i*4.6-4.+.87*cos(u),-7.9+1.12*sin(u))
            amble(a,q,t+i,-u,1.23*maxf(0.,cos(u*.66)),.14)
    lint.rotation.y=atan2(p.x-N.AT[N.LINT].x,p.y-N.AT[N.LINT].y)
    lint.rotation.z=.07*sin(t*1.85)
    for i:int in badgers.size():
        var b:=badgers[i]
        var dusk:=minute%1440>=1080 or minute%1440<490
        b.visible=by_sett and (dusk or (i==0 and fmod(t,30.)<8.))
        if not b.visible:continue
        var u:=t*.34+i*1.17
        var q:=N.AT[N.LINT]+Vector2(sin(u)*2.82,-.87+1.39*cos(u))
        amble(b,q,t+i,atan2(2.82*cos(u),-1.39*sin(u)),.32+.25*sin(t*3.),.38)
