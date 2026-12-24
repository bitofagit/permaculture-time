extends "res://tests/field_course.gd"
## Optional endurance run. By default simulate at speed. Set
## MOSSBECK_REALTIME=1 for real-time, 30 Hz, several layouts in succession.
## Use a dedicated process. No audio, window, live controller or save files.
var live:=OS.get_environment("MOSSBECK_REALTIME")=="1"
var frames_run:=0
var started:=0
var lap:=0
var laps:=1
var capacity:=0
var standing:=0
const FPS:=30

func advance(stick:Vector2=Vector2.ZERO)->void:
    var fill:=stick.limit_length()
    if not fill.is_zero_approx():
        fill=fill.normalized()*(game.DEAD+fill.length()*(1.-game.DEAD))
    game.pad_axes[0]=fill.x
    game.pad_axes[1]=fill.y
    game._process(1./FPS)
    frames_run+=1
    if live:
        var wait:=started+roundi(1000.*frames_run/FPS)-Time.get_ticks_msec()
        if wait>0:OS.delay_msec(wait)
        await process_frame
    elif frames_run%240==0:await process_frame

func hold(n:int)->void:
    for j:int in n:await advance()

func button(slot:int,down:bool)->void:
    var b:=game.hud.bindings.primary(game.pad_scope(),slot)
    game.dispatch_code(b,down)

func tap(slot:int)->void:
    button(slot,true)
    button(slot,false)

func follow(target:Vector3)->bool:
    # Choose a reachable place to observe from. Only sticks move the feet.
    footpaths()
    var best:=INF
    var goal:=Vector2i.ZERO
    for tile:Vector2i in routes:
        var spot:=Vector2(tile)*.5
        var dist:=spot.distance_to(Vector2(target.x,target.z))
        if dist<1.82 or dist>3.11:continue
        var cost:=spot.distance_to(v.feet)+absf(dist-2.49)*2.
        if cost<best and v.clear_line(Vector3(spot.x,1.61,spot.y),target):
            best=cost
            goal=tile
    if best==INF:return false
    var path:Array[Vector2]=[]
    while routes[goal]!=goal:
        path.push_front(Vector2(goal)*.5)
        goal=routes[goal]
    for point:Vector2 in path:
        for j:int in 20:
            var dir:=point-v.feet
            if dir.length()<.133:break
            await advance((dir.rotated(v.yaw)*2.4).limit_length())
        if v.feet.distance_to(point)>.25:return false
    await hold(10)
    # Aim via the right stick, including the cubic-feeling response curve.
    for j:int in 74:
        var delta:=target-v.eye.position
        var angle:=Vector2(wrapf(v.yaw-atan2(-delta.x,-delta.z),-PI,PI),v.pitch-atan2(delta.y,Vector2(delta.x,delta.z).length()))
        if angle.length()<.009:break
        var amount:=sqrt(minf(1.,angle.length()/(.00285*754.*game.cam.look_gain/FPS)))
        var r:=angle.normalized()*(game.DEAD+amount*(1.-game.DEAD))
        game.pad_axes[2]=r.x
        game.pad_axes[3]=r.y
        await advance()
    game.pad_axes[2]=0.
    game.pad_axes[3]=0.
    await hold(3)
    return true

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.captured=true
    game.skip_exit_save=true
    game.away=false
    game.front_open()
    game.command("modes")
    game.command("pick8")
    var h:=game.hud
    var before:=game.state.snapshot()
    var names:Array[String]=["Nintendo Switch Pro Controller","Xbox Wireless Controller","DualSense Wireless Controller"]
    var requested:=OS.get_environment("MOSSBECK_LAPS").to_int()
    laps=clampi(requested,1,3)
    started=Time.get_ticks_msec()
    for pass_id:int in laps:
        lap=pass_id
        game.pad_reset()
        h.bindings.connect_pad(names[lap])
        h.pad_active=true
        for n:int in 12:
            var id:=posmod(n*5+lap*4,12)
            h.high=(n+lap)%2==0
            game.command("case_atlas")
            game.command("case_pick"+str(id))
            game.command("case_fly")
            v=h.visit
            var card:=v.lesson
            var label:=str(lap)+" "+card.place+" "
            print("FLY ",label," frame ",frames_run," device ",h.bindings.family)
            for i:int in 234:
                await advance(Vector2(.43*sin(i*.04+lap),-.22))
            check(v.free_at(v.feet) and not v.airborne,label+"landing")
            tap(JOY_BUTTON_BACK)
            var at:=v.remaining
            await hold(23)
            check(v.remaining==at and v.screen==v.NOTES,label+"clock paused")
            tap(JOY_BUTTON_B)
            for i:int in [card.pair.x,card.pair.y]:
                if not await follow(v.sites[i]) or v.focus!=i:
                    printerr("STUCK ",label,i," ",v.feet," ",v.focus)
                    failed=true
                    break
                button(JOY_BUTTON_A,true)
                await hold(44)
                button(JOY_BUTTON_A,false)
                check(v.done(i),label+v.name_of(i))
            if v.screen==v.FIELD and v.strong():
                var reachable:=await follow(v.owl_point)
                check(reachable and v.contact,label+"tutor reached in time")
                if reachable and v.contact:
                    tap(JOY_BUTTON_A)
                    check(v.screen==v.CAUSE,label+"in conversation")
                    await hold(31)
                    game.command("case_reason"+str(card.diagnosis))
                    game.command("case_fix"+str(card.remedy))
                    check(v.solved(),label+"solution")
                    game.command("case_resume")
            # Keep surveying until timeout. Repeated focus changes and
            # cycling the optics expose stale camera and input state.
            for i:int in 1810:
                if v.screen!=v.FIELD:break
                if i%137==0:tap(JOY_BUTTON_RIGHT_SHOULDER)
                if i%307==0:tap(JOY_BUTTON_X)
                game.pad_axes[2]=.49*sin(i*.025)
                game.pad_axes[3]=.27*cos(i*.021)
                await advance()
            game.pad_axes.fill(0.)
            check(v.time_over and v.screen==v.TIME,label+"timer expired")
            game.command("case_casual")
            await hold(12)
            game.command("case_leave")
            await process_frame
            await process_frame
            var count:=int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
            if standing==0:standing=count
            capacity=maxi(capacity,count)
            check(absi(count-standing)<6 and game.vista.current,label+"scene released")
            print("DONE ",label," frame ",frames_run," remaining nodes ",count," elapsed ms ",Time.get_ticks_msec()-started)
    check(before==game.state.snapshot(),"farm unchanged through all visits")
    check(h.course.grades.size()==12,"all lessons credited")
    print("ENDURANCE ",frames_run," frames, ",laps*12," visits, ",passed," checks, ",capacity," peak nodes after exit, failed=",failed)
    game.finish(2 if failed else 0)
