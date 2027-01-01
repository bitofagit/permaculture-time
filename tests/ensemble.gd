extends SceneTree
## Run with --headless --script res://tests/ensemble.gd. Measure inside
## Godot, after EQ, pan, compressor and limiter. No microphone required.
const Player=preload("res://audio/parlour.gd")
var player:=Player.new()
var peak:=0.
var channels:=PackedFloat32Array()
var balance:=0.
var energy:=0.
var frames:=0
var meters:Array[AudioEffectCapture]=[]
var bad:=false

func _initialize()->void:
    run.call_deferred()

func verify(ok:bool,msg:String)->void:
    if not ok:
        bad=true
        push_error(msg)

func read_meters()->void:
    for i:int in meters.size():
        var meter:=meters[i]
        var n:=meter.get_frames_available()
        if n==0:continue
        for stereo:Vector2 in meter.get_buffer(n):
            var value:=maxf(absf(stereo.x),absf(stereo.y))
            if i==0:
                peak=maxf(peak,value)
                energy+=stereo.length_squared()*.5
                balance+=absf(stereo.x-stereo.y)
                frames+=1
            else:
                channels[i-1]=maxf(channels[i-1],value)

func run()->void:
    var count:=AudioServer.bus_count
    root.add_child(player)
    if not player.prepare():
        push_error("No score available")
        quit(1)
        return
    if "--stock" in OS.get_cmdline_user_args():
        for voice:String in player.EXTRA:
            for root_note:int in player.EXTRA[voice]:
                player.bank.erase(voice+str(root_note))
    verify(player.voices.size()==36 and player.desk.buses.size()==7,"Missing mixer strips or voice pools")
    for name_id:StringName in player.desk.buses:
        var meter:=AudioEffectCapture.new()
        meter.buffer_length=.25
        meters.append(meter)
        AudioServer.add_bus_effect(AudioServer.get_bus_index(name_id),meter)
    channels.resize(6)
    # Exercise several orchestration styles at musical passages in the
    # shipped scores, including rapid notes, long harmony and a busy rag.
    for piece:String in ["1778.mid","23.mid","1777.mid","743.mid","1014.mid","931.mid"]:
        player.silence()
        var idx:=player.files.find(piece)
        if idx<0:
            verify(false,piece+" missing")
            continue
        player.bag.assign([idx])
        verify(player.advance_piece() and player.current==idx,"Cannot advance to "+piece)
        var first:=0
        for i:int in player.parts.size():
            if player.parts[i]&32:
                first=i
                break
        player.elapsed=player.times[first]
        player.cursor=first
        for frame:int in 70:
            player.tick(1./60.,.85)
            await create_timer(.016).timeout
            read_meters()
    player.silence()
    for v:AudioStreamPlayer in player.voices:verify(not v.playing,"Voice leaked after stop")
    print("ENSEMBLE peaks=",channels," frames=",frames," output=",peak," rms=",sqrt(energy/maxi(1,frames)))
    for level:float in channels:verify(level>.0001,"Inaudible strip")
    verify(peak>.01 and peak<.67 and balance>1.,"Post-mix stereo or peak check")
    # Let the audio thread retire stopped sample playbacks before teardown.
    await create_timer(.35).timeout
    meters.clear()
    player.queue_free()
    await create_timer(.20).timeout
    verify(AudioServer.bus_count==count,"Leaked mixer buses")
    print("ENSEMBLE ", "FAIL" if bad else "PASS")
    quit(int(bad))
