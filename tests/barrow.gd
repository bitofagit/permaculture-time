extends "res://tests/controls.gd"
const P:=preload("res://sim/pasture.gd")
const C:=preload("res://sim/barrow.gd")
const DAY:=1440

func stand(at:Vector2,yaw:float=0.,pitch:float=-.55)->void:
    var w:=game.state
    w.player=at
    w.pace=Vector2.ZERO
    game.cam.yaw=yaw
    game.cam.pitch=pitch
    game.cam.first=true
    game.cam.movement=Vector2.ZERO
    game.cam.lift=0.
    if w.holding.barrow.pushing:game.cam.align_cart(w)
    game.present(.016)

func stroke()->void:
    game.action(KEY_E)
    game.present(game.yard_rig.DURATION+.05)

func finish_time()->void:
    while game.clock.waiting:game.clock.seek_step()

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files("user://qa/barrow-"+str(Time.get_ticks_usec()))
    game.front_open()
    game.command("quick")
    var w:=game.state
    var g:=w.garden
    var t:=game.clock
    var c:=game.cam
    var ui:=game.hud
    var rig:=game.yard_rig
    var clean:=w.snapshot()
    check(game.files.valid_world(clean) and not w.holding.barrow.pushing,"legacy save with empty bay")
    w.minute=170*DAY+730
    game.yard_open(1)
    game.command("farm_pigs")
    game.command("farm_hens")
    game.command("front_back")
    w.chores(w.minute-DAY,DAY)
    var cart:=w.holding.barrow
    check(cart.bedding[C.PIGS]==2 and cart.bedding[C.HENS]==1 and w.holding.litter==3,"independent hen and pig deposits")
    game.command("farm_compost")
    game.command("find_cart")
    check(ui.find_cart and ui.menu=="","tracking from compost page")
    stand(cart.HOME+Vector2(0,2.52))
    check(game.barrow_action=="take","reach handles in first person")
    stroke()
    check(cart.pushing and not ui.find_cart and game.boots_view.visible,"push with body")
    var before:=w.player
    c.movement=Vector2.UP
    for k:int in 15:c.step(w,game.grove,1./30.)
    check(before.distance_to(w.player)>.8 and cart.location.is_equal_approx(w.player+c.forward()*C.REACH),"walk with rolling barrow")
    game.action(KEY_SPACE)
    check(not c.feet.airborne,"park to climb")
    stand(Vector2(13,24.35))
    check(game.barrow_action!="muck","stone wall blocks the fork")
    stand(Vector2(10.39,21.86),-PI*.5)
    check(game.barrow_action=="muck" and game.barrow_source==C.PIGS and rig.pens[C.PIGS].visible,"pig gate")
    game.pad_trigger(5,true)
    game.pad_trigger(5,false)
    game.action(KEY_E)
    check(cart.raw==1 and cart.bedding[C.PIGS]==1,"trigger stroke cannot double fire")
    game.present(game.yard_rig.DURATION+.05)
    check(w.holding.take_bedding() and w.holding.litter==0 and cart.assigned()==0,"shared collection skips the carried forkful")
    check(not w.holding.take_bedding(),"no duplicate bedding")
    stand(Vector2(-10.57,16.7))
    stroke()
    check(cart.waiting==1 and cart.raw==0 and w.holding.heap<0 and rig.left.visible,"one forkful waits")
    w.holding.add_litter(C.PIGS,2)
    stand(Vector2(10.39,21.86),-PI*.5)
    stroke()
    game.action(KEY_0)
    check(not cart.pushing and cart.raw==1 and rig.load_mesh.visible,"park with load")
    check(game.save_present("one"),"save half-load")
    w.restore(clean)
    check(w.holding.barrow.raw==0 and w.holding.barrow.location==C.HOME,"old farm resets barrow")
    game.files.scan()
    check(game.load_present("one"),"load physical barrow")
    cart=w.holding.barrow
    check(not cart.pushing and cart.raw==1 and cart.waiting==1 and cart.bedding[C.PIGS]==1,"both half-loads restored")
    game.present(.1)
    stroke()
    check(cart.pushing,"retrieve parked load")
    stand(Vector2(-10.57,16.7))
    stroke()
    check(w.holding.manure_batch and cart.waiting==0 and not cart.raw,"tip starts batch")
    var first:=w.holding.heap
    var height:=rig.left.scale.y
    check(w.holding.manure_pairs==1,"other pair still bagged")
    w.holding.add_litter(C.PIGS,2)
    stand(Vector2(10.39,21.86),-PI*.5)
    stroke()
    stroke()
    stroke()
    check(cart.raw==2 and cart.bedding[C.PIGS]==1 and not w.fill_barrow(),"capacity and no mixing raw with ripe")
    stand(Vector2(-10.57,16.7))
    stroke()
    check(w.holding.heap==first and w.holding.manure_pairs==2,"busy heap keeps original deadline")
    var original:=w.snapshot()
    game.action(KEY_T)
    check(t.testing and c.focus==w.holding.BIN and c.angle>1.2,"time frames the bays clear of the roof")
    t.days(48)
    finish_time()
    game.present(.1)
    check(rig.left.scale.y<height and rig.left.mesh==rig.compost[2],"mound shrinks and darkens")
    var depth:=rig.right.scale.y
    t.days(42)
    finish_time()
    game.present(.1)
    check(w.holding.manure_ready==3 and rig.right.scale.y>depth,"ready side rises")
    var done:=w.snapshot()
    seek(0)
    check(w.snapshot()==original,"pin restores all piles and tools")
    seek(90*DAY)
    check(w.snapshot()==done,"forecast repeatable")
    game.command("accept")
    game.command("yes")
    stand(Vector2(-9.43,16.82))
    for j:int in 3:stroke()
    cart=w.holding.barrow
    check(cart.ripe==3 and cart.origins==7 and not w.holding.manure_ready and not w.fill_barrow(),"three labelled doses leave the store")
    var site:=Vector2(16,15)
    var i:=V.cell(site)
    var n:=g.soil.at(i)
    check(g.plant(g.ids["winter_cabbage"],site,2,w.minute),"living crop")
    stand(site+Vector2(0,2.55),0.,-.59)
    check(game.barrow_action=="spread" and V.cell(game.barrow_aim)==i,"reticle chooses cabbage")
    game.action(KEY_E)
    game.present(.75*rig.DURATION)
    check(rig.dust[0].visible and cart.ripe==2,"animated scatter")
    game.present(.6)
    stroke()
    check(g.soil.at(i)==n+Vector3i(2,6,8) and g.soil.residue[i]==8 and cart.ripe==2,"one real dose and no duplicate")
    check(w.compost_left()==6 and g.soil.dressings[i][1]==1,"source retained and store not charged twice")
    check(game.save_present("two"),"save loaded barrow while pushing")
    var saved:=w.snapshot()
    game.action(KEY_T)
    t.days(10)
    finish_time()
    seek(0)
    check(w.snapshot()==saved,"time preserves carried compost")
    game.exit_trial(false)
    game.files.scan()
    check(game.load_present("two") and w.holding.barrow.pushing and w.holding.barrow.ripe==2,"resume with both portions")
    var bad:Dictionary=bytes_to_var(saved)
    bad.barrow[2][1]=1
    check(not game.files.valid_world(var_to_bytes(bad)),"reject mixed cargo")
    bad=bytes_to_var(saved)
    bad.barrow[3][C.PIGS]=999999
    check(not game.files.valid_world(var_to_bytes(bad)),"reject invented stock")
    w.restore(clean)
    var h:=w.holding
    h.fields.add(P.GOAT,Vector2(-19,-10),2,0,1)
    h.fields.add(P.BEE,Vector2(-12,-4),0,0)
    w.pasture_round(DAY)
    var k:=C.FIRST_PEN+P.GOAT
    var gate:=h.bed_at(k,DAY)
    check(gate.is_equal_approx(Vector2(-16.35,-10)) and h.barrow.bedding[k]>0,"rotated enclosure gate")
    check(not h.barrow.bedding[C.FIRST_PEN+P.BEE] and not h.muck_out(C.FIRST_PEN+P.BEE,DAY),"no apiary manure")
    check(h.muck_out(k,DAY) and not h.muck_out(k,DAY),"goat pile exhausted")
    print("BARROW ",passed," failed=",failed)
    game.finish(int(failed))
