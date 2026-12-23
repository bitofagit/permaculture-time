extends "res://tests/pin.gd"

func z(down:bool) -> void:
    var e:=InputEventKey.new()
    e.keycode=KEY_Z
    e.pressed=down
    send(e)

func take_seed(i:int) -> void:
    game.plants_open()
    game.plant_command("crop_"+str(i))
    game.plant_command("carry")
    await frames(3)

func _ready() -> void:
    if "--demonstrate" in OS.get_cmdline_user_args():
        await show_seeds()
        game.finish(2 if failed else 0)
        return
    recording=true
    var h:=game.hud
    var s:=game.state
    var t:=game.clock
    var c:=game.cam
    var preview:=game.crops.preview
    var centre:=h.size*.5
    var p:=V.TREE+Vector2(-1.16,3.64)
    aim(p,V.TREE,-.72)
    c.yaw=0.
    t.paused=true
    await frames(16)
    var saved:=s.snapshot()
    for kind:int in h.G.TYPES:
        await take_seed(kind)
        var actual:int=preview.plant.get_meta("kind")
        test(preview.visible and preview.kind==kind and actual==kind and preview.seed.visible and is_equal_approx(preview.plant.scale.y,h.G.cards[kind].height),"mature ghost "+h.G.cards[kind].title)
        if kind in [0,8,12,27]:await photo("ghost"+str(kind),3)
        z(true)
        var valid:=h.growing and not preview.plant.visible
        for stage:int in 6:
            h.growth_time=.45+stage*1.12
            await frames(1)
            valid=valid and h.seed_stage==stage and (preview.plant.visible or stage==0)
        z(false)
        await frames(1)
        test(valid and not h.growing and preview.plant.visible,"six stages "+h.G.cards[kind].title)
    test(s.snapshot()==saved and t.events.entries.is_empty(),"all 33 previews leave no trace")
    c.pitch=-1.08
    await take_seed(8)
    var target:=h.aim_point
    test(target.distance_to(p)<2. and h.can_sow,"aim moves when you look down")
    await photo("broad",4)
    t.paused=false
    var now:=t.fraction()
    z(true)
    await photo("kernel",8)
    await photo("unfurl",76)
    mouse(centre,true)
    mouse(centre,false)
    key(KEY_E)
    key(KEY_T)
    await photo("grown",109)
    test(s.snapshot()==saved and t.fraction()==now and h.seed_stage==5 and not t.testing,"preview suspends live clock and actions")
    z(false)
    await frames(3)
    test(t.fraction()>now and not h.growing,"release Z resumes live clock")
    t.paused=true
    z(true)
    game.leave_window()
    test(not h.growing,"window switch cancels Z")
    game.return_to_window()
    await frames(4)
    mouse(centre,true)
    mouse(centre,false)
    await photo("seeded",3)
    test(s.garden.sites.size()==2 and s.garden.sites[1]==target and s.garden.stage(1)==0 and not h.can_sow,"mouse plants exactly on target and prevents duplicate")
    key(KEY_E)
    test(s.garden.sites.size()==2 and s.flag<0,"occupied ground never sets a flag")
    c.pitch=-.64
    await frames(4)
    test(h.can_sow,"aim ahead for a second seed")
    var local:=h.aim_point
    saved=s.snapshot()
    key(KEY_T)
    await frames(48)
    h.pointer=centre
    await photo("seedmap",5)
    test(c.kind==c.Kind.PLAN and h.brush==h.G.job(8,0) and h.can_sow and h.aim_point==local.round(),"T carries the seed to nearby map soil")
    var spot:=h.aim_point
    z(true)
    await photo("mapleaf",107)
    test(h.inset and h.specimen_view.current==8,"close-up follows map preview")
    z(false)
    await frames(2)
    test(s.snapshot()==saved and t.at_pin(),"Z on map keeps pin untouched")
    key(KEY_E)
    await frames(4)
    test(s.orders.size()==1 and s.orders[0]%V.COUNT==V.cell(spot) and not h.can_sow and h.plain,"plan matches ghost and reserves the plot")
    key(KEY_Z)
    test(s.orders.size()==1,"Z never undoes a seed")
    click("undo")
    test(s.orders.is_empty(),"Undo button removes the job")
    mouse(centre,true)
    mouse(centre,false)
    await frames(3)
    click("follow")
    key(KEY_SPACE)
    await photo("helper",47)
    test(h.following and c.focus.distance_to(s.helper)<2. and s.player==p,"follow the worker without moving the player")
    var sowing:=false
    for i:int in 119:
        await frames(1)
        sowing=sowing or game.equipment.sowing>.45
    test(sowing,"Nell bends to sow the bean")
    key(KEY_SPACE)
    test(s.finished==1 and s.garden.sites.size()==3,"worker sowed the reserved spot")
    key(KEY_BACKSPACE)
    await settle_pin()
    var end:=t.end
    await take_seed(12)
    h.pointer=centre
    await frames(3)
    z(true)
    await frames(7)
    z(false)
    test(t.at_pin() and t.end==end and s.snapshot()==saved,"browsing never truncates the recorded future")
    key(KEY_T)
    key(KEY_ENTER)
    await frames(48)
    test(c.first and c.kind==c.Kind.WALK and h.packet==8 and game.looking() and not game.veil.visible and not h.following,"return to the original first-person seed view")
    key(KEY_G)
    await frames(32)
    key(KEY_T)
    await frames(47)
    test(c.kind==c.Kind.PLAN and not game.looking() and t.paused,"even goggles go to the map")
    key(KEY_T)
    key(KEY_ENTER)
    test(c.kind==c.Kind.LENS,"hop off returns goggles")
    print("CHECK ",count," seed and planning checks")
    game.finish(2 if failed else 0)

func show_seeds() -> void:
    recording=true
    var h:=game.hud
    var c:=game.cam
    var t:=game.clock
    var s:=game.state
    var centre:=h.size*.5
    var p:=V.TREE+Vector2(-1.16,3.64)
    aim(p,p+Vector2.UP,-.92)
    pointer_layer=Control.new()
    pointer_layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
    h.add_child(pointer_layer)
    pointer_layer.draw.connect(draw_pointer)
    pointer_layer.visible=false
    await frames(9)
    key(KEY_K)
    await frames(5)
    pointer_layer.visible=true
    h.pointer=centre
    await point_click("crop_8",27)
    await point_click("carry",31)
    pointer_layer.visible=false
    cue("ghost")
    await frames(64)
    cue("z")
    z(true)
    await frames(208)
    z(false)
    await frames(8)
    test(h.can_sow and h.packet==8,"broad bean preview ready")
    cue("T")
    key(KEY_T)
    var original:=t.original
    h.pointer=centre+Vector2(41,34)
    await frames(50)
    cue("queue")
    pointer_layer.visible=true
    await hover(centre,20)
    await frames(15)
    pressed=true
    mouse(centre,true)
    mouse(centre,false)
    pointer_layer.queue_redraw()
    await frames(10)
    pressed=false
    test(s.orders.size()==1,"queued by mouse")
    cue("follow")
    await point_click("follow",28)
    await point_click("play",29)
    cue("do")
    await frames(117)
    await point_click("play",21)
    print("ORDER ",s.helper," ",s.finished," ",s.garden.sites)
    test(s.finished==1,"Nell sowed the seed on camera")
    cue("week")
    await point_click("follow",25)
    await point_click("week",23)
    await settle_pin()
    if s.garden.sites.size()>1:print("STAGE ",s.garden.stage(1))
    test(t.estimated() and s.garden.sites.size()==2,"visible week forecast")
    await frames(58)
    var start:=h.track.get_center()-Vector2(h.track.size.x*.5,0.)
    var end:=h.track.get_center()+Vector2(h.track.size.x*.5,0.)
    await hover(end,21)
    cue("return")
    pressed=true
    mouse(end,true)
    await hover(start,69)
    mouse(start,false)
    pressed=false
    await settle_pin()
    test(t.at_pin() and s.snapshot()==original,"back to untouched ground")
    await frames(14)
    cue("confirm")
    key(KEY_T)
    await frames(34)
    await point_click("yes",28)
    pointer_layer.visible=false
    test(not t.testing and c.first and h.packet==8,"back on foot with the seed")
    await frames(55)
    cue("sow")
    mouse(centre,true)
    mouse(centre,false)
    await frames(52)
    test(s.garden.sites.size()==2 and not t.testing,"sown in the present")
    cue("end")
