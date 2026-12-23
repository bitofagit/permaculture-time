extends "res://tests/optics.gd"
const Book:=preload("res://sim/tool_list.gd")
@onready var rack:=game.equipment.rack
@onready var book:=game.hud.book
@onready var w:=game.state
@onready var c:=game.cam

func aim(point:Vector3) -> void:
    var d:=point-c.global_position
    c.yaw=atan2(-d.x,-d.z)
    c.pitch=atan2(d.y,Vector2(d.x,d.z).length())
    await frames(3)

func check_reload() -> void:
    var restored:=Book.new()
    restored.load_preferences(book.path)
    test(restored.pins==book.pins,"favourites survive reload")

func _ready() -> void:
    if "--demonstrate" in OS.get_cmdline_user_args():
        await demonstrate()
        game.finish()
        return
    game.clock.paused=true
    book.path=OS.get_environment("SHOT").path_join("test_hooks.json")
    game.travel(V.SHED+Vector2(0.,1.67))
    await frames(17)
    await photo("rack")
    test(game.hud.target==3,"centre ray picks hoe on arrival")
    key(KEY_4)
    test(w.kit==0 and w.held==0,"key cannot collect from a distance")
    await aim(rack.to_global(Vector3(.4,1.1,-.95)))
    key(KEY_E)
    test(game.hud.target==0 and w.kit==0,"gap between models is empty")
    await aim(rack.models[3].global_position+Vector3.UP*.89)
    await photo("rotavator")
    key(KEY_E)
    await frames(3)
    test(w.kit==16 and w.held==4 and not rack.models[3].visible,"only rotavator taken")
    key(KEY_E)
    test(w.kit==16 and game.hud.target==0,"empty hook is inert")
    game.hud.tip_left=0
    await aim(rack.board.global_position)
    await photo("board")
    test(game.hud.target==-1,"wall list acquired")
    key(KEY_E)
    await photo("list")
    test(game.hud.menu=="Catalogue" and Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"wall list opens and releases pointer")
    click("return")
    await frames(3)
    test(w.held==0 and w.kit==0 and rack.models[3].visible,"return rehangs favourite")
    click("star_4")
    await frames(3)
    test(not book.pins.has(4) and not rack.models[3].visible,"unstar stores the rotavator")
    check_reload()
    click("filter_1")
    await photo("favourites")
    test(book.entries(w).size()==4 and not game.hud.hits.has("row_4"),"favourites filter")
    click("filter_0")
    await frames(2)
    click("row_4")
    await frames(3)
    click("take")
    await frames(3)
    test(w.held==4 and w.kit==16 and game.hud.menu=="","equip a non-favourite from storage")
    key(KEY_I)
    await frames(3)
    click("filter_2")
    await frames(3)
    test(book.entries(w).size()==1 and book.selected==4,"carried filter")
    click("return")
    await frames(3)
    test(book.entries(w).is_empty() and not rack.models[3].visible,"returned non-favourite stays stored")
    click("filter_0")
    await frames(3)
    click("row_4")
    key(KEY_F)
    test(book.pins.has(4) and rack.models[3].visible,"keyboard favourite restores model")
    check_reload()
    key(KEY_ESCAPE)
    await frames(3)
    test(Input.mouse_mode==Input.MOUSE_MODE_CAPTURED,"close returns mouse look")
    for t:int in range(1,6):
        await aim(rack.models[t-1].global_position+Vector3.UP*.9)
        test(game.hud.target==t,"target "+w.TOOLS[t])
        key(KEY_E)
        await frames(2)
        test(w.held==t and not rack.models[t-1].visible,"take "+w.TOOLS[t])
    test(w.kit==62,"kit filled only after five pickups")
    game.travel(V.SPAWN)
    await frames(4)
    key(KEY_I)
    test(game.hud.kit and game.hud.menu=="","outside I opens ordinary kit")
    game.show_book()
    test(game.hud.menu=="","catalogue inaccessible outside shed")
    print("CHECK ",count," shed checks")
    game.finish(2 if failed else 0)

func demonstrate() -> void:
    game.travel(V.SHED+Vector2(0.,1.725))
    var origin:=V.point(w.player,1.66)
    var hoe:=V.point(V.SHED,.97)+Vector3(0,0,-.95)
    var tool:=hoe+Vector3(.8,0,0)
    var list_pos:=rack.board.global_position
    var a:=tool-origin
    var b:=list_pos-origin
    var yaw_a:=atan2(-a.x,-a.z)
    var yaw_b:=atan2(-b.x,-b.z)
    var pitch_a:=atan2(a.y,Vector2(a.x,a.z).length())
    var pitch_b:=atan2(b.y,Vector2(b.x,b.z).length())
    for frame:int in 518:
        var t:=frame/30.
        var first:=smoothstep(.62,2.06,t)
        var second:=smoothstep(3.83,5.32,t)-smoothstep(13.2,14.94,t)
        c.yaw=lerpf(lerpf(0.,yaw_a,first),yaw_b,second)
        c.pitch=lerpf(lerpf(-.33,pitch_a,first),pitch_b,second)
        match frame:
            82:key(KEY_E)
            189:key(KEY_E)
            237:click("return")
            283:click("star_2")
            332:click("filter_1")
            386:key(KEY_ESCAPE)
        if frame%30==0:print("DEMO ",frame," ",game.hud.target," ",w.held," ",game.hud.menu)
        await frames(1)
