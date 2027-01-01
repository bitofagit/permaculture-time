extends "res://tests/pace.gd"

func settle_pin() -> void:
    # A slow renderer may need more than 600 frame budgets for a full year.
    for n:int in 1800:
        await frames(1)
        if not game.clock.waiting:break
    test(not game.clock.waiting,"requested date reached before continuing")
    await frames(2)

func _ready() -> void:
    recording=true
    var h:=game.hud
    var t:=game.clock
    var c:=game.cam
    var s:=game.state
    t.paused=true
    t.remainder=.625
    await frames(16)
    key(KEY_B)
    c.altitude=10.
    c.angle=1.24
    c.yaw=-.82
    await frames(46)
    click("north")
    await photo("uphill",6)
    var front:=-c.global_basis.z
    test(c.forward().y>.999 and front.z>.45 and c.altitude==56. and c.focus==Vector2.ZERO,"compass faces uphill and zooms out")
    test(c.unproject_position(V.point(Vector2(0,14))).y<c.unproject_position(V.point(Vector2(0,-14))).y,"north is at top of map")
    test(c.unproject_position(V.point(Vector2(-14,0))).x>c.unproject_position(V.point(Vector2(14,0))).x,"east is screen right")
    key(KEY_B)
    aim(Vector2(11.,20.),Vector2(11.,17.),-.73)
    await frames(48)
    var pin:=s.snapshot()
    key(KEY_T)
    await photo("pinned",47)
    test(c.kind==c.Kind.PLAN and t.testing and t.seconds()==37 and t.at_pin() and t.paused and t.speed()==240,"T takes first person overhead at exact second")
    test(h.hits.has("line") and h.hits.has("year") and h.plain and not game.looking() and Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"free mouse and complete timeline")
    key(KEY_K)
    await frames(4)
    click("crop_8")
    click("carry")
    await frames(4)
    var spot:=h.size*.5
    mouse(spot,true)
    mouse(spot,false)
    await photo("sown",4)
    test(s.orders.size()==1 and not t.at_pin(),"click queues a local planting at the pin")
    key(KEY_O)
    await frames(240)
    key(KEY_O)
    var planted:=s.snapshot()
    var after:=t.position()
    test(s.garden.sites.size()==2 and s.garden.stage(1)==0 and s.finished==1,"Nell sows stage zero")
    test(t.paused and after>31. and after<33.,"forecast play and pause")
    var a:=h.track.position+Vector2(0,18)
    var b:=a+Vector2(after,0.)
    drag(b,a-b,true)
    await settle_pin()
    test(s.snapshot()==pin and t.at_pin(),"drag to the left restores untouched farm")
    drag(a,b-a,true)
    await settle_pin()
    test(s.snapshot()==planted,"drag forward restores completed work")
    key(KEY_COMMA)
    await settle_pin()
    test(absf(t.position()-after+1./60.)<.00001,"single second back")
    key(KEY_PERIOD)
    await settle_pin()
    test(absf(t.position()-after)<.00001 and s.snapshot()==planted,"single second forward")
    click("year")
    await settle_pin()
    await photo("year",4)
    test(t.estimated() and s.garden.stage(1)==5 and s.water.balance_error()==0,"year projection grows a plant and accounts for water")
    var end:=t.end
    key(KEY_BRACKETLEFT)
    await settle_pin()
    key(KEY_COMMA,true)
    await settle_pin()
    test(absf(t.position()-end+61.)<.00001,"hour and minute precision after one year")
    key(KEY_END)
    await settle_pin()
    test(absf(t.position()-end)<.00001,"End retrieves latest moment")
    b=a+Vector2(h.track.size.x,0.)
    mouse(a.lerp(b,.4),true)
    mouse(a.lerp(b,.4),false)
    await settle_pin()
    test(absf(t.position()-146.*t.DAY-after)<.01 and t.end==end,"drag into the projected year")
    key(KEY_T)
    await photo("adopt",3)
    test(t.confirm and t.testing and not game.looking(),"second T asks before changing present")
    key(KEY_ESCAPE)
    test(not t.confirm and t.testing and not game.looking(),"declining keeps the future open")
    key(KEY_BACKSPACE)
    await settle_pin()
    key(KEY_T)
    await photo("return",3)
    click("yes")
    test(not t.testing and s.snapshot()==pin and c.first and t.seconds()==37 and t.events.entries.is_empty(),"hop off at pin forgets every experiment")
    key(KEY_V)
    key(KEY_T)
    await frames(4)
    test(not c.first and c.kind==c.Kind.PLAN and t.testing,"T takes third person to overhead too")
    game.test_move=Vector2.RIGHT
    await frames(18)
    game.test_move=Vector2.ZERO
    await frames(32)
    test(s.snapshot()==pin and t.at_pin(),"panning map never moves the farmer or edits the pin")
    for command_key:Key in [KEY_P,KEY_P,KEY_G,KEY_B,KEY_B,KEY_V,KEY_TAB,KEY_HOME]:
        key(command_key)
        test(c.kind==c.Kind.PLAN and t.testing and not game.looking(),"map lock on "+OS.get_keycode_string(command_key))
    await frames(3)
    click("plan")
    await frames(3)
    test(h.hits.has("map3") and not h.plain,"P for layers")
    click("north")
    await photo("planpin",4)
    click("bird")
    await frames(3)
    test(h.plain and not h.hits.has("map3"),"B clears layers with timeline open")
    key(KEY_O)
    await frames(12)
    key(KEY_O)
    var daylight:=game.sky_direction
    key(KEY_U)
    await frames(28)
    test(h.fixed_light and game.sky_direction==daylight,"no repeated midday flashes in fast playback")
    await frames(8)
    key(KEY_O)
    await settle_pin()
    test(t.position()>1440. and t.estimated(),"animated days")
    test(not h.fixed_light and game.sky_direction.is_equal_approx(s.sun_direction(t.fraction())),"paused selection uses actual light")
    var kept:=s.snapshot()
    key(KEY_T)
    key(KEY_ENTER)
    test(not t.testing and c.kind==c.Kind.WALK and not c.first and s.snapshot()==kept and t.speed()==1 and t.archive.is_empty(),"estimated present retained and history cleared")
    key(KEY_T)
    test(t.anchor==s.minute and t.end==0. and t.at_pin(),"next pin starts here with no old recording")
    print("CHECK ",count," pin and compass checks")
    game.finish(2 if failed else 0)

func cue(label:String) -> void:
    print("CUE ",label," ",Engine.get_process_frames()," ",game.clock.stamp())

func point_click(id:String,n:int=18) -> void:
    await hover(game.hud.hits[id].get_center(),n)
    pressed=true
    pointer_layer.queue_redraw()
    click(id)
    await frames(6)
    pressed=false
    pointer_layer.queue_redraw()
