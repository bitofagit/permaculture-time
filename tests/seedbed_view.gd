extends SceneTree
## End-to-end placement test. The demo farm never reads or writes a save.
const Game:=preload("res://main.gd")
const V:=preload("res://sim/valley.gd")
var game:Game
var failed:=false
func _initialize()->void:run.call_deferred()
func check(ok:bool,what:String)->void:
    if not ok:failed=true
    print("PASS " if ok else "FAIL ",what)
func frames(n:int=5)->void:
    for tick:int in n:await process_frame
func see(label:String)->void:
    await frames()
    var folder:=OS.get_environment("MOSSBECK_SHOTS")
    if folder and DisplayServer.get_name()!="headless":
        root.get_texture().get_image().save_png(folder.path_join(label+".png"))
    var h:=game.hud
    print(label," aim ",h.aim_point," ",h.can_sow," ",h.seed_hint)
func aim(p:Vector2)->void:
    game.travel(p+Vector2(0,1.56))
    game.cam.first=true
    game.cam.pitch=-.875
    await frames(10)
func run()->void:
    game=Game.new()
    root.add_child(game)
    game.captured=true
    game.away=false
    game.clock.paused=true
    var h:=game.hud
    var w:=game.state
    var f:=w.water
    w.minute+=183*1440
    if DisplayServer.get_name()!="headless":
        await frames(22)
        game.away=false
        h.menu=""
        for who:String in ["Mabel","Kit"]:
            game.village_open(who)
            await see(who.to_lower())
            game.village_close()
    await aim(Vector2(11,16))
    game.plants_open()
    game.plant_command("crop_8")
    await see("beans")
    game.plant_command("carry")
    await frames()
    var original:=w.snapshot()
    var path:=Vector2(V.path(13.),13.)
    await aim(path)
    await see("path")
    check(h.can_sow and f.patch.ground[V.cell(h.aim_point)]==f.patch.PATH,"plantable hillside path")
    await aim(Vector2(11,16))
    await see("grass")
    check(h.can_sow and f.patch.ground[V.cell(h.aim_point)]==f.patch.TURF,"turf")
    var q:=h.aim_point
    var cell:=V.cell(q)
    game.preview_hold(KEY_Z)
    var late:=h.prospect.early[5]
    game.end_growth()
    game.action(KEY_6)
    await see("nodig")
    check(h.no_dig and w.snapshot()==original,"direct and no-dig are read-only while comparing")
    game.preview_hold(KEY_Z)
    check(h.prospect.early[5]<late and h.prospect.bed_name=="No-dig bed","local preview changes before planting")
    h.growth_time=4.
    await see("forecast")
    game.end_growth()
    game.action(KEY_E)
    await frames()
    check(f.treatment[cell]==f.patch.MULCH and w.compost_left()==5,"planting by hand applies mulch once")
    game.choose(0)
    await see("bed")
    w.restore(original)
    w.apply(cell,4,false,q)
    await frames()
    game.plants_open()
    game.plant_command("carry")
    await see("tilled")
    check(not h.no_dig and f.treatment[V.cell(h.aim_point)]==4,"prepared bed under reticle")
    w.restore(original)
    w.grow(w.garden.ids["white_clover"],q+Vector2.RIGHT*1.25,4,true)
    game.plants_open()
    game.plant_command("carry_mulch")
    await see("clover")
    check(h.can_sow and h.no_dig and w.garden.profile(w.garden.cards[8],h.aim_point).flowers!="","companion in reach")
    await aim(Vector2(11.50,16))
    await see("close")
    check(h.can_sow and w.garden.profile(w.garden.cards[8],h.aim_point).crowded,"moving towards clover warns about crowding")
    await aim(Vector2(11,16))
    game.action(KEY_T)
    game.cam.altitude=9.
    game.cam.angle=1.15
    await frames(54)
    h.pointer=game.cam.unproject_position(V.point(q))
    await see("map")
    check(h.can_sow and h.no_dig and h.brush==w.garden.job(8,0),"map carries the selected method")
    game.paint(h.aim_point)
    check(w.orders.size()==1 and w.compost_left()==5 and w.garden.compost_used==0,"queue reserves without spending")
    game.clock.undo()
    check(w.compost_left()==6,"undo releases compost")
    game.finish(2 if failed else 0)
