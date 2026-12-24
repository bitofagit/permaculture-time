extends "res://tests/optics.gd"
const G:=preload("res://sim/garden.gd")

func view(p:Vector2,yaw:float,pitch:float,first:bool=true) -> void:
    game.travel(p)
    game.cam.first=first
    game.cam.yaw=yaw
    game.cam.pitch=pitch

func snap(label:String,hold:int=15) -> void:
    if "--demonstrate" in OS.get_cmdline_user_args():
        await frames(hold)
    else:await photo(label,5)

func _ready() -> void:
    var c:=game.cam
    var g:=game.state.garden
    var h:=game.hud
    game.clock.paused=true
    game.state.minute=480
    if "--atlas" in OS.get_cmdline_user_args():
        await frames(8)
        key(KEY_K)
        await frames(5)
        for k:int in h.ORDER:
            if not h.hits.has("crop_"+str(k)):
                click("next")
                await frames(3)
            click("crop_"+str(k))
            await photo("atlas%02d"%k,5)
            test(h.selected==k and h.specimen_view.plant!=null and h.specimen_view.current==k,"loaded "+G.cards[k].id)
        print("CHECK ",count," previews")
        game.finish(2 if failed else 0)
        return
    view(V.TREE+Vector2(-1.16,3.64),0.,-.73)
    await frames(20)
    await snap("startbed",33)
    key(KEY_K)
    await frames(9)
    test(h.menu=="Plants" and h.hits.has("carry"),"K opens the plant book")
    await snap("book",70)
    click("journal")
    await snap("todo",92)
    click("crop_8")
    await frames(5)
    click("carry")
    await frames(8)
    test(h.menu=="" and h.packet==8 and h.can_sow,"take broad bean by mouse")
    await snap("bean_target",37)
    key(KEY_E)
    await frames(5)
    test(g.sites.size()==2 and g.kinds[1]==8,"first start planted")
    await snap("bean",38)
    game.test_move=Vector2.RIGHT
    await frames(17)
    game.test_move=Vector2.ZERO
    await frames(4)
    key(KEY_K)
    await frames(3)
    click("crop_12")
    await snap("daikon",45)
    key(KEY_E)
    await frames(6)
    await snap("second",19)
    key(KEY_E)
    await frames(7)
    print("PLANTS ",g.sites," player ",game.state.player," aim ",c.aim)
    test(g.sites.size()==3 and g.stage(1)==0 and g.stage(2)==0 and g.guild[0]<0,"seeds start underground")
    key(KEY_T)
    # Both shoots need time to emerge in the apple tree’s shade.
    game.clock.days(212)
    for n:int in 90:
        await frames(1)
        if not game.clock.waiting:break
    key(KEY_T)
    key(KEY_ENTER)
    await frames(48)
    test(g.sites.size()==3 and g.guild[0]==0,"two companions join the established apple")
    await snap("trinity",66)
    key(KEY_K)
    await frames(3)
    click("journal")
    await snap("journal",75)
    key(KEY_ESCAPE)
    key(KEY_0)
    view(V.TREE+Vector2(0,3.5),0.,-.34)
    await frames(7)
    test(h.crop_focus==0,"target the apple")
    key(KEY_E)
    await snap("basket",57)
    test(g.basket[0]==27,"27 apples harvested")
    key(KEY_K)
    await frames(4)
    click("crop_0")
    await snap("apple",48)
    key(KEY_ESCAPE)
    view(g.sites[1]+Vector2(0,1.68),0.,-.78)
    key(KEY_G)
    key(KEY_9)
    c.pitch=-.94
    await frames(32)
    print("LENS ",c.aim," ",c.sample_hit," ",h.crop_focus)
    test(c.sample_hit and h.crop_focus==1,"goggles inspect a player-grown plant")
    await snap("inspect",40)
    key(KEY_G)
    await frames(20)
    game.command("mode1")
    key(KEY_P)
    c.focus=Vector2(0.,13.)
    c.altitude=14.
    await frames(46)
    key(KEY_T)
    await frames(4)
    key(KEY_K)
    await frames(3)
    click("next")
    await frames(3)
    click("crop_27")
    await frames(3)
    for k:int in 4:
        click("stage")
        await frames(2)
    await snap("corn",33)
    click("carry")
    await frames(4)
    test(h.brush==G.job(27,5),"creative stage brush")
    var pick:=h.size*.5
    mouse(pick,true)
    mouse(pick,false)
    await frames(4)
    test(game.state.orders.size()==1,"queue a planting by mouse")
    await snap("planbed",28)
    game.clock.rate=game.clock.RATES.size()-1
    key(KEY_SPACE)
    await frames(28)
    key(KEY_SPACE)
    test(g.sites.size()==4 and g.stage(3)==5 and game.state.finished==1,"worker plant in trial")
    await snap("planned",25)
    key(KEY_BACKSPACE)
    await frames(4)
    key(KEY_T)
    key(KEY_ENTER)
    await frames(4)
    test(g.sites.size()==3 and g.basket[0]==27 and game.crops.models.size()==2,"discard trial restores harvest and visuals")
    key(KEY_0)
    key(KEY_P)
    await frames(39)
    # A staged collection of mature plants for inspecting silhouettes in Creative.
    var offsets:Array[float]=[0.,-1.16,1.20]
    for kind:int in [27,28,29,30,7,5]:
        var n:=g.sites.size()-3
        var p:=Vector2(-3.5+offsets[n%3],7.+3.*floori(n/3.))
        test(game.state.grow(kind,p,5,true),"place "+G.cards[kind].title)
    test(g.sites.size()==9 and g.guild[3]==2 and g.guild[6]==3,"Three Sisters and Berry Thicket are both active")
    game.changed=true
    h.clean=true
    view(Vector2(-2.2,13.1),.29,-.19)
    await frames(12)
    if "--demonstrate" in OS.get_cmdline_user_args():
        for frame:int in 104:
            c.yaw=lerpf(.29,.04,smoothstep(0.,100.,frame))
            c.pitch=lerpf(-.19,-.10,smoothstep(0.,100.,frame))
            await frames(1)
    else:await snap("foodgarden")
    print("CHECK ",count," garden checks")
    game.finish(2 if failed else 0)

# Only this fixed camera route ignores live pointer motion from the desktop.
func _input(event:InputEvent) -> void:
    if event is InputEventMouseMotion:get_viewport().set_input_as_handled()
