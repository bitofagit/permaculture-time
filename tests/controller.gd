extends SceneTree
## Synthetic joy events pass through the same dispatch as the live pad.
## Optional MOSSBECK_SHOTS gives the renderer a folder for visual checks.
const Game:=preload("res://main.gd")
var game:Game
var failed:=false
var checks:=0
func _initialize()->void:run.call_deferred()
func check(ok:bool,label:String)->void:
    if not ok:failed=true
    print("PASS " if ok else "FAIL ",label)
    checks+=1
func see(id:String="")->void:
    for i:int in 6:await process_frame
    var path:=OS.get_environment("MOSSBECK_SHOTS")
    if id and path and DisplayServer.get_name()!="headless":
        root.get_texture().get_image().save_png(path.path_join(id+".png"))
func push(button:JoyButton,down:bool)->void:
    var e:=InputEventJoypadButton.new()
    e.device=maxi(game.pad_id,0)
    e.button_index=button
    e.pressed=down
    root.push_input(e,true)
func tap(button:JoyButton)->void:
    push(button,true)
    push(button,false)
func axis(id:JoyAxis,amount:float)->void:
    var e:=InputEventJoypadMotion.new()
    e.device=maxi(game.pad_id,0)
    e.axis=id
    e.axis_value=amount
    root.push_input(e,true)
func run()->void:
    game=Game.new()
    root.add_child(game)
    game.captured=false
    game.away=false
    game.start_files(ProjectSettings.globalize_path("user://pad-test-"+str(Time.get_ticks_usec())))
    game.front_open()
    var h:=game.hud
    var c:=game.cam
    # macOS may report a transient focus loss while opening the window.
    # Test the actual event path only after focus has settled.
    if DisplayServer.get_name()!="headless":
        for frame:int in 100:
            if frame>20 and root.has_focus() and not game.away:break
            await process_frame
        check(root.has_focus() and not game.away,"test window has focus")
    await see()
    axis(JOY_AXIS_LEFT_X,.11)
    check(not h.pad_active,"idle drift ignored")
    axis(JOY_AXIS_LEFT_X,.73)
    await see("pad_title")
    check(h.pad_active and h.prompt("E")==h.accept_label(),"analogue input changes prompts")
    axis(JOY_AXIS_LEFT_X,0.)
    game.pad_focus("quick")
    tap(JOY_BUTTON_A)
    await see()
    check(h.menu=="" and not h.welcome,"open Quick start")
    var yaw:=c.yaw
    axis(JOY_AXIS_RIGHT_X,.71)
    await see()
    check(c.yaw!=yaw,"look")
    axis(JOY_AXIS_RIGHT_X,0.)
    var origin:=game.state.player
    axis(JOY_AXIS_LEFT_Y,-.8)
    await see()
    check(game.state.player.distance_to(origin)>.01,"walking moves farmer")
    game.pad_frame(.016)
    check(game.pad_move.y<-.5,"walk vector")
    axis(JOY_AXIS_LEFT_Y,0.)
    tap(JOY_BUTTON_X)
    for i:int in 29:await process_frame
    await see("pad_lens")
    check(c.kind==c.Kind.LENS,"goggles on")
    axis(JOY_AXIS_TRIGGER_RIGHT,1.)
    await see()
    check(c.mag>1.,"zoom")
    axis(JOY_AXIS_TRIGGER_RIGHT,0.)
    tap(JOY_BUTTON_B)
    tap(JOY_BUTTON_START)
    await see("pad_guide")
    check(h.menu=="Walk","guide")
    tap(JOY_BUTTON_DPAD_UP)
    check(h.clicked(game.pad_cursor)!="close","D-pad movement")
    tap(JOY_BUTTON_B)
    tap(JOY_BUTTON_DPAD_UP)
    await see("pad_paper")
    check(h.menu=="Almanac","almanac")
    tap(JOY_BUTTON_RIGHT_SHOULDER)
    check(h.leaf==1,"change page")
    tap(JOY_BUTTON_B)
    tap(JOY_BUTTON_Y)
    await see("pad_seed")
    check(h.menu=="Plants","plant book")
    tap(JOY_BUTTON_B)
    tap(JOY_BUTTON_LEFT_SHOULDER)
    await see()
    check(c.overhead(),"Ponder")
    var angle:=c.angle
    push(JOY_BUTTON_RIGHT_STICK,true)
    axis(JOY_AXIS_RIGHT_Y,-1.)
    await see()
    check(c.angle<angle,"tilt")
    axis(JOY_AXIS_RIGHT_Y,0.)
    push(JOY_BUTTON_RIGHT_STICK,false)
    tap(JOY_BUTTON_RIGHT_SHOULDER)
    await see("pad_timeline")
    check(game.clock.testing,"time pin")
    var m:=InputEventMouseMotion.new()
    m.relative=Vector2.ONE
    game._unhandled_input(m)
    check(not h.pad_active and h.prompt("E")=="E","mouse restores desktop prompts")
    tap(JOY_BUTTON_RIGHT_SHOULDER)
    await see()
    check(game.clock.confirm and h.pad_active,"ask before hop")
    tap(JOY_BUTTON_B)
    check(not game.clock.confirm and game.clock.testing,"cancel confirmation")
    tap(JOY_BUTTON_RIGHT_SHOULDER)
    await see()
    game.pad_focus("yes")
    tap(JOY_BUTTON_A)
    await see()
    check(not game.clock.testing,"confirm original present")
    if c.overhead():tap(JOY_BUTTON_B)
    game.ramble_open()
    await see()
    if h.ramble:
        tap(JOY_BUTTON_X)
        check(h.ramble.binoculars,"binoculars")
        tap(JOY_BUTTON_Y)
        await see()
        check(h.ramble.journal,"bestiary")
        tap(JOY_BUTTON_B)
        game.ramble_close()
    else:check(false,"open valley")
    var k:=InputEventKey.new()
    k.keycode=KEY_Q
    k.pressed=true
    game._unhandled_input(k)
    check(not h.pad_active and h.menu=="Almanac","keyboard restores desktop prompts")
    game.pad_reset()
    check(not c.pad_sprint and game.pad_axes.count(0.)==6,"disconnect reset")
    print(checks," pad checks ", "failed" if failed else "passed")
    game.captured=true
    game.finish(2 if failed else 0)
