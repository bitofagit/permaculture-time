extends "res://tests/field_controls.gd"
## Exercise actual tool, map and input paths on a throwaway test farm.
const W:=preload("res://sim/walk.gd")
const I:=W.Ings
const V:=W.V

func press_key(code:Key)->void:
    key(code,true)
    key(code,false)

func button(at:Vector2,down:bool)->void:
    var e:=InputEventMouseButton.new()
    e.button_index=MOUSE_BUTTON_LEFT
    e.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
    e.pressed=down
    e.position=at
    e.global_position=at
    e.set_meta("pad_test",true)
    root.push_input(e,true)

func drag_to(at:Vector2)->void:
    var e:=InputEventMouseMotion.new()
    e.position=at
    e.global_position=at
    e.relative=at-game.hud.pointer
    e.button_mask=MOUSE_BUTTON_MASK_LEFT
    e.set_meta("pad_test",true)
    root.push_input(e,true)

func run()->void:
    game=Game.new()
    root.add_child(game)
    root.add_child(TestInput.new())
    game.captured=true
    game.skip_exit_save=true
    game.away=false
    game.start_files(ProjectSettings.globalize_path("user://test-farms/wheat-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("quick")
    var t:=game.clock
    var h:=game.hud
    var w:=game.state
    var c:=game.cam
    var wheat:=game.estate.precinct.crop
    t.paused=true
    w.mode=W.Mode.FARM
    w.kit=62
    var k:=I.cell(Vector2(-92,-408))
    var site:=I.centre(k)
    var old:=w.water.treatment.duplicate()
    game.travel(site+Vector2.DOWN*1.38)
    await see()
    press_key(KEY_P)
    press_key(KEY_4)
    check(h.brush!=4 and h.tip.contains("0/3") and h.tip.contains("On foot"),"locked brush explains how to practise on foot")
    press_key(KEY_P)
    press_key(KEY_4)
    await see()
    check(w.held==4 and c.target(w).distance_to(site)<.1,"rotavator stays in front of the farmer in wheat")
    var initial:=w.home.charge
    var mid:=h.size*.5
    button(mid,true)
    await see()
    button(mid,false)
    check(w.ings.tilled[k]==1 and w.experience[4]==1 and w.home.charge==initial-w.home.PASS,"holding click works this patch and spends one pass")
    check(wheat.rows[3].visible_instance_count==1 and wheat.rows[0].visible_instance_count==I.COUNT-1 and wheat.photo.get_pixel(k%I.COLS,floori(float(k)/I.COLS)).b>.99,"grain replaced by worked furrows and distant soil mask")
    press_key(KEY_E)
    check(w.home.charge==initial-w.home.PASS,"repeat on the same patch is free")
    for n:int in [1,2]:
        game.travel(I.centre(k-n)+Vector2.DOWN*1.38)
        await see()
        press_key(KEY_E)
    check(w.ings.tilled[k-1] and w.ings.tilled[k-2] and w.learned(4),"E works fresh patches to unlock planning")
    press_key(KEY_P)
    press_key(KEY_4)
    c.focus=I.centre(k+2)
    c.altitude=28.
    c.angle=1.26
    for i:int in 120:
        await process_frame
        if c.view>=.995:break
    await see()
    var start:=c.unproject_position(V.point(I.centre(k+1)))
    var end:=c.unproject_position(V.point(I.centre(k+4)))
    var last:=c.unproject_position(V.point(I.centre(k+5)))
    check(c.overhead() and h.brush==4 and c.pick(start,w,true).distance_to(I.centre(k+1))<.2 and not c.pick(start,w).is_finite(),"only the rotavator may plan on the wheat grid")
    button(start,true)
    drag_to(end)
    drag_to(start)
    drag_to(end)
    await see()
    check(not h.tip.contains("Survey") and h.tip.contains("queued"),"wheat work needs no home plot survey")
    check(h.site_valid and W.wheat_cell(h.aim_point)==V.COUNT+k+4 and w.orders.size()==4,"pointer shows correct pass and a fast overlapping drag queues once per patch")
    button(last,false)
    await see()
    check(game.dragging=="" and t.paused and w.orders.size()==5,"release catches the final patch")
    var good:=true
    for n:int in w.orders.size():
        var code:=w.orders[n]
        good=good and W.order_tool(code)==4 and W.plan_position(W.order_cell(code))==I.centre(k+1+n)
    check(good,"ordered field positions decode correctly")
    press_key(KEY_Z)
    check(w.orders.size()==4,"undo removes the last field pass")
    press_key(KEY_O)
    await see()
    check(not t.paused and w.live_actor==1,"Play starts visible field work")
    for n:int in 200:
        if w.orders.is_empty():break
        game._process(.1)
    await see()
    check(w.orders.is_empty() and w.ings.tilled[k+1] and w.ings.tilled[k+4] and not w.ings.tilled[k+5],"worker completes the painted row only")
    check(wheat.rows[3].visible_instance_count==7 and w.water.treatment==old,"seven furrow patches, home garden unchanged")
    print("FIELD ROTAVATOR ",checks," failed=",failed)
    game.finish(int(failed))
