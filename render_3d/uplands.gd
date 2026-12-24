extends Node3D
## Kit's outlying fields. The stonework, tree crowns and meadow flowers
## are baked together. Only three gate leaves and the moving stock animate.
const J:=preload("res://render_3d/joinery.gd")
const Drive:=preload("res://sim/shepherd.gd")
var gates:Array[MeshInstance3D]=[]
var leaves:Array[MeshInstance3D]=[]
var grass:=ShaderMaterial.new()
var rng:=RandomNumberGenerator.new()
var prints:Array[MeshInstance3D]=[]
var trail:=0
var previous:=Vector2.INF

static func level(x:float,z:float)->float:
    return -.054*z+.23*sin(x*.43+z*.25)+.11*sin(z*.84-x*.4)+.043*cos(x*1.3+z)

static func ground(x:float,z:float,y:float=0.)->Vector3:
    return Vector3(x,level(x,z)+y,z)

func prop(m:Mesh,at:Vector3)->MeshInstance3D:
    var a:=MeshInstance3D.new()
    add_child(a)
    a.mesh=m
    a.position=at
    return a

func pick(options:Array[String])->String:return options[rng.randi_range(0,options.size()-1)]

func dry_stone(m:J,a:Vector2,b:Vector2,h:float=.68)->void:
    var across:=absf(a.x-b.x)>absf(a.y-b.y)
    var length:=a.distance_to(b)
    if length<.1:return
    var along:=a.direction_to(b)
    var rock:Array[String]=["898371","b7ac92","736f5d","9b927a","9e9687","646454","79766b"]
    for row:int in 4:
        var d:=0.
        var y:=h*.29*row
        while d<length-.01:
            var span:=minf(length-d,rng.randf_range(.19,.31) if row==3 else rng.randf_range(.33,.68))
            var point:=a+along*(d+span*.5)
            var thick:=.44-row*.04+rng.randf_range(-.035,.035)
            var size:=Vector3(span+.008,.29*h+.04,thick)
            if row==3:size.y=rng.randf_range(.14,.24)
            if not across:size=Vector3(size.z,size.y,size.x)
            var p:=ground(point.x,point.y,y+size.y*.39)
            m.box(p,size,pick(rock))
            if row==3 and rng.randf()<.45:
                m.box(p+Vector3.UP*size.y*.51,size*Vector3(.9,.084,.83),pick(["908746","657333","96915a"]))
            d+=span

func crown(m:J,centre:Vector3,rad:float,dye:String)->void:
    var top:=centre+Vector3.UP*(rad*.69)
    var bottom:=centre-Vector3.UP*(rad*.51)
    for i:int in 8:
        var a:=i*PI*.25
        var b:=(i+1)*PI*.25
        var from:=centre+Vector3(cos(a),.1*sin(a*3.),sin(a))*rad
        var to:=centre+Vector3(cos(b),.1*sin(b*3.),sin(b))*rad
        m.tri(from,to,top,dye)
        m.tri(to,from,bottom,dye)

func rowan(m:J,x:float,z:float,s:float,r:Drive)->void:
    var p:=ground(x,z)
    var a:=p+Vector3(-.3,1.3,.08)*s
    m.cone(p-Vector3.UP*.14,a,.22*s,.142*s,"513323")
    for i:int in 9:
        var v:=Vector3(sin(i*2.39),.3+.19*(i%4),cos(i*2.39))*s
        var tip:=a+v*1.34+Vector3(-.47,.47,0.)*s
        var knee:=a+v*.59
        m.cone(a,knee,.13*s,.082*s,"584337")
        m.cone(knee,tip,.082*s,.026*s,"614538")
        if not r.winter:
            var tones:Array[String]=["486636","508032","8c993d","92aa43","688730","92a64c"]
            if not r.spring:tones=["aa682f","c28032","916426","97762f","b8983d","c3a645"]
            for j:int in 8:
                var end:=tip+Vector3(rng.randf_range(-.61,.61),rng.randf_range(-.24,.48),rng.randf_range(-.62,.62))*s
                crown(m,end,s*rng.randf_range(.39,.91),pick(tones))
        else:
            for j:int in 3:m.rod(tip,tip+(v*.25+Vector3(sin(j*2.),.66,cos(j*2.))*.44)*s,.022*s,"705449",4)

func gate(m:J,i:int)->void:
    var x:=Drive.FIELD_X[i]
    var z:=Drive.FENCE
    var tint:=Drive.Grass.INK[i]
    var hinge:=ground(x-Drive.MOUTH,z,.06)
    for side:float in [-1.,1.]:
        var p:=ground(x+side*Drive.MOUTH,z)
        m.box(p+Vector3.UP*.7,Vector3(.235,1.5,.235),"674733")
        m.box(p+Vector3.UP*1.26,Vector3(.258,.19,.258),tint)
        m.box(p+Vector3.UP*1.47,Vector3(.283,.1,.283),"ffcd72")
        if side<0.:
            m.rod(p+Vector3.UP*1.5,p+Vector3.UP*2.43,.032,"6b5038")
            var v:=p+Vector3.UP*2.4
            m.tri(v,v+Vector3(-.82,-.16,.12),v-Vector3.UP*.47,tint)
            m.tri(v,v+Vector3(-.15,-.018,.021),v-Vector3.UP*.47,"fff0ca")
    var g:=J.new()
    var end:=ground(x+Drive.MOUTH,z,.06)-hinge
    for n:int in 4:
        var up:=Vector3.UP*(.22+n*.259)
        g.beam(up,up+end,.089,"efc479" if n==3 else "ad7139")
    for u:float in [.08,.96]:g.box(end*u+Vector3.UP*.61,Vector3(.137,.96,.145),"80512e")
    g.beam(end*.08+Vector3.UP*.24,end*.96+Vector3.UP*.98,.082,"825437")
    gates.append(prop(g.bake(),hinge))

func meadow(m:J,x:float,z:float,h:float,flower:bool,kind:int)->void:
    var base:=ground(x,z,-.012)
    var col:=pick(["7f9736","77883a","829538","abac4f","bbbb60","607d38"])
    for j:int in 3:
        var dir:=Vector3(cos(j*2.4+x),0,sin(j*2.4+x))
        var side:=dir.cross(Vector3.UP)*.044
        var p:=base+dir*.075
        var tip:=p+(Vector3.UP+dir*.62)*h
        m.tri(p-side,p+side,tip,col)
    if flower:
        var paint:String=["ebaeb0","ffe890","f5e9d9"][kind]
        var bud:=base+Vector3(.02,h+.043,.02)
        m.rod(base,bud,.012,"58712c",3)
        crown(m,bud,.074,paint)
        if kind==1:m.rod(bud,bud+Vector3.UP*.095,.034,"ffc23d",4)

func build(r:Drive)->void:
    rng.seed=42422
    var ground_mesh:=J.new()
    for iz:int in range(-26,27):
        for ix:int in range(-49,49):
            var x:=ix*.5
            var z:=iz*.5
            var a:=ground(x,z)
            var b:=ground(x+.5,z)
            var c:=ground(x,z+.5)
            var d:=ground(x+.5,z+.5)
            ground_mesh.tri(a,b,c,"ffffff")
            ground_mesh.tri(c,b,d,"ffffff")
    grass.shader=preload("res://render_3d/ley_floor.gdshader")
    grass.set_shader_parameter("snow",.87 if r.winter else 0.)
    grass.set_shader_parameter("opening",r.slot)
    grass.set_shader_parameter("mud",Vector3(r.wet[0],r.wet[1],r.wet[2]))
    prop(ground_mesh.bake(),Vector3.ZERO).material_override=grass
    var m:=J.new()
    var edge:=-Drive.WIDTH
    for i:int in 3:
        var x:=Drive.FIELD_X[i]
        dry_stone(m,Vector2(edge,r.FENCE),Vector2(x-r.MOUTH,r.FENCE))
        gate(m,i)
        edge=x+r.MOUTH
        var tufts:=J.new()
        for j:int in 437:
            var a:=x+rng.randf_range(-3.65,3.65)
            var b:=rng.randf_range(-9.,r.FENCE-.07)
            meadow(tufts,a,b,rng.randf_range(.115,.33),r.spring and rng.randf()<.35,i)
        leaves.append(prop(tufts.bake(),Vector3.ZERO))
        if i<2:dry_stone(m,Vector2(x+3.85,-10.),Vector2(x+3.85,r.FENCE))
    dry_stone(m,Vector2(edge,r.FENCE),Vector2(r.WIDTH,r.FENCE))
    for side:float in [-1.,1.]:
        dry_stone(m,Vector2(r.slot+side*r.GAP,r.MID),Vector2(side*r.WIDTH,r.MID),.56)
        dry_stone(m,Vector2(side*r.WIDTH,-10.),Vector2(side*r.WIDTH,r.MAX_Z+.55))
        dry_stone(m,Vector2(0,r.MAX_Z+.55),Vector2(side*r.WIDTH,r.MAX_Z+.55),.49)
        var post:=ground(r.slot+side*r.GAP,r.MID)
        m.box(post+Vector3.UP*.52,Vector3(.18,1.07,.18),"835439")
        m.box(post+Vector3.UP*.96,Vector3(.194,.181,.194),"f2cc76")
    for t:Vector3 in [Vector3(14.,1.27,-4.),Vector3(-13.,1.35,-1.),Vector3(14.,1.44,3.5),Vector3(-13.85,1.,5.9),Vector3(5.,.83,-10.),Vector3(-7.,.87,-10.6)]:
        rowan(m,t.x,t.z,t.y,r)
    for i:int in 2450:
        var x:=rng.randf_range(-14.,14.)
        var z:=rng.randf_range(-8.,9.)
        var edge_strip:=absf(x)>11.43 or (absf(z-r.MID)<.71 and absf(x-r.slot)>r.GAP+.15) or (absf(z-r.FENCE)<.76 and absf(x-roundf(x/7.7)*7.7)>1.78)
        if edge_strip or z>r.FENCE:
            meadow(m,x,z,rng.randf_range(.15,.42) if edge_strip else rng.randf_range(.066,.133),edge_strip and not r.winter and rng.randf()<.48,i%3)
    prop(m.bake(),Vector3.ZERO)
    var mark:=J.new()
    mark.box(Vector3.ZERO,Vector3(.085,.018,.126),"836641")
    var stamp:=mark.bake()
    for i:int in 14:
        prints.append(prop(stamp,Vector3.ZERO))
        prints[i].hide()
    animate(r,0.)

func animate(r:Drive,dt:float)->void:
    var amounts:=Vector3.ZERO
    for i:int in 3:
        var value:=float(r.cover[i])
        if i==r.choice and not r.practice_only() and r.home_gate():
            value=lerpf(value,r.after[i],smoothstep(.08,1.2,r.elapsed))
        amounts[i]=value*.01
        gates[i].rotation.y=1.49*smoothstep(0.,1.,r.open_length) if i==r.choice else 0.
        leaves[i].visible=value>40.
    grass.set_shader_parameter("sward",amounts)
    if previous.distance_to(r.collie)>.32:
        previous=r.collie
        var mark:=prints[trail]
        trail=(trail+1)%prints.size()
        var p:=previous+Vector2(.112 if trail%2 else -.112,0.).rotated(r.speed.angle()-PI*.5)
        mark.position=ground(p.x,p.y,.029)
        mark.rotation.y=atan2(r.speed.x,r.speed.y)
        mark.scale=Vector3.ONE
        mark.show()
    for m:MeshInstance3D in prints:
        if m.visible:
            m.scale*=exp(-dt*1.1)
            if m.scale.x<.17:m.hide()
