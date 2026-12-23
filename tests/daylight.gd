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
    recording=false
    send(e)
    recording=true

func _ready() -> void:
    recording=true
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
    test(t.end==0. and t.at_pin() and t.track_span()==365.*1440. and h.clicked(b)=="line","the year is available without adding history")
    down_at(a,true,true)
    test(game.dragging=="scrub","fresh T accepts a pointer press on the pin")
    var noon:=a+Vector2(260,0)
    across(noon,true)
    await frames(3)
    test(absf(t.goal-260.)<.01 and t.forecast_from<0,"Shift from a fresh T reaches noon without Play or a forecast")
    var sun:=s.sun_at(720.)
    test(game.sky_direction.distance_to(sun)<.001 and not h.fixed_light,"sun follows the held fine drag")
    down_at(noon,false,true)
    await photo("released",4)
    test(game.sky_direction.distance_to(sun)<.001 and absf(t.display_time()-720.)<.01,"sun and clock hold at noon after release during replay")
    await settle_pin()
    test(absf(t.position()-260.)<.01 and t.paused and t.forecast_from<0 and s.water.balance_error()==0,"farm catches up at full detail")
    var midday:=s.snapshot()
    var last_day:=a.lerp(b,92./365.)
    down_at(a,true,false,true)
    across(last_day)
    await frames(3)
    test(t.display_time()==92.*t.DAY+720. and t.goal==92.*t.DAY+260. and t.track_span()==t.YEAR,"annual drag chooses 31 December at the same hour")
    across(last_day+Vector2(719,0),true)
    await frames(2)
    test(t.label(t.goal).begins_with("31 Dec") and t.label(t.goal).ends_with("23:59:00"),"fine drag reaches the last minute of December")
    across(last_day+Vector2(721,0),true)
    await frames(3)
    test(t.label(t.goal).begins_with("1 Jan") and t.label(t.goal).ends_with("00:01:00") and h.fine_step==1.,"same held drag rolls through New Year")
    test(game.sky_direction.is_equal_approx(s.sun_at(t.anchor+t.goal)) and not h.fixed_light,"requested sky remains live across midnight")
    await settle_pin()
    await photo("new_year",3)
    test(t.testing and not t.confirm and t.position()==93.*1440.-459. and t.estimated() and t.forecast_from==t.window,"farm reaches January with the original detailed window intact")
    across(last_day+Vector2(719,0),true)
    await settle_pin()
    test(s.minute==93*1440-1 and t.track_span()==t.YEAR,"reverse through midnight keeps the year scale")
    down_at(last_day+Vector2(719,0),false,true)
    down_at(b,true)
    down_at(b,false)
    await settle_pin()
    test(t.position()==t.YEAR and t.end==t.YEAR and s.water.balance_error()==0,"the right edge is one full year after T")
    down_at(b,true)
    across(a)
    down_at(a,false)
    await settle_pin()
    test(s.snapshot()==pin and t.at_pin(),"drag left restores the full original farm")
    down_at(a,true,true)
    across(noon,true)
    down_at(noon,false,true)
    await settle_pin()
    test(midday==s.snapshot(),"return from the year restores the same water and jobs at noon")
    key(KEY_BACKSPACE)
    await settle_pin()
    key(KEY_T)
    key(KEY_ENTER)
    await frames(45)
    key(KEY_T)
    await frames(45)
    test(t.testing and t.at_pin() and t.end==0. and s.snapshot()==pin,"second pin starts at the original morning")
    down_at(a,true,true)
    var slow:=a+Vector2(60,0)
    across(slow,true)
    await frames(2)
    test(absf(t.goal-60.)<.01 and h.fine_step==1.,"Shift works from an empty timeline on the first drag")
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
    if h.menu=="Walk":game.command("close")
    await frames(25)
    key(KEY_T)
    cue("pin")
    await frames(46)
    key(KEY_I)
    h.pointer=Vector2(730,320)
    pointer_layer.visible=true
    cue("tilt")
    await glide(Vector2(551,475),Vector2(0,-239),45)
    lift_mouse()
    var a:=h.track.position+Vector2(0,18)
    cue("bead")
    await hover(a,34)
    pressed=true
    mouse(a,true)
    pointer_layer.queue_redraw()
    await frames(13)
    cue("date")
    var target:=a+Vector2(h.track.size.x*92./365.,0.)
    await hover(target,65)
    lift_mouse()
    await settle_pin()
    test(t.position()==92.*t.DAY,"drag to the last morning of December")
    cue("winter")
    await frames(28)
    cue("hours")
    await glide(target,Vector2(1010,0),202)
    await settle_pin()
    test(t.label(t.position()).begins_with("1 Jan"),"drag through New Year")
    cue("after")
    await frames(32)
    cue("reverse")
    await glide(target+Vector2(1010,0),Vector2(-60,0),43,true)
    await frames(20)
    lift_mouse()
    await settle_pin()
    test(t.label(t.position()).begins_with("31 Dec"),"drag back into December")
    cue("picked")
    await frames(40)
    cue("end")
