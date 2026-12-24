extends RefCounted
## Walking directions are gold and lie on the ground. Blue moving flecks
## belong to the evidence itself. The latter may travel *against* the
## direction of the investigation. Never reverse a flow to help navigation.
const Garden:=preload("res://render_3d/regional_gardens.gd")
const J:=preload("res://render_3d/joinery.gd")
const STEP:=.5
const SPACING:=.78
const COUNT:=18
var grid:=AStarGrid2D.new()
var path:=PackedVector2Array()
var focus_point:=Vector3.ZERO
var goal:=-1
var anchor:=Vector2.INF
var tracks:=MultiMeshInstance3D.new()
var traces:=MultiMeshInstance3D.new()
var direction:=Vector2.ZERO
var near:=false
var length:=0.
var samples:=PackedVector3Array()
var vectors:=PackedVector3Array()
var animation_id:=-1

func batch(owner:Garden,node:MultiMeshInstance3D,shape:J,count:int)->void:
    var m:=MultiMesh.new()
    m.transform_format=MultiMesh.TRANSFORM_3D
    m.instance_count=count
    m.visible_instance_count=0
    m.mesh=shape.bake()
    var mat:=m.mesh.surface_get_material(0) as StandardMaterial3D
    mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    node.multimesh=m
    node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    owner.add_child(node)

func setup(yard:Garden)->void:
    var feathers:=J.new()
    # Split, feathered tips with a dark enamel rim. Their actual depth
    # lets a wall hide the next step and keeps the marks out of the sky.
    for s:float in [-1.,1.]:
        var tip:=Vector3(0,.085,-.21)
        var flank:=Vector3(.18*s,.07,.12)
        feathers.tri(tip,flank,Vector3(0,.07,.012),"53371C")
        feathers.tri(tip+Vector3(0,.006,.046),flank*Vector3(.81,1.13,.62),Vector3(0,.081,-.031),"FFBE42")
        feathers.tri(Vector3(0,.093,-.16),Vector3(.079*s,.089,-.016),Vector3(0,.091,-.08),"FFFDD3")
    batch(yard,tracks,feathers,COUNT)
    var seed:=J.new()
    seed.cone(Vector3(0,0,.105),Vector3.ZERO,.005,.037,"19979E",6)
    seed.cone(Vector3.ZERO,Vector3(0,0,-.092),.037,.013,"91FFF1",6)
    seed.cone(Vector3(0,0,-.092),Vector3(0,0,-.12),.021,.001,"FFFECE",6)
    batch(yard,traces,seed,28)
    # One static grid for the active plot. Mirror the walker clearance,
    # including narrow pens, and disallow diagonal corner cutting.
    grid.region=Rect2i(-28,-24,57,49)
    grid.cell_size=Vector2.ONE*STEP
    grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
    grid.update()
    for wall:AABB in yard.walls:barriers.append(wall.grow(.27))
    for y:int in range(-24,25):
        for x:int in range(-28,29):
            var id:=Vector2i(x,y)
            if not yard.free_at(Vector2(id)*STEP):grid.set_point_solid(id)

func clear_cell(id:Vector2i)->bool:
    return grid.region.has_point(id) and not grid.is_point_solid(id)

# Visibility for walking is stricter than the survey ray. Walkers have
# width. Reject shortcuts through a fence corner even if the eye can see
# over it. Collapse consecutive clear grid edges into a straight ribbon.
var barriers:Array[AABB]=[]

func line_open(a:Vector2,b:Vector2)->bool:
    var start:=Vector3(a.x,.015,a.y)
    var end:=Vector3(b.x,.015,b.y)
    for wall:AABB in barriers:
        if wall.intersects_segment(start,end)!=null:return false
    return true

func simplify(points:PackedVector2Array)->PackedVector2Array:
    if points.size()<3:return points
    var result:=PackedVector2Array([points[0]])
    var head:=0
    while head<points.size()-1:
        var far:=points.size()-1
        while far>head+1 and not line_open(points[head],points[far]):far-=1
        result.append(points[far])
        head=far
    return result

func route(yard:Garden,feet:Vector2,index:int)->void:
    path.clear()
    samples.clear()
    vectors.clear()
    length=0.
    anchor=feet
    goal=index
    if goal<0:return
    focus_point=yard.owl_point if goal==yard.TUTOR else yard.sites[goal]
    var dest:=Vector2(focus_point.x,focus_point.z)
    direction=feet.direction_to(dest)
    # Stop outside the crop. On arrival the reticle directs the eyes to
    # the specimen. Presence alone must never award an observation.
    var origin:=Vector3(feet.x,1.61,feet.y)
    near=origin.distance_to(focus_point)<3.16 and yard.clear_line(origin,focus_point)
    if near:return
    var start:=Vector2i((feet/STEP).round())
    var best:=INF
    for y:int in range(-1,2):
        for x:int in range(-1,2):
            var cell:=Vector2i((feet/STEP).round())+Vector2i(x,y)
            var d:=feet.distance_squared_to(Vector2(cell)*STEP)
            if d<best and clear_cell(cell):
                best=d
                start=cell
    if best==INF:return
    var centre:=Vector2i((dest/STEP).round())
    var finish:=start
    best=INF
    for y:int in range(-6,7):
        for x:int in range(-6,7):
            var cell:=centre+Vector2i(x,y)
            var pt:=Vector2(cell)*STEP
            var d:=pt.distance_to(dest)
            if d<1.58 or d>2.65 or not clear_cell(cell):continue
            var cost:=feet.distance_to(pt)+absf(d-2.33)*1.32
            if cost>=best or not yard.clear_line(Vector3(pt.x,1.61,pt.y),focus_point):continue
            best=cost
            finish=cell
    if best==INF:return
    var cells:=grid.get_point_path(start,finish)
    # Smoothing must start from the actual feet. A snapped start on
    # the other side of a corner can send a walker back and forth.
    if cells.size()>0 and cells[0].distance_squared_to(feet)>.0001:cells.insert(0,feet)
    path=simplify(cells)
    if path.size()<2:return
    # Anchor marks from the far end so they stay put as the observer
    # walks. Only the nearest fourteen metres need geometry.
    var gap:=.07
    for i:int in range(path.size()-1,0,-1):
        var a:=path[i]
        var b:=path[i-1]
        var distance:=a.distance_to(b)
        length+=distance
        while gap<distance:
            var q:=a.move_toward(b,gap)
            samples.append(Vector3(q.x,.055,q.y))
            vectors.append(Vector3(a.x-b.x,0,a.y-b.y).normalized())
            gap+=SPACING
        gap-=distance
    direction=feet.direction_to(path[1])

func update(yard:Garden,feet:Vector2,index:int,time:float,show_path:bool,show_flow:bool)->void:
    tracks.visible=show_path and index>=0
    traces.visible=show_flow
    if traces.visible:animate(yard,time)
    if not tracks.visible:return
    # No path search when panning or standing. Only update the transforms
    # of the single instanced strip while the highlight travels along it.
    if goal!=index or anchor.distance_squared_to(feet)>.16:route(yard,feet,index)
    var count:=mini(samples.size(),COUNT)
    tracks.multimesh.visible_instance_count=count
    for i:int in count:
        var k:=samples.size()-1-i
        var size:=.91+.23*pow(.5+.5*cos(k*1.05+time*5.),4.)
        var basis:=Basis.looking_at(vectors[k]).scaled(Vector3.ONE*size)
        tracks.multimesh.set_instance_transform(i,Transform3D(basis,samples[k]))

# Short local motion studies in the goggles. A sketch of a process, not
# particle physics or an observation of an unmeasured underground flux.
func mark(i:int,pos:Vector3,axis:Vector3,amount:float=1.)->void:
    var up:=Vector3.RIGHT if absf(axis.normalized().y)>.96 else Vector3.UP
    var basis:=Basis.looking_at(axis,up).scaled(Vector3.ONE*amount)
    traces.multimesh.set_instance_transform(i,Transform3D(basis,pos))

func animate(yard:Garden,t:float)->void:
    var id:=yard.lesson.key
    var count:=22 if id in ["turn","rill","gust"] else 13
    traces.multimesh.visible_instance_count=count
    var a:=yard.sites[animation_id]
    for i:int in count:
        var f:=fposmod(t*.49+i*.618034,1.)
        var side:=sin(i*2.37)
        var wave:=.12*sin(t*3.+i*2.)
        var q:=Vector3.ZERO
        var dir:=Vector3.UP
        match id:
            "turn":
                # The same inlet really changes course on the return.
                var span:=14.4 if yard.trial else 8.2
                var d:=fposmod(t*1.84+i*span/count,span)
                if d<6.3 or yard.trial:
                    q=Vector3(-10.+d,.31,-2.+.19*side)
                    dir=Vector3.RIGHT
                else:
                    q=Vector3(-3.7+.15*side,.31-(d-6.3)*.087,-2.-(d-6.3))
                    dir=Vector3(0,-.087,-1)
            "rill":
                var top:=Vector3(-5.7,.17,-7.)
                var fan:=Vector3(-1.,.16,1.9)
                q=top.lerp(fan,f)+Vector3(side*(.4+f*f*.31),.04*cos(i*4.),0)
                dir=fan-top
            "gust":
                q=Vector3(-9.6+8.*f,.83+.55*side+wave,-1.93+f*3.62+.41*cos(i*3.))
                dir=Vector3(1.,wave,.45)
            "hoof":
                q=Vector3(7.2+1.05*side,1.38-f*1.22,3.48+.5*cos(i*2.1))
                dir=Vector3.DOWN
            "hunters":
                # A feeding interaction at the tip. No inferred flight
                # between the flower margin and this individual plant.
                var delta:=Vector3(side,.18*sin(t+i),cos(i*2.37))
                q=a+delta*(1.-f)*.81
                dir=-delta
            "return":
                # Follow the export from the bare patch to the bundles.
                var end:=yard.sites[1]
                q=a.lerp(end,f)+Vector3(.19*side,.21+.13*sin(PI*f),wave)
                dir=end-a
            "heap":
                var end:=yard.sites[1]
                q=end+Vector3(.6*side,.71-.32*f,-2.2*f)
                dir=Vector3(0,-.32,-2.2)
            "rest":
                q=a+Vector3(1.28*side,.52*f-.19,.72*cos(i*2.37))
                dir=Vector3.UP
            "layers":
                q=a+Vector3(1.07*side+(1.-f)*.83,(1.-f)*2.4,.59*cos(i*2.37))
                dir=Vector3(-.83,-2.4,0)
            "mulch","salt","nurse":
                q=a+Vector3(side*.88+wave,f*1.17,.55*cos(i*2.37))
                dir=Vector3(wave,1,0)
        mark(i,q,dir,.42+.74*sin(PI*f))
