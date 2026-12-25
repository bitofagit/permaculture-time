extends "res://tests/controls.gd"
## Survey actual collision data, independent of the ornamental stone meshes.
const R:=V.Reach
func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.captured=true
    game.skip_exit_save=true
    game.away=false
    game.start_files(OS.get_user_data_dir().path_join("test-farms/gates-"+str(Time.get_ticks_usec())))
    var estate:=game.estate
    var d:=estate.intakes
    print("WALLS ",d.metres," m, ",d.gates.size()," gates")
    check(d.metres>1350. and d.gates.size()>=18,"Intake network built")
    for p:Vector2 in d.gates:
        check(estate.passable(p,.87),"Gate clearance "+str(p))
    var wall:=Vector2(-130,8)
    check(not estate.passable(wall,.29),"Stone face blocks walking")
    game.travel(wall)
    check(game.save_present("one"),"Simulate old boots on new masonry")
    game.files.scan()
    check(game.load_present("one") and game.state.player.distance_to(wall)<2. and estate.passable(game.state.player,.29),"Restore onto verge")
    var clash:=PackedVector2Array()
    for i:int in 901:
        var x:=18.+i*.1
        var p:=R.ORIGIN+Vector2(x,R.T.market_path(x))
        if not estate.passable(p,.63):
            if clash.is_empty() or clash[-1].distance_to(p)>1.:print("TOUCH ",p)
            clash.append(p)
    if not clash.is_empty():print("ROUTE ",clash[0]," to ",clash[-1])
    check(clash.is_empty(),"Market path to the packhorse crossing")
    for x:int in range(-105,-72):check(estate.passable(Vector2(x,28.+3.*sin((-x-73.)*.12)),.63),"Barn approach "+str(x))
    # Walkable one-metre grid. Four-connected flood exposes sealed pens
    # even when a corner happens to be passable on a diagonal.
    var width:=409
    var mask:=PackedByteArray()
    mask.resize(width*438)
    for i:int in mask.size():
        var p:=Vector2(i%width-280,floori(float(i)/width)-340.)
        if p.x in [-280.,128.] or p.y in [-340.,97.] or d.blocks_path(p,.32):mask[i]=1
    var wave:=PackedInt32Array([width+1])
    var head:=0
    while head<wave.size():
        var i:=wave[head]
        head+=1
        for t:int in [i-1,i+1,i-width,i+width]:
            if mask[t]!=0:continue
            mask[t]=2
            wave.append(t)
    for i:int in mask.size():
        if mask[i]==0:
            var p:=Vector2(i%width-280,floori(float(i)/width)-340.)
            if not d.blocks_path(p,1.8):
                check(false,"Closed at "+str(p))
                break
    check(not failed,"All sampled meadows have a way out")
    print("INTAKES ",passed," failed=",failed)
    game.finish(int(failed))
