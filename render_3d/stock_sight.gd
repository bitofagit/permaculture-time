extends RefCounted
## Test the actual rendered bodies, independent of the patch behind them.
## Move the target with the flock, but keep a stable notebook ID per species.
const P:=preload("res://sim/pasture.gd")
const Animal:=preload("res://render_3d/stock_animal.gd")
const Camera:=preload("res://render_3d/field_camera.gd")
const Neighbours:=preload("res://sim/neighbours.gd")
var eye:=Vector3.ZERO
var axis:=Vector3.FORWARD
var nearest:=INF
var point:=Vector3.ZERO
var kind:=-1
var target_id:=0

func body(node:Node3D,species:int,old_flock:bool=false)->void:
    if not node.is_visible_in_tree():return
    var base:=node.global_position
    if base.distance_squared_to(eye)>58.*58.:return
    var bird:=P.bird(species)
    var height:=.68 if old_flock else (.31 if bird else (.523 if species==P.PIG else .714))
    var reach:=.16 if bird else .39
    var radius:=.40 if old_flock else (.20 if bird else .33)
    if species==P.BEE:
        height=0.
        radius=.10
        reach=.08
    var pose:=node.global_transform
    var size:=pose.basis.x.length()*radius
    var centre:=pose.origin+pose.basis.y*height
    for part:int in range(-1,2):
        var offset:=centre+pose.basis.z*(part*reach)-eye
        var along:=axis.dot(offset)
        if along<.05 or along>=nearest:continue
        if (axis*along-offset).length_squared()>size*size:continue
        nearest=along
        kind=species
        point=centre
        target_id=node.get_instance_id()

func herd(group:Array)->void:
    for a:Animal in group:body(a,a.k)

func aim(cam:Camera,flock:Array,byres:Array,nursery:Array,neighbours:Array,outer:Array)->void:
    cam.animal_kind=-1
    cam.animal_id=0
    if cam.kind!=Camera.Kind.LENS or cam.optic not in [Camera.Optic.DISTANCE,Camera.Optic.CLOSE,Camera.Optic.LIFE]:return
    eye=cam.global_position
    axis=-cam.global_basis.z
    kind=-1
    nearest=3.7 if cam.macro else minf(56.,15.+cam.clamber*21.+(cam.mag-1.)*3.9)
    for sheep:Node3D in flock:body(sheep,P.SHEEP,true)
    for group:Array in byres:herd(group)
    herd(nursery)
    herd(neighbours)
    herd(outer)
    if kind<0:return
    var feet:=Vector2(point.x,point.z)
    # Keep the Spindle Dairy feed-rail comparison and its two existing notes.
    if kind==P.CATTLE and Neighbours.patch(feet)==Neighbours.DAIRY:return
    cam.animal_kind=kind
    cam.animal_id=target_id
    cam.animal_point=point
    cam.aim=feet
    cam.sample_hit=true
    cam.specimen=""
