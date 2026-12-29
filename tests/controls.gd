extends SceneTree
const Game:=preload("res://main.gd")
const V:=preload("res://sim/valley.gd")
const W:=preload("res://sim/walk.gd")
var game:Game
var failed:=false
var passed:=0

## Print a description of the rule being checked. Pass a comparison as the first
## argument and words that describe what should be true as the second.
func check(ok:bool,msg:String) -> void:
    if not ok:
        failed=true
        printerr("FAIL ",msg)
    else:
        print("PASS ",msg)
        passed+=1

func press(code:Key) -> void:
    var key:=InputEventKey.new()
    key.pressed=true
    key.keycode=code
    game._unhandled_input(key)

func _initialize() -> void:run.call_deferred()

## In the game a long seek is split across frames. Here we finish it before reading
## the answer. For a fractional minute use game.clock.seek() directly, as in
## tests/lane_calls.gd.
func seek(t:int) -> void:
    game.clock.seek(t)
    while game.clock.waiting:game.clock.seek_step()

func run() -> void:
    var scene:=load("res://main.tscn") as PackedScene
    game=scene.instantiate() as Game
    root.add_child(game)
    game.set_process(false)
    var cam:=game.cam
    var w:=game.state
    var orchard:=game.grove
    var time:=game.clock
    var water:=w.water
    check(w.player==V.SPAWN and w.mode==W.Mode.FARM,"default walk")
    check(not orchard.clear_position(V.TREE) and not orchard.clear_position(V.BARN+Vector2(4,0)),"apple and croft walls")
    check(orchard.clear_position(Vector2(0,V.GATE)) and not orchard.clear_position(Vector2(4,V.GATE)),"gate and fence")
    check(not orchard.clear_position(Vector2(-39,0)),"pasture boundary")
    var gate:=V.point(Vector2(0,V.GATE),1.3)
    check(not orchard.obstructed(gate) and orchard.obstructed(gate+Vector3(6.9,0,0)),"gatepost blocks camera but not open gate")
    check(not game.farmer.legs.has(null) and not game.mate.arms.has(null),"articulated figures")
    press(KEY_E)
    game.command("storm")
    check(w.flag>=0 and water.input_ml==0 and w.forced<0,"flag measures, no manual weather")
    press(KEY_SPACE)
    for i:int in 10:cam.step(w,orchard,1./60.)
    check(cam.up>.4,"jump")
    cam.movement=Vector2.UP
    for i:int in 180:cam.step(w,orchard,1./60.)
    check(w.player.y<18. and w.player.y>16. and cam.up==0.,"walk and land")
    cam.movement=Vector2.ZERO
    press(KEY_V)
    game.present(.03)
    check(cam.first and not game.farmer.visible,"first person")
    press(KEY_V)
    game.travel(V.MINT+Vector2(0,.95))
    press(KEY_G)
    press(KEY_9)
    cam.pitch=-.915
    game.present(1.)
    check(cam.kind==cam.Kind.LENS and cam.view==0. and cam.macro and cam.specimen=="Mint","close lens sees mint")
    check(w.studied>0,"inspection records detail")
    game.travel(V.NETTLE+Vector2(0,.78))
    press(KEY_G)
    press(KEY_9)
    cam.pitch=-1.
    game.present(1.)
    check(cam.sample_hit and cam.specimen=="Nettle","close lens distinguishes nettle")
    press(KEY_X)
    cam.zoom(-50.)
    check(cam.mag==12. and not cam.macro,"telescope zoom")
    press(KEY_G)
    game.travel(V.TREE+Vector2(0.,1.6))
    press(KEY_SPACE)
    for i:int in 210:cam.step(w,orchard,.02)
    check(cam.clamber==1. and w.observer>0,"tree perch unlock")
    var before:=w.seen
    press(KEY_G)
    game.present(1.)
    check(w.seen>before+60,"vantage sweep")
    press(KEY_P)
    game.present(.33)
    check(cam.thought>.5 and cam.view<.1,"ponder animation precedes lift")
    game.present(1.3)
    check(cam.view==1. and cam.kind==cam.Kind.PLAN,"plan separate from lens")
    var original:=cam.focus
    cam.drag(Vector2(-80,70),false,false)
    check(cam.focus!=original,"map pan")
    var angle:=cam.angle
    cam.drag(Vector2(-60,54),false,true)
    check(cam.angle!=angle and cam.yaw!=0.,"tilt and rotate")
    game.command("north")
    check(cam.forward().y>.999 and cam.altitude==56. and cam.focus==Vector2.ZERO,"north uphill panorama")
    press(KEY_B)
    game.present(.01)
    check(cam.kind==cam.Kind.BIRD and not game.marks.flows.visible,"bird view clears overlays")
    press(KEY_B)
    press(KEY_SPACE)
    for i:int in 210:cam.step(w,orchard,.02)
    check(cam.clamber==0. and not cam.climbing,"climb down")
    game.travel(V.SHED+Vector2(0,3))
    cam.movement=Vector2.UP
    for i:int in 31:cam.step(w,orchard,.03)
    cam.movement=Vector2.ZERO
    game.present(1.5)
    check(V.shed(w.player) and game.hud.context=="shed","walk through open shed")
    game.travel(V.SHED+Vector2(0,1.54))
    game.present(.1)
    press(KEY_4)
    check(w.kit==0 and w.held==0,"number key never grants a tool")
    press(KEY_E)
    check(w.kit==(1<<3) and w.held==3,"take just the hoe")
    for t:int in [1,2,4,5]:
        cam.yaw=atan2((3-t)*.80,2.49)
        game.present(.1)
        press(KEY_E)
        check(w.held==t,"aim at "+W.TOOLS[t])
    check(w.kit==62,"five separate pickups")
    game.travel(Vector2(0.,11.))
    game.present(.1)
    for t:int in range(1,6):
        game.choose(t)
        for rep:int in 3:
            game.hold=0
            game.work()
        check(w.learned(t),"manual unlock "+W.TOOLS[t])
    check(water.irrigated==24000 and water.balance_error()==0,"manual hose finite")
    press(KEY_T)
    check(game.clock.testing and cam.kind==cam.Kind.PLAN and time.paused,"time pin opens overhead paused")
    press(KEY_P)
    check(cam.kind==cam.Kind.PLAN,"P plans while pinned")
    var saved:=w.snapshot()
    var q:=Vector2(0.,8.)
    w.note(V.cell(q),2)
    game.choose(1)
    game.paint(q)
    check(w.orders.size()==1,"paint")
    seek(100)
    check(w.finished==1 and water.treatment[V.cell(q)]==1,"worker executes brush")
    game.command("accept")
    game.command("no")
    check(time.testing,"decline jump")
    seek(0)
    press(KEY_T)
    check(time.confirm,"second T asks first")
    game.command("yes")
    check(w.snapshot()==saved,"pin confirmation restores original")
    press(KEY_T)
    seek(214)
    game.command("accept")
    game.command("yes")
    check(not time.testing and time.archive.is_empty() and w.minute==W.START+214,"commit")
    game.travel(V.BARN+Vector2(0,4.))
    cam.movement=Vector2.UP
    for i:int in 42:cam.step(w,orchard,.03)
    game.present(.1)
    check(V.inside(w.player) and game.hud.context=="house","walk into house")
    game.action(KEY_E)
    check(w.home_read and game.hud.menu=="Water","atlas")
    game.command("mode2")
    game.command("close")
    game.command("storm")
    check(w.mode==W.Mode.DEV and w.forced==w.minute and w.rain()>0.,"dev shower starts immediately")
    press(KEY_R)
    check(game.hud.resting and time.speed()==2880 and game.wake==1825,"rest through the night")
    w.minute=game.wake-1
    time.update(.1,game.wake)
    game._process(.1)
    check(w.minute==1825 and time.seconds()==0 and time.speed()==1 and not game.hud.resting,"wake at 06:25 at real time")
    press(KEY_C)
    check(not game.hud.analogue,"clock style")
    press(KEY_M)
    check(game.survey_map.visible and not game.sound.muted,"M shows coordinates without changing sound")
    press(KEY_M)
    check(not game.survey_map.visible,"M returns from coordinates")
    press(KEY_L)
    check(not game.weather.quality,"low graphics")
    print(passed," controls passed")
    quit(1 if failed else 0)
