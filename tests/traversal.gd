extends "res://tests/controls.gd"
const Steps:=preload("res://sim/footholds.gd")

func tick(seconds:float,fps:int=60) -> void:
    for i:int in roundi(seconds*fps):
        game.cam.step(game.state,game.grove,1./fps)
    game.present(seconds)

func start_at(p:Vector2,yaw:float=0.) -> void:
    game.travel(p)
    game.cam.yaw=yaw
    game.cam.movement=Vector2.ZERO
    game.present(1.)

func hop(delay:float=.13,fps:int=60) -> void:
    press(KEY_SPACE)
    tick(delay,fps)
    press(KEY_SPACE)
    tick(.94,fps)

func run() -> void:
    game=(load("res://main.tscn") as PackedScene).instantiate() as Game
    root.add_child(game)
    game.set_process(false)
    var c:=game.cam
    var w:=game.state
    check(Game.launch_size(Vector2i(3456,2040),2.)==Vector2i(1792,1120),"larger Retina launch")
    check(Game.launch_size(Vector2i(1280,700),1.).y<670,"window fits a short display")
    press(KEY_SPACE)
    tick(.15)
    var vy:=c.feet.vertical
    press(KEY_SPACE)
    check(c.feet.vertical==vy,"second press in open air adds no lift")
    tick(.25)
    check(absf(c.up-1.14)<.02,"single ballistic arc")
    tick(.6)
    check(c.on_field(),"missed grab lands normally")
    var approach:=Vector2(3,V.GATE+.91)
    for fps:int in [20,30,60,120]:
        start_at(approach)
        check(game.hud.climb_hint.contains("fence"),"prompt by timber rail at %d fps"%fps)
        hop(.05,fps)
        check(c.feet.support==Steps.FENCE and not c.feet.airborne and absf(w.player.y-V.GATE)<.05,"quick tap lands on rail at %d fps"%fps)
        c.movement=Vector2.UP
        tick(1.,fps)
        check(c.on_field() and w.player.y<V.GATE-1.,"walk off far side at %d fps"%fps)
    start_at(approach)
    c.movement=Vector2.UP
    press(KEY_SPACE)
    tick(1.2)
    check(c.on_field() and w.player.y>V.GATE,"one jump does not phase through high fence")
    hop(.3)
    check(w.player.y<V.GATE,"holding forward climbs over")
    start_at(approach,PI)
    hop(.26)
    check(c.on_field(),"facing away cannot pull up backwards")
    start_at(approach)
    hop(.76)
    check(c.on_field(),"too low on descent misses the rail")
    start_at(approach)
    hop()
    press(KEY_SPACE)
    c.movement=Vector2.UP
    tick(.6)
    check(c.up>1.7 and w.player.y<V.GATE-.6,"leap launches from the height of the rail")
    tick(.75)
    check(c.on_field(),"leap lands across fence")
    start_at(approach)
    press(KEY_SPACE)
    tick(.12)
    press(KEY_SPACE)
    tick(.20)
    press(KEY_HOME)
    tick(.55)
    check(c.on_field() and w.player==V.SPAWN,"Home interrupts a pull safely")
    start_at(Vector2(-2.39,21),-PI/2.)
    hop()
    check(c.feet.support==Steps.LEAF,"climb open gate")
    start_at(Vector2(12,V.GATE+.79))
    hop()
    check(c.feet.support==Steps.STONE,"stand on dry stone wall")
    start_at(Vector2(19,8+sin(19*.16)*2.8+.92))
    hop()
    check(c.feet.support==Steps.STONE,"curved wall")
    start_at(V.SHED+Vector2(-2.83,0.),-PI/2.)
    hop()
    check(c.on_field(),"shed roof out of reach from ground")
    start_at(V.BUTT+Vector2(0,1.03))
    hop()
    check(c.feet.support==Steps.BUTT,"water barrel")
    c.yaw=PI/2.
    tick(.05)
    check(game.hud.climb_hint.contains("shed roof"),"see next reachable ledge")
    hop()
    check(c.feet.support==Steps.SHED and c.up>2.88 and not c.indoors,"barrel to shed roof")
    c.movement=Vector2.UP
    tick(.64)
    c.movement=Vector2.ZERO
    tick(.3)
    check(c.feet.support==Steps.SHED and c.up>3.52,"follow sloping roof")
    check(game.hud.context=="","no indoor prompt on roof")
    press(KEY_I)
    check(game.hud.menu!="Catalogue","no tool pickup through roof")
    press(KEY_I)
    w.held=4
    game.work()
    check(w.experience[4]==0,"no remote digging from roof")
    w.held=0
    press(KEY_T)
    press(KEY_T)
    press(KEY_ENTER)
    check(c.feet.support==Steps.SHED,"roof position survives a time trial")
    c.movement=Vector2.DOWN
    press(KEY_SPACE)
    tick(2.)
    check(c.on_field() and not V.shed(w.player),"jump off roof and land")
    start_at(Steps.BARREL+Vector2(0,1.))
    hop()
    check(c.feet.support==Steps.CASK,"farmhouse barrel")
    c.yaw=-PI/2.
    hop()
    check(c.feet.support==Steps.LOGS,"barrel to log stack")
    hop()
    check(c.feet.support==Steps.HOUSE and c.up>4.45 and not c.indoors,"log stack to house roof")
    press(KEY_HOME)
    check(c.on_field() and c.up==0. and w.player==V.SPAWN,"Home clears all elevation")
    start_at(V.SHED)
    hop()
    check(c.on_field() and c.indoors,"cannot climb through shed ceiling")
    start_at(V.WARDROBE+Vector2(-1.2,0.),-PI*.5)
    c.movement=Vector2.UP
    tick(1.)
    check(w.player.x>V.WARDROBE.x-.52 and not V.wardrobe_blocks(w.player),"walk up to the wardrobe")
    press(KEY_SPACE)
    tick(1.)
    check(not V.wardrobe_blocks(w.player) and c.on_field(),"cannot jump through the wardrobe")
    start_at(V.WARDROBE+Vector2(-.05,0.))
    tick(.12)
    check(V.inside(w.player) and not V.blocked(w.player,false),"an old indoor save can leave the wardrobe")
    print(passed," traversal checks passed")
    game.finish(2 if failed else 0)
