extends Node3D
## Foot-level dogs and a disposable scent trail. Bracken is still the
## working collie in the stock simulation. Pip is a scruffy yard terrier.
const Road:=preload("res://render_3d/rides.gd")
const Run:=preload("res://sim/rat_run.gd")
const Pup:=preload("res://render_3d/scruff.gd")
const J:=Pup.J
const V:=Road.V
const I:=Road.I
var pip:=Pup.new()
var locals:Array[Pup]=[]
var rats:Array[Pup]=[]
var eye:=Camera3D.new()
var track:Run
var stage:=Node3D.new()
var now:=0.
var stay:=0.
var mode:="play"
var destination:=Vector2.INF
var last:=Vector2.INF
var at:=Vector2.INF
var heading:=Vector2.UP
var count:=0
var view_dir:=Vector2.ZERO
var camera_place:=Vector3.INF
var menu_word:=""
var props:Array[ArrayMesh]=[]
var markers:Array[MeshInstance3D]=[]
var lost_time:=0.

func build()->void:
    add_child(pip)
    pip.build("AB5D32")
    pip.name="Pip"
    add_child(eye)
    eye.near=.06
    eye.far=800.
    for i:int in 2:
        var dog:=Pup.new()
        add_child(dog)
        dog.build("524443" if i==0 else "C88C49")
        dog.scale=Vector3.ONE*(1.12 if i==0 else 1.41)
        locals.append(dog)
    add_child(stage)
    for k:int in 6:props.append(prop(k))
    for i:int in 3:
        var rat:=Pup.new()
        stage.add_child(rat)
        rat.build(str(["695255","544550","815F49"][i]),true)
        rats.append(rat)
        var marker:=J.new()
        marker.cone(Vector3.ZERO,Vector3.UP*.105,.01,.082,"FFD477",5)
        var n:=MeshInstance3D.new()
        stage.add_child(n)
        n.mesh=marker.bake()
        n.set_meta("rat_marker",true)
        markers.append(n)
    stage.hide()

func clear_at(p:Vector2,w:Road.W,g:Road.G,e:Road.E)->bool:
    if Road.water(p) or V.Reach.indoors(p,1.) or w.holding.fields.solid(p):return false
    if V.Reach.plot(p):
        if V.inside(p) or V.shed(p) or not g.clear_position(p):return false
        if p.distance_squared_to(w.holding.MERE)<3.61 and w.holding.pond:return false
        for s:Vector3 in g.solids:
            if p.distance_squared_to(Vector2(s.x,s.y))<pow(s.z+.48,2) and not w.holding.fields.removed(Vector2(s.x,s.y)):return false
    return e.passable(p,.78)

func safe(p:Vector2,w:Road.W,g:Road.G)->bool:
    if not g.can_walk(p) or Road.water(p) or w.holding.fields.solid(p):return false
    for i:int in 4:
        if w.ings.parks[i].distance_squared_to(p)<(5. if i>1 else 1.4):return false
    return not V.Reach.plot(p) or g.clear_position(p)

func park(t:float,friend:Vector2)->void:
    for i:int in locals.size():
        var dog:=locals[i]
        var u:=t*.37+i*PI
        var p:=I.ORCHARD+Vector2(cos(u)*3.6,sin(u)*2.4)
        var meet:=p.distance_squared_to(friend)<16.
        var dir:=p.direction_to(friend) if meet else Vector2(-sin(u),cos(u))
        dog.position=V.point(p)
        dog.rotation.y=atan2(dir.x,dir.y)
        dog.pose(.0 if last==Vector2.INF else minf(.05,t-now),t,1.36,"greet" if meet else "walk")

func everyday(w:Road.W,g:Road.G,dt:float,driving:bool)->void:
    if track:return
    var p:=w.player
    park(now+dt,at)
    now+=dt
    var walking:=last.is_finite() and last.distance_squared_to(p)>.00002
    if walking:heading=last.direction_to(p)
    last=p
    stay=0. if walking else stay+dt
    var yard:=Vector2(3.8,19.5)
    var loose:=w.ings.dogs
    var near_park:=p.distance_to(I.ORCHARD)<10.
    var town:=I.town(p)
    if not loose or driving:
        mode="rest" if fmod(now,23.)<13. else "play"
        destination=yard+Vector2(cos(now*1.24),sin(now*.82))*2. if mode=="play" else yard
    elif near_park and stay>1.3:
        var a:=locals[floori(now/8.)%2].position
        mode="greet" if fmod(now,8.)<4. else "play"
        destination=Vector2(a.x,a.z)+Vector2.from_angle(now*1.7)*(.72 if mode=="greet" else 1.54)
    elif town or V.Reach.indoors(p):
        mode="sit" if stay>.65 else "heel"
        destination=p-heading*1.22+heading.orthogonal()*.72
    elif w.holding.dog and not w.holding.herd and stay>2. and stay<10.:
        mode="play"
        destination=p-Vector2(cos(now*1.4)*2.45,sin(now*1.4)*2.13)
    elif walking or stay<1.25:
        mode="follow"
        destination=p-heading*1.62+heading.orthogonal()*.94
    elif stay>13. and fmod(stay,24.)>13.:
        mode="rest"
        destination=p-heading*1.26+heading.orthogonal()*1.21
    else:
        mode="play" if fmod(now,10.)<4. else "sniff"
        var a:=now*1.29 if mode=="play" else floorf(now*.56)
        destination=p+Vector2(cos(a)*2.48,sin(a)*1.94)
    if not at.is_finite() or at.distance_to(destination)>32. or lost_time>2.2:
        at=destination
        for k:int in 20:
            if safe(at,w,g):break
            at=(p if loose and not driving else yard)+Vector2.from_angle(k*2.4)*(1.4+.14*k)
        lost_time=0.
    var v:=destination-at
    var pace:=minf(9.4,maxf(1.,v.length()*3.4))
    var next:=at.move_toward(destination,dt*pace)
    if not safe(next,w,g):
        next=at
        for turn:float in [.84,-.84,1.47,-1.47]:
            var q:=at+v.normalized().rotated(turn)*dt*pace
            if safe(q,w,g):
                next=q
                break
        if at.distance_to(p)>6. and loose:lost_time+=dt
    else:lost_time=0.
    var step:=next-at
    at=next
    pip.position=V.point(at)
    var look:=step if step.length()>.001 else p-at
    pip.rotation.y=lerp_angle(pip.rotation.y,atan2(look.x,look.y),1.-exp(-dt*9.))
    pip.pose(dt,now,step.length()/maxf(.001,dt),mode)
    pip.visible=at.distance_squared_to(p)>.43

func prop(k:int)->ArrayMesh:
    var m:=J.new()
    match k:
        Run.BALE:
            m.box(Vector3(0,.36,0),Vector3(.94,.72,.71),"D5A241")
            for j:int in 8:m.beam(Vector3(-.48,.06+.081*j,.36),Vector3(.48,.052+.081*j,.36),.027,"EDBC5B")
            for s:float in [-.26,.26]:m.box(Vector3(s,.36,0),Vector3(.057,.74,.75),"79532A")
        Run.LOG:
            m.rod(Vector3(-1.52,.18,0),Vector3(1.52,.18,0),.19,"734B30",9)
            for s:float in [-1.,1.]:m.rod(Vector3(s*1.52,.18,0),Vector3(s*1.55,.18,0),.156,"EAC58D",9)
        Run.BARREL:
            m.rod(Vector3.ZERO,Vector3.UP*.76,.35,"925834",12)
            for y:float in [.06,.56,.69]:m.rod(Vector3.UP*y,Vector3.UP*(y+.053),.36,"344544",12)
        Run.BOARD:
            m.box(Vector3(0,.17,.04),Vector3(1.22,.31,.24),"664631")
            for a:int in 4:
                var x:=(a-1.5)*.282
                m.prism(Vector3(x,.04,-1.6),Vector3(x,.43,.11),Vector3.RIGHT*.134,Vector3.UP*.041,"DFB678" if a%2 else "C08A55")
        Run.STICKS:
            for j:int in 4:
                var a:=Vector3(.04*j,.055,.12*j)
                for s:float in [-1.,1.]:m.beam(a+Vector3(.41*s,0,-.22),a,.053,"E3B466")
        Run.HOLE:
            m.cone(Vector3.DOWN*.06,Vector3.UP*.21,1.17,.68,"6E4C30",12)
            m.rod(Vector3.UP*.21,Vector3.UP*.23,.46,"241D1B",10)
            for j:int in 8:
                var a:=Vector3(.64*cos(j),.17,.64*sin(j))
                m.cone(a,a+Vector3(-.12,.44,-.11),.109,.007,"839042")
    return m.bake()

func begin(w:Road.W,g:Road.G,e:Road.E,retry:=false)->bool:
    var trial:=Run.new()
    var seed_id:=count if retry else count+1
    var centre:=w.player if I.owns(w.player) else V.SPAWN
    if not trial.plan(w,centre,clear_at.bind(w,g,e),seed_id):
        if not trial.plan(w,V.SPAWN,clear_at.bind(w,g,e),seed_id):return false
    count=seed_id
    end()
    track=trial
    view_dir=track.direction(0)
    camera_place=Vector3.INF
    for f:Vector3 in track.furniture:
        var item:=MeshInstance3D.new()
        item.mesh=props[int(f.z)]
        stage.add_child(item)
        item.position=V.point(track.at_lane(f.x,f.y),.04)
        var d:=track.direction(f.x)
        item.rotation.y=atan2(d.x,d.y)
    # A filigree of scents, baked as one mesh instead of hundreds of nodes.
    var path:=J.new()
    for i:int in range(0,track.way.size()-2,4):
        var a:=V.point(track.way[i],.21)
        var b:=V.point(track.way[i+1],.24)
        var dir:=(b-a).normalized().cross(Vector3.UP)
        for s:float in [-1.,1.]:path.beam(a+s*.15*dir,b,.044,"F1CB6E")
    var ribbon:=MeshInstance3D.new()
    ribbon.mesh=path.bake()
    stage.add_child(ribbon)
    pip.show()
    stage.show()
    eye.make_current()
    chase(.0,Vector2.ZERO)
    return true

func end()->void:
    track=null
    stage.hide()
    for child:Node in stage.get_children():
        if child is Pup or child.has_meta("rat_marker"):continue
        stage.remove_child(child)
        child.queue_free()
    at=Vector2.INF

func chase(dt:float,stick:Vector2)->void:
    var r:=track
    r.tick(dt,stick)
    now+=dt
    var s:=r.metres
    var dir:=r.direction(s)
    var p:=r.at_lane(s,r.side)
    pip.position=V.point(p,r.up+.045)
    pip.rotation.y=atan2(dir.x,dir.y)-r.slip*.063
    pip.pose(dt,now,r.speed if not r.finish else 0.,"walk" if not r.finish else "sit",r.up)
    for i:int in 3:
        rats[i].visible=r.rat[i]>=0. and r.active(i)
        markers[i].visible=rats[i].visible
        if not rats[i].visible:continue
        var d:=r.direction(r.rat[i])
        rats[i].position=V.point(r.at_lane(r.rat[i],r.offset[i]),.045)
        rats[i].rotation.y=atan2(d.x,d.y)
        rats[i].pose(dt,now,8. if not r.ready else 0.,"follow")
        markers[i].position=rats[i].position+Vector3.UP*(.87+.07*sin(now*6.+i))
    var ahead:=r.point(s-1.).direction_to(r.point(s+4.))
    view_dir=view_dir.lerp(ahead,1.-exp(-dt*7.)).normalized()
    var base:=V.point(p)
    var follow:=view_dir*3.1
    # Collapse the boom near masonry and trees. A low, banked view
    # conveys the rush without changing the simulation's time scale.
    for j:int in range(1,10):
        if not r.is_open(p-follow*j*.1):
            follow*=maxf(.27,(j-1)*.1)
            break
    var dest:=V.point(p-follow,1.49+r.up*.5+maxf(0.,2.1-follow.length())*.46)
    if not camera_place.is_finite() or not r.is_open(Vector2(camera_place.x,camera_place.z)):camera_place=dest
    camera_place=camera_place.lerp(dest,1.-exp(-dt*18.))
    eye.position=camera_place
    var aim:=base+Vector3(view_dir.x*3.6,.37+r.up*.37,view_dir.y*3.6)
    eye.look_at(aim,Vector3.UP)
    eye.rotate_object_local(Vector3.BACK,clampf(-view_dir.cross(dir)*.16-r.slip*.012,-.144,.144))
    eye.fov=lerpf(eye.fov,67.+r.speed*1.36,1.-exp(-dt*6.))
