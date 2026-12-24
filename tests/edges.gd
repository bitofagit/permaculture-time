extends "res://tests/yard_games.gd"

func equip(k:int)->void:
    stand(V.SHED+Vector2(0,1.54))
    game.show_book()
    game.command("edge_"+str(k))
    check(game.hud.menu=="" and game.trimmer.cutting.tool==k,"equip "+str(k))

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files("user://qa/edges-"+str(Time.get_ticks_usec()))
    game.front_open()
    game.command("quick")
    var w:=game.state
    var u:=game.hud
    var c:=game.trimmer.cutting
    var h:=w.holding
    w.minute=170*DAY+730
    var pristine:=w.snapshot()
    var fx:=game.sound
    var dir:="user://qa/recordings-"+str(Time.get_ticks_usec())
    DirAccess.make_dir_recursive_absolute(dir)
    fx.effects_folder=dir
    check(fx.find_takes("ghost").is_empty(),"missing optional effects")
    # Use an existing footstep as a file fixture. Nothing plays in this test.
    var sample:=FileAccess.get_file_as_bytes("res://audio/boot.wav")
    for path:String in ["handler_walk_on_01.wav","handler_walk_on_03.wav"]:
        var out:=FileAccess.open(dir.path_join(path),FileAccess.WRITE)
        out.store_buffer(sample)
        out.close()
    check(fx.find_takes("handler_walk_on").size()==2,"variation gaps are fine")
    check(fx.find_takes("../handler_walk_on").is_empty(),"only local stems")
    var bed:=Vector2(16,15)
    if w.garden.ids.has("hazel"):
        var hash_before:=h.logs
        check(w.garden.plant(w.garden.ids["hazel"],bed,5,w.minute),"cultivated hazel")
        equip(4)
        stand(bed+Vector2(0,1.55))
        game.pad_trigger(5,true)
        for t:int in 12:game.trim_frame(.1)
        game.pad_trigger(5,false)
        check(h.logs==hash_before+1 and w.garden.stage(1)==1,"coppice existing plant")
        w.restore(pristine)
        h=w.holding
    for k:int in [1,2,3,4]:
        equip(k)
        var j:int=[0,0,6,18,20][k]
        stand(c.sites[j]+Vector2(0,1.56))
        var logs:=h.logs
        var green:=h.green
        game.pad_trigger(5,true)
        if k==4:
            game.trim_frame(.5)
            game.pad_trigger(5,false)
            game.trim_frame(.02)
            check(h.logs==logs and c.progress==0.,"interrupt saw")
            game.pad_trigger(5,true)
            for t:int in 12:game.trim_frame(.1)
        game.pad_trigger(5,false)
        game.present(.032)
        check(h.logs>logs if k==4 else h.green>green,"yield "+str(k))
        check(h.cut_dates.has(j),"cut chosen tuft "+str(j))
        check(game.trimmer.spray>0. and game.trimmer.handle.visible,"spray and tool")
        if k==1:check(h.green-green>=2,"broad swathe")
        if k==2:check(h.green-green==1,"narrow strim")
    var saved:=w.snapshot()
    check(game.files.valid_world(saved),"cut world valid")
    w.restore(pristine)
    check(w.holding.cut_dates.is_empty(),"rewind verge")
    w.restore(saved)
    h=w.holding
    check(c.regrowth(w,0)<.1,"cut height back")
    w.minute+=365*DAY
    check(c.regrowth(w,0)==1.,"regrowth")
    equip(2)
    stand(c.sites[14]+Vector2(0,1.56))
    var start:=h.green
    game.pad_trigger(5,true)
    game.pad_trigger(5,false)
    check(h.cut_dates.has(14) and h.green==start,"balsam separate")
    game.action(KEY_0)
    check(c.tool==0,"stow")
    game.yard_open(6)
    u.stock_kind=P.SHEEP
    game.command("pen_practice")
    var r:=u.roundup
    var dog:=r.collie
    game.action(KEY_Q)
    for tick:int in 25:u.table_tick(.02,Vector2.ZERO)
    check(r.down and r.crouch>.95 and dog==r.collie,"crouch and stay")
    game.pad_button(JOY_BUTTON_DPAD_DOWN,true)
    check(not r.down and r.followers.size()==3,"release Bracken")
    guide(r)
    check(r.phase==r.HOME and r.penned,"all four safely through gate")
    game.action(KEY_ESCAPE)
    game.command("front_back")
    w.restore(pristine)
    h=w.holding
    game.yard_open(1)
    game.command("farm_pond")
    game.command("farm_duck_plan")
    var path:=u.desire_line()
    var p:=u.plan_pin
    var turn:=u.site_turn
    game.command("pen_right")
    check(path.size()>1 and path!=u.desire_line(),"rotation changes projected lane")
    game.command("pen_left")
    game.command("front_back")
    check(w.start_field(P.DUCK,p,0,turn)=="","place duck house")
    w.minute+=320
    var before:=h.slugs
    h.let_out(w.day(),w.minute)
    check(h.release==w.day() and h.slugs<before,"daily slug patrol")
    check(path==h.walk_to_water and h.in_lane(path[0],w.minute),"patrol matches projection")
    print("EDGES AND SHEEP ",passed," failed=",failed)
    game.finish(int(failed))
