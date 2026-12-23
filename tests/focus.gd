extends "res://tests/optics.gd"

func switch_back() -> void:
    # Exercise both app and window notifications. macOS can deliver both.
    game._notification(NOTIFICATION_WM_WINDOW_FOCUS_OUT)
    game._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
    test(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"switching away releases the pointer")
    game._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
    game._notification(NOTIFICATION_WM_WINDOW_FOCUS_IN)
    game.sync_pointer()

func native_switch() -> void:
    var other:=Window.new()
    other.visible=false
    other.force_native=true
    other.title="Mossbeck focus check"
    other.size=Vector2i(280,120)
    game.add_child(other)
    other.show()
    other.grab_focus()
    await frames(12)
    test(other.has_focus() and not get_window().has_focus(),"second native window received focus")
    test(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"native focus loss uncaptures")
    get_window().grab_focus()
    await frames(12)
    test(get_window().has_focus() and game.hud.menu=="" and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED,"native window return restores camera without another press")
    var before:=game.cam.yaw
    glance()
    test(game.cam.yaw!=before,"camera moves after native reactivation")
    other.queue_free()
    await frames(4)

func _ready() -> void:
    game.clock.paused=true
    await frames(15)
    # Use normal play behaviour, including the automatic pause on focus loss.
    game.captured=false
    var cam:=game.cam
    var h:=game.hud
    var w:=game.state
    var centre:=h.size*.5
    test(game.looking() and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED,"initial mouse look")
    key(KEY_ESCAPE)
    await frames(3)
    mouse(Vector2(65,245),true)
    mouse(Vector2(65,245),false)
    test(h.menu=="" and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED,"scenery click dismisses Escape menu")
    if h.menu!="":key(KEY_ESCAPE)
    key(KEY_ESCAPE)
    await frames(3)
    await native_switch()
    if h.menu!="":key(KEY_ESCAPE)
    Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
    game.sync_pointer()
    test(Input.mouse_mode==Input.MOUSE_MODE_CAPTURED,"recover if the OS releases the pointer while focused")
    w.kit=1<<4
    game.choose(4)
    for first:bool in [false,true]:
        cam.first=first
        key(KEY_ESCAPE)
        await frames(3)
        switch_back()
        mouse(centre,true)
        mouse(centre,false)
        var before:=cam.yaw
        glance()
        test(cam.first==first and game.looking() and cam.yaw!=before and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED,"Escape and return to "+("first" if first else "third")+" person")
        test(game.dragging=="" and w.experience[4]==0,"activation click cannot run rotavator")
        if h.menu!="":key(KEY_ESCAPE)
    mouse(centre,true)
    test(game.dragging=="work","next intentional press still works")
    game._notification(NOTIFICATION_WM_WINDOW_FOCUS_OUT)
    mouse(centre,true)
    test(game.dragging=="" and not game.looking(),"background press cannot restart a tool stroke")
    game._notification(NOTIFICATION_WM_WINDOW_FOCUS_IN)
    mouse(centre,false)
    test(game.dragging=="" and game.looking(),"focus click released after re-entry is safe")
    key(KEY_G)
    key(KEY_ESCAPE)
    switch_back()
    mouse(centre,true)
    mouse(centre,false)
    test(game.looking() and cam.kind==cam.Kind.LENS and cam.optic==cam.Optic.DISTANCE,"activation click keeps lens")
    if h.menu!="":key(KEY_ESCAPE)
    mouse(centre,true)
    mouse(centre,false)
    test(cam.optic==cam.Optic.CLOSE,"next deliberate click changes the lens")
    key(KEY_G)
    switch_back()
    test(game.looking() and h.menu=="","automatic pause ends on return")
    if h.menu!="":key(KEY_ESCAPE)
    key(KEY_ESCAPE)
    await frames(3)
    click("page6")
    switch_back()
    mouse(centre,true)
    mouse(centre,false)
    test(h.menu=="Settings" and Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"keep settings open")
    key(KEY_ESCAPE)
    key(KEY_TAB)
    switch_back()
    test(cam.free_pointer and h.menu=="" and Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"preserve intentional Tab cursor")
    if h.menu!="":key(KEY_ESCAPE)
    key(KEY_TAB)
    game.travel(V.SHED+Vector2(0,1.6))
    await frames(3)
    key(KEY_I)
    switch_back()
    test(h.menu=="Catalogue" and not game.looking(),"keep catalogue open")
    key(KEY_ESCAPE)
    key(KEY_B)
    switch_back()
    test(cam.overhead() and h.menu=="" and Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"map returns to panning")
    if h.menu!="":key(KEY_ESCAPE)
    key(KEY_T)
    game.clock.confirm=true
    switch_back()
    await frames(2)
    switch_back()
    click("yes")
    test(game.clock.confirm and game.clock.testing and h.menu=="","leave time confirmation intact")
    print("CHECK ",count," focus checks")
    game.finish(2 if failed else 0)
