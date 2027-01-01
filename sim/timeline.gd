# Timey-wimey in three steps. begin() remembers the present. seek() asks for a
# position on the strip and seek_step() does the work in small batches. leave()
# decides which farm to keep. For the on-screen strip see ui/hud.gd.

class_name FarmTime
extends RefCounted
const Walk:=preload("res://sim/walk.gd")
const RATES:Array[int]=[1,4,16,48,240,960,2880]
const FAST:Array[int]=[0,2,14,60] # forecast days per second
const DAY:=1440
const YEAR:=365*DAY
const EPS:=1e-9
# Keep the UI responsive during long forecasts. This is a soft deadline:
# the last indivisible event, water step or snapshot can overrun it.
const REPLAY_BUDGET_USEC:=8500
const LIGHT_BUDGET_USEC:=4000
var replay_budget_usec:=REPLAY_BUDGET_USEC
const MAX_CHECKPOINTS:=54
var state:Walk
# In this script 'testing' means the player has pinned a moment with T. This flag is
# also true during ordinary play in the time view.
var testing:=false
var paused:=false
var rate:=0
var reverse:=false
var remainder:=0.
var anchor:=0
var limit:=0
var end:=0.
var cursor:=0
var requested:=0
var unlimited:=false
var archive:Dictionary[int,PackedByteArray]={}
var poses:Dictionary[int,PackedByteArray]={}
var events:=preload("res://sim/events.gd").new()
var outlook:=preload("res://sim/outlook.gd").new()
var original:=PackedByteArray()
# Copy just resident indices once, so panning while scrubbing never
# decompresses a snapshot per frame. Both arrays die with the timeline.
var pin_outer:=PackedByteArray()
var pin_garden:=PackedByteArray()
var was_paused:=false
var was_rate:=0
var was_remainder:=0.
var changed:=0
var waiting:=false
var confirm:=false
var window:=360
var forecast_from:=-1
var fast:=0
var goal:=0.
var show_target:=false
var restoring:=false
var preview_count:=0
var sprouts:=preload("res://sim/sprouts.gd").new()
var dragging_strip:=false

func _init(s:Walk) -> void:
    state=s
    events.state=s

func speed() -> int:
    return FAST[fast]*86400 if testing and fast>0 else RATES[rate]

func cycle(step:int=1) -> void:
    if fast:
        fast=0
        rate=0
    else:rate=posmod(rate+step,RATES.size())

## The fraction of a minute between whole farm steps. A remainder of 0.5 places the
## sun and the people thirty seconds past the minute.
func fraction() -> float:return clampf(remainder,0.,.999999999)
func seconds() -> int:return mini(59,floori(fraction()*60.+1e-7))
func stamp() -> String:return "%s:%02d"%[Walk.stamp(state.minute),seconds()]

# All public offsets are minutes since the pin, with fractional seconds.
# A paused edit at the pin occupies the instant just to its right.
func position() -> float:
    var t:=cursor+fraction()-was_remainder
    return maxf(t,1e-7 if events.applied>0 else 0.)

func at_pin() -> bool:return testing and position()<=EPS
func estimated() -> bool:return forecast_from>=0 and cursor>forecast_from
func label(t:float) -> String:
    var s:=floori((was_remainder+t)*60.+1e-7)
    return "%s:%02d"%[Walk.stamp(anchor+floori(s/60.)),s%60]

## Pin the farm before the first experiment. A player's original time can include
## seconds, so keep the fraction as well as the whole minute.
func begin(posture:PackedByteArray=PackedByteArray()) -> void:
    if testing:return
    was_paused=paused
    was_rate=rate
    was_remainder=fraction()
    rate=0
    paused=true
    reverse=false
    testing=true
    anchor=state.minute
    sprouts.begin(state.garden,anchor)
    original=state.snapshot()
    pin_outer=state.outer.stock.duplicate()
    pin_garden=state.water.life.stock.duplicate()
    unlimited=state.mode!=Walk.Mode.FARM
    window=state.points()*60 if not unlimited else DAY
    limit=window
    cursor=0
    end=0.
    goal=0.
    requested=0
    forecast_from=-1
    fast=0
    events.pose=posture
    archive[0]=original
    poses[0]=posture
    preview_count+=1
    changed+=1

func leave(commit:bool) -> void:
    if not testing or (commit and (not confirm or waiting)):return
    if not commit or at_pin():
        state.restore(original)
        remainder=was_remainder
        rate=was_rate
    else:rate=0
    testing=false
    sprouts.clear()
    dragging_strip=false
    paused=was_paused
    reverse=false
    confirm=false
    waiting=false
    restoring=false
    forecast_from=-1
    fast=0
    events.clear()
    archive.clear()
    poses.clear()
    original=PackedByteArray()
    pin_outer.clear()
    pin_garden.clear()
    changed+=1

func editable() -> bool:return not waiting and not confirm and (paused or not reverse)

## Record a successful action for later replay. If the player has rewound and makes a
## different choice, the old future is no longer valid.
func remember(action:Array) -> void:
    if not testing or not editable():return
    # The first edit behind the playhead's old endpoint replaces that future.
    var t:=position()
    if t+EPS<end:
        events.cut(cursor)
        for key:int in archive.keys():
            if key>cursor:
                archive.erase(key)
                poses.erase(key)
        if forecast_from>=cursor and fast==0:
            forecast_from=-1
            limit=window if not unlimited else maxi(window,cursor+1)
        end=t
    events.append(cursor,fraction(),action)
    end=maxf(end,position())
    reverse=false

func paint(i:int,t:int) -> bool:
    if not editable() or not state.queue_job(i,t):return false
    remember(["plan",i,t])
    return true

func undo() -> void:
    if not editable() or state.orders.is_empty():return
    state.unqueue()
    remember(["undo"])

func project() -> void:
    if forecast_from<0:
        forecast_from=maxi(cursor,floori(end+was_remainder+EPS))
    limit=maxi(limit,forecast_from+YEAR)

func days(n:int) -> void:
    if not testing or confirm:return
    var target:=(goal if waiting else position())+n*DAY
    project()
    limit=maxi(limit,ceili(target))
    fast=0
    seek(target)

func cycle_fast() -> void:
    if not testing or waiting or confirm:return
    fast=(fast+1)%FAST.size()
    reverse=false
    if fast:
        project()
        paused=false
    else:
        rate=0
        paused=true

# Show a year from the pin immediately. History still ends at the latest
# simulated instant, and longer experiments expand to fit the whole run.
func selected_time() -> float:
    return goal if waiting else position()

func track_span() -> float:
    return maxf(YEAR,maxf(end,selected_time()))

# A day drag retains the time of day. Shift drags move in minutes instead,
# across calendar boundaries, with only the pin and the far end as limits.
func date_at(fraction:float,origin:float,span:float) -> float:
    if fraction<=0.:return 0.
    if fraction>=1.:return span
    return clampf(origin+roundf((fraction*span-origin)/DAY)*DAY,0.,span)

func display_time() -> float:
    if waiting and paused and testing:return anchor+was_remainder+goal
    return state.minute+fraction()

func scrub_to(offset:float,live:bool) -> void:
    if not testing or confirm:return
    fast=0
    if offset>limit and forecast_from<0:
        # A distant drag uses the same outlook as a forecast button, after
        # the current detailed window in Farm, Creative and Dev.
        forecast_from=limit
        project()
    var target:=clampf(offset,0.,limit)
    paused=true
    reverse=false
    request(target,true)
    show_target=live

func nudge(minutes:float) -> void:
    if not testing or confirm:return
    fast=0
    var here:=goal if waiting else position()
    seek(clampf(here+minutes,0.,end))

## Ask to see t minutes after the pin. The real work can take several frames. In a
## test, keep calling seek_step() while waiting is true.
func seek(t:float) -> void:
    if not testing or confirm:return
    paused=true
    reverse=false
    request(clampf(t,0.,limit))

func request(t:float,preview:bool=false) -> void:
    show_target=false
    goal=t
    requested=floori(t+was_remainder+EPS)
    if preview and requested!=cursor:sprouts.show(state.garden,state.minute,anchor+requested)
    else:sprouts.stop()
    restoring=goal+EPS<position() or requested<cursor or (goal==0. and events.applied>0)
    waiting=true

## Keep occasional copies of the farm so rewinding a year rarely means starting over.
## When space runs short, drop a closely spaced copy and keep the starting pin.
func checkpoint() -> void:
    archive[cursor]=state.snapshot()
    poses[cursor]=events.pose
    if archive.size()<=MAX_CHECKPOINTS:return
    # Retain the pin and thin crowded runs first, including long forecasts.
    var keys:=archive.keys()
    keys.sort()
    var release:int=keys[1]
    var gap:=2147483647
    for j:int in range(1,keys.size()-1):
        if keys[j]!=cursor and keys[j+1]-keys[j-1]<gap:
            gap=keys[j+1]-keys[j-1]
            release=keys[j]
    archive.erase(release)
    poses.erase(release)

## Rewind by finding a snapshot at or before the target and replaying forward. We
## never have to invent an inverse for harvesting a cabbage.
func restore_nearest() -> void:
    var best:=0 if restoring else cursor
    for key:int in archive:
        if key<=requested and key>best:best=key
    if restoring or best!=cursor:
        state.restore(archive[best])
        cursor=best
        remainder=was_remainder if best==0 else 0.
        events.applied=0
        events.pose=poses[best]
        events.relocated=true
        changed+=1
    restoring=false

## Spend one frame's allowance getting closer to the chosen minute. Do a short batch,
## return to let the screen draw, then continue on the next frame.
func seek_step() -> void:
    if not waiting:return
    # Count restoration too. Always execute at least one pulse below so
    # a slow machine cannot get stuck restoring the same checkpoint.
    var budget:=Time.get_ticks_usec()+replay_budget_usec
    restore_nearest()
    # Work in simulated minutes, stop in wall-clock microseconds. Never
    # multiply the farmer's animation delta by the forecast speed.
    while cursor<requested:
        events.replay(cursor,1.)
        var coarse:=forecast_from>=0 and cursor>=forecast_from
        if coarse:
            # Do not step over the next action. Pulses are measured from
            # forecast_from, not civil midnight or the previous frame.
            var pulse:=60-(cursor-forecast_from)%60
            var next:=events.next_after(cursor,mini(requested,cursor+pulse))
            outlook.step(state,next-cursor,next-forecast_from)
            cursor=next
        else:
            state.advance()
            cursor+=1
        changed+=1
        remainder=0.
        events.applied=0
        if (coarse and (cursor-forecast_from)%DAY==0) or (not coarse and cursor%12==0):
            checkpoint()
        if Time.get_ticks_usec()>=budget:break
    end=maxf(end,position())
    if cursor!=requested:return
    remainder=clampf(goal+was_remainder-cursor,0.,.999999999)
    if goal>0.:events.replay(cursor,remainder)
    end=maxf(end,goal)
    waiting=false
    sprouts.stop()

## Turn elapsed seconds into farm time. Paused, replaying and ordinary play each need
## different treatment. Keep the farmer's walking speed separate from this rate.
func update(dt:float,stop_at:int=-1,working:bool=false) -> void:
    if confirm:return
    if waiting:
        # Show the very first frame of a changed drag before paying for
        # a restore or snapshot. A stationary pointer and mouse-up both
        # resume normal budgeted replay, with the preview still visible.
        if dragging_strip and sprouts.moved:
            sprouts.moved=false
            return
        seek_step()
        return
    if paused:return
    if testing:
        var t:=position()+dt*speed()/60.*(-1. if reverse else 1.)
        if t<=EPS and reverse:
            t=0.
            paused=true
            reverse=false
        if t>=limit:
            if unlimited or forecast_from>=0:limit=ceili(t)+window
            else:
                paused=true
                t=limit
        request(maxf(0.,t))
        seek_step()
        return
    remainder+=dt*speed()/60.
    var n:=mini(12,floori(remainder+EPS))
    for k:int in n:
        state.advance(working)
        changed+=1
        remainder=maxf(0.,remainder-1.)
        if stop_at>=0 and state.minute>=stop_at:
            remainder=0.
            break
