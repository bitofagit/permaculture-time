extends "res://tests/barrow_walk.gd"
func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files("user://qa/walk-"+str(Time.get_ticks_usec()))
    game.front_open()
    game.command("quick")
    game.cam.first=true
    var w:=game.state
    var u:=game.hud
    var h:=w.holding
    h.hens=0
    h.pigs=0
    game.yard_open(1)
    game.command("farm_ducks")
    game.command("farm_pond")
    game.command("farm_ducks")
    check(h.ducks and h.pond and h.release==w.day(),"pond and daily release")
    game.command("farm_pond_view")
    check(game.cam.focus==h.MERE and game.cam.overhead(),"watch pond")
    game.cam.change(game.cam.Kind.WALK,w)
    game.cam.lift=0.
    for kind:int in [P.CATTLE,P.SHEEP]:
        u.draft_field(kind,Vector2.ZERO)
        check(u.plan_pin==u.MEADOWS[int(kind==P.SHEEP)] and w.start_field(kind,u.plan_pin,0)=="","upper meadow "+P.NAMES[kind])
    w.minute+=360
    game.stock.last_release=h.release
    game.stock.duck_progress=1.
    game.present(.018)
    check(game.stock.wakes[0].visible and game.stock.animals[5].position.y<h.bank_y(),"ducks paddling")
    h.add_litter(C.FIRST_PEN+P.CATTLE,2)
    h.add_litter(C.FIRST_PEN+P.SHEEP,1)
    stand(Vector2(-12.05,16.53))
    stroke()
    go(Vector2(-12.05,10.80),0.)
    go(Vector2(-19.,10.8),PI*.5)
    go(Vector2(-19.,6.55),0.)
    go(Vector2(-21,6.55),PI*.5)
    go(Vector2(-21,6.48),0.)
    stroke()
    check(h.barrow.raw==1,"cattle gate from heap")
    go(Vector2(-25.96,6.55),PI*.5)
    go(Vector2(-25.96,5.53),0.)
    go(Vector2(-31,5.53),PI*.5)
    go(Vector2(-31,5.39),0.)
    stroke()
    check(h.barrow.raw==2,"sheep gate")
    check(game.files.valid_world(w.snapshot()),"pond and both fields in save")
    game.action(KEY_0)
    h.fields.pens[0][P.LOOSE]=1
    game.action(KEY_B)
    game.command("roundup_"+str(P.CATTLE))
    check(u.roundup and u.roundup.kind==P.CATTLE,"rescue straight from overhead")
    game.action(KEY_ESCAPE)
    w.helper=Vector2(13,12)
    var plot:=Vector2(16,15)
    var i:=V.cell(plot)
    w.note(i,3)
    check(w.queue_job(i,w.garden.SPREAD),"queue from overhead")
    game.clock.paused=false
    var swing:=false
    for j:int in 170:
        if j in [16,73]:game.action(KEY_P if j==16 else KEY_B)
        if j==40:
            var place:=w.helper
            game.command("play")
            game._process(.033)
            check(w.helper==place,"pause freezes job")
            game.command("play")
        game._process(.033)
        if w.duty and game.equipment.pitchfork.visible:swing=true
        if w.orders.is_empty():break
    check(swing and w.garden.soil.dressings.has(i),"overhead job survives view switches")
    print("MEADOW ",passed," failed=",failed)
    game.finish(int(failed))
