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
    game.start_files(OS.get_user_data_dir().path_join("test-farms/sniff-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("story")
    game.command("story_skip")
    var s:=game.state
    var k:=game.kennel
    var base:=s.player
    var first:=Time.get_ticks_msec()
    game.action(KEY_F10)
    game.command("estate_rides")
    game.command("estate_chase")
    check(k.track!=null and game.hud.menu=="Chase" and k.eye.current,"Take the terrier's view")
    if not k.track:
        game.finish(1)
        return
    var r:=k.track
    print("TRACK ",Time.get_ticks_msec()-first,"ms ",r.course,"m ",r.furniture.size()," obstacles ",r.passes," legs")
    check(r.course>45. and r.furniture.size()>4,"A chase through the farm")
    var suspect:=r.point(r.course*.36)
    var prev:=s.ings.parks[1]
    s.ings.parks[1]=suspect
    game.action(KEY_R)
    check(not k.track.is_open(suspect) and r.way!=k.track.way,"Parked quad reshapes the course")
    s.ings.parks[1]=prev
    game.action(KEY_R)
    check(r.way==k.track.way,"Same farm, same retry")
    for n:int in 1500:
        if k.track.finish:break
        if n%60==29:game.pad_button(JOY_BUTTON_A,true)
        k.chase(.025,Vector2.UP)
    print("CHASE ",k.track.elapsed," caught ",k.track.caught," driven ",k.track.driven," missed ",k.track.missed)
    check(k.track.finish and k.track.caught+k.track.driven==3,"Chase them off or tag all three")
    game.step_back()
    check(game.cam.current and s.player==base and not k.track and k.stage.get_child_count()==6,"Leave no trace")
    for p:Vector2 in [I.START[0],Vector2(-83,-105),Vector2(-55,22),Vector2(13,-12)]:
        game.travel(p)
        check(k.begin(s,game.grove,game.estate) and k.track.origin==p.round(),"Route near "+str(p))
        k.end()
    game.cam.make_current()
    game.travel(I.ORCHARD)
    for n:int in 55:k.everyday(s,game.grove,.04,false)
    check(k.mode in ["greet","play"],"Meet the locals on the green")
    game.travel(I.GROUP)
    for n:int in 40:k.everyday(s,game.grove,.04,false)
    check(k.mode=="sit","Settle by the neighbours")
    game.travel(base)
    for n:int in 385:k.everyday(s,game.grove,.04,false)
    check(k.mode=="rest","Rest after a long day")
    s.holding.dog=true
    game.travel(I.ORCHARD)
    for n:int in 55:game.stock.sync(s,.04,false)
    check(game.stock.dog_activity=="greet","Bracken joins the dogs")
    s.holding.herd=true
    game.stock.sync(s,.04,false)
    check(game.stock.dog_activity=="work","Herding takes priority")
    print("SNIFF ",passed," failed=",failed)
    game.finish(int(failed))
