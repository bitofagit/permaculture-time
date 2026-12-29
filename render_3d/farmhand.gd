extends "res://render_3d/walker.gd"
## Draw the extra pair of hands at the current work site. The rota is the
## authority. No path or character state in this visual can change a job.
const W:=preload("res://sim/walk.gd")
const Dress:=preload("res://render_3d/tailor.gd")
const F:=preload("res://sim/farmers.gd")
var shift:=0
var offset:=Vector2.LEFT
var last_board:W.Common
var paired:=false

func uniform(role:int)->void:
    if not rig:setup(false)
    var paid:=role==2
    var outfit:=PackedInt32Array(F.START)
    outfit[F.BUILD]=3 if paid else 1
    outfit[F.HAT]=1 if paid else 2
    outfit[F.HAT_DYE]=8 if paid else 3
    outfit[F.HAIR]=5 if paid else 3
    outfit[F.BEARD]=3 if paid else 0
    outfit[F.CUT]=F.Garment.BIB if paid else F.Garment.ARAN
    outfit[F.COAT]=4 if paid else 2
    outfit[F.CUFF]=outfit[F.COAT]
    outfit[F.PACK]=2
    outfit[F.SKIN]=2 if paid else 4
    var parts:=Dress.sew(outfit)
    parts.erase("FieldGoggles")
    Dress.wear(rig,parts)
    shift=role

func sync(w:W,dt:float,cut:bool)->void:
    var h:=w.holding
    visible=h.worker!=0 and not cut
    if not visible:return
    if shift!=h.worker:uniform(h.worker)
    var busy:=not w.orders.is_empty()
    var leader:=w.player if w.live_actor==1 else w.helper
    # Rest beside Nell on the most recent clear side. Never occupy a
    # wall, stand in the player, or carry interpolation through a rewind.
    var target:=Vector2.INF
    for delta:Vector2 in [offset,Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
        var q:=leader+delta*1.16
        if not w.net.region.has_point(Vector2i(q.round())) or not w.practicable(V.cell(q)) or q.distance_to(w.player)<.79:continue
        if q.distance_to(w.helper)<.79 or w.net.is_point_solid(Vector2i(q.round())):continue
        offset=delta
        target=q
        break
    if not target.is_finite():
        hide()
        return
    var here:=Vector2(position.x,position.z)
    if last_board!=w.common or here.distance_to(target)>2.85 or paired!=(w.live_actor==1):
        here=target
        gait=0.
    last_board=w.common
    paired=w.live_actor==1
    var to:=here.move_toward(target,dt*2.85)
    var velocity:=(to-here)/maxf(.001,dt)
    move_to(to,velocity,dt)
    if velocity.length_squared()<.03:
        rotation.y=lerp_angle(rotation.y,atan2(offset.x,offset.y)+(0. if busy else .62),minf(dt*6.,1.))
    var digging:=busy and w.duty>0 and gait<.18 and w.common.alongside(h)
    condition(w.common.build(W.Common.HAND),mini(h.spirit,w.common.breath),not digging)
    arms[1].rotation.z=0.
    if digging:
        var beat:=.5+.5*sin(phase*1.42)
        rig.rotation.x=-.5*beat
        rig.position.y-=.095*beat
        arms[0].rotation.x=.6+.53*beat
        arms[1].rotation.x=.73+.39*beat
    elif not busy and gait<.1 and h.spirit>48 and w.common.breath>48:
        # A little wave now and then when someone comes past.
        var hello:=smoothstep(.87,.99,sin(breath*.23)) if w.player.distance_to(to)<4. else 0.
        arms[1].rotation.z=hello*(2.37+.19*sin(breath*4.))
        if hello>.03:rotation.y=atan2(to.x-w.player.x,to.y-w.player.y)

