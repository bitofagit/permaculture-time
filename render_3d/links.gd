extends Node3D
## The club keeps its greens and its golfers. The riders gather in
## the rough and tie rags to sticks only for the duration of a dare.
const V:=preload("res://sim/valley.gd")
const J:=preload("res://render_3d/joinery.gd")
const Race:=preload("res://sim/links_race.gd")
const C:=Race.Course
const Fleet:=preload("res://render_3d/fleet.gd")
var bikes:Array[Fleet]=[]
var race:Race
var beacon:=Node3D.new()
var timer:=0.
var hole_times:Array[float]=[]
var round_time:=0.

func _init()->void:
    for n:int in C.ORDER.size():
        var index:=C.ORDER[n]
        var distance:=C.TEES[index].distance_to(C.GREENS[index])
        var onward:=C.GREENS[index].distance_to(C.TEES[C.ORDER[(n+1)%C.ORDER.size()]])
        var seconds:=6.*ceili(distance/54.)+distance/1.94+maxf(1.,onward/1.94)
        hole_times.append(seconds)
        round_time+=seconds
const Road:=preload("res://sim/moor_road.gd")
const Actor:=preload("res://render_3d/walker.gd")
var equipment:MeshInstance3D
var hangout:=Node3D.new()
var riders:Array[MeshInstance3D]=[]
var players:Array[Actor]=[]
var balls:Array[MeshInstance3D]=[]
var clubs:Array[Node3D]=[]
var crew:Array[Actor]=[]
var parking:Array[Transform3D]=[]
const Tailor:=preload("res://render_3d/tailor.gd")
const F:=preload("res://sim/farmers.gd")
const PARK:Array[Vector2]=[Vector2(-3.1,.28),Vector2(.32,2.45),Vector2(3.17,.91)]
const PEOPLE:Array[Vector2]=[Vector2(-1.68,-.45),Vector2(-.33,.57),Vector2(1.46,.36)]
const Care:=preload("res://sim/turf_care.gd")
var spray:=MultiMeshInstance3D.new()
var drops:=ShaderMaterial.new()
var verge:=MultiMeshInstance3D.new()

func mesh(m:J,host:Node3D)->MeshInstance3D:
    var obj:=MeshInstance3D.new()
    obj.mesh=m.bake()
    host.add_child(obj)
    return obj

func signpost(text:String,p:Vector3,angle:float,width:float)->Label3D:
    var board:=Label3D.new()
    board.text=text
    board.position=p
    board.rotation.y=angle
    board.font_size=60
    board.pixel_size=width/(text.length()*36.)
    board.outline_size=10
    board.double_sided=true
    board.modulate=Color("FFF1C1")
    board.outline_modulate=Color("203932")
    board.visibility_range_end=78.
    add_child(board)
    return board

func build(run:Race)->void:
    race=run
    irrigation()
    wildflowers()
    ridges()
    name="Moor End Golf Club"
    var m:=J.new()
    for i:int in C.GATES.size():
        var centre:=C.GATES[i]
        var side:=race.map.tangent(race.map.gate(i)).orthogonal()
        for s:float in [-1.,1.]:
            var foot:=V.point(centre+side*s*Race.WIDTH,-.18)
            var across:=Vector3(side.x,0,side.y)*s
            var top:=foot+Vector3.UP*(2.45+.28*sin(i+s))+across*.23
            m.rod(foot,top,.058,"755335")
            m.rod(foot+Vector3.UP*.12,foot+Vector3.UP*.38,.41,"373334",10)
            var tail:=top+across*1.42-Vector3.UP*(.28+.17*s)
            m.tri(top,tail,top-Vector3.UP*.68,"FF652A")
            m.tri(top-Vector3.UP*.31,tail-Vector3.UP*.56,top-Vector3.UP*.8,"E94A1D")
    equipment=mesh(m,self)
    equipment.hide()
    m=J.new()
    # Face the hand-painted boards back down the high lane. The
    # distances count down from the garage to the lane bend.
    for x:float in [22.,80.,108.]:
        var verge:=V.point(Vector2(x,V.Reach.east_lane(x)+3.65))
        m.box(verge+Vector3.UP*.84,Vector3(.15,2.44,.15),"764E30")
        m.box(verge+Vector3.UP*1.93,Vector3(.18,.96,4.13),"21453B")
        m.box(verge+Vector3.UP*2.45,Vector3(.2,.09,4.25),"E7B15B")
        signpost("MOOR END   "+str(roundi(144.-x))+" m",verge+Vector3(-.106,1.93,0),-PI*.5,3.9)
    # At the shelter face the passenger, with a path out to the first tee.
    var post:=V.point(Vector2(146,-148))
    m.rod(post-Vector3.UP*.18,post+Vector3.UP*2.8,.084,"665038")
    for j:int in 2:
        var plank:=post+Vector3.UP*(2.48-j*.57)
        m.box(plank,Vector3(.18,.51,4.16),"234A3D")
        signpost("←   TEA ROOM" if not j else "FIRST TEE   →",plank-Vector3.RIGHT*.102,-PI*.5,3.96)
    # Short-mown greens, tee blocks, striped pins and small club flags.
    for i:int in C.GREENS.size():
        var pos:=V.point(C.GREENS[i],-.14)
        m.rod(pos,pos+Vector3.UP*4.1,.052,"FFFCDF")
        for j:int in 4:m.rod(pos+Vector3.UP*(.5+j*.82),pos+Vector3.UP*(.85+j*.82),.057,"D13926")
        var top:=pos+Vector3.UP*4.1
        m.tri(top,top+Vector3(1.77,-.49,.63),top-Vector3.UP*1.07,"D7281C")
        m.rod(pos,pos+Vector3.UP*.22,.15,"352A20",12)
        var across:=C.TEES[i].direction_to(C.GREENS[i]).orthogonal()
        var plaque:=V.point(C.TEES[i]+across*2.45)
        m.box(plaque+Vector3.UP*.35,Vector3(.12,.85,.13),"795036")
        var width:=Vector3(across.x,0,across.y)
        var normal:=width.cross(Vector3.UP)
        var plate:=plaque+Vector3.UP*.84
        m.prism(plate-width*.49,plate+width*.49,Vector3.UP*.318,normal*.08,"21453B")
        for s:float in [-1.,1.]:
            var face:=normal*s
            var number:=signpost(str(C.ORDER.find(i)+1),plate+face*.094,atan2(face.x,face.z),.31)
            number.double_sided=false
        for s:float in [-1.,1.]:
            var tee:=V.point(C.TEES[i]+across*s*1.68)
            m.box(tee,Vector3(.33,.39,.33),"FFFAE1")
    for i:int in C.LIPS.size():
        var a:=C.LIPS[i]
        var f:=C.HEAD[i]
        for s:float in [-1.,1.]:
            for k:int in 3:
                var p:=V.point(a-f*k*2.8+f.orthogonal()*6.*s,-.15)
                m.rod(p,p+Vector3.UP*1.85,.065,"FFBE39")
                m.rod(p+Vector3.UP*1.3,p+Vector3.UP*1.82,.075,"172F2C")
        # Flush cross-battens pick out the crown of each takeoff.
        for k:int in 3:
            for j:int in range(-5,5):
                var p:=a-f*(k*1.22+.12)+f.orthogonal()*j
                m.beam(V.point(p,.05),V.point(p+f.orthogonal(),.05),.16,"EDB447" if k!=1 else "FFF3C9")
    # The club looks down the course.
    var house:=V.point(Road.CLUB)
    m.box(house+Vector3.UP*.45,Vector3(13.,6.,7.4),"92724C")
    for s:float in [-1.,1.]:
        var ridge:=house+Vector3.UP*5.5
        var eave:=house+Vector3(0,3.4,s*4.8)
        m.prism(ridge,eave,Vector3.RIGHT*7.52,Vector3.UP*.2,"2C5043")
        for j:int in range(-2,3):
            m.box(house+Vector3(j*2.48,2.12,3.74*s),Vector3(1.82,1.54,.1),"BDD1BD")
            m.box(house+Vector3(j*2.48,2.12,3.81*s),Vector3(.12,1.54,.09),"FCEDCE")
    m.box(house+Vector3(0,1.34,3.91),Vector3(1.83,2.75,.25),"214134")
    for s:float in [-1.,1.]:
        m.box(house+Vector3(s*.41,1.8,4.05),Vector3(.66,1.18,.06),"88ACA6")
        m.box(house+Vector3(s*6.,1.43,5.18),Vector3(.24,3.4,.24),"E3CE99")
    m.prism(house+Vector3(0,3.63,3.6),house+Vector3(0,3.19,5.73),Vector3.RIGHT*6.75,Vector3.UP*.15,"32594B")
    m.box(house+Vector3(0,3.08,5.74),Vector3(13.6,.68,.16),"21423A")
    signpost("MOOR END    •    GOLF CLUB",house+Vector3(0,3.08,5.84),0.,10.)
    make_crew()
    for i:int in 3:add_golfer(i)
    var flag:=mesh(m,self)
    flag.visibility_range_end=425.
    add_child(beacon)
    var arrow:=J.new()
    for s:float in [-1.,1.]:arrow.beam(Vector3.ZERO,Vector3(s*1.32,1.,0),.32,"FFBC38")
    mesh(arrow,beacon)
    beacon.hide()
    for i:int in Race.FIELD:
        make_rival(i)
        var parked:=Road.MEET+PARK[i]
        var facing:float=[.56,-.94,-.17][i]
        var fore:=Vector2.UP.rotated(-facing)*.72
        var right:=Vector2.RIGHT.rotated(-facing)*.61
        var pitch:=atan((V.point(parked+fore).y-V.point(parked-fore).y)/1.44)
        var roll:=atan((V.point(parked+right).y-V.point(parked-right).y)/1.22)
        parking.append(Transform3D(Basis.from_euler(Vector3(pitch,facing,roll)),V.point(parked)))
    visible=false

## A single batch of small droplets for all visible sprinklers. Each
## instance carries a phase and reach. No rigid bodies or per-drop updates.
func irrigation()->void:
    var tips:Array[Vector2]=[Vector2(146,32),Vector2(169,42),Vector2(215,35)]
    for i:int in C.GREENS.size():
        tips.append(C.GREENS[i]+Vector2(6.,-4.))
        tips.append(C.TEES[i]+Vector2(2.8,2.8))
        tips.append(C.TEES[i].lerp(C.GREENS[i],.55))
    var batch:=MultiMesh.new()
    batch.transform_format=MultiMesh.TRANSFORM_3D
    batch.use_custom_data=true
    var droplet:=QuadMesh.new()
    droplet.size=Vector2(.036,.036)
    drops.shader=preload("res://render_3d/turf_water.gdshader")
    droplet.material=drops
    batch.mesh=droplet
    batch.instance_count=tips.size()*192
    var metal:=J.new()
    var count:=0
    for site:Vector2 in tips:
        if Care.zone(site) not in [Care.GREEN,Care.FAIRWAY]:continue
        var base:=V.point(site,.13)
        metal.cone(base-Vector3.UP*.25,base,.095,.052,"304840")
        metal.rod(base,base+Vector3.UP*.049,.076,"BB904A")
        for k:int in 192:
            batch.set_instance_transform(count,Transform3D(Basis.IDENTITY,base))
            batch.set_instance_custom_data(count,Color(k/192.,fposmod(k*.617,1.),fposmod(k*.371,1.),fposmod(site.x*.327,1.)))
            count+=1
    batch.visible_instance_count=count
    mesh(metal,self)
    add_child(spray)
    spray.multimesh=batch
    spray.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    spray.extra_cull_margin=10.
    spray.hide()

# Repeat one little patch of flowering clover in the unsprayed rough.
# The fixed seed keeps it in place on a reload, even after a time hop.
func wildflowers()->void:
    var head:=J.new()
    for j:int in 5:
        var stem:=Vector3(sin(j*5.7)*.37,-.06,cos(j*2.1)*.31)
        var bud:=stem+Vector3(.04*sin(j),.27+.065*cos(j*1.87),0)
        head.rod(stem,bud,.011,"57763B",4)
        for k:int in 3:
            var leaf:=Vector3.RIGHT.rotated(Vector3.UP,k*TAU/3.+j)
            var centre:=bud-Vector3.UP*.09
            var edge:=centre+leaf*.108+Vector3.UP*.045
            head.tri(centre,edge,edge+leaf.cross(Vector3.UP)*.063,"708C41")
            head.tri(centre,edge-leaf.cross(Vector3.UP)*.063,edge,"91AF52")
        head.cone(bud,bud+Vector3.UP*.048,.049,.038,"F2D8AC" if j%2==0 else "D5978D",6)
        head.cone(bud+Vector3.UP*.048,bud+Vector3.UP*.078,.04,.009,"FFF7DC",6)
    var tufts:=MultiMesh.new()
    tufts.transform_format=MultiMesh.TRANSFORM_3D
    tufts.mesh=head.bake()
    tufts.instance_count=790
    var rng:=RandomNumberGenerator.new()
    rng.seed=876
    var i:=0
    for j:int in 2400:
        var p:=Vector2(rng.randf_range(112.,464.),rng.randf_range(-135.,55.))
        if Care.zone(p)!=Care.ROUGH:continue
        if p.y<=35. and absf(p.x-Road.path_x(p.y))<1.9:continue
        var basis_at:=Basis(Vector3.UP,rng.randf_range(0.,TAU))
        tufts.set_instance_transform(i,Transform3D(basis_at,V.point(p)))
        i+=1
        if i==tufts.instance_count:break
    tufts.visible_instance_count=i
    add_child(verge)
    verge.multimesh=tufts
    verge.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# Low scrub marks the route back to the valley. Keep a clear line of
# sight from the tee, plus space on the rough to recover from a miss.
func ridges()->void:
    var m:=J.new()
    var rng:=RandomNumberGenerator.new()
    rng.seed=4728
    for i:int in range(6,9):
        var tee:=C.TEES[i]
        var pin:=C.GREENS[i]
        var aim:=tee.direction_to(pin)
        var across:=aim.orthogonal()
        for sign_x:float in [-1.,1.]:
            for metres:int in [50,100]:
                var pos:=V.point(pin-aim*metres+across*sign_x*9.5)
                m.rod(pos-Vector3.UP*.34,pos+Vector3.UP*1.17,.099,"644133",6)
                var paint:="F0B74A" if metres==100 else "B53C2E"
                m.rod(pos+Vector3.UP*.72,pos+Vector3.UP*1.13,.106,paint,6)
                m.rod(pos+Vector3.UP*.93,pos+Vector3.UP*1.01,.11,"FFFAE1",6)
            for j:int in 9:
                var mid:=tee.lerp(pin,(.25+j+rng.randf()*.45)/9.)
                mid+=across*sign_x*rng.randf_range(12.8,23.)
                for k:int in rng.randi_range(3,8):
                    var p:=mid+aim*rng.randf_range(-5.,5.)+across*rng.randf_range(-2.4,2.4)
                    if Care.zone(p)!=Care.ROUGH:continue
                    var base:=V.point(p,-.26)
                    var height:=rng.randf_range(.67,1.39)
                    var stone:=(j+k)%7==0
                    var cap:=base+Vector3(.11,height*.78,-.08)
                    var radius:=height*rng.randf_range(.65,1.2)
                    m.cone(base,cap,radius*.76,radius,"716C5B" if stone else "475224",6)
                    var peak:=cap+Vector3(.17,height*.42,-.17)
                    m.cone(cap,peak,radius,radius*.28,"A29B85" if stone else ("65712D" if j%2 else "61663A"),6)
                    if stone:continue
                    for petal:int in 3:
                        var tilt:=Vector3.RIGHT.rotated(Vector3.UP,petal*2.094)*radius
                        var tuft:=cap+tilt*.48+Vector3.UP*(height*.23)
                        m.cone(tuft-Vector3.UP*.14,tuft+Vector3.UP*.1,.23,.1,"CC983E" if j%3 else "976A79",5)
    var bank:=mesh(m,self)
    bank.visibility_range_end=280.

func morning(active:bool)->void:
    spray.visible=active
    if active:drops.set_shader_parameter("turn",fmod(timer,180.))

func make_rival(index:int)->void:
    var f:=Fleet.new()
    add_child(f)
    f.mounts.resize(2)
    var body:=Node3D.new()
    f.add_child(body)
    f.mounts[1]=body
    var coat:=Race.COATS[index]
    f.quad(coat)
    var m:=J.new()
    var hip:=Vector3(0,1.06,.17)
    var neck:=Vector3(0,1.66,-.10)
    m.cone(hip,neck,.22,.283,coat,9)
    m.rod(neck-Vector3.UP*.14,neck-Vector3.UP*.07,.29,"362F2B",9)
    # Old leather back panel, shoulder patches and a triangular kerchief.
    m.box(Vector3(0,1.348,.278),Vector3(.29,.227,.066),"3D332C")
    m.tri(Vector3(-.16,1.606,.22),Vector3(.16,1.606,.22),Vector3(.057,1.386,.322),"CBA65D")
    for s:float in [-1.,1.]:
        var knee:=Vector3(.36*s,.83,-.27)
        var hand:=Vector3(.42*s,1.25,-.4)
        var elbow:=Vector3(.44*s,1.41,-.03)
        m.rod(hip,knee,.115,"28343D")
        m.rod(knee,Vector3(.47*s,.48,.09),.108,"333638")
        m.rod(neck+Vector3(.21*s,-.07,.02),elbow,.094,coat)
        m.rod(elbow,hand,.084,coat)
        m.rod(elbow,elbow.lerp(hand,.38),.098,"413A35")
        m.box(hand,Vector3(.16,.17,.18),"283331")
    var hat:=neck+Vector3(0,.22,-.05)
    m.rod(hat-Vector3.UP*.22,hat+Vector3.UP*.13,.241,coat,12)
    m.cone(hat+Vector3.UP*.13,hat+Vector3.UP*.22,.241,.144,"FFF2B8",12)
    m.box(hat+Vector3(0,.025,-.18),Vector3(.405,.149,.17),"1F3239")
    riders.append(mesh(m,body))
    bikes.append(f)
    var tag:=Label3D.new()
    tag.text=Race.NAMES[index]
    tag.modulate=Color("FFF2CA")
    tag.font_size=42
    tag.pixel_size=.009
    tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
    tag.position=Vector3(0,2.63,0)
    tag.visibility_range_end=33.
    riders[-1].add_child(tag)

func make_crew()->void:
    add_child(hangout)
    for i:int in Race.FIELD:
        var kid:=Actor.new()
        crew.append(kid)
        hangout.add_child(kid)
        kid.setup(i!=1)
        var clothes:=PackedInt32Array(F.START)
        clothes[F.SKIN]=[4,2,6][i]
        clothes[F.STYLE]=[1,5,3][i]
        clothes[F.HAT]=[1,5,4][i]
        clothes[F.HAT_DYE]=[11,9,8][i]
        clothes[F.BEARD]=[2,0,1][i]
        clothes[F.CUT]=[F.Garment.OVERALLS,F.Garment.WAX,F.Garment.VEST][i]
        clothes[F.COAT]=[11,8,15][i]
        clothes[F.SHIRT]=[15,3,10][i]
        clothes[F.LOWER]=F.Bottom.PATCHED
        clothes[F.SHOE]=F.Foot.WORK
        clothes[F.PACK]=2
        var pieces:=Tailor.sew(clothes)
        pieces.erase("FieldGoggles")
        Tailor.wear(kid.rig,pieces)
        kid.rotation.y=[1.82,-.12,1.12][i]
        kid.move_to(Road.MEET+PEOPLE[i],Vector2.ZERO,0.)
    var m:=J.new()
    var box:=V.point(Road.MEET+Vector2(.49,-.64),.17)
    m.box(box,Vector3(.88,.34,.63),"825335")
    for j:int in 3:
        m.box(box+Vector3(0,.13*j-.09,-.32),Vector3(.89,.085,.034),"CB934F")
    for j:int in 6:
        var veg:=box+Vector3(.26*(j%3-1),.188,.27*(j/3-.5))
        m.cone(veg,veg+Vector3.UP*.175,.15,.083,"8CAA55" if j<3 else "EB803A",7)
    var tyre:=V.point(Road.MEET+Vector2(-2.,.83))
    for j:int in 2:
        var a:=tyre+Vector3.UP*(j*.29)
        m.rod(a,a+Vector3.UP*.28,.41,"312F2E",13)
    m.rod(tyre+Vector3.UP*.55,tyre+Vector3.UP*.576,.24,"171E20")
    var tin:=V.point(Road.MEET+Vector2(-1.63,-1.18),.15)
    m.box(tin,Vector3(.23,.37,.15),"B43C29")
    m.box(tin+Vector3.UP*.035,Vector3(.24,.09,.16),"EAB863")
    m.box(tin+Vector3(.065,.211,0),Vector3(.071,.062,.068),"252828")
    var bar:=J.new()
    bar.rod(Vector3.ZERO,Vector3(.26,0,0),.015,"ADB6B5")
    bar.rod(Vector3(.26,-.02,0),Vector3(.26,.02,0),.036,"767F7E")
    mesh(bar,crew[0].arms[0]).position.y=-.49
    mesh(m,hangout)

func add_golfer(i:int)->void:
    var player:=Actor.new()
    add_child(player)
    player.setup(i!=1)
    players.append(player)
    var club:=J.new()
    club.rod(Vector3.ZERO,Vector3(0,-.91,0),.025,"CACBD2")
    club.box(Vector3(.04,-.92,0),Vector3(.22,.072,.074),"303639")
    var iron:=mesh(club,player)
    iron.position=Vector3(0,.97,-.66)
    clubs.append(iron)
    var ball:=J.new()
    ball.rod(Vector3.DOWN*.054,Vector3.UP*.054,.073,"FFFDF3")
    balls.append(mesh(ball,self))

## Six equal slots keep the groups apart. Strike, watch the flight,
## walk to the pin, then take the short path to the next tee.
func round_of_golf(i:int,dt:float)->void:
    # Walk the longer route at the same pace. Stagger the players
    # and let them take a fresh swing after each 50 metres of carry.
    var phase:=fmod(timer+i*88.,round_time)
    var hole:=0
    while phase>=hole_times[hole]:
        phase-=hole_times[hole]
        hole+=1
    var index:=C.ORDER[hole]
    var start:=C.TEES[index]
    var pin:=C.GREENS[index]
    var next:=C.TEES[C.ORDER[(hole+1)%C.ORDER.size()]]
    var strokes:=ceili(start.distance_to(pin)/54.)
    var leg:=start.distance_to(pin)/strokes
    var play:=6.+leg/1.94
    var shot:=mini(floori(phase/play),strokes-1)
    var t:=phase-shot*play
    var home:=pin
    pin=start.lerp(home,float(shot+1)/strokes)
    start=start.lerp(home,float(shot)/strokes)
    var golfer:=players[i]
    var side:=start.direction_to(pin).orthogonal()
    var stance:=start+side*.66
    var walk:=clampf((t-6.)/(play-6.),0.,1.)
    var stroll:=hole_times[hole]-strokes*play
    var leave:=clampf((t-play)/stroll,0.,1.) if shot==strokes-1 else 0.
    var arrival:=pin if shot==strokes-1 else pin+side*.66
    var stride:=stance.lerp(arrival,walk).lerp(next+next.direction_to(C.GREENS[C.ORDER[(hole+1)%C.ORDER.size()]]).orthogonal()*.66,leave)
    var v:=Vector2.ZERO
    if t>play:v=(next-pin)/stroll
    elif t>6. and t<play:v=(arrival-stance)/(play-6.)
    golfer.move_to(stride,v,dt)
    var swing:=smoothstep(.7,1.9,t)-2.*smoothstep(1.9,2.38,t)+smoothstep(2.38,3.5,t)
    if t<6.:
        golfer.rotation.y=atan2(side.x,side.y)
        golfer.rig.rotation.x=-.16
        for a:Node3D in golfer.arms:
            a.rotation.x=.94
            a.rotation.z=swing*.74-signf(a.position.x)*.36
    else:
        for a:Node3D in golfer.arms:a.rotation.z=0.
    clubs[i].rotation.z=swing*1.39
    clubs[i].visible=t<6.
    var u:=clampf((t-2.14)/3.25,0.,1.)
    var hit:=V.point(start,.09).lerp(V.point(pin,.09),u)
    hit.y=maxf(hit.y+45.*u*(1.-u),V.height(hit.x,hit.z)+.07)
    balls[i].position=hit
    balls[i].visible=t<play

func sync(p:Vector2,dt:float,minute:float=480.,playing:bool=false)->void:
    visible=p.distance_squared_to(p.clamp(C.BOUNDS.position,C.BOUNDS.end))<215.*215.
    if not visible:return
    timer+=dt
    equipment.visible=race.running or (race.done and race.results>0.)
    hangout.visible=not race.running and p.distance_squared_to(Road.MEET)<115.*115.
    if hangout.visible and p.distance_squared_to(Road.MEET)<42.*42.:
        for i:int in crew.size():
            var kid:=crew[i]
            kid.move_to(Road.MEET+PEOPLE[i],Vector2.ZERO,dt)
            # Ned tightens a bolt, Bea calls out, Sol rubs his hands.
            var motion:=sin(timer*3.7+i)
            if i==0:
                kid.rig.rotation.x=-.26
                kid.arms[0].rotation.x=.77+.15*motion
            elif i==1:
                kid.arms[0].rotation.x=.32+1.88*smoothstep(.34,.73,sin(timer*1.4))
                kid.arms[0].rotation.z=.24*motion
            else:
                kid.arms[1].rotation.x=.86
                kid.arms[0].rotation.x=.86+.12*motion
                for arm:Node3D in kid.arms:arm.rotation.z=-signf(arm.position.x)*.44
    var day:=Care.Season.day_of_year(floori(minute))
    verge.visible=day>=115 and day<272
    var open:=not playing and not equipment.visible and fmod(minute,1440.)>=405. and fmod(minute,1440.)<1170.
    for i:int in players.size():
        players[i].visible=open
        balls[i].visible=false
        if open:round_of_golf(i,dt)
    beacon.visible=race.running
    if race.running:
        beacon.position=V.point(race.target(),4.55+.22*sin(timer*4.))
        beacon.rotation.y=-race.map.tangent(race.map.gate(race.gate+1)).angle()-PI*.5
    for i:int in bikes.size():
        var bike:=bikes[i]
        riders[i].visible=race.running
        if not race.running:
            bike.visible=true
            bike.mounts[1].transform=parking[i]
            continue
        bike.visible=race.finishes[i]==0.
        if not bike.visible:continue
        var q:=race.riders[i]
        var f:=race.map.tangent(race.trail[i])
        var slope:=V.height(q.x+f.x,q.y+f.y)-V.height(q.x-f.x,q.y-f.y)
        var lean:=f.cross(race.map.tangent(race.trail[i]+8.))
        var body:=bike.mounts[1]
        var lift:=0.
        for j:int in C.LIPS.size():
            var d:=q-C.LIPS[j]
            var s:=d.dot(C.HEAD[j])
            if absf(d.cross(C.HEAD[j]))<8. and s>0. and s<19. and f.dot(C.HEAD[j])>.73:
                var crown:=q-C.HEAD[j]*s
                var t:=s/maxf(9.,race.pace[i])
                lift=maxf(0.,V.height(crown.x,crown.y)+5.1*t-8.7*t*t-V.height(q.x,q.y))
                slope=lerpf(slope,.44-t*.95,smoothstep(0.,.55,lift))
        if lift<.1:
            var right:=-f.orthogonal()*.71
            var bank:=atan((V.height(q.x+right.x,q.y+right.y)-V.height(q.x-right.x,q.y-right.y))/1.42)
            lean-=bank/.45
        body.position=V.point(q,lift)
        body.rotation=Vector3(clampf(atan(slope*.5),-.49,.48),atan2(-f.x,-f.y),clampf(-lean*.45,-.55,.55))
        bike.animate(1,race.pace[i],lift>.1,false,dt)
