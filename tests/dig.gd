extends "res://tests/pin.gd"

func _ready() -> void:
    recording=true
    var h:=game.hud
    var c:=game.cam
    var s:=game.state
    var t:=game.clock
    t.paused=true
    s.experience[1]=3
    var start:=Vector2(11,20)
    aim(start,Vector2(11,15),-.5)
    await frames(12)
    key(KEY_P)
    await frames(48)
    c.altitude=11.
    c.focus=Vector2(11,16)
    await frames(6)
    click("tool1")
    var pt:=h.size*.5
    var cell:=V.cell(c.pick(pt,s))
    s.note(cell,3)
    var before:=s.water.grade[cell]
    mouse(pt,true)
    mouse(pt,false)
    await photo("queued",3)
    test(h.brush==1 and s.orders.size()==1,"spade click queues one order")
    click("play")
    await frames(15)
    print("STEP ",s.player,"  worker ",s.helper,"  time ",t.stamp(),"  pending ",s.orders.size())
    test(s.player.distance_to(start)>.2,"farmer walks immediately at 1x")
    click("play")
    var stopped:=s.player
    await frames(12)
    test(t.paused and s.player==stopped,"pause freezes the working farmer")
    key(KEY_SPACE)
    await photo("digging",53)
    await frames(75)
    print("DONE ",s.player,"  worker ",s.helper,"  time ",t.stamp(),"  pending ",s.orders.size())
    test(s.finished==1 and s.orders.is_empty() and s.water.grade[cell]==before-200000,"dig once and finish")
    test(t.speed()==1 and s.minute==s.START and t.seconds()<8,"no time jump")
    # Painting while the normal clock runs pauses for a deliberate start.
    c.focus=Vector2(11,12)
    await frames(4)
    for x:int in 301:s.note(V.cell(c.pick(pt+Vector2(x-150,0),s)),3)
    drag(pt-Vector2(115,0),Vector2(230,0))
    var n:=s.orders.size()
    test(t.paused and n>1,"painted strip waits for Play")
    key(KEY_Z)
    test(s.orders.size()==n-1,"undo removes one pending square")
    key(KEY_O)
    await frames(22)
    key(KEY_O)
    var pending:=s.orders.size()
    key(KEY_T)
    await frames(46)
    var pin:=s.snapshot()
    click("play")
    await frames(255)
    test(t.testing and s.finished>1 and s.orders.size()<pending,"time trial takes over unfinished work")
    key(KEY_BACKSPACE)
    await settle_pin()
    test(s.snapshot()==pin and s.orders.size()==pending,"restore unfinished strip at pin")
    print("CHECK ",count," dig checks")
    game.finish(2 if failed else 0)
