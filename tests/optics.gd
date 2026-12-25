extends "res://tests/tour.gd"
var failed:=false
var count:=0

func test(ok:bool,label:String) -> void:
    expect(ok,label)
    if not ok:failed=true
    else:count+=1

func send(event:InputEvent) -> void:
    Input.parse_input_event(event)
    Input.flush_buffered_events()

func key(code:Key,shift:bool=false) -> void:
    var e:=InputEventKey.new()
    e.keycode=code
    e.shift_pressed=shift
    e.pressed=true
    send(e)
    var up:=e.duplicate() as InputEventKey
    up.pressed=false
    send(up)

func glance() -> void:
    var motion:=InputEventMouseMotion.new()
    motion.relative=Vector2(63,22)
    motion.screen_relative=motion.relative
    send(motion)

func scroll_map(x:float,y:float) -> void:
    var swipe:=InputEventPanGesture.new()
    swipe.delta=Vector2(x,y)
    swipe.position=Vector2(600,300)
    send(swipe)

func wheel(factor:float) -> void:
    var e:=InputEventMouseButton.new()
    e.button_index=MOUSE_BUTTON_WHEEL_UP
    e.factor=factor
    e.pressed=true
    send(e)
    var up:=e.duplicate() as InputEventMouseButton
    up.pressed=false
    send(up)

func _ready() -> void:
    var c:=game.cam
    var h:=game.hud
    var s:=game.state
    game.clock.paused=true
    await frames(17)
    test(not c.first and s.held==0 and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED,"start empty-handed in mouse look")
    for first_person:bool in [false,true]:
        var start_yaw:=c.yaw
        var start_pitch:=c.pitch
        glance()
        test(c.first==first_person and c.yaw<start_yaw and c.pitch<start_pitch,"button-free look in "+("first person" if first_person else "third person"))
        key(KEY_V)
    var last_yaw:=c.yaw
    mouse(Vector2(600,340),true)
    test(game.dragging=="" and s.flag<0,"empty-handed click never starts work")
    mouse(Vector2(600,340),false)
    key(KEY_TAB)
    glance()
    test(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE and c.yaw==last_yaw,"Tab frees empty-handed cursor")
    click("digital")
    test(not h.analogue,"clock operates with released cursor")
    click("digital")
    mouse(Vector2(600,340),true)
    mouse(Vector2(600,340),false)
    test(Input.mouse_mode==Input.MOUSE_MODE_CAPTURED,"landscape resumes mouse look")
    key(KEY_I)
    test(h.kit and Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"empty-handed sidebar releases cursor")
    key(KEY_I)
    test(not h.kit and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED,"closing sidebar restores mouse look")
    key(KEY_ESCAPE)
    glance()
    test(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE and c.yaw==last_yaw,"pause menu stops mouse look")
    key(KEY_ESCAPE)
    test(Input.mouse_mode==Input.MOUSE_MODE_CAPTURED,"resume restores mouse look")
    key(KEY_B)
    glance()
    test(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE and c.yaw==last_yaw,"map ignores unbuttoned mouse motion")
    await photo("bird",49)
    var anchor:=c.focus
    var high:=c.altitude
    scroll_map(.01,-1.25)
    test(c.altitude<high and c.focus==anchor,"vertical Magic Mouse scroll zooms without drifting")
    scroll_map(0,1.25)
    test(is_equal_approx(c.altitude,high),"smooth scroll reverses")
    wheel(.25)
    test(is_equal_approx(c.altitude,high*pow(1.13,-.25)),"fractional wheel event counted once")
    high=c.altitude
    var pinch:=InputEventMagnifyGesture.new()
    pinch.factor=1.1
    send(pinch)
    test(c.altitude<high,"pinch zoom")
    scroll_map(2,0)
    test(c.focus!=anchor,"horizontal swipe pans")
    key(KEY_P)
    await photo("map")
    high=c.altitude
    scroll_map(0.,1.)
    test(c.altitude>high,"plan scroll zoom")
    var further:=c.altitude
    click("zoom_in")
    test(is_equal_approx(c.altitude,further/1.13),"map zoom button")
    key(KEY_P)
    await frames(45)
    test(Input.mouse_mode==Input.MOUSE_MODE_CAPTURED,"map exit restores mouse look")
    key(KEY_G)
    await photo("normal",22)
    test(c.kind==c.Kind.LENS and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED,"goggles capture cursor")
    var angle:=c.yaw
    var tilt:=c.pitch
    glance()
    test(c.yaw<angle and c.pitch<tilt,"unbuttoned mouse motion turns head")
    scroll_map(.02,-1.)
    test(c.mag>1.,"goggles touch zoom")
    key(KEY_X)
    test(c.optic==c.Optic.WATER and c.overlay()==1,"Farm cycles through the expanded optics")
    key(KEY_1)
    key(KEY_TAB)
    await frames(4)
    angle=c.yaw
    glance()
    test(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE and c.yaw==angle,"Tab frees pointer")
    key(KEY_TAB)
    test(Input.mouse_mode==Input.MOUSE_MODE_CAPTURED,"Tab resumes aiming")
    key(KEY_ESCAPE)
    await photo("menu")
    test(h.menu=="Walk" and Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"menu releases cursor")
    high=c.mag
    scroll_map(0,-1.)
    test(c.mag==high,"menu blocks zoom")
    click("dev")
    await photo("dev")
    test(s.mode==s.Mode.DEV,"direct Dev toggle")
    if h.menu=="":
        key(KEY_ESCAPE)
        await frames(4)
    click("page6")
    await photo("settings")
    click("rain_mix")
    test(h.rain_level==1 and game.sound.rain_trim== -8.,"faint rain")
    click("rain_mix")
    test(game.sound.players["shower"].stream_paused and not game.sound.players["beck"].stream_paused,"mute rain separately")
    click("rain_mix")
    test(h.rain_level==0 and not game.sound.players["shower"].stream_paused,"resume soft rain")
    click("zoom_gain")
    click("zoom_gain")
    test(h.zoom_gain==0,"choose fine zoom")
    click("gain")
    click("invert")
    test(c.look_gain>1. and h.invert_scroll,"sensitivity and scroll controls")
    click("close")
    await frames(3)
    scroll_map(0,1.)
    test(c.mag>high,"inverted smooth scroll")
    high=c.mag
    wheel(.5)
    test(is_equal_approx(c.mag,high*pow(1.32,-.5*h.GAINS[0])),"fine zoom scales wheel deltas")
    game.travel(Vector2(2,0))
    for i:int in 183:s.advance()
    game.changed=true
    c.pitch=-.64
    key(KEY_G)
    await frames(20)
    key(KEY_7)
    key(KEY_X,true)
    await photo("contours",12)
    test(c.overlay()==0 and c.sample_hit and h.readings()[0].ends_with("elevation"),"contour lens and reverse cycle")
    key(KEY_1)
    key(KEY_X)
    await photo("water",12)
    test(c.overlay()==1 and c.sample_hit and h.readings()[1].ends_with("L/min"),"live water lens")
    key(KEY_4)
    await frames(2)
    mouse(Vector2(600,320),true)
    mouse(Vector2(600,320),false)
    await photo("soil",12)
    test(c.overlay()==2 and c.sample_hit and h.readings()[0].ends_with("in soil"),"click to inspect root zone")
    key(KEY_TAB)
    await frames(3)
    click("optic4")
    test(c.overlay()==0,"direct lens selection")
    click("menu")
    await frames(3)
    click("dev")
    test(s.mode==s.Mode.FARM and c.optic==c.Optic.CONTOURS,"Farm keeps its numbered lens when leaving Dev")
    click("close")
    await frames(3)
    key(KEY_TAB)
    game._notification(NOTIFICATION_WM_WINDOW_FOCUS_OUT)
    test(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"focus loss releases mouse")
    game.sync_pointer()
    key(KEY_B)
    test(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE and c.overhead(),"map restores cursor")
    key(KEY_T)
    key(KEY_ESCAPE)
    await frames(3)
    click("dev")
    test(s.mode==s.Mode.FARM and game.clock.testing,"Dev toggle locked during trial")
    print("CHECK ",count," optical and pointer checks")
    game.finish(2 if failed else 0)
