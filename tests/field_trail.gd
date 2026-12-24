extends "res://tests/field_course.gd"
## Drive the real walker down the gold trail without teleporting or using
## the general route finder in the course test. Rebuild the route from
## each fresh sighting as a player would. Exercise all three approaches.
func follow_marks(target:int,tag:String)->bool:
    for j:int in 400:
        if v.guidance()!=target:return false
        var to:=v.owl_point if target==v.TUTOR else v.sites[target]
        var offset:=to-v.eye.position
        var can_stand:=v.clear_line(v.eye.position,to) and offset.length()<3.05
        if can_stand:
            v.yaw=atan2(-offset.x,-offset.z)
            v.pitch=atan2(offset.y,Vector2(offset.x,offset.z).length())
            for k:int in 6:v.tick(1./30.,Vector2.ZERO,false)
            if (v.contact if target==v.TUTOR else v.focus==target):return true
        var trail:=v.trail
        var d:=Vector2(to.x,to.z)-v.feet
        if trail.goal==target and not trail.near and trail.path.size()>=2:
            for k:int in range(1,trail.path.size()):
                d=trail.path[k]-v.feet
                if d.length()>.52:break
        v.tick(1./30.,d.normalized().rotated(v.yaw),false)
    printerr("STUCK ",tag," ",target," at ",v.feet," path ",v.trail.path.slice(0,4))
    return false

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.captured=true
    game.skip_exit_save=true
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.away=false
    game.front_open()
    game.command("modes")
    game.command("pick8")
    var h:=game.hud
    var before:=game.state.snapshot()
    for n:int in 12:
        for approach:int in [-1,0,1]:
            game.command("case_pick"+str(n))
            game.command("case_fly")
            v=h.visit
            var label:=v.lesson.place+" "+str(approach)+" "
            var thread:=v.thread_card
            for i:int in 4:check(i in thread.order,label+"site "+str(i))
            check(v.lesson.pair.x in thread.order.slice(0,3) and v.lesson.pair.y in thread.order.slice(0,3),label+"both pieces of proof")
            for changed:bool in [true,false]:
                var b:=thread.balance(changed)
                check(mini(b.y,b.z)>=0 and thread.after(changed) in range(9),label+"bounded example")
            check(thread.after(true)!=thread.after(false),label+"meaningful comparison")
            for i:int in 245:v.tick(1./30.,Vector2(approach*.92,0),false)
            check(v.total()==0 and not v.can_model() and v.guidance()==thread.order[0],label+"one first question")
            v.toggle()
            v.tick(.05,Vector2.ZERO,false)
            check(not v.trail.tracks.visible and not v.trail.traces.visible,label+"plain sight")
            v.toggle()
            for i:int in 13:v.tick(1./30.,Vector2.ZERO,false)
            var valid:=true
            for i:int in 3:
                var spot:=thread.order[i]
                var arrived:=follow_marks(spot,label)
                check(arrived,label+"walk "+str(i))
                if not arrived:
                    valid=false
                    break
                check(v.total()==i,label+"walking gives no free reading")
                v.interact(true)
                for step:int in 42:v.tick(1./30.,Vector2.ZERO,false)
                check(v.done(spot),label+"file "+str(i))
                if not v.done(spot):
                    valid=false
                    break
            if valid:
                check(v.trail.traces.visible and v.can_model() and v.strong(),label+"links unlocked")
                var t:=v.remaining
                game.command("case_notes")
                game.command("case_diagram")
                game.command("case_experiment")
                v.tick(.1,Vector2.ONE,false)
                check(v.diagram and v.experiment and v.remaining==t and not v.trail.tracks.visible,label+"paper only")
                game.command("case_experiment")
                game.command("front_back")
                check(not v.diagram and not v.experiment and v.screen==v.NOTES,label+"close inside cover")
                game.command("case_resume")
                check(follow_marks(v.TUTOR,label) and v.remaining>0.,label+"return to Lint within time")
                print("CLOCK ",label," ",60.-v.remaining)
            game.command("case_atlas")
            await process_frame
    check(game.state.snapshot()==before,"farm preserved")
    print(passed," trail checks passed")
    game.finish(2 if failed else 0)
