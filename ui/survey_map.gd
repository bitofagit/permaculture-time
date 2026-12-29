extends "res://ui/survey_land.gd"
## An overlay, deliberately separate from Ponder. The player can check
## a town corner while riding without getting a planning brush there.
var press:=Vector2.INF
var origin:=Vector2.ZERO
var moving:=false
var message:=""
var expiry:=0.
var stick:=Vector2.ZERO
var triggers:=Vector2.ZERO
var pad_zoom:=0.
var axes:=Vector2.ZERO
var shortcuts:Dictionary={}
var saved_marks:Dictionary[String,Vector2]={}
var source:=""
var player_name:="You"
var version:=""
var closed:=false
var action_down:=""
# Tests substitute a private clipboard so a playtest never overwrites a
# real player's copied text. The native target is used in the game.
var write_report:Callable=DisplayServer.clipboard_set if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD) else Callable()

func layout()->void:
    frame=Rect2(32,100,size.x-410,size.y-144)
    board.position=frame.position
    board.size=frame.size
    chart.size=frame.size
    metres=clampf(metres,fit(),100.)
    repaint()

func fit()->float:return minf(frame.size.x/region.size.x,frame.size.y/region.size.y)*.955

func start(at:Vector2,direction:Vector2,mode:String,id:String,nickname:String,pad:bool)->void:
    source=mode
    world_id=id
    player_name=nickname
    here=at
    facing=direction
    focus=region.get_center() if case_name!="" else constrain(here)
    pin=saved_marks.get(world_id,Vector2.INF)
    version=str(ProjectSettings.get_setting("application/config/version"))
    pad_active=pad
    closed=false
    hand=Vector2.INF
    reticle=pad
    expiry=0.
    message=""
    cancel_drag()
    show()
    layout()
    metres=fit() if case_name!="" else 5.4
    repaint()

func cancel_drag()->void:
    stick=Vector2.ZERO
    triggers=Vector2.ZERO
    axes=Vector2.ZERO
    press=Vector2.INF
    action_down=""
    moving=false

func repaint()->void:
    queue_redraw()
    chart.queue_redraw()

func zoom(ratio:float,anchor:Vector2)->void:
    var point:=unproject(anchor)
    metres=clampf(metres*ratio,fit(),100.)
    # Preserve the ground under the cursor even on a Magic Mouse, where
    # one swipe can produce many tiny fractional wheel events.
    focus=constrain(focus+point-unproject(anchor))
    repaint()

func mark(p:Vector2)->void:
    if not inside(p):return
    pin=p
    saved_marks[world_id]=pin
    message=""
    repaint()

func coords(p:Vector2)->String:
    # Never run X or Z through key-binding substitution. They are axes.
    return "X %.2f    Z %.2f"%[p.x,p.y]

func report(player:bool=false)->String:
    var who:=player or not pin.is_finite()
    var p:=here if who else pin
    var place:=area(p) if case_name=="" else case_name+" (local)"
    var heading:=R.T.bearing(facing)
    return "Permaculture Time "+version+" | "+place+" | "+(player_name if who else "Pin")+" | "+coords(p)+" m | "+source+" | Facing "+heading

func operate(id:String)->void:
    match id:
        "close":closed=true
        "clear":
            saved_marks.erase(world_id)
            pin=Vector2.INF
            message=""
        "pin":mark(focus)
        "home":
            focus=here
            metres=fit() if case_name!="" else 9.
        "find":
            if pin.is_finite():
                focus=pin
                metres=maxf(metres,12.)
        "fit":
            focus=region.get_center()
            metres=fit()
        "in":zoom(1.6,frame.get_center())
        "out":zoom(.625,frame.get_center())
        "copy","player":
            var value:=report(id=="player")
            expiry=3.
            if write_report.is_valid():
                write_report.call(value)
                message="Copied   ·   Paste into chat"
            else:message="Use the numbers above"
    repaint()

func hit(p:Vector2)->String:
    for k:String in hits:
        if hits[k].has_point(p):return k
    return ""

func mouse_at(p:Vector2)->void:
    pad_active=false
    reticle=false
    hand=p
    if press.is_finite():
        moving=moving or press.distance_squared_to(p)>16.
        if moving:focus=constrain(origin+(p-press)/metres)
    repaint()

func mouse_click(event:InputEventMouseButton)->void:
    var p:=event.position
    mouse_at(p)
    if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
        if event.pressed and frame.has_point(p) and not press.is_finite():
            zoom(pow(1.25,(1. if event.button_index==MOUSE_BUTTON_WHEEL_UP else -1.)*clampf(absf(event.factor),.025,5.)),p)
        return
    if event.button_index==MOUSE_BUTTON_RIGHT:
        if event.pressed and frame.has_point(p):operate("clear")
        return
    if event.button_index!=MOUSE_BUTTON_LEFT:return
    if event.pressed:
        action_down=hit(p)
        if frame.has_point(p):
            press=p
            origin=focus
            moving=false
    else:
        if press.is_finite():
            if not moving and frame.has_point(p):mark(unproject(p))
        elif action_down!="" and action_down==hit(p):operate(action_down)
        action_down=""
        press=Vector2.INF
        moving=false

func press_key(k:Key)->void:
    match k:
        KEY_M,KEY_Q,KEY_ESCAPE:operate("close")
        KEY_C:operate("copy")
        KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:operate("pin")
        KEY_BACKSPACE,KEY_DELETE:operate("clear")
        KEY_HOME:operate("home")
        KEY_EQUAL,KEY_PLUS,KEY_KP_ADD:operate("in")
        KEY_MINUS,KEY_KP_SUBTRACT:operate("out")
        KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN:
            var direction:=Vector2(float(k==KEY_RIGHT)-float(k==KEY_LEFT),float(k==KEY_DOWN)-float(k==KEY_UP))
            focus=constrain(focus-direction*18./metres)
            reticle=true
            repaint()

func pad_button(logical:int)->void:
    pad_active=true
    reticle=true
    match logical:
        JOY_BUTTON_A:operate("pin")
        JOY_BUTTON_B,JOY_BUTTON_START:operate("close")
        JOY_BUTTON_X:operate("copy")
        JOY_BUTTON_Y:operate("home")
        JOY_BUTTON_LEFT_SHOULDER:operate("out")
        JOY_BUTTON_RIGHT_SHOULDER:operate("in")
        JOY_BUTTON_LEFT_STICK:operate("fit")
        JOY_BUTTON_RIGHT_STICK:operate("clear")
        JOY_BUTTON_DPAD_LEFT:press_key(KEY_LEFT)
        JOY_BUTTON_DPAD_RIGHT:press_key(KEY_RIGHT)
        JOY_BUTTON_DPAD_UP:press_key(KEY_UP)
        JOY_BUTTON_DPAD_DOWN:press_key(KEY_DOWN)
    repaint()

func consume(event:InputEvent)->void:
    if event is InputEventKey:
        var key:=event as InputEventKey
        if key.pressed and (not key.echo or key.keycode in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_MINUS,KEY_EQUAL]):
            pad_active=false
            press_key(key.keycode)
    elif event is InputEventMouseMotion:
        var motion:=event as InputEventMouseMotion
        if not motion.relative.is_zero_approx():mouse_at(motion.position)
    elif event is InputEventMouseButton:mouse_click(event as InputEventMouseButton)
    elif event is InputEventPanGesture:
        var pan:=event as InputEventPanGesture
        mouse_at(pan.position)
        if frame.has_point(hand):zoom(exp(clampf(-pan.delta.y*.09,-1.,1.)),hand)
    elif event is InputEventMagnifyGesture:
        var pinch:=event as InputEventMagnifyGesture
        mouse_at(pinch.position)
        if frame.has_point(hand):zoom(pinch.factor,hand)
    elif event is InputEventJoypadButton:
        var b:=event as InputEventJoypadButton
        if b.pressed:pad_button(bindings.resolve(Bindings.MAP,b.button_index))
    elif event is InputEventJoypadMotion:
        var a:=event as InputEventJoypadMotion
        match a.axis:
            JOY_AXIS_LEFT_X:axes.x=a.axis_value
            JOY_AXIS_LEFT_Y:axes.y=a.axis_value
            JOY_AXIS_TRIGGER_LEFT:triggers.x=maxf(0.,a.axis_value)
            JOY_AXIS_TRIGGER_RIGHT:triggers.y=maxf(0.,a.axis_value)

func tick(dt:float)->void:
    if size!=frame.size+Vector2(410,144):layout()
    if expiry>0.:
        expiry-=dt
        if expiry<=0.:
            message=""
            queue_redraw()
    stick=axes.limit_length() if axes.length()>.21 else Vector2.ZERO
    pad_zoom=triggers.y-triggers.x
    if stick.length_squared()>.001 or absf(pad_zoom)>.16:
        pad_active=true
        reticle=true
        if absf(pad_zoom)>.16:zoom(exp(pad_zoom*dt*2.),frame.get_center())
        focus=constrain(focus-stick*stick.length()*(dt*515./metres))
        repaint()

# World labels use raw text so remapping the X key never alters an axis.
func raw(p:Vector2,s:String,px:int,c:Color,font:Font=bold,w:float=-1.)->void:
    draw_string(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,w,px,c)

func keycap(id:String,r:Rect2,title:String,hot:=false)->void:
    hits[id]=r
    enamel(r,hot or action_down==id,not pad_active and r.has_point(hand),false)
    draw_string(bold,r.position+Vector2(0,r.size.y*.5+6.),title,HORIZONTAL_ALIGNMENT_CENTER,r.size.x,17,INK if hot or action_down==id else SNOW)

func _draw()->void:
    if not visible:return
    hits.clear()
    draw_rect(Rect2(Vector2.ZERO,size),Color("102823"))
    draw_rect(Rect2(Vector2(12,12),size-Vector2(24,24)),Color("B6955A"),false,1.4)
    panel(frame.grow(4.),Color("665334"),6,BRASS)
    raw(Vector2(33,63),"Survey map",40,SNOW,display)
    raw(Vector2(302,60),"MOSSBECK   /   THE VALLEY" if case_name=="" else case_name,17,BRASS,caps,490.)
    keycap("home",Rect2(frame.end.x-341,35,129,40),"Find me")
    keycap("fit",Rect2(frame.end.x-203,35,96,40),"Fit all")
    keycap("out",Rect2(frame.end.x-97,35,44,40),"−")
    keycap("in",Rect2(frame.end.x-47,35,47,40),"+")
    var x:=frame.end.x+30.
    var a:=Vector2(x,frame.position.y)
    var close_label:=back_label() if pad_active else bindings.key_name(bindings.primary(Bindings.KEYBOARD,KEY_M))
    keycap("close",Rect2(size.x-169.,35,135,40),"Close   "+close_label)
    raw(Vector2(x,61),"NORTH UP",14,MINT,caps)
    var on:=pin.is_finite()
    var target:=pin if on else here
    panel(Rect2(a,Vector2(316,235)),PAPER,10,BRASS)
    raw(a+Vector2(18,35),"PINNED SPOT" if on else "YOUR POSITION",15,RED if on else PRINT,caps)
    raw(a+Vector2(18,77),area(target) if case_name=="" else case_name.get_slice(" · ",1),24,PRINT,display,282.)
    raw(a+Vector2(18,117),coords(target),20,INK,bold,286.)
    var detail:="Metres   ·   facing "+R.T.bearing(facing)
    if on:detail="%.1f m from you"%target.distance_to(here)+("   ·   "+R.T.bearing(target-here) if target.distance_to(here)>.1 else "")
    raw(a+Vector2(19,149),detail,17,PRINT,ui)
    var copy_label:=bindings.cap(Bindings.MAP,JOY_BUTTON_X) if pad_active else bindings.key_name(bindings.primary(Bindings.KEYBOARD,KEY_C))
    keycap("copy",Rect2(a+Vector2(15,172),Vector2(286,46)),"Copy coordinates    "+copy_label)
    if on:
        keycap("find",Rect2(a+Vector2(0,249),Vector2(155,42)),"Find pin")
        keycap("clear",Rect2(a+Vector2(164,249),Vector2(152,42)),"Clear pin")
    else:keycap("pin",Rect2(a+Vector2(0,249),Vector2(316,42)),"Pin centre   ·   Enter" if not pad_active else "Pin centre   ·   "+accept_label())
    raw(a+Vector2(0,332),"CROSSHAIR" if reticle or not frame.has_point(hand) else "POINTER",14,BRASS,caps)
    var q:=unproject(hand) if frame.has_point(hand) and not reticle else focus
    raw(a+Vector2(0,365),coords(q) if inside(q) else "Outside the map",21,SNOW)
    raw(a+Vector2(0,411),"YOU   /   "+source.to_upper(),14,MINT,caps,312.)
    raw(a+Vector2(0,442),coords(here),19,PALE)
    keycap("player",Rect2(a+Vector2(0,461),Vector2(316,42)),"Copy my position")
    raw(a+Vector2(0,537),message,18,BRASS)
    draw_line(a+Vector2(0,558),a+Vector2(315,558),Color("796B47"),1.)
    var lines:Array[String]=["Click to pin   ·   Drag to pan","Scroll or pinch to zoom","Right click clears the pin",close_label+" or Esc to close"]
    if pad_active:
        lines=["Left stick to pan   ·   Triggers zoom",accept_label()+" to pin   ·   "+copy_label+" to copy",bindings.cap(Bindings.MAP,JOY_BUTTON_Y)+" to find me   ·   R3 clears",back_label()+" to close"]
    for i:int in lines.size():raw(a+Vector2(0,591.+i*28.),lines[i],17,PALE,ui)
    raw(Vector2(34,size.y-22),"Positions in metres    ·    X increases westwards    ·    Z increases northwards" if case_name=="" else "Inspector Gardener    ·    Local coordinates in metres",15,MINT,ui)
