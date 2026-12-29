extends RefCounted
## Presentation only. Never scale engine time, the player, or the farm ledger.
const Clock:=preload("res://sim/timeline.gd")
const Walker:=preload("res://render_3d/walker.gd")

var activity:=0.
var weather:=0.
var flaps:=0.
var gain:=1.
var rain_speed:=1.
var step_time:=0.
var last_tick:=-1
var progress:=1.

## Keep background motion lively when farm time accelerates. Counting doublings with a
## logarithm lets each big jump in clock speed make only a small change to the
## animation.
func advance(dt:float,clock:Clock) -> void:
    step_time=0.
    rain_speed=0.
    if clock.paused or clock.waiting:return
    # Each doubling adds a quarter-speed. Integrate increments so changing
    # rates never changes the phase of a step, wing beat or ripple already seen.
    gain=minf(4.,1.+.26*log(clock.speed())/log(2.))
    var direction:=-1. if clock.testing and clock.reverse else 1.
    step_time=dt*gain*direction
    activity+=step_time
    rain_speed=1.+(gain-1.)*.35
    weather+=dt*rain_speed*direction
    flaps+=dt*(1.+(gain-1.)*.16)*direction

func helper(mate:Walker,clock:Clock) -> void:
    var w:=clock.state
    for arm:Node3D in mate.arms:arm.rotation.z=0.
    if w.live_actor==2:
        mate.move_to(w.helper,w.pace_helper,0. if clock.paused else absf(step_time)/gain)
        return
    # Nell's route already advances on simulated minutes. Draw only the
    # most recent segment, finishing it before the next ledger update.
    if clock.changed!=last_tick:
        last_tick=clock.changed
        progress=clampf(clock.fraction()*60./clock.speed()*gain*4.,0.,1.)
    elif step_time>0.:
        progress=minf(1.,progress+step_time*4.)
    if clock.reverse or clock.waiting or w.pace_helper.is_zero_approx():progress=1.
    progress=maxf(progress,clock.fraction())
    var here:=w.helper-w.pace_helper*(.25*(1.-progress))
    mate.move_to(here,w.pace_helper if progress<1. else Vector2.ZERO,absf(step_time))
