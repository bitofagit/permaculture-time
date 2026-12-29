extends Node3D
## Pip's errands are cosmetic. The mouse and butterfly are local actors,
## so watching a hunt or rewinding one never earns food or costs a crop.
const V:=preload("res://sim/valley.gd")
const W:=preload("res://sim/walk.gd")
const J:=preload("res://render_3d/joinery.gd")
const G:=preload("res://render_3d/orchard.gd")
const COAT:="a85629"
const PALE:="ffedc7"
const STRIPE:="5d372a"
const PITCH:="292724"
const BEATS:=[Vector2(-3.7,28.8),Vector2(1.6,28.5),Vector2(-.9,24.1),Vector2(1.2,26.9),Vector2(-6.,27.4)]
enum {PATROL,STALK,SPRING,WASH,FLUTTER,SNOOZE}
var task:=PATROL
var trip:=0
var age:=0.
var gait:=0.
var cat:=Node3D.new()
var head:MeshInstance3D
var brush:MeshInstance3D
var paws:Array[MeshInstance3D]=[]
var mouse:MeshInstance3D
var moth:=Node3D.new()
var wings:Array[MeshInstance3D]=[]
var here:=Vector2(-1.72,26.31)
var prey:=Vector2.ZERO
var leap_from:=Vector2.ZERO
var target:=Vector2.ZERO
var catches:=0

func part(j:J,p:Vector3,root:Node3D)->MeshInstance3D:
    var n:=MeshInstance3D.new()
    n.mesh=j.bake()
    root.add_child(n)
    n.position=p
    return n

func _ready()->void:
    add_child(cat)
    add_child(moth)
    var trunk:=J.new()
    trunk.cone(Vector3(0,0,-.257),Vector3(0,0,.175),.145,.117,COAT,12)
    trunk.cone(Vector3(0,-.017,.174),Vector3(0,.048,.237),.116,.078,PALE,10)
    for i:int in 4:
        var q:=Vector3(0,.011,-.202+i*.085)
        trunk.cone(q,q+Vector3.BACK*.024,.14-i*.005,.14-i*.005,STRIPE,11)
    part(trunk,Vector3.UP*.268,cat)
    var mask:=J.new()
    mask.cone(Vector3(0,0,-.09),Vector3(0,0,.061),.121,.145,COAT,11)
    mask.cone(Vector3(0,0,.06),Vector3(0,-.033,.121),.148,.081,COAT,11)
    mask.rod(Vector3(0,-.048,.083),Vector3(0,-.061,.142),.071,PALE,10)
    mask.cone(Vector3(0,-.021,.135),Vector3(0,-.034,.16),.022,.014,"b06b60")
    for s:float in [-1.,1.]:
        var ear:=Vector3(.083*s,.073,0)
        mask.cone(ear,ear+Vector3(.053*s,.147,0),.071,.007,STRIPE,5)
        var eye:=Vector3(.07*s,.013,.106)
        mask.rod(eye,eye+Vector3.BACK*.017,.028,"d9df72")
        mask.rod(eye+Vector3.BACK*.018,eye+Vector3.BACK*.023,.017,PITCH)
        for i:int in 3:mask.rod(Vector3(.039*s,-.057,.151),Vector3(.201*s,-.093+i*.031,.169),.0028,PALE,4)
    head=part(mask,Vector3(0,.371,.207),cat)
    var trail:=J.new()
    for i:int in 8:
        var p:=Vector3(0,i*.057,-.11*sin(i*.61)-.04*i)
        var q:=Vector3(0,(i+1)*.057,-.11*sin((i+1)*.61)-.04*(i+1))
        trail.rod(p,q,.037,COAT if i%2 else STRIPE)
    brush=part(trail,Vector3(0,.311,-.206),cat)
    var leg:=J.new()
    leg.cone(Vector3.ZERO,Vector3.DOWN*.185,.054,.03,COAT)
    leg.rod(Vector3(0,-.196,-.026),Vector3(0,-.196,.066),.039,PALE)
    for i:int in 4:paws.append(part(leg,Vector3(.078 if i%2 else -.078,.237,-.176 if i<2 else .152),cat))
    var grey:=J.new()
    grey.cone(Vector3.FORWARD*.083,Vector3.BACK*.094,.059,.019,"605449",9)
    for s:float in [-1.,1.]:grey.rod(Vector3(.038*s,.045,0),Vector3(.038*s,.049,.019),.025,"a07e7a")
    grey.rod(Vector3.FORWARD*.07,Vector3(.054,-.025,-.192),.006,"b68b75")
    mouse=part(grey,Vector3.ZERO,self)
    for side:float in [-1.,1.]:
        var wing:=J.new()
        wing.cone(Vector3.ZERO,Vector3(side*.093,0.,.028),.017,.054,"eda748",5)
        wing.rod(Vector3(side*.082,0.,.029),Vector3(side*.104,0.,.036),.055,"513831",5)
        wings.append(part(wing,Vector3.ZERO,moth))

## Switch Pip to a new activity. Reset the timer once on entry. The match in sync()
## below decides when the next activity begins.
func begin(next:int)->void:
    task=next
    age=0.
    if next==PATROL:trip=(trip+1)%BEATS.size()
    if next==STALK:prey=here+Vector2(1.48,0.).rotated(.83*trip)
    if next==SPRING:
        leap_from=here
        target=prey

## Try a step towards the destination. If a fixed object is in the way, try small
## turns to each side. Advance the walking pose only after a successful step.
func move_cat(to:Vector2,speed:float,dt:float,g:G)->void:
    var d:=to-here
    if d.length()<.03:return
    cat.rotation.y=lerp_angle(cat.rotation.y,atan2(d.x,d.y),minf(1.,dt*8.))
    var step:=d.limit_length(speed*dt)
    for angle:float in [0.,.86,-.86,1.61,-1.61]:
        var next:=here+step.rotated(angle)
        if g.clear_position(next):
            here=next
            gait+=step.length()*9.4
            break

func sync(w:W,g:G,dt:float)->void:
    age+=dt
    var old:=here
    var rise:=0.
    var night:=w.minute%1440<360 or w.minute%1440>1180
    match task:
        PATROL:
            var goal:Vector2=BEATS[trip]
            move_cat(goal,1.48,dt,g)
            if here.distance_to(goal)<.1 or age>6.:
                if night and trip%2:begin(SNOOZE)
                elif trip%2 and w.air().temp>6. and w.rain()==0:begin(FLUTTER)
                else:begin(STALK)
        STALK:
            var run:=(prey-here).normalized().rotated(.32*sin(age*5.))*.24*dt
            if g.clear_position(prey+run):prey+=run
            mouse.rotation.y=atan2(run.x,run.y)
            move_cat(prey,.56,dt,g)
            if here.distance_to(prey)<.87 and g.tool_clear(here,prey,false):begin(SPRING)
            elif age>4.:begin(PATROL)
        SPRING:
            var u:=minf(1.,age/.48)
            rise=sin(PI*u)*.324
            here=leap_from.lerp(target,u)
            if u>=1.:
                catches+=1
                begin(WASH)
        WASH:
            if age>2.6:begin(PATROL)
        FLUTTER:
            var b:Vector2=BEATS[trip]
            var p:=b+Vector2(1.4*sin(age*1.62),1.16*cos(age*2.45))
            move_cat(p,1.91,dt,g)
            moth.position=V.point(p,.71+.23*sin(4.*age))
            wings[0].rotation.z=1.18*sin(29.*age)
            wings[1].rotation.z=-wings[0].rotation.z
            rise=.26*pow(maxf(0.,cos(4.*age)),5.)
            if age>5.4:begin(PATROL)
        SNOOZE:
            if age>11.:begin(PATROL)
    mouse.visible=task in [STALK,SPRING]
    if mouse.visible:mouse.position=V.point(prey,.064)
    moth.visible=task==FLUTTER
    cat.position=V.point(here,rise+.01)
    var low:=task in [SNOOZE,STALK]
    cat.scale.y=.61 if task==SNOOZE else (.78 if low else 1.)
    head.rotation.x=.67+.14*sin(age*11.) if task==WASH else (-.51 if task==FLUTTER else .16*sin(age*3.))
    head.rotation.y=.22*sin(age*2.)
    brush.rotation.z=.38*sin(age*3.)
    brush.rotation.x=-.96 if low else -.23
    for j:int in 4:
        paws[j].rotation.x=(1. if j in [0,3] else -1.)*sin(gait)*(.65 if old!=here else .03)
        if j>=2 and rise>0.:paws[j].rotation.x=-rise*3.51
    if task==WASH:paws[2].rotation.x=-1.63+.26*sin(age*11.)
