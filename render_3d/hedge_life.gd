extends Node3D
## Each animal keeps its own position, attention and route even when nobody
## is looking. Decisions use independent repeatable sequences, never farm RNG.
const Body:=preload("res://render_3d/hedge_animal.gd")
const V:=preload("res://sim/valley.gd")
const R:=V.Reach
const W:=preload("res://sim/walk.gd")
const G:=preload("res://render_3d/orchard.gd")
const J:=preload("res://render_3d/joinery.gd")
const STEP:=1./30.
const TRAIL:=48
enum {FEED,MOVE,LOOK,FLEE,WAIT,HOME,REST,HUNT}
signal rustle(id:String)

class Resident:
    var id:int
    var kind:String
    var body:=Body.new()
    var home:Vector2
    var start:Vector2
    var pos:Vector2
    var goal:Vector2
    var danger:Vector2
    var last_print:Vector2
    var state:=0
    var sequence:=1
    var attention:=0.
    var alarm:=0.
    var delay:=0.
    var stay:=0.
    var listen:=0.
    var speed:=0.
    var heading:=0.
    var stride:=0.
    var watch:=0.
    var feed:=0.
    var height:=0.
    var ground:=0.
    var wing:=0.
    var bob:=0.
    var last_sound:=-30.
    var territory:=11.
    var shy:=1.
    var flight:=5.
    var roam:=1.
    var robin:=false
    var hunter:=false
    func draw()->float:
        sequence=(sequence*48271)%2147483647
        return float(sequence)/2147483647.

var animals:Array[Resident]=[]
var grove:G
var elapsed:=0.
var remainder:=0.
var print_nodes:Array[MeshInstance3D]=[]
var print_age:=PackedFloat64Array()
var cursor:=0
var observer:=Vector2.INF
var day_light:=1.
var wet:=0.
var noise:=0.
var hare:Resident

func setup(orchard:G)->void:
    grove=orchard
    # Home and first sighting are separate, so a startled animal has
    # somewhere familiar to return to after the player has moved on.
    hare=add("hare",Vector2(-67,-74),Vector2(-72,-68),18.)
    add("rabbit",Vector2(10.8,18.9),Vector2(3.6,20.8),10.)
    add("rabbit",Vector2(11.2,18.35),Vector2(4.85,20.1),10.)
    add("rabbit",Vector2(10.2,17.2),Vector2(7.95,18.7),9.)
    add("robin",Vector2(-2.5,18.9),Vector2(-1.27,22.28),6.)
    add("robin",Vector2(7.6,16.9),Vector2(7.3,17.5),5.)
    add("fox",Vector2(18.35,10.8),Vector2(14.5,13.3),18.)
    add("hare",Vector2(-10.6,5.8),Vector2(-9.15,8.4),12.)
    add("robin",Vector2(-7.2,10.3),Vector2(-5.2,10.5),6.)
    var pear:=W.Parish.AT[W.Parish.ORCHARD]
    add("robin",pear+Vector2(3.25,6.1),pear+Vector2(3.7,3.85),5.)
    add("robin",pear+Vector2(9.6,9.5),pear+Vector2(8.32,9.1),4.5)
    var reserve:=R.RUIN
    add("hare",reserve+Vector2(-8.,-10.),reserve+Vector2(-2.5,-8.6),14.)
    add("fox",reserve+Vector2(12.,-19.),reserve+Vector2(9.,-16.),19.)
    add("robin",reserve+Vector2(5.5,-8.),reserve+Vector2(2.7,-5.4),6.)
    var m:=J.new()
    for side:float in [-1.,1.]:
        m.cone(Vector3(.071*side,.01,.055),Vector3(.067*side,.006,.17),.031,.021,"5c4832",6)
        m.cone(Vector3(.043*side,.008,-.063),Vector3(.045*side,.008,-.012),.021,.022,"65513a",6)
    var shape:=m.bake()
    for i:int in TRAIL:
        var mark:=MeshInstance3D.new()
        mark.mesh=shape
        mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(mark)
        print_nodes.append(mark)
        print_age.append(0.)
    reset()

func clear_at(p:Vector2)->bool:
    if R.plot(p):
        if V.inside(p) or V.shed(p) or V.loading_bay(p):return false
        return grove.clear_position(p)
    return V.river_depth(p)<.075 and grove.can_walk(p)

func height_at(p:Vector2)->float:
    return V.height(p.x,p.y) if R.plot(p) else V.track_height(p)

func find_ground(p:Vector2)->Vector2:
    if clear_at(p):return p
    for j:int in 65:
        var q:=p+Vector2.from_angle(j*2.4)*(.38*sqrt(j+1.))
        if clear_at(q):return q
    return p

func add(kind:String,nest:Vector2,first:Vector2,radius:float)->Resident:
    var a:=Resident.new()
    a.id=animals.size()
    a.kind=kind
    a.robin=kind=="robin"
    a.hunter=kind=="fox"
    a.territory=radius
    a.start=find_ground(first)
    a.home=find_ground(nest)
    a.shy=(.62 if a.robin else (1.29 if kind=="hare" else (1.12 if a.hunter else 1.)))*(.91+.042*(a.id%5))
    a.flight=6.9 if kind=="hare" else (5.1 if a.robin else (6.25 if a.hunter else 4.3))
    a.roam=1.18 if a.hunter else (.65 if a.robin else .48)
    a.body.name=kind.capitalize()+" "+str(a.id+1)
    add_child(a.body)
    a.body.build(kind,a.id)
    animals.append(a)
    return a

func reset()->void:
    elapsed=0.
    remainder=0.
    cursor=0
    for i:int in print_nodes.size():
        print_age[i]=0.
        print_nodes[i].hide()
    for a:Resident in animals:
        a.sequence=19771+9733*a.id
        a.pos=a.start
        a.goal=a.pos
        a.last_print=a.pos
        a.danger=a.home
        a.state=FEED
        a.alarm=0.
        a.attention=0.
        a.stay=1.65+4.*a.draw()
        a.delay=0.
        a.listen=.071*a.draw()
        a.speed=0.
        a.stride=0.
        a.heading=a.draw()*TAU
        a.watch=0.
        a.feed=1.
        a.height=0.
        a.ground=height_at(a.pos)
        a.wing=0.
        a.bob=0.
        a.last_sound=-30.
        draw_body(a)

func change(a:Resident,mode:int,duration:float)->void:
    a.state=mode
    a.stay=duration
    if mode in [FEED,WAIT,REST,LOOK]:a.goal=a.pos

func route(a:Resident,aim:Vector2,distance:float)->Vector2:
    var shift:=(aim-a.pos).normalized()
    if shift.length_squared()<.1:shift=Vector2.from_angle(a.heading)
    var best:=a.pos
    var score:=-INF
    var turn:=1. if a.id%2 else -1.
    for off:float in [0.,.58,-.58,1.21,-1.21,1.82,-1.82,2.8]:
        var d:=shift.rotated(off*turn)
        var tip:=a.pos+d*distance
        if tip.distance_to(a.home)>a.territory+.5:
            tip=a.home+(tip-a.home).limit_length(a.territory)
        if not clear_at(tip) or (not a.robin and not clear_at(a.pos.lerp(tip,.32))):continue
        var value:=tip.distance_to(a.danger)-.21*tip.distance_to(a.home) if a.state==FLEE else -tip.distance_to(aim)
        if value>score:
            best=tip
            score=value
        if off==0. and a.state!=FLEE:break
    return best

func bolt(a:Resident,threat:Vector2)->void:
    var prior:=a.state
    a.danger=threat
    a.attention=1.
    a.alarm=6.+a.draw()*4.6
    change(a,FLEE,1.05+a.draw()*.91)
    var aim:=a.pos+(a.pos-threat).normalized()*5.+(a.home-a.pos).limit_length(1.65)
    a.goal=route(a,aim,a.flight*a.stay)
    if prior!=FLEE and elapsed-a.last_sound>5.:
        if a.pos.distance_to(observer)<15.:
            rustle.emit("smallbird_wings_flush" if a.robin else ("hare_bolt_grass" if a.kind=="hare" else "wildlife_escape_brush"))
        a.last_sound=elapsed

func sense(a:Resident)->void:
    var dist:=observer.distance_to(a.pos)
    var threat:=observer
    var fear:=(2.15+noise*8.45)*a.shy
    var worry:=(5.1+noise*9.6)*a.shy
    var warning:=false
    var prey:=Vector2.INF
    var gap:=13.
    for b:Resident in animals:
        if a==b or a.pos.distance_squared_to(b.pos)>196.:continue
        var d:=a.pos.distance_to(b.pos)
        if b.hunter and not a.hunter and d<6.6 and d<dist:
            threat=b.pos
            dist=d
            fear=4.85
            worry=6.7
        if a.hunter and not b.hunter and not b.robin and d<gap:
            gap=d
            prey=b.pos
        if a.kind==b.kind and not a.hunter and b.state==FLEE and d<4.6 and a.alarm<=0.:
            warning=true
    if a.state==FLEE:
        if a.stay<=0. or a.pos.distance_to(a.goal)<.29:
            change(a,WAIT,1.1+a.draw())
        elif dist<fear and (a.goal-threat).length_squared()<dist*dist:bolt(a,threat)
        return
    if dist<fear and (a.state!=WAIT or a.stay<=.3 or dist<1.):
        bolt(a,threat)
        return
    if a.alarm>0.:
        if dist<worry:a.alarm=maxf(a.alarm,2.5)
        a.danger=threat if dist<worry else a.danger
        if a.state!=WAIT:change(a,WAIT,1.)
        return
    if warning or dist<worry:
        if a.delay>0. and not warning and noise<=.18 and dist>fear+1.:
            a.attention=maxf(0.,a.attention-.092)
            return
        if a.state!=LOOK:
            a.danger=threat
            change(a,LOOK,.9+a.draw()*.91)
        a.danger=threat
        a.attention=minf(1.,a.attention+.13)
        # A motionless observer can slowly regain an animal's trust.
        if a.stay>0. or noise>.18 or dist<fear+1.:return
        if a.delay<=0.:
            a.delay=3.7
            change(a,FEED,2.+a.draw())
        return
    a.attention=maxf(0.,a.attention-.092)
    if a.state in [WAIT,LOOK] and a.pos.distance_to(a.home)>2.:
        change(a,HOME,12.)
        a.goal=route(a,a.home,minf(5.,a.pos.distance_to(a.home)))
        return
    if a.hunter and day_light<.29 and prey.is_finite() and a.pos.distance_to(a.home)<a.territory-.5:
        if a.state!=HUNT or a.stay<=0.:
            change(a,HUNT,1.35)
            a.goal=route(a,prey,minf(3.,gap))
        return
    if a.stay>0. and (a.state in [FEED,REST] or a.pos.distance_to(a.goal)>.19):return
    var resting:=(day_light<-.12 if a.robin else (day_light>.28 if a.hunter else day_light>.65))
    resting=resting or wet>.55
    if a.pos.distance_to(a.home)>(1.25 if resting else a.territory*.76):
        change(a,HOME,11.)
        a.goal=route(a,a.home,minf(4.,a.pos.distance_to(a.home)))
    elif resting and a.draw()<.84:
        change(a,REST,4.5+10.*a.draw())
    elif a.state in [FEED,REST,WAIT,LOOK] or a.draw()<.21:
        var length:=(.75+a.draw()*3.4)*(.59 if a.robin else 1.)
        var q:=a.pos+Vector2.from_angle(TAU*a.draw())*length
        change(a,MOVE,2.+length/a.roam)
        a.goal=route(a,q,length)
    else:change(a,FEED,2.4+a.draw()*5.8)

func print_pair(a:Resident)->void:
    if a.robin or a.pos.distance_squared_to(a.last_print)<.81:return
    var n:=print_nodes[cursor]
    a.last_print=a.pos
    n.position=Vector3(a.pos.x,a.ground+.014,a.pos.y)
    var u:=Vector2(sin(a.heading),cos(a.heading))
    var along:=height_at(a.pos+u*.14)-a.ground
    var cross_grade:=height_at(a.pos+Vector2(u.y,-u.x)*.12)-a.ground
    n.rotation=Vector3(-atan2(along,.14),a.heading,atan2(cross_grade,.12))
    n.visible=true
    print_age[cursor]=42.
    cursor=(cursor+1)%TRAIL

func move_animal(a:Resident)->void:
    var delta:=a.goal-a.pos
    var walking:=a.state in [HOME,FLEE,MOVE,HUNT] and delta.length_squared()>.0036
    var aim:=delta if walking else a.danger-a.pos
    var threat:=a.state in [WAIT,LOOK]
    if (walking or threat) and aim.length_squared()>.0001:
        a.heading=rotate_toward(a.heading,atan2(aim.x,aim.y),STEP*(10.9 if a.state==FLEE else 4.4))
    var velocity:=0.
    if walking:
        velocity=a.roam
        if a.state==HUNT:velocity=2.42
        elif a.state==HOME:velocity*=1.77
        elif a.state==FLEE:velocity=a.flight
        var forward:=Vector2(sin(a.heading),cos(a.heading))
        velocity*=clampf(forward.dot(delta.normalized())*1.5,0.,1.)
    a.speed=move_toward(a.speed,velocity,STEP*(17. if a.state==FLEE else 5.8))
    var flying:=a.robin and a.state==FLEE and delta.length()>.41
    if a.robin:
        a.wing=move_toward(a.wing,1. if flying else 0.,STEP*5.)
        a.height=move_toward(a.height,1.9 if flying else 0.,STEP*3.95)
    if a.speed>.001 and walking:
        var d:=minf(STEP*a.speed,delta.length())
        var tip:=a.pos+Vector2(sin(a.heading),cos(a.heading))*d
        var free:=a.robin and a.height>.44
        if not free and not clear_at(tip):
            a.goal=route(a,a.goal,maxf(.7,delta.length()))
            a.speed=0.
            # Give a sharp turn a chance before trying the same obstacle.
            if a.goal.distance_to(a.pos)<.1:change(a,WAIT,.6)
        else:
            a.pos=tip
            a.stride+=d
            a.ground=height_at(a.pos)
            if a.state==FLEE and a.pos.distance_squared_to(observer)<30.*30.:print_pair(a)
    a.watch=move_toward(a.watch,1. if threat else .09,STEP*4.3)
    a.feed=move_toward(a.feed,1. if a.state==FEED else 0.,STEP*4.6)
    a.bob=move_toward(a.bob,1. if a.state==REST else 0.,STEP*1.3)

func draw_body(a:Resident)->void:
    a.body.position=Vector3(a.pos.x,a.ground+a.height+.012,a.pos.y)
    a.body.rotation.y=a.heading
    # The camera and graphics preset never affect the underlying route.
    a.body.visible=not observer.is_finite() or a.pos.distance_squared_to(observer)<12100.
    if a.body.visible:
        a.body.scale.y=1.-.21*a.bob
        a.body.pose(elapsed+a.id*7.13,a.stride,a.speed,a.watch,a.feed,a.wing)

func sync(w:W,eye:Vector2,dt:float,loud:float)->void:
    observer=eye
    noise=clampf(loud,0.,1.)
    day_light=w.sun_direction().y
    wet=w.rain()
    remainder+=clampf(dt,0.,.25)
    var loops:=floori(remainder/STEP+.000001)
    remainder-=loops*STEP
    for tick:int in loops:
        elapsed+=STEP
        for a:Resident in animals:
            a.stay=maxf(0.,a.stay-STEP)
            a.alarm=maxf(0.,a.alarm-STEP)
            a.listen-=STEP
            a.delay=maxf(0.,a.delay-STEP)
            if a.listen<=0.:
                a.listen=.09+.048*a.draw()
                sense(a)
            move_animal(a)
    for a:Resident in animals:draw_body(a)
    for i:int in TRAIL:
        if print_age[i]<=0.:continue
        print_age[i]=maxf(0.,print_age[i]-loops*STEP)
        print_nodes[i].visible=print_age[i]>0.
        print_nodes[i].scale=Vector3.ONE*maxf(.001,smoothstep(0.,7.,print_age[i]))

# A separate optional member of a save slot keeps these transient encounters
# outside the crop solver and compatible with the old timeline and ledgers.
func tracks()->PackedFloat64Array:
    var data:=PackedFloat64Array([float(cursor)])
    for a:Resident in animals:data.append_array(PackedFloat64Array([a.last_print.x,a.last_print.y]))
    for i:int in TRAIL:
        var node:=print_nodes[i]
        if print_age[i]<=0.:continue
        data.append_array(PackedFloat64Array([float(i),print_age[i],node.position.x,node.position.y,
            node.position.z,node.rotation.x,node.rotation.y,node.rotation.z]))
    return data

func recall_tracks(data:PackedFloat64Array)->void:
    var first:=1+animals.size()*2
    if data.size()<first or (data.size()-first)%8!=0 or data.size()>first+8*TRAIL:return
    for v:float in data:
        if not is_finite(v) or absf(v)>1200.:return
    if data[0]<0. or data[0]>=TRAIL:return
    for j:int in range(first,data.size(),8):
        if data[j]<0. or data[j]>=TRAIL or data[j+1]<=0. or data[j+1]>42.:return
    cursor=int(data[0])
    for a:Resident in animals:a.last_print=Vector2(data[1+2*a.id],data[2+2*a.id])
    for j:int in range(first,data.size(),8):
        var index:=int(data[j])
        var node:=print_nodes[index]
        print_age[index]=data[j+1]
        node.position=Vector3(data[j+2],data[j+3],data[j+4])
        node.rotation=Vector3(data[j+5],data[j+6],data[j+7])
        node.show()

const STRIDE:=23
func pack()->PackedFloat64Array:
    var r:=PackedFloat64Array([1.,elapsed,remainder])
    for a:Resident in animals:
        r.append_array(PackedFloat64Array([a.pos.x,a.pos.y,a.goal.x,a.goal.y,a.danger.x,a.danger.y,
            a.state,a.sequence,a.attention,a.alarm,a.delay,a.stay,a.listen,a.speed,a.heading,a.stride,
            a.watch,a.feed,a.height,a.wing,a.bob,a.last_sound,float(a.id)]))
    return r

func valid(data:PackedFloat64Array)->bool:
    if data.size()!=3+STRIDE*animals.size() or data[0]!=1.:return false
    for v:float in data:
        if not is_finite(v) or absf(v)>2200000000.:return false
    if data[1]<0. or absf(data[2])>STEP:return false
    for a:Resident in animals:
        var i:=3+a.id*STRIDE
        if data[i+22]!=float(a.id) or int(data[i+6]) not in range(8):return false
        if data[i+7]<1. or data[i+7]>=2147483647.:return false
        for k:int in [0,2]:
            if Vector2(data[i+k],data[i+k+1]).distance_to(a.home)>a.territory+6.:return false
        if absf(data[i+13])>8. or absf(data[i+18])>2.2:return false
        for k:int in [8,16,17,19,20]:
            if data[i+k]<0. or data[i+k]>1.:return false
    return true

func restore(data:PackedFloat64Array)->void:
    reset()
    if not valid(data):return
    elapsed=data[1]
    remainder=data[2]
    for a:Resident in animals:
        var i:=3+a.id*STRIDE
        a.pos=Vector2(data[i],data[i+1])
        a.last_print=a.pos
        a.goal=Vector2(data[i+2],data[i+3])
        a.danger=Vector2(data[i+4],data[i+5])
        a.state=int(data[i+6])
        a.sequence=int(data[i+7])
        a.attention=data[i+8]
        a.alarm=data[i+9]
        a.delay=data[i+10]
        a.stay=data[i+11]
        a.listen=data[i+12]
        a.speed=data[i+13]
        a.heading=data[i+14]
        a.stride=data[i+15]
        a.watch=data[i+16]
        a.feed=data[i+17]
        a.height=data[i+18]
        a.wing=data[i+19]
        a.bob=data[i+20]
        a.last_sound=data[i+21]
        a.ground=height_at(a.pos)
        draw_body(a)
