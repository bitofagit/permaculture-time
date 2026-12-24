extends "res://tests/barrow.gd"
func go(dest:Vector2,yaw:float)->void:
    var c:=game.cam
    var w:=game.state
    c.yaw=yaw
    for m:int in 400:
        var dir:=dest-w.player
        if dir.length()<.082:break
        c.movement=dir.rotated(yaw).limit_length()
        c.step(w,game.grove,.04)
    c.movement=Vector2.ZERO
    w.pace=Vector2.ZERO
    game.present(.045)
    print("CHECK ",dest," at ",w.player," action ",game.barrow_action)
    if w.player.distance_to(dest)>.24:failed=true
func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files("user://qa/walk-"+str(Time.get_ticks_usec()))
    game.front_open()
    game.command("quick")
    game.cam.first=true
    var w:=game.state
    w.holding.pigs=0
    w.holding.add_litter(C.PIGS,2)
    go(Vector2(0.,19.12),0.)
    go(Vector2(-9.28,19.12),PI*.5)
    go(Vector2(-9.28,16.53),0.)
    go(Vector2(-12.05,16.53),0.)
    stroke()
    go(Vector2(-12.05,10.8),0.)
    go(Vector2(10.3,10.8),-PI*.5)
    go(Vector2(10.3,21.86),-PI*.5)
    stroke()
    stroke()
    go(Vector2(10.3,10.8),0.)
    go(Vector2(-10.57,10.8),PI*.5)
    go(Vector2(-10.57,11.38),PI)
    stroke()
    check(w.holding.manure_batch,"mixed via continuous walk")
    print("BARROW ROUTE failed=",failed)
    game.finish(int(failed))
