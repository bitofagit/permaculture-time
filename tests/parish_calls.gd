extends "res://tests/village_life.gd"
const N:=W.Parish
const P:=W.Pasture

func see(i:int)->void:
    if game.hud.menu=="":game.action(KEY_F10)
    game.command("estate_parish")
    game.command("estate_call_"+str(i))
    var pos:=game.state.player
    check(game.estate.passable(pos,.33) and N.near(pos)==i and game.local_target()==game.CALL_ID+i,"Clear approach "+N.PLACES[i]+" "+str(pos))
    game.action(KEY_E)
    check(game.hud.menu=="Estate" and game.hud.estate_tab==7 and game.hud.speaker==i and game.state.parish.heard(i),"Doorstep "+N.WHO[i])

func photo(label:String,p:Vector2,yaw:float,pitch:float=-.19)->void:
    if OS.get_environment("MOSSBECK_SHOTS")=="" or DisplayServer.get_name()=="headless":return
    game.district_end()
    game.travel(p)
    game.cam.first=true
    game.cam.yaw=yaw
    game.cam.pitch=pitch
    for j:int in 6:game.present(.033)
    await view(label)

func survey_dairy(second:bool)->void:
    game.district_end()
    game.travel(N.AT[N.DAIRY]+Vector2(5.,-3.))
    game.cam.yaw=PI
    game.cam.pitch=-.083
    game.action(KEY_G)
    game.action(KEY_8)
    for j:int in 33:game.present(.033)
    var h:=game.hud
    var slot:=h.scan_slot()
    print("DAIRY ",game.cam.aim," ",h.readings())
    check(game.cam.sample_hit and h.readings()[1].contains("2 feed" if second else "1 feed"),"Goggles read the real feed rail layout")
    h.scan_down=true
    check(slot>=h.PARISH_START and h.slot_lens(slot)==8 and h.scan_tick(1.73) and not h.scan_tick(1.73),"A steady scan records this view once")
    h.scan_down=false
    await view("after" if second else "before")
    game.action(KEY_G)

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files(OS.get_user_data_dir().path_join("test-farms/parish-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("story")
    game.command("story_skip")
    var s:=game.state
    var e:=game.estate
    var a:=e.neighbours
    var base:=s.snapshot()
    game.action(KEY_F10)
    game.command("estate_parish")
    await view("parish")
    check(game.hud.estate_tab==7 and not s.parish.visits,"Reading the directory earns no visit")
    game.command("estate_vote2")
    check(not s.parish.badgers,"No remote votes")
    see(N.HOME)
    # The front fence runs across a slope. Try the lowest and highest
    # panels while all four animals amble in and out of the feed queue.
    var rail_clear:=true
    for j:int in 4:
        var from_lane:=N.AT[N.DAIRY]+Vector2(3.25+j*1.72,-3.)
        var eye:=V.point(from_lane,1.64)
        for k:int in 64:
            var q:=a.grazing(N.DAIRY,P.CATTLE,j,k*.11,true)
            if not game.survey.clear(eye,V.point(q,1.24)-eye,game.grove,Vector2.ZERO,0.):rail_clear=false
        if e.passable(from_lane+Vector2(0,3.73),.25):rail_clear=false
    check(rail_clear,"Look over every dairy fence panel without walking through it")
    var original:=s.holding.manure_pairs
    for i:int in 2:game.command("estate_bedding")
    check(s.holding.manure_pairs==original+1,"One load for the compost heap")
    var count:=[0,0,0]
    var contained:=true
    for j:int in a.animals.size():
        if a.fields[j]!=N.HOME:continue
        var kind:=a.animals[j].k
        count[[P.CATTLE,P.SHEEP,P.PIG].find(kind)]+=1
        for frame:int in 125:
            var point:=a.grazing(N.HOME,kind,a.slots[j],frame*.21,true)
            if not I.owns(point) or not e.passable(point,1.) or V.Banks.rise(point)>.0:
                if contained:print("ANIMAL ",kind," ",point)
                contained=false
    check(contained and count==[3,5,2],"All ten animals keep a full metre from the walls "+str(count))
    e.intakes.attend(Vector2(-122,8),1.)
    var open:=0
    for j:int in e.intakes.swings.size():
        if absf(e.intakes.swings[j].rotation.y-e.intakes.closed[j])>.25:open+=1
    check(open>=2,"Five-bar gate swings open on approach")
    e.intakes.attend(Vector2.ZERO,1.)
    var shut:=true
    for j:int in e.intakes.swings.size():
        if absf(angle_difference(e.intakes.swings[j].rotation.y,e.intakes.closed[j]))>.02:shut=false
    check(shut,"Gates close behind the farmer")
    await photo("cowhouse",Vector2(-123,1.5),-1.14,-.15)
    await photo("close",Vector2(-114,-7),PI,-.09)
    await photo("pigs",Vector2(-93.,16.),1.16,-.195)
    await photo("crossroads",Vector2(-230,-339),0.,-.125)
    await photo("mill",Vector2(-230,-375),.27,-.105)
    await photo("kitchen",N.AT[N.GRAN]+Vector2(0,2.84),.17,-.151)
    await photo("badgers",N.AT[N.LINT]+Vector2(0,4.1),0.,-.24)
    await photo("wood",N.AT[N.WOOD]+Vector2(1,0),.042,-.156)
    await photo("spindle",N.AT[N.DAIRY]+Vector2(5,-6),PI,-.035)
    await photo("rail",N.AT[N.DAIRY]+Vector2(1,5.9),-1.3,-.225)
    await survey_dairy(false)
    see(N.MEETING)
    game.command("estate_vote1")
    check(not s.parish.badgers,"Len needs the four voices first")
    for i:int in [N.DAIRY,N.ORCHARD,N.PIGS,N.BANK,N.FOLD,N.FALLOW,N.VET,N.DOCTOR,N.LINT]:
        see(i)
        if i==N.VET:
            check(s.parish.voice(i,s.day()).contains("against this cull"),"Mo opposes the cull")
            await view("mo")
        if i==N.BANK:
            game.command("estate_lend")
            check(s.parish.helped==1,"Fay can sow cover")
    see(N.MEETING)
    await view("vote")
    var draft:=s.snapshot()
    var logs:=s.holding.logs
    game.command("estate_vote1")
    game.command("estate_vote1")
    check(s.holding.logs==logs-1 and s.parish.badgers==1 and s.parish.need(s.day())==-1,"Single timber pledge and a night to sleep")
    s.restore(draft)
    game.command("estate_vote2")
    check(s.parish.badgers==2 and s.holding.logs==logs,"Community vaccination option")
    for j:int in 190:a.update(s,N.AT[N.DAIRY],1./20.)
    var spread:=0
    for j:int in 8:
        if a.animals[j].position.z>N.AT[N.DAIRY].y+8.:spread+=1
    check(spread==4 and a.team.visible and not a.cages.visible and a.second_rail.visible,"Second rail opens and 4 cows have moved to the spare yard")
    await photo("room",N.AT[N.DAIRY]+Vector2(5,-6),PI,-.035)
    await photo("second",N.AT[N.DAIRY]+Vector2(1,5.9),-1.3,-.225)
    await survey_dairy(true)
    check(s.holding.scans.size()==2,"Separate before and after entries")
    s.minute+=1440
    check(s.parish.need(s.day())==N.FOLD,"Hear Kit again after the letter")
    for i:int in [N.FOLD,N.FALLOW,N.WOOD,N.GRAN,N.MEETING]:
        see(i)
        if i==N.GRAN:await view("gran")
    await view("wolves")
    var proposals:=s.snapshot()
    for i:int in [1,3,2]:
        s.restore(proposals)
        game.command("estate_vote"+str(i))
        check(s.parish.future==i and s.parish.need(s.day())==-1 and game.files.valid_world(s.snapshot()),"Valid future "+str(i))
        var flag:=s.parish.pack()
        flag[4]=s.day()+1
        check(not N.valid(flag,s.day()),"No decision in the future")
    see(N.GRAN)
    game.command("estate_stew")
    check(s.parish.meals==2 and s.holding.protein_until>s.minute,"Shared meal feeds the farmer")
    var agreed:=s.parish.pack()
    game.district_end()
    check(game.save_present("one"),"Save parish with the farm")
    s.restore(base)
    check(not s.parish.visits and not s.parish.future,"Pre-story snapshot has no residual choices")
    game.files.scan()
    check(game.load_present("one") and s.parish.pack()==agreed,"Load both chapters")
    a.update(s,N.AT[N.WOOD],0.)
    var size:=a.wood.shoots[1].scale.y
    s.minute+=112*1440
    a.update(s,N.AT[N.WOOD],0.)
    check(a.wood.shoots[1].scale.y>size and not a.wood.deer[1].visible,"Tree growth and deer counts respond in time")
    s.restore(proposals)
    a.update(s,N.AT[N.WOOD],0.)
    check(a.wood.deer[1].visible and a.wood.shoots[1].scale.y<=size+.01,"Reversing restores the wood")
    print("NEIGHBOURS ",passed," failed=",failed)
    game.finish(int(failed))
