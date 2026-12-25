extends "res://tests/weather.gd"

func _ready() -> void:
    recording=true
    demo="--demonstrate" in OS.get_cmdline_user_args()
    var g:=game.grove
    var c:=game.cam
    var s:=game.state
    var stand:=game.land.ashes
    var on_hills:=0
    for i:int in stand.instance_count:
        var at:=stand.get_instance_transform(i).origin
        if maxf(absf(at.x),absf(at.z))>V.HALF:on_hills+=1
    test(on_hills>=35 and on_hills==stand.instance_count,"all ash groups outside playable ground")
    test(g.trees.size()==52 and g.solids.size()==52,"two new climbable evergreens")
    var patch:=preload("res://sim/patch.gd").new()
    var original:=g.trees.duplicate()
    for p:Vector2 in V.FIRS:original.erase(p)
    patch.trees(original)
    for p:Vector2 in V.FIRS:
        var lee:=V.cell(p+Vector2(-1,1))
        test(g.trees.has(p) and not g.clear_position(p) and absf(p.x-V.path(p.y))>3.,"solid fir clear of lane "+str(p))
        test(s.water.patch.wind[lee]<patch.wind[lee] and s.water.patch.sun[lee]<patch.sun[lee],"fir adds shade and wind shelter")
    var spot:=Vector2(13.1,-15.95)
    var look:=Vector2(11.,-7.)
    game.hud.clean=true
    day_at(10,769)
    aim(spot,look,.273)
    c.free_pointer=true
    await scene_at("pair",83,20)
    key(KEY_B)
    c.lift=1.
    c.focus=Vector2(-8,-22)
    c.altitude=41.
    c.angle=.096
    c.yaw=.185
    await scene_at("copper_ash",92,40)
    test(game.weather.tints.x>.9,"October colour")
    day_at(94,810)
    await scene_at("white_ash",86,20)
    test(s.air().growth.x==0. and game.weather.cover>.85,"winter without leaves")
    aim(spot,look,.273)
    c.free_pointer=true
    c.lift=0.
    await scene_at("snow_boughs",95,35)
    day_at(121,760)
    await scene_at("green_boughs",80,35)
    day_at(210,755)
    await scene_at("spring_tips",78,24)
    day_at(270,872)
    await scene_at("summer_pair",74,24)
    key(KEY_B)
    c.lift=1.
    c.focus=Vector2(-8,-22)
    c.altitude=41.
    c.angle=.096
    c.yaw=.185
    await scene_at("summer_ash",92,40)
    test(s.air().growth.x==1. and game.weather.tints==Vector4.ZERO,"green summer crowns")
    if demo:cue("end")
    else:
        aim(V.SPAWN,Vector2(2,10),-.125)
        c.free_pointer=true
        await photo("summer_gate",47)
        for p:Vector2 in V.FIRS:
            aim(p+Vector2(0.,1.54),p,.1,false)
            c.free_pointer=true
            await frames(15)
            test(c.near_tree(s,g)==p,"climb approach "+str(p))
            key(KEY_SPACE)
            await photo("grip"+str(int(p.x)),62)
            await photo("perch"+str(int(p.x)),68)
            test(c.clamber==1. and s.observer==2,"fir lookout")
            key(KEY_SPACE)
            await frames(127)
            test(c.on_field() and not game.climbing_rig.stem.visible,"return to pasture")
    print("CHECK ",count," woodland checks")
    game.finish(2 if failed else 0)
