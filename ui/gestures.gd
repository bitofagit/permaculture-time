extends "res://controls.gd"
var press_at:=Vector2.ZERO
var dial_minute:=0
var dial_name:=""
var paint_from:=Vector2.INF

func _unhandled_input(event:InputEvent) -> void:
    var key:=event as InputEventKey
    if key and key.pressed and not key.echo:action(key.keycode)
    var b:=event as InputEventMouseButton
    if b:
        hud.pointer=b.position
        if b.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
            if not b.pressed and dragging=="dial" and not dial_name.is_empty():
                command(dial_name)
            dragging=""
            paint_from=Vector2.INF
            last_tile=-1
            if not b.pressed:return
            var id:=hud.clicked(b.position)
            if id in ["clock","digital"]:
                dragging="dial"
                press_at=b.position
                dial_name=id
                dial_minute=clock.cursor if clock.testing else 0
            elif id=="line":
                scrub(b.position.x)
                if b.double_click:selecting=true
                else:dragging="scrub"
            elif id!="":command(id)
            elif hud.menu=="" and not clock.confirm:
                if b.shift_pressed and cam.overhead():dragging="tilt"
                elif b.button_index==MOUSE_BUTTON_RIGHT:dragging="right"
                elif cam.kind==Cam.Kind.PLAN and hud.brush>0:
                    dragging="paint"
                    stroke(b.position)
                elif state.held>0 and cam.kind==Cam.Kind.WALK:
                    dragging="work"
                    work()
                else:dragging="move"
        if hud.menu=="" and b.pressed and not clock.confirm:
            if b.button_index==MOUSE_BUTTON_WHEEL_UP:cam.zoom(-1.)
            if b.button_index==MOUSE_BUTTON_WHEEL_DOWN:cam.zoom(1.)
    var motion:=event as InputEventMouseMotion
    if motion:
        hud.pointer=motion.position
        if hud.menu!="" or clock.confirm:return
        match dragging:
            "dial":
                var delta:=motion.position-press_at
                if delta.length()>5. or dial_name=="":
                    dial_name=""
                    if not clock.testing:command("trial")
                    clock.seek(dial_minute+roundi((delta.x-delta.y)*clock.limit/480.))
            "scrub":scrub(motion.position.x)
            "paint":
                if hud.clicked(motion.position)=="":stroke(motion.position)
                else:paint_from=Vector2.INF
            "move","right","tilt":cam.drag(motion.relative,false,motion.shift_pressed or dragging=="tilt")
    if hud.menu!="" or clock.confirm:return
    if event is InputEventPanGesture:
        var swipe:=event as InputEventPanGesture
        cam.drag(swipe.delta*6.,false,swipe.shift_pressed)
    if event is InputEventMagnifyGesture:cam.zoom((1.-(event as InputEventMagnifyGesture).factor)*8.)

func stroke(pixel:Vector2) -> void:
    var point:=cam.pick(pixel,state)
    if point.is_finite() and paint_from.is_finite():
        var steps:=ceili(paint_from.distance_to(point)*1.3)
        for i:int in range(1,steps):
            paint(paint_from.lerp(point,float(i)/steps))
    paint_from=point
    paint(point)
