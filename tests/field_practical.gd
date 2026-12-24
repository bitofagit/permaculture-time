extends "res://tests/inspector_endurance.gd"
## Search the whole plot and return for each comparison. A synthetic
## route is a reachability check, never a measure of human reading time.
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
    game.command("case_atlas")
    game.command("case_level")
    var h:=game.hud
    var before:=game.state.snapshot()
    var names:Array[String]=["8BitDo Pro 3","DualSense Wireless Controller","Xbox Wireless Controller"]
    started=Time.get_ticks_msec()
    for n:int in 12:
        game.pad_reset()
        h.bindings.connect_pad(names[n%3])
        h.pad_active=true
        h.high=n%2==0
        game.command("case_pick"+str(n))
        game.command("case_fly")
        for stage:int in 2:
            v=h.visit
            if not v:game.finish(2);return
            var card:=v.lesson
            var label:=card.place+(" return " if stage else " practical ")
            check(v.independent!=bool(stage) and v.relaxed==bool(stage),label+"interview type")
            await hold(243)
            var order:Array[int]=[]
            # Visit the closest unfinished site. Movement still has to
            # navigate the fences, walk the path, turn and expose the lens.
            for k:int in v.target_count():
                var i:=-1
                var d:=INF
                for j:int in 4:
                    if j in order or not v.active(j):continue
                    var r:=v.eye.position.distance_to(v.sites[j])
                    if r<d:
                        i=j
                        d=r
                order.append(i)
                if not await follow(v.sites[i]) or v.focus!=i:
                    printerr("STUCK ",label,i," at ",v.feet," focus ",v.focus," seconds ",v.remaining)
                    game.finish(2)
                    return
                for j:int in v.FOCUS.size():
                    if v.optic==v.required(i):break
                    tap(JOY_BUTTON_RIGHT_SHOULDER)
                button(JOY_BUTTON_A,true)
                await hold(43)
                button(JOY_BUTTON_A,false)
                check(v.done(i) and v.optic==v.required(i),label+v.name_of(i))
                tap(JOY_BUTTON_BACK)
                var remaining:=v.remaining
                await hold(89)
                check(v.screen==v.NOTES and v.remaining==remaining,label+"review pauses timer")
                tap(JOY_BUTTON_B)
                await hold(4)
            tap(JOY_BUTTON_DPAD_DOWN)
            await hold(53)
            check(v.screen==v.CHART and v.track.size()<=v.TRAIL_LIMIT,label+"map trail")
            tap(JOY_BUTTON_B)
            await hold(4)
            tap(JOY_BUTTON_Y)
            var reached:=await follow(v.owl_point)
            if not reached or not v.contact:
                printerr("STUCK ",label," owl ",v.feet," ",v.contact," ",v.remaining)
                game.finish(2)
                return
            tap(JOY_BUTTON_A)
            await hold(30)
            check(v.screen==(v.CAUSE if stage else v.EVIDENCE),label+"meet Lint")
            if not stage:
                var weak:=0
                while weak==card.pair.x or weak==card.pair.y:weak+=1
                game.command("case_offer"+str(weak))
                game.command("case_offer"+str(card.pair.x))
                game.command("case_present")
                await hold(91)
                check(v.screen==v.QUERY and v.challenge==weak,label+"question")
                game.command("case_revise")
                game.command("case_offer"+str(card.pair.y))
                game.command("case_present")
                await hold(30)
            game.command("case_reason"+str(card.diagnosis))
            await hold(63)
            if not stage:game.command("case_fix"+str(card.remedy))
            await hold(95)
            check(v.solved(),label+"approved")
            print("WALKED ",label,"sites ",order," field seconds ",v.elapsed-v.FLIGHT," frames ",frames_run)
            game.command("case_atlas" if stage else "case_trial")
            await process_frame
            await process_frame
        var count:=int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
        if standing==0:standing=count
        check(absi(count-standing)<6 and game.vista.current,"garden released")
    check(game.state.snapshot()==before,"no farm changes")
    check(h.course.grades.size()==12 and h.course.returns.size()==12 and h.course.independent.size()==12,"full record")
    print("PRACTICAL ",passed," tests, ",frames_run," frames, failed=",failed)
    game.finish(2 if failed else 0)
