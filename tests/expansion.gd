extends "res://tests/controls.gd"
const G:=preload("res://sim/garden.gd")
const H:=preload("res://sim/holding.gd")
const J:=preload("res://render_3d/joinery.gd")
func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.captured=true
    game.skip_exit_save=true
    game.away=false
    var legacy:=OS.get_environment("MOSSBECK_PREVIOUS")
    if legacy:
        game.start_files(legacy)
        check(game.load_present("one") and game.state.holding.scans.is_empty() and not game.state.holding.pond,"0.2.29 farm upgrade")
        game.state.restore(W.new().snapshot())
        game.hud.menu=""
    game.start_files("user://qa/valley-"+str(Time.get_ticks_usec()))
    var h:=game.hud
    var w:=game.state
    var f:=w.water
    var g:=w.garden
    var yard:=w.holding
    var c:=game.cam
    var original:=w.snapshot()
    check(H.valid(yard.pack()),"valid starting ledger")
    for key:int in game.WHEELS:
        game.pad_button(key,true)
        game.wheel_frame(.32,Vector2.ZERO)
        check(h.dial==game.WHEELS.find(key),"wheel "+str(key))
        game.pad_button(key,false)
        check(h.dial==-1 and h.menu=="","centre cancels")
    game.pad_button(JOY_BUTTON_DPAD_UP,true)
    game.wheel_frame(.35,Vector2.UP)
    game.pad_button(JOY_BUTTON_DPAD_UP,false)
    game.wheel_frame(.01,Vector2.ZERO)
    check(c.kind==c.Kind.LENS,"release to raise lens")
    c.sample_hit=true
    c.aim=H.WALL
    game.pad_button(JOY_BUTTON_RIGHT_STICK,true)
    check(not h.scan_tick(.8),"hold before scan")
    c.aim.x+=2.
    check(not h.scan_tick(.8),"change patch resets progress")
    check(h.scan_tick(1.) and not h.scan_tick(2.),"repeat quiet")
    game.pad_button(JOY_BUTTON_RIGHT_STICK,false)
    for j:int in 9:
        game.action((KEY_1+j) as Key)
        check(c.optic==c.DIAL[j],"optic "+str(j))
        h.scan_down=true
        h.scan_tick(1.6)
        h.scan_down=false
        h.scan_tick(.01)
    check(yard.scans.size()==9,"one entry per lens per patch")
    game.action(KEY_G)
    game.yard_open(1)
    for key:String in ["hens","pigs","ducks","automatic","dog","dog","mill","pond","wall"]:game.household("farm_"+key)
    game.household("front_back")
    check(yard.herd and yard.hens==0 and yard.pigs==0 and yard.duck_auto,"runs and Bracken")
    check(yard.pond and yard.wall and yard.wheel,"refuges and wheel")
    var cell:=V.cell(Vector2(10,10))
    yard.centre=cell
    yard.cover=H.TUNNEL
    var rain:=PackedInt32Array()
    rain.resize(V.COUNT)
    rain.fill(5)
    yard.intercept(rain,5)
    var volume:=0
    for ml:int in rain:volume+=ml
    check(volume==5*V.COUNT and rain[cell]==0 and rain[cell+2]>5,"odd runoff conservation")
    check(yard.generate(399999,1,30)==0 and yard.generate(1,2,30)==1 and yard.generate(700000,3,0)==0 and yard.remainder_ml==0,"only delivered energy credited")
    var t:=213*1440+710
    var impact:=g.local_effect(H.WALL,"winter_cabbage",2,t,f,15.,0)
    check(impact<0. and impact>g.local_effect(H.WALL+Vector2.RIGHT*9,"winter_cabbage",2,t,f,15.,0),"lizard pressure near warm wall")
    check(g.local_effect(H.WALL,"winter_cabbage",4,t,f,15.,0)==0.,"no continuing flea beetle penalty on established cabbage")
    check(not yard.basking(t,6.) and not yard.basking(t+720,18.),"warm days only")
    check(g.local_effect(H.WALL,"winter_cabbage",2,t,f,15.,1)>impact,"scent benefit capped")
    check(g.local_effect(H.POOL,"lettuce",2,t+720,f,14.,0)>g.local_effect(H.POOL,"lettuce",2,t,f,14.,0),"frogs at night")
    var before:=yard.slugs
    w.chores(w.minute,1440)
    check(yard.slugs<before and yard.litter==4 and yard.last_scratched>=0 and yard.last_rooted>=0,"duck lane and dawn disturbance")
    check(game.files.valid_world(w.snapshot()),"valid expanded save")
    check(game.save_present("one"),"write journal & yard")
    w.restore(original)
    check(w.holding.scans.is_empty() and not w.holding.wall,"rewind ledger")
    game.files.scan()
    check(game.load_present("one") and w.holding.scans.size()==9 and w.holding.herd and w.holding.wall,"read journal and yard")
    var saved:=w.snapshot()
    var tl:=game.clock
    tl.begin()
    tl.days(30)
    var counter:=0
    while tl.waiting and counter<2500:
        tl.seek_step()
        counter+=1
    var future:=w.snapshot()
    check(not tl.waiting and w.water.balance_error()==0 and w.holding.hen_days>=30,"30 days of livestock, runoff and water")
    tl.seek(0.)
    while tl.waiting and counter<3000:
        tl.seek_step()
        counter+=1
    check(not tl.waiting and saved==w.snapshot(),"rewind across feed, ducks and pigs")
    tl.days(30)
    while tl.waiting and counter<6000:
        tl.seek_step()
        counter+=1
    check(future==w.snapshot(),"replay ledger is deterministic")
    tl.leave(false)
    game.clock.begin()
    w.holding.logs=0
    game.clock.leave(false)
    check(w.snapshot()==saved,"time pin restores ledger")
    var garden:=G.new(false)
    check(garden.plant(G.ids["winter_cabbage"],Vector2.ZERO,2),"cabbage")
    check(garden.allowed(G.ids["white_clover"],Vector2(.52,0.)) and not garden.allowed(G.ids["rosemary"],Vector2(.52,0.)),"denser across layers")
    check(garden.plant(G.ids["rosemary"],Vector2.RIGHT*1.3,3) and garden.margins[0]==3,"scent and flowers cached")
    var garden_q:=Vector2(17,17)
    game.travel(garden_q+Vector2(0,1.2))
    check(w.garden.plant(G.ids["winter_cabbage"],garden_q,2),"prepare layered bed")
    check(game.blocked(garden_q+Vector2(.52,0),G.ids["white_clover"],false)=="","hand planting agrees with mixed layers")
    var bugs:=garden.web
    bugs.today[bugs.SAP]=45
    bugs.today[bugs.POLLEN]=66
    check(garden.local_effect(H.WALL,"winter_cabbage",2,t,f,15.,3)>garden.local_effect(H.WALL,"winter_cabbage",2,t,f,15.,1),"aphid relief")
    garden.rules.values[garden.rules.WILDLIFE]=0
    check(garden.local_effect(H.WALL,"winter_cabbage",2,t,f,15.,3)==0.,"custom wildlife switch")
    var snd:=game.sound
    snd.month_seen=-1
    snd.calendar(.1,0,false,false,false)
    for day:int in [64,125,152,244,336]:
        var now:=day*1440
        check(snd.calendar(.1,now,true,true,false)=="","no scrubbing alerts")
        var report:=snd.calendar(.5,now,false,false,false)
        check(report!="" and snd.calendar(.5,now,false,false,false)=="","one settled nudge "+str(day))
    check(snd.current_cue==3,"autumn cue")
    check(not snd.sampler.decode(PackedByteArray([0,1,2,3])),"reject broken MIDI")
    var r:=h.regions
    for i:int in 5:
        r.reset(i)
        for n:int in len(r.LIBRARY[i])+1:
            var src:=load("res://render_3d/works/"+r.item()+".gd") as GDScript
            var obj:J=src.new()
            check(obj.bake().get_surface_count()==1,"3D study "+r.item())
            r.choose("plant")
        for k:int in 2:r.choose("a" if r.BEST[i][k]==0 else "b")
        check(r.score==2 and r.stage==2,"regional decisions")
    game.front_open()
    game.front_action("pick8")
    game.front_action("enter_mode")
    check(h.front=="detective" and h.landing>0.,"parachute")
    h.update_drill(3.1)
    h.case_command("scan3")
    h.update_drill(1.6)
    check(h.found==8,"bean bed evidence")
    h.update_drill(61.)
    check(h.report_step==1,"report when time runs out")
    h.case_command("reason0")
    h.case_command("fix1")
    check(h.report_step==3,"diagnosis and response")
    print(passed," expansion checks passed")
    game.finish(2 if failed else 0)
