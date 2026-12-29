extends "res://tests/controls.gd"
const I:=W.Ings

func view(label:String)->void:
    game.present(.033)
    var path:=OS.get_environment("MOSSBECK_SHOTS")
    if path!="" and DisplayServer.get_name()!="headless":
        game.hud.queue_redraw()
        for i:int in 5:await process_frame
        root.get_texture().get_image().save_png(path.path_join(label+".png"))
func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files(OS.get_user_data_dir().path_join("test-farms/nursery-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("story")
    game.command("story_skip")
    var s:=game.state
    var c:=game.cam
    var h:=game.hud
    var g:=s.garden
    var f:=g.flora
    var shoulder:=JOY_BUTTON_LEFT_SHOULDER
    game.pad_button(shoulder,true)
    check(c.kind==c.Kind.LENS,"L1 holds goggles")
    game.pad_button(JOY_BUTTON_DPAD_LEFT,true)
    game.pad_button(JOY_BUTTON_DPAD_LEFT,false)
    check(c.optic==c.DIAL[8] and game.pending_wheel<0,"Previous lens without wheel")
    game.pad_button(JOY_BUTTON_DPAD_RIGHT,true)
    game.pad_button(JOY_BUTTON_DPAD_RIGHT,false)
    check(c.optic==c.DIAL[0],"Next lens wraps")
    game.pad_button(shoulder,false)
    check(c.kind==c.Kind.WALK,"Release lowers")
    game.glass_at=-1000
    for j:int in 2:
        game.pad_button(shoulder,true)
        game.pad_button(shoulder,false)
    check(c.kind==c.Kind.LENS and game.glass_locked,"Double tap locks")
    game.pad_button(shoulder,true)
    game.pad_button(shoulder,false)
    check(c.kind==c.Kind.WALK,"Tap releases lock")
    game.glass_closed=-1000
    game.travel(Vector2(2.4,23.4))
    game.action(KEY_G)
    for frame:int in 28:game.present(.035)
    aim(V.point(Vector2(2.4,21.1),.35))
    h.reader.weight=INF
    h.reader.key=-1
    h.reader.consider(c,V.point(Vector2(2.4,21.1)),.7,.22,88,null)
    check(h.reader.key<0,"Fence hides plant")
    game.action(KEY_G)
    var wild:=f.WILD[0]
    game.travel(wild+Vector2(0,2.3))
    game.action(KEY_G)
    for j:int in 32:game.present(.035)
    aim(V.point(wild,.35))
    print("Aiming ",wild," saw ",h.reader.heading," view ",c.position," ",c.rotation)
    check(h.reader.species==4 and h.reader.parts.size()>0,"Wildflower highlighted")
    await view("highlight")
    var click:=InputEventMouseButton.new()
    click.button_index=MOUSE_BUTTON_LEFT
    click.pressed=true
    game._unhandled_input(click)
    click.pressed=false
    game._unhandled_input(click)
    check(h.reader.recorded and f.found&1 and c.optic==c.DIAL[0],"Left click analyses without cycling")
    await view("daisy")
    press(KEY_SHIFT)
    check(c.optic==c.DIAL[1],"Shift advances one lens")
    game.action(KEY_G)
    var crop:=g.sites[1]
    game.travel(crop+Vector2(0.,2.5))
    game.pad_button(shoulder,true)
    for j:int in 27:game.present(.033)
    aim(game.crops.models[0].position+Vector3.UP*game.crops.models[0].scale.y*.48)
    check(h.reader.key==1,"Target specific garden plant "+h.reader.heading)
    game.pad_button(JOY_BUTTON_A,true)
    game.pad_button(JOY_BUTTON_A,false)
    check(h.reader.recorded and not c.feet.airborne,"Controller analysis replaces jump")
    await view("analysis")
    for optic:int in c.DIAL:
        c.optic=optic
        game.present(.03)
        check(h.reader.key==1 and h.reader.observation!="","Reading for "+c.OPTICS[optic])
    game.pad_button(shoulder,false)
    game.travel(Vector2(-10.,3.))
    c.first=true
    for frame:int in 22:game.present(.04)
    game.action(KEY_K)
    game.command("nursery")
    check(h.bed_book and h.menu=="Plants","Plant book has Beds")
    await view("nursery")
    var first:=Vector2.INF
    for k:int in 4:
        if h.menu!="Plants":
            game.action(KEY_K)
            game.command("nursery")
        game.command("nursery_"+str(k))
        game.command("nursery_take")
        check(h.bed_hand==k and h.menu=="","Picked "+f.NAMES[k])
        var open:=false
        for z:int in range(14,-20,-2):
            if open:break
            for x:int in range(-18,20,2):
                var at:=Vector2(x,z)
                if not game.grove.can_walk(at):continue
                game.travel(at)
                c.pitch=-.51
                game.present(.033)
                if h.bed_problem=="":
                    open=true
                    break
        check(open,"Clear placement for "+f.NAMES[k]+" "+str(h.bed_centre))
        if k==0:await view("bed-preview")
        press(KEY_E)
        check(f.rows.size()==k+1,"Placed "+f.NAMES[k])
        if f.rows.size()!=k+1:break
        var p:Vector2=f.rows[k][0]
        if k==0:first=p
        if k==1:
            check(not g.allowed(8,p),"Keep food out of tyre")
        game.present(.03)
        aim(V.point(p,.25))
        await view("bed"+str(k))
    if f.rows.size()==4:
        var plant:=s.grow(8,first,4,true)
        game.present(.033)
        check(plant and f.lift(first,s.minute)>.3 and game.crops.models[-1].position.y>V.point(first).y+.22,"Bean seated in raised soil")
        check(f.factor(first,s.minute,true,false)<1. and f.factor(first,s.minute,false,true)>1.,"Crown exposure trades dry for wet")
        var tyre:Vector2=f.rows[1][0]
        f.rows.append([tyre,5,s.minute])
        var mound:Vector2=f.rows[3][0]
        check(f.lift(mound,s.minute+1000*1440)<f.lift(mound,s.minute),"Log bed settles")
        for k:int in 12:
            check(game.bedding.asset(k+4,true).get_surface_count()==1 and game.bedding.asset(k+4,false)!=game.bedding.asset(k+4,true),"Leaf and flower "+str(k))
        check(game.save_present("resume"),"Save beds")
        var original:=s.snapshot()
        f.rows.clear()
        s.restore(original)
        check(s.garden.flora.rows.size()==5 and s.snapshot()==original,"Reversible bed data")
        game.files.scan()
        check(game.load_present("resume") and s.garden.flora.rows.size()==5 and s.garden.flora.found&1,"Reload species and bed discoveries")
    print("NURSERY ",passed," failed=",failed)
    game.finish(int(failed))

func aim(p:Vector3)->void:
    for i:int in 5:
        var d:=p-game.cam.position
        game.cam.yaw=atan2(-d.x,-d.z)
        game.cam.pitch=atan2(d.y,Vector2(d.x,d.z).length())
        game.present(.04)
