extends Node
const Game:=preload("res://main.gd")
const V:=preload("res://sim/valley.gd")
@onready var game:=get_parent() as Game
func photo(label:String,n:int=8) -> void:
    for k:int in n:await get_tree().process_frame
    if DisplayServer.get_name()=="headless":return
    await RenderingServer.frame_post_draw
    var path:=OS.get_environment("SHOT").path_join(label+".png")
    var err:=get_viewport().get_texture().get_image().save_png(path)
    print("CHECK ",label," ",err," fps ",Engine.get_frames_per_second()," seen ",game.state.seen," time ",game.state.minute)
func click(key:String) -> void:
    if not game.hud.hits.has(key):
        printerr("ERROR missing action ",key)
        return
    var ev:=InputEventMouseButton.new()
    ev.pressed=true
    ev.button_index=MOUSE_BUTTON_LEFT
    ev.position=game.hud.hits[key].get_center()
    game._unhandled_input(ev)
    ev.pressed=false
    game._unhandled_input(ev)
func _ready() -> void:
    if "--film" in OS.get_cmdline_user_args():
        await film()
        game.finish()
        return
    await photo("gate",20)
    if "--mouse" in OS.get_cmdline_user_args():await gesture_test()
    if "--all" in OS.get_cmdline_user_args():
        game.travel(V.SHED+Vector2(0,2.24))
        game.cam.yaw=atan2(1.6,3.19)
        await photo("rack")
        game.action(KEY_E)
        game.travel(Vector2(-3.,11.))
        await photo("spade")
        for i:int in 3:
            game.hold=0.
            game.action(KEY_E)
        game.action(KEY_0)
        game.travel(V.MINT+Vector2(0,.96))
        game.action(KEY_G)
        game.action(KEY_9)
        game.cam.pitch=-.883
        await photo("mint",24)
        game.action(KEY_G)
        game.travel(V.TREE+Vector2(0,1.5))
        game.action(KEY_SPACE)
        game.cam.yaw=0.
        await photo("perch",125)
        game.action(KEY_G)
        await photo("lens",23)
        game.action(KEY_TAB)
        click("trial")
        await photo("plan",46)
        click("tool1")
        game.cam.focus=Vector2(2,-5)
        game.paint(game.cam.focus)
        game.clock.seek(188)
        while game.clock.waiting:await get_tree().process_frame
        await photo("storm")
        click("plan")
        await frames(3)
        click("map3")
        await photo("aquifer")
        click("trial")
        await photo("confirm")
        click("no")
        game.command("pin")
        await frames(4)
        game.command("trial")
        game.command("yes")
        game.travel(Vector2(-16,-11))
        await photo("inside",42)
        game.action(KEY_E)
        await photo("water")
        game.hud.menu="Rules"
        await photo("rules")
        game.hud.menu=""
        game.travel(Vector2(2.,0.))
        game.cam.pitch=-.56
        game.clock.rate=game.clock.RATES.size()-1
        for k:int in 60:
            if game.state.minute>=620:break
            await get_tree().process_frame
        game.clock.paused=true
        await photo("pool",30)
        game.action(KEY_B)
        await photo("bird",44)
    game.finish()

func mouse(pos:Vector2,down:bool,twice:bool=false,shift:bool=false) -> void:
    var e:=InputEventMouseButton.new()
    e.pressed=down
    e.button_index=MOUSE_BUTTON_LEFT
    e.position=pos
    e.double_click=twice
    e.shift_pressed=shift
    game._unhandled_input(e)

func drag(start:Vector2,by:Vector2,shift:bool=false) -> void:
    mouse(start,true,false,shift)
    var e:=InputEventMouseMotion.new()
    e.position=start+by
    e.relative=by
    e.shift_pressed=shift
    game._unhandled_input(e)
    mouse(start+by,false)

func expect(ok:bool,description:String) -> void:
    if ok:print("PASS ",description)
    else:printerr("ERROR ",description)

func frames(n:int) -> void:
    for k:int in n:await get_tree().process_frame

func gesture_test() -> void:
    var time:=game.clock
    var cam:=game.cam
    var s:=game.state
    time.paused=true
    var start:=s.snapshot()
    game.action(KEY_TAB)
    game.sync_pointer()
    var p:=game.hud.hits["digital"].get_center()
    drag(p,Vector2(166,0))
    await frames(50)
    while time.waiting:await get_tree().process_frame
    expect(time.testing and time.cursor>120,"drag clock to explore")
    var bar:=game.hud.track
    var q:=bar.position+Vector2(16,15)
    drag(q,Vector2(45,0))
    while time.waiting:await get_tree().process_frame
    expect(floori(time.position()/time.DAY)==18 and time.end>120,"bead selects days on the annual line")
    mouse(q,true,true)
    mouse(q,false)
    while time.waiting:await get_tree().process_frame
    await frames(6)
    expect(time.confirm,"double-click asks")
    click("no")
    await frames(3)
    expect(time.testing and not time.confirm,"decline keeps trial")
    click("pin")
    await frames(4)
    click("trial")
    await frames(3)
    click("yes")
    expect(s.snapshot()==start,"restore pin by mouse")
    await frames(43)
    if game.looking():game.action(KEY_TAB)
    game.sync_pointer()
    click("menu")
    await frames(2)
    click("page5")
    await frames(2)
    click("mode1")
    await frames(2)
    click("close")
    await frames(2)
    click("plan")
    await frames(45)
    click("trial")
    await frames(3)
    var origin:=cam.focus
    drag(Vector2(633,320),Vector2(67,98))
    expect(cam.focus!=origin,"drag pan")
    drag(Vector2(633,320),Vector2(42,-29),true)
    expect(cam.angle<1.2 and absf(cam.yaw)>.1,"shift rotate and tilt")
    await frames(2)
    click("north")
    expect(cam.forward().y>.999 and cam.altitude==56.,"north up")
    click("tool3")
    await frames(2)
    drag(Vector2(665,345),Vector2(100,14))
    var n:=s.orders.size()
    expect(n>2,"continuous paint")
    await frames(3)
    click("undo")
    expect(s.orders.size()==n-1,"undo last tile")
    expect(time.speed()==240 and time.paused,"forecast ready for work at 240x")
    click("play")
    await frames(14)
    click("speed")
    await frames(8)
    click("trial")
    await frames(2)
    click("yes")
    expect(not time.testing and time.archive.is_empty() and s.minute>time.anchor,"adopt by mouse")

func film() -> void:
    var cam:=game.cam
    var s:=game.state
    for frame:int in 1150:
        var sec:=frame/30.
        if frame==36:game.test_move=Vector2.UP
        if frame==96:game.test_move=Vector2.RIGHT
        if frame==126:game.test_move=Vector2.ZERO
        if frame==148:game.action(KEY_G)
        if frame==174:game.action(KEY_9)
        if frame==251:game.action(KEY_G)
        if frame==280:game.test_move=Vector2(.87,-.49)
        if frame==303:game.test_move=Vector2.ZERO
        if frame==321:game.action(KEY_SPACE)
        if frame==389:game.action(KEY_G)
        if frame==477:game.action(KEY_P)
        if frame==571:click("trial")
        if frame==596:
            game.action(KEY_F)
            game.action(KEY_F)
            click("play")
        if frame==676:click("map1")
        if frame==696:click("play")
        if frame==762:click("map3")
        if frame==862:click("map0")
        if frame==865:game.clock.seek(12)
        if frame==924:game.clock.seek(176)
        if frame==986:click("trial")
        if frame==1056:click("yes")
        if frame<148:cam.pitch=-.33-.12*smoothstep(3.8,4.9,sec)
        elif frame<251:cam.pitch=-.45-.62*smoothstep(4.94,5.8,sec)
        elif frame<321:cam.pitch=-.75+.42*smoothstep(8.37,9.11,sec)
        if frame>=390 and frame<526:cam.yaw=sin((frame-390.)*.07)*.29
        if frame>=526 and frame<1056:
            cam.yaw=0.
            cam.focus=Vector2(6,11).lerp(Vector2(2,-5),smoothstep(17.55,20.,sec))
        if frame%60==0:print("DEMO ",frame," ",s.player," ",s.minute," ",cam.specimen," ",s.seen," ",s.water.balance_error())
        await get_tree().process_frame
