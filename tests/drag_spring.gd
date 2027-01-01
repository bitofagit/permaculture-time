extends "res://tests/field_controls.gd"
## Exercise the real time strip and game loop. No direct seek or crop update.
const G:=preload("res://sim/garden.gd")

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
    game.start_files(ProjectSettings.globalize_path("user://test-farms/spring-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("quick")
    var t:=game.clock
    var h:=game.hud
    var w:=game.state
    var g:=w.garden
    t.paused=true
    w.minute+=93*t.DAY # 1 January
    var spot:=Vector2(1,16)
    var index:=g.sites.size()-1
    if not g.plant(G.ids["tomato"],spot,0,w.minute):
        check(false,"plant test tomato")
        game.finish(1)
        return
    g.flora.rows.append([Vector2(8,18),4,w.minute])
    await see()
    var original:=w.snapshot()
    press_key(KEY_T)
    await see()
    game.cam.focus=spot
    check(t.testing and h.hits.has("line") and h.track.size.x>0.,"T opens the time strip")
    if not h.hits.has("line") or game.crops.models.size()<=index:
        game.finish(1)
        return
    var crop:=game.crops.models[index]
    var start:=h.track.position+Vector2(0,18)
    var day:=Vector2(h.track.size.x/365.,0.)
    var spring:=start+day*152.
    t.replay_budget_usec=1
    button(start,true)
    check(game.dragging=="scrub","mouse down grabs the pin")
    drag_to(start+day*52.)
    await process_frame
    check(t.dragging_strip and t.sprouts.active and t.cursor==0 and not crop.visible,"dormant winter at the first dragged date")
    drag_to(spring)
    await process_frame
    var shoot:=crop.scale.y
    check(t.cursor==0 and t.goal==152*t.DAY and t.waiting and h.clock.sprouts.active and h.hits.has("line"),"HUD tracks spring before simulation advances")
    check(crop.is_visible_in_tree() and shoot>.01 and g.stage(index+1)==0,"new shoot on the first frame with the mouse held")
    check(game.bedding.copies[-1].visible and game.bedding.copies[-1].scale.y>.95,"bed grows on the same frame")
    drag_to(start+day*224.)
    await process_frame
    check(crop.scale.y>shoot and t.cursor==0,"dragging on to summer makes the shoot larger")
    drag_to(spring)
    await process_frame
    check(is_equal_approx(crop.scale.y,shoot) and t.cursor==0 and w.snapshot()==original,"drag backwards reproduces the same spring without changing the farm")
    button(spring,false)
    await process_frame
    check(game.dragging=="" and not t.dragging_strip and t.cursor>0 and t.waiting and t.sprouts.active and is_equal_approx(crop.scale.y,shoot),"release keeps spring visible during catch-up")
    t.replay_budget_usec=t.REPLAY_BUDGET_USEC
    press_key(KEY_BACKSPACE)
    await see()
    check(t.at_pin() and not t.waiting and not t.sprouts.active and not crop.visible,"Backspace cancels the forecast and restores winter")
    press_key(KEY_T)
    await see()
    check(t.confirm,"T asks before leaving the pin")
    press_key(KEY_ENTER)
    check(not t.testing and not t.sprouts.active and w.snapshot()==original,"returning to the pin restores the original farm")
    print("DRAG SPRING ",checks," failed=",failed)
    game.finish(int(failed))
