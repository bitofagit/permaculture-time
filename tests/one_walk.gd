extends "res://tests/controls.gd"
## A real movement test. No travel button is used between the yard, the
## kitchen, the fields, the water crossing and the stalls in town.
const R:=V.Reach

func leg(p:Vector2,stop:String)->void:
    var s:=game.state
    var c:=game.cam
    var ok:=true
    var last:=s.player
    var before:=0.
    var after:=0.
    var peak:=0.
    var n:=0
    while s.player.distance_to(p)>.26 and n<1000:
        var dir:=s.player.direction_to(p)
        c.yaw=atan2(-dir.x,-dir.y)
        c.movement=Vector2.UP
        c.keyboard_sprint=true
        before=V.height(s.player.x,s.player.y)
        c.step(s,game.grove,.04)
        after=V.height(s.player.x,s.player.y)
        peak=maxf(peak,absf(after-before))
        if s.player==last:
            ok=false
            break
        last=s.player
        n+=1
        if n%30==0:game.present(.04)
    s.pace=Vector2.ZERO
    c.movement=Vector2.ZERO
    game.present(.05)
    print("LEG ",stop,"  at ",s.player,"  peak vertical step ",peak,"   frames ",n)
    check(ok and n<1000 and game.cam.current and game.hud.menu=="" and not game.hud.trip and peak<.81,stop)

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files(OS.get_user_data_dir().path_join("test-farms/walk-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("story")
    game.command("story_skip")
    var s:=game.state
    var c:=game.cam
    game.travel(Vector2(0,28))
    game.present(.05)
    var trip:=game.estate.trail
    var land:=game.estate.fields
    game.command("estate_map")
    check(game.hud.menu=="Estate" and game.hud.estate_tab==5,"Map from walk")
    game.command("estate_pin0")
    check(game.hud.goal_pin==0 and game.hud.menu=="" and s.player==Vector2(0,28),"Set bearing in place")
    leg(Vector2(-29,30),"Pass the fold")
    leg(Vector2(-36,30),"Around the veteran ash")
    leg(R.CORNER,"Leave the yard by the milk stand")
    leg(R.HOUSE,"Walk into the longhouse")
    leg(R.HOUSE+Vector2(0,-4.4),"Kitchen")
    check(game.estate.current==0,"Brass range is selectable")
    check(game.files.valid_world(s.snapshot()),"House position serializes")
    leg(R.HOUSE,"Back to the passage")
    leg(Vector2(-74,28),"Exit out the other end")
    leg(R.CORNER,"Return to the fork")
    leg(Vector2(-45,-27),"Hedge lane")
    for i:int in range(1,9):
        var z:=-27.-i*4.625
        leg(Vector2(R.track(z),z),"Bend "+str(i))
    leg(Vector2(-81,-64),"North field gate")
    leg(Vector2(-7,-64),"Take the mill road")
    leg(Vector2(16,-64),"Cross the beck")
    leg(Vector2(-81,-64),"Return over the stone arch")
    leg(R.FIELDS,"Walk into the big field")
    check(game.estate.fields==land,"Walking never reloads field scenery")
    check(game.save_present("one"),"Save at the crossroads")
    var first:=s.snapshot()
    var start:=s.player
    game.action(KEY_F10)
    game.command("estate_job0")
    check(game.hud.trip and game.hud.trip.position==land.position and not game.estate.parked.visible,"A single tractor course on the shared fields")
    game.step_back()
    game.action(KEY_F10)
    check(s.player.distance_to(R.FIELDS)<120. and game.estate.parked.visible,"Dismount in the valley")
    game.files.scan()
    check(game.load_present("one"),"Reopen a remote save from the farm bank")
    check(s.player==start,"Restore the distant boots")
    leg(Vector2(-81,-254),"South end of the track")
    leg(Vector2(-161,-254),"Pass the silos")
    leg(Vector2(-161,-275),"Cross the tailrace")
    leg(R.PLACES[7],"Market square")
    check(trip.near_town and game.files.valid_world(s.snapshot()),"Town accessible in the same save")
    game.action(KEY_E)
    check(game.hud.ramble==trip and trip.eye.current and trip.pos.distance_to(trip.country.TOWN)<1.,"Enter survey where you stand")
    if game.hud.ramble:game.ramble_close()
    check(s.player.distance_to(R.PLACES[7])<1. and c.current,"Leave field glasses in town")
    check(trip.country.cells.size()<=49,"Bound tile population")
    for j:int in range(1,24):
        var x:=maxf(18.,108.-j*4.)
        leg(R.ORIGIN+Vector2(x,R.T.market_path(x)),"Market to reserve "+str(j))
    leg(R.ORIGIN+Vector2(9.,0.),"Upstream packhorse bridge")
    leg(R.ORIGIN+R.T.HOME,"Nature reserve without teleporting")
    game.command("estate_map")
    game.command("estate_beck_walk")
    check(game.hud.goal_pin== -2 and game.hud.menu=="","Follow the Beck walk on the map")
    var before:=s.story.pack()
    var kits:=s.story.bundles
    for i:int in W.Beck.TESTS.size():
        game.travel(W.Beck.TESTS[i]+Vector2(0,1.6))
        game.present(.05)
        game.action(KEY_E)
        check(s.story.count_notes()==i+1 and game.hud.menu=="","Discover "+W.Beck.SURVEY[i])
    game.action(KEY_E)
    check(s.story.bundles==kits+1,"Only one co-op seed kit per completed walk")
    var notes:=s.snapshot()
    check(game.files.valid_world(notes),"Extended field notes validate")
    s.restore(first)
    check(s.story.pack()==before and s.story.samples==0,"Original archive still restores")
    s.restore(notes)
    check(s.story.samples==15 and s.story.bundles==kits+1,"Saved notes and kit restored")
    var high:=0.
    for x:int in range(120,457,2):
        for z:int in [72,456]:
            var p:=Vector2(x,z)
            var q:=p+R.ORIGIN
            high=maxf(high,absf(V.ground(q.x,q.y)-trip.country.level(p)-R.DROP))
    for x:int in [120,456]:
        for z:int in range(72,457,2):
            var p:=Vector2(x,z)
            var q:=p+R.ORIGIN
            high=maxf(high,absf(V.ground(q.x,q.y)-trip.country.level(p)-R.DROP))
    print("SEAM ",high)
    check(high<.001,"Every perimeter vertex meets its neighbour")
    check(not R.bounded(Vector2.INF) and not R.bounded(R.MIN-Vector2.ONE),"Reject invalid coordinates")
    print("PARISH ",passed," failed=",failed)
    game.finish(int(failed))
