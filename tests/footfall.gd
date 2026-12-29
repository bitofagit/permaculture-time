extends "res://tests/controls.gd"
const Earth:=W.Field.Earth
const Q:=Vector2(10,10)

func traverse(hz:int)->Earth:
    var e:=Earth.new()
    for n:int in hz:
        var a:=Vector2(10,16.-9.*n/hz)
        var b:=Vector2(10,16.-9.*(n+1)/hz)
        e.roll(a,b,Earth.QUAD,Vector2.UP,.85,.62)
    return e

func run()->void:
    var at30:=traverse(30)
    for hz:int in [60,120]:
        var other:=traverse(hz)
        check(at30.presses==other.presses and at30.pressure==other.pressure and other.presses>60,"Same contact and packing at 30 and %d Hz"%hz)
    var fixed:=Earth.new()
    for at:Vector2 in [V.SPAWN,V.SHED,Vector2(-210,-355)]:
        fixed.imprint(at,Vector2.UP,Earth.TRACTOR,1.,1.,2)
    fixed.roll(Q,Q,Earth.BOOT,Vector2.UP,1.,1.)
    fixed.roll(Q,Q*2.,Earth.QUAD,Vector2.UP,1.,1.)
    check(fixed.tiles.is_empty(),"No tracks on paving, floors, town, teleports or stationary ground")
    var i:=V.cell(Q)
    fixed.imprint(Q,Vector2.UP,Earth.TRACTOR,1.,1.,2)
    var deep:=fixed.depth(Q)
    check(deep>.025 and fixed.depth(Q+Vector2(.32,0))<0.,"Tyre depresses centre and raises shoulder")
    fixed.weather(12000,0)
    check(fixed.depth(Q)<deep and fixed.depth(Q)>0. and fixed.compact(i)==20,"Partial rain rounds the track")
    fixed.weather(Earth.WASH,0)
    check(fixed.tiles.is_empty() and fixed.compact(i)==0,"Sufficient rain washes old marks")
    var state:=W.new()
    var f:=state.water
    var soil:=f.earth
    var rate:=f.intake(i)
    for n:int in 5:soil.imprint(Q,Vector2.UP,Earth.TRACTOR,1.,1.,2)
    f.advance(315)
    check(f.absorbed[i]<rate and f.absorbed[i]==f.intake(i) and f.balance_error()==0,"Compacted cell admits less water and runoff balances")
    f.patch.crowns[Q]=1.
    f.patch.root_map(state.garden)
    f.dry_out(45)
    check(f.patch.roots[i]>f.patch.roots[i+2] and soil.uptake>0 and f.balance_error()==0,"Root draw falls off with distance and enters vapour once")
    check(state.apply(i,1,false) and f.intake(i)>rate and soil.compact(i)==0 and absf(soil.depth(Q))<.001,"Working the bed replaces the earlier tyre mark")
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files(OS.get_user_data_dir().path_join("test-farms/soil-"+str(Time.get_ticks_usec())))
    game.front_open()
    game.command("story")
    game.command("story_skip")
    var w:=game.state
    var e:=w.water.earth
    var spray:=game.spray
    e.imprint(Q,Vector2.UP,Earth.TRACTOR,1.,1.,2)
    check(game.save_present("one"),"Save worked soil")
    e.disturb(Q,.7)
    game.files.scan()
    check(game.load_present("one") and e.compact(i)==35 and is_equal_approx(e.depth(Q),deep),"Reload relief and packing")
    var data:Dictionary=bytes_to_var(w.snapshot())
    data.erase("earth")
    w.restore(var_to_bytes(data))
    check(e.tiles.is_empty() and e.compact(i)==0,"Older farm opens with clean terrain")
    var row:=Vector2(-41,-321)
    spray.permitted=true
    w.water.wheel(row,row+Vector2.UP,Earth.QUAD,0.,1.,1.)
    check(spray.active>0 and spray.dust_count>0,"Dry launch throws dust")
    spray.clear()
    e.reset_stride()
    e.film=9600
    w.water.wheel(row,row+Vector2.UP,Earth.QUAD,0.,1.,1.)
    var launched:=spray.active
    check(launched>0 and spray.dust_count==0,"Wet launch throws clods and droplets")
    for j:int in 100:spray.tick(.02,w.water,Vector2.RIGHT)
    check(spray.active==0 and spray.impacts>0,"Debris falls and returns to pool")
    e.reset_stride()
    w.water.wheel(row,row+Vector2.UP,Earth.QUAD,0.,21.,1.)
    check(spray.active<launched,"Less throw at steady speed")
    spray.high=false
    for j:int in 80:spray.kick(row,Vector2.DOWN,.95,1.,.3)
    check(spray.active==spray.LIGHT,"Light mode caps the pool")
    spray.clear()
    game.ride_start(1)
    var r:=game.rides
    r.seat(w,row,0.)
    var count:=e.presses
    r.flying=true
    r.height+=1.55
    r.vertical=1.
    r.speed=5.
    r.tick(w,game.estate,game.grove,.05,Vector2.UP)
    check(e.presses==count and r.flying,"Airborne wheels leave no track")
    for j:int in 48:r.tick(w,game.estate,game.grove,.035,Vector2.UP)
    check(not r.flying and e.presses>count and spray.active>0,"Landing reconnects the wheels")
    game.ride_end()
    game.travel(Q)
    e.imprint(Q,Vector2.UP,Earth.TRACTOR,1.,1.,2)
    game.action(KEY_T)
    var rain:=e.rain
    e.weather(40000,0)
    game.clock.leave(false)
    check(e.rain==rain and is_equal_approx(e.depth(Q),deep),"Return to pin recovers marks before the storm")
    w.mode=W.Mode.CREATIVE
    game.yard_open(6)
    var plot:=game.hud.plan_pin
    var foot:=plot+W.Pasture.pivot(0)
    var outside:=plot+Vector2(0,1)
    for at:Vector2 in [foot,outside]:e.imprint(at,Vector2.UP,Earth.QUAD,1.,1.,2)
    check(e.depth(foot)>.01 and w.start_field(0,plot,0)=="","Build over an old wheel track")
    e.imprint(foot,Vector2.UP,Earth.QUAD,1.,1.,2)
    check(absf(e.depth(foot))<.001 and e.depth(outside)>.01,"Only foundation is cleared and protected")
    var bad:=e.pack()
    bad[3][Vector2i(300,300)]=[0,PackedByteArray()]
    check(not Earth.valid(bad),"Reject out-of-bounds terrain")
    print("FOOTFALL ",passed," failed=",failed)
    game.finish(int(failed))
