extends "res://tests/pace.gd"

func settle_pin() -> void:
    for n:int in 600:
        await frames(1)
        if not game.clock.waiting:break
    await frames(2)

func _ready() -> void:
    if "--demonstrate" in OS.get_cmdline_user_args():
        await show_time()
        game.finish(2 if failed else 0)
        return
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
    aim(V.TREE+Vector2(-1.16,3.64),V.TREE+Vector2(-1.16,0),-.73)
    await frames(48)
    var pin:=s.snapshot()
    key(KEY_T)
    await photo("pinned",5)
    test(c.first and c.kind==c.Kind.WALK and t.testing and t.seconds()==37 and t.at_pin(),"T holds first person at exact second")
    test(h.hits.has("line") and h.hits.has("year"),"on-foot timeline")
    key(KEY_K)
    await frames(4)
    click("crop_8")
    click("carry")
    await frames(4)
    key(KEY_E)
    await photo("sown",4)
    test(s.garden.sites.size()==2 and s.garden.stage(1)==1,"first person planting at the pin")
    key(KEY_O)
    await frames(48)
    key(KEY_O)
    var planted:=s.snapshot()
    var after:=t.position()
    test(t.paused and after>.02 and after<.04,"second resolution play and pause")
    control(true)
    var a:=h.track.position+Vector2(0,18)
    var b:=a+Vector2(h.track.size.x,0.)
    drag(b,a-b)
    await settle_pin()
    test(s.snapshot()==pin and t.at_pin(),"drag to the left restores untouched farm")
    drag(a,b-a)
    await settle_pin()
    test(s.snapshot()==planted,"drag forward restores hand planting")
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
    test(absf(t.position()-end*.4)<.1 and t.end==end,"drag into the projected year")
    control(false)
    key(KEY_T)
    await photo("adopt",3)
    test(t.confirm and t.testing and not game.looking(),"second T asks before changing present")
    key(KEY_ESCAPE)
    test(not t.confirm and t.testing and game.looking(),"declining keeps the future open")
    key(KEY_BACKSPACE)
    await settle_pin()
    key(KEY_T)
    await photo("return",3)
    click("yes")
    test(not t.testing and s.snapshot()==pin and c.first and t.seconds()==37 and t.events.entries.is_empty(),"hop off at pin forgets every experiment")
    key(KEY_V)
    key(KEY_T)
    await frames(4)
    test(not c.first and c.kind==c.Kind.WALK and t.testing,"T retains third person too")
    game.test_move=Vector2.RIGHT
    await frames(18)
    game.test_move=Vector2.ZERO
    await frames(9)
    key(KEY_E)
    var pos:=s.player
    key(KEY_O)
    await frames(10)
    key(KEY_O)
    var worked:=t.end
    test(s.flag>=0 and pos.distance_to(V.TREE+Vector2(-1.16,3.64))>1.,"walker moves and sets gauge during experiment")
    key(KEY_BACKSPACE)
    await settle_pin()
    test(s.snapshot()==pin,"undo movement and flag")
    t.seek(worked)
    await settle_pin()
    test(s.player.is_equal_approx(pos) and s.flag>=0,"replay movement and gauge")
    key(KEY_B)
    await frames(44)
    test(c.overhead() and t.testing,"switch to map while pinned")
    key(KEY_P)
    click("north")
    await photo("planpin",4)
    key(KEY_P)
    await frames(44)
    key(KEY_G)
    await frames(32)
    test(c.kind==c.Kind.LENS and t.testing,"goggles during experiment")
    await photo("lenspin",2)
    key(KEY_G)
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
    test(not t.testing and s.snapshot()==kept and t.speed()==1 and t.archive.is_empty(),"estimated present retained and history cleared")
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

func show_time() -> void:
    var h:=game.hud
    var c:=game.cam
    var s:=game.state
    var t:=game.clock
    recording=true
    pointer_layer=Control.new()
    pointer_layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
    h.add_child(pointer_layer)
    pointer_layer.draw.connect(draw_pointer)
    pointer_layer.visible=false
    key(KEY_B)
    c.lift=1.
    c.altitude=21.
    c.angle=.9
    c.focus=Vector2(1.,14.)
    c.yaw=.66
    await frames(6)
    h.pointer=h.size*.5
    pointer_layer.visible=true
    cue("north")
    await point_click("north",33)
    await frames(68)
    pointer_layer.visible=false
    key(KEY_B)
    c.lift=0.
    aim(V.TREE+Vector2(-1.16,3.64),V.TREE+Vector2(-1.16,0),-.68)
    h.tip_left=0
    await frames(12)
    cue("pin")
    key(KEY_T)
    await frames(66)
    var original:=t.original
    cue("plant")
    key(KEY_K)
    await frames(5)
    h.pointer=h.size*.5
    pointer_layer.visible=true
    await point_click("crop_8")
    await point_click("carry",24)
    pointer_layer.visible=false
    await frames(20)
    key(KEY_E)
    await frames(42)
    test(s.garden.kinds.size()==2,"live broad bean start")
    cue("grow")
    key(KEY_U)
    await frames(120)
    key(KEY_O)
    await settle_pin()
    await frames(18)
    cue("jump")
    control(true)
    pointer_layer.visible=true
    h.pointer=h.size*.5
    await point_click("year",24)
    await settle_pin()
    test(s.garden.stage(1)==5 and t.estimated(),"forecast mature")
    cue("fade")
    await frames(64)
    var end:=h.track.get_center()+Vector2(h.track.size.x*.5,0.)
    var start:=h.track.get_center()-Vector2(h.track.size.x*.5,0.)
    await hover(end,18)
    var fraction:=74.*1440./t.end
    cue("drag")
    pressed=true
    mouse(end,true)
    await hover(start.lerp(end,fraction),55)
    mouse(h.pointer,false)
    pressed=false
    await settle_pin()
    cue("hop")
    control(false)
    pointer_layer.visible=false
    key(KEY_T)
    await frames(89)
    key(KEY_ESCAPE)
    await frames(5)
    cue("back")
    control(true)
    pointer_layer.visible=true
    h.pointer=start.lerp(end,fraction)
    pressed=true
    mouse(h.pointer,true)
    await hover(start,36)
    mouse(start,false)
    pressed=false
    await settle_pin()
    pointer_layer.visible=false
    control(false)
    test(t.at_pin() and s.snapshot()==original,"original pin from dragging")
    await frames(42)
    key(KEY_T)
    cue("confirm")
    await frames(48)
    pointer_layer.visible=true
    h.pointer=h.size*.5
    await point_click("yes",19)
    pointer_layer.visible=false
    test(not t.testing and s.garden.kinds.size()==1,"new present at pin")
    await frames(52)
    cue("end")
