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
    var t:=w.trade
    var k:=t.crop(0)
    var b:=w.holding.barrow
    var bed:=Vector2(1.,16.)
    var lift:=game.cabbage_lift
    var g:=w.garden
    var initial:=g.sites.size()
    var cash:=t.pennies
    var trust:=w.holding.trust
    h.packet=-1
    c.first=false
    game.travel(bed+Vector2(0.,1.45))
    c.pitch=-.43
    await see()
    for i:int in 12:game.present(.045)
    check(g.plant(k,bed,4,w.minute),"set up a nearly ready cabbage")
    game.present(.03)
    press_e()
    check(not b.carried and g.sites.size()==initial+1,"leave an unripe cabbage in the ground")
    game.set_process(false)
    g.ages[initial]=g.card(initial).span()
    for j:int in 3:
        if j:
            game.travel(bed+Vector2(0.,1.45))
            c.pitch=-.43
            check(g.plant(k,bed,5,w.minute),"next ripe head")
        for i:int in 12:game.present(.045)
        h.tip_left=0.
        check(game.barrow_action=="pull_head" and game.barrow_issue=="","ready prompt")
        if j==0:await frame("bed")
        press_e()
        check(b.carried and lift.busy() and g.sites.size()==initial and not g.basket[k],"E pulls a head with empty hands")
        press_e()
        check(b.carried and b.fallen.is_empty(),"no double action while lifting")
        for i:int in 14:game.present(.043)
        if not j:await frame("pull")
        check(lift.head.is_visible_in_tree(),"cabbage visible during lift")
        settle()
        check(lift.head.is_visible_in_tree() and not lift.busy(),"visible carry")
        if j==0:
            await frame("carry")
            c.first=true
            for i:int in 20:game.present(.045)
            check(game.boots_view.visible and lift.head.is_visible_in_tree(),"first person carry")
            await frame("eyes")
            c.first=false
            for i:int in 15:game.present(.045)
            press_e()
            check(b.fallen.size()==1 and not b.carried and lift.busy(),"put down")
            settle()
            await frame("loose")
            check(game.barrow_action=="recover","one head on ground in reach")
            press_e()
            settle()
            check(b.fallen.is_empty() and b.carried and g.basket[k]==0,"pick up the same head")
        var gate:=game.lane.call_in.visit.at_gate[0]
        game.travel(gate+Vector2(0.,1.38))
        for i:int in 16:game.present(.04)
        check(game.destination()=="Mabel","face Mabel")
        press_e()
        check(h.place=="Mabel" and h.menu=="Village" and b.carried,"E speaks to Mabel with cabbage")
        await frame()
        if j==0:
            await click("promise")
            await frame("offer")
        await click("give_head")
        check(not b.carried and lift.busy() and t.booking.heads==j+1,"Mabel keeps this head")
        if j==0:
            for i:int in 9:game.present(.043)
            await frame("give")
        settle()
        check(t.pennies==cash+(60 if j==2 else 0) and w.holding.trust==trust+(3 if j==2 else 0),"reward and trust only on completion")
    check(t.requests[0]==t.THANKED and not b.carried and b.fallen.is_empty() and not g.basket[k],"all three delivered")
    game.travel(bed+Vector2(0.,1.45))
    check(g.plant(k,bed,5,w.minute),"another cabbage")
    settle()
    press_e()
    settle()
    key(KEY_Q,true)
    key(KEY_Q,false)
    check(not b.carried and g.basket[k]==t.need(0),"Q stows one in the basket")
    check(game.files.valid_world(w.snapshot()),"farm with gifts still readable")
    print("CABBAGE WALK ",checks," failed=",failed)
    game.finish(int(failed))

func press_e()->void:
    key(KEY_E,true)
    key(KEY_E,false)

func settle()->void:
    for i:int in 24:game.present(.05)

func frame(label:String="")->void:
    game.hud.queue_redraw()
    await see(label)
