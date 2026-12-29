extends "res://tests/controls.gd"
const I:=W.Ings
const C:=I.Links

func view(label:String)->void:
    game.present(.033)
    var path:=OS.get_environment("MOSSBECK_SHOTS")
    if path!="" and DisplayServer.get_name()!="headless":
        game.hud.queue_redraw()
        for i:int in 5:await process_frame
        root.get_texture().get_image().save_png(path.path_join("cup_"+label+".png"))

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files(OS.get_user_data_dir().path_join("test-farms/cup-"+str(Time.get_ticks_usec())))
    var w:=game.state
    var r:=game.rides
    var c:=r.cup
    var m:=c.map
    game.front_open()
    game.command("story")
    game.command("story_skip")
    game.action(KEY_E)
    game.pad_button(JOY_BUTTON_RIGHT_SHOULDER,true)
    check(r.id==I.QUAD and w.player==C.TEE and not c.running,"free ride shortcut")
    check(not I.owns(C.TEE),"no farm management on club grounds")
    var old:=w.ings.pack().slice(0,14)
    check(I.valid(old,V.Reach.MIN,V.Reach.MAX),"last release vehicle record accepted")
    var collisions:=0
    for i:int in m.points.size():
        for off:float in [-6.,0.,6.]:
            var q:=m.points[i]+m.tangent(m.metres[i]).orthogonal()*off
            if not r.access(q,game.estate,game.grove,0.) or r.water(q):
                print("Blocked at ",q)
                collisions+=1
    check(collisions==0,"clear racing lines "+str(collisions))
    var lane_clear:=true
    for x:int in range(10,128):
        var road:=Vector2(x,V.Reach.east_lane(x))
        if not r.access(road,game.estate,game.grove,0.) or r.water(road):
            print("Blocked lane at ",road)
            lane_clear=false
    check(lane_clear,"ride in from the garage without fast travel")
    await view("free")
    for i:int in 125:r.tick(w,game.estate,game.grove,1./30.,Vector2.UP)
    check(r.landed>=1 and not r.flying,"free ride jump")
    check(w.water.earth.tiles.size()>2,"paired tyre ruts")
    game.action(KEY_G)
    r.tick(w,game.estate,game.grove,.05,Vector2.UP)
    check(c.running and w.player==C.TEE and c.ready>2.9,"countdown holds throttle")
    await view("grid")
    game.action(KEY_Q)
    check(not c.running and r.id==I.QUAD,"retire to free ride")
    game.action(KEY_Q)
    check(r.id<0,"back to boots")
    game.action(KEY_F10)
    game.command("estate_rides")
    await view("book")
    game.command("estate_cup")
    check(c.running and r.id==I.QUAD,"race from farm book")
    c.ready=0.
    var f:=m.tangent(m.gate(1))
    var miss:=c.target()+f.orthogonal()*16.
    c.advance(miss-f,miss+f,f,20.,.05)
    c.advance(c.target()+f,c.target()-f,-f,20.,.05)
    check(c.gate==0,"skipped and backwards gates do not count")
    for j:int in 360:r.tick(w,game.estate,game.grove,1./30.,Vector2.UP)
    check(c.gate<5,"throttle alone cannot steer through the first dogleg")
    var earned:=c.gate
    var before_reset:=c.elapsed
    game.action(KEY_R)
    check(w.player.distance_to(C.GATES[earned])<.01 and c.gate==earned and c.elapsed==before_reset,"recover keeps clock")
    game.action(KEY_Q)
    game.action(KEY_G)
    var won:=w.ings.cup_wins
    var kits:=w.story.bundles
    var cabbage:=w.garden.ids["winter_cabbage"]
    var prior:=w.trade.barn[cabbage]
    var gates:=0
    var jump_pic:=false
    var fps:=maxi(30,int(OS.get_environment("TEST_FPS")))
    var digital:=OS.get_environment("CUP_KEYS")=="1"
    # No teleporting or setting gate state. Follow the visible line by
    # steering towards a point ahead, using the same throttle as the pad.
    for i:int in range(fps*128):
        var facing:=Vector2.UP.rotated(-r.yaw)
        var aim:=(m.at(c.progress+11.)-w.player).normalized()
        var steer:=clampf(facing.angle_to(aim)*1.34,-1.,1.)
        var request:=Vector2(steer,-1.).limit_length()
        if digital:request=Vector2(signf(steer) if absf(steer)>.14 else 0.,-1.)
        r.tick(w,game.estate,game.grove,1./fps,request)
        if i==4*fps:await view("launch")
        if r.flying and not jump_pic and w.player.distance_to(r.flight_origin)>6.:
            jump_pic=true
            await view("air")
        if gates!=c.gate:
            gates=c.gate
            print("GATE ",gates," place ",c.place," ",snappedf(c.elapsed,.01)," jumps ",c.jumps," deviation ",snappedf(c.line,.01))
            if gates in [3,7,11,15]:await view(str(gates))
        if c.done:break
        if c.line>28.:
            print("LOST ",w.player," ",c.target()," ",c.line," ",r.speed)
            break
    print("FINISH ",c.elapsed," rank ",c.place," pace ",c.trail," other times ",c.finishes," length ",m.length)
    check(c.done and gates==32 and c.jumps>=4,"two laps under live physics")
    check(c.place==1 and w.ings.cup_wins==won+1 and w.story.bundles==kits+1 and w.trade.barn[cabbage]==prior+3,"winner gets real seeds and veg")
    await view("finish")
    for i:int in 5:r.tick(w,game.estate,game.grove,.033,Vector2.ZERO)
    check(w.trade.barn[cabbage]==prior+3,"no duplicate payment")
    var best:=w.ings.cup_best
    game.action(KEY_Q)
    check(game.save_present("resume"),"save with turf damage")
    game.files.scan()
    w.ings=I.new()
    check(game.load_present("resume") and w.ings.cup_best==best and best>0 and w.ings.cup_wins>0 and w.trade.barn[cabbage]==prior+3 and w.story.bundles==kits+1 and w.water.earth.tiles.size()>2,"reload win, reward, personal best and ruts")
    # The same water clock heals churned turf and the home plot.
    w.water.earth.weather(w.water.earth.WASH+1,0)
    check(w.water.earth.tiles.is_empty(),"rain heals grass")
    for place:int in [2,3,4]:
        var carrot:=w.garden.ids["carrot"]
        var original:=w.trade.barn[carrot]
        c.start()
        c.ready=0.
        c.gate=31
        c.elapsed=82.
        for i:int in place-1:c.finishes[i]=81.
        var last:=m.tangent(0.)
        if c.advance(C.TEE-last,C.TEE+last,last,20.,.1):r.award(w)
        check(c.place==place and w.trade.barn[carrot]-original==(5 if place==2 else (2 if place==3 else 0)) and w.ings.cup_best==best,"place %d and previous record"%place)
    print("MOOR END ",passed," failed=",failed)
    game.finish(int(failed))
