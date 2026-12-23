extends "res://tests/sun.gd"

# Feed window coordinates through Godot, including the canvas stretch and
# the normal input/GUI routing. Direct calls into gestures bypass those.
func down_at(at:Vector2,down:bool,shift:bool=false,twice:bool=false) -> void:
    var e:=InputEventMouseButton.new()
    e.button_index=MOUSE_BUTTON_LEFT
    e.pressed=down
    e.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
    e.shift_pressed=shift
    e.double_click=twice
    e.position=get_viewport().get_final_transform()*at
    e.global_position=e.position
    send(e)

func across(at:Vector2,shift:bool=false) -> void:
    var e:=InputEventMouseMotion.new()
    var transform:=get_viewport().get_final_transform()
    e.position=transform*at
    e.global_position=e.position
    e.relative=e.position-transform*game.hud.pointer
    e.button_mask=MOUSE_BUTTON_MASK_LEFT
    e.shift_pressed=shift
    send(e)

func _ready() -> void:
    var t:=game.clock
    var h:=game.hud
    var s:=game.state
    var c:=game.cam
    t.paused=true
    if "--demonstrate" in OS.get_cmdline_user_args():
        await first_drag()
        game.finish(2 if failed else 0)
        return
    await frames(15)
    var pin:=s.snapshot()
    key(KEY_T)
    await photo("fresh_pin",50)
    var a:=h.track.position+Vector2(0,18)
    var b:=a+Vector2(1242,0)
    test(t.end==0. and t.at_pin() and h.clicked(b)=="line","the first full day is clickable without adding history")
    down_at(a,true)
    test(game.dragging=="scrub","fresh T accepts a pointer press on the pin")
    var noon:=a+Vector2(1242.*260./1440.,0.)
    across(noon)
    await frames(3)
    test(absf(t.goal-260.)<.01 and t.forecast_from<0,"drag from a fresh T reaches noon without Play or a forecast")
    var sun:=s.sun_at(720.)
    test(game.sky_direction.distance_to(sun)<.001 and not h.fixed_light,"sun follows the ordinary held drag")
    down_at(noon,false)
    await photo("released",4)
    test(game.sky_direction.distance_to(sun)<.001 and absf(t.display_time()-720.)<.01,"sun and clock hold at noon after release during replay")
    await settle_pin()
    test(absf(t.position()-260.)<.01 and t.paused and t.forecast_from<0 and s.water.balance_error()==0,"farm catches up at full detail")
    var midday:=s.snapshot()
    down_at(noon,true,false,true)
    across(b)
    down_at(b,false)
    await settle_pin()
    test(t.testing and not t.confirm and t.position()==1440. and t.estimated() and t.forecast_from==t.window,"second grab moves past midnight using forecast only beyond the detail limit")
    down_at(b,true)
    across(noon)
    down_at(noon,false)
    await settle_pin()
    test(midday==s.snapshot(),"return from tomorrow restores the same water and jobs at noon")
    down_at(noon,true)
    across(a)
    down_at(a,false)
    await settle_pin()
    test(s.snapshot()==pin and t.at_pin(),"drag left restores the full original farm")
    key(KEY_T)
    key(KEY_ENTER)
    await frames(45)
    key(KEY_T)
    await frames(45)
    down_at(a,true,true)
    var slow:=a+Vector2(240,0)
    across(slow,true)
    await frames(2)
    test(absf(t.goal-60.)<.01 and h.fine_step==.25,"Shift works from an empty timeline on the first drag")
    down_at(slow,false,true)
    await settle_pin()
    var badge:=h.hits["time_badge"].get_center()
    var view:=Vector2(c.angle,c.yaw)
    down_at(badge,true)
    across(badge+Vector2(100,0))
    down_at(badge+Vector2(100,0),false)
    await frames(3)
    test(absf(t.goal-260.)<.01 and view==Vector2(c.angle,c.yaw) and c.focus.is_finite(),"upper pin also controls the sun without moving the camera")
    key(KEY_BACKSPACE)
    await settle_pin()
    test(t.at_pin() and s.snapshot()==pin and t.paused,"cancel an in-flight seek with Backspace")
    print("CHECK ",count," fresh timeline checks")
    game.finish(2 if failed else 0)

func first_drag() -> void:
    recording=true
    var h:=game.hud
    var t:=game.clock
    pointer_layer=Control.new()
    pointer_layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
    h.add_child(pointer_layer)
    pointer_layer.draw.connect(draw_pointer)
    pointer_layer.visible=false
    await frames(25)
    key(KEY_T)
    cue("pin")
    await frames(46)
    key(KEY_I)
    h.pointer=Vector2(730,320)
    pointer_layer.visible=true
    cue("tilt")
    await glide(Vector2(551,475),Vector2(270,-225),45)
    lift_mouse()
    var a:=h.track.position+Vector2(0,18)
    cue("bead")
    await hover(a,34)
    pressed=true
    mouse(a,true)
    pointer_layer.queue_redraw()
    await frames(15)
    cue("drag")
    var target:=a+Vector2(h.track.size.x*561.005/1440.,0.)
    await hover(target,147)
    cue("dusk")
    await frames(20)
    cue("fine")
    await glide(target,Vector2(-144,0),61,true)
    await frames(22)
    lift_mouse()
    await settle_pin()
    test(absf(t.position()-525.)<.02 and not t.waiting,"first drag and fine adjustment without forecast buttons")
    cue("picked")
    await frames(42)
    cue("end")
