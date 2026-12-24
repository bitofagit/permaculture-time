extends Camera3D
## Editor preview camera. This script orbits static models only. F5 plays
## the actual game from source. F6 previews edits to one of these scenes.
@export var bookmarks:PackedVector3Array
@export var offsets:PackedVector3Array
var pivot:=Vector3.ZERO
var radius:=1.

func _ready()->void:
    if offsets.is_empty():return
    radius=offsets[0].length()
    pivot=position-basis.z*radius

func bookmark(index:int)->void:
    if index<0 or index>=mini(bookmarks.size(),offsets.size()):return
    pivot=bookmarks[index]
    radius=offsets[index].length()
    position=pivot+offsets[index]
    look_at(pivot)

func zoom_by(amount:float)->void:
    radius=clampf(radius*exp(clampf(amount*.11,-1.,1.)),.25,108.)

func _unhandled_input(event:InputEvent)->void:
    if event is InputEventKey:
        var key:=event as InputEventKey
        if not key.pressed or key.echo:return
        if key.keycode==KEY_ESCAPE:get_tree().quit()
        elif key.keycode in [KEY_EQUAL,KEY_PLUS,KEY_KP_ADD]:zoom_by(-1.2)
        elif key.keycode in [KEY_MINUS,KEY_KP_SUBTRACT]:zoom_by(1.2)
        elif key.keycode>=KEY_0 and key.keycode<=KEY_5:bookmark(int(key.keycode)-KEY_0)
    elif event is InputEventMouseMotion:
        var m:=event as InputEventMouseMotion
        if m.button_mask&MOUSE_BUTTON_MASK_LEFT:
            if m.shift_pressed:pivot+=(-basis.x*m.relative.x+basis.y*m.relative.y)*radius/get_viewport().get_visible_rect().size.y
            else:
                rotation.y-=m.relative.x*.006
                rotation.x=clampf(rotation.x-m.relative.y*.006,-1.55,1.55)
    elif event is InputEventMouseButton:
        var b:=event as InputEventMouseButton
        if b.pressed and b.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
            zoom_by((1. if b.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1.)*maxf(.05,b.factor))
    elif event is InputEventPanGesture:zoom_by((event as InputEventPanGesture).delta.y)
    elif event is InputEventMagnifyGesture:zoom_by(-8.*log(maxf(.01,(event as InputEventMagnifyGesture).factor)))
    position=pivot+basis.z*radius
