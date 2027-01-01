extends Node3D
## A ride stays in the active parish. Only the camera changes. Speeds use
## metres per real second, independent of the farm's time multiplier.
const Walker:=preload("res://render_3d/walker.gd")
const V:=preload("res://sim/valley.gd")
const R:=V.Reach
const I:=R.Vale
const W:=preload("res://sim/walk.gd")
const E:=preload("res://render_3d/estate_walk.gd")
const G:=preload("res://render_3d/orchard.gd")
const MAXIMUM:Array[float]=[11.6,21.,7.5,11.]
const TURN:Array[float]=[2.48,2.32,.97,1.47]
const MASS:Array[float]=[.41,.75,1.56,1.04]
const BOOM:Array[float]=[6.6,6.1,10.5,7.9]
var fleet:=preload("res://render_3d/fleet.gd").new()
var eye:=Camera3D.new()
var id:=-1
var yaw:=0.
var look:=0.
var pitch:=-.25
var idle:=0.
var wide:=false
var speed:=0.
var height:=0.
var suspension:=0.
var vertical:=0.
var flying:=false
var lean:=0.
var incline:=0.
var working:=false
var flight_origin:=Vector2.ZERO
var off:= -1
var flash:=""
var delay:=0.
var step:= -1
var elapsed:=0.
var ride_out:=false
var last_safe:=Vector2.ZERO
var landed:=0
var warning:=""
var booked:=0
const Race:=preload("res://sim/links_race.gd")
const Course:=Race.Course
var bus:=preload("res://render_3d/moor_bus.gd").new()
var traffic:=preload("res://render_3d/traffic.gd").new()
var golf:=preload("res://render_3d/pitch_putt.gd").new()
var cup:=Race.new()
var club:=preload("res://render_3d/links.gd").new()
const Surface:=preload("res://sim/ride_surface.gd")
var ground:=Surface.GRASS
var pivot:=0.
var wet:=0.
var float_depth:=0.
var contact_delay:=0.
var trailer:=preload("res://render_3d/trailer.gd").new()
var world:E
var orchard:G
var cargo:=false
var chosen:=0
var message:=""
var camber:=0.
var rebound:=0.
var pay_signal:=false
# Signed angle between the quad's chassis and its velocity. A locked
# rear axle will slide wide. Grip pulls the two directions together again.
var handbrake:=false
var pad_brake:=false
var slip_angle:=0.
var kick:=Vector2.ZERO
var impact:=0.

var spray:=preload("res://render_3d/ford_wake.gd").new()

func build()->void:
    add_child(spray)
    spray.build()
    name="Mossbeck rides"
    add_child(fleet)
    fleet.build()
    add_child(trailer)
    trailer.build()
    add_child(bus)
    bus.build()
    add_child(traffic)
    traffic.build(bus)
    add_child(club)
    club.build(cup)
    add_child(golf)
    golf.build()
    add_child(eye)
    eye.near=.075
    eye.far=680.
    eye.fov=66.

func tell(msg:String)->void:
    flash=msg
    delay=3.1

func nearest(w:W)->int:
    for i:int in 4:
        if i==I.QUAD and w.trailer.lost:continue
        var limit:=3.8 if i==I.COMBINE else 2.86
        if w.ings.parks[i].distance_to(w.player)<limit:return i
    return -1

func start(w:W,which:int)->void:
    cup.cancel()
    id=which
    working=false
    wide=false
    step=-1
    booked=0
    ride_out=false
    seat(w,w.ings.parks[id],w.ings.headings[id])
    eye.make_current()
    if id==I.QUAD and R.plot(w.player):
        # From the orchard the chase camera looks over the uphill wall.
        if w.player.x>6.85 and w.player.y<V.GATE:pitch=-.48
        tell("Ride out across the farm   ·   Recover takes you to the hay jump")
        return
    tell(str(["Space to jump a wall   ·   Take a short run-up","Follow the orange flags   ·   Take the boards at speed","Lower the header to cut   ·   One penny per 20 patches","Lower the drill on stubble to sow a living cover"][id]))

func seat(w:W,p:Vector2,heading:float)->void:
    w.player=p
    w.pace=Vector2.ZERO
    yaw=heading
    handbrake=false
    pad_brake=false
    slip_angle=0.
    kick=Vector2.ZERO
    impact=0.
    speed=0.
    flying=false
    height=V.track_height(p)
    suspension=0.
    vertical=0.
    look=0.
    pitch=-.25
    lean=0.
    incline=0.
    erase_tape()
    cargo=false
    sunk=false
    pivot=0.
    contact_delay=0.
    splash_left=0.
    float_depth=V.river_depth(p)
    ground=Surface.ground(p,w.water.damp(p),bus.route)
    if id==I.QUAD and w.trailer.hitched and p.distance_to(w.trailer.axle)>3.2:w.trailer.hitch(p,heading)
    camber=0.
    rebound=0.
    last_safe=p
    off=-1
    w.ings.parks[id]=p
    w.ings.headings[id]=heading

func recovery(w:W)->void:
    if id==I.QUAD and cup.running:
        if cup.ready>0.:return
        var mark:=cup.reset_gate()
        var d:=cup.map.tangent(mark+4.)
        seat(w,cup.map.at(mark),atan2(-d.x,-d.y))
        pitch=-.41
        return
    cup.cancel()
    seat(w,I.START[id],0.)
    step=-1
    ride_out=false
    tell("Back at Lower Ings   ·   Your field work is safe")

func key(w:W,keycode:Key)->void:
    if reversing:return
    if cargo:
        cargo_key(w,keycode)
        return
    if id==I.QUAD and not cup.running:
        if keycode==KEY_Z:
            if not rewind(w):tell("Ride a few metres on dry ground to record a run")
            return
        if keycode==KEY_F:
            hitch_key(w)
            return
        if keycode==KEY_C:
            if not w.trailer.hitched:tell("Hitch the trailer first")
            elif flying or absf(speed)>.45 or water(w.player):tell("Stop on dry ground to open the tailgate")
            else:open_cargo(w)
            return
    if golf.playing:
        if keycode in [KEY_Q,KEY_ESCAPE]:ride_out=true
        elif keycode in [KEY_SPACE,KEY_E,KEY_ENTER]:
            if golf.completed>=Course.ORDER.size():ride_out=true
            else:
                golf.strike()
                w.player=golf.stance()
        return
    if bus.riding:
        if keycode in [KEY_Q,KEY_E,KEY_ENTER,KEY_SPACE,KEY_ESCAPE]:ride_out=true
        return
    if id==I.QUAD and keycode==KEY_G and not cup.running:
        # The first press takes a visitor to free ride. From the links
        # a second press is consent to race. The book can enter directly.
        links(w,Course.on_grass(w.player) or (cup.done and cup.results>0.))
        return
    if cup.running and keycode in [KEY_Q,KEY_ESCAPE,KEY_E,KEY_ENTER]:
        cup.cancel()
        tell("Retired   ·   Stay for a ride or get off")
        return
    match keycode:
        KEY_Q,KEY_ESCAPE,KEY_E,KEY_ENTER:ride_out=true
        KEY_SPACE:
            if flying:return
            if id==I.HORSE:
                if V.river_depth(w.player)>.62:return
                flying=true
                vertical=7.28
                flight_origin=w.player
                if speed>=0.:speed=maxf(5.9,speed)
            elif id in [I.COMBINE,I.TRACTOR]:
                working=not working
                tell(("Header cutting" if id==I.COMBINE else "Sowing cover on stubble") if working else "Implement raised")
            else:
                speed=0.
                slip_angle=0.
                tell("Stopped")
        KEY_R:recovery(w)
        KEY_V:wide=not wide

func links(w:W,racing:bool)->void:
    if id!=I.QUAD:return
    cup.cancel()
    step=-1
    delay=0.
    ride_out=false
    seat(w,Course.TEE,-PI*.5)
    pitch=-.41
    if racing:
        if w.trailer.hitched:
            w.trailer.hitched=false
            w.trailer.axle=I.Road.MEET+Vector2(-5.9,1.2)
            w.trailer.yaw=.19
        cup.start()
    else:
        # Look towards the other riders until the player accelerates.
        look=-.64
        pitch=-.19
        tell("Bea calls from the rough.  “Two laps before the keeper gets back?”")

## One award per finish. Use the existing barn and field-restoration
## stocks so the prize can be eaten, shared, sold or put back into soil.
func award(w:W)->void:
    var time:=maxi(1,roundi(cup.elapsed*100.))
    cup.record=w.ings.cup_best==0 or time<w.ings.cup_best
    if cup.record:w.ings.cup_best=time
    if cup.place==1:
        w.ings.cup_wins+=1
        w.trade.barn[w.garden.ids["winter_cabbage"]]+=3
        cup.prize="3 winter cabbages in the barn"
        if w.story.active:
            w.story.bundles+=1
            cup.prize+="   +   a seed kit"
    elif cup.place<=3:
        var n:=5 if cup.place==2 else 2
        w.trade.barn[w.garden.ids["carrot"]]+=n
        cup.prize="%d carrots in the barn"%n
    else:cup.prize="Ned tips his cap. Try taking the inside line."
    pay_signal=true

# The trailer has physical stock. Only load at rest, and end the old
# rewind strip on any inventory change so a replay cannot clone a log.
func stores(w:W,k:int)->int:
    if k==0:return w.holding.logs
    if k==1:return w.holding.stones
    return w.garden.basket[k-2]+(w.trade.barn[k-2] if near_barn(w) else 0)

func near_barn(w:W)->bool:return w.trailer.axle.distance_to(V.STORE)<21.

func cargo_choices(w:W)->PackedInt32Array:
    var list:=PackedInt32Array()
    for k:int in w.trailer.items.size():
        if k<2 or w.trailer.items[k] or stores(w,k)>0:list.append(k)
    return list

func transfer(w:W,into:bool)->void:
    var h:=w.trailer
    var k:=chosen
    if into and (h.total()>=h.LIMIT or not stores(w,k)):
        message="Trailer full" if h.total()>=h.LIMIT else "None to hand"
        return
    if not into and not h.items[k]:
        message="None aboard"
        return
    var amount:=1 if into else -1
    if k==0:w.holding.logs-=amount
    elif k==1:w.holding.stones-=amount
    elif into and not w.garden.basket[k-2]:w.trade.barn[k-2]-=1
    else:w.garden.basket[k-2]-=amount
    h.items[k]+=amount
    h.changed=true
    message=("Loaded   ·   " if into else "Unloaded   ·   ")+h.label(k)
    erase_tape()

func open_cargo(w:W)->void:
    cargo=true
    chosen=0
    message=""
    for k:int in cargo_choices(w):
        if w.trailer.items[k] or stores(w,k)>0:
            chosen=k
            break

func cargo_key(w:W,k:Key)->void:
    var list:=cargo_choices(w)
    match k:
        KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT:
            chosen=list[posmod(list.find(chosen)+(1 if k in [KEY_D,KEY_RIGHT] else -1),list.size())]
            message=""
        KEY_W,KEY_UP,KEY_E,KEY_ENTER,KEY_SPACE:transfer(w,true)
        KEY_S,KEY_DOWN:transfer(w,false)
        KEY_ESCAPE,KEY_Q,KEY_C:cargo=false

func hitch_key(w:W)->void:
    var h:=w.trailer
    if flying or absf(speed)>.45 or water(w.player):
        tell("Stop on dry ground first")
        return
    if not h.hitched and h.axle.distance_to(w.player)>18.:
        tell("Trailer   ·   %.0f m away   ·   Look for the brass square"%h.axle.distance_to(w.player))
        return
    if h.hitched:
        if water(h.axle):
            tell("Bring the trailer onto dry ground first")
            return
        h.hitched=false
        tell("Trailer parked   ·   %d aboard"%h.total())
    else:
        var old:=h.pack()
        h.hitch(w.player,yaw)
        if not trailer_clear(h.axle,h.yaw,true):
            h.restore(old)
            tell("Leave a little more room behind the quad")
            return
        trailer.previous=Vector2.INF
        tell("Hitched   ·   Stop to load or unload")
    erase_tape()

func trailer_clear(axle:Vector2,heading:float,dry:bool)->bool:
    if not R.bounded(axle) or (dry and water(axle)):return false
    if not world or not orchard:return true
    var side:=Vector2.RIGHT.rotated(-heading)*.61
    for point:Vector2 in [axle,axle+side,axle-side]:
        if not world.passable(point,.19,V.Banks.rise(point)) or R.indoors(point,.5):return false
        if R.plot(point) and not orchard.open_air(point,false):return false
    return true

# Each row is the pose immediately BEFORE the wheel contacts in its last
# column. Popping the row therefore also restores the previous tyre marks.
# This short buffer is local to a free ride, independent of the farm clock.
const STRIP:=8.
var frames:Array[Array]=[]
var tape_time:=0.
var sample_time:=0.
var reversing:=false
var release_throttle:=false
var rewind_length:=0.
var rewind_time:=0.
var rewind_stop:=0
var rewind_from:=0.
var splash_left:=0.
var fading:=0.
var grace:=0.
var sunk:=false
# An ejected rider is looking out from water level. Blend from that exact
# camera back into the recorded chase camera as the tracking line passes.
var entry_view:=Transform3D.IDENTITY
var join_time:=0.
var skim:=0.
var intake:=0.
var entry_fov:=0.
var entry_spot:=Vector2.ZERO
var last_dry:=-1.

func dry(p:Vector2)->bool:
    return not water(p) and V.river_depth(p)<.025

func erase_tape()->void:
    frames.clear()
    release_throttle=false
    last_dry=-1.
    join_time=0.
    fading=0.
    skim=0.
    tape_time=0.
    sample_time=0.
    reversing=false
    grace=0.

func film(w:W,dt:float)->void:
    if id!=I.QUAD or cup.running or cup.done or dt<=0.:return
    # Do not spend the whole buffer sitting still at the edge of a ford.
    if not frames.is_empty() and absf(speed)<.01 and not flying and kick.is_zero_approx():return
    if frames.is_empty() or sample_time>=.032:
        sample_time=0.
        var h:=w.trailer
        var safe:=not flying and dry(w.player) and (not h.hitched or dry(h.axle))
        if safe:last_dry=tape_time
        # 0–4 time and travel, 5–10 chassis and camera, 11–12 axle,
        # 13–16 free-ride course, 17 safe stop, 18 changed soil only.
        frames.append([tape_time,w.player,yaw,speed,height,
            incline,lean,slip_angle,camber,look,pitch,h.axle,h.yaw,
            step,elapsed,w.ings.jumps,w.ings.best,safe,[{},{},{}]])
        while frames.size()>256 or tape_time-float_time(0)>STRIP:frames.pop_front()
    var delta:Array=frames[-1][-1]
    w.water.earth.record_wheels(delta)
    sample_time+=dt
    tape_time+=dt

func float_time(i:int)->float:
    var t:float=frames[i][0]
    return t

func rewind(w:W)->bool:
    if reversing or frames.is_empty() or cargo or cup.running or (id!=I.QUAD and grace<=0.):return false
    var fallback:=-1
    # Prefer a dry landing three seconds back. Never release the controls
    # half way over a jump, at the bottom of a pool or with wet cargo.
    for i:int in range(frames.size()-1,-1,-1):
        if frames[i][17]:
            fallback=i
            if tape_time-float_time(i)>=3.25:break
    if fallback<0:return false
    var previous:=get_viewport().get_camera_3d()
    join_time=.28 if grace>0. and previous else 0.
    if join_time>0.:
        entry_view=previous.global_transform
        entry_fov=previous.fov
        entry_spot=w.ings.parks[I.QUAD]
        w.player=entry_spot
        height=V.point(entry_spot).y
        intake=height
    rewind_stop=fallback
    rewind_from=tape_time
    rewind_length=join_time+clampf((rewind_from-float_time(fallback))*.375,.43,2.4)
    reversing=true
    rewind_time=0.
    grace=0.
    sunk=false
    id=I.QUAD
    ride_out=false
    w.trailer.lost=false
    w.pace=Vector2.ZERO
    eye.make_current()
    handbrake=false
    pad_brake=false
    kick=Vector2.ZERO
    impact=0.
    splash_left=0.
    return true

func backwards(w:W,dt:float)->void:
    rewind_time=minf(rewind_length,rewind_time+dt)
    if rewind_time<join_time:
        # Return the sunken quad to the surface before pulling out of
        # the water. Gravity, steering and the player's throttle are idle.
        var rise:=smoothstep(0.,join_time,rewind_time)
        height=lerpf(intake,R.waterline(entry_spot)-.47,rise)
        skim=rise
        return
    skim=0.
    var t:=(rewind_time-join_time)/(rewind_length-join_time)
    var cursor:=lerpf(rewind_from,float_time(rewind_stop),smoothstep(0.,1.,t))
    if float_time(-1)<cursor and t<1.:return
    var row:Array=frames[-1]
    while frames.size()>rewind_stop and (float_time(-1)>=cursor or t>=1.):
        row=frames.pop_back()
        var delta:Array=row[-1]
        w.water.earth.reverse_wheels(delta)
    var old:=w.player
    tape_time=row[0]
    w.player=row[1]
    yaw=row[2]
    speed=row[3]
    height=row[4]
    incline=row[5]
    lean=row[6]
    slip_angle=row[7]
    camber=row[8]
    look=row[9]
    pitch=row[10]
    w.trailer.axle=row[11]
    w.trailer.yaw=row[12]
    step=row[13]
    elapsed=row[14]
    w.ings.jumps=row[15]
    w.ings.best=row[16]
    w.ings.parks[id]=w.player
    w.ings.headings[id]=yaw
    fleet.animate(id,-old.distance_to(w.player)*signf(speed),false,false,1.)
    if frames.size()==rewind_stop:
        reversing=false
        flying=false
        vertical=0.
        speed=0.
        # A held trigger at the moment of recovery should never drive
        # the rider right back into the same pool.
        release_throttle=true
        lean=0.
        slip_angle=0.
        last_safe=w.player
        off=-1
        last_dry=tape_time
        float_depth=0.
        contact_delay=0.
        suspension=0.
        rebound=0.
        ground=Surface.ground(w.player,w.water.damp(w.player),bus.route)
        sample_time=.04
        fading=.26
        tell("Back on solid ground   ·   Ease off, then ride on")

func turn(delta:Vector2)->void:
    if reversing or cargo:return
    if golf.playing:
        golf.turn(delta.x*.0019)
        return
    look=wrapf(look-.004*delta.x,-PI,PI)
    pitch=clampf(pitch-.003*delta.y,-.86,.13)
    idle=.85

static func water(p:Vector2)->bool:
    var q:=p-R.ORIGIN
    if absf(q.x-R.T.channel(q.y))<2.14 and absf(q.y)>1.56:return true
    if p.x> -296. and p.x<7. and absf(q.y-R.T.arm_z(q.x))<2.84:
        return absf(p.x+161.)>1.6 and absf(p.x+81.)>3.55
    if p.y< -41. and p.y> -262. and absf(p.x-R.bank_x(p.y))<R.width(p.y)-.33:
        return absf(p.y+64.)>1.72
    return false

func access(p:Vector2,estate:E,g:G,h:float)->bool:
    if R.plot(p):
        if not g.open_air(p):return false
        var obstacle:=g.Steps.at(p)
        if obstacle and h<g.Steps.height_at(p,obstacle)-V.height(p.x,p.y):return false
    if R.indoors(p,1.1):return false
    return estate.passable(p,MASS[id],h)

func dismount(w:W,estate:E,g:G)->bool:
    if flying or reversing:return false
    cup.cancel()
    if sunk:
        w.pace=Vector2.ZERO
        id=-1
        ride_out=false
        speed=0.
        pad_brake=false
        handbrake=false
        grace=12. if not frames.is_empty() and last_dry>=float_time(0) else 0.
        return true
    if id==I.HORSE and V.river_depth(w.player)>.76:
        ride_out=false
        tell("Sorrel is swimming   ·   Ride to the bank to get off")
        return false
    var spot:=Vector2.INF
    var offset:=2.13 if id==I.COMBINE else (1.65 if id==I.TRACTOR else 1.43)
    for n:int in 24:
        var p:=w.player+Vector2.RIGHT.rotated(-yaw+n*PI*.25)*(offset+floorf(n/8.)*.58)
        if not water(p) and g.can_walk(p) and not R.indoors(p) and not estate.hold_at(p).is_finite() and (not R.plot(p) or g.clear_position(p)):
            spot=p
            break
    if not spot.is_finite():
        ride_out=false
        tell("No room to get off   ·   Move to a clear verge")
        return false
    erase_tape()
    w.player=spot
    w.pace=Vector2.ZERO
    id=-1
    pad_brake=false
    handbrake=false
    slip_angle=0.
    kick=Vector2.ZERO
    speed=0.
    ride_out=false
    return true

func tick(w:W,estate:E,g:G,dt:float,stick:Vector2)->void:
    if golf.playing:
        golf.step(dt,stick.x)
        w.player=golf.stance()
        return
    if bus.riding:
        ride_out=bus.run(dt)
        w.player=bus.route.at(bus.along)
        return
    if cargo:return
    if reversing:
        backwards(w,dt)
        return
    if release_throttle:
        if stick.y<-.05:return
        release_throttle=false
    world=estate
    orchard=g
    film(w,dt)
    wet=w.water.damp(w.player)
    ground=Surface.ground(w.player,wet,bus.route)
    delay=maxf(0.,delay-dt)
    impact=move_toward(impact,0.,dt*2.8)
    idle=maxf(0.,idle-dt)
    if idle<=0. and absf(speed)>1.:look=lerp_angle(look,0.,1.-exp(-3.2*dt))
    rebound=move_toward(rebound,0.,dt*1.25)
    if cup.done:cup.results=maxf(0.,cup.results-dt)
    var pieces:=maxi(1,ceili(dt*100.))
    for j:int in pieces:
        var slice:=dt/pieces
        var input:=stick
        if cup.running:
            slice=cup.clock(slice)
            if slice<=0.:continue
            var turn_input:=stick.x if handbrake else cup.steer(w.player,Vector2.UP.rotated(-yaw),stick.x,speed,slice)
            input=Vector2(turn_input,stick.y)
        var prior:=w.player
        integrate(w,estate,g,slice,input)
        if sunk:break
        if cup.running and cup.advance(prior,w.player,Vector2.UP.rotated(-yaw),speed,slice):
            award(w)
    w.ings.parks[id]=w.player
    w.ings.headings[id]=yaw
    w.water.earth.recording=false
    if sunk:return
    # Average the two loaded contact patches and damp the suspension.
    # Do not inject tread vibrations into jump and barrier collisions.
    var dip:=0.
    if not flying and id!=I.HORSE:
        var soil:=w.water.earth
        var rear:=w.player+Vector2.DOWN.rotated(-yaw)*w.water.AXLE[id+1]
        var axle:=Vector2.RIGHT.rotated(-yaw)*soil.GAUGE[id+1]
        dip=(soil.depth(rear+axle)+soil.depth(rear-axle))*.38
    suspension=lerpf(suspension,dip,1.-exp(-dt*10.))
    # The fairway falls sideways as well as downhill. Sample both
    # tyres, and relax towards level when they leave the ground.
    if id==I.QUAD:
        var bank:=0.
        if Course.on_grass(w.player) and not flying:
            var side:=Vector2.RIGHT.rotated(-yaw)*.71
            var a:=w.player+side
            var b:=w.player-side
            bank=atan((V.height(a.x,a.y)-V.height(b.x,b.y))/1.42)
        camber=lerpf(camber,bank,1.-exp(-13.*dt))
    fleet.animate(id,speed,flying,working,dt,handbrake)
    if id==I.QUAD and not cup.running:lap(w,dt)

func integrate(w:W,estate:E,g:G,dt:float,stick:Vector2)->void:
    var max_speed:=MAXIMUM[id]*(.68 if working else 1.)
    var on_links:=id==I.QUAD and Course.on_grass(w.player)
    var quad:=id==I.QUAD
    var in_sand:=quad and ground==Surface.SAND
    var tow:=w.trailer.mass() if quad else 0.
    var depth:=V.river_depth(w.player)
    contact_delay=maxf(0.,contact_delay-dt)
    if depth>.08 and not flying:
        max_speed=minf(max_speed,7.8 if quad else lerpf(5.2,2.98,smoothstep(.25,1.3,depth)))
    if quad and ground==Surface.MUD:max_speed=minf(max_speed,19.45)
    max_speed*=1.-.16*tow
    if cup.running:
        max_speed+=.64
        max_speed+=5.4 if cup.burst>0. else 0.
        max_speed*=1.-.38*smoothstep(9.5,17.,cup.line)
        max_speed*=1.-.18*absf(stick.x)
    if in_sand:max_speed=minf(max_speed,10.8)
    if not flying:
        var request:=-stick.y*max_speed*(.45 if stick.y>0. else 1.)
        var power:=13.2 if id<2 else 5.9
        if cup.running and cup.burst>0.:power=20.
        if in_sand:power=23. if speed>max_speed else 8.
        if quad:power*=1.26*Surface.POWER[ground]*(1.-tow*.49)
        if depth>.13 and absf(speed)>max_speed:power=28.
        if request*speed<0.:power*=2.4
        var locked:=id==I.QUAD and handbrake
        if locked:
            # Keep some momentum for the turn, even with throttle held.
            # Holding it too long always brings you to a full stop.
            request=0.
            power=15. if in_sand else 9.6
        speed=move_toward(speed,request,dt*power)
        var steering:=clampf(absf(speed)*.34,0.,1.)
        var reverse:=signf(speed)
        if id==I.HORSE:
            # A horse pivots on its hindquarters even at zero speed.
            # Only backing up reverses the steering convention.
            reverse=-1. if speed<-.15 else 1.
            steering=lerpf(.89,1.,steering)
            pivot=stick.x*(1.-smoothstep(.2,2.4,absf(speed)))
        var drift:=smoothstep(3.,14.,absf(speed)) if locked else 0.
        var rotate:=dt*TURN[id]*steering*stick.x*reverse*(1.+drift*.67)*(1.-.16*tow)
        yaw=wrapf(yaw-rotate,-PI,PI)
        if quad:
            # Side force builds with speed. Locking the axle breaks
            # traction sooner and takes precedence over gentle slip.
            var loose:=smoothstep(5.,19.,absf(speed))*smoothstep(.06,.86,absf(stick.x))
            var grip:float=Surface.GRIP[ground]
            var slide:float=Surface.SLIDE[ground]
            var loss:=clampf(wet*.18+tow*.13,0.,.3)
            grip=lerpf(9.4,grip*(1.-loss),smoothstep(.02,.52,absf(stick.x)))
            if locked:grip=2.55-loss
            var give:=drift if locked else loose*minf(1.,slide+loss)
            slip_angle=clampf((slip_angle+rotate*give)*exp(-dt*grip),-1.02,1.02)
            if absf(speed)<.5:slip_angle=0.
        lean=lerpf(lean,-stick.x*steering*(.14+.092*drift),dt*7.)
    var dir:=Vector2.UP.rotated(-yaw-slip_angle)
    var p:=w.player+(dir*speed+kick)*dt
    kick*=exp(-5.8*dt)
    if not flying and not cup.running:
        var bump:=traffic.contact(p,dir*speed+kick,MASS[id]+.17)
        if bump!=Vector2.ZERO:
            p+=bump
            var velocity:=dir*speed+kick+traffic.recoil
            speed=velocity.dot(dir)
            kick=(velocity-dir*speed).limit_length(5.)
            impact=maxf(impact,traffic.thump)
    var ground_y:=V.height(p.x,p.y)
    var rise:=V.Banks.rise(p) if id<=I.QUAD else 0.
    var y:=ground_y+rise
    var ramp:=I.ramp(w.player)
    var next:=I.ramp(p)
    # There are no designated launch points. The timber courses only
    # label the landing and supply the square edge of a plank.
    if quad and not flying and absf(speed)>7.2 and (contact_delay<=0. or rise>1.) and depth<.04 and not water(p):
        var travel:=dir*signf(speed)
        var lip:=ramp>=0 and next<0 and travel.dot(I.DIR[ramp])>.65 and (p-I.FEET[ramp]).dot(I.DIR[ramp])>=I.LENGTH[ramp]
        var takeoff:=Surface.launch(w.player,travel,absf(speed),lip) if ramp<0 or lip else -INF
        if is_finite(takeoff):
            flying=true
            flight_origin=w.player
            vertical=takeoff*(1.-tow*.08)
            off=ramp if lip else -1
    if flying:
        var gravity:=Surface.GRAVITY if quad else 14.
        height+=vertical*dt-.5*gravity*dt*dt
        vertical-=gravity*dt
        incline=lerpf(incline,clampf(vertical*.038,-.32,.34),dt*7.)
    else:
        if y-height>.46 and next>=0:speed=0.;return
        var ahead:=p+dir*.45
        var angle:=atan2(V.track_height(ahead)-y,.45)
        incline=lerpf(incline,clampf(angle,-.39,.39),dt*9.)
        height=y
    var line:=R.waterline(p)
    var water_depth:=maxf(0.,line-y)
    # The centre of a quad reaches the ramp before the bumper reaches
    # the stones. Only narrow the collision margin on the bank itself.
    var gap:=height-ground_y
    if not access(p,estate,g,gap):
        if flying:
            seat(w,last_safe,yaw)
            tell("Short of the landing   ·   Give it a longer run")
        else:
            speed=0.
            kick=Vector2.ZERO
            slip_angle=0.
            height=V.track_height(w.player)
        return
    if water_depth>.04 and (not flying or height<=line):
        if id>=I.COMBINE:
            seat(w,last_safe,yaw)
            step=-1
            tell("Back on the bank   ·   Try the timber bridge")
            return
        if quad and water_depth>=V.SINK:
            w.player=p
            w.trailer.lost=true
            w.trailer.changed=true
            if w.trailer.hitched:w.trailer.follow(p,yaw)
            sunk=true
            splash_left=1.
            flying=false
            ride_out=true
            step=-1
            return
        if id==I.HORSE:
            var floating:=maxf(y,line-1.156)
            if not flying or height<=floating:
                height=floating
                if flying:vertical=-.1
                y=floating
                incline=lerpf(incline,0.,smoothstep(.7,1.22,water_depth))
    if quad and w.trailer.hitched:
        var h:=w.trailer
        var old_axle:=h.axle
        var old_yaw:=h.yaw
        h.follow(p,yaw)
        if not R.bounded(h.axle) or (not flying and not trailer_clear(h.axle,h.yaw,false)):
            h.axle=old_axle
            h.yaw=old_yaw
            speed=0.
            kick=Vector2.ZERO
            height=V.track_height(w.player)
            return
    float_depth=water_depth if not flying else 0.
    var prior:=w.player
    var in_air:=flying
    w.player=p
    var landing_velocity:=vertical
    if flying and quad:
        # On the last wheelbase of a sharp crest, the rear tyres are
        # still rising. Carry that contact to the edge before free fall.
        if flight_origin.distance_to(p)<.91 and (vertical>0. or rise>.54):
            height=maxf(height,y+.001)
    if flying and height<=y and (vertical<0. or (quad and flight_origin.distance_to(p)>.52)):
        height=y
        flying=false
        vertical=0.
        var span:=p.distance_to(flight_origin)
        contact_delay=.16
        if quad:
            var ahead:=p+dir*.69
            var impact_speed:=maxf(0.,-landing_velocity+(V.track_height(ahead)-y)*speed/.69)
            rebound=clampf(.034+impact_speed*.019,.052,.24)
            if off>=0:
                w.ings.jumps|=1<<off
                tell("%s    ·    %.1f m in the air"%[I.RUNS[off],span])
                off=-1
            elif cup.running and span>5.:cup.landing(span,dir)
            elif span>4. and not cup.running:tell("Airtime   ·   %.1f m"%span)
            if span>1.2:landed+=1
        elif id==I.HORSE:tell("Sorrel   ·   %.1f m leap"%span)
    if flying:return
    # Steering across a fairway scuffs the turf, even at steady speed.
    var shear:=absf(stick.x)*minf(1.,absf(speed)/13.) if on_links else 0.
    if id==I.QUAD:
        shear=maxf(shear,minf(1.,absf(speed)*.15)*(.94 if handbrake else absf(slip_angle)))
    if water_depth<.045:w.water.wheel(prior,p,id+1,yaw,speed,-stick.y,in_air,shear)
    if next<0 and water_depth==0. and not water(p+dir*2.):last_safe=p
    if working and speed>.25 and id>=I.COMBINE:
        var paid:=w.ings.work(id,p,dir,w.day())
        if paid>0:
            w.trade.pennies+=paid
            booked+=paid
            tell("Wheat sold    +%d p    ·    %d p this run"%[paid,booked])

func lap(w:W,dt:float)->void:
    if step<0:
        if w.player.distance_to(I.START[1])<5. and speed>1.:
            step=0
            elapsed=0.
        return
    elapsed+=dt
    if w.player.distance_to(I.LOOP[step])>7.:return
    step+=1
    if step==I.LOOP.size():
        step=-1
        var hundredths:=roundi(elapsed*100.)
        if not w.ings.best or hundredths<w.ings.best:w.ings.best=hundredths
        tell("Miller’s Run   %.2f s    ·    best %.2f s"%[elapsed,w.ings.best*.01])

func display(w:W,f:Walker,estate:E,grove:G,dt:float)->void:
    splash_left=move_toward(splash_left,0.,dt*1.07)
    for i:int in 4:
        var body:=fleet.mounts[i]
        var p:=w.ings.parks[i]
        body.position=V.point(p,V.Banks.rise(p) if i<=I.QUAD else 0.)
        body.rotation=Vector3(0,w.ings.headings[i],0)
    var bike:=fleet.mounts[I.QUAD]
    if w.trailer.lost:
        bike.position.y-=.27
        bike.position.y+=maxf(0.,V.river_depth(w.ings.parks[I.QUAD])-.33)*splash_left*splash_left
        bike.rotation.z=.31
    var wash:=w.ings.parks[I.QUAD] if splash_left>0. else w.player
    spray.show_at(wash,maxf(splash_left,skim),speed if id>=0 else w.pace.length(),dt,flying or id>I.QUAD or bus.riding)
    if id!=I.QUAD:trailer.pose(w.trailer,w.player,bike,dt,reversing)
    if id!=I.HORSE and w.player.distance_to(w.ings.parks[I.HORSE])<80.:fleet.cob.stride(0.,false,dt)
    if golf.playing:
        golf.display(eye,f)
        return
    if bus.riding:
        f.hide()
        bus.follow(eye,look,pitch)
        return
    if id<0:return
    var model:=fleet.mounts[id]
    model.position.y=height-suspension-rebound*.45
    model.rotation=Vector3(incline+impact*.049,yaw,lean+camber)
    if id==I.HORSE:fleet.cob.stride(speed,flying,dt,pivot,float_depth)
    if id==I.QUAD:trailer.pose(w.trailer,w.player,bike,dt,reversing)
    fleet.seated(f,id,speed,flying)
    if cargo:
        # Read the load over the rear corner, clear of the orchard wall.
        var bed:=trailer.position+Vector3.UP*.62
        eye.position=bed+Vector3(1.08,2.59,1.23).rotated(Vector3.UP,w.trailer.yaw)
        eye.look_at(bed+Vector3(-.44,0.,.02).rotated(Vector3.UP,w.trailer.yaw))
        eye.fov=54.
        return
    var angle:=yaw+look+slip_angle*.58
    var offset:=Vector3(0.,0.,1.).rotated(Vector3.UP,angle)
    var target:=model.position+Vector3.UP*(2.11 if id==I.COMBINE else 1.38)
    var length:=BOOM[id]
    if id==I.QUAD and w.trailer.hitched:length+=2.1
    if cup.running:length+=1.65
    var aim:=pitch
    if id==I.QUAD and w.trailer.hitched:
        # Keep the tailgate above the help strip at the bottom of the view.
        target.y-=.32
    if wide:
        length*=1.58
        aim=minf(-.46,pitch)
    var back:=offset*cos(aim)-Vector3.UP*sin(aim)
    var ratio:=1.
    for k:int in range(2,17):
        var sample:=target+back*length*k/16.
        var p:=Vector2(sample.x,sample.z)
        var h:=sample.y-V.height(p.x,p.y)
        if h<.3 or not estate.precinct.clear_at(p,.22,h) or (R.plot(p) and grove.obstructed(sample)):
            ratio=(k-1)/16.
            break
    eye.position=target+back*length*ratio+Vector3.UP*(.073*impact)
    eye.position.y=maxf(eye.position.y,R.waterline(Vector2(eye.position.x,eye.position.z))+.36)
    eye.rotation=Vector3(aim,angle,lean*.22)
    eye.fov=66.+minf(10.,absf(speed)*.51)+3.2*absf(slip_angle)
    if reversing and join_time>0. and rewind_time<join_time:
        var blend:=smoothstep(0.,join_time,rewind_time)
        eye.global_transform=entry_view.interpolate_with(eye.global_transform,blend)
        eye.fov=lerpf(entry_fov,eye.fov,blend)
    if cup.running:
        eye.fov+=4.2*smoothstep(0.,.6,cup.burst)
        eye.position.y-=rebound*.8
