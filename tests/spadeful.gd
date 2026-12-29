extends "res://tests/controls.gd"
const Life:=W.Field.Life
const SITE:=Vector2(11,16)

func total(a:PackedByteArray)->int:
    var s:=0
    for x:int in a:s+=x
    return s

func run()->void:
    var soil:=W.new()
    var f:=soil.water
    var l:=f.life
    var i:=V.cell(SITE)
    var slab:=V.cell(V.SPAWN)
    check(l.permeable[slab]==0 and not l.east.has(slab-1) and not l.south.has(slab-V.N),"Paving breaks soil links")
    check(not l.east.has(V.N-1) and not l.south.has(V.COUNT-1),"No wrap at outside edges")
    f.absorbed[i]=8000
    f.stored_ml+=8000
    f.input_ml+=8000
    var before:=total(l.stock)
    l.dawn(f,soil.garden.soil,1.)
    check(f.absorbed[i-1]==420 and f.absorbed[i+1]==420 and f.absorbed[i-V.N]==420 and f.absorbed[i+V.N]==420,"Only immediate neighbours share the first pulse")
    check(f.absorbed[i+2]==0 and f.absorbed[i]==6320 and f.balance_error()==0,"No sideways cascade and no extra water")
    check(total(l.stock)==before,"Dormant day conserves residents across movement")
    l.stock.fill(45)
    l.quality.fill(30)
    l.quality[i]=90
    l.migration.fill(0)
    l.exchange(l.east,1,f.absorbed)
    l.exchange(l.south,V.N,f.absorbed)
    var flux:=0
    for j:int in l.migration:flux+=j
    check(flux==0 and l.migration[i]>0 and l.migration[i-1]<0,"Attraction to food and moisture conserves migrants")
    var trial:=W.new()
    var zone:=trial.water.life
    var earth:=trial.water.earth
    var start:=trial.snapshot()
    var level:=zone.stock[i]
    var stock:=zone.food[i]
    trial.dress_plot(i,false)
    check(zone.food[i]>stock and zone.stock[i]==level,"Dressing feeds soil without instantly creating worms")
    trial.restore(start)
    zone.inspect(i,SITE,10,trial.water,14.)
    var dry:int=zone.samples[0][Life.NUMBER]
    trial.water.absorbed[i]=8400
    trial.water.stored_ml+=8400
    trial.water.input_ml+=8400
    zone.inspect(i,SITE,11,trial.water,14.)
    var mild:int=zone.samples[0][Life.NUMBER]
    zone.inspect(i,SITE,12,trial.water,-2.)
    check(mild>dry and observed(zone,Life.NUMBER)==0 and zone.stock[i]==level,"Dry and cold hide worms without killing the population")
    trial.water.surface[i]=3500
    zone.inspect(i,SITE,13,trial.water,14.)
    check(observed(zone,Life.NUMBER)<mild,"Waterlogging reduces visible activity")
    trial.restore(start)
    for j:int in 2:earth.imprint(SITE,Vector2.UP,earth.TRACTOR,1.,1.,2)
    var packed:=earth.compact(i)
    check(trial.apply(i,1,false,SITE) and packed>0 and observed(zone,Life.PACKED)==packed and earth.compact(i)==0,"Spade samples the old packing before the cut")
    check(observed(zone,Life.STOCK)==level and zone.stock[i]<level,"Disturbance follows observation")
    check(zone.recent(SITE,trial.minute+89,.2).size()==Life.FIELDS and zone.recent(SITE,trial.minute+90,.2).is_empty(),"Temporary exposure uses farm time")
    check(trial.apply(i,2,false) and zone.recent(SITE,trial.minute,.2).is_empty(),"Raking buries the exposed sample")
    var intact:=zone.pores[i]
    check(trial.apply(i,4,false) and zone.pores[i]<intact and trial.water.intake(i)<trial.water.drainage[i],"Repeated cultivation destroys some existing channels")
    trial.restore(start)
    var neighbours:=trial.water.absorbed
    neighbours.fill(8900)
    trial.water.stored_ml=V.COUNT*8900
    trial.water.input_ml=trial.water.stored_ml
    var rich_start:=trial.snapshot()
    trial.dress_plot(i,false)
    for n:int in 12:zone.dawn(trial.water,trial.garden.soil,14.)
    var fed:=zone.stock[i]
    var fed_intake:=trial.water.intake(i)
    trial.restore(rich_start)
    for n:int in 12:zone.dawn(trial.water,trial.garden.soil,14.)
    check(fed>zone.stock[i] and fed_intake>trial.water.intake(i),"Moist compost trial gains residents and pores over an untreated control")
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files(OS.get_user_data_dir().path_join("test-farms/worm-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("story")
    game.command("story_skip")
    var w:=game.state
    var c:=game.cam
    var u:=game.hud
    var beds:=w.water.life
    game.travel(SITE+Vector2(0,2.15))
    c.yaw=0.
    w.kit=62
    game.action(KEY_1)
    game.present(.033)
    game.action(KEY_E)
    check(beds.samples.size()==1,"Spade interaction makes a sample")
    game.action(KEY_9)
    for j:int in 25:game.present(.033)
    var patch:=game.spadeful
    check(c.macro and c.mag>5. and c.aim.distance_to(SITE)<.02,"Close shortcut frames the actual dig")
    check(patch.visible and patch.count>0 and patch.count==observed(beds,Life.NUMBER) and patch.coil.visible_instance_count==patch.count,"Instanced bodies agree with observation")
    var stamp:=w.snapshot()
    var t:=patch.elapsed
    game.present(.2)
    check(patch.elapsed>t and w.snapshot()==stamp,"Wriggling does not advance the ecology")
    check(not u.spade_sample().is_empty() and u.readings()[0].contains("worm"),"Lens shows the counted spadeful")
    u.scan_down=true
    check(u.scan_tick(1.7) and w.holding.scans.size()==1 and not u.scan_tick(1.7),"Only one journal entry per reading")
    game.action(KEY_Q)
    game.pad_button(JOY_BUTTON_DPAD_UP,true)
    game.wheel_frame(.4,Vector2.UP.rotated(-TAU/9.))
    game.pad_button(JOY_BUTTON_DPAD_UP,false)
    check(c.macro and c.mag>5.,"Controller close lens uses the same focus")
    game.action(KEY_Q)
    game.present(.033)
    check(game.save_present("one"),"Save spadeful")
    var raw:=var_to_bytes(beds.pack())
    beds.disturb(i,4)
    game.files.scan()
    check(game.load_present("one") and var_to_bytes(beds.pack())==raw,"Restore stock, burrows and observation")
    game.clock.begin()
    game.clock.days(14)
    while game.clock.waiting:game.clock.seek_step()
    var later:=var_to_bytes(beds.pack())
    var end:=game.clock.end
    seek(0)
    check(var_to_bytes(beds.pack())==raw,"Pin restores soil and exact sample")
    seek(end)
    check(later!=raw and var_to_bytes(beds.pack())==later and w.water.balance_error()==0,"Fortnight replays identically with a balanced ledger")
    game.clock.leave(false)
    var older:Dictionary=bytes_to_var(w.snapshot())
    older.erase("soil_life")
    var legacy:=var_to_bytes(older)
    check(game.files.valid_world(legacy),"Farm without soil extension still valid")
    w.restore(legacy)
    check(beds.samples.is_empty() and beds.stock==beds.base,"Legacy defaults are deterministic")
    var bad:=beds.pack().duplicate(true)
    bad[1][i]=255
    check(not Life.valid(bad),"Out of range biology rejected")
    for n:int in 27:beds.inspect(i,SITE,w.minute,w.water,13.)
    check(beds.samples.size()==Life.MAX_SAMPLES and Life.valid(beds.pack()),"Bounded recent spadefuls")
    print("SPADE ",passed," failed=",failed)
    game.finish(int(failed))

func observed(l:Life,k:int)->int:
    var v:int=l.samples[0][k]
    return v
