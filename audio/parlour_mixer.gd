extends RefCounted
## A private submix. Only the score passes here. Leave birds, tools, cues,
## garden.mid and the player's master mute on their existing paths.
const PARTS:=["piano","bass","strings","reed","bells","chip"]
const PAN:=[-.055,.0,-.26,.24,.32,-.22]
const FADERS:Array[float]=[-1.3,-7.5,-11.8,-12.4,-11.5,-18.]
const CUTOFF:=[32.,32.,115.,155.,220.,250.]
const SETTINGS:="user://parlour-mix.cfg"
var buses:Array[StringName]=[]
var settings:=ConfigFile.new()
var local_enabled:=true
var sections:Array[StringName]=[]
var master:StringName

func knob(key:String,initial:float,low:float,high:float)->float:
    var raw:Variant=settings.get_value("mix",key,initial)
    if raw is float or raw is int:
        var value:float=raw
        if is_finite(value):return clampf(value,low,high)
    return initial

func add_strip(label:String,send:StringName,db:float)->int:
    var index:=AudioServer.bus_count
    AudioServer.add_bus()
    AudioServer.set_bus_name(index,"Parlour "+label+" "+str(get_instance_id()))
    buses.append(AudioServer.get_bus_name(index))
    AudioServer.set_bus_send(index,send)
    AudioServer.set_bus_volume_db(index,db)
    if db<=-60.:AudioServer.set_bus_mute(index,true)
    return index

func prepare()->void:
    if FileAccess.file_exists(SETTINGS) and settings.load(SETTINGS)!=OK:settings.clear()
    local_enabled=is_same(settings.get_value("mix","local_samples",true),true)
    var main:=add_strip("room",&"Master",knob("master_db",2.,-60.,3.))
    master=buses[0]
    var room:=AudioEffectReverb.new()
    room.room_size=.57
    room.predelay_msec=21.
    room.damping=.65
    room.dry=1.
    room.wet=knob("room",.135,0.,.38)
    AudioServer.add_bus_effect(main,room)
    var glue:=AudioEffectCompressor.new()
    glue.threshold=-17.
    glue.ratio=2.25
    glue.attack_us=12000.
    glue.release_ms=240.
    glue.gain=0.
    AudioServer.add_bus_effect(main,glue)
    var ceiling:=AudioEffectHardLimiter.new()
    ceiling.ceiling_db=-4.
    AudioServer.add_bus_effect(main,ceiling)
    for i:int in PARTS.size():
        var label:String=PARTS[i]
        var bus:=add_strip(label,master,knob(label+"_db",FADERS[i],-60.,0.))
        sections.append(buses[-1])
        var cut:=AudioEffectHighPassFilter.new()
        cut.cutoff_hz=CUTOFF[i]
        cut.resonance=.5
        AudioServer.add_bus_effect(bus,cut)
        var panner:=AudioEffectPanner.new()
        panner.pan=PAN[i]
        AudioServer.add_bus_effect(bus,panner)
        if i==5:
            var soften:=AudioEffectLowPassFilter.new()
            soften.cutoff_hz=3900.
            soften.resonance=.45
            AudioServer.add_bus_effect(bus,soften)

func close()->void:
    buses.reverse()
    for bus:StringName in buses:
        var i:=AudioServer.get_bus_index(bus)
        if i>0:AudioServer.remove_bus(i)
    sections.clear()
    buses.clear()
