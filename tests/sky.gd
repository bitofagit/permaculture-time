extends "res://tests/optics.gd"

func scene(minute:int,spot:Vector2,yaw:float,pitch:float,first:bool=true) -> void:
    game.travel(spot)
    game.cam.first=first
    game.cam.yaw=yaw
    game.cam.pitch=pitch
    game.state.minute=minute
    game.clock.remainder=0.

func _ready() -> void:
    var w:=game.weather
    var clock:=game.clock
    if "--demonstrate" in OS.get_cmdline_user_args():
        await day_trip()
        game.finish(2 if failed else 0)
        return
    await frames(32)
    test(game.state.minute==game.state.START and clock.speed()==1 and clock.seconds()==1,"real-time start and display")
    clock.paused=true
    await photo("arrival")
    key(KEY_F,true)
    test(clock.speed()==2880,"Shift + F from real time selects fast forward")
    await photo("fast")
    key(KEY_F)
    test(clock.speed()==1 and clock.paused,"F returns to real time without unpausing")
    key(KEY_ESCAPE)
    game.hud.menu="Time"
    await photo("guide")
    key(KEY_ESCAPE)
    game.hud.clean=true
    scene(460,V.SPAWN,0.,.115)
    await photo("morning",24)
    scene(740,Vector2(1,12),.46,.09)
    await photo("noon")
    test(not w.moon.visible and w.sun.visible,"sun alone at midday")
    scene(1052,Vector2(3,9),-1.23,.13)
    await photo("sunset")
    scene(1126,V.SPAWN,0.,.12)
    await photo("dusk")
    scene(1440,V.SPAWN,0.,.12)
    await photo("moon")
    test(game.grove.lanterns.level>.99,"lanterns light the approach at night")
    test(w.moon.visible and w.moon.shadow_enabled and not w.sun.visible,"moon takes over at night")
    test(w.environment.ambient_light_energy>=.45,"starlight in the shadows")
    game.hud.clean=false
    scene(1440,V.SPAWN,0.,-.33,false)
    await photo("nightwalk",24)
    game.hud.clean=true
    scene(1440,Vector2(1,12),.46,.09)
    await photo("house")
    scene(1440,Vector2(-1,23),.44,-.08)
    await photo("nightyard")
    scene(363,Vector2(-3,9),-1.5,.06)
    await photo("dawn")
    scene(1440,V.SPAWN,0.,.12)
    game.state.tick_rain=315
    await photo("stormnight",24)
    game.state.tick_rain=0
    await frames(40)
    game.command("quality")
    await photo("low")
    test(w.moon.visible and not w.quality,"moon with light graphics")
    game.command("quality")
    scene(1400,V.BARN+Vector2(0,8),.02,.135)
    await photo("door")
    scene(1025,Vector2(1,12),1.17,.12)
    await photo("gold")
    scene(1250,Vector2(-4,5),-.92,.09)
    await photo("rise")
    scene(1440,Vector2(-.2,21.1),.63,.09)
    await photo("wellnight")
    scene(1440,Vector2(1,12),.46,.17)
    await photo("pasture")
    scene(1440,V.BARN,PI,.0)
    await photo("indoors")
    print("CHECK ",count," sky and clock checks")
    game.finish(2 if failed else 0)

# Show the real farm clock in both directions through the speed selector.
# Only the camera locations are staged. Water and shadows run in the game.
func day_trip() -> void:
    var c:=game.cam
    var clock:=game.clock
    for frame:int in 955:
        if frame<132:
            c.pitch=lerpf(-.33,-.135,smoothstep(18.,130.,frame))
        if frame==132:key(KEY_F,true)
        if frame==198:game.hud.clean=true
        if frame==296:
            game.travel(Vector2(1,12))
            c.first=true
        if frame>=296 and frame<518:
            c.yaw=lerpf(.42,1.32,smoothstep(296.,514.,frame))
            c.pitch=.12
        if frame==518:game.travel(Vector2(-4,5))
        if frame>=518 and frame<631:
            c.yaw=lerpf(-1.14,-.76,smoothstep(518.,631.,frame))
            c.pitch=.09
        if frame==631:game.travel(Vector2(1,12))
        if frame>=631 and frame<808:
            c.yaw=lerpf(.28,.46,smoothstep(631.,776.,frame))
            c.pitch=lerpf(.11,.17,smoothstep(631.,776.,frame))
        if frame==745:
            test(game.state.minute==1440 and game.state.water.balance_error()==0,"full working day to midnight")
            key(KEY_F)
            game.hud.clean=false
        if frame==808:
            game.hud.clean=true
            game.travel(V.SPAWN)
        if frame>=808:
            c.yaw=0.
            c.pitch=lerpf(.025,.18,smoothstep(808.,936.,frame))
        if frame%90==0:print("DEMO ",frame," ",clock.stamp()," ",clock.speed())
        await frames(1)
    test(clock.speed()==1,"ends back at real time")
