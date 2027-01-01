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
    var yard:=w.holding
    var old:=w.snapshot()
    await see()
    check(h.hits.has("crew_toggle") and not h.crew_open,"crew tab visible on foot")
    key(KEY_BACKSLASH,true)
    key(KEY_BACKSLASH,false)
    await see()
    check(h.crew_open and h.clicked(Vector2(122,227))=="block","keyboard opens tray and blocks clicks through it")
    check(h.crew_lead()==0 and h.crew_job(3).begins_with("Invite"),"no invented worker")
    check(h.hits.has("crew_people") and h.hits.has("crew_rota") and w.snapshot()==old,"opening the roster leaves farm state alone")
    c.free_pointer=true
    await click("crew_people")
    check(h.menu=="Holding" and h.yard_tab==0,"open People")
    game.command("front_back")
    await see()
    c.free_pointer=true
    await click("crew_rota")
    check(h.menu=="Holding" and h.yard_tab==5,"open Rota")
    game.command("front_back")
    c.free_pointer=true
    await see()
    await click("crew_toggle")
    check(not h.crew_open,"hide with mouse")
    c.free_pointer=false
    game.travel(Vector2(1.,16.))
    game.action(KEY_P)
    for i:int in 36:game.present(.05)
    await see()
    check(h.hits.has("map0") and h.hits.has("crew_toggle"),"crew tab fits beside layers")
    await click("crew_toggle")
    check(h.crew_open and not h.hits.has("map0"),"no click through to hidden layers")
    yard.worker=1
    yard.spirit=90
    yard.tasks=1
    w.common.breath=100
    check(h.crew_job(3).contains("Bedding"),"WWOOFer has a dawn rota")
    var cell:=game.V.cell(Vector2(1.,15.))
    w.orders.append(4*game.V.COUNT+cell)
    check(h.crew_lead()==1 and h.crew_job(1).contains("Queued"),"paused rotavator order shows player")
    game.clock.paused=false
    w.live_actor=1
    w.duty=1
    check(h.crew_job(1)=="Rotavating" and h.crew_job(3).contains("Helping"),"volunteer assists the person on the job")
    w.live_actor=2
    yard.worker=2
    check(h.crew_lead()==2 and h.crew_job(2)=="Rotavating" and h.crew_job(3).contains("Rotavating"),"Nell and paid farmhand on job")
    w.common.breath=12
    check(h.crew_job(3)=="Catching breath","tired worker shown resting")
    w.orders[0]=w.WHEAT_JOB
    check(h.crew_job(2)=="Rotavating wheat","Lower Ings order decoded")
    game.clock.paused=true
    w.orders.clear()
    w.end_work()
    await click("crew_toggle")
    check(h.hits.has("map0") and not h.crew_open,"layers reopen undisturbed")
    print("CREW TRAY ",checks," failed=",failed)
    game.finish(int(failed))
