extends "res://tests/weather.gd"
## The visual route uses the real menus, time controls and file I/O in an
## isolated folder. Re-enter the welcome flow without quitting the recorder.
func pick_button(id:String) -> void:
    test(game.hud.hits.has(id),"button available "+id)
    if not game.hud.hits.has(id):return
    if demo:
        pointer_layer.visible=true
        await point_click(id,10)
        pointer_layer.visible=false
    else:click(id)
    await frames(4)

func _ready() -> void:
    recording=true
    demo="--demonstrate" in OS.get_cmdline_user_args()
    var h:=game.hud
    var s:=game.state
    var c:=game.cam
    var t:=game.clock
    t.paused=true
    t.remainder=.625
    day_at(0,791)
    var root:=OS.get_environment("SHOT").path_join("farms-"+str(OS.get_process_id())+"-"+str(Time.get_ticks_usec()))
    game.start_files(root)
    if demo:
        pointer_layer=Control.new()
        pointer_layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
        h.add_child(pointer_layer)
        pointer_layer.draw.connect(draw_pointer)
        pointer_layer.hide()
    var bed:=Vector2(1,12)
    aim(bed+Vector2(0,3.5),bed,-.493,false)
    c.free_pointer=true
    # This grass bed now reaches only the filling stage after a year
    # without help. Exercise the real dressing and both hop saves.
    test(s.grow(20,bed,0,true),"sow cabbage")
    var cell:=V.cell(bed)
    s.note(cell,3)
    test(s.spread_compost(cell,true),"spread over the planted cabbage")
    var dose:=s.garden.soil.at(cell)
    s.trade.accept(0)
    s.garden.harvest(0)
    s.trade.move_stock(s.garden,0,1,0,9)
    s.trade.move_stock(s.garden,0,2,0,10)
    s.trade.sell(0,3)
    game.changed=true
    await scene_at("farm",57,30)
    var before:=s.snapshot()
    key(KEY_ESCAPE)
    await scene_at("guide",52)
    await pick_button("farms")
    await scene_at("empty",42)
    await pick_button("write_one")
    await scene_at("manual",60)
    test(h.files.latest=="one" and h.file_notice.begins_with("Saved"),"manual slot")
    if not demo:
        await pick_button("write_one")
        await photo("replace")
        await pick_button("cancel_file")
    key(KEY_ESCAPE)
    key(KEY_ESCAPE)
    await frames(6)
    key(KEY_T)
    await scene_at("timepin",57,51)
    await pick_button("year")
    await settle_pin()
    await scene_at("mature",43)
    key(KEY_T)
    await scene_at("confirmhop",72)
    await pick_button("yes")
    await scene_at("returned",83,51)
    var after:=s.snapshot()
    test(not t.testing and s.garden.stage(1)==5 and h.hop_error=="","one year hop")
    key(KEY_F5)
    await scene_at("pair",83)
    await pick_button("load_before")
    await scene_at("confirmload",48)
    await pick_button("file_ok")
    await scene_at("before",60)
    test(s.snapshot()==before and t.seconds()==37,"before exact")
    test(s.garden.soil.at(cell)==dose and s.garden.soil.residue.has(cell) and s.garden.soil.residue[cell]==8,"pre-hop dose and slow release")
    key(KEY_F5)
    await frames(5)
    await pick_button("load_after")
    await pick_button("file_ok")
    await scene_at("after",57)
    test(s.snapshot()==after and t.seconds()==37,"after exact")
    test(s.garden.soil.dressings.has(cell) and s.garden.soil.at(cell)!=dose,"post-hop record and uptake")
    game.travel(bed+Vector2(0.,1.45))
    c.pitch=-.43
    await frames(12)
    key(KEY_E)
    await scene_at("harvest",46,42)
    test(s.holding.barrow.carried and not s.garden.basket[20],"carrying after restoration")
    key(KEY_Q)
    await frames(5)
    test(not s.holding.barrow.carried and s.garden.basket[20]==22,"stow harvest after restoration")
    var harvested:=s.snapshot()
    test(game.safe_to_finish(),"exit autosave written")
    game.start_files(root)
    await scene_at("welcome",76)
    await pick_button("continue_farm")
    await scene_at("continued",45)
    test(s.snapshot()==harvested and h.menu=="" and not h.welcome,"continued exact farm")
    if demo:cue("end")
    else:
        game.start_files(root)
        await frames(6)
        await pick_button("new_farm")
        await photo("newfarm")
        await pick_button("cancel_file")
        test(h.welcome,"decline new farm")
        await pick_button("load_one")
        test(s.snapshot()==before,"open manual save at title")
    print("CHECK ",count," save screen checks")
    game.finish(2 if failed else 0)
