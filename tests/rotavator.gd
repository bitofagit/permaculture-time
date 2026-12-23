extends "res://tests/optics.gd"

func turn(dx:float,dy:float=0.) -> void:
    var motion:=InputEventMouseMotion.new()
    motion.relative=Vector2(dx,dy)
    motion.screen_relative=motion.relative
    send(motion)

func option(down:bool) -> void:
    var e:=InputEventKey.new()
    e.keycode=KEY_ALT
    e.pressed=down
    send(e)

func _ready() -> void:
    if "--demonstrate" in OS.get_cmdline_user_args():
        await demonstrate()
        game.finish()
        return
    var c:=game.cam
    var s:=game.state
    var time:=game.clock
    time.paused=true
    await frames(10)
    game.travel(V.SHED+Vector2(0.,1.52))
    c.yaw=atan2(.8,2.47)
    await frames(5)
    key(KEY_E)
    c.yaw=atan2(-.8,2.47)
    await frames(3)
    key(KEY_E)
    game.travel(Vector2(4.,23.71))
    await frames(3)
    key(KEY_E)
    test(s.experience[4]==0 and s.water.tracks.version==0,"fence stops rotavator even when tip is beyond railing")
    game.travel(Vector2(3.65,13.5))
    game.hud.tip_left=0.
    await frames(6)
    test(s.held==4 and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED,"rotavator takes mouse look")
    turn(31.,26.)
    await frames(3)
    test(c.yaw<-.06 and c.pitch<-.36 and s.experience[4]==0,"free look without accidental work")
    var dir:=c.yaw
    var before:=c.rotation.y
    option(true)
    turn(-337.)
    await frames(3)
    test(absf(c.rotation.y-before)>.8 and c.yaw==dir,"Option turns view independently")
    option(false)
    await frames(10)
    test(is_zero_approx(c.look_offset),"release returns to heading")
    var centre:=Vector2(603,322)
    var begin:=c.target(s)
    mouse(centre,true)
    await photo("firstcut",3)
    game.test_move=Vector2.UP
    for n:int in 110:
        if n>12 and n<52:turn(7.)
        if n>62 and n<94:turn(-6.)
        if n==46:
            key(KEY_V)
            c.pitch=-.59
        if n==47:await photo("driver",1)
        if n==56:key(KEY_V)
        if n==76:await photo("working",1)
        await frames(1)
    game.test_move=Vector2.ZERO
    mouse(centre,false)
    await frames(12)
    print("CHECK row ",begin," to ",c.target(s)," ",s.experience[4]," turns")
    test(s.experience[4]>=3 and c.yaw!=dir and s.player.distance_to(begin)>6.,"work and steer while mouse held")
    var data:=s.water.tracks.pack()
    test(data.size()>0 and data.size()<100000,"compact field marks")
    var count_before:=s.experience[4]
    turn(242.)
    await frames(21)
    test(s.experience[4]==count_before and data==s.water.tracks.pack(),"release stops cutting")
    key(KEY_TAB)
    await frames(3)
    test(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"tool pointer released")
    key(KEY_TAB)
    key(KEY_B)
    c.focus=begin.lerp(s.player,.5)
    c.altitude=18.5
    c.angle=1.44
    c.yaw=0.
    await photo("row",52)
    test(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"aerial pointer released")
    key(KEY_B)
    await frames(41)
    key(KEY_V)
    turn(40.,20.)
    test(c.first and c.yaw<0. and game.looking(),"first person mouse look with tool")
    key(KEY_V)
    key(KEY_I)
    await frames(3)
    test(game.hud.kit and Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"open tool sidebar")
    click("tool2")
    await frames(3)
    test(s.held==2 and game.looking(),"switch back to steering")
    mouse(centre,true)
    key(KEY_ESCAPE)
    test(game.dragging=="" and Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"menu stops tool")
    key(KEY_ESCAPE)
    key(KEY_0)
    var stowed_yaw:=c.yaw
    turn(15.)
    test(s.held==0 and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED and c.yaw<stowed_yaw,"stowing keeps mouse look")
    s.mode=s.Mode.CREATIVE
    var origin:=s.snapshot()
    time.begin()
    for i:int in 7:time.paint(V.cell(Vector2(-3+i,8+i)),4)
    time.seek(88)
    while time.waiting:time.seek_step()
    var completed:=s.snapshot()
    test(s.finished>=6 and s.water.balance_error()==0,"Nell works diagonal pass")
    time.seek(0)
    while time.waiting:time.seek_step()
    time.seek(88)
    while time.waiting:time.seek_step()
    test(completed==s.snapshot(),"replay keeps identical soil and water")
    time.leave(false)
    test(origin==s.snapshot(),"discard removes future tracks")
    print("CHECK ",count," rotavator checks")
    game.finish(2 if failed else 0)

func demonstrate() -> void:
    var c:=game.cam
    var s:=game.state
    s.kit=62
    game.travel(Vector2(-20.6,16.2))
    game.choose(4)
    c.yaw=-.12
    c.pitch=-.39
    c.follow_distance=5.6
    var origin:=c.target(s)
    for n:int in 409:
        if n==30:
            mouse(Vector2(676,378),true)
            game.test_move=Vector2(0,-.64)
        if n>=46 and n<115:turn(4.2)
        if n==116:option(true)
        if n>=116 and n<146:turn(11.*sin(PI*(n-116)/30.))
        if n>=155 and n<176:turn(-9.*sin(PI*(n-155)/21.))
        if n==176:option(false)
        if n>=177 and n<206:turn(-8.)
        if n==209:
            game.test_move=Vector2.ZERO
            mouse(Vector2(676,378),false)
        if n==237:
            key(KEY_B)
            c.focus=origin.lerp(s.player,.5)
            c.altitude=19.1
            c.angle=1.27
        if n>=278:
            var t:=smoothstep(278.,397.,float(n))
            c.angle=1.27+t*.2
            c.yaw=lerp_angle(-.346,.04,t)
            c.altitude=19.1-t*2.
        if n%60==0:print("DEMO ",n," ",s.player," ",s.experience[4]," ",s.water.balance_error())
        await frames(1)
