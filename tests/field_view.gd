extends "res://tests/seedbed_view.gd"
func run()->void:
    game=Game.new()
    root.add_child(game)
    game.captured=true
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.away=false
    game.clock.paused=true
    var h:=game.hud
    var w:=game.state
    await frames(12)
    game.front_open()
    game.front_action("biomes")
    game.front_action("atlas_site1")
    await see("oasis")
    game.front_action("atlas_site3")
    game.front_action("atlas_plant")
    await see("banana")
    game.front_action("modes")
    game.front_action("pick8")
    await see("modes")
    game.front_action("enter_mode")
    await frames(47)
    await see("landing")
    await frames(50)
    game.command("case_scan0")
    await frames(50)
    game.command("case_scan3")
    await frames(20)
    await see("case")
    game.front_start("quick",true)
    game.clock.paused=true
    w=game.state
    w.minute+=214*1440
    w.minute-=w.minute%1440
    w.minute+=670
    game.away=false
    await frames(21)
    h.turn_left=0.
    game.yard_open(1)
    for k:String in ["hens","ducks","pigs","dog","pond","wall","mill"]:game.household("farm_"+k)
    await see("stock")
    game.household("yardtab0")
    await see("people")
    game.household("front_back")
    await aim(Vector2(13,14))
    game.cam.pitch=-.36
    game.travel(Vector2(15.5,18.3))
    game.cam.yaw=.56
    game.cam.pitch=-.32
    await see("coop")
    game.travel(Vector2(10,12))
    await see("wall")
    game.action(KEY_G)
    game.select_lens(game.cam.Optic.LIFE)
    game.cam.pitch=-.84
    game.cam.yaw=0.
    await frames(20)
    h.scan_down=true
    await frames(20)
    await see("scan")
    await frames(45)
    h.scan_down=false
    check(not w.holding.scans.is_empty(),"Real optics filed a scan")
    game.action(KEY_2)
    h.scan_down=true
    await frames(55)
    h.scan_down=false
    game.action(KEY_Q)
    game.command("leaf3")
    await see("journal")
    game.command("manual")
    await see("guide")
    game.command("page_next")
    await see("apple")
    game.command("close")
    game.command("close")
    game.action(KEY_G)
    game.travel(Vector2(0,27))
    game.cam.first=false
    game.cam.pitch=-.18
    w.minute=(365-272+58)*1440+695
    await frames(21)
    game.action(KEY_T)
    await frames(18)
    game.clock.days(1)
    for tick:int in 120:
        if not game.clock.waiting:break
        await process_frame
    check(w.holding.S.month(w.minute)==2,"jump from February to March")
    await frames(25)
    check(h.turn_left>0. and h.turn_text.begins_with("Spring"),"arrival notice")
    await see("spring")
    game.clock.leave(false)
    game.travel(Vector2(0,27))
    game.cam.change(game.cam.Kind.WALK,w)
    h.turn_left=0.
    await frames(20)
    game.ramble_open()
    var r:=h.ramble
    r.equip(3)
    await see("archery")
    r.equip(0)
    r.travel_to(29)
    await frames(48)
    await see("moor")
    r.travel_to(20)
    await frames(45)
    await see("town")
    game.ramble_close()
    game.finish(1 if failed else 0)
