extends "res://ui/gestures.gd"
## One interaction path for the mouse and a virtual pointer. No global
## synthetic events, focus changes, cursor warps or extra simulation ticks.
## Physical axes are normalised before sensitivity. The dead zone is radial
## so a diagonal move has the same maximum speed as a straight one.
const DEAD:=.19
var pad_id:=-1
var pad_axes:=PackedFloat32Array([0.,0.,0.,0.,0.,0.])
var pad_move:=Vector2.ZERO
var pad_turn:=false
var pad_down:=false
# A tap opens the journal. Holding Select keeps the original secondary
# control. Negative means released or already handled, including focus loss.
const SELECT_HOLD:=.38
var select_elapsed:=-1.
var pad_work:=false
var pad_preview:=KEY_NONE
var last_panel:=""
var pad_cursor:=Vector2.ZERO
var pad_selection:=""
var top_button:=JOY_BUTTON_Y
var side_button:=JOY_BUTTON_X

func setup_pad()->void:
    Input.joy_connection_changed.connect(pad_connected)
    for device:int in Input.get_connected_joypads():
        pad_connected(device,true)
        break

func pad_connected(device:int,connected:bool)->void:
    if connected:
        if pad_id>=0 and device!=pad_id:return
        pad_id=device
        hud.pad_name=Input.get_joy_name(device)
        hud.nintendo=nintendo_layout(hud.pad_name)
        print("Gamepad connected  ",hud.pad_name,"  mapped ",Input.is_joy_known(device))
    elif device==pad_id:
        pad_reset()
        hud.pad_name=""
        hud.nintendo=false
        hud.swap_pad=false
        pad_id=-1
        for other:int in Input.get_connected_joypads():
            if other!=device:
                pad_connected(other,true)
                break

static func nintendo_layout(label:String)->bool:
    var name_lower:=label.to_lower()
    return "nintendo" in name_lower or "pro controller" in name_lower or "8bitdo pro 3" in name_lower

func pad_release()->void:
    select_elapsed=-1.
    if pad_preview!=KEY_NONE:
        end_growth()
        pad_preview=KEY_NONE
    if pad_work or pad_down:
        dragging=""
        hud.slider=-1
        previous_tip=Vector2.INF
        paint_from=Vector2.INF
    pad_work=false
    pad_down=false
    pad_turn=false
    cam.pad_sprint=false
    pad_move=Vector2.ZERO

func pad_reset()->void:
    pad_release()
    pad_axes.fill(0.)
    hud.pad_active=false
    hud.pad_pointer=false
    pad_selection=""
    last_panel=""

static func stick(x:float,y:float)->Vector2:
    var v:=Vector2(x,y)
    if v.length()<=DEAD:return Vector2.ZERO
    var length:=clampf((v.length()-DEAD)/(1.-DEAD),0.,1.)
    return v.normalized()*length

func pad_menu()->bool:
    if hud.menu=="Valley":return hud.ramble.journal
    return hud.menu!="" or clock.confirm or cam.free_pointer or cam.hud_hold

func panel_key()->String:
    if hud.menu=="Almanac":return "leaf"+str(hud.leaf)
    if hud.menu=="Valley":return "bestiary" if hud.ramble.journal else "valley"
    if clock.confirm:return "confirm"
    if hud.menu=="Start":return "start/"+hud.front+"/"+hud.career.page+"/"+str(hud.drill.stage)
    if hud.menu!="":return hud.menu+str(hud.forest_open)+str(hud.study)+str(hud.file_action)+str(hud.place)
    return "pointer" if cam.free_pointer else ("plot" if cam.overhead() else "farm")

func pad_focus(id:String)->void:
    if not hud.hits.has(id):return
    pad_selection=id
    pad_cursor=hud.hits[id].get_center()
    hud.pointer=pad_cursor

func pad_page()->void:
    var key:=panel_key()
    hud.pad_pointer=pad_menu() or (cam.overhead() and hud.menu!="Valley")
    if last_panel==key:return
    if hud.pad_pointer and hud.hits.is_empty():return # wait for first draw
    last_panel=key
    pad_cursor=hud.size*.5
    pad_selection=""
    if not hud.pad_pointer:return
    hud.pointer=pad_cursor
    if not pad_menu():return
    if hud.menu=="Almanac":
        pad_focus("leaf"+str(hud.leaf))
        return
    if hud.menu=="Start" and hud.front=="confirm":
        pad_focus("front_back")
        return
    if hud.menu=="Plants" and hud.forest_open:
        pad_focus("mix_pick0")
        return
    # Give destructive confirmation dialogs a safe default on entry.
    for id:String in ["no","cancel","stay","continue_farm","quick","enter_mode","custom_start","walk_more","carry","leaf0","close","front_back"]:
        if hud.hits.has(id) and not (id=="front_back" and hud.hits.size()>1):
            pad_focus(id)
            return
    for id:String in hud.hits:
        if id not in ["front_yes","yes","quit","title","front_back","delete","link0","link1","link2"]:
            pad_focus(id)
            return
    pad_focus("front_back")

func pad_neighbour(dir:Vector2)->void:
    var best:=INF
    var next:=""
    for id:String in hud.hits:
        var r:=hud.hits[id]
        var v:=r.get_center()-pad_cursor
        var along:=v.dot(dir)
        if along<3.:continue
        var across:=absf(v.dot(dir.orthogonal()))
        var score:=along+1.4*across+.32*across*across/along
        if score<best:
            best=score
            next=id
    if next!="":pad_focus(next)

func pad_click(down:bool)->void:
    var e:=InputEventMouseButton.new()
    e.button_index=MOUSE_BUTTON_LEFT
    e.pressed=down
    e.position=pad_cursor
    e.shift_pressed=pad_turn
    if hud.menu=="Valley":rambler_input(e)
    else:super._unhandled_input(e)
    pad_down=down and hud.pad_pointer

func pad_motion(v:Vector2,dt:float)->void:
    if v.is_zero_approx():return
    pad_selection=""
    var old:=pad_cursor
    var fine:=pad_turn or dragging=="scrub" and hud.fine_step>0.
    var speed:=205. if fine else 835.
    pad_cursor=(old+v*v.length()*speed*dt).clamp(Vector2.ONE*5.,hud.size-Vector2.ONE*5.)
    var e:=InputEventMouseMotion.new()
    e.position=pad_cursor
    e.relative=pad_cursor-old
    e.shift_pressed=pad_turn
    if pad_down:e.button_mask=MOUSE_BUTTON_MASK_LEFT
    if hud.menu=="Valley":rambler_input(e)
    else:super._unhandled_input(e)

func pad_frame(dt:float)->void:
    pad_move=Vector2.ZERO
    if not hud.pad_active or away or closing or checking:return
    if select_elapsed>=0.:
        select_elapsed+=dt
        if hud.menu!="" or clock.confirm or hud.growing:select_elapsed=-1.
        elif select_elapsed>=SELECT_HOLD:
            pad_release()
            action(KEY_O if cam.overhead() else KEY_TAB)
    if not pad_menu() and hud.menu!="Valley" and pad_work and (cam.kind!=Cam.Kind.WALK or not state.held):pad_release()
    pad_page()
    var left:=stick(pad_axes[0],pad_axes[1])
    var right:=stick(pad_axes[2],pad_axes[3])
    hud.pad_left=left
    hud.pad_right=right
    var z:=maxf(0.,pad_axes[4]-.14)-maxf(0.,pad_axes[5]-.14)
    if pad_menu():
        if hud.menu=="Plants" and hud.study:
            hud.specimen_view.turn(right*dt*530.)
            if z:hud.specimen_view.zoom_to(hud.specimen_view.magnification*pow(1.19,-z*dt*7.))
            right=Vector2.ZERO
        pad_motion((left+right*.56).limit_length(),dt)
        return
    if hud.growing:return
    pad_move=left
    var delta:=right*right.length()*dt*754.
    if hud.menu=="Valley":
        var trail:=hud.ramble
        var gain:=.0038*cam.look_gain*(trail.zoom/69. if trail.binoculars else 1.)
        trail.yaw-=delta.x*gain
        trail.pitch=clampf(trail.pitch-delta.y*gain,-1.41,1.46)
        trail.zoom=clampf(trail.zoom+z*dt*29.,6.,35.)
        return
    if cam.overhead():
        if pad_turn and not pad_down:cam.drag(delta*.6,false,true)
        else:pad_motion(right,dt)
    elif not right.is_zero_approx():cam.drag(delta,false,false)
    if (cam.overhead() or cam.kind==Cam.Kind.LENS) and z:
        cam.zoom(z*dt*8.*hud.GAINS[hud.zoom_gain])

func pad_trigger(axis_id:int,down:bool)->void:
    if not down:
        if axis_id==5 and pad_work:
            dragging=""
            previous_tip=Vector2.INF
            pad_work=false
        if pad_preview==(KEY_Z if axis_id==4 else KEY_X):
            end_growth()
            pad_preview=KEY_NONE
        return
    if pad_menu() or hud.menu=="Valley" or cam.kind!=Cam.Kind.WALK or hud.growing:return
    if seed_selected() or (not state.held and growing_crop()):
        pad_preview=KEY_Z if axis_id==4 else KEY_X
        preview_hold(pad_preview)
    elif axis_id==5 and state.held:
        dragging="work"
        pad_work=true
        previous_tip=Vector2.INF
        work()

func pad_button(button:int,down:bool)->void:
    var ok:=hud.confirm_button()
    var back:=hud.cancel_button()
    if not down:
        if button==JOY_BUTTON_BACK and select_elapsed>=0.:
            pad_release()
            if hud.menu=="" and not clock.confirm and not hud.growing:action(KEY_Q)
        # The user can swap confirm and cancel with the very click being
        # released. Always finish the virtual click in that case.
        if button in [ok,back] and pad_down:
            if hud.pad_pointer:pad_click(false)
            pad_down=false
        if button==JOY_BUTTON_RIGHT_STICK:
            pad_turn=false
            if dragging=="scrub":scrub_precision(false)
        if button==JOY_BUTTON_LEFT_STICK:cam.pad_sprint=false
        return
    if hud.growing:
        if button==back:pad_release()
        return
    if button==JOY_BUTTON_BACK:
        if clock.confirm:return
        match hud.menu:
            "Almanac":action(KEY_Q)
            "Valley":
                hud.ramble.journal=not hud.ramble.journal
                hud.hits.clear()
            "Plants":
                if not hud.study and not hud.forest_open:action(KEY_J)
            "":
                if cam.free_pointer:action(KEY_TAB)
                elif not cam.hud_hold:select_elapsed=0.
        return
    select_elapsed=-1.
    pad_page()
    var direction:=Vector2.ZERO
    match button:
        JOY_BUTTON_DPAD_UP:direction=Vector2.UP
        JOY_BUTTON_DPAD_DOWN:direction=Vector2.DOWN
        JOY_BUTTON_DPAD_LEFT:direction=Vector2.LEFT
        JOY_BUTTON_DPAD_RIGHT:direction=Vector2.RIGHT
    if pad_menu():
        if button==JOY_BUTTON_RIGHT_STICK:
            pad_turn=true
        elif button==back or button==JOY_BUTTON_START:
            if hud.menu=="Valley":hud.ramble.journal=false
            elif cam.free_pointer and hud.menu=="" and not clock.confirm:action(KEY_TAB)
            else:action(KEY_ESCAPE)
        elif button==ok:
            if hud.menu=="Start" and hud.front=="home" and hud.hits.is_empty():action(KEY_ENTER)
            elif hud.clicked(pad_cursor)!="":pad_click(true)
        elif direction!=Vector2.ZERO:
            var hit:=hud.clicked(pad_cursor)
            if direction.x and hit.begins_with("slider"):
                var index:=hit.trim_prefix("slider").to_int()
                hud.draft.values[index]=clampi(hud.draft.values[index]+int(direction.x),0,5)
            else:pad_neighbour(direction)
        elif button in [JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER] and hud.menu in ["Plants","Almanac","Village"]:
            action(KEY_LEFT if button==JOY_BUTTON_LEFT_SHOULDER else KEY_RIGHT)
        elif hud.menu=="Plants" and button==top_button:action(KEY_ENTER)
        return
    if hud.menu=="Valley":
        if button==ok:hud.ramble.interact()
        elif button==side_button and not hud.ramble.seated:hud.ramble.binoculars=not hud.ramble.binoculars
        elif button in [JOY_BUTTON_START,top_button,JOY_BUTTON_DPAD_UP]:hud.ramble.journal=true
        elif button==back:
            if hud.ramble.seated:hud.ramble.interact()
            elif hud.ramble.binoculars:hud.ramble.binoculars=false
            else:ramble_close()
        return
    if button==JOY_BUTTON_START:
        pad_release()
        action(KEY_ESCAPE)
    elif button==JOY_BUTTON_LEFT_SHOULDER:action(KEY_P)
    elif button==JOY_BUTTON_RIGHT_SHOULDER:action(KEY_T)
    elif button==top_button:action(KEY_K)
    elif button==side_button:action(KEY_B if cam.overhead() else KEY_G)
    elif button==ok:
        if cam.overhead():pad_click(true)
        else:action(KEY_E)
    elif button==back:
        if cam.overhead():
            if hud.brush:choose(0)
            elif clock.testing:action(KEY_T)
            else:cam.change(Cam.Kind.WALK,state)
        elif cam.kind==Cam.Kind.LENS:action(KEY_G)
        else:action(KEY_SPACE)
    elif button==JOY_BUTTON_LEFT_STICK:
        if cam.overhead():action(KEY_O)
        else:cam.pad_sprint=true
    elif button==JOY_BUTTON_RIGHT_STICK:
        if cam.overhead():
            pad_turn=true
            if dragging=="scrub":scrub_precision(true)
        else:action(KEY_V)
    elif direction==Vector2.UP:action(KEY_Q)
    elif direction==Vector2.DOWN:choose(0)
    elif direction==Vector2.LEFT:action(KEY_I)
    elif direction==Vector2.RIGHT:
        if cam.kind==Cam.Kind.LENS:action(KEY_X)
        elif hud.context=="house" and not cam.overhead():action(KEY_J)
        elif clock.testing:action(KEY_U)
        else:action(KEY_F)

func _unhandled_input(event:InputEvent)->void:
    if closing or away:return
    if event is InputEventJoypadButton or event is InputEventJoypadMotion:
        if checking or (pad_id>=0 and event.device!=pad_id):return
        var axis_id:=-1
        var edge:=false
        var push:=false
        if event is InputEventJoypadMotion:
            var a:=event as InputEventJoypadMotion
            axis_id=a.axis
            if axis_id<0 or axis_id>=pad_axes.size():return
            var previous:=pad_axes[axis_id]
            pad_axes[axis_id]=a.axis_value
            if axis_id>=4:
                push=a.axis_value>.45
                edge=(previous>.45)!=push
                if not hud.pad_active and a.axis_value<.24:return
            elif not hud.pad_active and absf(a.axis_value)<=DEAD:return
        elif not hud.pad_active and not (event as InputEventJoypadButton).pressed:return
        if not hud.pad_active:
            if dragging!="":release_pointer()
            hud.pad_active=true
            last_panel=""
        if edge:pad_trigger(axis_id,push)
        if event is InputEventJoypadButton:
            var b:=event as InputEventJoypadButton
            if b.pressed:hud.pad_last=str(b.button_index)
            pad_button(b.button_index,b.pressed)
        sync_pointer()
        hud.queue_redraw()
        return
    if hud.pad_active:
        if event is InputEventMouseMotion:
            var m:=event as InputEventMouseMotion
            if m.relative.is_zero_approx() and m.screen_relative.is_zero_approx():return
        elif event is InputEventKey and not (event as InputEventKey).pressed:
            super._unhandled_input(event)
            return
        elif not (event is InputEventKey or event is InputEventMouseButton or event is InputEventPanGesture or event is InputEventMagnifyGesture):return
        pad_reset()
    super._unhandled_input(event)
