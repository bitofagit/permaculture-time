extends "res://tests/controls.gd"
## Follow individuals across scenery tiles and save during an escape.
const Guest:=preload("res://render_3d/visitors.gd")
const N:=W.Parish
const EDGE:=Vector2(119.96,8.)

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files("user://qa/ranges-"+str(Time.get_ticks_usec()))
    game.front_open()
    game.command("quick")
    var w:=game.state
    w.minute=720
    game.present(0.)
    var walk:=game.estate.trail
    game.action(KEY_F4)
    check(game.hud.ramble==walk,"F4 opens the valley")
    var fox:=walk.actors[6]
    var home:=fox.nest
    var start:=fox.place
    walk.binoculars=true
    walk.focus=0
    walk.interact()
    check((w.diary.seen&1)==1,"a sighting still goes into the field book")
    walk.binoculars=false
    walk.pos=EDGE
    walk.update(0.,Vector2.ZERO)
    var target:Guest
    for a:Guest in walk.actors:
        if a.identity>=100 and a.species!=3 and a.nest.distance_to(EDGE)<60.:
            target=a
            break
    check(target!=null,"local range has a resident")
    if not target:
        game.finish(1)
        return
    var id:=target.identity
    var past:=target.pack()
    var tile:=walk.old_chunk
    walk.pos.x+=.08
    walk.update(0.,Vector2.ZERO)
    check(tile!=walk.old_chunk,"crossed a scenery boundary")
    check(target==walk.ranges.used[id] and target.pack()==past,"nearby animal stays put across boundary")
    check(fox.nest==home and fox.place==start and fox.identity==6,"original fox stays in its own territory")
    walk.pos=target.place
    walk.stop_animals=false
    walk.update(.1,Vector2.ZERO,true)
    check(target.alarm>0. and target.escape>0.,"startle triggers an escape")
    var flight:=target.pack()
    walk.journal=true
    walk.update(.1,Vector2.ZERO)
    walk.journal=false
    walk.stop_animals=true
    walk.update(.1,Vector2.ZERO)
    check(target.pack()==flight,"journal and pause preserve escape")
    walk.stop_animals=false
    walk.pos=EDGE
    walk.update(0.,Vector2.ZERO)
    walk.pos.x+=.08
    walk.update(0.,Vector2.ZERO)
    check(target.pack()==flight and target==walk.ranges.used[id],"alarm survives tile edge")
    var old:=target.place
    walk.update(1./60.,Vector2.ZERO)
    check(target.place.distance_to(old)<.25 and target.alarm>0.,"an escape continues without a jump")
    flight=target.pack()
    for i:int in 60:target.advance(1./60.,EDGE,false)
    var fast:=target.pack()
    target.recall(flight)
    for i:int in 10:target.advance(.1,EDGE,false)
    check(target.pack()==fast,"matching paths at 10 and 60 frames per second")
    target.recall(flight)
    walk.ranges.move(walk,walk.actors,Vector2(-420.,-360.))
    check(walk.ranges.memory.has(id) and not walk.ranges.used.has(id),"offscreen encounter retained")
    var bounded:=true
    for i:int in 14:
        walk.ranges.move(walk,walk.actors,Vector2.from_angle(1.3*i)*399.)
        bounded=bounded and walk.actors.size()<105 and walk.ranges.spare.size()<=24
        bounded=bounded and walk.ranges.used.size()==walk.actors.size()-14
    check(bounded,"long walks keep the number of active models bounded")
    walk.ranges.move(walk,walk.actors,EDGE)
    check(walk.ranges.used[id].pack()==flight,"recover the same escaping animal after leaving the area")
    game.ramble_close()
    var wood:=game.estate.neighbours.wood
    var bank:=N.AT[N.LINT]+Vector2(0.,5.)
    wood.reset()
    wood.noise=0.
    wood.update(w.parish,bank,w.day(),720,0.)
    check(not wood.badgers[0].visible and not wood.badgers[1].visible,"badgers start underground by day")
    var separate:=false
    for i:int in 60:
        wood.update(w.parish,bank,w.day(),1080,.1)
        if wood.badgers[0].visible and not wood.badgers[1].visible:separate=true
    check(separate and wood.badgers[0].visible and wood.badgers[1].visible,"two badgers emerge in sequence at dusk")
    for j:int in 80:wood.update(w.parish,bank,w.day(),490,.1)
    check(not wood.badgers[0].visible and not wood.badgers[1].visible,"both walk home at dawn")
    wood.update(w.parish,N.AT[N.WOOD]+wood.places[0]+Vector2(0.,6.),w.day(),720,.1)
    check(wood.alert>0. and wood.alarm==0.,"deer look up at a quiet approach")
    wood.noise=.94
    wood.update(w.parish,N.AT[N.WOOD]+wood.places[0]+Vector2(0.,6.),w.day(),720,.1)
    check(wood.alarm>0.,"a loud approach alarms the group")
    wood.noise=0.
    var saved_wood:=wood.pack()
    for j:int in 180:wood.update(w.parish,bank,w.day(),720,.1)
    check(wood.alarm==0. and wood.alert==0.,"deer resume browsing")
    wood.restore(saved_wood)
    var sky:=game.wildlife
    sky.reset_wings()
    sky.live_dt=.1
    sky.update_wings(w.garden,0.,1.)
    var swift:=sky.birds[0]
    var insect:=sky.insects[0]
    var p:=swift.p
    var q:=insect.p
    sky.live_dt=1./60.
    sky.update_wings(w.garden,1.,-.5)
    check(swift.shelter and insect.shelter,"rain and dusk signal shelter")
    check(p.distance_to(swift.p)<.16 and q.distance_to(insect.p)<.04,"bad weather cannot teleport a flier")
    var air:=sky.pack_wings()
    sky.live_dt=0.
    sky.update_wings(w.garden,0.,1.)
    check(sky.pack_wings()==air,"a lens change at zero time preserves fliers")
    check(game.save_present("one"),"write isolated valley encounter")
    sky.reset_wings()
    wood.reset()
    game.estate.recall_wildlife(w,{})
    game.files.scan()
    check(game.load_present("one"),"read isolated valley encounter")
    walk.ranges.move(walk,walk.actors,EDGE)
    check(walk.ranges.used[id].pack()==flight,"reserve flight survives save and reload")
    check(wood.pack()==saved_wood,"woodland alarm survives save and reload")
    check(sky.pack_wings()==air,"flock and pollinator trails survive save and reload")
    air[1]=NAN
    sky.restore_wings(air)
    check(sky.birds.is_empty(),"reject corrupt flock coordinates")
    sky.restore_wings(null)
    sky.update_wings(w.garden,0.,1.)
    check(sky.birds.size()==7 and sky.insects.size()==14,"legacy saves gain a flock")
    print("RANGES ",passed," failed=",failed)
    game.finish(int(failed))
