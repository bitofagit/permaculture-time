extends SceneTree
const Game:=preload("res://main.gd")
const V:=preload("res://sim/valley.gd")
const Walk:=preload("res://sim/walk.gd")
var game:Game
var failed:=false
var passed:=0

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

func _initialize() -> void:
    run.call_deferred()

func run() -> void:
    var scene:=load("res://main.tscn") as PackedScene
    game=scene.instantiate() as Game
    root.add_child(game)
    game.set_process(false)
    var cam:=game.cam
    var w:=game.state
    var orchard:=game.grove
    var water:=w.water
    check(w.player==V.SPAWN and w.phase==Walk.Phase.SCOUT,"start at gate")
    check(not orchard.clear_position(V.TREE) and not orchard.clear_position(V.BARN),"apple and croft solids")
    check(orchard.clear_position(Vector2(0,V.GATE)) and not orchard.clear_position(Vector2(4,V.GATE)),"gate and fence")
    check(not orchard.clear_position(Vector2(-39,0)),"pasture boundary")
    check(not game.farmer.legs.has(null) and not game.mate.arms.has(null),"articulated figures")
    cam.movement=Vector2.UP
    for frame:int in 180:cam.ground_walk(w,orchard,1./60.)
    check(w.player.y<18. and w.player.y>16.,"walk through gate")
    press(KEY_V)
    game.present(.03)
    check(cam.first and not game.farmer.visible,"first person")
    press(KEY_V)
    press(KEY_HOME)
    game.present(.03)
    check(w.player==V.SPAWN and game.farmer.visible,"reset the view")
    press(KEY_E)
    check(w.flag==V.cell(Vector2(0,23)) and w.phase==Walk.Phase.RAIN,"flag samples centre of ring")
    w.run_time(1.)
    press(KEY_SPACE)
    var stopped:=water.tick
    w.run_time(3.)
    check(water.tick==stopped and w.paused,"pause holds water")
    press(KEY_SPACE)
    press(KEY_F)
    check(w.speed==4,"4x")
    press(KEY_F)
    check(w.speed==16,"16x")
    press(KEY_ESCAPE)
    game._process(.10)
    check(game.hud.menu and water.tick==stopped,"menu freezes simulation")
    press(KEY_ESCAPE)
    for step:int in 40:w.run_time(.08)
    check(w.phase==Walk.Phase.RESULT and w.outcome()==0 and w.count()==1,"soak sample")
    var first:=water.peak.duplicate()
    press(KEY_R)
    check(w.speed==1 and water.tick==0 and water.input_ml==0,"repeat clears past weather")
    for i:int in 192:w.run_time(.25)
    check(first==water.peak and w.count()==1 and not w.found_new and w.attempts==2,"1x and 16x agree, no duplicate stamps")
    press(KEY_E)
    press(KEY_G)
    game.present(1.)
    check(cam.view==1. and w.phase==Walk.Phase.SCOUT and water.standing()==0,"goggles over dry field")
    cam.movement=Vector2.RIGHT
    var fixed:=w.player
    for frame:int in 10:cam.ground_walk(w,orchard,.08)
    check(w.player==fixed and cam.focus.x>5.,"panning leaves farmer in place")
    game.zoom(-100.)
    check(cam.altitude==17.,"zoom clamp")
    cam.focus=Vector2(0,0)
    game.present(.03)
    press(KEY_E)
    w.run_time(48.)
    check(w.outcome()==1 and w.count()==2,"run sample")
    press(KEY_N)
    cam.focus=V.HOLLOW
    game.present(.03)
    press(KEY_E)
    for step:int in 481:w.run_time(.1)
    check(w.marked_mm()>700. and w.outcome()==2 and w.count()==3,"pool sample and journal complete")
    check(w.attempts==4 and water.balance_error()==0,"fixed tick ends once after fractional steps")
    press(KEY_G)
    game.present(1.)
    check(cam.view==0. and w.player==fixed,"return to farmer")
    press(KEY_H)
    game.present(.01)
    check(game.hud.clean and not game.marks.cursor.visible,"clear screen")
    press(KEY_M)
    check(game.sound.muted,"mute")
    press(KEY_L)
    check(not game.weather.quality,"lighter graphics")
    print("Controls passed ",passed)
    quit(1 if failed else 0)
