extends SceneTree
const Garden:=preload("res://sim/garden.gd")
const W:=preload("res://sim/walk.gd")
const Clock:=preload("res://sim/timeline.gd")
const V:=preload("res://sim/valley.gd")
var n:=0
var failed:=false

func check(ok:bool,label:String) -> void:
    if not ok:
        printerr("FAIL ",label)
        failed=true
    else:n+=1

func cases() -> void:
    var rows:Array=JSON.parse_string(FileAccess.get_file_as_string("res://tests/companion_cases.json"))
    check(rows.size()==25,"fixture count")
    for row:Array in rows:
        var g:=Garden.new(false)
        var layout:String=row[4]
        var origin:=Vector2(37,37) if layout=="edge" else Vector2.ZERO
        var core:int=Garden.ids[row[1]]
        var a:int=Garden.ids[row[2]]
        var two:bool=row[3]!="none"
        check(g.plant(core,origin,5),"place core")
        if layout!="missing":
            check(g.plant(a,origin+Vector2.LEFT*(8. if layout=="far" else 1.),1),"first partner")
        if two:check(g.plant(Garden.ids[row[3]],origin+Vector2.UP,1),"second partner")
        if layout=="repeat":
            check(g.plant(a,origin+Vector2.RIGHT,1),"repeat partner")
            if two:check(g.plant(Garden.ids[row[3]],origin+Vector2.DOWN,1),"repeat companion")
        var expected:=Garden.cards[core].units+str(row[6]).to_int()
        check(g.rate(0)==str(row[5]).to_int() and g.yield_count(0)==expected,str(row))
        check(g.harvest(0)==expected and g.basket[core]==expected,"award once "+str(row))
    check(Garden.overlap(0,Vector2.ZERO,8,Vector2(3.1,0)) and not Garden.overlap(0,Vector2.ZERO,8,Vector2(3.101,0)),"touch versus miss")

func seek(clock:Clock,offset:int) -> void:
    clock.seek(offset)
    while clock.waiting:clock.seek_step()

func _initialize() -> void:
    cases()
    var w:=W.new()
    var g:=w.garden
    check(Garden.cards.size()==33 and Garden.ids.size()==33,"complete species list")
    for k:int in 33:
        var card:=Garden.cards[k]
        check(ResourceLoader.exists("res://art/crops/"+card.id+".glb"),card.id)
        for s:int in 6:
            var row:=Garden.new(false)
            check(row.plant(k,Vector2.ZERO,s) and row.stage(0)==s,card.id+" stage "+str(s))
    var bean:=Garden.ids["broad_bean"]
    var daikon:=Garden.ids["daikon"]
    var spot:=V.TREE+Vector2.RIGHT*1.5
    check(w.grow(bean,spot,1,true),"plant by hand")
    check(not w.grow(daikon,spot,1,true),"occupied ground")
    var saved:=w.snapshot()
    var t:=Clock.new(w)
    var idx:=V.cell(V.TREE+Vector2.DOWN*1.8)
    t.begin()
    check(not t.paint(idx,Garden.job(daikon,1)),"require survey")
    t.leave(false)
    w.note(idx,2)
    saved=w.snapshot()
    t.begin()
    check(t.paint(idx,Garden.job(daikon,1)) and not t.paint(idx,Garden.job(bean,1)),"plant order reservation")
    seek(t,120)
    var after:=w.snapshot()
    check(w.finished==1 and g.guild[0]==0 and g.discoveries()==1 and g.journal&(1<<11)!=0,"Nell makes Orchard Trinity")
    seek(t,60)
    seek(t,120)
    check(w.snapshot()==after,"one hour rewind and identical regrowth")
    t.leave(false)
    check(w.snapshot()==saved and g.guild[0]<0 and g.basket[0]==0,"discard restores plants and rewards")
    check(w.grow(daikon,V.position_of(idx),1,true) and g.yield_count(0)==27,"apple bonus")
    check(g.harvest(0)==27 and g.harvest(0)==0 and g.basket[0]==27,"no duplicate harvest")
    var second:=Clock.new(w)
    second.begin()
    seek(second,29)
    second.confirm=true
    second.leave(true)
    check(g.basket[0]==27 and g.guild[0]==0 and g.strain[1]>0,"basket preserved after adoption")
    var cell:=V.cell(spot)
    w.water.absorbed[cell]=8000
    var age:=g.ages[1]
    g.advance(w.water,0)
    check(g.ages[1]>age,"adequate moisture resumes growth")
    age=g.ages[1]
    w.water.surface[cell]=15000
    g.advance(w.water,0)
    check(g.ages[1]==age,"deep standing water pauses growth")
    var bed:=Garden.new(false)
    # The original timing case assumes a prepared bed. In meadow turf
    # this June sowing now misses that window (see seedbeds.gd).
    w.water.work(V.cell(Vector2.ZERO),4)
    bed.plant(bean,Vector2.ZERO,0)
    w.water.absorbed[V.cell(Vector2.ZERO)]=8000
    # Allow a cool spell beyond summer before testing harvest on this soil.
    var june:=244*1440
    bed.advance(w.water,june,5*1440)
    check(bed.stage(0)==0 and bed.harvest(0)==0,"day five remains below ground")
    bed.advance(w.water,june+5*1440,138*1440)
    check(bed.stage(0)==5 and bed.harvest(0)==10 and bed.kinds.is_empty(),"annual reaches harvest then frees its place")
    print(n," gardening checks passed")
    quit(2 if failed else 0)
