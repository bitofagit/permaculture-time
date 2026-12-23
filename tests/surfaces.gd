extends "res://tests/optics.gd"
const Steps:=preload("res://sim/footholds.gd")

func _ready() -> void:
    var cam:=game.cam
    var feet:=Steps.NONE
    var w:=game.state
    game.clock.paused=true
    game.travel(V.WELL+Vector2(0.,1.32))
    cam.follow_distance=3.7
    cam.pitch=-.45
    for frame:int in 512:
        match frame:
            38,44,99,105,241,246,321,327,435,440:key(KEY_SPACE)
            85:w.tick_rain=100
            127:w.tick_rain=222
            166:
                w.tick_rain=315
                game.test_move=Vector2.RIGHT
            170:game.test_move=Vector2.ZERO
            198:
                var angle:=deg_to_rad(-30.)
                game.travel(V.BUTT+Vector2(sin(angle),cos(angle))*1.08)
                cam.yaw=angle
                cam.pitch=-.39
            353:game.test_move=Vector2.UP
            368:game.test_move=Vector2.ZERO
            399:
                game.travel(V.BUTT+Vector2(0.,1.14))
                cam.pitch=-.42
        if frame>=273 and frame<399:
            cam.yaw=lerpf(deg_to_rad(-30.),PI*.5,smoothstep(273.,316.,frame))
            cam.pitch=-.39-.20*smoothstep(338.,380.,frame)
        if frame==76:test(cam.feet.support==Steps.RIM,"stone rim")
        if frame==140:test(cam.feet.support==Steps.BEAM,"wooden beam")
        if frame==269:test(cam.feet.support==Steps.BUTT and not cam.indoors,"barrel at shed corner")
        if frame==382:test(cam.feet.support==Steps.SHED,"shed roof")
        if frame==478:test(cam.feet.support==Steps.BUTT,"barrel head-on")
        if feet!=cam.feet.support:
            feet=cam.feet.support
            print("LAND ",frame," ",Steps.NAMES[feet]," ",w.player)
        await frames(1)
    game.finish(2 if failed else 0)
