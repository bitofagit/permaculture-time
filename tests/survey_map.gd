extends "res://tests/field_controls.gd"
const V:=preload("res://sim/valley.gd")

var mock_clipboard:=""

func mouse(p:Vector2,down:bool,button:=MOUSE_BUTTON_LEFT)->void:
    var e:=InputEventMouseButton.new()
    e.button_index=button
    e.position=p
    e.pressed=down
    e.set_meta("pad_test",true)
    game._unhandled_input(e)

func move(p:Vector2)->void:
    var e:=InputEventMouseMotion.new()
    e.position=p
    e.relative=Vector2(15,5)
    e.set_meta("pad_test",true)
    game._unhandled_input(e)

func press_map()->void:
    key(KEY_M,true)
    key(KEY_M,false)
    await see()

func run()->void:
    game=Game.new()
    root.add_child(game)
    root.add_child(TestInput.new())
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files(OS.get_user_data_dir().path_join("test-farms/map-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("quick")
    await see()
    game.away=false
    var m:=game.survey_map
    var h:=game.hud
    var s:=game.state
    var mute:=game.sound.muted
    var here:=s.player
    var yaw:=game.cam.yaw
    await press_map()
    check(m.visible and m.here==here and not game.looking() and mute==game.sound.muted,"M opens at actual boots, releases mouse and preserves audio")
    var t:=s.minute
    await see("farm")
    check(s.minute==t,"Map pauses clock")
    check(m.unproject(m.frame.get_center()).distance_to(here)<.001,"Exact centre")
    check(m.project(here+Vector2(0,5)).y<m.frame.get_center().y and m.project(here+Vector2(-5,0)).x>m.frame.get_center().x,"North up, east right")
    var point:=Vector2(-13.82,21.37)
    var q:=m.project(point)
    move(q)
    mouse(q,true)
    mouse(q,false)
    check(m.pin.distance_to(point)<.001 and m.report().contains("X -13.82    Z 21.37") and m.report(true).contains(m.coords(here)),"Separate player and pin reports")
    await see()
    m.write_report=func(value:String)->void:mock_clipboard=value
    for id:String in ["copy","player"]:
        var button:Vector2=m.hits[id].get_center()
        mouse(button,true)
        mouse(button,false)
        check(mock_clipboard==m.report(id=="player"),"Copy from "+id)
    key(KEY_C,true)
    key(KEY_C,false)
    check(mock_clipboard==m.report(),"C copies the pin")
    m.tick(3.1)
    mouse(q,true,MOUSE_BUTTON_WHEEL_UP)
    check(m.metres>5.4 and m.project(point).distance_to(q)<.01,"Wheel preserves target")
    var swipe:=InputEventPanGesture.new()
    swipe.position=q
    swipe.delta=Vector2(0,-2.5)
    game._unhandled_input(swipe)
    check(m.metres>7. and m.project(point).distance_to(q)<.01,"Magic Mouse pan gesture preserves target")
    var start:=m.focus
    mouse(q,true)
    move(q+Vector2(80,34))
    mouse(q+Vector2(80,34),false)
    check(m.focus!=start and m.pin.distance_to(point)<.001 and game.cam.yaw==yaw,"Drag pans paper without changing pin or camera")
    await see("pin")
    m.operate("fit")
    check(m.frame.has_point(m.project(V.Reach.MIN)) and m.frame.has_point(m.project(V.Reach.MAX)),"Whole parish fits")
    await see("valley")
    for p:Vector2 in [V.Reach.MIN,V.Reach.MAX,V.Reach.ORIGIN,V.Reach.Vale.GROUP,Vector2(1.22,-106.73)]:
        check(p.distance_to(m.unproject(m.project(p)))<.001,"Survey round trip "+str(p))
    m.operate("find")
    check(m.focus.distance_to(point)<.001,"Find pin")
    m.zoom(80.,m.frame.get_center())
    var precise:=Vector2(-13.83,21.36)
    check(m.unproject(m.project(precise)).distance_to(precise)<.001 and m.pin.distance_to(point)<.001,"Centimetre at full zoom")
    await press_map()
    check(not m.visible and game.looking() and game.cam.yaw==yaw,"M restores camera")
    game.travel(Vector2(-218,-352))
    await press_map()
    check(m.here==s.player and m.pin.distance_to(point)<.001,"Temporary marker survives a trip")
    m.operate("clear")
    var town:=Vector2(-230.32,-352.28)
    m.mark(town)
    move(m.project(Vector2(-204,-349)))
    print("MAP REPORT ",m.report())
    await see("town-map")
    key(KEY_Q,true)
    key(KEY_Q,false)
    check(not m.visible,"Q exits")
    game.ride_start(game.Walk.Ings.QUAD)
    await press_map()
    check(m.visible and h.menu=="Riding" and m.here==s.player,"Riding position")
    var parked:=s.player
    await see()
    check(s.player==parked,"Vehicle stays still")
    key(KEY_ESCAPE,true)
    key(KEY_ESCAPE,false)
    check(not m.visible and h.menu=="Riding","Escape restores ride")
    game.ride_end()
    game.command("menu")
    await see("pause-map")
    await click("survey_map")
    check(m.visible,"Pause menu button")
    h.bindings.connect_pad("8BitDo Pro 3")
    axis(JOY_AXIS_LEFT_X,.9)
    await see()
    axis(JOY_AXIS_LEFT_X,0.)
    tap(OKAY)
    await see("map-pad")
    check(m.pad_active and m.pin==m.focus,"Nintendo A pins at crosshair")
    tap(BACK)
    await see()
    check(not m.visible and h.menu=="Walk","Nintendo B returns to the same menu")
    for i:int in range(1,h.PAGES.size()):
        game.command("page"+str(i))
        await see()
        await click("survey_map")
        check(m.visible and h.menu==h.PAGES[i],"Map button in "+h.PAGES[i])
        await press_map()
        check(not m.visible and h.menu==h.PAGES[i],"Close to "+h.PAGES[i])
    game.command("close")
    game.action(KEY_T)
    await see()
    var played:=game.clock.position()
    await press_map()
    check(game.clock.testing and m.visible and game.clock.position()==played,"Timeline is held still")
    await press_map()
    game.clock.leave(false)
    game.front_open()
    game.command("modes")
    game.command("pick8")
    game.command("case_fly")
    await see()
    await press_map()
    check(m.visible and h.visit!=null and m.here==h.visit.feet and m.case_name!="" and not m.pin.is_finite(),"Inspector has separate local coordinates")
    check(m.frame.has_point(m.project(m.region.end)) and m.frame.has_point(m.project(m.region.position)) and m.report().contains(h.visit.lesson.place),"Open at the full named garden")
    var elapsed:float=h.visit.elapsed
    await see("case-map")
    check(h.visit.elapsed==elapsed,"Inspector flight pauses too")
    await press_map()
    print("SURVEY MAP ",checks," failed=",failed)
    game.finish(int(failed))
