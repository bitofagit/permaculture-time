extends "res://tests/seedbed_view.gd"

func face_site(i:int)->void:
    var v:=game.hud.visit
    var target:=v.sites[i]
    v.feet=Vector2(target.x,target.z+2.51)
    if i==1:v.feet=Vector2(-6.*v.mirror,-1.25)
    var vec:=target-Vector3(v.feet.x,1.61,v.feet.y)
    v.yaw=atan2(-vec.x,-vec.z)
    v.pitch=atan2(vec.y,Vector2(vec.x,vec.z).length())
    await frames()
    check(v.free_at(v.feet) and v.focus==i,"visible "+v.name_of(i))

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.captured=true
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.away=false
    await frames(10)
    game.front_open()
    game.front_action("modes")
    game.front_action("pick8")
    await see("modes")
    game.front_action("enter_mode")
    var v:=game.hud.visit
    await frames(54)
    await see("flight")
    await frames(103)
    await see("glide")
    await frames(82)
    await see("land")
    v.notes()
    await frames(5)
    # Use the real hit region to pick a bearing from the open book.
    var click:=InputEventMouseButton.new()
    click.button_index=MOUSE_BUTTON_LEFT
    click.position=game.hud.hits["case_pin0"].get_center()
    click.pressed=true
    game._unhandled_input(click)
    click.pressed=false
    game._unhandled_input(click)
    check(v.screen==v.FIELD and v.hint==0,"guide by click")
    await see("guide")
    await face_site(0)
    v.interact(true)
    await frames(18)
    await see("gate")
    await frames(23)
    await see("found")
    await face_site(3)
    v.interact(true)
    await frames(45)
    v.notes()
    await see("book")
    v.notes()
    v.feet=Vector2(2.3,-2.17)
    v.yaw=0.
    v.pitch=.03
    await frames()
    v.interact(true)
    await see("cause")
    game.command("case_reason0")
    game.command("case_fix1")
    await see("report")
    check(v.solved(),"report for Mabel")
    game.command("case_start")
    v=game.hud.visit
    await frames(96)
    await see("croft")
    await frames(145)
    await face_site(3)
    v.zoom(4.)
    await see("aphids")
    v.interact(true)
    await frames(43)
    v.zoom(-6.)
    await face_site(0)
    v.interact(true)
    await frames(42)
    await see("ladybird")
    v.feet=Vector2(-2.3,-2.17)
    v.pitch=-.08
    v.yaw=0.
    v.flash=0.
    await see("kit")
    v.interact(true)
    check(v.screen==v.CAUSE,"meeting with Lint at Kit’s croft")
    game.command("case_reason1")
    game.command("case_fix2")
    check(v.solved(),"report for Kit")
    await see("kitcase")
    game.command("case_again")
    v=game.hud.visit
    while v.airborne:await frames(4)
    await frames(14)
    game.hud.pad_active=true
    game.pad_frame(.03)
    await see("sticks")
    game.pad_button(JOY_BUTTON_BACK,true)
    game.pad_button(JOY_BUTTON_BACK,false)
    await frames()
    game.pad_frame(.03)
    check(game.pad_selection=="case_resume","default resume with controller")
    game.pad_button(JOY_BUTTON_A,true)
    game.pad_button(JOY_BUTTON_A,false)
    check(v.screen==v.FIELD and not v.held,"controller resumes cleanly")
    v.remaining=.07
    await see("minute")
    game.command("case_leave")
    game.finish(2 if failed else 0)
