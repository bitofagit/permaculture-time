extends "res://tests/controls.gd"
## Direct fixed-step encounters. The camera may move independently of the
## walker, the diary must stay untouched, and an old slot needs no wildlife.
const Hedge:=preload("res://render_3d/hedge_life.gd")
const Beck:=preload("res://render_3d/river_life.gd")
const DISTANT:=Vector2(-54.,25.)

func observe(spot:Vector2,ticks:int,loud:float=0.,seconds:float=.05)->void:
    for i:int in ticks:game.estate.nature(game.state,spot,seconds,loud)

func picture(tag:String,focus:Vector3,offset:Vector3,degrees:float)->void:
    var folder:=OS.get_environment("MOSSBECK_SHOTS")
    if folder=="" or DisplayServer.get_name()=="headless":return
    var eye:=game.cam
    var previous:=eye.global_transform
    var lens:=eye.fov
    var overlay:=game.hud.visible
    var walking:=game.farmer.visible
    var boots:=game.boots_view.visible
    var assistant_visible:=game.mate.visible
    game.hud.hide()
    game.farmer.hide()
    game.mate.hide()
    game.boots_view.hide()
    eye.fov=degrees
    eye.global_position=focus+offset
    eye.look_at(focus,Vector3.UP)
    for j:int in 5:await RenderingServer.frame_post_draw
    var image:=root.get_texture().get_image()
    check(image.save_png(folder.path_join(tag+".png"))==OK,"capture "+tag)
    eye.global_transform=previous
    eye.fov=lens
    game.hud.visible=overlay
    game.farmer.visible=walking
    game.boots_view.visible=boots
    game.mate.visible=assistant_visible

func portrait(a:Hedge.Resident,tag:String,h:float,distance:float)->void:
    var offset:=Vector3(-.76,.43,.62).rotated(Vector3.UP,a.heading)*distance
    await picture(tag,a.body.global_position+Vector3.UP*h,offset,32.)

func close_arrays(a:PackedFloat64Array,b:PackedFloat64Array)->bool:
    if a.size()!=b.size():return false
    for i:int in a.size():
        if not is_finite(a[i]) or not is_finite(b[i]) or absf(a[i]-b[i])>.00001:return false
    return true

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files("user://qa/hedgerows-"+str(Time.get_ticks_usec()))
    game.front_open()
    game.command("quick")
    var w:=game.state
    var e:=game.estate
    var h:=e.hedges
    var b:=e.river
    w.minute=690
    game.present(0.)
    h.reset()
    b.reset()
    observe(V.SPAWN,1,0.,0.)
    var before:=w.snapshot()
    var initial:=e.remember_wildlife()
    var initial_land:PackedFloat64Array=initial.land
    var initial_beck:PackedFloat64Array=initial.beck
    check(initial.has("land") and initial.has("beck"),"both encounter records present")
    check(h.animals.size()>=7 and h.hare!=null,"resident population")
    check(e.ducks.size()==5 and e.sky.size()==5,"brood and sky populations")
    var rabbit:=h.animals[1]
    var robin:=h.animals[4]
    var fox:=h.animals[6]
    var hare:=h.hare
    var rabbit_id:=rabbit.body.get_instance_id()
    var start:=rabbit.pos
    var family:=rabbit.body.global_position.lerp(h.animals[2].body.global_position,.5)
    await picture("rabbits",family+Vector3.UP*.15,Vector3(.84,.69,1.95),34.)
    await portrait(rabbit,"rabbit",.155,1.12)
    await portrait(fox,"fox",.32,1.95)
    await portrait(robin,"robin",.102,.57)
    await picture("robin-gate",robin.body.global_position+Vector3.UP*.095,Vector3(.29,.18,-.42),30.)
    observe(DISTANT,1,0.,0.)
    await portrait(hare,"hare",.225,1.54)
    observe(start,1,1.,0.)
    check(rabbit.body.get_instance_id()==rabbit_id and rabbit.pos==start,"view change keeps the same animal and position")
    check(h.pack()==initial_land and b.pack()==initial_beck,"zero time holds movement, routines and alarm")
    var approach:=start+Vector2(.1,3.72)
    observe(approach,7)
    check(rabbit.state==Hedge.LOOK and rabbit.alarm==0.,"quiet approach raises attention before flight")
    observe(approach,40)
    check(rabbit.state==Hedge.FEED and rabbit.alarm==0.,"a still observer can watch feeding resume")
    observe(approach,5,.94)
    check(rabbit.alarm>0. and rabbit.state==Hedge.FLEE,"noise triggers an escape from the same distance")
    check(robin.height>0. or robin.alarm>0.,"nearby robin flushes")
    observe(approach,6,.94)
    if robin.height>.1:await portrait(robin,"robin-flight",.087,.78)
    var last:=rabbit.pos
    var longest:=0.
    for j:int in 42:
        observe(approach,1,.55,1./30.)
        longest=maxf(longest,last.distance_to(rabbit.pos))
        last=rabbit.pos
    check(longest<=rabbit.flight/30.+.018,"position changes are limited by speed")
    check(rabbit.pos.distance_to(start)>.5,"rabbit ran away from its feeding place")
    var marked:=false
    for n:MeshInstance3D in h.print_nodes:
        if n.visible and n.position.is_finite():marked=true
    check(marked,"fleeing mammals leave tracks")
    var tracks:=h.tracks()
    var chased:=e.remember_wildlife()
    observe(DISTANT,83,0.,.2)
    check(rabbit.alarm<=0. and rabbit.state!=Hedge.FLEE,"alarm eases when left alone")
    observe(DISTANT,155,0.,.2)
    var expired:=true
    for n:MeshInstance3D in h.print_nodes:
        if n.visible:expired=false
    check(expired,"old tracks fade")
    var later:=e.remember_wildlife()
    e.recall_wildlife(w,chased)
    check(close_arrays(tracks,h.tracks()),"reload preserves footprints and their remaining time")
    e.recall_wildlife(w,later)
    var grounded:=true
    for a:Hedge.Resident in h.animals:
        if not a.pos.is_finite() or not a.body.position.is_finite():grounded=false
        if absf(a.body.position.y-h.height_at(a.pos)-a.height-.012)>.08:grounded=false
    check(grounded and h.valid(h.pack()),"finite grounded residents after extended roaming")
    check(w.snapshot()==before,"watching animals does not change farm accounts or crops")

    e.recall_wildlife(w,initial)
    observe(approach,120,.48,1./60.)
    var fast:=e.remember_wildlife()
    var fast_land:PackedFloat64Array=fast.land
    var fast_beck:PackedFloat64Array=fast.beck
    e.recall_wildlife(w,initial)
    observe(approach,20,.48,.1)
    check(close_arrays(h.pack(),fast_land),"same land decisions at 10 and 60 frames per second")
    check(close_arrays(b.pack(),fast_beck),"same river routes at 10 and 60 frames per second")

    game.travel(Vector2(13.,-111.))
    game.present(0.)
    e.recall_wildlife(w,initial)
    observe(DISTANT,13)
    var flock_centre:=e.ducks[0].global_position.lerp(e.ducks[4].global_position,.5)
    await picture("ducklings",flock_centre+Vector3.UP*.13,Vector3(2.56,.92,1.43),37.)
    var hen:=b.shoal[0]
    observe(hen+Vector2(2.,-.9),24,.62)
    check(b.brood_alarm>0. and b.shoal[0].distance_to(hen)>.5,"hen leads the family away")
    observe(Beck.NEST,46,.28)
    check(b.heron_way==1 and b.heron_flight>.32 and e.heron.position.y>V.Reach.water(e.heron.position.z)+2.,"heron takes off and gains height")
    check(b.wings.size()==2 and b.wings[0].visible,"flight feathers spread")
    check(b.legs.rotation.x>1. and b.neck.rotation.x>1.,"legs trail and neck folds in flight")
    await picture("heron",e.heron.global_position+Vector3.UP*.52,Vector3(2.83,.53,-2.96),34.)
    await picture("over-the-beck",e.heron.global_position+Vector3.UP*.61,Vector3(-2.05,.39,-1.54),31.)
    var saved:=e.remember_wildlife()
    var saved_land:PackedFloat64Array=saved.land
    var saved_beck:PackedFloat64Array=saved.beck
    check(h.valid(saved_land) and Beck.valid(saved_beck),"mid-flight record is valid")
    check(game.save_present("one"),"save the encounter to an isolated slot")
    observe(DISTANT,40,0.,.1)
    var after:=e.remember_wildlife()
    var after_land:PackedFloat64Array=after.land
    var after_beck:PackedFloat64Array=after.beck
    check(b.heron_way==0 and b.reach>.99 and not b.wings[0].visible,"heron settles in the backwater")
    game.files.scan()
    check(game.load_present("one"),"reopen the encounter")
    check(close_arrays(h.pack(),saved_land) and close_arrays(b.pack(),saved_beck),"positions, decisions, flight and wake survived reload")
    observe(DISTANT,40,0.,.1)
    check(close_arrays(h.pack(),after_land) and close_arrays(b.pack(),after_beck),"restored movement follows the original path")
    var afloat:=true
    var together:=true
    for j:int in 360:
        observe(DISTANT,1,0.,.1)
        for i:int in e.ducks.size():
            var p:=e.ducks[i].position
            var q:=Vector2(p.x,p.z)
            if not p.is_finite() or not is_finite(V.Reach.waterline(q)) or absf(p.y-V.Reach.water(p.z))>.06:afloat=false
            if q.distance_to(b.shoal[0])>7.:together=false
        for bird:MeshInstance3D in e.sky:
            if not bird.position.is_finite():afloat=false
    check(afloat and Beck.valid(b.pack()),"waterfowl stay on the winding beck and birds stay finite")
    check(together,"ducklings stay with their mother")
    check(b.heron_alarm==0. and b.reach==0.,"heron returns after quiet")
    var bad_land:PackedFloat64Array=saved_land.duplicate()
    var bad_beck:PackedFloat64Array=saved_beck.duplicate()
    bad_land[3]=NAN
    bad_beck[23]=99999.
    check(not h.valid(bad_land) and not Beck.valid(bad_beck),"reject broken coordinates")
    e.recall_wildlife(w,{})
    check(h.valid(h.pack()) and Beck.valid(b.pack()),"old save without encounters opens with valid residents")
    print("HEDGEROWS ",passed," failed=",failed)
    game.finish(int(failed))
