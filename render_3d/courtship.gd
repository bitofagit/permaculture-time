extends Node3D
## A two-second cutaway. Seeking the farm clock never replays this scene.
## Its poses are functions of elapsed seconds so even a skipped frame
## cannot add a hop or change the outcome of a visit.
const J:=preload("res://render_3d/joinery.gd")
const Animal:=preload("res://render_3d/stock_animal.gd")
const LENGTH:=2.22
var eye:=Camera3D.new()
var ewe:=Animal.new()
var ram:=Animal.new()
var daisy:MeshInstance3D
var heart:MeshInstance3D
var wool:Array[MeshInstance3D]=[]
var shadows:Array[MeshInstance3D]=[]
var time:=0.

func prop(parent:Node3D,m:Mesh,at:Vector3)->MeshInstance3D:
    var n:=MeshInstance3D.new()
    n.mesh=m
    n.position=at
    parent.add_child(n)
    return n

func _init()->void:
    position=Vector3(-190,160,125)
    eye.projection=Camera3D.PROJECTION_ORTHOGONAL
    eye.size=2.62
    eye.rotation=Vector3(-.154,.212,0.)
    eye.position=Vector3(0.,.89,0.)+eye.basis.z*7.
    eye.far=27.
    eye.environment=Environment.new()
    eye.environment.background_mode=Environment.BG_COLOR
    eye.environment.background_color=Color("b1dcd2")
    eye.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    eye.environment.ambient_light_color=Color("fff2d9")
    eye.environment.ambient_light_energy=.72
    add_child(eye)
    var sun:=OmniLight3D.new()
    sun.position=Vector3(-2,4,2)
    sun.light_color=Color("fff3cc")
    sun.omni_range=10.
    sun.light_energy=1.1
    add_child(sun)
    meadow()
    for sheep:Animal in [ewe,ram]:
        sheep.make(Animal.P.SHEEP,3 if sheep==ewe else 1)
        add_child(sheep)
        var disk:=J.new()
        disk.rod(Vector3.ZERO,.002*Vector3.UP,.47,"627044",24)
        shadows.append(prop(self,disk.bake(),Vector3.ZERO))
    # The tup has ridged, curling horns and one particularly unlucky ear.
    var horn:=J.new()
    for side:float in [-1.,1.]:
        var last:=Vector3(side*.074,.337,.146)
        for i:int in 21:
            var a:=i*.265
            var size:=.173-i*.0046
            var end:=Vector3(side*(.124+i*.006),.222+cos(a)*size,.123-sin(a)*size)
            horn.cone(last,end,.066-i*.0026,.059-i*.0026,"ac7240" if i%3==1 else "dbab66",9)
            last=end
    prop(ram.neck,horn.bake(),Vector3.ZERO)
    var flower:=J.new()
    flower.rod(Vector3(0,-.16,0),Vector3.ZERO,.014,"527537")
    for i:int in 10:
        var a:=i*TAU/10.
        var p:=Vector3(0,sin(a),cos(a))*.139
        flower.cone(Vector3.ZERO,p*.75,.021,.037,"fffbea")
        flower.cone(p*.75,p,.037,.013,"fffbea")
    flower.rod(Vector3.LEFT*.042,Vector3.RIGHT*.026,.058,"ffaf17",12)
    daisy=prop(ram.neck,flower.bake(),Vector3(-.245,.483,.087))
    var valentine:=J.new()
    var last_point:=Vector3(0,.05,0)
    for i:int in range(1,41):
        var a:=TAU*i/40.
        var next:=Vector3(16.*pow(sin(a),3.),13.*cos(a)-5.*cos(2.*a)-2.*cos(3.*a)-cos(4.*a),0.)*.01
        valentine.tri(Vector3(0,0,.067),last_point,next,"e43e4c" if next.x<0 else "c62544")
        last_point=next
    heart=prop(self,valentine.bake(),Vector3.ZERO)
    var lock:=SphereMesh.new()
    lock.radial_segments=10
    lock.rings=5
    var mat:=StandardMaterial3D.new()
    mat.albedo_color=Color("fff4d9")
    lock.material=mat
    for i:int in 19:wool.append(prop(self,lock,Vector3.ZERO))
    pose(0.)

func meadow()->void:
    var m:=J.new()
    m.box(Vector3(0,-.1,0),Vector3(18,.2,19),"8f9e52")
    var rng:=RandomNumberGenerator.new()
    rng.seed=1982
    for row:int in 4:
        for column:int in 20:
            var pos:=Vector3(-6.+.59*column+row%2*.29,.118+row*.216,-2.64+column*.028)
            m.box(pos,Vector3(.565,rng.randf_range(.193,.25),.47),str(["847d65","6a705a","999278","80816c"][rng.randi()%4]))
            if row==3:
                m.box(pos+Vector3(0,.13,0),Vector3(.54,.058,.49),"78904f")
                var tip:=pos+Vector3(0,rng.randf_range(.37,.62),-1.)
                m.cone(tip-Vector3.UP*.95,tip,.85,.47,"4b714e" if column%2 else "385d46")
    for i:int in 19:
        var top:=Vector3(-9.+i*.87,1.44+cos(i*.89)*.42,-7.5)
        m.cone(top-Vector3.UP*3.,top,3.,.18,"719274" if i%2 else "597b63",10)
    for i:int in 15:
        var root:=Vector3(-6.8+i*.79,rng.randf_range(-.17,.18),-4.53)
        if i in [6,7,8,9]:continue
        m.cone(root,root+Vector3.UP*rng.randf_range(1.65,2.52),.68,.035,"3b604b" if i%2 else "456a4f")
    for i:int in 600:
        var p:=Vector3(rng.randf_range(-4.,4.),0.,rng.randf_range(-2.,4.))
        if absf(p.x)<1.63 and absf(p.z)<.46:continue
        var tip:=p+Vector3(.042,rng.randf_range(.04,.19),.01)
        m.tri(p,p+Vector3.RIGHT*.043,tip,"abb95b" if i%2 else "677e39")
        if not i%6:
            m.rod(p,tip,.007,"517641")
            m.cone(tip,tip+Vector3.UP*.056,.038,.017,"ffda51" if i%5 else ("f7f0ca" if i%4 else "c78198"))
    prop(self,m.bake(),Vector3.ZERO)

func pose(t:float)->void:
    var run:=smoothstep(0.,.50,t)
    var up:=smoothstep(.38,.67,t)-smoothstep(1.29,1.55,t)
    var away:=smoothstep(1.30,1.78,t)
    var prance:=sin(PI*clampf(t/.50,0.,1.)*3.)
    var recoil:=sin(PI*clampf((t-1.29)/.49,0.,1.))
    var wobble:=sin(18.*(t-1.78))*exp(-6.*maxf(t-1.78,0.))*float(t>1.78)
    # Two short beats. Back feet take the weight, front knees fold
    # alongside the fleece. The wool only flies AFTER the second beat.
    var beat:=sin(PI*clampf((t-.67)/.30,0.,1.))+.89*sin(PI*clampf((t-.98)/.30,0.,1.))
    var pitch:=up*(.89-.208*beat)
    ram.rotation=Vector3(-pitch,PI*.5-.67*away,.078*wobble)
    ram.scale=Vector3.ONE*1.01
    var hip:=.648*(1.-cos(pitch))+.264*sin(pitch)
    ram.position=Vector3(-1.43+1.06*run+.65*up+.154*beat-.58*away,hip+.077*absf(prance)+.345*recoil,.07)
    ram.neck.rotation=Vector3(.10*prance+.94*up-.37*recoil+.37*wobble,-.24*away,0.)
    ram.tail.rotation.x=sin(t*25.)*.47
    for i:int in 4:
        var leg:=ram.legs[i]
        var side:=1. if i%2 else -1.
        leg.rotation.x=(pitch if i>=2 else -.41*up)+side*(.55*prance+.74*recoil)*(1. if i<2 else -1.)
        leg.rotation.z=side*.58*up if i<2 else 0.
    ewe.rotation.y=PI*.5-.48*smoothstep(.62,1.21,t)
    ewe.position=Vector3(.57+.032*beat+.22*away,0.,-.08)
    ewe.scale=Vector3(.9,.90-.045*beat,.90)
    ewe.neck.rotation.x=.75*(1.-smoothstep(.28,.83,t))+.11*beat+.25*away
    ewe.neck.rotation.y=-.91*(smoothstep(.45,.93,t)-smoothstep(1.6,2.2,t))
    ewe.tail.rotation.x=.39*sin(23.*t)
    for i:int in 2:
        var q:=ram.position if i else ewe.position
        shadows[i].position=Vector3(q.x-.54*up*i,.003,q.z)
        shadows[i].scale=Vector3(1.22,.7,.69)
    daisy.visible=t>=1.36
    daisy.rotation.x=.52*wobble
    var lift:=clampf((t-1.26)/.96,0.,1.)
    heart.position=Vector3(.24,1.18+lift*.81,.3)
    heart.visible=lift>0.
    heart.scale=Vector3.ONE*maxf(.001,smoothstep(0.,.23,lift)*(1.+.13*sin(17.*lift)))
    for i:int in wool.size():
        var u:=clampf((t-1.28-i%4*.016)/.57,0.,1.)
        var a:=i*2.4
        var radius:=u*(1.07+.12*(i%5))
        wool[i].visible=u>0. and u<1.
        wool[i].position=Vector3(.15+cos(a)*radius,.86+sin(a)*radius*.72+u*(1.-u),.53+.072*(i%3))
        wool[i].scale=Vector3.ONE*maxf(.001,(.31+.055*(i%4))*sin(PI*sqrt(u)))

func step(dt:float)->bool:
    time+=dt
    pose(time)
    return time>=LENGTH
