extends "res://tests/controls.gd"
const Visit:=preload("res://sim/lane_visit.gd")

## Put the farm clock at an exact second and update its visible pose. This skips the
## intervening chores. Use clock.seek() below to test inventory changes across elapsed
## time.
func sample_second(s:float)->void:
    game.state.minute=floori(s/60.)
    game.clock.remainder=fposmod(s/60.,1.)
    game.present(1./30.)

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files(OS.get_user_data_dir().path_join("test-farms/lane-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("story")
    game.command("story_skip")
    var w:=game.state
    var t:=w.trade
    var c:=game.clock
    var u:=game.hud
    var scene:=game.lane.call_in
    var v:=scene.visit
    var farm:=w.snapshot()
    var tea:=Visit.tea_time(0)
    check(v.person<0 and game.lane.people.size()==2,"two familiar neighbours at the gate")
    sample_second(tea-14)
    check(v.person==0 and v.at_gate[0].distance_to(V.MABEL)>1.5 and scene.basket.visible,"Mabel walks in with apples")
    check(absf(scene.feet[0].rotation.x)>.01 and scene.feet[0].rotation.x*scene.feet[1].rotation.x<0.,"alternating steps")
    check(game.grove.open_air(V.MABEL) and not game.grove.open_air(v.at_gate[0]),"no invisible person at the gate")
    check(not w.net.is_point_solid(Vector2i(-5,29)),"moving people do not modify the saved navigation grid")
    var original_helper:=w.helper
    sample_second(tea-8)
    check(v.together and scene.available and v.speaker==0 and v.words.contains("Windfalls"),"Mabel begins a conversation")
    check(Vector2(game.mate.position.x,game.mate.position.z).distance_to(Visit.NELL)<.05 and w.helper==original_helper,"Nell walks over without moving a job")
    var apple_before:=scene.basket.position.x
    var herbs_before:=scene.cuttings.position.x
    sample_second(tea-3)
    check(v.speaker==2 and v.words.contains("wall"),"Nell answers")
    sample_second(tea+3)
    check(scene.basket.position.x<apple_before-.35 and absf(herbs_before-scene.cuttings.position.x)<.12,"first basket changes hands")
    sample_second(tea+9)
    check(scene.cuttings.position.x>herbs_before+.35,"second basket follows")
    check(t.total(t.barn)==0 and w.common.lines.is_empty() and w.holding.trust==0,"private tea changes no player stock or rewards")
    game.travel(Visit.GUEST-Vector2(0,1.3))
    game.cam.yaw=PI
    game.present(.033)
    check(game.destination()=="Mabel","talk at her new position")
    game.action(KEY_E)
    check(u.place=="Mabel" and game.lane.shot.current,"ordinary chat remains available")
    game.action(KEY_Q)
    sample_second(tea+44)
    check(v.person<0 and scene.former<0 and not scene.basket.visible and not scene.cuttings.visible and game.lane.people[0].position==V.point(V.MABEL),"departure and basket cleanup")
    sample_second(Visit.tea_time(1)-14)
    check(v.person==1 and v.at_gate[1].distance_to(V.KIT)>3. and scene.hoop=="carrot","Kit walks the other route")
    var intact:=true
    for d:int in 2:
        for tick:int in range(-45,46):
            sample_second(Visit.tea_time(d)+tick)
            var p:=v.at_gate[d]
            if V.loading_bay(p) or V.cart_body(p) or p.distance_to(V.POST)<.49:intact=false
    check(intact,"paths clear of bays, post and cart")
    w.restore(farm)
    c.remainder=0.
    game.travel(V.STORE-Vector2(0,3.3))
    w.garden.basket[0]=12
    game.present(.03)
    game.action(KEY_E)
    game.command("store")
    game.command("close")
    check(w.common.invitation==w.minute+2 and t.barn[0]==12,"first surplus prompts a daytime call with no early debit")
    var rendezvous:=w.common.invitation
    game.travel(Visit.GUEST-Vector2(0,3))
    c.begin()
    var pin:=w.snapshot()
    c.days(1)
    while c.waiting:c.seek_step()
    c.seek(1.89)
    while c.waiting:c.seek_step()
    game.present(.033)
    check(v.person==0 and v.portions==-3 and t.barn[0]==12 and w.common.lines.is_empty(),"preview before the handover")
    c.seek(2.05)
    while c.waiting:c.seek_step()
    game.present(.033)
    var after:=w.snapshot()
    check(v.person==0 and v.together and t.barn[0]==9 and w.common.lines.size()==1,"single real transfer at the crease")
    var position:=scene.basket.position
    seek(0)
    check(w.snapshot()==pin and w.common.receipt.is_empty(),"rewind restores invitation and stock")
    c.seek(2.05)
    while c.waiting:c.seek_step()
    game.present(.033)
    check(w.snapshot()==after and scene.basket.position.distance_to(position)<.002,"same dated handover and location")
    c.confirm=true
    c.leave(true)
    check(game.save_present("one"),"save partway through conversation")
    w.restore(farm)
    game.files.scan()
    check(game.load_present("one") and w.common.receipt[0]==rendezvous and w.common.lines.size()==1,"load preserves receipt")
    game.present(.033)
    check(v.person==0 and t.barn[0]==9,"continue mid-visit without paying again")
    var due:=w.common.due*1440+420
    var arrival:=w.common.parcel
    w.chores(w.minute,due-w.minute-1)
    sample_second(due*60-6)
    check(v.person==0 and v.portions==1 and v.crop==arrival and t.barn[arrival]==0,"return load matches the real promised parcel")
    w.chores(due-1,1)
    sample_second(due*60+3)
    check(v.together and t.barn[arrival]==1 and w.common.lines.size()==2,"arrival credited once")
    w.common.change(W.Common.OFF)
    game.present(.033)
    check(v.person<0 and not scene.basket.visible and game.lane.people[0].position==V.point(V.MABEL),"switch off ends the scene")
    w.restore(farm)
    t.barn[0]=9
    w.common.invite(t,w.minute)
    t.barn[0]=0
    w.chores(w.minute,2)
    check(w.common.invitation<0 and w.common.lines.is_empty(),"taking back the surplus cancels the offer")
    t.barn[0]=4
    w.common.change(W.Common.BY_HAND)
    check(w.common.give(t,w.holding,w.minute,1,0,2) and t.barn[0]==2,"a manual basket leaves the shelf immediately")
    sample_second(w.common.receipt[0]*60+2)
    check(v.person==1 and v.together and t.barn[0]==2 and w.common.lines.size()==1,"later collection of a manual basket never debits again")
    w.orders.append(V.COUNT+V.cell(Vector2(3,12)))
    game.present(.033)
    check(not v.together and v.words.is_empty() and not scene.available,"busy Nell has priority and no ghost speech")
    w.common.receipt[2]=80
    check(not game.files.valid_world(w.snapshot()),"reject a fabricated receipt")
    var legacy:Dictionary=bytes_to_var(farm)
    var a:Array=legacy.common
    legacy.common=a.slice(0,3)
    var raw:=var_to_bytes(legacy)
    check(game.files.valid_world(raw),"0.2.53 board remains valid")
    w.restore(raw)
    check(w.common.invitation<0 and w.common.receipt.is_empty(),"legacy load clears the previous call")
    w.garden.rules.values[w.garden.rules.NEIGHBOURS]=0
    sample_second(tea-7)
    check(v.person<0 and not game.lane.people[0].visible and game.grove.open_air(V.KIT),"no visits or invisible visitors in solo play")
    print("LANE ",passed," checks passed. failed=",failed)
    game.finish(2 if failed else 0)
