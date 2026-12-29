extends "res://tests/controls.gd"
const I:=W.Ings
func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files(OS.get_user_data_dir().path_join("test-farms/roads-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("story")
    game.command("story_skip")
    var s:=game.state
    var r:=game.rides
    var c:=game.cam
    game.action(KEY_F10)
    game.command("estate_rides")
    check(game.hud.estate_tab==6,"Travel page")
    game.command("estate_ride_1")
    check(r.id==1 and r.eye.current,"Start quad")
    for i:int in 4:
        var d:=I.DIR[i]
        r.seat(s,I.FEET[i]-d*20.,atan2(-d.x,-d.y))
        var before:=r.landed
        for t:int in 260:
            r.tick(s,game.estate,game.grove,.016,Vector2.UP)
            # A natural bump can lift the bike on the run-up too.
            if r.landed>before and s.ings.jumps&(1<<i)!=0:break
        print("LANDED ",i," ",s.player," ",r.flash," ",r.speed)
        check(r.landed>before and s.ings.jumps&(1<<i)!=0,I.RUNS[i])
    game.pad_button(JOY_BUTTON_B,true)
    check(c.current and r.id<0 and game.hud.menu=="","Back off bike")
    game.travel(s.ings.parks[I.HORSE]+Vector2(.5,0))
    game.action(KEY_E)
    check(r.id==0,"Mount in world")
    if r.id!=0:game.ride_start(0)
    r.seat(s,Vector2(-19,-331),0.)
    var launched:=false
    for t:int in 180:
        if not launched and s.player.y< -339.:
            game.pad_button(JOY_BUTTON_A,true)
            launched=true
        r.tick(s,game.estate,game.grove,.016,Vector2.UP)
    check(launched and not r.flying and s.player.y< -349.,"Jump wall "+str(s.player))
    game.action(KEY_Q)
    for k:int in [2,3]:
        game.ride_start(k)
        r.seat(s,Vector2(-121,-341),0.)
        game.action(KEY_SPACE)
        for t:int in 200:r.tick(s,game.estate,game.grove,.03,Vector2.UP)
        game.present(.04)
        check(s.ings.cut>0 if k==2 else s.ings.sown>0,"Operate "+I.NAMES[k]+" "+str(s.player))
        game.action(KEY_Q)
        check(r.id<0,"Dismount")
    game.travel(Vector2(-19,-343))
    c.jump(s,game.grove)
    c.jump(s,game.grove)
    for i:int in 34:c.step(s,game.grove,.025)
    check(c.feet.support==c.feet.Steps.OUTSIDE,"Mantle outside "+str(s.player))
    game.action(KEY_F10)
    game.command("estate_townwalk")
    game.present(.04)
    for key:Key in [KEY_B,KEY_P,KEY_T,KEY_F9]:game.action(key)
    check(not c.overhead() and not game.clock.testing and game.hud.menu=="","On foot in town")
    game.action(KEY_E)
    check(s.ings.joined,"Meet Jo")
    for i:int in I.PATCHES.size():
        game.travel(I.PATCHES[i]+Vector2(0,1.6))
        game.action(KEY_E)
        check(s.ings.consent&(1<<i)!=0 and not s.ings.plots&(1<<i),"Get consent "+str(i))
        game.action(KEY_E)
        check(s.ings.plots&(1<<i)!=0,"Plant "+str(i))
    check(game.save_present("resume"),"Save in town")
    var stops:=s.ings.parks.duplicate()
    s.ings=I.new()
    game.files.scan()
    check(game.load_present("resume") and s.ings.parks==stops and s.ings.sown>0 and s.ings.plots==255,"Recover fleet, soil and town")
    print("ROADS ",passed," failed=",failed)
    game.finish(int(failed))
