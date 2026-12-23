extends "res://tests/optics.gd"
const Steps:=preload("res://sim/footholds.gd")
@onready var c:=game.cam
@onready var w:=game.state

func _ready() -> void:
    game.clock.paused=true
    if "--demonstrate" in OS.get_cmdline_user_args():
        await demo()
        game.finish()
        return
    game.travel(Vector2(3,V.GATE+1.1))
    await photo("fence",13)
    key(KEY_SPACE)
    await frames(6)
    key(KEY_SPACE)
    await photo("fence-pull",9)
    await photo("fence-top",12)
    test(c.feet.support==Steps.FENCE,"key events climb fence")
    game.travel(V.BUTT+Vector2(0,1.13))
    await photo("barrel")
    key(KEY_SPACE)
    await frames(5)
    key(KEY_SPACE)
    await photo("barrel-top",22)
    c.yaw=PI/2.
    await photo("towards-shed")
    key(KEY_SPACE)
    await frames(6)
    key(KEY_SPACE)
    await photo("shed-top",27)
    test(c.feet.support==Steps.SHED,"key events climb from barrel to tiles")
    game.travel(V.TREE+Vector2(0.,1.5))
    await photo("apple")
    key(KEY_SPACE)
    await photo("start",21)
    var hand:=game.climbing_rig.hands[0].position
    await photo("reach",9)
    test(game.farmer.visible and game.climbing_rig.body.visible and hand.distance_to(game.climbing_rig.hands[0].position)>.08,"arm reaches in view")
    await photo("middle",34)
    await photo("high",27)
    await photo("lookout",37)
    test(c.clamber==1. and w.observer==2,"surveyor perch")
    key(KEY_SPACE)
    await photo("descent",43)
    test(game.farmer.visible and game.climbing_rig.body.visible,"descent visible")
    await frames(80)
    test(c.on_field() and not game.climbing_rig.stem.visible and game.farmer.arms[0].visible and game.climbing_rig.tree_parts.is_empty(),"restore tree and normal gait")
    key(KEY_V)
    key(KEY_SPACE)
    await frames(35)
    test(c.first and game.farmer.visible and game.climbing_rig.body.visible,"climb from first person")
    key(KEY_SPACE)
    await frames(40)
    test(c.first and c.on_field() and not game.farmer.visible,"reversing returns to first person")
    print("CHECK ",count," climb checks")
    game.finish(2 if failed else 0)

func demo() -> void:
    game.travel(Vector2(3,V.GATE+1.07))
    for frame:int in 604:
        match frame:
            26,33,136,143,198,206,306,469:key(KEY_SPACE)
            69,232:game.test_move=Vector2.UP
            93,249:game.test_move=Vector2.ZERO
            109:game.travel(V.BUTT+Vector2(0,1.10))
            276:game.travel(V.TREE+Vector2(0.,1.44))
        if frame>=158 and frame<276:
            c.yaw=PI*.5*(smoothstep(158.,192.,frame)-smoothstep(247.,279.,frame))
        if frame>=430 and frame<=463:
            c.yaw=-.42*sin(PI*(frame-430.)/33.)
        if frame%30==0:print("DEMO ",frame," ",w.player," ",c.feet.support," ",c.clamber)
        await frames(1)
