extends "res://tests/controls.gd"
## A full request from the gate, with no writes to a player's save slots.
const Trade:=preload("res://sim/trade.gd")
const G:=preload("res://sim/garden.gd")

func visit_mabel()->void:
    game.travel(V.MABEL+Vector2(1.33,.92))
    game.cam.yaw=atan2(1.33,.92)
    game.present(.01)
    press(KEY_E)
    check(game.hud.place=="Mabel","Mabel at the gate")

func lane(a:Vector2,b:Vector2)->bool:
    for j:int in 101:
        if not game.grove.clear_position(a.lerp(b,j*.01)):return false
    return true

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.skip_exit_save=true
    game.start_files("user://qa/fold-"+str(OS.get_process_id())+"-"+str(Time.get_ticks_usec()))
    var w:=game.state
    var t:=w.trade
    var g:=w.garden
    var h:=game.hud
    var c:=game.clock
    var k:=Trade.crop(0)
    var start:=w.snapshot()
    var centre:=Vector2(-5.7,27.2)
    check(lane(V.SPAWN,centre) and lane(centre,V.SHED+Vector2(0,1.)),"walk from the gate to the tools")
    check(lane(centre,Vector2(V.BARN.x,centre.y)) and lane(Vector2(V.BARN.x,centre.y),V.BARN),"walk through the front door")
    check(lane(centre,V.STORE-Vector2(0,3)) and lane(V.SPAWN,Vector2(0,35)),"walk to barn and through the arch")
    check(not w.practicable(V.cell(centre)) and not w.grow(k,centre,0,true),"keep paving clear")
    visit_mabel()
    game.command("promise")
    var deadline:=t.booking.until
    check(deadline==87*1440 and t.target(0,w.minute)==66 and w.pots_free()==3,"book a three-head Christmas dinner")
    check(Trade.deadline(deadline-1)==deadline and Trade.deadline(deadline)==deadline+365*1440,"Boxing Day rolls forward")
    game.command("pots")
    check(h.packet==k and h.start_stage==Trade.POT_STAGE and game.cam.current,"take the pots and resume walking")
    var accepted:=w.snapshot()
    check(game.files.valid_world(accepted),"save accepts booking")
    var bad:Dictionary=bytes_to_var(accepted)
    bad.booking=PackedInt64Array([deadline,4,0])
    check(not game.files.valid_world(var_to_bytes(bad)),"reject unlimited pots")
    var job:=G.job(k,Trade.POT_STAGE)
    game.travel(Vector2(0,14))
    c.begin()
    for j:int in 3:check(c.paint(V.cell(Vector2(j-1,12)),job),"reserve a pot")
    check(w.pots_free()==0 and not c.paint(V.cell(Vector2(2,12)),job),"no fourth reservation")
    c.undo()
    check(w.pots_free()==1,"cancel a pot")
    c.days(1)
    while c.waiting:c.seek_step()
    check(g.sites.size()==3 and t.booking.plants==1,"Nell plants two pots")
    c.leave(false)
    check(w.pots_free()==3 and g.kinds.size()==1,"rewind restores the unspent pots")
    for j:int in 3:
        game.travel(Vector2(j-1,14))
        h.aim_point=Vector2(j-1,12)
        h.can_sow=true
        game.tend_by_hand()
        check(g.kinds.size()==2+j and g.stage(j+1)==4,"plant one established cabbage by hand")
        if j==0:
            game.tend_by_hand()
            check(w.pots_free()==2,"a failed placement keeps its pot")
    check(w.pots_free()==0 and h.packet<0 and not w.grow(k,Vector2(3,12),4,true),"stow and block a fourth pot")
    check(w.grow(k,Vector2(3,12),0,true) and g.ages[-1]==0,"ordinary seed still starts at zero")
    check(game.save_present("one"),"save with all pots used")
    c.begin()
    c.days(60)
    while c.waiting:c.seek_step()
    c.confirm=true
    c.leave(true)
    check(g.stage(4)<5 and g.stage(1)==5 and g.stage(2)==5 and g.stage(3)==5,"local growth distinguishes spring pots from autumn seed")
    for j:int in 3:check(g.harvest(1)==22,"harvest one head")
    game.travel(V.STORE-Vector2(0,3.3))
    game.present(.01)
    press(KEY_E)
    check(h.place=="Barn" and game.lane.shot.current,"enter real shelf view")
    game.command("store_one")
    check(t.barn[k]==1 and g.basket[k]==65 and game.lane.rack.batch.instance_count>0,"one portion on a physical shelf")
    game.command("store")
    game.command("collect_one")
    check(t.barn[k]==65 and g.basket[k]==1,"take one from stack")
    game.command("collect")
    check(t.barn[k]==0 and game.lane.rack.batch.instance_count==0,"empty a bin")
    game.command("store_one")
    for n:int in 10:g.basket[n]=5
    h.select_goods(0)
    game.show_bins()
    check(game.lane.rack.page==9,"selected crop remains on second rack")
    game.command("next_goods")
    check(h.item==0 and game.lane.rack.page==0,"cycle to first bin")
    game.command("bin_3")
    game.command("store")
    check(t.barn[3]==5 and g.basket[3]==0 and t.barn[k]==1,"bin targets its own stock")
    press(KEY_ESCAPE)
    check(game.cam.current and not game.lane.rack.lamp.visible and game.lane.shot.projection==Camera3D.PROJECTION_PERSPECTIVE,"leave rack before portrait")
    var ready:=w.snapshot()
    w.minute=deadline-1
    visit_mabel()
    game.command("give")
    game.command("give")
    check(t.pennies==60 and t.booking.festive and t.barn[k]+g.basket[k]==0,"last Christmas minute pays once")
    press(KEY_ESCAPE)
    w.restore(ready)
    w.minute=deadline
    visit_mabel()
    game.command("give")
    check(t.pennies==40 and not t.booking.festive and t.barn[k]+g.basket[k]==44,"Boxing Day soup takes one head")
    press(KEY_ESCAPE)
    game.files.scan()
    check(game.load_present("one") and w.pots_free()==0 and t.booking.until==deadline and t.pennies==0,"load keeps due date and spent pots")
    w.restore(start)
    var old:=OS.get_environment("MOSSBECK_FOLD_FIXTURE")
    if old!="":
        game.start_files(old)
        check(game.load_present("one") and w.minute==627 and g.basket[0]==25,"load a 0.2.25 farm")
        check(t.booking.until==0 and t.target(0,w.minute)==22,"honour old single-head order")
        check(t.book_christmas(w.minute) and not t.book_christmas(w.minute) and w.pots_free()==3,"optional upgrade to Christmas")
        check(game.load_present("before") and game.load_present("after"),"both 0.2.25 hop slots")
    print(passed," fold checks passed")
    game.finish(1 if failed else 0)
