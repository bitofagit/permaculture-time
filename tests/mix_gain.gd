extends SceneTree
## Exercise slider gain and old sound profiles without opening a farm.
const Mix:=preload("res://audio/soundscape.gd")
var checks:=0
var failures:=0

func check(ok:bool,what:String)->void:
    checks+=1
    if not ok:
        failures+=1
        push_error("Mix gain · "+what)

func _initialize()->void:
    run.call_deferred()

func run()->void:
    var path:="user://test-mix-slider-%d-%d.cfg"%[OS.get_process_id(),Time.get_ticks_usec()]
    var cfg:=ConfigFile.new()
    cfg.set_value("sound","music",3)
    cfg.set_value("sound","birds",0)
    cfg.set_value("sound","water",2)
    cfg.set_value("sound","rain",1)
    cfg.set_value("sound","footsteps",1)
    cfg.set_value("sound","muted",false)
    cfg.set_value("extra","untouched",31)
    cfg.set_value("mix_percent","music","invalid")
    cfg.set_value("mix_percent","water",111)
    check(cfg.save(path)==OK,"create disposable legacy profile")
    var s:=Mix.new()
    root.add_child(s)
    s.add_child(s.sampler)
    s.add_child(s.parlour)
    var prior:=AudioServer.is_bus_mute(0)
    s.restore_mute(path)
    s.setup("")
    var connected:=s.mix_percent
    check(s.percent("music")==75 and s.percent("water")==50,"fall back on valid old groups")
    check(s.percent("effects")==100 and s.percent("birds")==0,"missing and muted groups")
    check(s.percent("rain")==40 and s.rain_trim== -8.,"preserve faint rain")
    check(s.percent("steps")==40 and s.players["boot"].volume_db== -36.,"preserve faint footsteps")
    var before:=FileAccess.get_file_as_bytes(path)
    for group:String in s.MIX_GROUPS:
        var bus:=AudioServer.get_bus_index(s.mix_buses[group])
        for i:int in 101:
            s.set_percent(group,i,false)
            check(connected[group]==i and s.percent(group)==i,group+" live HUD")
            check(AudioServer.is_bus_mute(bus)==(i==0),group+" zero only")
            if i>0:check(is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(bus)),.01*i),group+" level")
    s.set_percent("steps",63,false)
    s.set_percent("rain",27,false)
    s.set_percent("music",0,false)
    s.set_percent("water",23,false)
    s.set_percent("birds",1,false)
    s.set_percent("invalid",12,false)
    check(not s.mix_percent.has("invalid"),"ignore unknown channel")
    check(s.mix_levels["birds"]==1 and s.mix_levels["music"]==0,"legacy mute indicator")
    check(is_equal_approx(s.rain_trim,linear_to_db(.27)),"rain gain")
    check(is_equal_approx(s.players["boot"].volume_db,-28.+linear_to_db(.63)),"step gain")
    check(before==FileAccess.get_file_as_bytes(path),"no disk writes during drag")
    var expected:=s.mix_percent.duplicate()
    s.save_mix()
    s.set_percent("steps",-1,false)
    s.set_percent("rain",150,false)
    check(s.step_level==2 and s.rain_trim==0.,"limits")
    s.restore_mute(path)
    check(s.mix_percent==expected and connected==expected,"exact six channel reload")
    s.mute()
    check(s.muted and s.mix_percent==expected,"master mute preserves faders")
    s.mute()
    check(not s.muted and s.mix_percent==expected,"master restore")
    check(cfg.load(path)==OK,"read back preferences")
    var stored:Variant=cfg.get_value("extra","untouched",0)
    var preserved:int=stored if stored is int else -1
    check(preserved==31,"preserve unrelated keys")
    cfg.set_value("sound","water",0)
    cfg.set_value("sound","rain",0)
    check(cfg.save(path)==OK,"change presets in a legacy build")
    s.restore_mute(path)
    check(s.percent("water")==0 and s.percent("rain")==100,"honour later legacy choices")
    check(s.percent("steps")==63 and s.percent("birds")==1,"keep untouched fine values")
    s.set_rain_level(2)
    s.cycle_steps()
    check(s.percent("rain")==0 and s.percent("steps")==0,"legacy controls still drive faders")
    s.reset_mix()
    for group:String in connected:check(connected[group]==100,"reset "+group)
    AudioServer.set_bus_mute(0,prior)
    DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
    s.free()
    print("MIX GAIN ",checks," failures=",failures)
    quit(int(failures>0))
