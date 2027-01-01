class_name FieldSurvey
extends RefCounted
const V:=preload("res://sim/valley.gd")
const Cam:=preload("res://render_3d/field_camera.gd")
const Walk:=preload("res://sim/walk.gd")
const Grove:=preload("res://render_3d/orchard.gd")
var last:=-1.
var fresh:=false
var covered:=false
var generation:=0
var discoveries:=PackedInt32Array()
var last_zoom:=0.
var last_animal:=0
var direction:=Vector3.INF
var origin:=Vector3.INF

## Check what the goggles can see from this eye position. Skip repeated checks while
## the view is still. Holding the scan control for a journal entry is handled
## separately by ui/almanac.gd.
func scan(cam:Cam,w:Walk,grove:Grove,dt:float) -> void:
    last-=dt
    if cam.kind!=Cam.Kind.LENS:direction=Vector3.INF
    fresh=false
    discoveries.clear()
    if cam.kind!=Cam.Kind.LENS or cam.lens<.94 or last>0.:return
    last=.13
    var eye:=cam.position
    var centre:=-cam.global_basis.z
    # A cow can walk in front of a stationary player. Recheck at the
    # ordinary survey cadence even if the player hasn't turned their head.
    var dairy:=cam.sample_hit and Walk.Parish.patch(cam.aim)==Walk.Parish.DAIRY
    var changed_animal:=last_animal!=cam.animal_id
    last_animal=cam.animal_id
    if not dairy and not changed_animal and cam.animal_kind<0 and eye.distance_squared_to(origin)<.005 and direction.distance_to(centre)<.002 and cam.mag==last_zoom:return
    last_zoom=cam.mag
    direction=centre
    origin=eye
    covered=false
    var radius:=minf(56.,15.+cam.clamber*21.+(cam.mag-1.)*3.9)
    if cam.macro:radius=3.7
    var p:=w.player
    var step:=clampi(ceili(radius),4,56)
    var cosine:=cos(deg_to_rad(cam.fov*.52))
    for j:int in range(-step,step+1):
        for i:int in range(-step,step+1):
            var q:=p.round()+Vector2(i,j)
            if absf(q.x)>39 or absf(q.y)>39:continue
            var delta:=V.point(q,.27)-eye
            var d:=delta.length()
            if d>radius or delta.normalized().dot(centre)<cosine:continue
            var level:=1 if d>10. else 2
            if d<3.6 or (d<10. and cam.mag>=3.):level=3
            var id:=V.cell(q)
            if w.survey[id]>=level or not clear(eye,delta,grove,cam.tree,cam.clamber):continue
            if w.note(id,level):
                fresh=true
                discoveries.append((id<<2)|level)
    if cam.sample_hit and p.distance_to(cam.aim)<=radius:
        # A feed-rail count looks across the cattle at shoulder height.
        # Using the soil as a target incorrectly hid the whole yard behind
        # the bottom rail. The same sight line still stops at a barn wall.
        var level:=1.24 if dairy else .3
        var v:=(cam.animal_point if cam.animal_kind>=0 else V.point(cam.aim,level))-eye
        if clear(eye,v,grove,cam.tree,cam.clamber):
            if not V.Reach.plot(cam.aim):return
            var id:=V.cell(cam.aim)
            var detail:=3 if v.length()<4. or cam.mag>=4. else 2
            if w.note(id,detail):
                fresh=true
                discoveries.append((id<<2)|detail)
        else:covered=true
    elif cam.sample_hit:covered=true
    if fresh:generation+=1

func clear(eye:Vector3,delta:Vector3,g:Grove,tree:Vector2,climb:float) -> bool:
    var hops:=ceili(delta.length()/1.08)
    for k:int in range(1,hops):
        var pos:=eye+delta*(float(k)/hops)
        var p:=Vector2(pos.x,pos.z)
        var h:=pos.y-V.height(pos.x,pos.z)
        if h<.02 or (h<6.3 and V.inside(p)) or (h<3.08 and V.shed(p)):return false
        if climb>.1 and tree.distance_to(p)<2.4:continue
        if k>1 and h>.42 and g.obstructed(pos):return false
    return true
