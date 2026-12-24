extends "res://tests/field_controls.gd"
## Synthetic events exercise the same hits as clicks in the field book.
func run()->void:
    game=Game.new()
    root.add_child(game)
    root.add_child(TestInput.new())
    game.skip_exit_save=true
    game.away=false
    var folder:=ProjectSettings.globalize_path("user://trails-"+str(Time.get_ticks_usec()))
    game.start_files(folder)
    game.front_open()
    var h:=game.hud
    h.bindings.connect_pad("8BitDo Pro 3")
    h.pad_name=h.bindings.device_name
    game.command("modes")
    game.command("pick8")
    game.command("case_pick3")
    game.command("case_fly")
    var v:=h.visit
    v.elapsed=7.6
    for i:int in 22:await process_frame
    game.away=false
    axis(JOY_AXIS_RIGHT_X,.28)
    axis(JOY_AXIS_RIGHT_X,0.)
    await see()
    check(v.guidance()==2 and v.trail.goal==2 and v.trail.tracks.visible,"begin with damage")
    tap(JOY_BUTTON_BACK)
    await see()
    var frozen:=v.remaining
    await choose("case_diagram")
    check(v.diagram and not h.hits.has("case_experiment"),"no solution on first page")
    tap(BACK)
    await see()
    check(not v.diagram and v.screen==v.NOTES,"back to notebook")
    await choose("case_resume")
    for i:int in [2,0,1]:
        check(v.guidance()==i,"next question "+str(i))
        await look(v,i)
        push(OKAY,true)
        for j:int in 42:await process_frame
        push(OKAY,false)
        check(v.done(i),"observed "+str(i))
    check(v.guidance()==v.TUTOR and v.remaining<frozen,"gold leads to owl")
    tap(JOY_BUTTON_DPAD_DOWN)
    await see()
    frozen=v.remaining
    await choose("case_diagram")
    await choose("case_experiment")
    check(v.diagram and v.experiment and v.remaining==frozen,"D-pad experiment freezes clock")
    await click("case_experiment")
    check(not v.experiment and v.remaining==frozen,"mouse undoes a change")
    await click("case_diagram")
    check(v.screen==v.CHART and not v.diagram,"map remains open")
    await click("case_resume")
    game.command("case_atlas")
    game.command("case_level")
    game.command("case_fly")
    v=h.visit
    v.elapsed=7.6
    for i:int in 17:await process_frame
    check(v.independent and v.guidance()==-1 and not v.trail.tracks.visible and not v.experiment,"independent clean entry")
    game.command("case_pin1")
    await see()
    check(v.trail.goal==1 and v.trail.tracks.visible,"independent explicit pin")
    for i:int in [1,2]:
        await look(v,i)
        v.interact(true)
        for j:int in 42:await process_frame
        v.interact(false)
    check(v.strong() and not v.can_model() and not v.trail.traces.visible,"no leak of independent answer")
    game.command("case_atlas")
    print(checks," trail input checks, failed=",failed)
    game.finish(2 if failed else 0)
