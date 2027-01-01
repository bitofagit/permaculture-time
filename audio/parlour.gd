extends "res://audio/ensemble.gd"
## A shuffle bag is a deck of cards. Deal one piece at a time and do
## not put anything back until the deck is empty. Its private random
## generator cannot affect crops or which neighbour calls next.
const DIR:="res://audio/parlour/"
var files:Array[String]=[]
var titles:Array[String]=[]
var bag:Array[int]=[]
var pick:=RandomNumberGenerator.new()
var current:=-1
var available:=false
var gap:=0.
var skipping:=false
var gain_now:=0.

func prepare()->bool:
    if available:return true
    var tracks:Array=JSON.parse_string(FileAccess.get_file_as_string(DIR+"list.json"))
    for entry:Array in tracks:
        var part:String=entry[0]
        if not FileAccess.file_exists(DIR+part):continue
        files.append(part)
        titles.append(str(entry[1]))
    if files.is_empty():return false
    for k:int in [32,48,64,80,96]:
        var tone:=load(DIR+"felt"+str(k)+".wav") as AudioStreamWAV
        if not tone:return false
        tone.loop_mode=AudioStreamWAV.LOOP_DISABLED
        octaves.append(tone)
    build_ensemble()
    pick.randomize()
    return advance_piece()

func choose()->int:
    if bag.is_empty():
        for i:int in files.size():bag.append(i)
        for i:int in range(bag.size()-1,0,-1):
            var j:=pick.randi_range(0,i)
            var other:=bag[i]
            bag[i]=bag[j]
            bag[j]=other
        if bag.size()>1 and bag[-1]==current:
            bag[-1]=bag[0]
            bag[0]=current
    return bag.pop_back()

func silence()->void:
    for v:AudioStreamPlayer in voices:v.stop()
    levels.fill(0.)
    keys.fill(-1)
    playing=false

func advance_piece()->bool:
    silence()
    gain_now=0.
    gap=0.
    skipping=false
    for i:int in files.size():
        var index:=choose()
        if not decode(FileAccess.get_file_as_bytes(DIR+files[index])):continue
        arrange(files[index].get_basename().to_int())
        current=index
        available=true
        begin()
        return true
    available=false
    return false

func skip()->void:
    if available:skipping=true

# The audio clock is independent of farm time. Let the last notes die,
# then give the birds a short solo. A deliberate skip fades more quickly.
func tick(dt:float,target:float)->void:
    if not available or dt<=0.:return
    if skipping:
        gain_now=move_toward(gain_now,0.,dt*3.)
        if gain_now<=.0001:
            advance_piece()
            return
    elif not playing:
        gap+=dt
        if gap>=4.:advance_piece()
        return
    else:gain_now=lerpf(gain_now,target,1.-exp(-dt*4.4))
    mix(dt,gain_now)
