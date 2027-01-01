extends "res://tests/edges.gd"
## Hold a physical trigger through a completed cut. One release and a fresh
## press must be needed for every new branch. The display advances in fixed
## steps independently of the farm clock, including during still captures.
const Stool:=preload("res://sim/pollard.gd")
const BED:=Vector2(16,15)
var timber_notes:Array[String]=[]

func log_timber(id:String)->void:
    timber_notes.append(id)

func cut_frames(steps:int)->void:
    for k:int in steps:
        game.trim_frame(.05)
        game.present(.05)

func photograph(tag:String,offset:Vector3,focus:Vector3)->void:
    var folder:=OS.get_environment("MOSSBECK_SHOTS")
    if folder.is_empty() or DisplayServer.get_name()=="headless":return
    var eye:=game.cam
    var pose:=eye.global_transform
    var lens:=eye.fov
    var overlay:=game.hud.visible
    game.hud.hide()
    eye.fov=53.
    var centre:=V.point(BED)
    eye.global_position=centre+offset
    eye.look_at(centre+focus,Vector3.UP)
    for frame:int in 6:await process_frame
    var image:=root.get_texture().get_image()
    check(image.save_png(folder.path_join(tag+".png"))==OK,"photograph "+tag)
    eye.global_transform=pose
    eye.fov=lens
    game.hud.visible=overlay

func landed(kind:String)->void:
    var fx:=game.trimmer.timber
    # Permit the pieces to settle without advancing simulated minutes.
    for j:int in 120:
        if fx.falls.is_empty() and timber_notes.size()>=4:break
        fx.sync(game.state,game.trimmer.cutting,.05)
    var want:Array[String]=[kind+("_snap" if kind=="limb" else "_crack"),kind+"_rush",kind+"_land","twig_settle"]
    print("Timber ",kind," ",timber_notes)
    check(timber_notes==want,kind+" break, rush, impact, settle in order")
    check(fx.falls.is_empty(),kind+" falling bodies retire")

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files("user://qa/pollards-"+str(Time.get_ticks_usec()))
    game.front_open()
    game.command("quick")
    var w:=game.state
    var c:=game.trimmer.cutting
    var fx:=game.trimmer.timber
    fx.cue.connect(log_timber)
    w.minute=170*DAY+730
    var born:=w.minute
    var green:=w.holding.green
    var logs:=w.holding.logs
    var planted:=w.garden.plant(w.garden.ids["hazel"],BED,5,born)
    check(planted,"plant a mature hazel for the cutting lesson")
    if not planted:
        game.finish(1)
        return
    equip(c.SAW)
    stand(BED+Vector2(0,1.56),0.,-.17)
    game.cam.first=false
    cut_frames(3)
    var click:=InputEventMouseButton.new()
    game.activation_frame=-1
    for button:MouseButton in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
        click.button_index=button
        click.pressed=true
        game._unhandled_input(click)
        cut_frames(3)
        check(c.progress>0. and c.vertical==(button==MOUSE_BUTTON_RIGHT),"mouse direction "+str(button))
        click.pressed=false
        game._unhandled_input(click)
        check(c.progress==0. and game.dragging=="","mouse release")
    var before:=w.snapshot()
    var side:=Vector3(4.13,2.16,2.78)
    var back:=Vector3(-2.47,2.21,-4.97)
    var focus:=Vector3(0,1.52,.5)
    await photograph("hazel-standing",back,focus)
    game.pad_trigger(4,true)
    cut_frames(7)
    check(c.vertical and c.progress>0. and c.progress<1. and c.target==BED,"LT starts a vertical cut")
    game.pad_trigger(4,false)
    cut_frames(1)
    check(c.progress==0. and w.holding.pollards.dates.is_empty(),"release cancels partial cut")
    check(w.holding.green==green and fx.falls.is_empty() and timber_notes.is_empty(),"interruption has no yield or impact")
    var cut_ids:Array[int]=[]
    for j:int in Stool.COUNT:
        timber_notes.clear()
        game.pad_trigger(4,true)
        cut_frames(1)
        var arm:=c.limb
        check(arm>=0 and not cut_ids.has(arm),"new limb selected "+str(j+1))
        if arm<0:
            game.finish(1)
            return
        cut_ids.append(arm)
        cut_frames(14)
        check(w.holding.green==green+j,"no early yield")
        if j==0:await photograph("hazel-vertical",side,focus)
        cut_frames(1)
        check(w.holding.green==green+j+1 and w.holding.logs==logs,"one green, no trunk yield")
        check(w.holding.pollards.fraction(BED,born,arm,w.minute)==0.,"only the selected limb resets")
        check(fx.falls.size()==1,"one live falling limb")
        cut_frames(7)
        if j==0:await photograph("hazel-breaking",side,focus)
        cut_frames(23)
        check(w.holding.green==green+j+1 and w.garden.stage(1)==5,"holding LT cannot cut a second limb")
        game.pad_trigger(4,false)
        cut_frames(1)
        landed("limb")
    timber_notes.clear()
    game.pad_trigger(4,true)
    cut_frames(20)
    game.pad_trigger(4,false)
    cut_frames(1)
    check(w.holding.green==green+4 and w.holding.logs==logs and timber_notes.is_empty(),"bare crown cannot pay twice")
    check(w.holding.pollards.next_limb(BED,born,w.minute,Vector2.DOWN)==-1,"no fifth branch")
    await photograph("hazel-pollard",side,focus)
    var pruned:=w.snapshot()
    check(game.files.valid_world(pruned) and game.save_present("one"),"write a valid pollard to an isolated slot")
    var raw:Dictionary=bytes_to_var(pruned)
    if raw.has("pollards"):
        var bad:Dictionary=raw.pollards
        bad[BED]=PackedInt64Array([born,born+1,-1,-1,-1])
        check(not game.files.valid_world(var_to_bytes(raw)),"reject a cut dated in the future")
    w.restore(before)
    check(w.holding.pollards.dates.is_empty() and w.holding.green==green,"rewind restores an intact crown")
    w.restore(pruned)
    var stool:=w.holding.pollards
    w.minute=born+90*DAY
    check(is_equal_approx(stool.fraction(BED,born,0,w.minute),.5),"half-length shoots after ninety days")
    check(stool.next_limb(BED,born,w.minute,Vector2.DOWN)<0,"no harvest from partial shoots")
    check(stool.fraction(BED,born+1,0,w.minute)==1.,"a replacement plant inherits no cut dates")
    w.minute=born+180*DAY
    check(stool.next_limb(BED,born,w.minute,Vector2.DOWN)>=0,"full crown after 180 days")
    cut_frames(1)
    await photograph("hazel-regrown",back,focus)
    game.files.scan()
    check(game.load_present("one"),"read pollard from disk")
    check(w.minute==born and w.holding.green==green+4 and w.holding.pollards.next_limb(BED,born,w.minute,Vector2.DOWN)<0,"reload restores the clipped crown and harvest")
    w.restore(before)
    equip(c.SAW)
    stand(BED+Vector2(0,1.56),0.,-.17)
    game.cam.first=false
    cut_frames(2)
    timber_notes.clear()
    game.pad_trigger(5,true)
    cut_frames(15)
    check(not c.vertical and c.progress>0. and w.holding.logs==logs,"RT horizontal cut needs a complete hold")
    await photograph("hazel-horizontal",side,focus)
    cut_frames(7)
    check(w.holding.logs==logs+1 and w.garden.stage(1)==1,"cut the trunk and leave the stool")
    check(fx.falls.size()==1,"one falling trunk")
    cut_frames(15)
    if not fx.falls.is_empty():
        var falling:=fx.falls[0]
        print("Trunk at ",falling.clock," tilt ",falling.tilt," contact ",falling.landed)
        check(falling.tilt>.52 and (falling.landed<0. or falling.landed>.68),"bole tips before any ground strike")
    await photograph("hazel-trunk",Vector3(5.66,2.31,1.25),Vector3(0,1.29,-.28))
    game.pad_trigger(5,false)
    cut_frames(1)
    landed("trunk")
    w.restore(pruned)
    equip(c.AXE)
    stand(BED+Vector2(0,1.56),0.,-.17)
    game.cam.first=false
    cut_frames(2)
    timber_notes.clear()
    game.pad_trigger(5,true)
    cut_frames(26)
    check(w.holding.logs==logs and c.progress>0.,"axe needs the third chop")
    cut_frames(9)
    game.pad_trigger(5,false)
    cut_frames(1)
    check(w.holding.logs==logs+1 and w.holding.green==green+4 and not w.holding.pollards.dates.has(BED),"axe clears obsolete limb dates without extra greens")
    landed("trunk")
    if DisplayServer.get_name()!="headless":
        for id:String in game.sound.TIMBER_DB:
            check(game.sound.players.has(id),"playback "+id)
        game.sound.silence_timber()
        check(game.sound.timber_active.is_empty() and game.sound.timber_duck==0.,"close sound tail")
    print("POLLARDS ",passed," failed=",failed)
    game.finish(int(failed))
