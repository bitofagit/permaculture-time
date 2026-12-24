extends "res://tests/weather.gd"

func _ready() -> void:
    recording=true
    demo="--demonstrate" in OS.get_cmdline_user_args()
    var c:=game.cam
    var s:=game.state
    var rig:=game.climbing_rig
    var tree:=V.FIRS[0]
    day_at(10,765)
    aim(tree+Vector2(0.,1.52),tree,.035,false)
    c.free_pointer=true
    await scene_at("age_label",75,23)
    test(game.hud.climb_hint.contains(s.tree_label(tree)),"tree name and starting age in climb prompt")
    key(KEY_SPACE)
    await scene_at("reach_branch",97,68)
    await scene_at("brace",88,68)
    test(c.clamber==1. and rig.body.visible and not game.farmer.arms[0].visible,"grip persists when ascent ends")
    # Check world-space contact, independent of growth or angle of approach.
    for i:int in 2:
        var side:=i*2.-1.
        var glove:=rig.fork.to_local(rig.hands[i].global_position)
        var toe:=rig.fork.to_local(rig.boots[i].global_position)
        test(glove.distance_to(Vector3(side*.14,1.49-.26*i,.094))<.04,"glove on fork "+str(i))
        test(toe.distance_to(Vector3(side*.19,.095+.29*i,.18))<.13,"boot on fork "+str(i))
    var grip:=rig.hands[1].global_position
    var eye:=c.position
    for i:int in 54:
        c.yaw=.95*smoothstep(0.,53.,i)
        await frames(1)
    await scene_at("side_grip",70,4)
    test(c.position.distance_to(eye)>1. and grip.distance_to(rig.hands[1].global_position)<.01,"orbit without moving grip")
    key(KEY_G)
    c.free_pointer=true
    await scene_at("branch_lens",92,30)
    test(c.lens>.94 and not game.farmer.visible and s.observer==2,"goggles at the fork")
    key(KEY_SPACE)
    test(c.kind==c.Kind.WALK and not c.climbing,"Space stows goggles on descent")
    await scene_at("down_branch",130,129)
    test(c.on_field() and not rig.stem.visible and not rig.body.visible and game.farmer.arms[0].visible,"restore walking limbs on descent")
    await scene_at("back_down",45,4)
    if demo:cue("end")
    else:
        # Recheck a different azimuth on the old apple, in first person.
        aim(V.TREE+Vector2(1.52,0.),V.TREE,.02,true)
        c.free_pointer=true
        key(KEY_SPACE)
        await photo("apple_eyes",135)
        test(c.clamber==1. and c.first and not game.farmer.visible,"first-person lookout")
        key(KEY_V)
        await photo("apple_hang",10)
        test(game.farmer.visible and rig.body.visible and c.climbing,"switch to third person while hanging")
        var initial:=rig.fork.global_position
        key(KEY_T)
        await frames(48)
        game.clock.days(365)
        await settle_pin()
        test(rig.fork.global_position.y>initial.y,"time preview follows a growing fork")
        key(KEY_BACKSPACE)
        await settle_pin()
        test(initial.distance_to(rig.fork.global_position)<.01,"time rewind restores fork")
    print("CHECK ",count," branch checks")
    game.finish(2 if failed else 0)
