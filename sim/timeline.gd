class_name FarmTime
extends RefCounted
const Walk:=preload("res://sim/walk.gd")
const V:=preload("res://sim/valley.gd")
const RATES:Array[int]=[1,4,16,48]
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
func cycle() -> void:rate=(rate+1)%RATES.size()

func begin() -> void:
    if testing:return
    was_paused=paused
    was_rate=rate
    was_remainder=remainder
    rate=0
    paused=true
    reverse=false
    remainder=0.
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
    remainder=0. if commit else was_remainder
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
    remainder=0.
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

func update(dt:float) -> void:
    if waiting:
        seek_step()
        return
    if paused or confirm:return
    remainder+=dt*speed()*4.
    var n:=mini(12,floori(remainder))
    if n<=0:return
    remainder-=n
    if testing and reverse:
        requested=maxi(0,cursor-n)
        waiting=true
        seek_step()
        if requested==0:paused=true
        return
    for k:int in n:
        if testing and cursor>=limit:
            if unlimited:limit+=window
            else:
                paused=true
                remainder=0.
                break
        advance()
    if testing:requested=cursor

func undo() -> void:
    if waiting or confirm or state.orders.is_empty():return
    state.unqueue()
    if testing:
        var jobs:PackedInt32Array=plans.get(cursor,PackedInt32Array())
        jobs.append(-1)
        plans[cursor]=jobs
        for key:int in archive.keys():
            if key>cursor:archive.erase(key)
