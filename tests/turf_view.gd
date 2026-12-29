extends "res://tests/controls.gd"
const I:=W.Ings

func view(label:String)->void:
    game.present(.033)
    var path:=OS.get_environment("MOSSBECK_SHOTS")
    if path!="" and DisplayServer.get_name()!="headless":
        game.hud.queue_redraw()
        for i:int in 5:await process_frame
        root.get_texture().get_image().save_png(path.path_join(label+".png"))
func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files(OS.get_user_data_dir().path_join("test-farms/moor-glass-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("story")
    game.command("story_skip")
    var s:=game.state
    var r:=game.rides
    var c:=game.cam
    var b:=s.turf
    var hud:=game.hud
    var start:=s.minute
    var seed_value:=s.water.weather_seed
    b.update(s.minute,seed_value,s.forced)
    print("Turf square metres ",B.area," week ",b.period," rain ",b.rain_mm," total ",b.water_bill()," avoidable ",b.saved_percent)
    check(b.archive and not b.running and b.dry,"September shows an archived dry week, not a live pump")
    check(b.fair_litres==28*B.area[B.FAIRWAY] and b.green_litres==28*B.area[B.GREEN] and b.saved_percent>50,"Split budget by measured surface area, excluding rough and sand")
    var total:=0
    for day:int in 7:
        total+=s.water.climate.hour_total((b.start_day+day)*1440,1440,seed_value,s.forced)
    check(is_equal_approx(b.rain_mm,total*.001),"Rain ledger matches farm weather minute by minute")
    var old:=b.period
    check(B.zone(I.GROUP)<0 and B.zone(B.Course.TEE)==B.FAIRWAY and B.zone(Vector2(290,-33))==B.ROUGH,"Address just the links")
    var pins:=true
    for p:Vector2 in B.Course.GREENS:pins=pins and B.zone(p)==B.GREEN
    for p:Vector2 in B.Course.SAND:pins=pins and B.zone(p)==B.SAND
    check(pins,"All greens and sand traps read correctly")
    var driest:=1000.
    var wettest:=0.
    var test_day:=0
    var wet_day:=0
    for j:int in range(158,243):
        var d:=365-272+j
        b.update(d*1440+460,seed_value,s.forced)
        if b.rain_mm<driest:
            test_day=d
            driest=b.rain_mm
        if b.rain_mm>wettest:
            wet_day=d
            wettest=b.rain_mm
    s.minute=wet_day*1440+460
    b.update(s.minute,seed_value,s.forced)
    check(not b.archive and not b.dry and b.running and b.straw==0.,"Wet week gets the same wasteful timer without a dry warning")
    s.minute=test_day*1440+460
    b.update(s.minute,seed_value,s.forced)
    print("Driest week ",b.period,"  ",driest," wettest ",wettest)
    check(not b.archive and b.dry and b.running and b.straw>.5,"Summer drought shows thirsty fairways")
    var saved_water:=s.water.butt
    var taken:=s.water.input_ml
    var moment:=s.minute
    game.hud.tip_left=0.
    game.travel(Vector2(144,39))
    c.pitch=-.41
    c.yaw=-.14
    game.action(KEY_G)
    for j:int in 34:game.present(.033)
    check(c.sample_hit and hud.course_zone()==B.FAIRWAY and r.club.spray.visible,"Real goggle ray hits an irrigated fairway")
    print("Aimed ",c.aim," ",hud.readings())
    await view("bill")
    var all_lenses:=true
    for j:int in 9:
        game.action((KEY_1+j) as Key)
        for q:int in 9:game.present(.033)
        if not c.sample_hit or not hud.readings()[1].contains("Weedkiller") or hud.slot_lens(hud.scan_slot())!=c.optic:all_lenses=false
    check(all_lenses,"All nine optics understand the club and preserve lens IDs")
    game.action(KEY_2)
    for j:int in 12:game.present(.033)
    hud.scan_down=true
    var slot:=hud.scan_slot()
    check(slot>=hud.CLUB_START and hud.scan_tick(1.7) and not hud.scan_tick(1.7),"Log a distinct fairway reading once")
    await view("water")
    s.minute=wet_day*1440+460
    game.present(.033)
    check(not hud.filed(slot) and hud.scan_time<hud.WAIT,"A different week's bill needs a fresh hold")
    s.minute=moment
    game.present(.033)
    check(hud.filed(slot),"Rewinding reproduces the recorded week")
    hud.scan_down=false
    game.action(KEY_Q)
    game.travel(B.Course.GREENS[0]+Vector2(0,4))
    c.pitch=-.44
    game.action(KEY_G)
    game.action(KEY_3)
    for j:int in 48:game.present(.033)
    check(hud.course_zone()==B.GREEN and hud.readings()[1].contains("Fungicide"),"Putting green has a distinct chemical record")
    game.pad_button(JOY_BUTTON_RIGHT_STICK,true)
    check(hud.scan_down and hud.scan_tick(1.7) and s.holding.scans.size()==2,"Green and fairway coexist in notebook")
    game.pad_button(JOY_BUTTON_RIGHT_STICK,false)
    await view("green")
    game.action(KEY_Q)
    game.travel(Vector2(285,-50))
    c.pitch=-.43
    game.action(KEY_G)
    game.action(KEY_8)
    for j:int in 50:game.present(.033)
    check(hud.course_zone()==B.ROUGH and hud.readings()[1].contains("No spray"),"Rough gets neither spray nor irrigation")
    await view("rough")
    game.action(KEY_Q)
    game.travel(Vector2(144,39))
    s.minute=start
    game.action(KEY_G)
    game.action(KEY_1)
    c.pitch=-.38
    for j:int in 48:game.present(.033)
    await view("autumn")
    game.action(KEY_Q)
    check(s.water.input_ml==taken and s.water.butt==saved_water,"No theft from player water")
    s.minute=start
    game.present(.04)
    check(not r.club.spray.visible and b.period==old,"Autumn stops the jets and restores the dry summer log")
    game.action(KEY_J)
    game.command("leaf3")
    await view("journal")
    game.command("close")
    check(game.save_present("one"),"Save a farm with Moor End records")
    game.files.scan()
    s.holding.scans.clear()
    check(game.load_present("one") and s.holding.scans.size()==2 and s.holding.scans.has(slot),"Reload both records")
    print("TURF ",passed," failed=",failed)
    game.finish(int(failed))

const B:=W.Turf
