extends Node
const Game:=preload("res://main.gd")
const Walk:=preload("res://sim/walk.gd")
@onready var game:=get_parent() as Game

func photo(label:String,count:int=4) -> void:
    for step:int in count:await get_tree().process_frame
    await RenderingServer.frame_post_draw
    var path:=OS.get_environment("SHOT").path_join(label+".png")
    var err:=get_viewport().get_texture().get_image().save_png(path)
    print("PROBE ",label," ",err," ",game.state.player," fps ",Engine.get_frames_per_second())
    if err!=OK:get_tree().quit(3)

func _ready() -> void:
    if "--film" in OS.get_cmdline_user_args():
        await film()
        game.finish()
        return
    await photo("test",15)
    if "--live" in OS.get_cmdline_user_args():
        await performance()
        game.finish()
        return
    if "--tour" in OS.get_cmdline_user_args():
        game.test_move=Vector2.UP
        while game.state.player.y>16. and game.state.elapsed<7.:await get_tree().process_frame
        game.test_move=Vector2.ZERO
        await photo("walk")
        game.action(KEY_V)
        await photo("first")
        game.action(KEY_E)
        game.state.run_time(20.)
        game.cloud=1.
        await photo("rain",14)
        game.action(KEY_G)
        game.cam.focus=Vector2(1,2)
        game.cam.lift=1.
        await photo("sky",10)
        game.state.run_time(27.9)
        game.cloud=0.
        await photo("end",12)
        game.action(KEY_ESCAPE)
        await photo("guide")
    game.finish()

func tick_rate(label:String) -> void:
    var stamps:=PackedFloat64Array()
    var begin:=Time.get_ticks_usec()
    var previous:=begin
    var start:=game.state.water.tick
    while Time.get_ticks_usec()-begin<1800000:
        await get_tree().process_frame
        var now:=Time.get_ticks_usec()
        stamps.append((now-previous)*.001)
        previous=now
    stamps.sort()
    print("FPS ",label," mean %.1f p95 %.2f ms ticks %d"%[1000000.*stamps.size()/(previous-begin),stamps[floori(stamps.size()*.95)],game.state.water.tick-start])

func click(key:Key) -> void:
    if not game.hud.hits.has(key):
        printerr("ERROR Missing HUD action ",key)
        get_tree().quit(1)
        return
    var event:=InputEventMouseButton.new()
    event.pressed=true
    event.button_index=MOUSE_BUTTON_LEFT
    event.position=game.hud.hits[key].get_center()
    game._unhandled_input(event)

func performance() -> void:
    game.test_move=Vector2.UP
    await tick_rate("walk")
    game.test_move=Vector2.ZERO
    game.state.player=Vector2(2.3,.0)
    game.cam.pitch=-.50
    await photo("hollow",14)
    click(KEY_E)
    click(KEY_G)
    game.action(KEY_F)
    for frame:int in 55:await get_tree().process_frame
    await tick_rate("rain overhead 4x")
    await photo("overhead")
    click(KEY_G)
    for frame:int in 55:await get_tree().process_frame
    await tick_rate("rain on foot 4x")
    await photo("pools")
    game.action(KEY_F)
    while game.state.phase==Walk.Phase.RAIN:await get_tree().process_frame
    await photo("win",20)
    if game.state.outcome()!=2 or game.state.water.balance_error()!=0:printerr("ERROR pool walkthrough")
    click(KEY_J)
    await photo("book")
    click(KEY_L)
    click(KEY_ESCAPE)
    game.action(KEY_N)
    game.action(KEY_HOME)
    game.action(KEY_H)
    await photo("clean",25)

func film() -> void:
    # At 30 fps this route uses the same camera, footsteps, time controls and weather as a player.
    for frame:int in 852:
        var sec:=frame/30.
        if frame==36:game.test_move=Vector2.UP
        if frame==92:game.test_move=Vector2(.22,-.975)
        if frame==165:game.test_move=Vector2.UP
        if frame==277:game.test_move=Vector2.ZERO
        if frame==127:game.action(KEY_V)
        if frame==224:game.action(KEY_V)
        if frame==326:
            click(KEY_E)
            game.action(KEY_F)
        if frame==464:click(KEY_G)
        if frame==596:click(KEY_G)
        game.cam.pitch=-.33-.17*smoothstep(6.9,9.65,sec)
        if frame in [36,126,200,276,325,462,552,644,780]:
            print("FILM ",sec," player ",game.state.player," state ",game.state.phase," peak ",game.state.marked_mm()," dB ",AudioServer.get_bus_peak_volume_left_db(0,0))
        await get_tree().process_frame
    if game.state.count()!=1 or game.state.outcome()!=2:printerr("ERROR Film route missed the pool")
