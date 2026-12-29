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
    game.start_files(OS.get_user_data_dir().path_join("test-farms/river-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("story")
    game.command("story_skip")
    var s:=game.state
    var r:=game.rides
    var c:=game.cam
    game.action(KEY_E)
    check(r.id==I.QUAD,"Story quad")
    game.present(.03)
    game.action(KEY_F)
    var h:=s.trailer
    check(h.hitched,"Hitch in the orchard")
    print("hitch ",r.flash," ",h.axle)
    var count:=s.holding.logs
    s.garden.basket[0]=3
    game.action(KEY_C)
    game.action(KEY_W)
    game.action(KEY_W)
    game.action(KEY_D)
    game.action(KEY_D)
    game.action(KEY_W)
    check(r.cargo and h.total()==3 and s.garden.basket[0]==2 and s.holding.logs==count-2,"Load two logs and one crop")
    await view("tailgate")
    game.action(KEY_Q)
    check(not r.cargo and r.id==I.QUAD,"Close the tailgate without dismounting")
    var start:=s.player
    for j:int in 102:r.tick(s,game.estate,game.grove,1./60.,Vector2.UP)
    check(s.player.distance_to(start)>9.,"Trailer clears story parking")
    r.seat(s,Vector2(1.85,25.49),.365)
    if h.hitched:game.action(KEY_F)
    game.pad_button(JOY_BUTTON_DPAD_DOWN,true)
    check(h.hitched,"Controller hitch at courtyard")
    print("yard ",r.flash," ",h.axle)
    start=s.player
    for j:int in 102:r.tick(s,game.estate,game.grove,1./60.,Vector2.UP)
    check(s.player.distance_to(start)>9.,"Trailer clears courtyard")
    var ford:=V.Reach.crossings()[0]
    for place:Vector2 in V.Reach.crossings():
        var d:=V.river_depth(place)
        check(d>.04 and d<.42,"Shallow at "+str(place)+" depth "+str(d))
    r.seat(s,ford-Vector2(13.,0.),-PI*.5)
    var water:=false
    var pedal:=Vector2(0.,-.24)
    for j:int in 240:
        r.tick(s,game.estate,game.grove,1./30.,pedal)
        if not water and s.player.x>ford.x-.4:
            water=r.float_depth>.07
            await view("ford")
        if r.ride_out or s.player.x>ford.x+11.:break
    check(water and s.player.x>ford.x+10. and not h.lost and not r.ride_out,"Both axles through ford "+str(s.player))
    var pool:=Vector2(V.Reach.bank_x(-182.),-182.)
    r.seat(s,pool-Vector2(16.,0.),-PI*.5)
    var before_time:=s.minute
    var before_ride:=s.player
    for j:int in 205:
        r.tick(s,game.estate,game.grove,1./30.,pedal)
        if r.ride_out:
            game.ride_end()
            break
    for j:int in 12:game.present(.033)
    await view("swim")
    check(c.position.distance_to(game.farmer.position)>2.,"Over the swimmer’s shoulder")
    check(c.current and r.id<0 and h.lost and game.farmer.stroking,"Thrown clear and swimming "+str(s.player))
    check(r.grace>10. and r.frames.size()>60,"Splash leaves time to decide")
    var wet:=s.player
    press(KEY_Z)
    check(r.reversing and r.id==I.QUAD and r.eye.current,"Z starts rewind")
    for j:int in 85:
        if not r.reversing:break
        game._process(1./30.)
        if j==24:await view("rewind")
    check(not r.reversing and r.speed==0. and r.eye.current and not r.water(s.player) and not r.water(h.axle) and s.player.distance_to(wet)>5. and s.player.x>=before_ride.x,"Rewind returns to a real dry frame "+str(s.player))
    check(h.hitched and not h.lost and h.total()==3 and s.holding.logs==count-2 and s.garden.basket[0]==2 and s.minute==before_time,"Cargo conserved and calendar untouched")
    for j:int in 14:game.present(.033)
    await view("restored")
    var stopped:=s.player
    r.tick(s,game.estate,game.grove,.05,Vector2.UP)
    check(stopped==s.player and r.speed==0.,"A held throttle cannot cause a second plunge")
    r.tick(s,game.estate,game.grove,.05,Vector2.ZERO)
    game.pad_button(JOY_BUTTON_DPAD_UP,true)
    game.pad_button(JOY_BUTTON_DPAD_DOWN,true)
    game.pad_button(JOY_BUTTON_B,true)
    check(not r.cargo and h.total()==2 and s.holding.logs==count-1 and r.frames.is_empty(),"Controller unload starts new history")
    game.action(KEY_F)
    check(not h.hitched,"Unhitch")
    var axle:=h.axle
    game.action(KEY_Q)
    check(game.save_present("resume"),"Save parked trailer")
    game.files.scan()
    h.items.fill(0)
    check(game.load_present("resume") and s.trailer.total()==2 and s.trailer.axle==axle,"Reload with cargo")
    game.ride_start(I.HORSE)
    r.seat(s,pool-Vector2(13.,0.),0.)
    start=s.player
    for j:int in 15:r.tick(s,game.estate,game.grove,1./30.,Vector2.RIGHT)
    check(s.player==start and absf(r.yaw)>.8,"Turn on the spot")
    r.seat(s,start,-PI*.5)
    var deepest:=0.
    for j:int in 260:
        r.tick(s,game.estate,game.grove,1./30.,Vector2.UP)
        deepest=maxf(deepest,r.float_depth)
        if j%2==0:game.present(.066)
        if absf(s.player.x-pool.x)<.06:await view("sorrel")
        if s.player.x>pool.x+10.:break
    check(deepest>V.SINK and s.player.x>pool.x+9. and r.id==I.HORSE,"Horse swims the pool")
    game.action(KEY_Q)
    game.ride_start(I.QUAD)
    var gravel:=Vector2(65,V.Reach.east_lane(65.))
    var grass:=Vector2(-94,-390)
    var road:=Vector2(-268,-390)
    check(r.Surface.ground(road,.1,r.bus.route)==r.Surface.ROAD and r.Surface.ground(gravel,.1,r.bus.route)==r.Surface.GRAVEL,"High street and gravel lane")
    check(r.Surface.ground(grass,.1,r.bus.route)==r.Surface.GRASS and r.Surface.ground(grass,.92,r.bus.route)==r.Surface.MUD,"Wet grass turns to mud")
    var slide:=0.
    # Same curvature, no handbrake. Isolate the contact material so
    # that changing the route cannot change the slope during the test.
    for kind:int in [r.Surface.ROAD,r.Surface.GRAVEL,r.Surface.GRASS,r.Surface.MUD]:
        r.seat(s,grass,0.)
        r.speed=18.
        r.ground=kind
        r.wet=.2
        for j:int in 18:r.integrate(s,game.estate,game.grove,.008,Vector2(.83,-1.))
        check(absf(r.slip_angle)>slide,"Increasing side slip on "+str(r.Surface.LABEL[kind])+" "+str(r.slip_angle))
        slide=absf(r.slip_angle)
    var slope:=Vector2(164,49)
    var passed_crest:=false
    for velocity:float in [4.,20.]:
        r.seat(s,slope,-PI*.5)
        r.speed=velocity
        var lift:=0.
        for j:int in 144:
            r.tick(s,game.estate,game.grove,1./60.,Vector2(0,-velocity/21.))
            lift=maxf(lift,r.height-V.point(s.player).y)
            if r.flying and j==16:await view("crest")
            if lift>.18 and not r.flying:
                passed_crest=true
                break
        check(lift<.02 if velocity<6. else lift>.18 and passed_crest,"Unmarked crest speed "+str(velocity)+" lift "+str(lift))
    game.pad_button(JOY_BUTTON_DPAD_LEFT,true)
    check(r.reversing,"Pad rewind on dry land")
    for j:int in 80:
        if r.reversing:game._process(.03)
    check(not r.flying and not r.reversing and s.player.distance_to(slope)<.2,"Returns to first contact on a short recording")
    # Verify the wheel marks themselves rewind as well as the machine.
    r.seat(s,Vector2(-91,-389),0.)
    var soil:=s.water.earth
    var original:=var_to_bytes(soil.pack())
    for j:int in 58:r.tick(s,game.estate,game.grove,1./30.,Vector2.UP)
    check(original!=var_to_bytes(soil.pack()),"Wheel contact writes real soil")
    press(KEY_Z)
    for j:int in 84:
        if r.reversing:r.tick(s,game.estate,game.grove,1./60.,Vector2.ZERO)
    check(original==var_to_bytes(soil.pack()),"Tyre marks restored")
    # Let the second chance expire. The rider must be able to leave
    # the river and fetch the whole load from the farm book.
    r.seat(s,pool-Vector2(12.,0.),-PI*.5)
    s.trailer.hitch(s.player,r.yaw)
    for j:int in 200:
        r.tick(s,game.estate,game.grove,1./30.,pedal)
        if r.ride_out:
            game.ride_end()
            break
    check(r.id<0 and s.trailer.lost,"Second overboard")
    if r.id<0:
        c.movement=Vector2.UP
        for j:int in 310:c.step(s,game.grove,1./30.)
        c.movement=Vector2.ZERO
        check(s.player.x>pool.x+5. and V.river_depth(s.player)==0.,"Swim out "+str(s.player))
        for j:int in 124:game.present(.1)
        check(r.grace<=0. and not r.rewind(s),"Expired offer")
        check(game.save_present("resume"),"Save with quad in river")
        game.files.scan()
        check(game.load_present("resume") and s.trailer.lost and r.frames.is_empty(),"Reload with quad underwater")
        game.action(KEY_F10)
        game.command("estate_rides")
        game.command("estate_ride_1")
        check(not s.trailer.lost and s.trailer.hitched and s.trailer.total()==2 and r.id==I.QUAD,"Farm book retrieves the whole load")
    print("RIVER ",passed," failed=",failed)
    game.finish(int(failed))
