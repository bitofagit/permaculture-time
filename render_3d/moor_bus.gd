extends Node3D
## A free community minibus. The same vehicle runs without a passenger.
## Waiting at a stop skips to its next departure. Never use the farm's
## vehicle slots for the bus or the player's parked quad will move.
const V:=preload("res://sim/valley.gd")
const Road:=preload("res://sim/moor_road.gd")
const J:=preload("res://render_3d/joinery.gd")
var route:=Road.new()
var coach:=Node3D.new()
var shelters:Array[MeshInstance3D]=[]
var tyres:Array[Node3D]=[]
var panels:Array[Label3D]=[]
var along:=0.
var way:=1
var halt:=6.
var riding:=false
var speed:=0.
var elapsed:=0.
var turn:=0.
var terminal:=0
var destination:=1

func mesh(host:Node3D,m:J)->MeshInstance3D:
    var node:=MeshInstance3D.new()
    host.add_child(node)
    node.mesh=m.bake()
    return node

func text(host:Node3D,at:Vector3,angle:float,words:String,px:float)->Label3D:
    var label:=Label3D.new()
    label.font=preload("res://art/DMSans.ttf")
    label.position=at
    label.rotation.y=angle
    label.font_size=42
    label.pixel_size=px
    label.text=words
    label.outline_size=3
    label.modulate=Color("FFE6AD")
    label.visibility_range_end=52.
    label.double_sided=false
    host.add_child(label)
    return label

func build()->void:
    name="The six to Moor End"
    for i:int in 2:
        var shelter:=J.new()
        var base:=V.point(Road.STOPS[i])
        var side:=-1. if i else 1.
        var roof:=base+Vector3(-.61,2.57,0)
        shelter.box(roof,Vector3(2.05,.21,4.95),"3A5046")
        shelter.box(base+Vector3(-1.43,1.19,0),Vector3(.16,2.6,4.67),"477468")
        for k:int in 9:
            shelter.box(base+Vector3(-1.32,1.19,k*.53-2.11),Vector3(.059,2.52,.06),"31584C")
        for z:float in [-2.24,2.24]:
            shelter.box(base+Vector3(.18,1.19,z),Vector3(.12,2.6,.12),"32483C")
            shelter.box(base+Vector3(-.67,.43,z),Vector3(1.64,.88,.12),"906647")
        shelter.box(base+Vector3(-.86,.48,0),Vector3(.74,.15,4.45),"B78352")
        var board:=base+Vector3(.22,2.31,0)
        shelter.box(board,Vector3(.14,.43,4.64),"1E4038")
        var header:=text(self,board+Vector3.RIGHT*.081,PI*.5,"6    "+Road.NAMES[1-i].to_upper()+"     /     FREE",.0066)
        var post:=base+Vector3(.46,0,side*2.72)
        shelter.rod(post-Vector3.UP*.4,post+Vector3.UP*3.09,.066,"374440")
        shelter.box(post+Vector3.UP*2.97,Vector3(.65,.76,.12),"A53729")
        for face:float in [-1.,1.]:
            text(self,post+Vector3(0,2.97,face*.07),0. if face>0 else PI,"6",.014)
        shelters.append(mesh(self,shelter))
        header.reparent(shelters[-1])
    add_child(coach)
    var bus:=J.new()
    bus.box(Vector3(0,.89,0),Vector3(2.24,1.11,5.88),"20615B")
    bus.box(Vector3(0,1.37,0),Vector3(2.29,.14,5.94),"C79745")
    bus.box(Vector3(0,1.97,0),Vector3(2.19,1.06,5.8),"344E54")
    bus.box(Vector3(0,2.61,0),Vector3(2.31,.32,5.99),"EAD8AD")
    bus.box(Vector3(0,2.81,0),Vector3(2.14,.16,5.77),"D4BB8D")
    # Fold-out passenger door, step, wing mirrors and a cream route stripe.
    for s:float in [-1.,1.]:
        bus.box(Vector3(s*1.131,.69,0),Vector3(.03,.091,5.74),"E0C088")
        bus.box(Vector3(s*1.13,1.36,-1.16),Vector3(.05,2.24,.86),"293F3E")
        for k:float in [-1.,1.]:
            bus.box(Vector3(s*1.17,1.44,-1.16+.2*k),Vector3(.026,1.88,.34),"607879")
        bus.box(Vector3(s*1.16,.39,-1.16),Vector3(.23,.07,.84),"CAA262")
        bus.rod(Vector3(s*1.04,2.34,-2.37),Vector3(s*1.44,2.34,-2.59),.038,"2C3935")
        bus.box(Vector3(s*1.44,2.16,-2.59),Vector3(.17,.42,.076),"263835")
        text(coach,Vector3(s*1.16,1.,.55),PI*.5*s,"MOOR     •     END",.0052)
        for k:int in 6:
            bus.box(Vector3(s*1.094,1.96,-2.86+k*1.144),Vector3(.088,1.08,.095),"F0D9AF")
        bus.box(Vector3(0,2.42,s*2.98),Vector3(2.11,.43,.11),"21392E")
        panels.append(text(coach,Vector3(0,2.42,s*3.045),PI if s<0. else 0.,"",.0057))
        bus.box(Vector3(0,.48,s*2.96),Vector3(2.31,.16,.13),"333C37")
        bus.rod(Vector3(s*.8,.91,-2.94),Vector3(s*.8,.91,-3.02),.154,"FFF5BB",10)
        bus.box(Vector3(s*.82,.95,2.96),Vector3(.19,.42,.112),"D1412C")
        for j:int in 3:
            bus.box(Vector3(s*1.103,1.58,-1.12+j*1.14),Vector3(.021,.28,.6),"6D6260")
        for z:float in [-1.94,1.94]:
            var wheel:=J.new()
            wheel.rod(Vector3.LEFT*.13,Vector3.RIGHT*.13,.447,"242C2E",16)
            wheel.rod(Vector3.ZERO,Vector3.RIGHT*.18*s,.24,"B09354",12)
            for k:int in 5:
                var pin:=Vector3(0,.155,0).rotated(Vector3.RIGHT,k*TAU/5.)
                wheel.rod(pin,pin+Vector3.RIGHT*.198*s,.032,"413D35")
            var node:=mesh(coach,wheel)
            node.position=Vector3(s*1.04,.447,z)
            tyres.append(node)
    mesh(coach,bus)
    pose(0.)

func board(i:int)->void:
    terminal=i
    destination=1-i
    way=1 if i==0 else -1
    along=0. if i==0 else route.length
    speed=0.
    halt=1.4
    elapsed=0.
    turn=0.
    riding=true
    pose(0.)

func pose(dt:float)->void:
    var p:=route.at(along)
    var d:=route.direction(along)*way
    var nose:=V.point(p+d*1.65)
    var rear:=V.point(p-d*1.65)
    coach.position=(nose+rear)*.5
    coach.rotation=Vector3(atan((nose.y-rear.y)/3.3),atan2(-d.x,-d.y)+PI*turn,0.)
    var notice:="6   "+Road.NAMES[1-terminal].to_upper()
    for panel:Label3D in panels:
        if panel.text!=notice:panel.text=notice
    for wheel:Node3D in tyres:wheel.rotation.x-=speed*dt/.447

## Acceleration and braking are distance based. At a terminus the
## vehicle turns in the lay-by and waits before its return run.
func run(dt:float,walker:Vector2=Vector2.INF)->bool:
    elapsed+=dt
    if halt>0.:
        halt=maxf(0.,halt-dt)
        turn=minf(turn,smoothstep(3.5,6.5,halt))
        pose(dt)
        return false
    var left:=route.length-along if way>0 else along
    var bend:=route.direction(along).dot(route.direction(along+way*12.))
    var limit:=14.5 if bend>.95 else 8.
    # Look down the bend before braking. Anyone walking along the
    # carriageway gets right of way, including a farmer driving a quad.
    if walker.is_finite() and walker.distance_squared_to(route.at(along))<37.*37.:
        for j:int in range(1,34):
            if walker.distance_squared_to(route.at(along+j*way))<2.5*2.5:
                limit=minf(limit,sqrt(2.*6.*maxf(0.,float(j)-5.)))
                break
    speed=move_toward(speed,minf(limit,sqrt(2.*5.1*left)),dt*(5.8 if speed>limit or left<24. else 3.9))
    var stop:=left<=maxf(.06,dt*speed)
    along+=way*minf(left,speed*dt)
    if stop:
        along=route.length if way>0 else 0.
        terminal=1-terminal
        way= -way
        halt=8.
        turn=1.
        speed=0.
    pose(dt)
    return stop

func arrive()->Vector2:
    # A second interact skips the ride, arriving at the same bus stand.
    terminal=destination
    along=route.length if terminal else 0.
    way=1 if terminal==0 else -1
    halt=8.
    turn=1.
    speed=0.
    riding=false
    pose(0.)
    return Road.STOPS[terminal]+Vector2(.98,3.98 if terminal else -3.98)

## A narrow bus stop can get between the third-person camera and the
## farmer. Cut away the obstructing mesh only for that sightline.
func sightline(eye:Vector3,target:Vector3)->void:
    for j:int in 2:
        var box:=AABB(V.point(Road.STOPS[j])+Vector3(-1.7,0.,-2.59),Vector3(2.32,2.81,5.18))
        shelters[j].visible=box.intersects_segment(eye,target)==null
    var body:=AABB(Vector3(-1.18,.22,-3.1),Vector3(2.36,2.74,6.2))
    coach.visible=riding or body.intersects_segment(coach.to_local(eye),coach.to_local(target))==null

func follow(camera:Camera3D,look:float,pitch:float)->void:
    var a:=coach.position+Vector3.UP*1.82
    var dir:=Vector3.BACK.rotated(Vector3.UP,coach.rotation.y+look+.24)
    var target:=a+dir*10.9*cos(pitch)-Vector3.UP*10.9*sin(pitch)
    target.y=maxf(target.y,V.height(target.x,target.z)+1.15)
    camera.position=target
    camera.look_at(a)
    camera.fov=64.
