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
    game.start_files(OS.get_user_data_dir().path_join("test-farms/lanes-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("story")
    game.command("story_skip")
    var s:=game.state
    var r:=game.rides
    var c:=game.cam
    check(s.valid[V.cell(V.KIT)]!=0 and not game.grove.open_air(V.KIT),"Kit only blocks live movement")
    check(s.valid[V.cell(Vector2(-2,25))]==0,"Original saved delivery tile stays reserved")
    var stable:=s.ings.parks[I.HORSE]
    check(stable.distance_to(s.player)<8.,"Sorrel in the starting yard")
    for loading:Vector2 in [V.WAGON-Vector2(0,1.83),Vector2(5.48,26.95)]:
        game.travel(loading)
        c.yaw=0.
        game.present(.12)
        check(game.destination()=="Garage" and game.local_target()<0,"Cart interaction clear beside Sorrel and Kit")
    game.travel(stable+Vector2(-1.5,-3.))
    c.pitch=-.14
    c.yaw=-2.68
    await view("alley")
    game.travel(stable+Vector2(.65,0))
    game.action(KEY_E)
    check(r.id==I.HORSE,"Mount from the yard")
    if r.id!=I.HORSE:game.ride_start(I.HORSE)
    var horse:=r.fleet.cob
    await view("mounted")
    r.look=-PI*.5
    r.pitch=-.12
    await view("saddle")
    check(horse.trousers.visible and not game.farmer.legs[0].visible,"Only the seated legs show")
    r.seat(s,Vector2(-94,-390),0.)
    r.pitch=-.09
    for j:int in 54:
        r.tick(s,game.estate,game.grove,1./30.,Vector2.UP)
        r.look=PI*.5
        game.present(.033)
        if j==8:await view("walk")
    check(horse.trousers.mesh.get_aabb().size.y>.65 and horse.trousers.mesh.get_aabb().size.x>1.,"Trouser mesh spans both knees and saddle")
    await view("ride")
    r.look=0.
    await view("behind")
    game.action(KEY_SPACE)
    for j:int in 45:
        r.tick(s,game.estate,game.grove,1./30.,Vector2.UP)
        r.look=1.25
        game.present(.033)
        if j==12:
            check(r.flying and horse.fold>.7,"Tuck over the jump")
            await view("jump")
    game.action(KEY_Q)
    game.present(.033)
    check(game.farmer.legs[0].visible and not horse.trousers.visible,"Walking legs restored")
    game.ride_start(I.QUAD)
    game.action(KEY_G)
    await view("dare")
    r.seat(s,Vector2(-94,-390),0.)
    r.speed=19.
    game.pad_button(JOY_BUTTON_LEFT_SHOULDER,true)
    check(r.pad_brake,"Shoulder holds the rear brake")
    r.handbrake=r.pad_brake
    for i:int in 10:r.tick(s,game.estate,game.grove,1./30.,Vector2(1,-1))
    await view("slide")
    check(r.speed>14. and r.speed<17. and absf(r.slip_angle)>.46 and absf(r.yaw)>1.,"Rear slides out at speed")
    game.pad_button(JOY_BUTTON_LEFT_SHOULDER,false)
    check(not r.pad_brake,"Shoulder releases brake")
    r.handbrake=false
    for i:int in 15:r.tick(s,game.estate,game.grove,1./30.,Vector2.UP)
    check(absf(r.slip_angle)<.02 and r.speed>18.,"Grip returns")
    r.handbrake=true
    for i:int in 80:r.tick(s,game.estate,game.grove,1./30.,Vector2.UP)
    check(r.speed==0. and r.slip_angle==0.,"Holding stops the bike")
    game.action(KEY_Q)
    var traffic:=r.traffic
    for car in traffic.drivers:
        var blocked:=0
        for j:int in ceili(car.road.get_baked_length()*2.):
            var place:=car.at(j*.5)
            for side:float in [-.76,0.,.76]:
                var q:=place+car.direction(j*.5).orthogonal()*side
                if r.water(q) or not game.estate.passable(q,.24) or (V.Reach.plot(q) and not game.grove.open_air(q,false)):
                    if blocked<4 or blocked%10==0:print(car.body.name," obstruction ",q)
                    blocked+=1
        check(blocked==0,str(car.body.name)+" clears the lane, walls and water")
        check(car.at(-.01).distance_to(car.at(.01))<.025,"Loop closes without a snap")
    var truck:=traffic.drivers[0]
    truck.along=7.
    truck.speed=7.
    truck.pose(.0)
    game.travel(truck.at(20.))
    for j:int in 120:traffic.run(1./30.,s,-1)
    check(truck.speed<.05 and truck.centre.distance_to(s.player)>2.6,"Driver gives way to a walker")
    check(not game.grove.can_walk(truck.centre),"Bonnet blocks walking")
    c.yaw=PI*.49
    c.pitch=-.16
    await view("pickup")
    var post:=traffic.drivers[1]
    post.along=14.
    post.speed=0.
    post.pose(0.)
    game.travel(post.at(19.)+Vector2(0,2.))
    c.yaw=1.24
    c.pitch=-.18
    await view("post")
    game.ride_start(I.QUAD)
    truck.along=54.
    truck.speed=0.
    truck.pose(0.)
    var side:=-truck.forward.orthogonal()
    r.seat(s,truck.centre+side*5.,atan2(side.x,side.y))
    r.speed=13.
    for j:int in 11:
        r.tick(s,game.estate,game.grove,1./30.,Vector2.UP)
        game.present(.033)
        if r.impact>.4:break
    print("CONTACT speed ",r.speed," kick ",r.kick," offset ",truck.offset," impact ",r.impact," pos ",s.player," truck ",truck.centre)
    check(r.speed<3. and r.impact>.4 and truck.offset.length()>.05,"Broadside kicks both bodies apart")
    await view("bump")
    var mark:=s.player
    for j:int in 16:
        r.tick(s,game.estate,game.grove,1./30.,Vector2.ZERO)
        game.present(.033)
    check(s.player.distance_to(mark)<1.25 and r.impact==0.,"No launch or repeated shudder")
    r.seat(s,Vector2(-94,-390),0.)
    for j:int in 125:traffic.run(1./30.,s,r.id)
    check(truck.speed>3. and truck.offset.length()<.01,"Returns to lane after a bump")
    var f:=post.forward
    var normal:=f.orthogonal()
    var skimming:=f*12.-normal*2.
    var push:=traffic.contact(post.centre+normal*1.68,skimming,.92)
    check(push.dot(normal)>.08 and is_equal_approx((skimming+traffic.recoil).dot(f),12.),"Glancing blow preserves the line of travel")
    var coach:=Vector2(r.bus.coach.position.x,r.bus.coach.position.z)
    check(traffic.contact(coach,Vector2.LEFT*7.,.9).length()>1.,"Bus participates in soft contacts")
    game.action(KEY_Q)
    game.travel(I.Road.MEET+Vector2(0,-3.9))
    c.yaw=PI
    c.pitch=-.18
    await view("crew")
    check(r.club.hangout.visible and not r.club.equipment.visible,"Riders waiting in the rough")
    game.action(KEY_E)
    await view("grid")
    check(r.cup.running and not r.club.hangout.visible and r.club.equipment.visible,"No duplicate riders in a race")
    print("LANES ",passed," failed=",failed)
    game.finish(int(failed))
