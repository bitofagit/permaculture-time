extends "res://tests/traversal.gd"

func orbit(degrees:int) -> void:
    var c:=game.cam
    var w:=game.state
    var yaw:=deg_to_rad(degrees)
    var offset:=1.32 if degrees==30 else 1.08
    start_at(V.BUTT+Vector2(sin(yaw),cos(yaw))*offset,yaw)
    check(game.grove.clear_position(w.player),"start in clear space")
    var max_step:=0.
    var outdoors:=true
    for i:int in 209:
        if i in [9,17]:press(KEY_SPACE)
        if i>=65:c.yaw+=TAU/144.
        var last:=c.position
        c.step(w,game.grove,1./60.)
        c.refresh(w,game.grove,1./60.)
        if i>6:max_step=maxf(max_step,c.position.distance_to(last))
        outdoors=outdoors and not c.indoors
    print("ORBIT ",degrees," max step ",max_step," support ",c.feet.support)
    check(c.feet.support==Steps.BUTT and outdoors,"barrel stays outdoors from %d degrees"%degrees)
    check(max_step<.50,"no sudden barrel camera cut from %d degrees"%degrees)

func run() -> void:
    game=(load("res://main.tscn") as PackedScene).instantiate() as Game
    root.add_child(game)
    game.set_process(false)
    var c:=game.cam
    var w:=game.state
    var g:=game.grove
    var start:=V.WELL+Vector2(0,1.28)
    for delay:float in [.08,.2,.34,.48,.58]:
        start_at(V.WELL+Vector2(0.,1.32))
        hop(delay,30)
        check(c.feet.support==Steps.RIM,"rim from uphill with %.2f s between presses"%delay)
    for fps:int in [20,30,60,120]:
        start_at(start)
        check(game.hud.climb_hint.contains("well rim"),"rim prompt")
        hop(.1,fps)
        check(c.feet.support==Steps.RIM and absf(w.player.distance_to(V.WELL)-.61)<.03,"stand on well stone at %d fps"%fps)
        check(game.hud.climb_hint.contains("well beam"),"beam prompt")
        hop(.13,fps)
        check(c.feet.support==Steps.BEAM and absf(c.up-Steps.WELL_TOP)<.015,"stand on wooden beam at %d fps"%fps)
        c.movement=Vector2.UP
        press(KEY_SPACE)
        tick(1.3,fps)
        check(c.on_field() and w.player.y<V.WELL.y-1.,"jump down from crossbeam")
    start_at(start)
    c.movement=Vector2.UP
    tick(.75)
    check(w.player.y>V.WELL.y+.68 and c.on_field(),"well blocks ordinary walking")
    check(not g.tool_clear(start,V.WELL-Vector2(0,1),true),"rotavator cannot cross well")
    press(KEY_E)
    check(game.hud.readout,"inspect well from ground")
    start_at(start)
    hop()
    hop()
    c.movement=Vector2.RIGHT
    tick(.18)
    check(c.feet.support==Steps.BEAM and w.player.x>V.WELL.x+.26,"balance along beam")
    start_at(V.BUTT+Vector2(0,1.14))
    hop()
    var d:=V.WELL-w.player
    c.yaw=atan2(-d.x,-d.y)
    hop()
    check(c.feet.support==Steps.BEAM,"barrel to well beam")
    for side:float in [-1.,1.]:
        start_at(V.BARN+Vector2(side*1.8,-1.4),-side*PI/2.)
        hop()
        var id:=Steps.TABLE if side<0. else Steps.BED
        check(c.feet.support==id and c.indoors and c.up<1.,Steps.NAMES[id]+" under house ceiling")
        press(KEY_SPACE)
        tick(.28)
        check(c.up<=1.28 and c.indoors,"indoor head clearance")
        tick(.8)
        c.movement=Vector2.DOWN
        tick(.65)
        check(c.on_field() and c.indoors and c.up==0.,"step off furniture onto floor")
    start_at(V.BARN+Vector2(-1.94,-1.5),PI/2.)
    c.feet.support=Steps.HOUSE
    c.feet.up=Steps.height_at(w.player,Steps.HOUSE)-c.feet.floor_y(w,w.player)
    hop(.22)
    check(c.feet.support==Steps.STACK and not c.indoors,"chimney cap from the roof")
    for plant:Vector2 in [V.MINT,V.NETTLE]:
        check(Steps.at(plant)==Steps.NONE,"herbs have no climbing surface")
    var creatures:=0
    for sheep:Node3D in g.flocks:
        var animal:=Vector2(sheep.position.x,sheep.position.z)
        if Steps.at(animal)==Steps.NONE:creatures+=1
    check(creatures>0 and Steps.at(V.TREE)==Steps.NONE,"animals do not supply footholds and trees use their own climb")
    for angle:int in [-30,-15,0,15,30,105,120,135,150,165,180]:orbit(angle)
    start_at(V.WELL+Vector2(0.,1.31))
    c.first=true
    hop()
    hop()
    check(c.first and c.hidden and c.feet.support==Steps.BEAM,"first-person jumps preserve view")
    w.minute=530
    w.tick_rain=0
    game.clock.paused=true
    for i:int in 100:game._process(.1)
    var shower:=game.sound.players["shower"]
    check(game.cloud>.1 and shower.volume_db< -70.,"clouds ahead of shower are silent")
    w.tick_rain=315
    for i:int in 100:game._process(.1)
    var outdoor:=shower.volume_db
    check(outdoor< -8. and outdoor> -9.,"limited rain gain")
    game.command("rain_mix")
    for i:int in 100:game._process(.1)
    check(shower.volume_db<outdoor-7.8 and w.tick_rain==315,"faint setting leaves rainfall unchanged")
    game.command("rain_mix")
    check(game.hud.rain_level==2 and not game.sound.muted,"rain off is independent of master sound")
    game.command("rain_mix")
    start_at(V.SHED)
    for i:int in 100:game._process(.1)
    check(shower.volume_db<outdoor-5.8,"rain is quieter under cover")
    print(passed," yard checks passed")
    game.finish(2 if failed else 0)
