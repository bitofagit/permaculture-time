extends "res://tests/field_controls.gd"
## Real input events, real mixer buses and a disposable farm and preferences file.
## Run headless with --script res://tests/sound_sliders.gd -- --capture.
const GROUPS:=["music","birds","water","effects","rain","steps"]
var cursor:=Vector2.ZERO

func press(k:Key)->void:
    key(k,true)
    key(k,false)

func track(group:String,pct:int)->Vector2:
    var r:=game.hud.hits["mix_"+group]
    return Vector2(r.position.x+r.size.x*pct*.01,r.get_center().y)

func left_at(p:Vector2,down:bool)->void:
    var event:=InputEventMouseButton.new()
    event.button_index=MOUSE_BUTTON_LEFT
    event.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
    event.pressed=down
    event.position=p
    event.set_meta("pad_test",true)
    cursor=p
    root.push_input(event,true)

func slide_to(p:Vector2,down:bool=true)->void:
    var event:=InputEventMouseMotion.new()
    event.position=p
    event.relative=p-cursor
    event.screen_relative=event.relative
    event.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
    event.set_meta("pad_test",true)
    cursor=p
    root.push_input(event,true)

func set_track(group:String,pct:int)->void:
    var at:=track(group,pct)
    left_at(at,true)
    left_at(at,false)

func run()->void:
    game=Game.new()
    root.add_child(game)
    root.add_child(TestInput.new())
    game.captured=true
    game.skip_exit_save=true
    game.away=false
    var folder:=ProjectSettings.globalize_path("user://test-sliders-"+str(OS.get_process_id())+"-"+str(Time.get_ticks_usec()))
    check(DirAccess.make_dir_recursive_absolute(folder)==OK,"isolated slider profile")
    game.start_files(folder)
    var path:=folder.path_join("sound.cfg")
    var h:=game.hud
    var s:=game.sound
    s.restore_mute(path)
    game.front_open()
    await see()
    await click("settings")
    await click("sound_mix")
    var complete:=h.menu=="Sound"
    for group:String in GROUPS:
        if not h.hits.has("mix_"+group):complete=false
    check(complete,"all six slider tracks reachable from title settings")
    if not complete:
        game.finish(1)
        return
    var initial:Dictionary[String,int]={}
    for group:String in GROUPS:
        initial[group]=s.percent(group)
        var rect:=h.hits["mix_"+group]
        check(h.get_rect().encloses(rect) and rect.size.x>=100. and h.clicked(rect.get_center())=="mix_"+group,group+" has a usable track")
    var music:=AudioServer.get_bus_index(s.mix_buses["music"])
    var off_left:=track("music",0)-Vector2(69.,0.)
    var off_right:=track("music",100)+Vector2(69.,0.)
    left_at(track("music",77),true)
    check(s.percent("music")==77,"press immediately applies an exact non-preset level")
    slide_to(track("music",31))
    await see()
    check(s.percent("music")==31 and absf(AudioServer.get_bus_volume_db(music)-linear_to_db(.31))<.05,"live gain during a held drag")
    slide_to(track("rain",42))
    check(s.percent("music")==42 and s.percent("rain")==initial["rain"],"drag remains on original row when crossing another slider")
    slide_to(off_right)
    check(s.percent("music")==100,"right overshoot clips to 100")
    slide_to(off_left)
    left_at(off_left,false)
    slide_to(track("music",56),false)
    await see()
    check(s.percent("music")==0 and AudioServer.is_bus_mute(music) and not s.muted,"left overshoot mutes music only and release ends drag")
    s.restore_mute(path)
    check(s.percent("music")==0,"release outside the track saves the new level")
    for group:String in ["birds","water","effects"]:
        check(not AudioServer.is_bus_mute(AudioServer.get_bus_index(s.mix_buses[group])),group+" still audible")
    var values:Dictionary[String,int]={"birds":63,"water":57,"effects":41,"rain":28,"steps":12}
    for group:String in values:
        set_track(group,values[group])
    s.restore_mute(path)
    for group:String in values:
        check(s.percent(group)==values[group],"single click persists "+group+" independently")
    press(KEY_M)
    check(s.muted and AudioServer.is_bus_mute(0),"keyboard toggles master")
    await click("sound")
    check(not s.muted and AudioServer.is_bus_mute(music) and s.percent("steps")==12,"unmute preserves individual gains")
    set_track("music",38)
    press(KEY_RIGHT)
    check(s.percent("music")==43,"right raises selected channel five points")
    press(KEY_DOWN)
    press(KEY_LEFT)
    check(s.percent("birds")==58 and s.percent("music")==43,"down selects birds and left lowers only that channel")
    press(KEY_SPACE)
    check(s.percent("birds")==0 and s.percent("music")==43,"Space silences only the selected channel")
    press(KEY_SPACE)
    check(s.percent("birds")==58,"Space restores the last non-zero level")
    press(KEY_UP)
    press(KEY_LEFT)
    s.restore_mute(path)
    check(s.percent("music")==38,"up returns to music and keys persist")
    await click("quiet_water")
    check(s.percent("water")==0 and s.percent("music")==38,"speaker button silences only its own row")
    s.last_audible.clear()
    s.restore_mute(path)
    await click("quiet_water")
    check(s.percent("water")==57,"speaker restores exact prior gain after reloading preferences")
    press(KEY_ESCAPE)
    await see()
    check(h.menu=="Start" and h.front=="settings","back to title settings")
    game.command("front_back")
    game.command("quick")
    game.command("menu")
    game.command("page6")
    await see()
    var before:=game.state.snapshot()
    await click("sound_mix")
    check(h.menu=="Sound" and s.percent("music")==38,"pause menu opens the same saved mix")
    key(KEY_CTRL,true)
    left_at(track("water",20),true)
    key(KEY_CTRL,false)
    slide_to(track("water",86))
    left_at(cursor,false)
    check(s.percent("water")==86 and not game.cam.hud_hold,"modifier release during drag leaves input in the mixer")
    await click("mix_defaults")
    s.restore_mute(path)
    for group:String in initial:
        check(s.percent(group)==initial[group],"defaults restore "+group)
    press(KEY_ESCAPE)
    await see()
    check(h.menu=="Settings" and before==game.state.snapshot(),"mix changes leave the paused farm intact")
    DirAccess.remove_absolute(path)
    DirAccess.remove_absolute(folder)
    print("SOUND SLIDERS ",checks," failed=",failed)
    game.finish(int(failed))
