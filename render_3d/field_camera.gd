class_name FieldCamera
extends Camera3D
const Form:=preload("res://render_3d/plant_form.gd")
const V:=preload("res://sim/valley.gd")
const Walk:=preload("res://sim/walk.gd")
const Grove:=preload("res://render_3d/orchard.gd")
enum Kind { WALK, LENS, PLAN, BIRD }
var kind:=Kind.WALK
var yaw:=0.
var pitch:=-.33
var first:=false
var follow_distance:=4.8
var distance:=4.8
var movement:=Vector2.ZERO
var stride:=0.
var aim:=Vector2()
var focus:=Vector2()
var lens:=0.
var mag:=1.
enum Optic { DISTANCE, CLOSE, WATER, SOIL, CONTOURS, NITROGEN, GUILD, LIGHT, LIFE }
# Preserve saved optic IDs, restoring the four original P4S number keys.
const DIAL:Array[int]=[0,2,5,6,3,4,7,8,1]
const OPTICS:Array[String]=["Standard","Close","Hydration","Root zone","Contours","Nutrients","Guild","Sun & shade","Wildlife"]
var optic:=Optic.DISTANCE
var macro:bool:
    get:return optic==Optic.CLOSE
var pad_sprint:=false
var keyboard_sprint:=false
var free_pointer:=false # Latched by Tab or the tool list.
var hud_hold:=false # Momentary Control, independent of the latched pointer.
var glancing:=false
var look_offset:=0.
var look_gain:=1.
var view:=0.
var altitude:=35.
# Orbit down to the last safe elevation, then pivot in place to see the sky.
const LOW_ORBIT:=.38
const LOOK_UP:=1.55
var angle:=1.21
var lift:=0.
var thought:=0.
var pose:=0
const Travel:=preload("res://sim/traversal.gd")
var feet:=Travel.new()
var up:float:
    get:return feet.up
var climb_axis:=Vector2.UP
var climb_start:=0.
var climb_height:=0.
var climb_angle:=0.
var climbing:=false
var clamber:=0.
var tree:=Vector2()
var ground:=Vector2()
var hidden:=false
var indoors:=false
var doorway:=-1.
var scan_delay:=0.
var specimen:=""
var angle_home:=0.
var facing:=0.
var sample_hit:=false
var stock_ray:Callable
var animal_kind:=-1
var animal_id:=0
var animal_point:=Vector3.ZERO
var sampled_at:=Vector2(99,99)
var shown_high:=false

func _ready() -> void:
    far=620
    near=.038
    fov=61.

func overhead() -> bool:return kind>=Kind.PLAN
## The compass uses the same north as sim/valley.gd. In Ponder also recenter the map
## so a player who got lost can recognise home.
func face_north() -> void:
    end_glance()
    yaw=V.NORTH
    if overhead():
        # Frame the valley from its low end, even if the last view was at the gate.
        focus=Vector2.ZERO
        altitude=56.
        angle=.93

func forward() -> Vector2:return Vector2(-sin(yaw),-cos(yaw))
func right() -> Vector2:return -forward().orthogonal()

func end_glance() -> void:
    glancing=false
    look_offset=0.

func reach(w:Walk) -> float:
    if w.held==4:return 1.38
    return 2.15 if w.held else 3.5

func target(w:Walk) -> Vector2:
    var point:=w.player+forward()*reach(w)
    if w.held==4 and not V.Reach.plot(w.player):return point
    return point.clamp(Vector2(-37,-37),Vector2(37,37))

func change(next:int,w:Walk) -> void:
    end_glance()
    free_pointer=false
    if next>=Kind.PLAN and not V.Reach.Vale.owns(w.player):return
    if next>=Kind.PLAN and not overhead():
        focus=(w.player+forward()*6.).clamp(V.Reach.MIN,V.Reach.MAX)
        pose=(pose+1)%3
    if next==Kind.LENS:
        mag=1.
        optic=Optic.DISTANCE
        sample_hit=false
    if kind==Kind.LENS and next==Kind.WALK:pitch=clampf(pitch,-.75,.16)
    kind=next as Kind

func choose_optic(index:int) -> void:
    if index==optic:return
    if index==Optic.CLOSE:
        pitch=-.99
        mag=2.
    elif macro:
        pitch=-.32
        mag=1.
    optic=index as Optic

func overlay() -> int:
    if kind==Kind.LENS:
        match optic:
            Optic.WATER:return 1
            Optic.SOIL:return 2
            Optic.CONTOURS:return 0
    return -1

func zoom(by:float) -> void:
    if overhead():altitude=clampf(altitude*pow(1.13,by),5.5,222.)
    elif kind==Kind.LENS:mag=clampf(mag*pow(1.32,-by),1.,12.)
    else:follow_distance=clampf(follow_distance+by*.46,3.,7.)

func drag(delta:Vector2,rotate:bool,tilting:bool) -> void:
    if overhead():
        if tilting:
            angle=clampf(angle+delta.y*.005,-LOOK_UP,1.557)
            yaw=wrapf(yaw-delta.x*.005,-PI,PI)
        elif rotate:yaw=wrapf(yaw-delta.x*.005,-PI,PI)
        else:
            var units:=altitude/get_viewport().get_visible_rect().size.y
            focus+=(forward()*delta.y/sin(maxf(angle,LOW_ORBIT))-right()*delta.x)*units
            focus=focus.clamp(V.Reach.MIN,V.Reach.MAX)
        return
    if not rotate:delta*=look_gain
    var damping:=maxf(1.,mag*.71) if kind==Kind.LENS else 1.
    if glancing:look_offset=wrapf(look_offset-delta.x*.0038,-PI,PI)
    else:yaw=wrapf(yaw-delta.x*.0038/damping,-PI,PI)
    pitch=clampf(pitch-delta.y*.0031/damping,-1.51 if kind==Kind.LENS or first or indoors else -1.,LOOK_UP)

func on_field() -> bool:
    return feet.on_field() and clamber==0. and not climbing

func near_tree(w:Walk,g:Grove) -> Vector2:
    if not on_field():return Vector2.INF
    var best:=Vector2.INF
    var reach:=2.12
    for t:Vector3 in g.solids:
        var q:=Vector2(t.x,t.y)
        var d:=w.player.distance_to(q)
        if d<reach and not g.cleared_by.removed(q):
            var stand:=q+q.direction_to(w.player)*.57
            if V.blocked(stand) or Grove.Steps.at(stand)!=Grove.Steps.NONE:continue
            if d>1.3 and not g.clear_position(w.player.lerp(stand,.44)):continue
            best=q
            reach=d
    return best

func heading() -> Vector2:
    return forward() if movement.is_zero_approx() else movement.normalized().rotated(-yaw)

func jump(w:Walk,g:Grove) -> void:
    if overhead() or V.river_depth(w.player)>.78:return
    if climbing:
        # Lower the lenses when we leave the perch, even from macro.
        # Keep the player's original first/third-person preference.
        if kind==Kind.LENS:change(Kind.WALK,w)
        climbing=false
        pitch=-.35
        return
    if clamber>0.:return
    var q:=near_tree(w,g)
    if q.is_finite():
        climbing=true
        tree=q
        ground=w.player
        climb_axis=ground.direction_to(tree)
        climb_angle=atan2(-climb_axis.x,-climb_axis.y)
        climb_start=feet.floor_y(w,ground)
        climb_height=V.height(tree.x,tree.y)+g.grip_height(tree)-climb_start
        pitch=-.46
        w.pace=Vector2.ZERO
    else:feet.jump()

func align_cart(w:Walk)->void:
    var c:=w.holding.barrow
    c.yaw=wrapf(yaw,-PI,PI)
    c.location=(w.player+forward()*c.REACH).clamp(V.Reach.MIN,V.Reach.MAX)

func cart_clear(w:Walk,g:Grove,at:Vector2)->bool:
    # Probe the wheel and both edges of the tray. Backing away and
    # turning the camera remain possible even against a wall.
    for local:Vector2 in [Vector2(0,-1.74),Vector2(.34,-1.25),Vector2(-.34,-1.25)]:
        var p:=at+local.rotated(-yaw)
        if w.holding.in_bin(p) or not (g.clear_position(p) if V.Reach.plot(p) else g.can_walk(p)) or w.holding.fields.solid(p):return false
    return true

func step(w:Walk,g:Grove,dt:float) -> void:
    var sprint:=pad_sprint or keyboard_sprint
    var d:=movement.rotated(-yaw)
    if overhead():
        w.pace=Vector2.ZERO
        focus=(focus+d*clampf(altitude*.39,4.,32.)*dt).clamp(V.Reach.MIN,V.Reach.MAX)
        return
    if climbing or clamber>0.:
        pad_sprint=false
        clamber=move_toward(clamber,1. if climbing else 0.,dt/3.95)
        w.pace=Vector2.ZERO
        # Approach the near side. Do not translate through the leader at
        # the end of the climb. The final .48 m offset fixes the hand reach.
        var gap:=lerpf(.57,.48,smoothstep(.78,.98,clamber))
        w.player=ground.lerp(tree-climb_axis*gap,smoothstep(0.,.12,clamber))
        follow_fork(w,g)
        if clamber==0.:feet.up=0.
        if clamber>=1. and not shown_high:
            shown_high=true
            w.observer=2
        return
    var start:=w.player
    var slow:=1.-clampf(w.volume_at(start)*1.5,0.,.56)
    var pace:=6.2 if sprint else 3.42
    if kind==Kind.LENS:pace=3.42 if sprint else 1.45
    var cart:=w.holding.barrow
    if cart.pushing:pace=minf(2.65 if not (cart.raw or cart.ripe or cart.heads) else 2.14,pace)
    var depth:=V.river_depth(start)
    if depth>.08 and not feet.airborne:
        pace=lerpf(pace,2.22 if sprint else 1.64,smoothstep(.05,1.1,depth))
    var vel:=d*pace*slow
    w.pace=w.pace.move_toward(vel,dt*18.)
    # Traversal cancels the blocked component on contact. Check before
    # the next acceleration step so a glancing collision also ends a run.
    if cart.pushing and w.pace.dot(forward())>0. and not cart_clear(w,g,w.player+w.pace*dt):
        w.pace=w.pace.slide(forward())
    var requested:=w.pace
    feet.advance(w,g,heading(),dt)
    if cart.pushing:
        var bend:=angle_difference(cart.yaw,yaw)
        align_cart(w)
        var travel:=w.player.distance_to(start)
        var rough:=.1 if V.paved(start) else 1.+minf(1.,absf(w.water.offset(start))*6.)
        if cart.jostle(travel,bend,w.pace.length(),rough,dt):
            # The fallback is a spot the player has just walked through.
            var pad:=start
            for lateral:float in [cart.last_side,-cart.last_side,.0]:
                var place:=start+forward()*1.24+right()*lateral*.91
                if not w.holding.in_bin(place) and g.clear_position(place) and not w.holding.fields.solid(place) and g.tool_clear(start,place,false):
                    pad=place
                    break
            cart.spill(pad)
    if w.pace!=requested or feet.pull>0.:pad_sprint=false
    stride+=w.player.distance_to(start)*3.5

func follow_fork(w:Walk,g:Grove) -> void:
    # Evaluate from the current crown, including a seek or an adopted future.
    # Never integrate last frame's displacement into the next one.
    climb_height=V.height(tree.x,tree.y)+g.grip_height(tree)-climb_start
    var height:=climb_height*smoothstep(.06,.97,clamber)
    feet.up=climb_start+height-feet.floor_y(w,w.player)

func climb_shot() -> float:
    var eyes:=smoothstep(.875,1.,clamber) if first else 0.
    return smoothstep(0.,.125,clamber)*(1.-eyes)*(1.-lens)*(1.-lift)

func eye_height() -> float:
    return up

func refresh(w:Walk,g:Grove,dt:float) -> void:
    var p:=w.player
    if clamber>0.:follow_fork(w,g)
    if not glancing and not hud_hold:look_offset=move_toward(look_offset,0.,dt*8.)
    var view_yaw:=yaw+look_offset
    var front:=Vector2(-sin(view_yaw),-cos(view_yaw))
    var watch:=overhead()
    lens=move_toward(lens,1. if kind==Kind.LENS else 0.,dt*1.92)
    lift=move_toward(lift,1. if watch else 0.,dt*.72)
    view=smoothstep(.35,1.,lift)
    thought=smoothstep(.0,.21,lift)*(1.-smoothstep(.33,.61,lift))
    var house:=V.inside(p) and up<2.65
    var in_shed:=(V.shed(p) or V.at_rack(p)) and not V.blocked(p) and up<1.45
    # A jump that grazes the footprint of a building is still outdoors.
    if not feet.airborne or house:indoors=house or in_shed
    if feet.pull>0. and feet.ledge in [Grove.Steps.BUTT,Grove.Steps.SHED]:indoors=false
    var interior:=1. if indoors else 0.
    doorway=interior if doorway<0. else move_toward(doorway,interior,dt*4.2)
    var close:=1. if first else maxf(smoothstep(.0,1.,doorway),maxf(smoothstep(.0,1.,lens),smoothstep(.875,1.,clamber)))
    # Ease into eye level as the player looks up. Extending the chase
    # camera below the feet would put the boom through the hillside.
    close=maxf(close,smoothstep(.16,.69,pitch))
    close*=1.-smoothstep(0.,.19,lift)
    var tilt:=lerpf(pitch,-.28,smoothstep(0.,.31,lift))
    if macro and kind==Kind.LENS:tilt=pitch
    var base:=V.point(p,eye_height()+w.water.offset(p)+V.Banks.rise(p)+w.garden.flora.lift(p,w.minute))
    var line:=V.Reach.waterline(p)
    base.y=maxf(base.y,line-1.02)
    var eye:=base+Vector3.UP*(1.66+sin(stride)*.017)
    if is_finite(line):eye.y=maxf(line+.32,eye.y-.29*smoothstep(.85,1.29,V.river_depth(p)))
    var boom:=minf(pitch,.22)
    var behind:=Vector3(front.x*cos(boom),sin(boom),front.y*cos(boom))
    var side:=Vector3(cos(view_yaw),0,-sin(view_yaw))
    var yard:=p.distance_squared_to(V.BUTT)<121.
    var rise:=.32*(1.-smoothstep(1.,3.,p.distance_to(V.BUTT))) if yard else 0.
    var third:=base+Vector3.UP*(1.26+rise)
    third.y=maxf(third.y,line+.4)
    var lateral:=1.65
    if yard:
        # The open gate runs beside the well. Pass on its clear side.
        var well_side:=(1.-smoothstep(1.44,3.25,p.distance_to(V.WELL)))*smoothstep(-1.10,-.26,p.x-V.WELL.x)
        lateral-=2.74*well_side*smoothstep(.19,.92,-front.y)
    var hall:=(p-V.Reach.Vale.CHAPEL).abs()
    var kitchen:=(p-Walk.Parish.AT[Walk.Parish.GRAN]).abs()
    var in_hall:=(hall.x<7.68 and hall.y<6.53) or (kitchen.x<4.25 and kitchen.y<3.8)
    if V.Reach.indoors(p,1.) or in_hall:lateral=.55
    # The height map underneath a pool is its bed. Look over the near
    # bank from above the foam when following a swimmer in third person.
    var afloat:=smoothstep(.70,1.14,V.river_depth(p)) if is_finite(line) else 0.
    lateral=lerpf(lateral,.6,afloat)
    var desired:=third-behind*follow_distance+side*lateral
    desired.y+=afloat*1.15
    tilt-=afloat*.21*(1.-close)
    var ratio:=.59 if in_hall else 1.
    var stop:=ratio
    if close<.99 and view<.99:
        # Reduce the margin when the boom points away from the eaves.
        # The hard contact limit still applies at every angle.
        var outward:=smoothstep(.55,.93,-front.y)*smoothstep(.6,1.5,p.y-V.SHED.y)
        var count:=44 if yard or V.Reach.indoors(p,7.) else 16
        for i:int in range(1,count+1):
            var along:=float(i)/count
            if along>maxf(ratio,distance/follow_distance)+.08:break
            var sample:=third.lerp(desired,along)
            if yard:
                var gap:=g.yard_clearance(sample)
                if gap<.04:
                    stop=maxf(0.,along-1./count)
                    ratio=minf(ratio,stop)
                    break
                var width:=clampf((along*follow_distance-.41*outward)*.65,.055,1.15)
                var ease:=smoothstep(.05,.05+width,gap)
                ratio=minf(ratio,lerpf(maxf(0.,along-1./count),1.,ease))
            if (not yard or i%3==0) and g.obstructed(sample,yard):
                stop=maxf(.05,along-.08)
                ratio=minf(ratio,stop)
                break
    if afloat>.0:
        ratio=lerpf(ratio,.91,afloat)
        stop=maxf(stop,ratio)
    var ideal:=ratio*follow_distance
    var speed:=12. if ideal<distance else 7.
    distance=minf(stop*follow_distance,move_toward(distance,ideal,dt*speed))
    if (in_hall or yard or V.Reach.indoors(p,7.)) and not first:close=maxf(close,1.-smoothstep(.18,.93,distance))
    var extra:=atan2(lateral*distance/follow_distance,reach(w)+cos(boom)*distance)
    var near_pos:=third.lerp(desired,distance/follow_distance).lerp(eye,close)
    near_pos.y=maxf(near_pos.y,V.height(near_pos.x,near_pos.z)+.39)
    near_pos.y=maxf(near_pos.y,V.Reach.waterline(Vector2(near_pos.x,near_pos.z))+.27)
    hidden=(close>.82 or distance<1.1) and view<.12
    var orbit:=maxf(angle,LOW_ORBIT)
    var high:=V.point(focus)+Vector3(-front.x*cos(orbit),sin(orbit),-front.y*cos(orbit))*altitude
    var below:=Vector2(high.x,high.z)
    high.y=maxf(high.y,V.height(high.x,high.z)+w.water.offset(below)+w.volume_at(below)+1.9)
    position=near_pos.lerp(high,view)
    rotation=Vector3(lerpf(tilt,-angle,view),view_yaw+extra*(1.-close)*(1.-view),0.)
    fov=lerpf(lerpf(61.,70.,close),rad_to_deg(2.*atan(.63/mag)),smoothstep(.15,1.,lens))
    fov=lerpf(fov,54.,view)
    var framing:=climb_shot()
    if framing>0.:
        var radial:=Vector3(-climb_axis.x,0.,-climb_axis.y)
        var centre:=base+Vector3.UP*.97-radial*.16
        var offset:=radial*1.42+Vector3.UP.cross(radial)*2.24+Vector3.UP*.27
        # Keep the side view on arrival, then let mouse look orbit the
        # fixed grip. Goggles and first person still move to eye level.
        var settled:=smoothstep(.85,1.,clamber)
        offset=offset.rotated(Vector3.UP,wrapf(view_yaw-climb_angle,-PI,PI)*settled)
        offset.y+=settled*(sin(-pitch)*2.12-.47)
        var shot:=centre+offset
        position=position.lerp(shot,framing)
        rotation.y=lerp_angle(rotation.y,atan2(offset.x,offset.z),framing)
        rotation.x=lerpf(rotation.x,-atan2(offset.y,Vector2(offset.x,offset.z).length()),framing)
        fov=lerpf(fov,59.,framing)
        if framing>.36:hidden=false
    aim=focus if watch else target(w)
    if kind==Kind.LENS:
        var hit:=pick(get_viewport().get_visible_rect().size*.5,w)
        sample_hit=hit.is_finite()
        if sample_hit:
            aim=hit
            if macro:
                var row:=w.water.life.recent(hit,w.minute,.34)
                if not row.is_empty():aim=row[Walk.Field.Life.POINT]
        specimen=""
        if sample_hit:
            if aim.distance_to(V.MINT)<.61:specimen="Mint"
            if aim.distance_to(V.NETTLE)<.57:specimen="Nettle"

## Find the spot under a screen pixel. Picture a ray from the eye through the pointer.
## Step along it until it reaches the ground or a close specimen. Vector2.INF is a
## miss. Check is_finite() before turning it into a garden cell.
func pick(pixel:Vector2,w:Walk,wheat:bool=false) -> Vector2:
    var eye:=project_ray_origin(pixel)
    var ray:=project_ray_normal(pixel)
    if kind==Kind.LENS and stock_ray.is_valid() and eye.z< -390. and eye.x>8.:
        var animal:Vector2=stock_ray.call(eye,ray)
        if animal.is_finite():return animal
    var t:=.04
    for k:int in 230:
        var v:=eye+ray*t
        var p:=Vector2(v.x,v.z)
        var diff:=v.y-V.height(v.x,v.z)-w.water.offset(p)-w.volume_at(p)
        if kind==Kind.LENS:
            if diff>0. and diff<5.5:
                var i:=w.garden.nearest(p,.32)
                if i>=0:
                    var card:=w.garden.card(i)
                    var height:=card.height*w.garden.vigour[i]*Form.scale_at(card,card.phase(w.garden.ages[i]))
                    if diff<=maxf(.12,card.height if i==0 else height):return w.garden.sites[i]
            for plant:Vector2 in [V.MINT,V.NETTLE]:
                var h:=.51 if plant==V.MINT else .82
                if p.distance_to(plant)<.31 and diff<h and diff>=0.:return plant
        if diff<=.016:
            # Only the rotavator can plan jobs in the distant wheat.
            # Keep seeds, foundations and ordinary tools in the garden.
            if wheat and kind==Kind.PLAN and Walk.Ings.cell(p)>=0:return p
            if kind==Kind.LENS and not V.Reach.plot(p):
                return p if w.outer.at(p)>=0 or Walk.Turf.zone(p)>=0 or Walk.Parish.patch(p)>=0 else Vector2.INF
            if absf(p.x)>38. or absf(p.y)>38.:return Vector2.INF
            return p
        t+=clampf(diff*.65,.04,.12 if kind==Kind.LENS and t<3.6 else 2.4)
        if t>340.:break
    return Vector2.INF
