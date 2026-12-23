extends "res://tests/pin.gd"

func pause_for(label:String,n:int) -> void:
    if "--demonstrate" in OS.get_cmdline_user_args():
        cue(label)
        await frames(n)
    else:await photo(label,5)

func _ready() -> void:
    var h:=game.hud
    var t:=game.clock
    var s:=game.state
    var v:=h.specimen_view
    var demo:="--demonstrate" in OS.get_cmdline_user_args()
    recording=true
    pointer_layer=Control.new()
    pointer_layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
    h.add_child(pointer_layer)
    pointer_layer.draw.connect(draw_pointer)
    pointer_layer.visible=false
    t.paused=true
    var p:=Vector2(11.,20.)
    aim(p,p+Vector2.UP,-.89)
    await frames(9)
    var old:=s.snapshot()
    key(KEY_K)
    await frames(6)
    h.pointer=h.size*.5
    await pause_for("plantbook",34)
    if demo:
        pointer_layer.visible=true
        await point_click("study",16)
        pointer_layer.visible=false
    else:click("study")
    await pause_for("study",80)
    test(h.study and v.current==8 and v.plant.has_node("DisplayPods") and v.plant.has_node("DisplayFlowers"),"separate petals and pod groups")
    var centre:=h.hits["specimen"].get_center()
    for i:int in range(1,6):
        if demo:
            pointer_layer.visible=true
            await point_click("age"+str(i),14)
            pointer_layer.visible=false
        else:click("age"+str(i))
        await pause_for("stage"+str(i),56)
        test(h.study_age==i,"select stage "+str(i))
        var pods:=v.plant.get_node("DisplayPods") as Node3D
        var bloom:=v.plant.get_node("DisplayFlowers") as Node3D
        test(pods.visible==(i>=4) and bloom.visible==(i>=3),"correct reproductive organs "+str(i))
    var yaw:=v.pivot.rotation.y
    drag(centre,Vector2(83,-21))
    test(not v.spinning and absf(yaw-v.pivot.rotation.y)>.4,"drag to turn")
    scroll_map(0,-4.)
    await pause_for("details",34)
    test(v.magnification>1. and h.study,"Magic Mouse zoom")
    click("closer")
    click("closer")
    key(KEY_SPACE)
    await pause_for("pods",86)
    click("fit")
    test(v.spinning and v.magnification==1.,"reset and resume automatic turn")
    key(KEY_ESCAPE)
    await frames(4)
    test(not h.study and h.menu=="Plants" and v.current==8,"return to plant book")
    for k:int in [18,25,12,0,24,27]:
        if demo and k not in [18,25]:continue
        game.plant_command("crop_"+str(k))
        await frames(4)
        click("study")
        await pause_for("study"+str(k),65)
        test(h.study and v.current==k and h.study_age==5,"study "+h.G.cards[k].title)
        click("book_back")
        await frames(3)
    key(KEY_ESCAPE)
    await frames(3)
    test(h.menu=="" and s.snapshot()==old,"inspection leaves the farm untouched")
    if demo:cue("plant")
    key(KEY_K)
    await frames(3)
    game.plant_command("crop_8")
    await frames(3)
    click("carry")
    await frames(6)
    key(KEY_E)
    await frames(3)
    test(s.garden.sites.size()==2 and s.garden.kinds[1]==8,"sow broad bean by hand")
    key(KEY_T)
    await frames(46)
    key(KEY_0)
    game.cam.altitude=6.3
    t.days(5)
    await settle_pin()
    test(s.garden.stage(1)==0 and not game.crops.models[0].visible,"on day 5 only the seed is visible")
    await pause_for("day5",49)
    t.days(45)
    await settle_pin()
    test(s.garden.stage(1)==1,"young shoot by mid-November on sunny soil")
    await pause_for("month",50)
    t.days(155)
    await settle_pin()
    test(s.garden.stage(1) in [2,3],"foliage or flowers in April")
    await pause_for("spring",41)
    t.days(105)
    await settle_pin()
    print("FARM ",t.stamp()," • ",s.garden.stage(1)," • ",s.garden.progress(1))
    test(s.garden.stage(1)==5,"harvest by early August on sunny soil")
    if demo:cue("summer")
    key(KEY_T)
    key(KEY_ENTER)
    key(KEY_0)
    await frames(52)
    game.hud.clean=true
    await pause_for("realbean",66)
    if demo:cue("end")
    print("CHECK ",count," botanical study checks")
    game.finish(2 if failed else 0)
