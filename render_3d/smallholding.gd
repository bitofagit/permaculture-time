extends Node3D
## Mesh resources are shared. Only the few joints that move have transforms.
## Animal posing never books manure, food, water or electricity.
const V:=preload("res://sim/valley.gd")
const W:=preload("res://sim/walk.gd")
const H:=preload("res://sim/holding.gd")
const J:=preload("res://render_3d/joinery.gd")
var library:Dictionary[String,ArrayMesh]={}
var owl:MeshInstance3D
var owl_branch:MeshInstance3D
var lights:Array[MeshInstance3D]=[]
const OWL_PERCH:=Vector2(7.44,18.35)

func orchard_visit(w:W,lens:float)->void:
    if not w.story.active:
        owl.position=V.point(H.BIN,1.19)+Vector3(-.98,0.,-.42)
        if owl_branch:owl_branch.hide()
        for glowbug:MeshInstance3D in lights:glowbug.hide()
        return
    if not owl_branch:
        var oak:=J.new()
        var base:=V.point(V.TREE,1.21)
        oak.cone(base,base+Vector3(.61,.34,.37),.105,.068,"655032")
        oak.cone(base+Vector3(.61,.34,.37),V.point(OWL_PERCH,1.58)+Vector3(.18,0,0),.069,.048,"705336")
        owl_branch=attach(self,oak.bake())
        var glint:=J.new()
        glint.cone(Vector3.DOWN*.038,Vector3.ZERO,.001,.022,"FFE68E")
        glint.cone(Vector3.ZERO,Vector3.UP*.038,.022,.001,"FFF4C2")
        var spark:=glint.bake()
        var light:=spark.surface_get_material(0) as StandardMaterial3D
        light.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
        for i:int in 18:lights.append(attach(self,spark))
    owl_branch.show()
    owl.position=V.point(OWL_PERCH,1.64+.011*sin(phase*2.3))
    owl.rotation.y=atan2(w.player.x-OWL_PERCH.x,w.player.y-OWL_PERCH.y)
    for i:int in lights.size():
        lights[i].visible=lens>.08 and w.story.in_plot(w.player)
        if not lights[i].visible:continue
        var p:=w.story.CENTRE+Vector2.UP.rotated(i*2.39+phase*.12)*(1.1+.39*(i%8))
        lights[i].position=V.point(p,.47+.27*sin(i*3.+phase*1.1))
        lights[i].scale=Vector3.ONE*lens*(.87+.41*sin(phase*3.+i))

var glow:=OmniLight3D.new()
var flames:Array[MeshInstance3D]=[]
var turbine:=Node3D.new()
var rotor:MeshInstance3D
var house:=Node3D.new()
var runs:Array[Node3D]=[]
var animals:Array[Node3D]=[]
var necks:Array[Node3D]=[]
var legs:Array[Array]=[]
var fabric:=Node3D.new()
var cover_id:=-1
var cover_cell:=-1
var trail:=Vector2.ZERO
var dog_yaw:=0.
var dog_idle:=0.
var dog_at:=Vector2.INF
var dog_heading:=Vector2.UP
var dog_activity:="heel"
var in_vehicle:=false
var gather:=0.
var duck_progress:=0.
var wakes:Array[MeshInstance3D]=[]
var last_release:=-1
var phase:=0.
var tail:MeshInstance3D
var bell:MeshInstance3D

func attach(root:Node3D,mesh:Mesh,p:Vector3=Vector3.ZERO)->MeshInstance3D:
    var m:=MeshInstance3D.new()
    m.mesh=mesh
    m.position=p
    root.add_child(m)
    return m

func model(root:Node3D,id:String,p:Vector3=Vector3.ZERO)->MeshInstance3D:
    if not library.has(id):
        var src:=load("res://render_3d/works/"+id+".gd") as GDScript
        var builder:J=src.new()
        library[id]=builder.bake()
    return attach(root,library[id],p)

var refuges:Array[MeshInstance3D]=[]
func _ready()->void:
    for key:String in ["wall","pool","lizard","frog"]:
        refuges.append(model(self,key))
    # The working two-bay heap is drawn by muck_yard.gd.
    owl=model(self,"owl",V.point(H.BIN,1.19)+Vector3(-.98,0.,-.42))
    owl.scale=Vector3.ONE*.65
    add_child(house)
    house.position=V.point(H.HEARTH,.04)
    model(house,"hearth")
    house.add_child(glow)
    glow.light_color=Color("ffad54")
    glow.omni_range=5.1
    glow.position=Vector3(0,.68,.63)
    for i:int in 8:
        var flame:=CylinderMesh.new()
        flame.top_radius=.008
        flame.bottom_radius=.106
        flame.height=.46
        flame.radial_segments=6
        var mat:=StandardMaterial3D.new()
        mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
        mat.albedo_color=Color("ffb129") if i%2 else Color("ff6425")
        mat.emission_enabled=true
        mat.emission=mat.albedo_color
        mat.emission_energy_multiplier=2.
        flame.material=mat
        flames.append(attach(house,flame,Vector3((i-3.5)*.081,.53,.37+sin(i*2.)*.05)))
    add_child(turbine)
    turbine.position=V.point(H.WHEEL)
    rotor=model(turbine,"wheel",Vector3.UP*1.26)
    var frame:=J.new()
    for side:int in [-1,1]:
        var x:=side*.72
        frame.box(Vector3(x,.48,0),Vector3(.19,1.51,.25),"573c29")
        frame.beam(Vector3(x,-.26,-.95),Vector3(x,1.16,0),.13,"8f623c")
        frame.beam(Vector3(x,-.26,.95),Vector3(x,1.16,0),.13,"8f623c")
    frame.box(Vector3(.98,1.25,0),Vector3(.44,.59,.58),"306b64")
    attach(turbine,frame.bake())
    add_child(fabric)
    var ring:=J.new()
    for j:int in 18:
        if j in [3,4,5,6,11,16]:continue
        var a:=j*TAU/18.
        var b:=(j+1)*TAU/18.
        ring.beam(Vector3(cos(a),0,sin(a)),Vector3(cos(b),0,sin(b)),.039,"c7e6cd")
    for i:int in 4:wakes.append(attach(self,ring.bake()))
    for id:String in ["tractor","duckhouse","sty"]:
        var run:=Node3D.new()
        add_child(run)
        runs.append(run)
        model(run,id,Vector3(0,0,-1.55) if id=="sty" else Vector3.ZERO)
    var hurdles:=J.new()
    # Recess the corner beside the mucking-out point. The tray, wheel and
    # fork can approach along the lane without crossing the sty rails.
    var rim:=[Vector3(-1.92,0,-2.17),Vector3(-2.08,0,.41),Vector3(-.35,0,.41),
        Vector3(-.35,0,2.04),Vector3(1.92,0,2.17),Vector3(2.17,0,-1.92)]
    for j:int in rim.size():
        var a:Vector3=rim[j]
        var b:Vector3=rim[(j+1)%rim.size()]
        var spans:=ceili(a.distance_to(b)/1.52)
        for i:int in spans:
            var post:=a.lerp(b,i/float(spans))
            hurdles.box(post+Vector3.UP*.32,Vector3(.10,1.42,.10),"64503b")
        for i:int in 3:hurdles.beam(a+Vector3.UP*(.19+i*.31),b+Vector3.UP*(.19+i*.31),.075,"916b47")
    attach(runs[2],hurdles.bake())
    for j:int in 10:
        var species:=0 if j==0 else (1 if j<4 else (2 if j<8 else 3))
        var root:=Node3D.new()
        add_child(root)
        animals.append(root)
        var who:=str(["collie","hen","duck","pig"][species])
        model(root,who if not species else who+"body")
        var neck:=Node3D.new()
        root.add_child(neck)
        necks.append(neck)
        if species:
            neck.position=Vector3(0,.35,.15) if species==1 else (Vector3(0,.34,.16) if species==2 else Vector3(0,.53,.48))
            model(neck,who+"head")
        else:
            var brush:=J.new()
            brush.cone(Vector3.ZERO,Vector3(0,-.27,-.32),.058,.083,"282427")
            brush.cone(Vector3(0,-.27,-.32),Vector3(0,-.30,-.52),.086,.024,"f7ead3")
            tail=attach(root,brush.bake(),Vector3(0,.51,-.38))
            bell=attach(root,preload("res://render_3d/works/collie.gd").bell())
        var paws:Array[MeshInstance3D]=[]
        var n:=2 if species in [1,2] else 4
        var length:=.21 if n==2 else (.40 if not species else .36)
        var foot:=J.new()
        foot.cone(Vector3.ZERO,Vector3.DOWN*length,.022 if n==2 else .071,.014 if n==2 else .035,"db9227" if n==2 else ("ece5db" if not species else "be8471"),6)
        foot.box(Vector3(0,-length+.018,.029),Vector3(.07,.032,.126),"c88b36" if n==2 else "544139")
        var shape:=foot.bake()
        for i:int in n:
            var x:=(1. if i%2 else -1.)*(.06 if n==2 else .14)
            var z:=0. if n==2 else ((1. if i<2 else -1.)*(.25 if not species else .37))
            paws.append(attach(root,shape,Vector3(x,length,z)))
        legs.append(paws)

func cloth(h:H)->void:
    if h.cover==cover_id and h.centre==cover_cell:return
    cover_id=h.cover
    cover_cell=h.centre
    for part:Node in fabric.get_children():part.queue_free()
    fabric.visible=h.cover!=0
    if not h.cover:return
    fabric.position=V.point(V.position_of(h.centre))
    var frame:=J.new()
    var sheet:=J.new()
    for j:int in 6:
        var z:=j-2.5
        for side:int in [-1,1]:
            frame.beam(Vector3(1.5*side,-.85,z),Vector3(1.5*side,1.46,z),.046,"797d70")
        for k:int in 10:
            var lo:=PI*k/10.
            var hi:=PI*(k+1)/10.
            var a:=Vector3(1.5*cos(lo),1.46+sin(lo)*.98,z)
            var b:=Vector3(1.5*cos(hi),1.46+sin(hi)*.98,z)
            frame.beam(a,b,.04,"d3c496")
            if j==0:
                var d:=Vector3.BACK*5.
                sheet.tri(a,b,a+d,"ffffff")
                sheet.tri(a+d,b,b+d,"ffffff")
    if h.cover==2:
        for sign_:int in [-1,1]:
            var a:=Vector3(sign_*1.5,-.39,-2.5)
            var b:=a+Vector3.UP*1.85
            sheet.tri(a,b,b+Vector3.BACK*5.,"ffffff")
            sheet.tri(a,a+Vector3.BACK*5.,b+Vector3.BACK*5.,"ffffff")
    attach(fabric,frame.bake())
    var roof:=attach(fabric,sheet.bake())
    var mat:=StandardMaterial3D.new()
    mat.albedo_color=Color("13463f9a") if h.cover==1 else Color("d5f7f270")
    mat.cull_mode=BaseMaterial3D.CULL_DISABLED
    mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    roof.material_override=mat

func sync(w:W,dt:float,overhead:bool)->void:
    var h:=w.holding
    cloth(h)
    phase+=dt
    var t:=phase
    var temp:=w.air().temp
    refuges[0].visible=h.wall
    refuges[1].visible=h.pond
    refuges[2].visible=h.basking(w.minute,temp)
    refuges[3].visible=h.hunting(w.minute,temp)
    refuges[0].position=V.point(h.WALL)
    var pond_y:=H.bank_y()
    refuges[1].position=Vector3(H.MERE.x,pond_y,H.MERE.y)
    for wake:MeshInstance3D in wakes:wake.visible=false
    refuges[2].position=V.point(h.WALL+Vector2(.64*sin(t*.53),-.55),.04)
    refuges[2].rotation.y=1.5*cos(t*.53)
    refuges[3].position=refuges[1].position+Vector3(1.57,.103+.21*maxf(0.,sin(t*3.))**6,.4*cos(t))
    refuges[3].rotation.y=t*.43
    turbine.visible=h.wheel
    if turbine.visible and h.last_wet>=0 and w.minute-h.last_wet<=2:rotor.rotation.x-=dt*.93
    var lit:=h.burn_until>w.minute
    glow.visible=lit
    glow.light_energy=1.55+.32*sin(t*12.1)+.19*cos(t*9.7)
    for j:int in flames.size():
        var flame:=flames[j]
        flame.visible=lit
        if lit:
            flame.scale.y=.68+.25*sin(t*10.+j*3.)+.15*cos(t*15.+j)
            flame.position.y=.3+.23*flame.scale.y
            flame.rotation.z=.19*sin(t*4.+j*2.)
    owl.rotation.y=atan2(w.player.x-H.BIN.x,w.player.y-H.BIN.y)+.15*sin(t*.88)
    owl.rotation.z=.085*sin(t*1.8)
    if overhead:owl.rotation.x=-.38
    else:owl.rotation.x=.045*cos(t*2.8)
    runs[0].visible=h.hens>=0
    runs[1].visible=h.ducks and not h.housed(w.minute)
    runs[2].visible=h.pigs>=0
    if h.hens>=0:runs[0].position=V.point(h.RUNS[h.hens])
    runs[1].position=V.point(h.DUCKS)
    if h.pigs>=0:runs[2].position=V.point(h.PADDOCKS[h.pigs])
    if last_release!=h.release:
        last_release=h.release
        duck_progress=0.
    duck_progress=move_toward(duck_progress,1. if h.release==w.day() else 0.,dt*.105)
    bell.visible=h.leys.rounds>0
    gather=move_toward(gather,1. if h.dog and h.herd else 0.,dt*.135)
    var built:=h.housed(w.minute)
    var path:=h.lane(w.minute)
    var length:=0.
    for i:int in range(1,path.size()):length+=path[i-1].distance_to(path[i])
    for j:int in animals.size():
        var n:=animals[j]
        n.visible=h.dog if not j else (h.hens>=0 if j<4 else (h.ducks if j<8 else h.pigs>=0))
        if built and j>=4 and j<8:n.visible=(h.release==w.day() and not path.is_empty())
        if not n.visible:continue
        var u:=t+j*2.39
        var p:=Vector2.ZERO
        var moving:=.4
        var floating:=0.
        if j==0:
            if dog_at.distance_to(w.player)>.006:
                if dog_at.is_finite():dog_heading=dog_at.direction_to(w.player)
                dog_idle=0.
            else:dog_idle+=dt
            dog_at=w.player
            var goal:=w.player-dog_heading*1.63-dog_heading.orthogonal()*1.04
            dog_activity="heel"
            if h.herd:
                dog_activity="work"
                goal=Vector2(17,-4)+Vector2(cos(t*.69),sin(t*.69))*(9.-4.*gather)
            elif in_vehicle:
                goal=Vector2(5.,17.)
                dog_activity="lie"
            elif w.player.distance_to(W.Ings.ORCHARD)<10. and dog_idle>1.2:
                dog_activity="greet"
                goal=W.Ings.ORCHARD+Vector2(cos(t*.37)*4.31,sin(t*.37)*3.11)
            elif W.Ings.town(w.player) or V.Reach.indoors(w.player):
                if dog_idle>.74:dog_activity="sit"
            elif dog_idle>10.:dog_activity="lie"
            elif dog_idle>2.:
                dog_activity="play"
                goal=w.player+Vector2(cos(t*1.4)*3.3,sin(t*1.4)*2.53)
            if trail.is_zero_approx() or trail.distance_to(goal)>40.:trail=goal
            var v:=goal-trail
            if v.length()>.05:dog_yaw=atan2(v.x,v.y)
            trail=trail.move_toward(goal,dt*7.)
            p=trail
            if v.length()<.1:dog_yaw=atan2(w.player.x-trail.x,w.player.y-trail.y)
            n.rotation.y=dog_yaw
            moving=clampf(v.length()*4.,0.,1.)
            n.rotation.x=move_toward(n.rotation.x,-.31 if dog_activity=="sit" else (.21 if dog_activity in ["greet","play"] else 0.),dt*2.)
            tail.rotation.y=(.04 if dog_activity=="lie" else .49)*sin(u*(13. if dog_activity in ["greet","play"] else 8.))
        elif j<4:
            p=h.RUNS[h.hens]+Vector2(cos(u*.66)*.77,.53+sin(u*.78)*.52)
            necks[j].rotation.x=.23+1.73*pow(maxf(0.,sin(u*3.21)),2.)
            n.rotation.y=u*.6
        elif j<8:
            var d:=smoothstep(.0,1.,clampf(duck_progress*1.2-(j-4)*.065,0.,1.))
            var at:=d*length
            p=h.follow(path,at)
            var along:=h.follow(path,at+.21)-h.follow(path,maxf(0.,at-.21))
            var side:=along.normalized().orthogonal()
            p+=side*((j-5.5)*.22+.081*sin(u*3.))
            if not built:p+=Vector2((j-5.5)*.41,.88+sin(u*.98)*.34)*(1.-smoothstep(0.,.3,d))
            n.rotation.y=atan2(along.x,along.y)+.13*sin(u*8.)
            if h.pond:
                floating=1.-smoothstep(.46,1.86,p.distance_to(H.MERE))
                var a:=t*.51+(j-4)*PI*.5
                var radius:=.871+.136*sin(t*1.6+j)
                var circle:=H.MERE+Vector2(sin(a),cos(a))*radius
                p=p.lerp(circle,floating)
                n.rotation.y=lerp_angle(n.rotation.y,a+PI*.5,floating)
                var wake:=wakes[j-4]
                wake.visible=floating>.94
                var trail_axis:=Vector3(sin(n.rotation.y),0,cos(n.rotation.y))
                wake.position=Vector3(p.x,pond_y+.12,p.y)-trail_axis*.169
                wake.rotation.y=n.rotation.y
                wake.scale=Vector3(1.,1.,1.3)*(.241+.143*fposmod(t+j*.41,1.))
            moving=1. if d>0. and d<1. else .2
            necks[j].rotation.x=.4+1.62*pow(maxf(0.,sin(u*2.)),4.)
        else:
            var centre:=h.PADDOCKS[h.pigs]
            var side:=-1. if j==8 else 1.
            p=centre+Vector2(side*(.74+.15*sin(u)),(-.39 if j==8 else .48)+cos(u*.7)*.29)
            n.rotation.y=.97*sin(u*.44)
            necks[j].rotation.x=.56+.31*sin(u*3.4)
            necks[j].rotation.y=.26*cos(u*4.)
        n.position=V.point(p,.028+.021*absf(sin(u*8.))*moving)
        if j==0:
            if dog_activity=="lie":n.position.y-=.24
            if dog_activity=="sit":n.position.y-=.085
        if floating>0.:
            n.position.y=lerpf(n.position.y,pond_y-.066+.021*sin(u*4.),floating)
        var feet:Array=legs[j]
        for k:int in feet.size():
            var leg:MeshInstance3D=feet[k]
            leg.visible=floating<.93
            leg.rotation.x=(1. if k in [0,3] else -1.)*.54*moving*sin(u*11.)
            if j==0 and (dog_activity=="lie" or (dog_activity=="sit" and k>=2)):leg.rotation.x=1.31 if k>=2 else -1.31
