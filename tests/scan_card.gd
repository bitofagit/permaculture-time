extends "res://tests/field_controls.gd"

func run()->void:
    game=Game.new()
    root.add_child(game)
    root.add_child(TestInput.new())
    game.captured=true
    game.skip_exit_save=true
    game.away=false
    var folder:=ProjectSettings.globalize_path("user://test-farms/scan-"+str(Time.get_ticks_usec()))
    game.start_files(folder)
    game.front_open()
    game.command("quick")
    game.clock.paused=true
    var h:=game.hud
    var c:=game.cam
    var w:=game.state
    game.command("menu")
    await see()
    await click("yard")
    check(h.menu=="Holding","pause opens Farm and crew")
    game.command("front_back")
    game.command("menu")
    await see()
    await click("estate")
    check(h.menu=="Estate","pause opens Farm book")
    game.estate_back()
    h.menu=""
    var sheep:=game.grove.flocks[0]
    var pos:=Vector2(sheep.global_position.x,sheep.global_position.z)
    game.travel(pos+Vector2(0.,3.5))
    game.action(KEY_G)
    game.select_lens(c.Optic.LIFE)
    for i:int in 22:
        var aim:=sheep.global_transform*Vector3(0.,.68,0.)
        var v:=aim-c.global_position
        c.yaw=atan2(-v.x,-v.z)
        c.pitch=atan2(v.y,Vector2(v.x,v.z).length())
        game.present(.033)
    game.survey.last=-1.
    game.present(.033)
    print("AIM ",c.animal_kind," ",c.aim," ",h.readings()," hit=",c.sample_hit)
    check(c.sample_hit and h.readings()[0]=="Sheep","goggles identify an actual sheep")
    h.scan_down=true
    check(not h.scan_tick(.3) and not h.recent_scan(),"no partial notification")
    check(h.scan_tick(1.4),"record one scan")
    var slot:=h.note_slot
    check(slot>=h.STOCK_START and h.slot_lens(slot)==c.Optic.LIFE and h.note_caption=="Sheep","species note separate from soil")
    check(game.files.valid_world(w.snapshot()),"save containing a livestock scan remains readable")
    await see("sheep_scan")
    check(h.hits.has("read_scan"),"card exists")
    c.yaw+=.9
    game.present(.033)
    key(KEY_J,true)
    key(KEY_J,false)
    await see("sheep_note")
    check(h.menu=="Almanac" and h.leaf==3 and h.note_open and h.note_line.contains("Sheep") and h.same_note(),"J opens exact saved sheep note after moving")
    await click("all_scans")
    check(h.menu=="Almanac" and h.leaf==3 and not h.note_open,"all scans returns to journal list")
    game.command("close")
    if slot>=0:
        h.announce_scan(slot,"Sheep")
        c.free_pointer=true
        await see()
        await click("read_scan")
        check(h.menu=="Almanac" and h.note_open,"icon opens full note")
        game.command("close")
        h.announce_scan(slot,"Sheep")
        h.scan_tick(6.1)
        check(not h.recent_scan(),"hint expires")
    game.action(KEY_J)
    check(h.menu=="Almanac" and not h.note_open,"normal journal shortcut restored")
    game.command("close")
    game.select_lens(c.Optic.SOIL)
    c.pitch=-.82
    for i:int in 12:game.present(.033)
    h.scan_down=true
    check(h.scan_tick(1.6) and h.note_slot!=slot and h.recent_scan(),"new soil note replaces the hint only")
    check(w.holding.scans.has(slot),"sheep observation remains in journal")
    print("SCAN CARD ",checks," failed=",failed)
    game.finish(int(failed))
