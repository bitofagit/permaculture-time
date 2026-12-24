extends SceneTree
const W:=preload("res://sim/walk.gd")
const Drive:=preload("res://sim/shepherd.gd")
var failed:=0
var total:=0
var slowest:=0.

func check(ok:bool,what:String)->void:
    total+=1
    if not ok:
        failed+=1
        if failed<15:print("FAIL ",what)

func _initialize()->void:
    var w:=W.new()
    for fps:int in [24,30,60,120]:
        var dt:=1./fps
        for layout:int in 6:
            for gate:int in 3:
                for approach:int in 3:
                    var r:=Drive.new(w)
                    r.saved_moves=layout
                    r.lay_out()
                    r.choose(gate)
                    r.start()
                    var t:=0.
                    var legal:=true
                    while not r.home_gate() and t<32.:
                        var v:=Vector2.ZERO
                        if approach==1 and t<4.:
                            v=Vector2(cos(t*1.97),sin(t*1.6))
                        elif approach==2:
                            r.aim=r.approach
                        else:r.help=true
                        var before:=r.ewes.duplicate()
                        r.tick(dt,v)
                        for i:int in r.SIZE:
                            var p:=r.ewes[i]
                            if before[i].y>r.MID and p.y<=r.MID and absf(p.x-r.slot)>r.GAP:legal=false
                            if p.y<r.FENCE and absf(p.x-r.entry().x)>r.MOUTH:legal=false
                        t+=dt
                    check(r.home_gate() and r.count==6 and legal,str([fps,layout,gate,approach,r.count,r.ewes]))
                    slowest=maxf(slowest,t)
    print("DRIVES ",total," longest ",slowest," failed=",failed)
    quit(int(failed>0))
