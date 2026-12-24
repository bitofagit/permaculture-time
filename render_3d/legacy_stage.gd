extends SubViewport
## An isolated tabletop inside the brass frame. One terrain mesh holds all
## twelve beds. Props share meshes and only change on a garden edit. The
## viewer runs at 24 updates/s during animation and sleeps between changes.
const Garden:=preload("res://sim/legacy_garden.gd")
const J:=preload("res://render_3d/joinery.gd")
const LAND:Array[String]=["667646","CC955D","AE8351","598043"]
const SOIL:Array[String]=["80593D","A3633F","8E5836","77462E"]
const EDGE:Array[String]=["40512E","A77644","8B5C35","385B2F"]
const DIM:=Vector2(820,578)
var eye:=Camera3D.new()
var sun:=DirectionalLight3D.new()
var world:=Node3D.new()
var cache:Dictionary[String,Mesh]={}
var rev:=-1
var signature:=PackedInt32Array()
var tick:=0.
var next:=0.
var pulse:=-1
var start:=-4.
var actor:MeshInstance3D
var spirit:MeshInstance3D
var flame:MeshInstance3D
var wand:MeshInstance3D
var root_pos:=Vector3.ZERO
var marks:=PackedVector2Array()
var stage:=0

func _ready()->void:
    size=Vector2i(DIM)
    own_world_3d=true
    transparent_bg=true
    render_target_update_mode=SubViewport.UPDATE_DISABLED
    msaa_3d=Viewport.MSAA_2X
    add_child(eye)
    eye.current=true
    eye.environment=Environment.new()
    eye.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    add_child(sun)
    sun.rotation_degrees=Vector3(-52,-35,0)
    sun.shadow_enabled=true
    sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
    sun.directional_shadow_max_distance=48.
    sun.shadow_opacity=.6
    add_child(world)

func put(mesh:Mesh,p:Vector3)->MeshInstance3D:
    var obj:=MeshInstance3D.new()
    obj.mesh=mesh
    obj.position=p
    world.add_child(obj)
    return obj

func prop(id:String,p:Vector3,span:float,angle:float=0.)->MeshInstance3D:
    if not cache.has(id):
        var script:=load("res://render_3d/works/"+id+".gd") as GDScript
        var piece:J=script.new()
        cache[id]=piece.bake()
    var mesh:=cache[id]
    var bounds:=mesh.get_aabb()
    var factor:=span/maxf(bounds.size.x,maxf(bounds.size.y,bounds.size.z))
    var obj:=put(mesh,p)
    obj.scale=Vector3.ONE*factor
    obj.rotation.y=angle
    obj.position-=obj.basis*Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)
    return obj

func spot(i:int,g:Garden)->Vector3:
    return Vector3((i%4-1.5)*2.67,.12+.18*g.plots[i][0],(floori(i/4.)-1)*2.76+.35)

func halo(m:MeshInstance3D,col:Color)->void:
    var mat:=StandardMaterial3D.new()
    mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    mat.albedo_color=col
    m.material_override=mat

func terrain(g:Garden)->void:
    var j:=J.new()
    var biome:=g.region()
    # The irregular edge is cut through the full depth of the soil slice.
    var rnd:=RandomNumberGenerator.new()
    rnd.seed=8271+biome
    for n:int in 40:
        var a:=n*TAU/40.
        var size_x:=7.76+.12*sin(a*7.)
        var size_z:=5.17+.18*sin(a*4.)
        var x:=pow(absf(cos(a)),.48)*signf(cos(a))*size_x
        var z:=pow(absf(sin(a)),.48)*signf(sin(a))*size_z
        var b:=(n+1)*TAU/40.
        var y:=pow(absf(cos(b)),.48)*signf(cos(b))*(7.76+.12*sin(b*7.))
        var w:=pow(absf(sin(b)),.48)*signf(sin(b))*(5.17+.18*sin(b*4.))
        var p:=Vector3(x,0,z)
        var q:=Vector3(y,0,w)
        j.tri(Vector3.ZERO,p,q,LAND[biome])
        j.tri(p,q,p+Vector3.DOWN*.64,EDGE[biome])
        j.tri(p+Vector3.DOWN*.64,q,q+Vector3.DOWN*.64,EDGE[biome])
        j.beam(p+Vector3.DOWN*.45,q+Vector3.DOWN*.45,.11,"CBA063")
    for i:int in g.N:
        var cell:=g.plots[i]
        var p:=spot(i,g)
        var soil:=Color(SOIL[biome]).darkened(cell[1]*.037+cell[2]*.07).to_html(false)
        j.box(p-Vector3.UP*p.y*.5,Vector3(2.50,p.y,2.53),soil)
        for side:int in [-1,1]:
            j.box(p+Vector3(1.23*side,0,0),Vector3(.085,.12,2.51),"AF8357")
            j.box(p+Vector3(0,0,1.23*side),Vector3(2.51,.12,.085),"C29760")
        if cell[1]==6:j.box(p+Vector3.UP*.016,Vector3(2.34,.023,2.34),"529491")
        for k:int in 32:
            var dot:=p+Vector3(rnd.randf_range(-1.11,1.11),.025,rnd.randf_range(-1.12,1.12))
            var tone:="B68D5C" if cell[2] else "956749"
            if k%3==0:tone="64432C"
            if cell[1]==6:tone="9FC9BC"
            elif biome==2 and not cell[0]:tone="E9D8B9"
            elif cell[5] and k%2:tone="302821"
            j.beam(dot,dot+Vector3(.08+.067*cell[2],.01,.056*sin(k*13.)),.039,tone)
        if cell[3]:
            var model:String=g.WOOD[biome] if cell[3]==1 else g.UNDER[biome]
            var span:=(.66+.55*cell[4])*(1.12 if cell[3]==1 else .86)
            prop(model,p+Vector3(0,.02,-.27),span,.18*sin(i*1.7))
        if i==g.planted:
            prop("urn",p+Vector3(-.72,.04,.36),.73)
            for n:int in 9:
                var angle:=n*TAU/9.
                var end:=Vector3(cos(angle),.01,sin(angle))
                j.rod(p+Vector3.UP*.04,p+end*.98+Vector3.UP*.04,.016,"FFDB8E",4)
    for n:int in 140:
        var side:=1 if n%2 else -1
        var p:=Vector3(side*rnd.randf_range(5.45,7.33),.01,rnd.randf_range(-3.85,3.67))
        if n%3==0:p=Vector3(rnd.randf_range(-6.,6.),.01,-4.11-rnd.randf()*.67)
        j.cone(p,p+Vector3(.052,.1+rnd.randf()*.25,.02),.078,0.,"A2AB57" if n%3 else "71843F",4)
        if n%5==0:j.box(p+Vector3.UP*.26,Vector3(.094,.091,.11),"FFCC6B" if n%2 else "EBA07C")
    put(j.bake(),Vector3.ZERO)
    var back:=[["barn","willow"],["flora_date_palm","flora_date_palm"],["windmill","flora_mallee"],["flora_banana","flora_inga"]]
    prop("heath" if g.ghost() else str(back[biome][0]),Vector3(-6.18,0,-3.35),3.35,.39)
    prop(str(back[biome][1]),Vector3(6.26,0,-3.06),3.17,-.31)
    prop("catch",Vector3(6.36,0,.28),1.98,-.62)
    prop("kiln" if g.village() else "heap",Vector3(6.28,0,3.09),2.05,-.58)
    prop("lantern" if g.ghost() else "bell",Vector3(-6.48,0,3.03),1.9,.52)
    for i:int in 5:prop("wall",Vector3(-4.8+2.4*i,0,-4.38),2.45)
    if g.ghost():
        spirit=prop("wisp",Vector3(-6.34,.36,.12),2.22,.31)
        root_pos=spirit.position
        var mat:StandardMaterial3D=spirit.mesh.surface_get_material(0).duplicate() as StandardMaterial3D
        mat.emission_enabled=true
        mat.emission=Color("62dfbd")
        mat.emission_energy_multiplier=.47
        spirit.material_override=mat
        if g.planted<0:prop("urn",Vector3(-5.81,.01,1.45),1.06)
    else:prop("owl",Vector3(-6.31,.03,.28),1.55,.51)
    prop("hearth",Vector3(3.98,0,-3.88),1.29)
    var fire:=J.new()
    for n:int in 7:
        var p:=Vector3(.16*cos(n),0,.14*sin(n))
        fire.cone(p,p+Vector3(-.064,.46+.21*sin(5.*n),0),.136,.002,"FFB74C",5)
    flame=put(fire.bake(),Vector3.ZERO)
    halo(flame,Color("FFB64A"))

func night_watch(g:Garden)->void:
    var j:=J.new()
    j.box(Vector3(0,-.22,-1),Vector3(26,.38,25),"48583F")
    # A distant blue ridge behind the lanterns leaves the moon visible.
    for i:int in range(-8,9):
        j.cone(Vector3(i*2.7,-.24,-10.),Vector3(i*2.7,4.5+cos(1.6*i),-10.),4.1,0.,"264142",8)
    for i:int in range(-4,5):
        prop("willow" if i%2 else "oak",Vector3(i*2.84,-.1,-5.-cos(i)),6.5,i*.25)
        prop("wall",Vector3(i*2.64,0,-2.2),2.71)
    for i:int in [-1,0,1]:
        j.cone(Vector3(3.72*i,0,0),Vector3(3.72*i,.075,0),1.51,1.46,"927955",16)
        for n:int in 16:
            var p:=Vector3(3.72*i+cos(n*TAU/16.)*1.47,.081,sin(n*TAU/16.)*1.47)
            j.box(p,Vector3(.09,.11,.07),"FFD486")
    for i:int in 4:prop("lantern",Vector3(3.72*(i-1.5),0,-.42),2.35)
    put(j.bake(),Vector3.ZERO)
    actor=prop("shambler" if g.watch_round%2 else "ratking",Vector3((g.watch_lane()-1)*3.72,.1,0),2.12)
    root_pos=actor.position
    var tool:=J.new()
    if g.watch_tool==0:tool.cone(Vector3.ZERO,Vector3(0,.09,0),.09,.061,"A29072",6)
    if g.watch_tool==1:
        tool.rod(Vector3.DOWN*.22,Vector3.ZERO,.041,"996543")
        for side:int in [-1,1]:
            tool.rod(Vector3.ZERO,Vector3(side*.14,.23,0),.03,"C98F54")
            tool.rod(Vector3(side*.14,.23,0),Vector3(0,.21,.22),.012,"F5D392")
    if g.watch_tool==2:
        for i:int in range(-5,5):
            var a:=Vector3(.014*i*i,i*.109,0)
            var b:=Vector3(.014*(i+1)*(i+1),(i+1)*.109,0)
            tool.rod(a,b,.024,"C68444")
        tool.rod(Vector3(.35,.545,0),Vector3(.35,-.545,0),.004,"FDE4BE")
        tool.rod(Vector3(.34,0,0),Vector3(-.24,0,-.6),.011,"FADC98")
    if g.watch_tool==3:
        for side:int in [-1,1]:
            tool.rod(Vector3(.05*side,0,.31),Vector3(.05*side,0,-.69),.049,"49606C")
            tool.rod(Vector3(.05*side,0,-.61),Vector3(.05*side,0,-.66),.055,"E1AA53")
        tool.box(Vector3(0,-.055,.23),Vector3(.166,.14,.37),"98633F")
    wand=put(tool.bake(),Vector3.ZERO)

func rebuild(g:Garden)->void:
    rev=g.revision
    stage=g.watch
    spirit=null
    flame=null
    actor=null
    wand=null
    remove_child(world)
    world.queue_free()
    world=Node3D.new()
    add_child(world)
    var night:=g.ghost() or g.watch>0
    eye.environment.ambient_light_color=Color("BCCEF7") if night else Color("FCEAD7")
    eye.environment.ambient_light_energy=.78 if night else .53
    sun.light_color=Color("B5D6FF") if night else Color("FFEDD0")
    sun.light_energy=1.04 if night else 1.21
    marks.clear()
    if g.watch:
        eye.projection=Camera3D.PROJECTION_PERSPECTIVE
        eye.fov=55.
        eye.position=Vector3(0,1.62,8.4)
        eye.look_at(Vector3(0,1.21,0))
        night_watch(g)
    else:
        eye.projection=Camera3D.PROJECTION_ORTHOGONAL
        eye.size=11.67
        eye.position=Vector3(0,18,14)
        eye.look_at(Vector3.ZERO)
        terrain(g)
        for i:int in g.N:marks.append(eye.unproject_position(spot(i,g)+Vector3.BACK*.61))
    if night:
        for x:int in [-1,1]:
            var glow:=OmniLight3D.new()
            world.add_child(glow)
            glow.position=Vector3(x*(5.58 if g.watch else 6.16),1.57,0. if g.watch else 3.03)
            glow.light_color=Color("FFB564")
            glow.light_energy=4.
            glow.omni_range=5.

func refresh(g:Garden,dt:float)->void:
    tick+=dt
    if pulse!=g.pulse:
        pulse=g.pulse
        start=tick
    var t:=tick-start
    var dirty:=rev!=g.revision
    if dirty:
        # Selecting a bed or reading a letter only changes the 2D layer.
        # Compare the small displayed state before rebuilding any meshes.
        var fresh:=PackedInt32Array([g.mode,g.region(),g.watch,g.watch_round,g.watch_tool,g.watch_lane(),int(g.village()),g.planted])
        for p:PackedInt32Array in g.plots:fresh.append_array(p)
        if fresh!=signature:
            signature=fresh
            rebuild(g)
        rev=g.revision
    if not dirty and (next>tick or (not spirit and not actor and not g.warm and t>1.7)):return
    next=tick+1./24.
    if spirit:
        spirit.position=root_pos+Vector3(0,.19*sin(tick*2.1),0)
        spirit.rotation.y=.3+.26*sin(tick)
    if flame:
        var f:=clampf(t*.98,0.,1.)
        flame.visible=g.warm or (g.effect=="kiln" and t<1.6)
        flame.position=Vector3(3.98,1.,-3.88)
        if g.effect=="kiln":
            flame.position=flame.position.lerp(Vector3(6.28,1.93,3.09),f)+Vector3.UP*sin(f*PI)*2.
        flame.scale=Vector3(1.,(.85+.23*sin(21*tick))*(clampf(t*3.5,.05,1.) if g.warm else 1.),1.)
    if actor:
        var f:=clampf(t*4.-.68,0.,1.) if g.effect=="shot" and g.shot_hit else 1.
        actor.visible=f>.05
        actor.position=root_pos+Vector3(.31*sin(tick*2.2),absf(sin(tick*2.5))*.22,0)
        actor.rotation.z=.1*cos(tick*2.3)
        var recoil:=maxf(0.,1.-t*3.) if g.effect=="shot" else 0.
        wand.position=eye.position+Vector3(.39,-.37+.06*recoil,-.99+.16*recoil)
        wand.look_at(Vector3((g.aim-1)*3.72,1.,0))
        wand.rotate_object_local(Vector3.RIGHT,recoil*.29)
    render_target_update_mode=SubViewport.UPDATE_ONCE
