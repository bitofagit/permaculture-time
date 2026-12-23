class_name FarmTime
extends RefCounted
const Walk:=preload("res://sim/walk.gd")
const V:=preload("res://sim/valley.gd")
const RATES:Array[int]=[1,4,16,48,240,960,2880]
var state:Walk
var testing:=false
var paused:=false
var rate:=0
var reverse:=false
var remainder:=0.
var anchor:=0
var limit:=0
var end:=0
var cursor:=0
var requested:=0
var unlimited:=false
var archive:Dictionary[int,PackedByteArray]={}
var plans:Dictionary[int,PackedInt32Array]={}
var original:=PackedByteArray()
var was_paused:=false
var was_rate:=0
var was_remainder:=0.
var changed:=0
var waiting:=false
var confirm:=false
var window:=360

func _init(s:Walk) -> void:state=s
func speed() -> int:return int(RATES[rate])
func cycle(step:int=1) -> void:rate=posmod(rate+step,RATES.size())

# A minute is the unit of the farm ledger. Carry the partial minute between
# frames, including across speed changes and switches in playback direction.
func fraction() -> float:return clampf(remainder,0.,.999999999)
func seconds() -> int:return mini(59,floori(fraction()*60.+1e-7))
func stamp() -> String:return "%s:%02d"%[Walk.stamp(state.minute),seconds()]

func begin() -> void:
    if testing:return
    was_paused=paused
    was_rate=rate
    was_remainder=remainder
    rate=0
    paused=true
    reverse=false
    testing=true
    anchor=state.minute
    original=state.snapshot()
    unlimited=state.mode!=Walk.Mode.FARM
    window=state.points()*60 if not unlimited else 1440
    limit=window
    cursor=0
    end=0
    requested=0
    archive[0]=original
    changed+=1

func leave(commit:bool) -> void:
    if not testing or (commit and (not confirm or waiting)):return
    if not commit:state.restore(original)
    testing=false
    paused=was_paused
    reverse=false
    confirm=false
    rate=0 if commit else was_rate
    if not commit:remainder=was_remainder
    waiting=false
    plans.clear()
    archive.clear()
    original=PackedByteArray()
    changed+=1

func paint(i:int,t:int) -> bool:
    if waiting or confirm or not state.queue_job(i,t):return false
    if testing:
        var jobs:PackedInt32Array=plans.get(cursor,PackedInt32Array())
        jobs.append(t*V.COUNT+i)
        plans[cursor]=jobs
        for key:int in archive.keys():
            if key>cursor:archive.erase(key)
    return true

func reapply() -> void:
    if not plans.has(cursor):return
    for code:int in plans[cursor]:
        if code<0:state.unqueue()
        else:state.queue_job(code%V.COUNT,floori(float(code)/V.COUNT))

func seek(t:int) -> void:
    if not testing or confirm:return
    paused=true
    remainder=was_remainder
    requested=clampi(t,0,limit)
    waiting=cursor!=requested

func seek_step() -> void:
    if not waiting:return
    var best:=cursor if cursor<=requested else 0
    for key:int in archive:
        if key<=requested and key>best:best=key
    if best!=cursor:
        state.restore(archive[best])
        cursor=best
        reapply()
        changed+=1
    var budget:=Time.get_ticks_usec()+11200
    while cursor<requested:
        advance()
        if Time.get_ticks_usec()>=budget:break
    waiting=cursor!=requested

func advance() -> void:
    state.advance()
    changed+=1
    if not testing:return
    cursor+=1
    end=maxi(cursor,end)
    if cursor%12==0:
        archive[cursor]=state.snapshot()
        if archive.size()>54:
            for key:int in archive.keys():
                if key!=0 and key!=cursor:
                    archive.erase(key)
                    break
    reapply()

func update(dt:float,stop_at:int=-1) -> void:
    if waiting:
        seek_step()
        return
    if paused or confirm:return
    var backwards:=testing and reverse
    remainder+=dt*speed()/60.*(-1. if backwards else 1.)
    if backwards:
        var at_start:=cursor+remainder<=was_remainder+1e-9
        var target:=0 if at_start else cursor+floori(remainder+1e-9)
        if at_start:
            paused=true
            remainder=was_remainder
        else:remainder+=cursor-target
        if target!=cursor:
            requested=target
            waiting=true
            seek_step()
        return
    var n:=mini(12,floori(remainder+1e-9))
    for k:int in n:
        if testing and cursor>=limit:
            if unlimited:limit+=window
            else:break
        advance()
        remainder=maxf(0.,remainder-1.)
        if stop_at>=0 and state.minute>=stop_at:
            remainder=0.
            break
    if testing:
        requested=cursor
        if not unlimited and cursor>=limit and remainder>=was_remainder:
            paused=true
            remainder=was_remainder

func undo() -> void:
    if waiting or confirm or state.orders.is_empty():return
    state.unqueue()
    if testing:
        var jobs:PackedInt32Array=plans.get(cursor,PackedInt32Array())
        jobs.append(-1)
        plans[cursor]=jobs
        for key:int in archive.keys():
            if key>cursor:archive.erase(key)
