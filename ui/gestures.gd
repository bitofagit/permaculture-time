extends "res://controls.gd"
var press_at:=Vector2.ZERO
var dial_minute:=0.
var dial_name:=""
var paint_from:=Vector2.INF

var owns_mouse:=false
var away:=false
var activation_frame:=-1

func leave_window() -> void:
    end_mix_drag()
    if hud.drive:
        hud.drive.help=false
        hud.drive.aim=Vector2.INF
    hud.carry=-1
    hud.holding_click=false
    if hud.visit:hud.visit.stop_scan()
    hud.scan_down=false
    if survey_map.visible:survey_map.cancel_drag()
    if away or closing:return
    end_growth()
    hud.slider=-1
    # Losing focus can swallow the key-up, especially on macOS.
    cam.hud_hold=false
    release_pointer()
    if captured or checking:return
    away=true
    if not survey_map.visible and hud.menu=="" and not cam.overhead() and not cam.free_pointer and not clock.confirm:
        hud.menu="Walk"

func return_to_window() -> void:
    if not away or closing:return
    away=false
    # macOS may activate the window without forwarding the mouse-down.
    # Resume on focus itself and consume either half of an activation click.
    activation_frame=Engine.get_process_frames()+1
    if not survey_map.visible and hud.menu=="Walk" and not cam.overhead() and not cam.free_pointer and not clock.confirm:
        command("close")
    sync_pointer()

func looking() -> bool:
    if survey_map.visible:return false
    if hud.visit:return hud.surveying() and not away and not closing and not checking
    if hud.menu in ["District","Riding","Chase"]:return not away and not closing and not checking
    if hud.menu=="Valley":return not away and not hud.ramble.journal and not closing and not checking
    return not away and not cam.hud_hold and not cam.overhead() and not cam.free_pointer and hud.menu=="" and not clock.confirm and not closing and not checking

func release_pointer() -> void:
    dragging=""
    previous_tip=Vector2.INF
    paint_from=Vector2.INF
    last_tile=-1
    if not cam.hud_hold:cam.end_glance()
    if not owns_mouse:return
    owns_mouse=false
    Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

## Choose whether the mouse moves the view or points at the HUD. Recheck on a focus
## change so returning from another window does not trap the pointer.
func sync_pointer() -> void:
    if not looking():
        if owns_mouse:release_pointer()
        return
    # Never capture the desktop pointer in an unfocused or headless window.
    if DisplayServer.get_name()=="headless" or not get_window().has_focus():return
    if owns_mouse and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:return
    dragging=""
    hud.pointer=Vector2(-300,-300)
    owns_mouse=true
    Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func inspector_input(event:InputEvent)->void:
    var v:=hud.visit
    if event is InputEventKey:
        var key:=event as InputEventKey
        if key.echo:return
        if key.keycode==KEY_E:
            v.interact(key.pressed)
        elif key.pressed:
            match key.keycode:
                KEY_ESCAPE,KEY_F11,KEY_M:action(key.keycode)
                KEY_J,KEY_F1:
                    if v.screen in [v.FIELD,v.NOTES,v.CHART]:inspector_action("notes")
                KEY_B:
                    if v.screen in [v.FIELD,v.NOTES,v.CHART]:inspector_action("map")
                KEY_R:
                    if v.screen in [v.FIELD,v.NOTES,v.TIME,v.CHART]:inspector_action("report")
                KEY_ENTER:
                    if v.screen in [v.NOTES,v.CHART]:inspector_action("resume")
                    elif v.screen==v.TIME:inspector_action("report")
                _:
                    if not hud.surveying():return
                    match key.keycode:
                        KEY_G:v.toggle()
                        KEY_X:v.cycle(-1 if key.shift_pressed else 1)
                        KEY_1,KEY_2,KEY_5,KEY_7,KEY_8:v.select(key.keycode-KEY_0)
                        KEY_EQUAL,KEY_PLUS,KEY_KP_ADD:v.zoom(1.)
                        KEY_MINUS,KEY_KP_SUBTRACT:v.zoom(-1.)
        return
    if event is InputEventMouseMotion:
        var motion:=event as InputEventMouseMotion
        var movement:=motion.screen_relative if not motion.screen_relative.is_zero_approx() else motion.relative
        v.turn(movement*cam.look_gain)
        return
    var steps:=0.
    if event is InputEventMouseButton:
        var b:=event as InputEventMouseButton
        if b.button_index==MOUSE_BUTTON_LEFT:
            if Engine.get_process_frames()>activation_frame or not b.pressed:v.interact(b.pressed)
        elif b.pressed and b.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
            steps=(1. if b.button_index==MOUSE_BUTTON_WHEEL_UP else -1.)*(b.factor if b.factor>0. else 1.)
    elif event is InputEventPanGesture:
        var swipe:=(event as InputEventPanGesture).delta
        if absf(swipe.y)>=absf(swipe.x):steps=-swipe.y*.48
    elif event is InputEventMagnifyGesture:
        var factor:=(event as InputEventMagnifyGesture).factor
        if factor>0.:v.zoom(log(factor)/log(1.197))
        return
    v.zoom(steps*hud.GAINS[hud.zoom_gain]*(-1. if hud.invert_scroll else 1.))

func scroll(amount:float) -> void:
    if cam.hud_hold and not cam.overhead():return
    if not is_zero_approx(amount):
        var steps:=amount*hud.GAINS[hud.zoom_gain]
        cam.zoom(clampf(-steps if hud.invert_scroll else steps,-3.,3.))

## This is the parent method called by ui/controller.gd. Follow a click from a hit
## rectangle to command(), or follow a key to action() in controls.gd.
func _unhandled_input(event:InputEvent) -> void:
    if closing or away:return
    var back:=event as InputEventKey
    if back and back.keycode==KEY_Q:
        if back.pressed and not back.echo:
            step_back()
            sync_pointer()
        return
    if hud.table:
        if hud.drive:
            if event is InputEventKey:
                var press:=event as InputEventKey
                if not press.echo:drive_key(press.keycode,press.pressed)
            elif event is InputEventMouseMotion:
                hud.pointer=(event as InputEventMouseMotion).position
                if hud.holding_click:hud.drive.aim=hud.table.on_grass(hud.pointer)
            elif event is InputEventMouseButton:
                var mouse:=event as InputEventMouseButton
                if mouse.button_index==MOUSE_BUTTON_LEFT:drive_click(mouse.position,mouse.pressed)
            return
        if event is InputEventKey:
            var key:=event as InputEventKey
            if key.pressed and not key.echo:table_key(key.keycode)
        elif event is InputEventMouseMotion:
            hud.pointer=(event as InputEventMouseMotion).position
            if hud.holding_click:hud.mark_to=hud.pointer-hud.table_origin()
        elif event is InputEventMouseButton:
            var b:=event as InputEventMouseButton
            if b.button_index!=MOUSE_BUTTON_LEFT:return
            var p:=b.position-hud.table_origin()
            if b.pressed and p.y<86. and p.x>=hud.size.x-189.:finish_table()
            elif b.pressed and p.y<86. and p.x>=hud.size.x-410.:hud.table_try()
            elif b.pressed and hud.roundup and hud.roundup.phase==hud.Round.HOME:finish_table()
            elif not b.pressed or hud.get_rect().has_point(p):
                hud.table_touch(b.position,b.pressed)
                if not b.pressed:changed=true
        return
    if hud.visit and (hud.surveying() or event is InputEventKey):
        inspector_input(event)
        sync_pointer()
        return
    if hud.menu in ["Riding","Chase"]:
        if back and back.pressed and not back.echo:action(back.keycode)
        elif rides.golf.playing and event is InputEventMouseButton:
            var click:=event as InputEventMouseButton
            if click.pressed and click.button_index==MOUSE_BUTTON_LEFT:action(KEY_SPACE)
        elif event is InputEventMouseMotion:rides.turn((event as InputEventMouseMotion).relative*cam.look_gain)
        return
    if hud.menu=="District":
        if back and back.pressed and not back.echo:district_key(back.keycode)
        elif event is InputEventMouseMotion:hud.trip.turn((event as InputEventMouseMotion).relative*cam.look_gain)
        elif event is InputEventMouseButton:
            var btn:=event as InputEventMouseButton
            if btn.pressed and btn.button_index==MOUSE_BUTTON_LEFT:district_key(KEY_E)
        sync_pointer()
        return
    if hud.menu=="Valley":
        rambler_input(event)
        sync_pointer()
        return
    var key:=event as InputEventKey
    if key and key.keycode==KEY_SHIFT and cam.kind==Cam.Kind.LENS and hud.menu=="" and not clock.testing:
        if key.pressed and not key.echo:cycle_lens(1)
        return
    if key and key.keycode==KEY_E:
        if not key.pressed:hud.scan_down=false
        if cam.kind==Cam.Kind.LENS and hud.menu=="":
            if not key.echo:hud.scan_down=key.pressed
            return
    if key and (key.keycode==KEY_SHIFT or key.physical_keycode==KEY_SHIFT) and dragging=="scrub":
        if not key.echo:scrub_precision(key.pressed)
        return
    if hud.growing:
        if event is InputEventMouseMotion and cam.overhead():hud.pointer=(event as InputEventMouseMotion).position
        if key and key.keycode in [KEY_Z,KEY_X] and key.pressed and not key.echo:
            if key.keycode!=hud.preview_key:
                hud.other_key=hud.preview_key
                hud.preview_key=key.keycode
                growth_frame(0.)
        if key and key.keycode==KEY_ESCAPE:end_growth()
        elif key and not key.pressed:
            if key.keycode==hud.other_key:hud.other_key=KEY_NONE
            elif key.keycode==hud.preview_key:
                if hud.other_key==KEY_NONE:end_growth()
                else:
                    hud.preview_key=hud.other_key
                    hud.other_key=KEY_NONE
                    growth_frame(0.)
        if not key or key.keycode!=KEY_CTRL:return
    if key:
        if key.keycode==KEY_Z and key.pressed and not key.echo and rides.grace>0. and hud.menu=="" and not clock.testing and not cam.overhead():
            action(KEY_Z)
            return
        if key.keycode in [KEY_Z,KEY_X] and key.pressed and not key.echo and hud.menu=="" and not clock.confirm:
            if (seed_selected() or growing_crop()) and not key.ctrl_pressed and not key.meta_pressed:
                preview_hold(key.keycode)
                return
        if key.keycode==KEY_CTRL or key.physical_keycode==KEY_CTRL:
            if key.echo:return
            if key.pressed:
                if not cam.overhead() and hud.menu=="" and not clock.confirm:
                    cam.hud_hold=true
                    # Stop any live tool stroke before handing clicks to the HUD.
                    if owns_mouse or dragging in ["work","trim"]:release_pointer()
            else:
                if cam.hud_hold and not cam.free_pointer and not cam.overhead():hud.kit=false
                cam.hud_hold=false
            sync_pointer()
            return
        if key.keycode==KEY_ALT and not key.echo:
            cam.glancing=key.pressed and looking() and cam.kind==Cam.Kind.WALK
            return
        if key.pressed and not key.echo:
            if clock.testing and not clock.confirm and hud.menu=="":
                match key.keycode:
                    KEY_COMMA,KEY_LESS,KEY_PERIOD,KEY_GREATER:
                        var sign_step:=-1. if key.keycode in [KEY_COMMA,KEY_LESS] else 1.
                        clock.nudge(sign_step*(1. if key.shift_pressed else 1./60.))
                        return
                    KEY_BRACKETLEFT,KEY_BRACKETRIGHT:
                        clock.nudge(-60. if key.keycode==KEY_BRACKETLEFT else 60.)
                        return
                    KEY_END:
                        clock.seek(clock.end)
                        return
            if key.keycode==KEY_X and key.shift_pressed and hud.menu=="" and not clock.confirm:cycle_lens(-1)
            elif key.keycode==KEY_F and key.shift_pressed and hud.menu=="" and not clock.confirm:clock.cycle(-1)
            else:action(key.keycode)
            sync_pointer()
        return
    if hud.menu=="Sound":
        if event is InputEventMouseMotion:
            hud.pointer=(event as InputEventMouseMotion).position
            if hud.mix_drag>=0:move_mix(hud.pointer.x)
            hud.queue_redraw()
            return
        if event is InputEventMouseButton:
            var mouse:=event as InputEventMouseButton
            if mouse.button_index!=MOUSE_BUTTON_LEFT:return
            if Engine.get_process_frames()<=activation_frame:
                if not mouse.pressed:activation_frame=-1
                return
            hud.pointer=mouse.position
            if not mouse.pressed:
                if hud.mix_drag>=0:
                    move_mix(mouse.position.x)
                    end_mix_drag()
                return
            var hit:=hud.clicked(mouse.position)
            var i:=hud.MIX_ROWS.find(hit.trim_prefix("mix_"))
            if i>=0 and hit.begins_with("mix_"):
                hud.mix_drag=i
                move_mix(mouse.position.x)
            elif hit!="" and hit!="block":command(hit)
            return
    if hud.menu=="Start" and hud.slider>=0:
        if event is InputEventMouseButton and not (event as InputEventMouseButton).pressed:hud.slider=-1
        elif event is InputEventMouseMotion and hud.front=="custom":
            hud.adjust_slider(hud.slider,(event as InputEventMouseMotion).position.x)
            return
    if hud.menu=="Plants" and hud.study:
        study_input(event)
        return
    var motion:=event as InputEventMouseMotion
    if looking() and motion:
        var travel_by:=motion.screen_relative
        if travel_by.is_zero_approx():travel_by=motion.relative
        if not travel_by.is_zero_approx():cam.drag(travel_by,false,false)
        return
    var b:=event as InputEventMouseButton
    if b:
        if b.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT] and Engine.get_process_frames()<=activation_frame:
            if not b.pressed:activation_frame=-1
            return
        if b.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
            if b.pressed and hud.menu=="" and not clock.confirm and dragging!="scrub":
                var amount:=b.factor if b.factor>0. else 1.
                scroll(amount if b.button_index==MOUSE_BUTTON_WHEEL_DOWN else -amount)
            return
        if trimmer.cutting.tool==trimmer.Cut.SAW and b.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
            var vertical:=b.button_index==MOUSE_BUTTON_RIGHT
            if not b.pressed and vertical==trimmer.cutting.vertical and (dragging=="trim" or looking()):
                dragging=""
                trim_frame(0.)
                trimmer.cutting.vertical=false
                return
            if b.pressed and looking():
                saw_begin(vertical)
                return
        if looking():
            if b.button_index==MOUSE_BUTTON_LEFT:
                if cam.kind==Cam.Kind.LENS:
                    if b.pressed:analyse_plant()
                elif hud.bed_hand>=0:
                    if b.pressed:place_nursery()
                elif b.pressed and trimmer.cutting.tool:
                    dragging="trim"
                    trim_frame(0.)
                elif b.pressed and barrow_use():return
                elif b.pressed and hud.packet>=0:
                    if hud.context=="" and cam.on_field():tend_by_hand()
                elif b.pressed and state.held!=0:
                    dragging="work"
                    previous_tip=Vector2.INF
                    work()
                else:
                    dragging=""
                    previous_tip=Vector2.INF
            return
        hud.pointer=b.position
        if b.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
            if not b.pressed and dragging=="scrub":
                # A quick second grab is still a drag. Confirm only a
                # completed double click that stayed in place.
                # A release can carry a different modifier or coordinate.
                # Preserve the last motion unless the OS only delivered a click pair.
                if scrub_x==scrub_start and absf(b.position.x-scrub_start)>4.:
                    scrub(b.position.x,hud.fine_step>0.)
                selecting=scrub_double
            # A fast swipe can end beyond the last motion delivered by the OS.
            if not b.pressed and dragging=="paint" and hud.brush==4 and hud.clicked(b.position)=="":
                stroke(b.position)
            if not b.pressed and dragging=="dial" and not dial_name.is_empty():
                command(dial_name)
            dragging=""
            paint_from=Vector2.INF
            last_tile=-1
            if not b.pressed:return
            var id:=hud.clicked(b.position)
            if hud.sky_site and id=="":
                command("pen_ground" if b.button_index==MOUSE_BUTTON_LEFT else "pen_right")
            elif hud.menu=="Walk" and not clock.confirm and b.button_index==MOUSE_BUTTON_LEFT and id in ["","block"]:
                command("close")
                if not cam.overhead():
                    cam.free_pointer=false
                    hud.kit=false
            elif id in ["clock","digital"]:
                dragging="dial"
                press_at=b.position
                dial_name=id
                dial_minute=clock.position() if clock.testing else 0.
            elif id in ["line","time_badge"]:
                start_scrub(b.position.x,b.shift_pressed,b.double_click,id=="time_badge")
            elif id!="":command(id)
            elif hud.menu=="" and not clock.confirm:
                if not cam.overhead():
                    if cam.hud_hold:return
                    cam.free_pointer=false
                    hud.kit=false
                elif b.shift_pressed:dragging="tilt"
                elif b.button_index==MOUSE_BUTTON_RIGHT:dragging="right"
                elif cam.kind==Cam.Kind.PLAN and hud.brush>0:
                    if cam.view<.98:return
                    dragging="paint"
                    stroke(b.position)
                else:dragging="move"
            sync_pointer()
    if motion:
        hud.pointer=motion.position
        if hud.pointer.distance_to(hud.last_fine_pointer)>5.:hud.last_fine_pointer=Vector2.INF
        if hud.menu!="" or clock.confirm:return
        match dragging:
            "dial":
                var delta:=motion.position-press_at
                if delta.length()>5. or dial_name=="":
                    dial_name=""
                    if not clock.testing:command("trial")
                    clock.seek(dial_minute+(delta.x-delta.y)*clock.window/480.)
            "scrub":scrub(motion.position.x,motion.shift_pressed)
            "paint":
                if hud.clicked(motion.position)=="":stroke(motion.position)
                else:paint_from=Vector2.INF
            "move","right","tilt":cam.drag(motion.relative,false,motion.shift_pressed or dragging=="tilt")
    if hud.menu!="" or clock.confirm:return
    if cam.hud_hold and not cam.overhead():return
    if dragging=="scrub":return
    if event is InputEventPanGesture:
        var swipe:=event as InputEventPanGesture
        # macOS may deliver a smooth scroll as a pan gesture, including momentum.
        if absf(swipe.delta.y)>=absf(swipe.delta.x):scroll(swipe.delta.y*.68)
        elif cam.overhead():cam.drag(Vector2(swipe.delta.x*6.,0.),false,false)
    if event is InputEventMagnifyGesture:
        var factor:=(event as InputEventMagnifyGesture).factor
        if factor>0.:cam.zoom(-log(factor)*hud.GAINS[hud.zoom_gain]/log(1.32 if cam.kind==Cam.Kind.LENS else 1.13))

func stroke(pixel:Vector2) -> void:
    var point:=cam.pick(pixel,state,hud.brush==4)
    var same_plot:=V.Reach.plot(point)==V.Reach.plot(paint_from)
    if point.is_finite() and paint_from.is_finite() and same_plot:
        var spacing:=1.65 if Walk.wheat_cell(point)>=0 else .76
        var steps:=ceili(paint_from.distance_to(point)/spacing)
        for i:int in range(1,steps):
            paint(paint_from.lerp(point,float(i)/steps))
    paint_from=point
    paint(point)

func study_input(event:InputEvent) -> void:
    var view:=hud.specimen_view
    if event is InputEventMouseButton:
        var b:=event as InputEventMouseButton
        hud.pointer=b.position
        if not b.pressed:
            dragging=""
            return
        var id:=hud.clicked(b.position)
        if b.button_index==MOUSE_BUTTON_LEFT:
            if id=="specimen":
                if b.double_click:view.zoom_to(1.)
                else:dragging="study"
            elif id!="":command(id)
        elif b.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
            view.zoom_to(view.magnification*pow(1.19,(1. if b.button_index==MOUSE_BUTTON_WHEEL_UP else -1.)*b.factor))
    elif event is InputEventMouseMotion:
        var motion:=event as InputEventMouseMotion
        hud.pointer=motion.position
        if dragging=="study":view.turn(motion.relative)
    elif event is InputEventPanGesture:
        view.zoom_to(view.magnification*pow(1.12,-(event as InputEventPanGesture).delta.y))
    elif event is InputEventMagnifyGesture:
        view.zoom_to(view.magnification*(event as InputEventMagnifyGesture).factor)
