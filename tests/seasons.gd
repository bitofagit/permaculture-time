extends SceneTree
const G:=preload("res://sim/garden.gd")
const W:=preload("res://sim/walk.gd")
const V:=preload("res://sim/valley.gd")
const S:=G.Season
var failed:=false
var total:=0

func check(value:bool,label:String) -> void:
    if not value:
        failed=true
        printerr("FAIL ",label)
    total+=1

func _initialize() -> void:
    var w:=W.new()
    var bean:=G.cards[G.ids["broad_bean"]]
    var april:=183*1440+W.START
    for sow:int in [W.START,april]:
        var last:=sow-1
        for k:int in 6:
            var at:=bean.estimate(sow,k)
            print(W.stamp(sow)," • ",bean.labels[k],"  ",W.stamp(at),"  day ",(at-sow)/1440.)
            check(at>last,"ordered phases")
            last=at
        var plot:=G.new(false)
        plot.plant(G.ids["broad_bean"],Vector2.ZERO,0)
        w.water.absorbed[V.cell(Vector2.ZERO)]=12000
        var planted:=sow
        for i:int in range(1,6):
            var date:=bean.estimate(sow,i)
            plot.advance(w.water,planted,date-planted-1)
            check(plot.stage(0)==i-1,"phase before threshold")
            plot.advance(w.water,date-1)
            check(plot.stage(0)==i,"enter phase on estimated minute")
            planted=date
        check(S.month(last) in [5,6,7],"early summer or summer beans")
    check(bean.estimate(april,1)>april+7*1440 and bean.estimate(april,1)<=april+21*1440,"spring shoot")
    check(bean.estimate(april,5)>=april+84*1440 and bean.estimate(april,5)<=april+112*1440,"spring crop")
    check(bean.estimate(W.START,5)>210*1440,"autumn sowing waits for spring")
    check(S.gain("bean",100*1440,20*1440,10)==0,"January growth paused")
    check(G.cards[0].estimate(W.START,5)>7*365*1440,"apple from planting takes years")
    for card:G.Card in G.cards:
        var prev:=-1
        for k:int in 6:
            var date:=card.estimate(W.START,k)
            check(date>prev and date<20*365*1440,"%s step %d in bounds"%[card.id,k])
            prev=date
        var days:=0
        var start:=32*1440-15
        for i:int in 60:days+=S.gain(card.season,start+i,1,10)
        check(days==S.gain(card.season,start,60,10),"hour matches minute rates")
        check(card.estimate(W.START,5)>30*1440,"no four-day crops")
    print(total," growing season checks passed" if not failed else " checks with failures")
    quit(2 if failed else 0)
