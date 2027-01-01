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
    game.start_files(OS.get_user_data_dir().path_join("test-farms/village-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("story")
    game.command("story_skip")
    var s:=game.state
    var r:=game.rides
    var c:=game.cam
    var line:=r.bus.route
    var blocked:=0
    var slope:=0.
    for j:int in floori(line.length*2.):
        var m:=j*.5
        var centre:=line.at(m)
        var rise:=absf(V.point(centre).y-V.point(line.at(m+.5)).y)*2.
        if rise>slope and rise>.18:print("Steep ",centre," ",rise)
        slope=maxf(slope,rise)
        for side:float in [-1.,0.,1.]:
            var p:=centre+line.direction(m).orthogonal()*side
            if r.water(p) or not game.estate.passable(p,.46):
                if blocked<10 or blocked%20==0:print("Obstruction ",p," water ",r.water(p))
                blocked+=1
    print("Road ",line.length," m  blocked ",blocked," max grade ",slope)
    check(blocked==0 and slope<.19,"Continuous two-way lane")
    var street:=game.estate.precinct
    var safe:=game.estate.safe_return(I.Road.CLUB)
    check(safe.distance_to(I.Road.CLUB)<6. and game.estate.passable(safe,.3),"Saved walker clears the new clubhouse")
    check(game.estate.safe_return(I.GROUP)==I.GROUP,"Safe saved positions never move")
    var clips:=0
    for i:int in range(1,street.WALKS.size()):
        var route:Array=street.WALKS[i]
        for k:int in route.size():
            var a:Vector2=route[k]
            var b:Vector2=route[(k+1)%route.size()]
            for j:int in 54:
                var q:=a.lerp(b,j/54.)
                if not game.estate.passable(q,.26):
                    print("Walk ",i," ",k," blocked ",q)
                    clips+=1
                    break
    check(not clips,"Neighbour walks clear the buildings and troughs")
    var passenger:=line.at(112.)
    r.bus.halt=0.
    for i:int in 510:r.bus.run(1./30.,passenger)
    check(r.bus.speed<.02 and r.bus.along>98. and r.bus.along<110.,"Driver yields to a walker")
    r.bus.along=0.
    r.bus.halt=6.
    r.bus.pose(.01)
    game.hud.tip_left=0.
    game.travel(Vector2(-222,-352))
    await view("square")
    game.action(KEY_E)
    check(game.hud.menu=="" and not game.hud.ramble and game.estate.hint(s)=="","No empty-ground E on the square")
    game.action(KEY_F4)
    check(game.hud.ramble!=null,"F4 wildlife survey remains available")
    game.ramble_close()
    game.action(KEY_F10)
    game.command("estate_rides")
    game.command("estate_townwalk")
    check(s.player.distance_to(I.GROUP)<3.55,"Farm book takes you to the stall")
    game.hud.deed_left=0.
    await view("town")
    game.travel(I.GROUP+Vector2(0,2.))
    game.present(.033)
    check(game.local_hint().contains(I.GROUP_NAME),"Name in interaction")
    game.action(KEY_E)
    check(s.ings.joined,"Meet Jo")
    game.travel(I.LIBRARY)
    game.action(KEY_E)
    check(game.hud.civic_line==I.REQUESTS[0],"Board points to first unfinished bed")
    game.travel(I.BREW)
    var purse:=s.trade.pennies
    s.holding.morale=86
    game.action(KEY_E)
    check(s.holding.morale==98 and s.trade.pennies==purse-1,"Tea restores spirits")
    game.travel(I.BAKERY)
    s.holding.energy=70
    game.action(KEY_E)
    check(s.holding.energy==92 and s.trade.pennies==purse-2,"Oatcake for the walk")
    var morning:=s.minute
    s.minute=1360.
    game.action(KEY_E)
    check(s.trade.pennies==purse-2,"Shut for the night")
    s.minute=morning
    game.travel(street.at[1]+Vector2(1,0))
    game.action(KEY_E)
    check(game.hud.civic_line==street.CHAT[1],"Ask Iris about the bus")
    game.hud.civic_left=0.
    var before:=s.ings.parks.duplicate()
    game.travel(I.Road.STOPS[0]+Vector2(5.,4.))
    c.yaw=.66
    c.pitch=-.22
    await view("station")
    game.travel(I.Road.STOPS[0]+Vector2(1.,0.))
    game.present(.033)
    game.action(KEY_E)
    check(r.bus.riding and r.eye.current,"Board the six")
    for j:int in 1850:
        if not r.bus.riding:break
        r.tick(s,game.estate,game.grove,1./30.,Vector2.ZERO)
        if j==473 or j==905:
            await view("six"+str(j))
        if r.ride_out:
            game.ride_end()
            break
    await view("arrival")
    check(not r.bus.riding and s.player.distance_to(I.Road.STOPS[1])<4.2 and c.current,"Alight at the club")
    game.pad_button(JOY_BUTTON_A,true)
    check(r.bus.riding and r.bus.way<0,"Return ticket")
    game.pad_button(JOY_BUTTON_B,true)
    check(s.ings.parks==before and s.player.distance_to(I.Road.STOPS[0])<4.2 and not r.bus.riding,"Skip home without moving vehicles")
    game.travel(I.Road.CLUB+Vector2(-5.,12.))
    c.pitch=-.12
    c.yaw=-.41
    await view("club")
    game.action(KEY_E)
    check(game.hud.menu=="" and not game.hud.ramble,"No empty-ground E on club forecourt")
    game.travel(I.Links.TEES[3]+Vector2(-3.,-3.))
    c.yaw=-1.52
    c.pitch=-.19
    await view("golfer")
    check(not r.club.equipment.visible and not r.club.riders[0].visible and r.club.bikes[0].visible,"Quads parked and course open to golfers")
    var golf:=r.golf
    game.travel(I.Links.TEES[3])
    game.present(.04)
    game.pad_button(JOY_BUTTON_A,true)
    check(golf.playing and golf.hole==3 and r.eye.current,"Step onto the first tee with a controller")
    if golf.playing:
        game.pad_button(JOY_BUTTON_A,true)
        r.tick(s,game.estate,game.grove,.53,Vector2.ZERO)
        await view("swing")
        game.action(KEY_SPACE)
        for n:int in 190:r.tick(s,game.estate,game.grove,1./60.,Vector2.ZERO)
        check(golf.strokes==1 and golf.stage==golf.Stage.AIM,"Short shot leaves a second approach")
        for j:int in 36:
            if golf.completed>=I.Links.ORDER.size():break
            if golf.stage==golf.Stage.HOLED:game.action(KEY_SPACE)
            if golf.stage!=golf.Stage.AIM:break
            game.action(KEY_SPACE)
            var steps:=roundi(golf.range_mark*1.3*60.)
            for n:int in steps:r.tick(s,game.estate,game.grove,1./60.,Vector2.ZERO)
            game.action(KEY_SPACE)
            for n:int in 220:
                r.tick(s,game.estate,game.grove,1./60.,Vector2.ZERO)
                if j==1 and n==115:await view("flight")
        check(golf.completed==9 and golf.total>=16,"Complete all nine holes including the longer ridge loop")
        await view("nineholes")
        game.pad_button(JOY_BUTTON_B,true)
        check(game.hud.menu=="" and c.current and not golf.playing and s.ings.parks==before,"Leave the green with no vehicle moved")
    game.travel(I.Road.MEET+Vector2(0,-2.))
    game.present(.033)
    game.action(KEY_E)
    await view("race")
    check(r.cup.running and r.club.equipment.visible and r.club.riders[0].visible and not r.club.players[0].visible,"Take the dare in the rough")
    print("VILLAGE ",passed," failed=",failed)
    game.finish(int(failed))
