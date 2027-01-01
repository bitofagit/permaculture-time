class_name Soundscape
extends Node
var players:Dictionary[String,AudioStreamPlayer]={}
var rill:=AudioStreamPlayer3D.new()
var muted:=false
var hush:=0.
# These levels belong only to footsteps. Dropping the old -14 dB by 14 dB
# leaves about a fifth of the signal amplitude, without dimming the birds.
enum StepLevel { SOFT, FAINT, OFF }
const STEP_NAMES:Array[String]=["Soft","Faint","Off"]
var step_level:=StepLevel.SOFT
var next_step:=.0
var boot_takes:Array[AudioStreamWAV]=[]
var boot_index:=0
var original_boot:AudioStream
var rain_trim:=0.
var rain_source:="built-in"

# Sum the score after the room effects. A single mute then catches the
# reverb tail, seasonal cues and personal MIDI without silencing the beck.
const MIX_GROUPS:Array[String]=["music","birds","water","effects"]
var mix_levels:Dictionary[String,int]={"music":4,"birds":4,"water":4,"effects":4}
var mix_buses:Dictionary[String,StringName]={}
var rain_level:=0
# The six faders use linear percentages. Keep old stepped values in the
# preferences file as a fallback for players switching between editions.
var last_audible:Dictionary[String,int]={}
var mix_percent:Dictionary[String,int]={"music":100,"birds":100,"water":100,"effects":100,"rain":100,"steps":100}
const LEGACY_PERCENTS:Array[int]=[100,40,0]

func make_mix()->void:
    if not mix_buses.is_empty():return
    for group:String in MIX_GROUPS:
        var index:=AudioServer.bus_count
        AudioServer.add_bus()
        AudioServer.set_bus_name(index,"Farm "+group+" "+str(get_instance_id()))
        AudioServer.set_bus_send(index,&"Master")
        mix_buses[group]=AudioServer.get_bus_name(index)
        apply_level(group)

func _exit_tree()->void:
    for bus:StringName in mix_buses.values():
        var index:=AudioServer.get_bus_index(bus)
        if index>0:AudioServer.remove_bus(index)
    mix_buses.clear()

func output_for(id:String)->StringName:
    if id in CUES or id in ["beck","turning","pulse"]:return mix_buses["music"]
    if id=="larks" or id.begins_with("smallbird_"):return mix_buses["birds"]
    # Rain and footsteps have independent controls, even with effects off.
    if id in ["shower","boot"]:return &"Master"
    return mix_buses["effects"]

func apply_level(group:String)->void:
    if not mix_buses.has(group):return
    var index:=AudioServer.get_bus_index(mix_buses[group])
    if index<1:return
    var amount:=mix_percent[group]
    AudioServer.set_bus_volume_db(index,linear_to_db(maxi(1,amount)*.01))
    AudioServer.set_bus_mute(index,amount==0)

func percent(group:String)->int:
    return mix_percent.get(group,0)

static func legacy_level(group:String,amount:int)->int:
    if group in MIX_GROUPS:return maxi(1,roundi(amount*.04)) if amount else 0
    return 2 if amount==0 else (1 if amount<70 else 0)

# Apply on every movement, then commit once on release. A nonzero fader
# always has a nonzero counterpart in the old five-position mixer.
func set_percent(group:String,value:int,save:bool=true)->void:
    if not mix_percent.has(group):return
    var amount:=clampi(value,0,100)
    mix_percent[group]=amount
    if amount>0 and save:last_audible[group]=amount
    var preset:=legacy_level(group,amount)
    if group in MIX_GROUPS:
        mix_levels[group]=preset
        apply_level(group)
    elif group=="rain":
        rain_level=preset
        apply_rain()
    else:
        step_level=preset as StepLevel
        apply_steps()
    if save:save_preferences()

func save_mix()->void:
    for group:String in mix_percent:
        if mix_percent[group]>0:last_audible[group]=mix_percent[group]
    save_preferences()

func toggle_channel(group:String)->void:
    if not mix_percent.has(group):return
    if mix_percent[group]>0:
        last_audible[group]=mix_percent[group]
        set_percent(group,0)
    else:
        set_percent(group,last_audible[group] if last_audible.has(group) else 100)

func set_level(group:String,level:int)->void:
    if group in ["rain","steps"]:
        set_percent(group,LEGACY_PERCENTS[clampi(level,0,2)])
    else:set_percent(group,clampi(level,0,4)*25)

func reset_mix()->void:
    for group:String in mix_percent:set_percent(group,100,false)
    save_mix()

# The old Faint setting was exactly -8 dB (roughly 40%).
static func ambient_trim(amount:int)->float:
    if amount==40:return -8.
    return linear_to_db(amount*.01) if amount>0 else 0.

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
    player.bus=output_for(id)
    player.stream=sound
    add_child(player)
    players[id]=player
    player.volume_db=-55. if repeating else -12.
    if repeating and DisplayServer.get_name()!="headless":player.play()

func setup(folder:String) -> void:
    set_process(false) # The timber mix only ticks while a cut or its tail is audible.
    var moving:=preload("res://audio/beckwater.wav") as AudioStreamWAV
    moving.loop_mode=AudioStreamWAV.LOOP_FORWARD
    moving.loop_end=roundi(moving.get_length()*moving.mix_rate)
    make_mix()
    rill.bus=mix_buses["water"]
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
    apply_rain()
    for id:String in ["larks","beck","turning"]:add_sound(id,true)
    for id:String in CUES+["pulse","brass","stake","bloom","leaf","boot","trot0","trot1","supper"]:add_sound(id,false)

    original_boot=players["boot"].stream
    apply_steps()

## Optional recordings replace the single boot sound. Load once when entering
## the game, then rotate through the takes without reading files during a walk.
func load_steps() -> void:
    boot_takes.clear()
    boot_index=0
    takes.erase("boot_step")
    for path:String in find_takes("boot_step"):
        var clip:=AudioStreamWAV.load_from_file(path)
        if not clip or clip.get_length()<.025 or clip.get_length()>.60:continue
        clip.loop_mode=AudioStreamWAV.LOOP_DISABLED
        boot_takes.append(clip)
    if boot_takes.is_empty():players["boot"].stream=original_boot

func apply_steps() -> void:
    if not players.has("boot"):return
    var boot:=players["boot"]
    if step_level==StepLevel.OFF:boot.stop()
    boot.volume_db=-28.+ambient_trim(mix_percent["steps"])

func cycle_steps() -> void:
    set_level("steps",(step_level+1)%STEP_NAMES.size())

## Accumulate actual walking distance. A frozen menu or airborne farmer
## should never build up a footstep to play when the player returns.
func footsteps(dt:float,pace:float) -> void:
    if pace<=.45 or dt<=0. or step_level==StepLevel.OFF or muted:return
    next_step-=dt*pace
    if next_step>=0.:return
    next_step=1.36
    var boot:=players["boot"]
    if boot_takes.is_empty():
        boot.pitch_scale=randf_range(.96,1.02)
    else:
        boot.stream=boot_takes[boot_index]
        boot_index=(boot_index+1)%boot_takes.size()
        boot.pitch_scale=1.
    play("boot")

func play(id:String) -> void:
    if DisplayServer.get_name()!="headless":players[id].play()

func set_rain_level(level:int) -> void:
    set_level("rain",level)

func apply_rain()->void:
    var before:=rain_trim
    rain_trim=ambient_trim(mix_percent["rain"])
    if not players.has("shower"):return
    # Change the current gain immediately. The weather fade can then
    # continue smoothly towards the same target at the new level.
    var shower:=players["shower"]
    if rain_level==2:shower.stream_paused=true
    shower.volume_db+=rain_trim-before
    if rain_level!=2:shower.stream_paused=false

# A listener preference belongs to the device, outside farm snapshots.
# Only interactive sessions opt into writing. Test tools can pass a
# disposable filename and never change the player's listening settings.
var preference_path:=""

func restore_mute(path:String) -> void:
    preference_path=path
    var config:=ConfigFile.new()
    var value:Variant=AudioServer.is_bus_mute(0)
    if FileAccess.file_exists(path) and config.load(path)==OK:
        value=config.get_value("sound","muted",value)
    for group:String in mix_percent:
        var stored:Variant=config.get_value("mix_percent",group,-1)
        var amount:int=stored if stored is int else -1
        var key:="footsteps" if group=="steps" else group
        var saved:Variant=config.get_value("sound",key,-1)
        var legacy:int=saved if saved is int else -1
        var stepped:=group in MIX_GROUPS
        var valid:=legacy>=0 and legacy<=(4 if stepped else 2)
        # An older build can change just a preset and leave our fine
        # values untouched. Honour that change, including music off.
        if amount<0 or amount>100 or (valid and legacy!=legacy_level(group,amount)):
            amount=100
            if valid:amount=legacy*25 if stepped else LEGACY_PERCENTS[legacy]
        set_percent(group,amount,false)
        var previous:Variant=config.get_value("last_audible",group,100)
        var resume:int=previous if previous is int and previous>=1 and previous<=100 else 100
        last_audible[group]=amount if amount>0 else resume
    muted=value if value is bool else AudioServer.is_bus_mute(0)
    AudioServer.set_bus_mute(0,muted)

func mute() -> void:
    muted=!muted
    AudioServer.set_bus_mute(0,muted)
    if muted:silence_timber()
    save_preferences()

func save_preferences() -> void:
    if preference_path.is_empty():return
    var config:=ConfigFile.new()
    if FileAccess.file_exists(preference_path):config.load(preference_path)
    for group:String in mix_percent:
        config.set_value("mix_percent",group,mix_percent[group])
        if last_audible.has(group):config.set_value("last_audible",group,last_audible[group])
    for group:String in MIX_GROUPS:config.set_value("sound",group,mix_levels[group])
    config.set_value("sound","rain",rain_level)
    config.set_value("sound","muted",muted)
    config.set_value("sound","footsteps",int(step_level))
    if config.save(preference_path)!=OK:
        push_warning("Sound changed for this session. Unable to save the sound preferences.")

func sync(dt:float,rain:float,aerial:float,pace:float,rate:int,menu:bool,sheltered:bool,dusk:float) -> void:
    var dim:float=-9. if menu else 0.
    var damp:=aerial*5.
    fade("larks",-14.-rain*19.-damp+dim-32.*dusk,dt)
    var drops:=clampf(rain,0.,1.)
    var cover:=6. if sheltered else 0.
    fade("shower",linear_to_db(.0001+drops*.39)-damp-cover+dim+rain_trim,dt,.98)
    fade("beck",-13.-hush-15.*pulse_mix-duck_music-timber_duck-rain*4.+dim,dt)
    players["beck"].pitch_scale=lerpf(players["beck"].pitch_scale,1.+.15*log(float(rate))/log(2.),minf(1.,dt*2.))
    if not menu and aerial<.5:footsteps(dt,pace)

# A quiet answering part shares the main loop's beat. Repeated visits
# bring it forward a little, with only a faint trace beyond the timeline.
func time_music(dt:float,visits:int,pinned:bool,menu:bool) -> void:
    players["turning"].pitch_scale=players["beck"].pitch_scale
    var gain:=-57.
    if pinned:gain=-26.+minf(6.,(visits-1)*1.5)
    elif visits>=3:gain=-37.
    fade("turning",gain-hush-15.*pulse_mix-duck_music-timber_duck-(9. if menu else 0.),dt,1.3)

func fade(id:String,db:float,dt:float,speed:float=5.) -> void:
    var player:=players[id]
    player.volume_db=lerpf(player.volume_db,db,1.-exp(-dt*speed))

func flow(dt:float,centre:Vector3,strength:float,aerial:float) -> void:
    if strength>.001:
        if rill.volume_db< -40.:rill.position=centre
        else:rill.position=rill.position.lerp(centre,minf(1.,dt*8.))
    var gain:=linear_to_db(.001+.28*strength*(1.-aerial))
    rill.volume_db=lerpf(rill.volume_db,gain,minf(1.,dt*4.))

# This player uses real seconds. A seek can simulate thousands of dates.
# Let the final one settle before making a single change to the mix.
const S:=preload("res://sim/season.gd")
const CUES:Array[String]=["winter","spring","summer","autumn"]
const GAIN:Array[float]=[-7.,-1.,-12.,-8.]
var month_seen:=-1
var pending_month:=-1
var dwell:=0.
var current_cue:=-1
var cue_time:=0.
var duck_music:=0.
var announced:=-1
var swiftly:=false

func calendar(dt:float,t:int,unstable:bool,fast:bool,paused:bool)->String:
    var m:=S.month(t)
    var q:=S.quarter(t)
    var report:=""
    if month_seen<0:month_seen=m
    if unstable or m!=pending_month:
        dwell=0.
        pending_month=m
        swiftly=unstable or fast
    elif not paused:
        dwell+=dt
        if dwell>=.42 and m!=month_seen:
            var old:=floori(((month_seen+1)%12)/3.)
            month_seen=m
            if old!=q or m==1:
                report=("Late winter" if m==1 else CUES[q].capitalize())+"   •   "+S.TASKS[m]
            if old!=q and announced!=q:
                announced=q
                current_cue=q
                cue_time=0.
                var next:=players[CUES[q]]
                next.volume_db=-60.
                play(CUES[q])
    cue_time+=dt
    var active:=current_cue>=0 and cue_time<24.
    for j:int in CUES.size():
        var id:=CUES[j]
        var on:=active and j==current_cue
        var target:=GAIN[j]-hush-timber_duck+(2. if swiftly else 0.)-(9. if paused else 0.)
        fade(id,target if on else -65.,dt,3.2 if on else 1.8)
        if not on and players[id].volume_db< -56.:players[id].stop()
    var length:float=[11.,17.,21.,23.][maxi(current_cue,0)]
    duck_music=lerpf(duck_music,19. if active and cue_time<length else 0.,1.-exp(-dt*(2. if cue_time<length else .72)))
    return report

var parlour:=preload("res://audio/parlour.gd").new()

func start_parlour()->void:
    # Godot sends to earlier buses. Set these up before the parlour strips.
    make_mix()
    for voice:AudioStreamPlayer in sampler.voices:voice.bus=mix_buses["music"]
    add_child(parlour)
    if parlour.prepare():
        var room:=AudioServer.get_bus_index(parlour.desk.master)
        AudioServer.set_bus_send(room,mix_buses["music"])
        # The old accompaniment is in a fixed key. Leave it silent while
        # the pianist plays. Seasonal cues and local time music can answer.
        players["beck"].stop()
        players["turning"].stop()

func score_tick(dt:float,menu:bool,away:bool)->void:
    var level:=-1.5-hush-timber_duck-(8. if menu else 0.)-(30. if away else 0.)
    parlour.tick(dt,db_to_linear(level-1.8*duck_music-36.*pulse_mix))

var sampler:=preload("res://audio/field_player.gd").new()
var external_score:=false
var last_pin:=false
var pulse_time:=0.
var pulse_mix:=0.

func pulse(dt:float,pinned:bool,menu:bool)->void:
    if parlour.available and not external_score:return
    if pinned and not last_pin:
        if external_score:
            if not sampler.playing:sampler.begin()
        elif not players["pulse"].playing:
            players["pulse"].volume_db=-55.
            play("pulse")
            pulse_time=21.
    last_pin=pinned
    pulse_time=maxf(0.,pulse_time-dt)
    var available:=sampler.playing if external_score else pulse_time>0.
    var on:=pinned and available and not menu and duck_music<3.
    pulse_mix=lerpf(pulse_mix,1. if on else 0.,1.-exp(-dt*1.7))
    if external_score:sampler.mix(dt,pulse_mix*db_to_linear(-timber_duck))
    else:fade("pulse",-4.-timber_duck if on else -62.,dt,1.6)

# Optional player-recorded effects. Discover only requested stems. Misses are
# cached too, so holding the strimmer never polls the disk every frame.
var effects_folder:=""
var takes:Dictionary[String,PackedStringArray]={}
var next_take:Dictionary[String,int]={}
var voices:Dictionary[String,AudioStreamPlayer]={}

## Look for locally recorded variations of one sound effect, numbered 01 to 08. We
## remember the list after the first request, so restart after adding files. See
## docs/RECORDING.md.
func find_takes(id:String)->PackedStringArray:
    if takes.has(id):return takes[id]
    var paths:=PackedStringArray()
    if not effects_folder.is_empty() and id.is_valid_ascii_identifier():
        for n:int in range(1,9):
            var file:=effects_folder.path_join("%s_%02d.wav"%[id,n])
            if not FileAccess.file_exists(file):continue
            var input:=FileAccess.open(file,FileAccess.READ)
            if input and input.get_length()>44 and input.get_length()<=8388608:
                paths.append(file)
    takes[id]=paths
    return paths

## Play the next available take, wrapping round to the first. When the clip finishes,
## remove its player so another sound can use the slot.
func play_take(id:String)->void:
    if id=="chainsaw_cut_wood" and timber_active.has(id):return
    var files:=find_takes(id)
    if files.is_empty() or muted or DisplayServer.get_name()=="headless":return
    var slot:="handler" if id.begins_with("handler_") else id
    if voices.has(slot) or voices.size()>=5:return
    var index:int=next_take.get(id,0)
    next_take[id]=(index+1)%files.size()
    var clip:=AudioStreamWAV.load_from_file(files[index])
    if not clip:return
    clip.loop_mode=AudioStreamWAV.LOOP_DISABLED
    var voice:=AudioStreamPlayer.new()
    voice.bus=output_for(id)
    voice.stream=clip
    voice.volume_db=-10.
    voices[slot]=voice
    add_child(voice)
    voice.finished.connect(func()->void:
        voices.erase(slot)
        voice.queue_free())
    voice.play()

# Tree sounds are tied to motion, not a fixed recording of the entire fall.
# A shorter limb can land while the crown of a full tree would still be moving.
# Keep one reusable channel per stem and let main.finish() stop it with the rest.
const TIMBER_DB:Dictionary[String,float]={
    "chainsaw_cut_wood":-14.5, "chainsaw_limb":-15.,
    "tree_strain":-11.5, "limb_snap":-9., "limb_rush":-16.,
    "limb_land":-8., "trunk_crack":-7.5, "trunk_rush":-15.,
    "trunk_land":-6.5, "twig_settle":-15.
}
var timber_active:Dictionary[String,AudioStreamPlayer]={}
var timber_fading:Dictionary[String,bool]={}
var timber_duck:=0.
var timber_hold:=0.

func timber_take(id:String)->AudioStreamWAV:
    var files:=find_takes(id)
    if files.is_empty():return null
    var index:int=next_take.get(id,0)
    for attempt:int in files.size():
        var clip:=AudioStreamWAV.load_from_file(files[index])
        index=(index+1)%files.size()
        if clip and clip.get_length()>.01:
            clip.loop_mode=AudioStreamWAV.LOOP_DISABLED
            next_take[id]=index
            return clip
    return null

func fade_timber(id:String)->void:
    if timber_active.has(id):timber_fading[id]=true

func silence_timber()->void:
    for channel:AudioStreamPlayer in timber_active.values():
        channel.stop()
        channel.stream=null
    timber_active.clear()
    timber_fading.clear()
    timber_duck=0.
    timber_hold=0.
    set_process(false)

func timber(id:String)->void:
    if id=="cancel":
        fade_timber("chainsaw_cut_wood")
        fade_timber("chainsaw_limb")
        fade_timber("tree_strain")
        timber_hold=minf(timber_hold,.04)
        return
    if muted or DisplayServer.get_name()=="headless" or not TIMBER_DB.has(id):return
    if timber_active.has(id) and not timber_fading.has(id):return
    if id=="chainsaw_cut_wood" and voices.has(id):return
    match id:
        "trunk_crack","limb_snap":
            fade_timber("chainsaw_cut_wood")
            fade_timber("chainsaw_limb")
            fade_timber("tree_strain")
        "trunk_land":fade_timber("trunk_rush")
        "limb_land":fade_timber("limb_rush")
    var take:=timber_take(id)
    # Honour recording names from earlier editions as second choices.
    if not take and id=="tree_strain":take=timber_take("branch_creak")
    if not take and id=="chainsaw_limb":take=timber_take("chainsaw_cut_wood")
    var clip:AudioStream=take
    if not clip:clip=load("res://audio/timber/"+id+".wav") as AudioStream
    if not clip:return
    if not players.has(id):
        players[id]=AudioStreamPlayer.new()
        players[id].bus=mix_buses["effects"]
        add_child(players[id])
    var channel:=players[id]
    channel.stop()
    channel.stream=clip
    channel.volume_db=minf(-10.,TIMBER_DB[id]) if take else TIMBER_DB[id]
    channel.pitch_scale=1. if take else randf_range(.954,1.043)
    timber_fading.erase(id)
    timber_active[id]=channel
    timber_hold=maxf(timber_hold,.78 if id!="twig_settle" else .32)
    set_process(true)
    channel.play()

func _process(dt:float)->void:
    if muted:
        silence_timber()
        return
    for id:String in timber_active.keys():
        var channel:=timber_active[id]
        if timber_fading.has(id):
            channel.volume_db-=dt*865.
            if channel.volume_db< -58.:channel.stop()
        if not channel.playing:
            channel.stream=null
            timber_active.erase(id)
            timber_fading.erase(id)
    # Decibels are relative to the existing menu, time and seasonal mixes.
    # The score keeps its place and comes back behind the falling twigs.
    timber_hold=maxf(0.,timber_hold-dt)
    var focused:=timber_hold>0. or timber_active.has("trunk_rush") or timber_active.has("limb_rush")
    timber_duck=move_toward(timber_duck,9. if focused else 0.,dt*(110. if focused else 10.))
    if timber_active.is_empty() and timber_duck==0.:set_process(false)
