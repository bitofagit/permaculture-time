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
    game.start_files(OS.get_user_data_dir().path_join("test-farms/high-street-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("quick")
    var e:=game.estate
    var i:=0
    for l:Vector4 in I.Streets.RUNS:
        var a:=Vector2(l.x,l.y)
        var b:=Vector2(l.z,l.w)
        var dir:=a.direction_to(b)
        var count:=ceili(a.distance_to(b)*4)
        var h:=0
        var clear:=true
        var mark:Vector2
        for j:int in count+1:
            var p:=a+dir*j*.25
            var touch:=not e.passable(p,3.1) or I.ramp(p)>=0
            if touch:clear=false
            if touch and not h:mark=p
            if touch:h+=1
            if h and (not touch or j==count):
                print("BLOCKED ",i," ",mark," to ",p)
                h=0
        check(clear,"Both lanes and kerbs "+str(l))
        # Sample both wheel tracks in both directions. A displaced ramp
        # can pass a simple collision test but still throw a bike.
        for signum:float in [-1.,1.]:
            var clean:=true
            for j:int in count+1:
                var q:=a+dir*j*.25+dir.orthogonal()*signum*1.44
                if game.rides.Surface.ground(q,0.,game.rides.bus.route)!=game.rides.Surface.ROAD or not e.passable(q,.9):clean=false
            check(clean,"Street surface matches grip "+str(i)+" / "+str(signum))
        i+=1
    for branch:int in 2:
        var clear:=true
        for j:int in 1257:
            var x:=-28.+j*.25
            var q:=Vector2(x,I.Streets.north(x) if branch else I.Streets.south(x))
            if not e.passable(q,1.64) or I.ramp(q)>=0:
                if clear:print("FIELD ROAD ",q)
                clear=false
        check(clear,"Unbroken valley drive through the viaduct "+str(branch))
    var turn_clear:=true
    for k:int in 201:
        var q:=Vector2(286.,lerpf(I.Streets.north(286.),I.Streets.south(286.),k/200.))
        if not e.passable(q,1.69):turn_clear=false
    check(turn_clear,"Far turning clears the field corner")
    var clear_link:=true
    for j:int in 89:
        if not e.passable(Vector2(-176.+j*.25,-426),1.47):clear_link=false
    check(clear_link,"Clock mill to wheat field")
    var post:=game.rides.traffic.drivers[1]
    var free:=true
    for j:int in floori(4.*post.road.get_baked_length()):
        if not e.passable(post.at(j*.25),1.13):free=false
    check(free,"Post round clears every corner")
    print("STREETS ",passed," failed=",failed)
    game.finish(int(failed))
