extends "res://tests/optics.gd"

func control(down:bool) -> void:
    var e:=InputEventKey.new()
    e.keycode=KEY_CTRL
    e.physical_keycode=KEY_CTRL
    e.ctrl_pressed=down
    e.pressed=down
    send(e)

func aim(at:Vector2,subject:Vector2,pitch:float,first:bool=true) -> void:
    game.travel(at)
    game.cam.first=first
    game.cam.yaw=atan2(at.x-subject.x,at.y-subject.y)
    game.cam.pitch=pitch

func _ready() -> void:
    if "--demonstrate" in OS.get_cmdline_user_args():
        await demonstrate()
        game.finish()
        return
    var c:=game.cam
    var h:=game.hud
    var state:=game.state
    var clock:=game.clock
    var motion:=game.motion
    var centre:=Vector2(655,365)
    await frames(15)
    for first:bool in [false,true]:
        c.first=first
        await frames(4)
        var angles:=Vector2(c.yaw,c.pitch)
        var distance:=c.follow_distance
        control(true)
        await frames(2)
        test(c.hud_hold and not game.looking() and Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"Ctrl shows the pointer, first person = "+str(first))
        glance()
        wheel(.75)
        scroll_map(.3,-1.)
        var pinch:=InputEventMagnifyGesture.new()
        pinch.factor=1.4
        send(pinch)
        mouse(centre,true)
        mouse(centre,false)
        test(c.hud_hold and Vector2(c.yaw,c.pitch)==angles and c.follow_distance==distance,"view stays put during pointer motion, gestures and empty clicks")
        # macOS can translate a Control-click to a secondary click.
        var secondary:=InputEventMouseButton.new()
        secondary.button_index=MOUSE_BUTTON_RIGHT
        secondary.ctrl_pressed=true
        secondary.position=h.hits["water"].get_center()
        secondary.pressed=true
        send(secondary)
        secondary=secondary.duplicate() as InputEventMouseButton
        secondary.pressed=false
        send(secondary)
        test(h.readout,"Control + secondary click opens Water")
        click("water")
        var rate:=clock.rate
        click("speed")
        test(clock.rate==rate+1,"speed button works")
        click("digital")
        test(not h.analogue,"digital clock works")
        await frames(2)
        click("digital")
        click("gear")
        test(h.kit and not c.free_pointer,"temporary tool tray")
        control(false)
        test(not h.kit,"temporary tool tray closes")
        await frames(2)
        test(game.looking() and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED and Vector2(c.yaw,c.pitch)==angles,"release captures with unchanged aim")
        glance()
        test(Vector2(c.yaw,c.pitch)!=angles,"next real movement turns immediately")
    key(KEY_G)
    control(true)
    var mag:=c.mag
    wheel(.65)
    mouse(centre,true)
    mouse(centre,false)
    test(c.mag==mag and c.optic==c.Optic.DISTANCE and c.hud_hold,"Ctrl in goggles protects lens and zoom")
    await frames(2)
    click("menu")
    control(false)
    test(h.menu=="Walk" and not game.looking(),"release respects a new menu")
    key(KEY_ESCAPE)
    key(KEY_G)
    key(KEY_TAB)
    control(true)
    mouse(centre,true)
    mouse(centre,false)
    control(false)
    test(c.free_pointer and not game.looking(),"Tab pointer survives hold")
    key(KEY_TAB)
    await frames(3)
    control(true)
    click("plants")
    control(false)
    test(h.menu=="Plants" and not game.looking(),"plant book survives Ctrl release")
    key(KEY_ESCAPE)
    await frames(3)
    state.held=4
    mouse(centre,true)
    test(game.dragging=="work","rotavator starts on deliberate press")
    var uses:=state.experience[4]
    control(true)
    await frames(4)
    mouse(centre,false)
    mouse(centre,true)
    mouse(centre,false)
    test(game.dragging=="" and state.experience[4]==uses,"Ctrl cancels work and prevents click-through")
    game._notification(NOTIFICATION_WM_WINDOW_FOCUS_OUT)
    game._notification(NOTIFICATION_WM_WINDOW_FOCUS_IN)
    test(not c.hud_hold and game.looking(),"focus loss clears a missed key-up")
    control(false)
    state.held=0
    key(KEY_B)
    await frames(3)
    control(true)
    var focus:=c.focus
    drag(centre,Vector2(40,20))
    control(false)
    test(c.overhead() and not c.hud_hold and c.focus!=focus and not game.looking(),"map gestures stay available")
    key(KEY_B)
    await frames(6)
    var before:=state.snapshot()
    var previous:=0.
    for i:int in clock.RATES.size():
        clock.rate=i
        var old:=motion.activity
        motion.advance(0.,clock)
        test(old==motion.activity,"no phase jump at "+str(clock.speed()))
        motion.advance(.2,clock)
        test(motion.gain>previous and motion.gain<=4. and is_equal_approx(motion.activity-old,motion.gain*.2),"smooth bounded motion at "+str(clock.speed()))
        previous=motion.gain
    test(state.snapshot()==before,"animation cannot write farm history")
    var normal:=0.
    var normal_phase:=0.
    for rate:int in [0,6]:
        game.travel(V.SPAWN)
        c.first=false
        clock.rate=rate
        var phase:=game.farmer.phase
        var breath:=game.mate.breath
        var start:=motion.activity
        game.test_move=Vector2.UP
        await frames(18)
        game.test_move=Vector2.ZERO
        var distance:=state.player.distance_to(V.SPAWN)
        print("CHECK ",clock.speed(),"x farm, metres ",distance," farmer phase ",game.farmer.phase-phase," background ",motion.activity-start)
        if rate==0:
            normal=distance
            normal_phase=game.farmer.phase-phase
        else:
            test(normal>1. and is_equal_approx(normal,distance),"same walking distance at 1x and 2880x")
            test(is_equal_approx(normal_phase,game.farmer.phase-phase),"same leg speed at 1x and 2880x")
            test(game.mate.breath-breath>5. and motion.activity-start>2.,"Nell and flock pick up pace")
    clock.paused=true
    var fixed:=motion.activity
    var sheep:=game.grove.flocks[0]
    var pose:=sheep.transform
    await frames(5)
    test(fixed==motion.activity and pose.is_equal_approx(sheep.transform),"pause holds the flock still")
    clock.paused=false
    clock.rate=0
    var spaced:=true
    for i:int in game.wildlife.grazers.size():
        var p:=game.wildlife.grazers[i].origin
        for j:int in i:
            var q:=game.wildlife.grazers[j].origin
            if Vector2(p.x,p.z).distance_to(Vector2(q.x,q.z))<3.09:spaced=false
    test(spaced,"independent grazing patches")
    var last_pos:=sheep.position
    var head:=game.wildlife.heads[0].rotation.x
    game.wildlife.graze(1.3,0)
    var step_pos:=sheep.position
    game.wildlife.graze(4.,0)
    test(step_pos.distance_to(last_pos)>.01 and game.wildlife.heads[0].rotation.x< -1.2,"sheep steps then dips its head")
    test(is_finite(head) and game.wildlife.hooves.size()==52,"all four legs on every sheep")
    state.experience[1]=3
    state.survey[V.cell(Vector2(-2,11))]=1
    clock.begin()
    clock.rate=4
    clock.paused=false
    test(clock.paint(V.cell(Vector2(-2,11)),1),"queue a spade job for Nell")
    await frames(10)
    var start_leg:=game.mate.position
    clock.rate=6
    game.present(0.)
    test(game.mate.position.is_equal_approx(start_leg),"speed change never jumps Nell back a stride")
    await frames(8)
    test(state.finished==1 and state.orders.is_empty() and state.helper==Vector2(-2,11),"worker arrives and completes exactly one job")
    clock.reverse=true
    await frames(14)
    test(clock.cursor==0 and state.finished==0 and motion.activity>=0.,"worker rewinds with farm ledger")
    clock.leave(false)
    clock.rate=0
    aim(Vector2(-6,11),Vector2(-9,7),-.36)
    await photo("pace",18)
    control(true)
    await photo("hold",3)
    control(false)
    aim(Vector2(-3,11),state.helper,-.19)
    await photo("nell",5)
    print("CHECK ",count," pace and pointer checks")
    game.finish(2 if failed else 0)

# A movie writer cannot see the OS cursor. Show a pointer on the tutorial only.
var pointer_layer:Control
var pressed:=false
var recording:=false

func _input(event:InputEvent) -> void:
    if recording and event is InputEventMouseMotion:get_viewport().set_input_as_handled()

func draw_pointer() -> void:
    var p:=game.hud.pointer
    var arrow:=PackedVector2Array([p,p+Vector2(0,26),p+Vector2(7,20),p+Vector2(12,31),p+Vector2(17,28),p+Vector2(12,18),p+Vector2(22,17),p])
    if pressed:pointer_layer.draw_arc(p,23.,0.,TAU,40,Color("ffe196"),3.,true)
    pointer_layer.draw_colored_polygon(arrow,Color("ffffff"))
    pointer_layer.draw_polyline(arrow,Color("123430"),2.,true)

func hover(target:Vector2,n:int) -> void:
    var start:=game.hud.pointer
    for j:int in n:
        var e:=InputEventMouseMotion.new()
        e.position=start.lerp(target,smoothstep(0.,float(n),j+1.))
        e.relative=e.position-game.hud.pointer
        game._unhandled_input(e)
        pointer_layer.queue_redraw()
        await frames(1)

func demonstrate() -> void:
    recording=true
    var h:=game.hud
    var clock:=game.clock
    var w:=game.state
    var centre:=h.size*.5
    pointer_layer=Control.new()
    pointer_layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
    h.add_child(pointer_layer)
    pointer_layer.draw.connect(draw_pointer)
    pointer_layer.visible=false
    aim(Vector2(-6.35,10.7),Vector2(-8.45,6.2),-.36)
    await frames(67)
    control(true)
    h.pointer=centre
    pointer_layer.visible=true
    await hover(h.hits["speed"].get_center(),34)
    for n:int in 4:
        pressed=true
        click("speed")
        pointer_layer.queue_redraw()
        await frames(6)
        pressed=false
        pointer_layer.queue_redraw()
        await frames(11)
    await hover(centre+Vector2(-213,-22),25)
    control(false)
    pointer_layer.visible=false
    for n:int in 39:
        var e:=InputEventMouseMotion.new()
        e.relative=Vector2(2.*sin(n*PI/39.),-.32)
        game._unhandled_input(e)
        await frames(1)
    await frames(52)
    aim(Vector2(1.5,11.5),Vector2(-3,11),-.24)
    w.experience[1]=3
    for z:int in [11,10,9,8]:
        var cell:=V.cell(Vector2(-3,z))
        w.survey[cell]=1
        test(clock.paint(cell,1),"demonstration spade job")
    await frames(135)
    for rate:int in [0,6]:
        aim(V.SPAWN,Vector2(0.,18.),-.23,false)
        clock.rate=rate
        await frames(9)
        game.test_move=Vector2.UP
        await frames(74)
        game.test_move=Vector2.ZERO
        print("DEMO ",clock.speed(),"x walked ",w.player.distance_to(V.SPAWN))
    clock.rate=0
    await frames(20)
