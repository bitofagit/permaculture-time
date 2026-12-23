extends "res://tests/weather.gd"

func _ready() -> void:
    recording=true
    demo="--demonstrate" in OS.get_cmdline_user_args()
    var s:=game.state
    var w:=game.weather
    var c:=game.cam
    var t:=game.clock
    var tree:=Vector2(-17,6)
    var spot:=Vector2(-6,12)
    game.hud.clean=true
    aim(spot,tree,.13)
    day_at(10,769)
    await scene_at("copper",84,20)
    test(w.tints.x>.90 and s.air().growth.z>.9,"autumn leaves and fruit")
    day_at(94,810)
    await scene_at("bare",84,35)
    test(s.air().growth==Vector4.ZERO and w.cover>.85,"snow, bare branches and dormant flowers")
    var powder:Vector4=game.grove.powder.get_shader_parameter("season")
    test(powder==w.tints,"roofs and wall tops receive settled snow")
    var snow:=s.snapshot()
    day_at(121,760)
    var thaw:=s.snapshot()
    test(w.cover==0. and w.tints.y>.9,"green valley beneath winter fells")
    day_at(210,755)
    await scene_at("flower",82,34)
    test(s.air().growth.y>.9 and w.cover==0. and w.tints.y==0.,"spring blossom and thaw")
    var spring:=s.snapshot()
    day_at(270,872)
    await scene_at("summer_rowan",84,24)
    test(s.air().growth==Vector4(1,0,0,1) and w.tints==Vector4.ZERO,"full summer canopy and meadow without autumn colour")
    var cycle:Vector4=game.climbing_rig.foliage.get_shader_parameter("growth")
    test(cycle==s.air().growth,"rowan receives the current leaf cycle")
    var summer:=s.snapshot()
    key(KEY_B)
    c.focus=Vector2.ZERO
    c.altitude=39.
    c.angle=.22
    c.yaw=0.
    await scene_at("green_hills",111,51)
    s.restore(snow)
    game.changed=true
    game.present(0.)
    await scene_at("snowcap",104,24)
    var hills:Vector4=game.land.fells.get_shader_parameter("season")
    test(hills==w.tints and hills.w>.85,"midwinter pack extends into distant landscape")
    s.restore(thaw)
    game.changed=true
    game.present(0.)
    await scene_at("snowline",96,23)
    hills=game.land.fells.get_shader_parameter("season")
    test(hills.y>.9 and hills.w==0. and w.cover==0.,"winter snowline independent of farm water")
    s.restore(spring)
    game.changed=true
    game.present(0.)
    await scene_at("spring_hills",95,23)
    if demo:cue("end")
    else:
        game.hud.clean=false
        s.restore(summer)
        game.changed=true
        t.paused=true
        await frames(8)
        var here:=s.snapshot()
        key(KEY_T)
        await frames(43)
        t.scrub_to(190.*DAY,true)
        await settle_pin()
        await photo("pin_snow",4)
        test(t.testing and not t.waiting and w.tints.y>.9 and s.air().growth.x==0.,"winter from the year ruler")
        key(KEY_BACKSPACE)
        await settle_pin()
        await photo("pin_summer",4)
        cycle=game.climbing_rig.foliage.get_shader_parameter("growth")
        test(t.at_pin() and s.snapshot()==here and cycle.x==1. and w.tints==Vector4.ZERO,"rewind restores summer and the entire pinned farm")
    print("CHECK ",count," fell checks")
    game.finish(2 if failed else 0)
