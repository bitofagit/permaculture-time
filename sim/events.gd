extends RefCounted
## Dated actions, grouped by the simulation minute containing the input.
## A checkpoint is the start of a minute, before its first action.
const Walk:=preload("res://sim/walk.gd")
var state:Walk
var entries:Dictionary[int,Array]={}
var minutes:=PackedInt32Array()
var applied:=0
var pose:=PackedByteArray()
var relocated:=false

func clear() -> void:
    entries.clear()
    minutes.clear()
    pose.clear()
    applied=0
    relocated=false

## Remove actions from the abandoned future. Even within the same minute some actions
## may be later than the chosen second.
func cut(tick:int) -> void:
    while not minutes.is_empty() and minutes[-1]>tick:
        entries.erase(minutes[-1])
        minutes.resize(minutes.size()-1)
    if entries.has(tick):entries[tick].resize(applied)

## Store a list of values alongside a minute and a fraction of that minute. The first
## value in action is a name such as plant. replay() below uses it to choose a branch.
func append(tick:int,phase:float,action:Array) -> void:
    if not entries.has(tick):
        entries[tick]=[]
        minutes.append(tick)
    entries[tick].append([phase,action])
    applied+=1
    if action[0]=="walk":pose=action[3]

func next_after(tick:int,stop:int) -> int:
    var i:=minutes.bsearch(tick+1)
    return mini(stop,minutes[i]) if i<minutes.size() else stop

## Repeat the actions due by this fraction of the minute, in their original order. The
## applied counter prevents the next frame from planting a second copy.
func replay(tick:int,until:float) -> void:
    if not entries.has(tick):return
    var rows:=entries[tick]
    while applied<rows.size() and rows[applied][0]<=until+1e-10:
        var a:Array=rows[applied][1]
        applied+=1
        match a[0]:
            "plan":
                var cell:int=a[1]
                var tool:int=a[2]
                state.queue_job(cell,tool)
            "field_trial":
                var site:int=a[1]
                var feed:bool=a[2]
                state.field_trial(site,feed)
            "undo":state.unqueue()
            "bedding":state.holding.take_bedding()
            "mix":state.holding.mix(state.minute)
            "tool":
                var cell:int=a[1]
                var tool:int=a[2]
                var tip:Vector2=a[3]
                var prev:Vector2=a[4]
                var practice:bool=a[5]
                state.apply(cell,tool,true,tip,prev,practice)
            "plant":
                var kind:int=a[1]
                var spot:Vector2=a[2]
                var stage:int=a[3]
                var compost:bool=a[4] if a.size()>4 else false
                state.grow(kind,spot,stage,true,compost)
            "pick":
                var plant:int=a[1]
                state.garden.harvest(plant)
            "flag":
                var p:Vector2=a[1]
                state.mark(p)
            "kit":
                state.kit=a[1]
                state.held=a[2]
            "atlas":state.home_read=true
            "scan":
                for code:int in a[1]:state.note(code>>2,code&3)
            "walk":
                state.player=a[1]
                state.pace=a[2]
                pose=a[3]
                state.observer=a[4]
                relocated=true
