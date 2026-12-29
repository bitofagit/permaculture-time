extends SceneTree
## Send complete presses and releases into the same handlers as play.
## Usable against a packaged .pck without the rest of the test directory.
const Game:=preload("res://main.gd")
var game:Game
var errors:=0
var checks:=0

func check(ok:bool,msg:String)->void:
    checks+=1
    if ok:return
    errors+=1
    printerr("FAIL ",msg)

func _initialize()->void:run.call_deferred()

func advance_lens()->void:
    var start:=game.cam.optic
    var click:=InputEventMouseButton.new()
    click.button_index=MOUSE_BUTTON_LEFT
    click.pressed=true
    game._unhandled_input(click)
    click.pressed=false
    game._unhandled_input(click)
    check(game.cam.optic==start,"analysis never changes lens")
    var ev:=InputEventKey.new()
    ev.keycode=KEY_SHIFT
    ev.pressed=true
    game._unhandled_input(ev)
    var optic:=game.cam.optic
    ev.echo=true
    game._unhandled_input(ev)
    ev.pressed=false
    ev.echo=false
    game._unhandled_input(ev)
    check(game.cam.optic==optic,"hold or release changed lens")

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.skip_exit_save=true
    game.away=false
    game.captured=true
    var c:=game.cam
    var w:=game.state
    var reverse:=InputEventKey.new()
    reverse.keycode=KEY_X
    reverse.shift_pressed=true
    reverse.pressed=true
    for mode:int in [w.Mode.FARM,w.Mode.CREATIVE,w.Mode.DEV]:
        game.command("mode"+str(mode))
        game.action(KEY_G)
        var order:=PackedInt32Array([c.DIAL.find(c.optic)+1])
        for i:int in 9:
            advance_lens()
            order.append(c.DIAL.find(c.optic)+1)
        print("Shift ",order)
        check(order==PackedInt32Array([1,2,3,4,5,6,7,8,9,1]),"Shift in number order")
        for i:int in 9:
            game.action((KEY_1+i) as Key)
            var next:=c.DIAL[(i+1)%9]
            advance_lens()
            check(c.optic==next,"after number "+str(i+1))
            game._unhandled_input(reverse)
            check(c.optic==c.DIAL[i],"reverse to "+str(i+1))
            game.action(KEY_X)
            check(c.optic==next,"X after "+str(i+1))
            game.command("optic"+str(c.DIAL[i]))
            game.pad_button(JOY_BUTTON_DPAD_RIGHT,true)
            game.pad_button(JOY_BUTTON_DPAD_RIGHT,false)
            check(c.optic==next,"pad after "+str(i+1))
        game.action(KEY_1)
        game._unhandled_input(reverse)
        check(c.macro and c.mag==2.,"reverse from 1 reaches 9")
        advance_lens()
        check(not c.macro and c.mag==1. and c.optic==c.Optic.DISTANCE,"leaving 9 restores distance")
        game.action(KEY_G)
    for first:bool in [true,false]:
        game.travel(game.V.TREE+Vector2(0.,1.6))
        c.first=first
        game.action(KEY_SPACE)
        for i:int in 130:c.step(w,game.grove,1./30.)
        game.action(KEY_G)
        game.action(KEY_9)
        check(c.climbing and c.clamber==1. and c.macro and c.kind==c.Kind.LENS,"perch inspection")
        if first:game.action(KEY_SPACE)
        else:game.pad_button(JOY_BUTTON_A,true)
        check(not c.climbing and c.kind==c.Kind.WALK and c.first==first,"exit goggles on descent")
        for i:int in 130:c.step(w,game.grove,1./30.)
        check(c.on_field() and c.kind==c.Kind.WALK and c.first==first,"back on foot")
    print("GOGGLES ",checks," failed=",errors)
    game.finish(int(errors>0))
