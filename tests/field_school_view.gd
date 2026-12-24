extends "res://tests/seedbed_view.gd"
const Visit:=preload("res://render_3d/inspector.gd")

func approach(v:Visit,i:int)->void:
    var target:=v.owl_point if i==4 else v.sites[i]
    for j:int in 12:
        var point:=Vector2(target.x,target.z)+Vector2.DOWN.rotated(j*PI/6.)*2.45
        if not v.free_at(point):continue
        var start:=Vector3(point.x,1.61,point.y)
        if not v.clear_line(start,target):continue
        v.feet=point
        var diff:=target-start
        v.yaw=atan2(-diff.x,-diff.z)
        v.pitch=atan2(diff.y,2.45)
        v.tick(.02,Vector2.ZERO,false)
        if (v.contact if i==4 else v.focus==i):return
    check(false,"approach "+str(i))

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
    game.front_action("case_atlas")
    await see("atlas")
    var h:=game.hud
    for n:int in 12:
        game.command("case_pick"+str(n))
        if n in [4,11]:await see("atlas"+str(n))
        game.command("case_fly")
        var v:=h.visit
        v.elapsed=4.09
        await see("air"+str(n))
        v.elapsed=7.5
        await frames(15)
        if n in [2,3,5,6,7,9,11]:await see("yard"+str(n))
        if n==3:
            approach(v,4)
            v.interact(true)
            await see("hint")
            game.command("case_lead")
        for i:int in [v.lesson.pair.x,v.lesson.pair.y]:
            approach(v,i)
            if n in [1,2,3,5,7,9]:v.select(v.required(i))
            if n<2 and i==3:
                v.zoom(5.)
                await see("bean"+str(n))
                v.zoom(-6.)
            v.interact(true)
            for j:int in 42:v.tick(1./30.,Vector2.ZERO,false)
            if n in [1,2,3,5,6,7,9,10] and i==v.lesson.pair.x:await see("scan"+str(n))
            if n==9 and i==1:await see("wilt")
        v.flash=0.
        if n in [0,3,6,8,9,11]:
            game.command("case_map")
            await see("map"+str(n))
            check(v.screen==v.CHART and h.hits.has("case_entries"),"map opens")
            game.command("case_entries")
            await frames(3)
            game.command("case_resume")
        if n==9:
            v.notes()
            await see("book")
            v.notes()
        approach(v,4)
        if n in [0,3,9]:await see("bird"+str(n))
        v.interact(true)
        check(v.screen==v.CAUSE,"opening "+str(n))
        if n in [0,3,6,9]:await see("why"+str(n))
        if n==6:
            game.command("case_reason0")
            game.command("case_fix0")
            await see("rethink")
            game.command("case_rethink")
        game.command("case_reason"+str(v.lesson.diagnosis))
        if n in [3,6,8,9]:await see("plan"+str(n))
        game.command("case_fix"+str(v.lesson.remedy))
        check(v.solved(),"lesson "+str(n))
        if n in [2,8,9,11]:await see("solved"+str(n))
        game.command("case_link")
        await see("pair"+str(n))
        check(h.linking and h.hits.has("case_partner"),"compare "+str(n))
        game.command("case_link_back")
        game.command("case_trial")
        v=h.visit
        v.elapsed=7.5
        await frames(15)
        if n in [3,7,9]:await see("return"+str(n))
        for i:int in [v.lesson.pair.x,v.lesson.pair.y]:
            approach(v,i)
            v.interact(true)
            for j:int in 42:v.tick(1./30.,Vector2.ZERO,false)
            if i==v.lesson.pair.x and n in [2,3,7,8,10]:await see("flag"+str(n))
            if n==9 and i==1:await see("recovery")
        if n in [3,7,10]:
            game.command("case_map")
            await see("chart"+str(n))
            game.command("case_resume")
            v.notes()
            await see("pages"+str(n))
            v.notes()
        approach(v,4)
        v.interact(true)
        if n in [3,6,10]:await see("conclude"+str(n))
        game.command("case_reason"+str(v.lesson.diagnosis))
        check(v.solved() and h.course.returns.has(v.lesson.key),"revisit "+str(n))
        if n in [3,10]:await see("results"+str(n))
        game.command("case_atlas")
        await frames(2)
    await see("complete")
    game.command("case_pick11")
    game.command("case_review")
    await see("review")
    game.command("case_compare")
    await see("comparison")
    game.command("case_review")
    game.command("case_level")
    game.command("case_pick3")
    await see("independent")
    game.command("case_fly")
    var yard:=h.visit
    yard.elapsed=7.5
    await frames(16)
    for i:int in [0,1,2]:
        approach(yard,i)
        yard.interact(true)
        for j:int in 42:yard.tick(1./30.,Vector2.ZERO,false)
    approach(yard,4)
    yard.interact(true)
    game.command("case_offer0")
    game.command("case_offer1")
    await see("evidence")
    game.command("case_present")
    await see("objection")
    game.command("case_revise")
    game.command("case_offer2")
    game.command("case_present")
    game.command("case_reason0")
    game.command("case_fix2")
    check(yard.solved() and h.course.independent.has("turn"),"selected and revised evidence")
    await see("seal")
    game.command("case_atlas")
    await see("ledger")
    game.finish(2 if failed else 0)
