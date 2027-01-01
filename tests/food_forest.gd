extends "res://tests/controls.gd"
const N:=W.Parish
func see(tag:String)->void:
    for i:int in 5:game.present(.05)
    var folder:=OS.get_environment("MOSSBECK_SHOTS")
    if folder!="" and DisplayServer.get_name()!="headless":
        game.hud.queue_redraw()
        for j:int in 6:await process_frame
        root.get_texture().get_image().save_png(folder.path_join(tag+".png"))

func overlook(tag:String,offset:Vector3,aim:Vector3)->void:
    var folder:=OS.get_environment("MOSSBECK_SHOTS")
    if folder=="" or DisplayServer.get_name()=="headless":return
    var eye:=game.cam
    var old:=eye.global_transform
    var angle:=eye.fov
    var gate:=V.point(N.AT[N.ORCHARD])
    game.hud.hide()
    eye.global_position=gate+offset
    eye.fov=53.
    eye.look_at(gate+aim,Vector3.UP)
    for j:int in 6:await process_frame
    root.get_texture().get_image().save_png(folder.path_join(tag+".png"))
    eye.global_transform=old
    eye.fov=angle
    game.hud.show()

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files("user://qa/pdc-"+str(Time.get_ticks_usec()))
    game.front_open()
    game.command("quick")
    var w:=game.state
    var h:=game.hud
    var c:=game.cam
    var initial:=w.snapshot()
    game.action(KEY_F10)
    await see("farmbook")
    if h.hits.has("estate_pdc_visit") and h.hits.has("estate_tab4"):
        var visit:Rect2=h.hits["estate_pdc_visit"]
        var rooms:Rect2=h.hits["estate_tab4"]
        check(not visit.intersects(rooms),"course and rooms have separate buttons")
    game.command("estate_pdc_visit")
    await see("gate")
    await overlook("croft",Vector3(14,12,-5),Vector3(5,1.5,6.7))
    await overlook("path",Vector3(.2,1.64,3.5),Vector3(8.6,2.18,3.6))
    check(game.local_target()==game.CALL_ID+N.ORCHARD,"meet Rani at her gate")
    game.action(KEY_E)
    await see("join")
    check(h.estate_tab==7 and h.speaker==N.ORCHARD and w.parish.heard(N.ORCHARD),"Rani still counts for the parish")
    game.command("estate_pdc_join")
    check(w.parish.enrolled and w.parish.course==0,"enrol")
    check(not w.parish.answer(w.player,0,N.RIGHT[0]),"no credit from gate")
    for i:int in 6:
        var pos:=N.AT[N.ORCHARD]+N.STATIONS[i]
        c.yaw=(pos-w.player).angle_to(Vector2.UP)
        c.movement=Vector2.UP
        for step:int in 210:
            c.step(w,game.grove,1./60.)
            if w.player.distance_to(pos)<.36:break
        c.movement=Vector2.ZERO
        for j:int in 15:c.step(w,game.grove,1./60.)
        print("Stop ",i," at ",w.player," wanted ",pos)
        check(w.player.distance_to(pos)<.6 and game.local_target()==game.COURSE_ID+i,"walk to stop "+str(i+1))
        if game.local_target()!=game.COURSE_ID+i:game.travel(pos)
        h.deed_left=0.
        await see("forest"+str(i))
        game.action(KEY_E)
        check(h.estate_tab==9 and h.course_stop==i,"open lesson "+str(i+1))
        if i==3:await see("question")
        game.command("estate_pdc_a" if N.RIGHT[i] else "estate_pdc_b")
        check(w.parish.course==i and h.rethink,"hint before retry")
        game.command("estate_pdc_b" if N.RIGHT[i] else "estate_pdc_a")
        game.command("estate_pdc_b" if N.RIGHT[i] else "estate_pdc_a")
        check(w.parish.course==i+1 and not h.rethink,"record once")
        if i==5:await see("complete")
        check(game.files.valid_world(w.snapshot()),"valid save")
        if i==5:game.command("estate_pdc_home")
        else:game.command("estate_pdc_walk")
    check(w.player==V.SPAWN and h.menu=="","walk home")
    var final:=w.snapshot()
    w.restore(initial)
    check(not w.parish.enrolled and w.parish.course==0,"restore old farm")
    w.restore(final)
    check(w.parish.enrolled and w.parish.course==6,"field notes persist")
    var bad:=w.parish.pack()
    if bad.size()==10:bad[9]=7
    check(not N.valid(bad,w.day()),"reject invalid progress")
    print("FOOD FOREST ",passed," failed=",failed)
    game.finish(int(failed))
