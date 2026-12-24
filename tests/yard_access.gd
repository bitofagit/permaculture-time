extends "res://tests/barrow_walk.gd"
## Move actual cargo through the courtyard and exercise both input paths.
## An optional OLD_YARD fixture comes from the last build, before the move.
const Book:=preload("res://sim/tool_list.gd")

func back()->void:
    game.pad_button(JOY_BUTTON_B,true)
    game.pad_button(JOY_BUTTON_B,false)

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    var dir:="user://qa/clearance-"+str(Time.get_ticks_usec())
    game.start_files(dir)
    game.front_open()
    game.command("quick")
    var w:=game.state
    var h:=game.hud
    var c:=game.cam
    var rig:=game.yard_rig
    var cut:=game.trimmer.cutting
    var rack:=game.equipment.rack
    var clean:=w.snapshot()
    var legacy:=OS.get_environment("OLD_YARD")
    if legacy!="":
        var fixture:=FileAccess.get_file_as_bytes(legacy)
        check(game.files.valid_world(fixture),"previous release save accepted")
        var old:Dictionary=bytes_to_var(fixture)
        old.walk.player=V.SHED+Vector2(0,-1)
        w.restore(var_to_bytes(old))
        check(not V.blocked(w.player) and not V.shed(w.player),"clear of moved wall")
        check(game.files.valid_world(w.snapshot()),"new layout passes validation after reload")
        check(not V.shed(w.holding.barrow.location),"barrow clear of new walls")
        if len(old.garden[0])>1:
            check(w.garden.sites.size()==len(old.garden[0]) and not V.shed(w.garden.sites[1]),"saved crop moved clear")
            var kind:int=old.garden[0][1]
            var age:int=old.garden[2][1]
            check(w.garden.kinds[1]==kind and w.garden.ages[1]==age,"crop type and age preserved")
        old.walk.valid[123]^=1
        check(not game.files.valid_world(var_to_bytes(old)),"reject unrelated map changes")
        w.restore(clean)
    var book:=h.book
    DirAccess.make_dir_recursive_absolute(dir)
    book.path=dir.path_join("hooks.json")
    stand(V.SHED+Vector2(0,1.54))
    press(KEY_I)
    check(h.menu=="Catalogue","inside shed")
    game.command("filter_3")
    check(book.entries(w).size()==8,"eight cutting tools")
    game.command("star_3")
    for k:int in range(1,cut.NAMES.size()):
        var id:=Book.BASE+k
        var label:=book.name_of(id)
        game.command("row_"+str(id))
        game.command("star_"+str(id))
        var reload_book:=Book.new()
        reload_book.load_preferences(book.path)
        check(reload_book.pins[2]==id and rack.models[id-1].visible,"save hook "+label)
        press(KEY_Q)
        var target:=rack.models[id-1].global_position+Vector3.UP*.88-c.global_position
        c.pitch=atan2(target.y,Vector2(target.x,target.z).length())
        c.yaw=atan2(-target.x,-target.z)
        game.present(.1)
        check(h.target==id,"aim "+label)
        press(KEY_E)
        check(cut.tool==k and not w.held and not rack.models[id-1].visible,"take "+label)
        back()
        game.present(.1)
        check(not cut.tool and rack.models[id-1].visible,"return "+label)
        press(KEY_I)
        game.command("star_"+str(id))
        game.command("filter_3")
        if k>Book.SIZE:game.command("next")
        game.command("row_"+str(id))
        game.command("take")
        check(h.menu=="" and cut.tool==k,"equip from list "+label)
        var tuft:int=[0,0,6,18,20,20,18,18,0][k]
        var reach:=1.08 if k in [cut.SECATEURS,cut.SICKLE] else 1.51
        stand(cut.sites[tuft]+Vector2(0,reach))
        var wood:=w.holding.logs
        var green:=w.holding.green
        game.pad_trigger(5,true)
        if k in [cut.SAW,cut.AXE]:
            game.trim_frame(.28)
            check(w.holding.logs==wood and cut.progress>0.,"partial stroke "+label)
            for i:int in 16:game.trim_frame(.1)
        game.pad_trigger(5,false)
        check(w.holding.cut_dates.has(tuft),"cut "+label)
        check(w.holding.logs==wood+1 if k in [cut.SAW,cut.AXE] else w.holding.green>green,"yield "+label)
        press(KEY_Q)
        check(not cut.tool and game.dragging=="","stow "+label)
        w.restore(clean)
        stand(V.SHED+Vector2(0,1.54))
        press(KEY_I)
    back()
    press(KEY_J)
    check(h.menu=="Almanac","journal key")
    press(KEY_Q)
    check(h.menu=="","Q closes journal")
    press(KEY_G)
    back()
    check(c.kind==c.Kind.WALK,"leave lenses")
    press(KEY_P)
    h.brush=1
    press(KEY_Q)
    check(c.overhead() and not h.brush,"clear brush and stay on map")
    back()
    check(not c.overhead(),"walk from map")
    press(KEY_T)
    press(KEY_Q)
    check(game.clock.confirm and game.clock.testing,"confirm time change")
    back()
    check(not game.clock.confirm and game.clock.testing,"B never commits time")
    game.command("accept")
    game.command("yes")
    game.travel(V.SPAWN)
    w.holding.pigs=0
    w.holding.add_litter(C.PIGS,2)
    var cart:=w.holding.barrow
    cart.pushing=true
    stand(Vector2(10.39,21.86),-PI*.5)
    press(KEY_E)
    game.present(.45*rig.DURATION)
    check(cart.raw==1 and rig.scoop.visible,"transfer one load")
    for i:int in 2:
        var grip:=rig.fork.to_global(Vector3(0,rig.SHAFT_TOP if i else rig.SHAFT_MID,0))
        check(rig.hands[i].distance_to(grip)<.001,"working hand on fork "+str(i))
    var wheel:=cart.location
    c.movement=Vector2.UP
    game.walk_frame(.1)
    check(cart.location==wheel,"barrow parked during scoop")
    game.present(.6*rig.DURATION)
    check(rig.on_fork==0. and not rig.scoop.visible and rig.load_mesh.visible,"fork back in clips")
    stroke()
    check(cart.raw==cart.RAW_MAX,"full barrow")
    # Both approaches to the path between the house and tool shed.
    stand(Vector2(-13.,16.55),-PI*.5)
    go(Vector2(-1.6,16.55),-PI*.5)
    check(w.player.x> -1.8 and cart.raw==2,"fully loaded towards well")
    go(Vector2(-13.,16.55),PI*.5)
    check(w.player.x< -12.8 and cart.raw==2,"fully loaded towards farmhouse")
    press(KEY_Q)
    check(not cart.pushing and cart.raw==2,"park and keep load")
    print("YARD ACCESS ",passed," failed=",failed)
    game.finish(int(failed))
