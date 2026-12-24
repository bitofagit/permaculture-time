extends "res://tests/controls.gd"
## Walk the route from the lawn with the real movement integrator. Do not
## teleport onto the targets. Camera and blockers must agree at each stop.
const Visit:=preload("res://render_3d/inspector.gd")
var v:Visit

func step(n:int,move:Vector2=Vector2.ZERO)->void:
    for i:int in n:v.tick(1./30.,move,false)

func walk_to(p:Vector2)->void:
    var point:=Vector2(p.x*v.mirror,p.y)
    for i:int in 240:
        var delta:=point-v.feet
        if delta.length()<.12:break
        v.tick(1./30.,delta.normalized().rotated(v.yaw),false)
    step(6)
    check(v.free_at(v.feet) and v.feet.distance_to(point)<.25,"reached "+str(point))

func look_at_target(p:Vector3)->void:
    var dir:=p-v.eye.position
    v.yaw=atan2(-dir.x,-dir.z)
    v.pitch=atan2(dir.y,Vector2(dir.x,dir.z).length())
    step(2)

func aim_site(i:int)->void:
    look_at_target(v.sites[i])
    check(v.focus==i,"aim "+v.name_of(i))

func inspect(i:int)->void:
    aim_site(i)
    var before:=v.total()
    v.interact(true)
    step(41)
    check(v.done(i) and v.total()==before+1 and not v.held,"scan "+v.name_of(i))

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.captured=true
    game.skip_exit_save=true
    game.away=false
    game.front_open()
    var h:=game.hud
    var start:=game.state.snapshot()
    game.command("modes")
    game.command("pick8")
    game.command("enter_mode")
    v=h.visit
    check(v.airborne and v.pilot.visible and v.eye.current and v.silk.visible,"piloted flight")
    var height:=v.altitude
    step(30,Vector2.RIGHT)
    check(v.altitude<height and v.feet.x>1. and v.remaining==60.,"steer and descend with timer stopped")
    press(KEY_Q)
    var t:=v.elapsed
    step(30)
    check(v.screen==v.NOTES and v.elapsed==t and not game.looking(),"pause flight")
    press(KEY_ESCAPE)
    step(196)
    check(not v.airborne and not v.pilot.visible and not v.silk.visible and v.free_at(v.feet),"clear landing")
    step(16)
    var at_landing:=v.remaining
    press(KEY_B)
    step(15)
    check(v.screen==v.CHART and v.remaining==at_landing and not game.looking(),"map pauses scouting")
    press(KEY_ESCAPE)
    check(v.screen==v.FIELD,"close sketch")
    check(v.glass==1. and v.eye.position.y>1.5 and game.looking(),"first person after landing")
    var m:=InputEventMouseMotion.new()
    m.relative=Vector2(67,15)
    game._unhandled_input(m)
    check(v.yaw<-.1,"free mouse look")
    press(KEY_G)
    look_at_target(v.sites[2])
    check(not v.worn and v.focus<0,"no evidence without goggles")
    press(KEY_G)
    step(12)
    look_at_target(v.sites[2])
    check(v.focus<0 and v.distant==2,"out of range")
    var pan:=InputEventPanGesture.new()
    pan.delta=Vector2(0.,-4.)
    game._unhandled_input(pan)
    check(v.magnify>1.,"continuous mouse zoom")
    pan.delta=Vector2(0.,6.)
    game._unhandled_input(pan)
    check(v.magnify==1.,"zoom back to normal")
    game._process(.04)
    var frame_time:=v.remaining
    game.away=true
    game._process(.06)
    game.away=false
    check(v.remaining==frame_time and frame_time<60.,"timer pauses with focus loss")
    game.command("case_notes")
    game.command("case_pin0")
    check(v.hint==0 and h.surveying(),"casebook guide")
    walk_to(Vector2(7.22,5.05))
    aim_site(0)
    press(KEY_8)
    press(KEY_E)
    step(45)
    check(v.found==0 and v.progress==0.,"wildlife lens cannot file mud")
    press(KEY_5)
    press(KEY_E)
    step(19)
    check(v.progress>.5 and not v.done(0),"hold to investigate")
    v.yaw+=PI
    step(3)
    check(v.progress==0. and not v.done(0),"look away interrupts")
    aim_site(0)
    step(42)
    check(v.done(0) and v.hint<0,"root lens completes")
    press(KEY_E)
    step(45)
    check(v.total()==1,"no duplicates")
    v.interact(false)
    press(KEY_1)
    walk_to(Vector2(-3.12,4.43))
    inspect(3)
    walk_to(Vector2(-5.92,4.43))
    walk_to(Vector2(-5.92,-1.25))
    inspect(1)
    walk_to(Vector2(-5.92,-4.04))
    walk_to(Vector2(0.,-4.04))
    walk_to(Vector2(0.,.6))
    walk_to(Vector2(3.28,.6))
    inspect(2)
    check(v.track.size()>3 and v.track.size()<=v.TRAIL_LIMIT,"bounded pencil trail")
    check(v.total()==4 and v.remaining>0.,"completed the route in the minute")
    walk_to(Vector2(0.,.6))
    walk_to(Vector2(0.,-4.2))
    look_at_target(v.owl_point)
    press(KEY_E)
    check(v.screen==v.CAUSE,"speak to the tutor at Mabel’s garden")
    game.command("case_reason0")
    game.command("case_fix1")
    check(v.screen==v.VERDICT and v.solved(),"diagnosis with proof")
    game.command("case_start")
    v=h.visit
    check(v.assignment==1 and v.found==0 and v.hint<0 and v.airborne,"fresh second case")
    step(242)
    var old_yaw:=v.yaw
    h.pad_active=true
    game.pad_axes[2]=.77
    game.pad_axes[1]=-.85
    game.pad_button(JOY_BUTTON_LEFT_STICK,true)
    for i:int in 7:game._process(1./30.)
    check(v.yaw<old_yaw and v.speed.length()>3. and game.cam.pad_sprint,"pad moves, turns and sprints")
    game.pad_axes.fill(0.)
    game.pad_button(JOY_BUTTON_DPAD_DOWN,true)
    check(v.screen==v.CHART and game.pad_menu(),"pad down opens map")
    game.pad_button(JOY_BUTTON_B,true)
    game.pad_button(JOY_BUTTON_RIGHT_SHOULDER,true)
    check(v.optic==2,"cycle optics on pad")
    game.pad_button(JOY_BUTTON_LEFT_SHOULDER,true)
    game.pad_button(JOY_BUTTON_BACK,true)
    check(v.screen==v.NOTES and game.pad_menu(),"controller casebook")
    game.pad_button(JOY_BUTTON_B,true)
    check(h.surveying(),"controller resume")
    walk_to(Vector2(7.22,5.))
    aim_site(0)
    game.pad_button(JOY_BUTTON_A,true)
    step(44)
    game.pad_button(JOY_BUTTON_A,false)
    check(v.done(0),"controller records evidence")
    game.pad_reset()
    v.remaining=.11
    step(8)
    check(v.time_over and v.screen==v.TIME and not game.looking(),"timer returns pointer")
    game.command("case_report")
    check(v.hint==v.TUTOR and h.surveying(),"the shortcut guides you to Lint")
    game.command("case_reason1")
    game.command("case_fix2")
    check(not v.solved(),"a guess without proof is insufficient")
    game.command("case_casual")
    walk_to(Vector2(-3.12,4.43))
    aim_site(3)
    var click:=InputEventMouseButton.new()
    click.button_index=MOUSE_BUTTON_LEFT
    click.pressed=true
    game._unhandled_input(click)
    step(44)
    click.pressed=false
    game._unhandled_input(click)
    check(v.strong() and v.relaxed and v.remaining==0.,"mouse hold, continue at leisure")
    press(KEY_R)
    check(v.screen==v.FIELD,"no remote answers")
    walk_to(Vector2(0.,4.43))
    walk_to(Vector2(0.,-4.2))
    look_at_target(v.owl_point)
    press(KEY_E)
    check(v.screen==v.CAUSE,"talk to the owl after exploring")
    game.command("case_reason1")
    game.command("case_fix0")
    check(v.screen==v.VERDICT and not v.solved(),"inappropriate remedy")
    press(KEY_ESCAPE)
    press(KEY_R)
    game.command("case_reason1")
    game.command("case_fix2")
    check(v.solved(),"report for Kit")
    game.command("case_leave")
    check(not h.visit and game.vista.current and h.front=="modes","restore title")
    game.command("case_pace")
    game.command("enter_mode")
    v=h.visit
    step(242,Vector2(1.,-1.).normalized())
    check(v.free_at(v.feet) and v.feet.x>4.,"full steering lands on clear ground")
    check(v.relaxed and v.remaining==60.,"untimed launch")
    var wall:=v.walls.size()
    v.block(v.feet.x,v.feet.y-1.,3.,.3,2.)
    var target:=Vector3(v.feet.x,1.,v.feet.y-2.)
    check(not v.clear_line(v.eye.position,target),"line of sight respects solids")
    var original:=v.feet
    step(20,Vector2.UP)
    check(v.obstruction and v.feet.y>original.y-1.,"solid collision")
    v.walls.resize(wall)
    game.command("case_leave")
    check(start==game.state.snapshot(),"farm unchanged across visits")
    print(passed," inspector checks passed")
    game.finish(2 if failed else 0)
