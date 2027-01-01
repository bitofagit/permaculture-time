extends "res://tests/controls.gd"
## Approach the quad on foot from the yard. Inheritance still starts
## within reach. Neither route needs the farm book to mount.
const I:=W.Ings

func frame(label:String)->void:
    for i:int in 6:game.present(.035)
    var folder:=OS.get_environment("MOSSBECK_SHOTS")
    if folder!="" and DisplayServer.get_name()!="headless":
        game.hud.queue_redraw()
        for i:int in 5:await process_frame
        root.get_texture().get_image().save_png(folder.path_join(label+".png"))

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    var w:=game.state
    var r:=game.rides
    var c:=game.cam
    var initial:=w.snapshot()
    for route:String in ["quick","story"]:
        var story:=route=="story"
        if story:w.restore(initial)
        game.start_files(OS.get_user_data_dir().path_join("test-farms/quad-"+str(Time.get_ticks_usec())))
        game.front_open()
        game.command(route)
        if story:game.command("story_skip")
        await frame(route+"_start")
        var bike:=w.ings.parks[I.QUAD]
        if not story:
            var margin:=V.lane(bike.x)-bike.y
            check(bike.x<V.MABEL.x-2. and margin>1.9 and margin<3., "quad on the lane edge beyond Mabel")
            check(game.local_target()<0 and not game.hud.climb_hint.contains("Ride Quad bike"),"gate free of the ride prompt")
            c.yaw=(bike-w.player).angle_to(Vector2.UP)
            c.movement=Vector2.UP
            for step:int in 100:
                c.step(w,game.grove,1./60.)
                if w.player.distance_to(bike)<1.8:break
            c.movement=Vector2.ZERO
            await frame("lane")
        var seat:=V.point(bike)+Vector3.UP*.75
        print(route," ",w.player," quad ",bike," hint ",game.hud.climb_hint," context ",game.hud.context)
        check(c.current and c.is_position_in_frustum(seat),route+" quad in shot")
        check(game.grove.clear_position(bike) and r.access(bike,game.estate,game.grove,0.),route+" clear parking")
        check(game.hud.climb_hint.contains("Ride Quad bike") and game.local_target()==I.QUAD,route+" ride prompt in reach")
        var yaw:=c.yaw
        c.yaw+=PI
        check(game.local_target()<0,route+" can face away to jump")
        c.yaw=yaw
        game.hud.packet=0
        check(game.local_target()<0,route+" can plant by the quad")
        game.hud.packet=-1
        if story:game.pad_button(JOY_BUTTON_A,true)
        else:game.action(KEY_E)
        check(r.id==I.QUAD and r.eye.current,route+" mounted")
        if r.id!=I.QUAD:continue
        await frame(route+"_mounted")
        # The downhill approach can launch the quad before full throttle
        # bites. Check clearance and top speed once we have traction again.
        for i:int in 210:
            r.tick(w,game.estate,game.grove,1./60.,Vector2.UP)
            if w.player.distance_to(bike)>21. and r.speed>19.:break
        print(route," reached ",w.player," speed ",r.speed)
        check(w.player.distance_to(bike)>21. and r.speed>19.,route+" ride straight out")
        if not story:check(w.player.x<V.BARN.x and absf(w.player.y-V.lane(w.player.x))<3.,"ride down the lane past the house")
        # A hill can now lift us during the old fixed-time approach.
        # Wait for tyre contact before asking to dismount.
        for j:int in 150:
            if not r.flying:break
            r.tick(w,game.estate,game.grove,1./60.,Vector2.ZERO)
        check(not r.flying,route+" back on tyres")
        game.action(KEY_Q)
        check(r.id<0 and c.current,route+" dismount")
        var parked:=w.ings.parks[I.QUAD]
        var heading:=w.ings.headings[I.QUAD]
        check(game.save_present("resume"),route+" save")
        w.ings=I.new()
        game.files.scan()
        check(game.load_present("resume") and w.ings.parks[I.QUAD]==parked and w.ings.headings[I.QUAD]==heading,route+" parked position and heading survive reload")
        game.ride_start(I.QUAD)
        game.action(KEY_R)
        check(w.player==I.START[I.QUAD] and r.yaw==0.,route+" hay jump recovery")
        game.action(KEY_Q)
    print("QUAD START ",passed," failed=",failed)
    game.finish(int(failed))
