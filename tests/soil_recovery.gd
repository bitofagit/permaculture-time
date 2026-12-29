extends "res://tests/controls.gd"
const F:=W.Outer
const A:=W.Ings

func sum_of(values:PackedByteArray)->int:
    var total:=0
    for v:int in values:total+=v
    return total

func run()->void:
    var farm:=W.new()
    var model:=farm.outer
    var book:=farm.story
    var harvest:=farm.ings
    var big:=model.at(F.BIG)
    var wheat:=model.at(F.WHEAT)
    print("OUTFIELD patches ",model.land.size()," stored bytes ",var_to_bytes(model.pack()).size())
    check(model.terrain[big]==2 and model.terrain[wheat]==F.GRAIN,"Distinct depleted fields")
    check(model.at(A.CHAPEL)<0 and model.at(V.Reach.HOUSE)<0 and model.at(Vector2(-81,-264))<0 and model.at(Vector2.ZERO)<0,"Town, house, bridge and home grid excluded")
    var swaths:=true
    for j:int in A.COUNT:
        var k:=model.at(A.centre(j))
        if k<0 or model.wheat[k]!=j:swaths=false
    check(swaths,"All 720 wheat addresses match the cutter")
    var share:=sum_of(model.stock)
    model.dawn(1,1.,0,book,harvest)
    check(share==sum_of(model.stock),"Dormant day conserves resident movement")
    var i:=model.at(Vector2(-70,0))
    check(i>=0 and model.stock[big]<model.stock[i] and model.stock[wheat]<model.stock[i],"Untreated meadow ahead of valley fields")
    var home:=farm.water.earth.pressure.duplicate()
    var packed:=model.packing[big]
    farm.water.earth.imprint(F.BIG,Vector2.UP,4,1.,1.,2)
    check(model.packing[big]>packed and home==farm.water.earth.pressure,"Valley wheel pressure lands only in the correct field")
    book.active=true
    book.inspected=true
    book.sown=true
    var cash:=book.finish(5,1,15)
    check(book.start[2]==1 and cash==8,"Cover contract registered")
    for step:int in 32:
        var p:=F.WHEAT+Vector2(0,5-step)
        harvest.work(A.COMBINE,p,Vector2.UP,1)
        harvest.work(A.COMBINE,p+Vector2(16,0),Vector2.UP,1)
        harvest.work(A.TRACTOR,p,Vector2.UP,1)
    var bare:=model.at(F.WHEAT+Vector2(16,0))
    check(harvest.swaths[model.wheat[wheat]]==2 and harvest.swaths[model.wheat[bare]]==1,"Adjacent runs left in cover and stubble")
    for d:int in range(2,88):model.dawn(d,13.,d*2800,book,harvest)
    print("COVER big, drill, stubble ",model.stock[big]," ",model.stock[wheat]," ",model.stock[bare])
    check(model.stock[big]>40 and model.pores[big]>23,"Big Field contract grows a living soil")
    check(model.stock[wheat]>model.stock[bare]+25 and model.pores[wheat]>model.pores[bare]+15,"Drilled swaths recover ahead of bare strips")
    var before:=model.stock[wheat]
    harvest.next_crop(365)
    model.dawn(365,11.,260000,book,harvest)
    check(model.stock[wheat]>before-10,"Next crop keeps the field history")
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files(OS.get_user_data_dir().path_join("test-farms/hills-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("story")
    game.command("story_skip")
    var w:=game.state
    var cam:=game.cam
    var hud:=game.hud
    var c:=game.clock
    var soil:=w.outer
    game.command("trial")
    game.command("soil_big")
    check(c.testing and hud.plain and hud.show_life and cam.focus==F.BIG,"Direct time view from the garden")
    var initial:=w.snapshot()
    var old:=soil.stock[big]
    var heap:=w.compost_left()
    var money:=w.trade.pennies
    game.command("soil_sow")
    game.command("soil_feed")
    game.command("soil_sow")
    game.command("soil_feed")
    check(soil.clover[big]==90 and soil.dressing[big]==35 and w.compost_left()==heap-1 and w.trade.pennies==money-1,"Trial spends one dose and one penny exactly once")
    check(soil.stock[big]==old and c.pin_outer[big]==old,"No instant worms")
    c.days(60)
    while c.waiting:c.seek_step()
    var reached:=c.end
    var later:=w.snapshot()
    print("60 days ",old," -> ",soil.stock[big]," adjacent ",soil.stock[big+1]," food ",soil.food[big]," pores ",soil.pores[big]," moisture ",soil.moisture[big])
    check(soil.stock[big]>old+15 and soil.stock[big]>soil.stock[big+1]+10 and soil.pores[big]>10,"Weather-driven recovery is local")
    check(c.pin_outer[big]==old and w.water.balance_error()==0,"Pin and water budget stay intact")
    seek(0)
    check(w.snapshot()==initial and w.compost_left()==heap and w.trade.pennies==money,"Rewind recovers both resources and all soil")
    c.archive.erase(c.cursor+roundi(reached))
    seek(roundi(reached))
    check(later==w.snapshot(),"Forecast replays exactly from an earlier checkpoint")
    seek(0)
    game.command("soil_wheat")
    game.command("soil_sow")
    c.days(60)
    while c.waiting:c.seek_step()
    check(soil.clover[big]==0 and soil.dressing[big]==0 and soil.stock[big]<15 and soil.stock[wheat]>25,"New branch leaves Big Field untreated")
    game.exit_trial(false)
    check(w.snapshot()==initial,"Cancel discards experiments")
    w.kit=62
    for target:Vector2 in [F.BIG,F.WHEAT]:
        game.command("estate")
        game.command("estate_rides")
        game.command("estate_soilbig" if target==F.BIG else "estate_soilwheat")
        game.present(.033)
        check(w.player.distance_to(target)<2.2 and hud.menu=="","Farm book reaches soil on foot")
        game.hold=0.
        game.action(KEY_1)
        game.action(KEY_E)
        var sample:=w.water.life.recent(target,w.minute,.2)
        check(not sample.is_empty(),"Spade opens "+soil.title(soil.at(target)))
        game.action(KEY_9)
        for frame:int in 35:game.present(.033)
        print("AIM ",cam.aim," hit ",cam.sample_hit," lens ",hud.readings())
        check(cam.macro and cam.sample_hit and cam.aim.distance_to(target)<.05 and game.spadeful.visible,"Close lens follows actual valley cut")
        hud.scan_down=true
        check(hud.scan_tick(1.7) and hud.scan_slot()>=9*V.COUNT,"Journal uses distinct outer coordinates")
        game.action(KEY_T)
        check(c.testing and hud.show_life and cam.focus.distance_to(target)<.1,"T keeps the sample in focus")
        game.exit_trial(false)
        game.action(KEY_Q)
    check(w.holding.scans.size()==2,"Distant samples never overwrite each other")
    check(game.save_present("one"),"Save valley observations")
    game.files.scan()
    var raw:=var_to_bytes(soil.pack())
    soil.stock[big]=91
    check(game.load_present("one") and var_to_bytes(soil.pack())==raw and w.holding.scans.size()==2,"Restore field biology and both journal entries")
    var prior:Dictionary=bytes_to_var(w.snapshot())
    prior.erase("field_soil")
    prior.erase("scans")
    prior.erase("soil_life")
    var blob:=var_to_bytes(prior)
    w.restore(blob)
    check(game.files.valid_world(blob) and soil.stock[big]<15,"Older saves receive depleted defaults")
    var bad:=soil.pack().duplicate(true)
    bad[1][big]=240
    check(not F.valid(bad),"Reject malformed outfield data")
    print("RECOVERY ",passed," failed=",failed)
    game.finish(int(failed))
