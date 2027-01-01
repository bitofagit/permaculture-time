extends "res://tests/field_controls.gd"
## Exercise the actual key translation, not just the menu actions.
func press_shortcut(code:Key)->void:
    key(code,true)
    key(code,false)

func run()->void:
    game=Game.new()
    root.add_child(game)
    root.add_child(TestInput.new())
    game.set_process(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    var folder:=OS.get_environment("MOSSBECK_TEST_DIR")
    if folder.is_empty():folder="user://test-farms/keys-"+str(Time.get_ticks_usec())
    game.start_files(folder)
    game.front_open()
    game.command("quick")
    var h:=game.hud
    var b:=h.bindings
    b.load_profile("")
    check(b.keyboard_hint("F9  F10")=="/  '","alternate key labels")
    for code:Key in [KEY_SLASH,KEY_F9]:
        press_shortcut(code)
        check(h.menu=="Holding","open Farm & crew with "+OS.get_keycode_string(code))
        press_shortcut(code)
        check(h.menu=="","close Farm & crew")
    for code:Key in [KEY_APOSTROPHE,KEY_F10]:
        press_shortcut(code)
        check(h.menu=="Estate","open Farm book with "+OS.get_keycode_string(code))
        press_shortcut(code)
        check(h.menu=="","close Farm book")
    game.command("trial")
    press_shortcut(KEY_SLASH)
    check(h.menu=="Compost","shortcut in a forecast opens the heap")
    press_shortcut(KEY_SLASH)
    check(h.menu=="" and game.clock.testing,"close the heap without leaving the forecast")
    game.clock.leave(false)
    b.tab=b.KEYBOARD
    b.begin(KEY_J,false)
    b.assign(KEY_SLASH)
    check(b.keyboard_hint("F9")=="F9","another binding owns slash")
    press_shortcut(KEY_SLASH)
    check(h.menu=="Almanac","explicit remap takes priority")
    game.command("close")
    b.load_profile("")
    b.tab=b.KEYBOARD
    b.begin(KEY_F9,false)
    b.assign(KEY_BACKSLASH)
    press_shortcut(KEY_SLASH)
    check(h.menu=="","custom Farm & crew binding releases slash")
    press_shortcut(KEY_BACKSLASH)
    check(h.menu=="Holding","custom Farm & crew binding opens the menu")
    print("FARM SHORTCUTS ",checks," failed=",failed)
    game.finish(int(failed))
