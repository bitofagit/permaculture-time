extends "res://tests/controls.gd"
## Keep the full course, the goggle map and the input path in agreement.
const C:=W.Ings.Links
const B:=W.Turf

func photo(label:String)->void:
    var path:=OS.get_environment("MOSSBECK_SHOTS")
    if path=="" or DisplayServer.get_name()=="headless":return
    game.present(.033)
    game.hud.queue_redraw()
    for i:int in 6:await RenderingServer.frame_post_draw
    check(root.get_texture().get_image().save_png(path.path_join(label+".png"))==OK,"capture "+label)

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files("user://qa/moor-ridge-"+str(Time.get_ticks_usec()))
    game.front_open()
    game.command("quick")
    var w:=game.state
    var r:=game.rides
    var g:=r.golf
    w.minute=680
    check(C.ORDER.size()==9 and C.GREENS.size()==9 and C.TEES.size()==9,"nine distinct holes")
    check(C.MASK==C.surface.get_size(),"full survey is available")
    var slope:=0.
    for i:int in range(6,9):
        var tee:=C.TEES[i]
        var pin:=C.GREENS[i]
        check(V.Reach.bounded(tee) and V.Reach.bounded(pin),"inside the parish "+str(i))
        check(B.zone(tee)==B.FAIRWAY and B.zone(pin)==B.GREEN,"mowing plan for "+C.NAMES[i])
        check(pin.distance_to(tee)>110.,"a longer approach on "+C.NAMES[i])
        for j:int in 142:
            var p:=tee.lerp(pin,j/142.)
            var q:=tee.lerp(pin,(j+1)/142.)
            slope=maxf(slope,absf(V.point(q).y-V.point(p).y)/q.distance_to(p))
        game.travel(tee)
        for j:int in 9:game.present(.033)
        game.action(KEY_E)
        check(g.playing and g.hole==i and r.eye.current,"start at "+C.NAMES[i])
        if not g.playing:
            game.finish(1)
            return
        r.tick(w,game.estate,game.grove,.04,Vector2.ZERO)
        await photo(C.NAMES[i])
        for j:int in 8:
            if g.stage==g.Stage.HOLED:break
            game.action(KEY_SPACE)
            for n:int in roundi(g.range_mark*1.3*60.):r.tick(w,game.estate,game.grove,1./60.,Vector2.ZERO)
            game.action(KEY_SPACE)
            for n:int in 221:r.tick(w,game.estate,game.grove,1./60.,Vector2.ZERO)
        check(g.completed==1 and g.total>=2,"several strokes to reach "+C.NAMES[i])
        game.action(KEY_SPACE)
        check(g.hole==C.ORDER[C.ORDER.find(i)+1],"carry on to next tee")
        game.action(KEY_Q)
        check(not g.playing and game.hud.menu=="","leave on foot")
    print("Maximum rise per metre ",slope)
    check(slope<.75,"no steps across the hillside")
    game.travel(C.TEES[7])
    game.action(KEY_E)
    g.heading=0.
    g.strike()
    g.power=1.
    g.strike()
    for n:int in 221:r.tick(w,game.estate,game.grove,1./60.,Vector2.ZERO)
    check(g.lost and g.lie==C.TEES[7],"out of bounds plays again at the previous lie")
    game.action(KEY_Q)
    game.travel(C.GREENS[7])
    game.present(.04)
    check(game.save_present("one"),"save above the old map edge")
    game.files.scan()
    check(game.load_present("one") and w.player==C.GREENS[7],"return to the ridge green")
    print("RIDGE ",passed," failed=",failed)
    game.finish(int(failed))
