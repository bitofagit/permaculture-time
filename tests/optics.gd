extends "res://tests/tour.gd"
var failed:=false
var count:=0

func test(ok:bool,label:String) -> void:
    expect(ok,label)
    if not ok:failed=true
    else:count+=1

func click(id:String)->void:
    if not game.hud.hits.has(id):failed=true
    super.click(id)

func send(event:InputEvent) -> void:
    Input.parse_input_event(event)
    Input.flush_buffered_events()

# A headless window still handles look events. Only a focused desktop
# window may actually take the system cursor.
func pointer_released()->bool:
    return not game.owns_mouse and Input.mouse_mode==Input.MOUSE_MODE_VISIBLE

func look_active()->bool:
    if not game.looking():return false
    if DisplayServer.get_name()=="headless" or not get_window().has_focus():
        return pointer_released()
    return game.owns_mouse and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED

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

# Aim at an actual moving subject. Mouse analysis should identify it in
# one click, even if the player turns away before opening the journal.
func sheep_scan()->void:
    var h:=game.hud
    var c:=game.cam
    var sheep:=game.grove.flocks[0]
    game.travel(Vector2(sheep.global_position.x,sheep.global_position.z+3.5))
    key(KEY_G)
    key(KEY_8)
    # Allow for the eye-level transition and the slower visibility survey.
    var elapsed:=0.
    while elapsed<1.25:
        var d:=sheep.to_global(Vector3(0.,.68,0.))-c.global_position
        c.yaw=atan2(-d.x,-d.z)
        c.pitch=atan2(d.y,Vector2(d.x,d.z).length())
        await get_tree().process_frame
        elapsed+=minf(get_process_delta_time(),.1)
        if elapsed>.25 and c.lens>=.99 and c.sample_hit and c.animal_kind>=0:break
    test(look_active() and c.optic==c.Optic.LIFE and c.sample_hit and h.readings()[0]=="Sheep","8 aims the wildlife lens at a sheep")
    var slot:=h.scan_slot()
    var centre:=h.size*.5
    mouse(centre,true)
    mouse(centre,false)
    await frames(3)
    test(slot>=h.STOCK_START and h.note_slot==slot and h.recent_scan() and h.note_caption=="Sheep","one click identifies the sheep in a new journal card")
    var source:=c.animal_id
    glance()
    await frames(4)
    test(c.animal_id!=source,"move the sight off the scanned sheep")
    key(KEY_J)
    test(h.menu=="Almanac" and h.note_open and h.note_slot==slot and h.note_line.contains("Sheep") and h.same_note(),"J opens the sheep entry after turning away")
    key(KEY_ESCAPE)
    await frames(3)
    game.travel(Vector2(2,0))

func _ready() -> void:
    var c:=game.cam
    var h:=game.hud
    var s:=game.state
    game.clock.paused=true
    await frames(17)
    test(not c.first and s.held==0 and look_active(),"start empty-handed in mouse look")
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
    test(not game.looking() and pointer_released() and c.yaw==last_yaw,"Tab frees empty-handed cursor")
    click("digital")
    test(not h.analogue,"clock operates with released cursor")
    click("digital")
    mouse(Vector2(600,340),true)
    mouse(Vector2(600,340),false)
    test(look_active(),"landscape resumes mouse look")
    key(KEY_I)
    test(h.kit and not game.looking() and pointer_released(),"empty-handed sidebar releases cursor")
    key(KEY_I)
    test(not h.kit and look_active(),"closing sidebar restores mouse look")
    key(KEY_ESCAPE)
    glance()
    test(not game.looking() and pointer_released() and c.yaw==last_yaw,"pause menu stops mouse look")
    key(KEY_ESCAPE)
    test(look_active(),"resume restores mouse look")
    key(KEY_B)
    glance()
    test(not game.looking() and pointer_released() and c.yaw==last_yaw,"map ignores unbuttoned mouse motion")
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
    test(look_active(),"map exit restores mouse look")
    key(KEY_G)
    await photo("normal",22)
    test(c.kind==c.Kind.LENS and look_active(),"goggles enable mouse look")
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
    test(not game.looking() and pointer_released() and c.yaw==angle,"Tab frees pointer")
    key(KEY_TAB)
    test(look_active(),"Tab resumes aiming")
    key(KEY_ESCAPE)
    await photo("menu")
    test(h.menu=="Walk" and not game.looking() and pointer_released(),"menu releases cursor")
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
    # Repeating sounds are not started on the headless audio driver.
    test(h.rain_level==2 and game.sound.rain_level==2 and not game.sound.muted,"rain off leaves master sound on")
    if DisplayServer.get_name()!="headless":
        test(game.sound.players["shower"].stream_paused and not game.sound.players["beck"].stream_paused,"mute rain separately")
    click("rain_mix")
    test(h.rain_level==0 and game.sound.rain_level==0 and not game.sound.players["shower"].stream_paused,"resume soft rain")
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
    test(c.optic==c.Optic.LIGHT,"7 selects light")
    key(KEY_X,true)
    await photo("contours",12)
    test(c.optic==c.Optic.CONTOURS and c.overlay()==0 and c.sample_hit and h.readings()[0].ends_with("elevation"),"contour lens and reverse cycle")
    key(KEY_1)
    key(KEY_X)
    await photo("water",12)
    test(c.overlay()==1 and c.sample_hit and h.readings()[1].ends_with("L/min"),"live water lens")
    key(KEY_5)
    test(c.optic==c.Optic.SOIL,"5 selects soil")
    await photo("soil",12)
    test(c.overlay()==2 and c.sample_hit and h.readings()[0].ends_with("in soil"),"inspect root zone")
    var slot:=h.scan_slot()
    var hold:=InputEventKey.new()
    hold.keycode=KEY_E
    hold.pressed=true
    send(hold)
    await frames(2)
    test(h.scan_down and h.scan_time>0. and not h.recent_scan(),"hold E to start a soil scan")
    var elapsed:=0.
    while not h.recent_scan() and elapsed<h.WAIT+.5:
        await get_tree().process_frame
        elapsed+=minf(get_process_delta_time(),.1)
    hold.pressed=false
    send(hold)
    await frames(2)
    test(h.recent_scan() and h.note_slot==slot and h.note_caption.ends_with("in soil") and h.hits.has("read_scan"),"completed scan identifies this soil sample")
    key(KEY_J)
    test(h.menu=="Almanac" and h.note_open and h.same_note() and h.note_slot==slot,"J opens that exact journal entry")
    key(KEY_ESCAPE)
    await frames(3)
    key(KEY_TAB)
    await frames(3)
    click("optic"+str(c.Optic.CONTOURS))
    test(c.optic==c.Optic.CONTOURS and c.overlay()==0,"direct lens selection")
    click("menu")
    await frames(3)
    test(h.menu=="Walk","open menu from optic picker")
    click("dev")
    test(s.mode==s.Mode.FARM and c.optic==c.Optic.CONTOURS,"Farm keeps its numbered lens when leaving Dev")
    click("close")
    await frames(3)
    key(KEY_TAB)
    await sheep_scan()
    game._notification(NOTIFICATION_WM_WINDOW_FOCUS_OUT)
    test(pointer_released(),"focus loss releases mouse")
    game.sync_pointer()
    test(look_active(),"resume look under the current focus rules")
    key(KEY_B)
    test(not game.looking() and pointer_released() and c.overhead(),"map restores cursor")
    key(KEY_T)
    key(KEY_ESCAPE)
    await frames(3)
    click("dev")
    test(s.mode==s.Mode.FARM and game.clock.testing,"Dev toggle locked during trial")
    print("CHECK ",count," optical and pointer checks")
    game.finish(2 if failed else 0)
