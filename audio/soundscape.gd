class_name Soundscape
extends Node
var players:Dictionary[String,AudioStreamPlayer]={}
var rill:=AudioStreamPlayer3D.new()
var muted:=false
var next_step:=.0
var rain_trim:=0.
var rain_source:="built-in"

func add_sound(id:String, repeating:bool, replacement:AudioStream=null) -> void:
    var player:=AudioStreamPlayer.new()
    var sound:=replacement if replacement else load("res://audio/"+id+".wav") as AudioStream
    if repeating:
        if sound is AudioStreamWAV:
            (sound as AudioStreamWAV).loop_begin=0
            (sound as AudioStreamWAV).loop_end=roundi(sound.get_length()*(sound as AudioStreamWAV).mix_rate)
            (sound as AudioStreamWAV).loop_mode=AudioStreamWAV.LOOP_FORWARD
        elif sound is AudioStreamOggVorbis:
            (sound as AudioStreamOggVorbis).loop=true
    player.stream=sound
    add_child(player)
    players[id]=player
    player.volume_db=-55. if repeating else -12.
    if repeating and DisplayServer.get_name()!="headless":player.play()

func setup(folder:String) -> void:
    var moving:=preload("res://audio/beckwater.wav") as AudioStreamWAV
    moving.loop_mode=AudioStreamWAV.LOOP_FORWARD
    moving.loop_end=roundi(moving.get_length()*moving.mix_rate)
    rill.stream=moving
    rill.volume_db=-60.
    rill.unit_size=6.
    rill.max_distance=24.
    add_child(rill)
    if DisplayServer.get_name()!="headless":rill.play()
    var replacement:AudioStream
    for file:String in ["rain.ogg","rain.wav"]:
        var path:=folder.path_join(file)
        if not FileAccess.file_exists(path):continue
        if file.ends_with("ogg"):replacement=AudioStreamOggVorbis.load_from_file(path)
        else:replacement=AudioStreamWAV.load_from_file(path)
        if replacement and replacement.get_length()>.05:
            rain_source=path
            break
        replacement=null
    print("Rain asset: ",rain_source)
    add_sound("shower",true,replacement)
    for id:String in ["larks","beck","turning"]:add_sound(id,true)
    for id:String in ["brass","stake","bloom","leaf","boot","trot0","trot1","supper"]:add_sound(id,false)

func play(id:String) -> void:
    if DisplayServer.get_name()!="headless":players[id].play()

func set_rain_level(level:int) -> void:
    rain_trim=-8. if level==1 else 0.
    players["shower"].stream_paused=level==2

func mute() -> void:
    muted=!muted
    AudioServer.set_bus_mute(0,muted)

func sync(dt:float,rain:float,aerial:float,pace:float,rate:int,menu:bool,sheltered:bool,dusk:float) -> void:
    var dim:float=-9. if menu else 0.
    var damp:=aerial*5.
    fade("larks",-14.-rain*19.-damp+dim-32.*dusk,dt)
    var drops:=clampf(rain,0.,1.)
    var cover:=6. if sheltered else 0.
    fade("shower",linear_to_db(.0001+drops*.39)-damp-cover+dim+rain_trim,dt,.98)
    fade("beck",-13.-rain*4.+dim,dt)
    players["beck"].pitch_scale=lerpf(players["beck"].pitch_scale,1.+.15*log(float(rate))/log(2.),minf(1.,dt*2.))
    next_step-=dt*pace
    if pace>.45 and next_step<0. and not menu:
        next_step=1.36
        players["boot"].volume_db=-14.
        players["boot"].pitch_scale=.94+.16*randf()
        play("boot")

# A quiet answering part shares the main loop's beat. Repeated visits
# bring it forward a little, with only a faint trace beyond the timeline.
func time_music(dt:float,visits:int,pinned:bool,menu:bool) -> void:
    players["turning"].pitch_scale=players["beck"].pitch_scale
    var gain:=-57.
    if pinned:gain=-26.+minf(6.,(visits-1)*1.5)
    elif visits>=3:gain=-37.
    fade("turning",gain-(9. if menu else 0.),dt,1.3)

func fade(id:String,db:float,dt:float,speed:float=5.) -> void:
    var player:=players[id]
    player.volume_db=lerpf(player.volume_db,db,1.-exp(-dt*speed))

func flow(dt:float,centre:Vector3,strength:float,aerial:float) -> void:
    if strength>.001:
        if rill.volume_db< -40.:rill.position=centre
        else:rill.position=rill.position.lerp(centre,minf(1.,dt*8.))
    var gain:=linear_to_db(.001+.28*strength*(1.-aerial))
    rill.volume_db=lerpf(rill.volume_db,gain,minf(1.,dt*4.))
