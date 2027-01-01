extends "res://tests/hedgerows.gd"
## Only the isolated regression slot is written. --capture skips the real saves.
const C:=preload("res://sim/canal.gd")
const R:=V.Reach

func visit(n:int)->void:
    game.estate_action("estate_map")
    game.estate_action("estate_wider")
    game.estate_action("estate_wider_"+str(n))
    game.present(0.)

func still(title:String,centre:Vector3,offset:Vector3,fov:float)->void:
    if DisplayServer.get_name()=="headless":return
    game.estate.trail.country.move(Vector2(centre.x,centre.z)-R.ORIGIN,true)
    await picture(title,centre,offset,fov)

func record_ui(label:String)->void:
    var folder:=OS.get_environment("MOSSBECK_SHOTS")
    if folder=="" or DisplayServer.get_name()=="headless":return
    game.hud.queue_redraw()
    for i:int in 4:await RenderingServer.frame_post_draw
    check(root.get_texture().get_image().save_png(folder.path_join(label+".png"))==OK,"capture "+label)

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files("user://qa/navigation-"+str(Time.get_ticks_usec()))
    game.front_open()
    game.command("quick")
    var w:=game.state
    var land:=game.estate
    var canal:=land.canal
    var cam:=game.cam
    w.minute=735
    game.present(0.)
    check(R.MAX-R.MIN==Vector2(2016.,2016.),"new boundaries")
    check(R.bounded(C.MOSS) and C.MOSS.x< -1024.,"new wetland beyond old edge")
    check(canal.length>2300. and canal.boats.size()==16,"traffic travels past both edges")
    check(land.outer_fields.flock.size()==22,"back fields stocked")
    game.estate_action("estate_map")
    check(game.hud.estate_tab==5,"open footpath map")
    game.estate_action("estate_wider")
    check(game.hud.estate_tab==10,"open wider parish")
    await record_ui("guide")
    game.estate_action("estate_wider_0")
    game.present(0.)
    for i:int in C.SITES.size():
        visit(i)
        check(w.player==C.SITES[i] and game.hud.menu=="","visit "+C.NAMES[i])
        check(land.passable(w.player,.29),"clear arrival at "+C.NAMES[i])
    var level:=true
    var lanes:=true
    for z:int in range(int(R.MIN.y),int(R.MAX.y)+1):
        if C.span(z):continue
        var p:=Vector2(C.centre(z),z)
        level=level and V.ground(p.x,z)<C.LEVEL and not land.passable(p,.3)
        p.x+=(C.width(z)+1.43)*C.scale_x(z)
        lanes=lanes and absf(V.height(p.x,z)-C.PATH)<.005
    check(level,"continuous water from one map edge to the other")
    check(lanes,"towpath follows level pound")
    visit(0)
    await still("arches",Vector3(234,13,-435),Vector3(-59,14,-38),50.)
    await still("crossing",Vector3(234,19,-461),Vector3(31,17,-46),45.)
    await still("boat",canal.boats[0].global_position+Vector3.UP*1.21,Vector3(8.2,3.6,10.9),44.)
    visit(1)
    await still("wharf",Vector3(238,21,-572),Vector3(-21,13,-24),51.)
    await still("moorings",Vector3(240,21,-570),Vector3(-9,3.5,15),51.)
    await still("bridge",Vector3(234,22,-643),Vector3(-9,4,16),49.)
    var pos:=canal.boats[0].position
    canal.sync(0.)
    check(canal.boats[0].position==pos,"paused traffic stays put")
    canal.sync(1.)
    check(absf(canal.boats[0].position.distance_to(pos)-1.61)<.03,"speed measured along the pound")
    var good:=true
    var separation:=INF
    for j:int in 640:
        canal.sync(2.)
        var a:=canal.boats[0]
        var q:=Vector2(a.position.x,a.position.z)
        if absf(C.across(q))>1.63:good=false
        for other:Node3D in canal.boats:
            if a!=other:separation=minf(separation,a.position.distance_to(other.position))
    check(good and separation>2.45,"bends and opposing traffic have clearance")
    visit(7)
    var feet:=cam.feet
    var safe:=true
    var saved:=false
    var time:=canal.elapsed
    for step:int in 1020:
        w.pace=Vector2(0.,6.)
        feet.advance(w,game.grove,Vector2.DOWN,1./30.)
        var height:=feet.floor_y(w,w.player)+feet.up
        if absf(height-C.PATH)>.08:safe=false
        if step==499:
            saved=game.save_present("one")
            game.present(0.)
            print("ON DECK ",w.player," height ",height," camera ",cam.position," farmer ",game.farmer.position)
    check(w.player.y> -345. and safe,"walk the whole aqueduct above both roads")
    check(saved,"save on the towpath")
    canal.sync(7.)
    game.files.scan()
    check(game.load_present("one"),"reload the towpath")
    check(absf(cam.feet.floor_y(w,w.player)+cam.up-C.PATH)<.06 and absf(w.player.y+436.)<.2,"upper deck retained after reload")
    check(is_equal_approx(canal.elapsed,time),"boats resume after reload")
    for j:int in 44:
        w.pace=Vector2(-6.,0.)
        cam.feet.advance(w,game.grove,Vector2.LEFT,1./30.)
    check(w.player.x>237.45,"coping keeps boots on the path")
    game.travel(Vector2(215,-436))
    for j:int in 210:
        w.pace=Vector2(6.,0.)
        cam.feet.advance(w,game.grove,Vector2.RIGHT,1./30.)
    check(w.player.x>251. and cam.up<.1,"walk underneath on the old valley road")
    visit(3)
    await still("windfall",Vector3(-230,1.9,-543),Vector3(22,11,18),55.)
    await still("cottages",Vector3(-245,2,-552),Vector3(14,3.5,10),51.)
    visit(4)
    await still("plots",Vector3(-234,1,-502),Vector3(-16,11,20),58.)
    var clear:=true
    for j:int in 365:
        if not land.passable(Vector2(-230,-477.-j*.25),.29):clear=false
    check(clear,"new lane joins plots and cottages")
    visit(6)
    await still("fields",Vector3(74,4,-494),Vector3(34,28,-26),54.)
    visit(2)
    var trail:=land.trail
    check(trail.ranges.used.has(3100) and trail.ranges.used.has(3101),"curlews and lapwings around the pool")
    await still("moss",Vector3(-1108,9,-388),Vector3(15,19,49),53.)
    await still("hide",Vector3(-1108,9.45,-370),Vector3(6,2,11),53.)
    for j:int in 142:
        w.pace=Vector2(0.,-6.)
        cam.feet.advance(w,game.grove,Vector2.UP,1./30.)
    check(w.player.y< -367.,"walk from sign to hide")
    game.present(0.)
    await still("roost",Vector3(-1122,8.3,-403),Vector3(2.1,1.45,5.6),36.)
    game.survey_map.capture(w,land,game.grove,null)
    game.survey_map.start(w.player,cam.forward(),"Walker","test","",false)
    game.survey_map.operate("fit")
    await record_ui("map")
    game.survey_map.hide()
    print("NAVIGATION ",passed," failed=",failed)
    game.finish(int(failed))
