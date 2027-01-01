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

# All five positions are relative to the patch, independent of the view.
# One tick advances both groups, including the moments out of sight.
const STEP:=1./60.
const SPACING:Array[float]=[-2.6,.7,2.]
const HOLE:=Vector2(0,-3.57)
const MOUTH:=Vector2(0,-1.57)
var noise:=0.
var remainder:=0.
var alert:=0.
var alarm:=0.
var shy:=0.
var refuge:=Vector2.ZERO
var owl_yaw:=0.
var cub_delay:=1.55
var places:=PackedVector2Array()
var speeds:=PackedVector2Array()
var headings:=PackedFloat64Array()
var strides:=PackedFloat64Array()
var nods:=PackedFloat64Array()
var glances:=PackedFloat64Array()

func reset()->void:
    t=0.
    remainder=0.
    alarm=0.
    alert=0.
    shy=0.
    refuge=Vector2.ZERO
    owl_yaw=0.
    cub_delay=1.55
    places=PackedVector2Array([Vector2(-3.8,-8.3),Vector2(.9,-8.9),Vector2(2.76,-7.83),HOLE,HOLE])
    speeds=PackedVector2Array([Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO,Vector2.ZERO])
    headings=PackedFloat64Array([.36,-.19,-.52,0.,0.])
    strides=PackedFloat64Array([0.,1.66,4.1,0.,2.5])
    nods=PackedFloat64Array([1.,.82,.23,.34,.38])
    glances=PackedFloat64Array([0.,0.,0.,0.,0.])

func move_animal(i:int,goal:Vector2,pace:float,turn:float)->void:
    var q:=places[i]
    var d:=goal-q
    var speed:=minf(pace,sqrt(11.*d.length()))
    var desired:=d.normalized()*speed
    var v:=speeds[i].move_toward(desired,STEP*(9. if i<3 else 5.))
    if d.length_squared()<.001 and v.length_squared()<.01:v=Vector2.ZERO
    if v.length_squared()>.006:headings[i]=rotate_toward(headings[i],atan2(v.x,v.y),STEP*turn)
    places[i]=q+v*STEP
    speeds[i]=v
    strides[i]=fposmod(strides[i]+STEP*v.length()*(5.4+.48*i if i<3 else 12.4),TAU)

func browse(i:int)->Vector2:
    # Pick a few mouthfuls at a time. The fawn keeps the doe in sight.
    var u:=t*(.119+.016*i)+i*1.56
    var meal:=floorf(u)+smoothstep(.58,.98,fposmod(u,1.))
    if i==2:return places[1]+Vector2(1.58+.54*cos(1.28*meal),.74*sin(2.27*meal))
    return Vector2(i*4.7-3.84+1.38*sin(2.4*meal),-8.81+.84*cos(1.74*meal+i))

func woodland(viewer:Vector2,loud:float,count:int)->void:
    var closest:=INF
    var from:=Vector2.ZERO
    for i:int in count:
        var gap:=places[i]-viewer
        if gap.length_squared()<closest:
            closest=gap.length_squared()
            from=gap
    alert=maxf(0.,alert-STEP)
    alarm=maxf(0.,alarm-STEP)
    if closest<pow(9.4+9.*loud,2.):alert=4.1
    if closest<pow(4.5+8.6*loud,2.):
        if alarm<6. or viewer.distance_squared_to(refuge)<36.:
            var side:=1. if from.x>=0. else -1.
            if absf(viewer.x)>6.:side=-signf(viewer.x)
            refuge=Vector2(7.5*side,-13.7 if viewer.y> -11. else -8.4)
        alarm=12.
    for i:int in count:
        var goal:=browse(i)
        var pace:=.79 if i!=2 else 1.18
        if alarm>0.:
            goal=refuge+Vector2(SPACING[i],sin(i*1.9)*.8)
            pace=4.8 if i!=2 else 5.3
        elif alert>0. and places[i].distance_squared_to(goal)<2.:
            goal=places[i]
        move_animal(i,goal,pace,4.8)
        var watching:=alarm>0. or alert>0.
        var head:=1.02+.29*sin(t*.9+i) if not watching and speeds[i].length()<.32 else .06
        nods[i]=move_toward(nods[i],head,STEP*(5. if watching else 1.55))
        var gap:=viewer-places[i]
        var look:=.19*sin(t*.9+i)
        if alert>0.:look=clampf(angle_difference(headings[i],atan2(gap.x,gap.y)),-.86,.86)
        glances[i]=move_toward(glances[i],look,STEP*3.)

func sett_walk(viewer:Vector2,loud:float,dusk:bool)->void:
    shy=maxf(0.,shy-STEP)
    for i:int in range(3,5):
        if places[i].distance_to(viewer)<1.8+loud*7.:shy=9.
    if not dusk or shy>0.:cub_delay=1.55
    else:cub_delay=maxf(0.,cub_delay-STEP)
    for i:int in range(3,5):
        var outside:=dusk and shy<=0. and (i==3 or cub_delay<=0.)
        var q:=places[i]
        var target:=MOUTH
        var pace:=.86
        if outside:
            if q.y> -1.8:
                target=Vector2(2.92*sin(.248*t),.68+.79*cos(.54*t))
                if i==4:
                    target=places[3]+Vector2(.71*cos(.41*t),.67+.24*sin(.6*t))
                    pace=1.12
                # Leave a little berth around the owl post.
                if target.length()<.68:target.y=.73
        else:
            if q.distance_squared_to(MOUTH)<.09 or q.y<MOUTH.y:target=HOLE
            pace=2.65 if shy>0. else 1.22
        move_animal(i,target,pace,6.)
        var sniff:=.32+.25*sin(t*3.+i) if shy<=0. else .055
        nods[i]=move_toward(nods[i],sniff,STEP*2.)
        glances[i]=.17*sin(t*2.2+i)
    owl_yaw=rotate_toward(owl_yaw,atan2(viewer.x,viewer.y),STEP*2.)

func pose(a:Node3D,i:int,origin:Vector2)->void:
    var pace:=speeds[i].length()
    var leg:=strides[i]
    var bounding:=smoothstep(1.4,4.,pace) if i<3 else 0.
    var height:=.007+.168*bounding*pow(sin(leg*.5),2.)
    if i>=3:height-=.48*(1.-smoothstep(-3.44,-2.28,places[i].y))
    a.position=V.point(origin+places[i],height)
    a.rotation.y=headings[i]
    var head:=a.get_child(1) as Node3D
    head.rotation.x=nods[i]+.049*sin(t*3.+i)
    head.rotation.y=glances[i]
    var swing:=smoothstep(.0,.49,pace)*(.29+.32*bounding)
    for j:int in 4:
        var trot:=sin(leg)*(1. if j in [0,3] else -1.)
        var leap:=sin(leg+j*.19)*(1. if j<2 else -1.)
        (a.get_child(j+2) as Node3D).rotation.x=swing*lerpf(trot,leap,bounding)

func update(book:N,p:Vector2,day:int,minute:int,dt:float)->void:
    if places.is_empty():reset()
    if old_day!=day or old_plan!=book.future:
        old_day=day
        old_plan=book.future
        guards.visible=true
        for i:int in shoots.size():
            var size:=book.sapling(day,i%2==0)
            shoots[i].scale=Vector3(.74+.26*size,size,.74+.26*size)
    var count:=1 if book.future==2 and day-book.started>=14 else 3
    var dusk:=minute%1440>=1080 or minute%1440<490
    var loud:=clampf(noise,0.,1.)
    remainder+=clampf(dt,0.,1.)
    var ticks:=floori(remainder/STEP+.000001)
    remainder-=ticks*STEP
    for tick:int in ticks:
        t+=STEP
        woodland(p-N.AT[N.WOOD],loud,count)
        sett_walk(p-N.AT[N.LINT],loud,dusk)
    for i:int in deer.size():
        deer[i].visible=i<count
        if i<count:pose(deer[i],i,N.AT[N.WOOD])
    lint.rotation.y=owl_yaw
    lint.rotation.z=.07*sin(t*1.85)
    for i:int in badgers.size():
        var b:=badgers[i]
        b.visible=places[i+3].y> -3.36
        pose(b,i+3,N.AT[N.LINT])

func pack()->PackedFloat64Array:
    if places.is_empty():return PackedFloat64Array()
    var a:=PackedFloat64Array([1.,t,remainder,alert,alarm,shy,refuge.x,refuge.y,owl_yaw,cub_delay])
    for i:int in 5:
        a.append_array(PackedFloat64Array([places[i].x,places[i].y,speeds[i].x,speeds[i].y,
            headings[i],strides[i],nods[i],glances[i]]))
    return a

static func valid(a:PackedFloat64Array)->bool:
    if a.size()!=50 or a[0]!=1.:return false
    for n:float in a:
        if not is_finite(n):return false
    if a[1]<0. or a[1]>1.e10 or absf(a[2])>STEP:return false
    for i:int in [3,4,5,9]:
        if a[i]<0. or a[i]>12.:return false
    if absf(a[6])>12. or absf(a[7])>16. or absf(a[8])>1.e8:return false
    for i:int in range(10,50,8):
        if absf(a[i])>16. or absf(a[i+1])>18.:return false
        if absf(a[i+2])>6. or absf(a[i+3])>6. or absf(a[i+4])>1.e8:return false
        if a[i+5]<0. or a[i+5]>TAU or absf(a[i+6])>2. or absf(a[i+7])>1.:return false
    return true

func restore(a:PackedFloat64Array)->void:
    reset()
    if not valid(a):return
    t=a[1]
    remainder=a[2]
    alert=a[3]
    alarm=a[4]
    shy=a[5]
    refuge=Vector2(a[6],a[7])
    owl_yaw=a[8]
    cub_delay=a[9]
    for i:int in 5:
        var k:=10+i*8
        places[i]=Vector2(a[k],a[k+1])
        speeds[i]=Vector2(a[k+2],a[k+3])
        headings[i]=a[k+4]
        strides[i]=a[k+5]
        nods[i]=a[k+6]
        glances[i]=a[k+7]
