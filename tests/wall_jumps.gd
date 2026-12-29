extends "res://tests/controls.gd"
const I:=W.Ings

func view(label:String)->void:
    game.present(.033)
    var path:=OS.get_environment("MOSSBECK_SHOTS")
    if path!="" and DisplayServer.get_name()!="headless":
        game.hud.queue_redraw()
        for i:int in 5:await process_frame
        root.get_texture().get_image().save_png(path.path_join(label+".png"))
func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files(OS.get_user_data_dir().path_join("test-farms/banks-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("story")
    game.command("story_skip")
    var s:=game.state
    var r:=game.rides
    var c:=game.cam
    var walls:=game.estate.intakes
    game.ride_start(I.QUAD)
    var launched:=0
    var total:=0
    var slow:=0
    for b:V.Banks.Bank in V.Banks.sites:
        var name:="boards" if b.timber else "bank"
        for signum:float in [1.,-1.]:
            var d:=b.normal*signum
            for fast:bool in [true,false]:
                var entry:=b.at-d*(b.run+1.1)
                r.seat(s,entry,atan2(-d.x,-d.y))
                r.speed=13.5 if fast else 4.2
                var peak:=0.
                var airborne:=false
                var cleared:=false
                for k:int in 125:
                    r.tick(s,game.estate,game.grove,1./30.,Vector2(0,-.67 if fast else -.2))
                    var delta:=(s.player-b.at).dot(d)
                    var height:=r.height-V.track_height(s.player)
                    peak=maxf(peak,height)
                    if r.flying and absf(delta)<1.7:airborne=true
                    if delta>3.3 and not r.flying:
                        cleared=true
                        break
                    if r.speed==0. or r.ride_out:break
                if fast:
                    total+=1
                    if airborne and cleared and peak>.055:launched+=1
                    else:print("MISS ",name," ",b.at," direction ",signum," ",s.player," lift ",snappedf(peak,.01)," speed ",r.speed)
                elif cleared:slow+=1
                else:print("SLOW ",name," ",b.at," direction ",signum," ",s.player)
        if b.at.distance_to(Vector2(-101,-344))<8. or b.at.distance_to(Vector2(-64,-344))<2.:
            r.seat(s,b.at+b.normal*10.,atan2(b.normal.x,b.normal.y))
            r.pitch=-.34
            await view(name)
    print("LAUNCHES ",launched,"/",total," low ",slow)
    check(total>60 and launched==total,"Fast runs over the wall in both directions")
    check(slow==total,"Low speed exits in both directions")
    for p:Vector2 in walls.gaps:
        for area:Rect2 in I.DEED:check(not area.grow(4.5).has_point(p),"Clear of deed "+str(p))
        check(game.estate.passable(p,.89) and not game.estate.hold_at(p).is_finite(),"Rubble has no hidden barrier "+str(p))
    print("OPENINGS ",walls.gaps.size())
    for i:int in walls.gaps.size():
        var centre:=walls.gaps[i]
        var from:=Vector2.RIGHT
        var normal:=Vector2.ZERO
        for k:int in 16:
            var walk:=from.rotated(k*PI/16.)
            if not walls.blocks_path(centre+walk*3.4,.25) or not walls.blocks_path(centre-walk*3.4,.25):continue
            normal=walk.orthogonal()
            break
        check(normal!=Vector2.ZERO,"Both wall ends remain "+str(i))
        for j:int in [1,-1]:
            var dir:=j*normal
            r.seat(s,centre-dir*4.,atan2(-dir.x,-dir.y))
            r.pitch=-.32
            if j==1:await view("rubble"+str(i))
            for k:int in 64:r.tick(s,game.estate,game.grove,1./30.,Vector2(0,-.34))
            check((s.player-centre).dot(dir)>2.4,"Driven through "+str(i)+" side "+str(j)+" "+str(s.player))
    check(walls.gaps.size()>=8,"Off-farm weathered sections")
    print("BANKS ",passed," failed=",failed)
    game.finish(int(failed))
