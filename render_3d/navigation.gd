extends Node3D
## The navigation is a single summit pound. Chainage along its bends, in
## metres, drives both directions of traffic. A boat leaving the playable
## parish travels another 148 m before it can re-enter at the opposite end.
const C:=preload("res://sim/canal.gd")
const J:=preload("res://render_3d/joinery.gd")
const Boats:=preload("res://render_3d/canal_boats.gd")
const Gates:=preload("res://render_3d/stop_gates.gd")
const V:=preload("res://sim/valley.gd")
const UP:=Vector3.UP
const OAK:="78533A"
const DARK:="274246"
const BRASS:="D4A260"
const FLEET:=8
var boats:Array[Node3D]=[]
var berthed:Node3D
var route:=Curve2D.new()
var length:=0.
var start_north:=0.
var start_south:=0.
var elapsed:=0.
var water:=ShaderMaterial.new()

func piece(m:J,limit:=0.)->MeshInstance3D:
    var n:=MeshInstance3D.new()
    n.mesh=m.bake()
    n.visibility_range_end=limit
    add_child(n)
    return n

func point(z:float,d:float,level:float)->Vector3:
    return Vector3(C.centre(z)+C.scale_x(z)*d,level,z)

func strip(m:J,z:float,end:float,d:float,e:float,a:float,b:float,h:float,tone:String)->void:
    var p:=point(z,d,h)
    var q:=point(z,e,h)
    var r:=point(end,a,h)
    var s:=point(end,b,h)
    m.tri(p,q,r,tone)
    m.tri(q,s,r,tone)

func edge(m:J,p:Vector3,q:Vector3,drop:float,tone:String)->void:
    var foot:=UP*drop
    m.tri(p,q,p-foot,tone)
    m.tri(q,q-foot,p-foot,tone)

func masonry(lo:int,hi:int)->void:
    var m:=J.new()
    var ripples:=J.new()
    var trim:=J.new()
    for j:int in range(lo,hi,2):
        var z:=float(j)
        var end:=z+2.
        var a:=C.width(z)
        var b:=C.width(end)
        strip(ripples,z,end,-a,a,-b,b,C.LEVEL,"35747B")
        var bridge:=z>=C.SOUTH-1. and z<C.NORTH+1.
        for sign_x:float in [-1.,1.]:
            var in_a:=a*sign_x
            var in_b:=b*sign_x
            var out_a:=(a+3.1)*sign_x
            var out_b:=(b+3.1)*sign_x
            var left:=point(z,in_a,C.PATH)
            var right:=point(end,in_b,C.PATH)
            var l:=point(z,out_a,C.PATH)
            var r:=point(end,out_b,C.PATH)
            var stone:="B2A18B" if posmod(j,10)==0 else "A9967E"
            strip(m,z,end,in_a,out_a,in_b,out_b,C.PATH,"B09A7E" if not bridge else "A18D76")
            strip(m,z,end,in_a,in_a+.39*sign_x,in_b,in_b+.39*sign_x,C.PATH+.016,stone)
            edge(m,left,right,1.12,"65594C")
            edge(m,l,r,1.33,"716351")
            trim.beam(left+UP*.015,right+UP*.015,.065,"CFC1A5")
            if bridge:
                strip(m,z,end,in_a,out_a,in_b,out_b,19.1,"594A42")
                for rail:float in [.56,1.08]:
                    trim.beam(l+UP*rail,r+UP*rail,.082,DARK)
                trim.rod(l,l+UP*1.11,.063,DARK,6)
                trim.box(l+UP*1.12,Vector3(.16,.086,.16),BRASS)
                m.beam(l-UP*.97,r-UP*.97,.37,"A58D71")
                trim.beam(left,right,.16,DARK)
                if j%6==0:
                    m.beam(l-UP*1.14,Vector3(234.+sign_x*3.49,17.96,z),.33,"736052")
            elif j%40==0 and absf(z+582.)>28.:
                var foot:=left+Vector3.RIGHT*.38*sign_x
                trim.rod(foot,foot+UP*.31,.122,DARK)
                trim.rod(foot+UP*.26,foot+UP*.36,.187,"293738")
                trim.rod(foot+UP*.36,foot+UP*.395,.174,"DFD6B6")
    piece(m)
    piece(trim,148.)
    var surface:=piece(ripples)
    surface.material_override=water
    surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func hardware(solid:Callable)->void:
    var m:=J.new()
    # Buttresses carry the wider trough above the old stone piers.
    for j:int in 10:
        var z:=C.SOUTH+j*18.
        for s:float in [-1.,1.]:
            var top:=Vector3(234.+3.72*s,17.6,z)
            m.box(top,Vector3(.54,1.26,3.81),"917962")
            m.box(top+UP*.53,Vector3(.84,.31,4.14),"C5AF90")
            for k:int in 3:
                var pier:=top+Vector3(0,-2.62,k*1.3-1.3)
                m.beam(pier,pier+Vector3(2.38*s,4.27,0),.43,"8D755F")
            var lamp:=Vector3(234.+6.28*s,C.PATH,z)
            m.rod(lamp,lamp+UP*2.81,.075,DARK)
            m.box(lamp+UP*2.84,Vector3(.33,.16,.33),DARK)
            m.box(lamp+UP*3.12,Vector3(.29,.43,.29),"F2CC83")
            m.cone(lamp+UP*3.35,lamp+UP*3.59,.33,.07,DARK,4)
    # Both abutments meet the earth. The approach next to the wharf is
    # exactly level with the copings and the path on the bridge.
    for z:float in [C.SOUTH,C.NORTH]:
        for s:float in [-1.,1.]:
            var pos:=Vector3(234.+5.06*s,11.58,z)
            m.box(pos,Vector3(2.58,16.22,3.47),"826E59")
            for i:int in 8:m.box(pos+UP*(7.42-1.8*i),Vector3(2.71,.19,3.62),"AC9475")
    piece(m)
    var quay:=Boats.wharf()
    add_child(quay)
    quay.position=Vector3(240.15,C.PATH,-577.)
    quay.rotation.y=PI*.5
    for box:Vector4 in [Vector4(-7.,7.5,12.,8.),Vector4(5.,4.,1.5,1.5),Vector4(13.,6.,7.,4.)]:
        solid.call(Vector2(240.15+box.y,-577.-box.x),Vector2(box.w,box.z))
    m=J.new()
    m.box(Vector3(248.21,C.PATH-.53,-577.),Vector3(9.95,1.05,40.),"887661")
    for i:int in 12:
        var stone:=Vector3(253.01,C.PATH-.085,-596.+i*3.56)
        m.box(stone,Vector3(.39,.26,3.51),"B5997A")
    piece(m)
    var stop:=Gates.build()
    stop.position=Vector3(234.,C.LEVEL,-644.)
    stop.rotation.y=-PI*.5
    add_child(stop)
    berthed=Boats.boat(2)
    add_child(berthed)
    berthed.position=Vector3(238.91,C.LEVEL,-567.7)
    berthed.rotation.y=PI*.5
    # Hemp lines hold the moored boat outside both passing lanes.
    m=J.new()
    for s:float in [-1.,1.]:
        var p:=berthed.position+Vector3(.57,.47,s*6.73)
        var q:=Vector3(240.52,C.PATH+.2,p.z+s*1.39)
        m.rod(p,p.lerp(q,.5)-UP*.2,.029,OAK)
        m.rod(p.lerp(q,.5)-UP*.2,q,.029,OAK)
    piece(m,100.)

func build(solid:Callable)->void:
    name="Mossbeck Navigation"
    water.shader=preload("res://render_3d/canal_water.gdshader")
    route.bake_interval=.65
    for i:int in range(int(C.FIRST),int(C.LAST)+1,2):
        route.add_point(Vector2(C.centre(i),i))
    for lo:int in range(int(C.FIRST),int(C.LAST),104):masonry(lo,mini(lo+104,int(C.LAST)))
    hardware(solid)
    length=route.get_baked_length()
    start_north=route.get_closest_offset(Vector2(234.,-475.))
    start_south=route.get_closest_offset(Vector2(234.,-404.))
    for i:int in FLEET*2:
        var vessel:=Boats.boat(i%2)
        add_child(vessel)
        boats.append(vessel)
    sync(0.)

func sync(dt:float)->void:
    elapsed+=dt
    water.set_shader_parameter("seconds",fmod(elapsed,7200.))
    Boats.sync(berthed,elapsed,0.)
    for i:int in boats.size():
        var sign_z:=1. if i%2==0 else -1.
        var speed:=1.61 if sign_z>0. else 1.48
        var distance:=fposmod((start_north if sign_z>0. else start_south)+floori(i*.5)*length/FLEET+elapsed*sign_z*speed,length)
        var dir:=route.sample_baked(distance-3.5).direction_to(route.sample_baked(distance+3.5))*sign_z
        var centre:=route.sample_baked(distance)+dir.orthogonal()*1.46
        var boat:=boats[i]
        boat.position=Vector3(centre.x,C.LEVEL,centre.y)
        boat.rotation.y=atan2(-dir.y,dir.x)
        Boats.sync(boat,elapsed,speed)
