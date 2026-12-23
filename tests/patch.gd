extends "res://tests/seed.gd"

func compare(down:bool) -> void:
    var e:=InputEventKey.new()
    e.keycode=KEY_X
    e.pressed=down
    send(e)

func hold_for(label:String,n:int) -> void:
    if "--demonstrate" in OS.get_cmdline_user_args():
        cue(label)
        await frames(n)
    else:await photo(label,4)

func _ready() -> void:
    var h:=game.hud
    var t:=game.clock
    var s:=game.state
    var c:=game.cam
    var preview:=game.crops.preview
    var demo:="--demonstrate" in OS.get_cmdline_user_args()
    recording=true
    t.paused=true
    var p:=V.TREE+Vector2(-1.16,3.64)
    aim(p,p+Vector2.UP,-.87)
    await frames(15)
    await take_seed(8)
    await hold_for("orchard",58)
    var saved:=s.snapshot()
    var spot:=h.aim_point
    z(true)
    test(h.growing and h.preview_key==KEY_Z,"hold Z on clear shaded ground")
    if not h.growing:
        game.finish(2)
        return
    var shade:=h.prospect
    print("SHADE ",spot,"  ",shade.location,"  ",shade.roots)
    if not demo:h.growth_time=3.8
    await hold_for("shade",105)
    if not demo:h.growth_time=6.2
    await hold_for("risk",117)
    var small:=preview.plant.scale.y
    test(shade.at_risk(5) and h.seed_stage==5,"late harvest warning on shaded clay")
    compare(true)
    await hold_for("ideal",95)
    test(h.growing and h.preview_key==KEY_X and h.seed_stage==5 and preview.plant.scale.y>small,"X compares same stage with full height")
    compare(false)
    await hold_for("again",48)
    test(h.growing and h.preview_key==KEY_Z and is_equal_approx(preview.plant.scale.y,small),"release X resumes held Z")
    z(false)
    await frames(3)
    test(not h.growing and h.prospect==null and saved==s.snapshot(),"preview leaves no trace")
    if not demo:
        compare(true)
        await frames(2)
        test(h.growing and h.seed_stage==0,"X on its own starts at the seed")
        key(KEY_ESCAPE)
        compare(false)
        test(not h.growing and h.menu=="","Escape leaves forecast cleanly")
        compare(true)
        game.leave_window()
        test(not h.growing,"focus loss cancels X")
        game.return_to_window()
        await frames(5)
    key(KEY_E)
    await frames(5)
    test(s.garden.sites.size()==2 and s.garden.sites[1]==spot,"plant the bean in shade")
    if not demo:
        saved=s.snapshot()
        z(true)
        await frames(4)
        test(h.examining and h.inset and h.prospect.initial_age==0,"inspect seed in place")
        z(false)
        test(saved==s.snapshot(),"existing seed preview does not plant again")
    var sunny:=Vector2(11.,20.)
    aim(sunny,sunny+Vector2.UP,-.89)
    await frames(9)
    if h.packet<0:await take_seed(8)
    test(h.can_sow,"clear sunny ground")
    await hold_for("open",48)
    z(true)
    var bright:=h.prospect
    if not h.growing:
        game.finish(2)
        return
    print("SUN ",h.aim_point,"  ",bright.location,"  ",bright.roots)
    if not demo:h.growth_time=3.8
    await hold_for("sunny",109)
    if not demo:h.growth_time=6.2
    await hold_for("summer",144)
    print("WINDOW ",h.growth_dates())
    test(not bright.at_risk(5) and bright.late[5]<shade.early[5] and preview.plant.scale.y>small,"open ground earlier and taller")
    z(false)
    await frames(2)
    key(KEY_E)
    await frames(3)
    test(s.garden.sites.size()==3,"both beans planted on the same date")
    key(KEY_0)
    key(KEY_T)
    await frames(48)
    c.altitude=9.
    c.focus=Vector2(8.,19.)
    await hold_for("both",55)
    if not demo:
        t.days(90)
        await settle_pin()
        t.days(190)
    else:t.days(280)
    await settle_pin()
    print("REAL ",t.stamp(),"  shaded ",s.garden.progress(1),"%  open ",s.garden.progress(2),"%")
    test(s.garden.stage(2)==5 and s.garden.stage(1)<5 and s.garden.vigour[2]>s.garden.vigour[1],"real summer has different stages and statures")
    await hold_for("july",69)
    var future:=s.snapshot()
    t.seek(0.)
    await settle_pin()
    t.seek(t.end)
    await settle_pin()
    test(future==s.snapshot(),"rewind gives the same soil and crop history")
    key(KEY_T)
    key(KEY_ENTER)
    await frames(52)
    await hold_for("sunbean",70)
    aim(p,p+Vector2.UP,-.87)
    await frames(8)
    await hold_for("shadebean",76)
    if demo:
        await take_seed(8)
        z(true)
        await hold_for("continuing",137)
        z(false)
        cue("end")
    else:
        await take_seed(8)
        saved=s.snapshot()
        z(true)
        await photo("continuing",10)
        test(h.examining and h.prospect.season_end==shade.season_end and h.prospect.at_risk(5),"ageing crop retains original sowing window")
        test(h.examining and h.prospect.initial_age==s.garden.ages[1] and h.seed_stage==s.garden.stage(1),"forecast from current leaves")
        z(false)
        test(s.snapshot()==saved,"current plant unaltered")
        key(KEY_0)
    if not demo:
        game.command("dev")
        key(KEY_P)
        await frames(48)
        game.command("map2")
        c.altitude=14.
        h.pointer=h.size*.5
        await photo("soilmap",9)
        test(h.layer==2 and h.site_valid,"root layer follows the map pointer without a brush")
        await take_seed(8)
        h.pointer=h.size*.5+Vector2(153,91)
        await frames(5)
        compare(true)
        test(h.growing and h.inset and h.preview_key==KEY_X,"ideal comparison in Ponder")
        await photo("mapideal",20)
        compare(false)
        await frames(3)
        test(not h.growing and h.specimen_view.current<0,"clear the map preview")
    print("CHECK ",count," patch checks")
    game.finish(2 if failed else 0)
