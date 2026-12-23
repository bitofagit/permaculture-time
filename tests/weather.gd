extends "res://tests/pin.gd"
const Outlook:=preload("res://sim/outlook.gd")
const DAY:=1440
var demo:=false

func scene_at(label:String,hold:int,steps:int=8) -> void:
    if demo:
        cue(label)
        await frames(hold)
    else:await photo(label,steps)

func day_at(day:int,minute:int) -> void:
    var s:=game.state
    var weather_step:=Outlook.new()
    while s.day()<day:
        s.minute=(s.day()+1)*DAY
        weather_step.soil_day(s)
    s.minute=day*DAY+minute
    s.tick_rain=s.shower_at(s.minute)
    game.changed=true
    game.present(0.)
    print("AIR ",game.clock.stamp()," ",s.air().season," ",s.air().temp," ",s.air().description(s.rain())," pack ",s.water.snow," ",s.air().speed," km/h")

func _ready() -> void:
    recording=true
    demo="--demonstrate" in OS.get_cmdline_user_args()
    var s:=game.state
    var h:=game.hud
    var t:=game.clock
    var c:=game.cam
    var w:=game.weather
    var vista:=Vector2(-1.2,26.6)
    aim(vista,Vector2(2,10),-.16)
    await frames(11)
    await scene_at("autumn",80)
    test(s.air().season=="Autumn" and w.tints.x>0.,"autumn foliage")
    var sky:=s.air()
    control(true)
    click("forecast")
    control(false)
    var save:=s.snapshot()
    await scene_at("outlook",107)
    test(h.menu=="Forecast" and save==s.snapshot(),"weather outlook leaves clock and farm alone")
    click("close")
    day_at(0,597)
    await scene_at("shower",73,28)
    test(w.drops.emitting and not w.flakes.emitting,"first rain")
    aim(Vector2(1,16),Vector2(-10,-6),-.12)
    day_at(94,810)
    h.clean=true
    await scene_at("white",110,32)
    h.clean=false
    test(w.cover>.85 and w.flakes.emitting and s.air().season=="Winter","winter snow on the fell")
    aim(vista,Vector2(2,10),-.16)
    await scene_at("winter",83,30)
    key(KEY_F3)
    await scene_at("frost",107)
    test(h.menu=="Forecast","F3 opens outlook")
    key(KEY_ESCAPE)
    day_at(120,540)
    await scene_at("thaw",76,13)
    day_at(195,730)
    await scene_at("springtime",90,25)
    test(w.tints.z>.7 and w.cover==0.,"spring colour and thaw")
    day_at(270,1060)
    await scene_at("summertime",85,24)
    test(s.air().season=="Summer" and sky.day_length<s.air().day_length,"long summer evenings")
    # Staged specimens for checking the planted meshes, not the turntable.
    var bed:=Vector2(11.,18.)
    day_at(270,762)
    for k:int in 5:
        s.grow(8 if k%2==0 else 27,bed+Vector2(k-2,0),5,true)
    aim(bed+Vector2(0,2.12),bed,-.37)
    await frames(4)
    var origin:=game.crops.models[0].position
    var phase:=game.motion.weather
    var exposed:=0.
    var sheltered:=1.
    for model:Node3D in game.crops.models:
        var sample:MeshInstance3D=model.get_child(0) as MeshInstance3D
        if not sample:continue
        var local:float=sample.get_instance_shader_parameter("exposure")
        exposed=maxf(exposed,local)
        sheltered=minf(sheltered,local)
    test(exposed>sheltered and sheltered>0.,"plant meshes carry their own wind exposure")
    h.clean=true
    await scene_at("gust",130,39)
    h.clean=false
    test(game.crops.models[0].position==origin and game.motion.weather>phase and w.breeze.length()>.01,"moving wind with rooted crops")
    t.paused=true
    phase=game.motion.weather
    await frames(3)
    test(phase==game.motion.weather,"pause holds the wind")
    s.experience[1]=3
    aim(Vector2(10,15),Vector2(10,10),-.35)
    key(KEY_P)
    await frames(48)
    c.focus=Vector2(10,11)
    c.altitude=9.
    c.angle=.92
    await frames(4)
    click("tool1")
    var pt:=h.size*.5
    for j:int in 3:
        var pixel:=pt+Vector2(94*j,0)
        s.note(V.cell(c.pick(pixel,s)),3)
        mouse(pixel,true)
        mouse(pixel,false)
    await scene_at("brush",65)
    var before:=s.finished
    test(s.orders.size()==3,"three separate spade jobs")
    click("play")
    await scene_at("spade",100,60)
    await scene_at("row",160,162)
    test(s.finished==before+3 and s.orders.is_empty(),"complete the row in Ponder at 1x")
    await scene_at("dug",54)
    if demo:cue("end")
    print("CHECK ",count," weather and work checks")
    game.finish(2 if failed else 0)
