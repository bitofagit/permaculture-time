extends "res://tests/controls.gd"
func run()->void:
    var w:=W.new()
    var a:=w.ings
    var pay:=0
    for i:int in 50:
        var p:=a.CENTRE+Vector2(0,-i)
        pay+=a.work(a.COMBINE,p,Vector2.UP,0)
    check(a.cut>0 and pay>0,"Grain enters the ledger")
    var cut:=a.cut
    for i:int in 50:
        var p:=a.CENTRE+Vector2(0,-i)
        pay+=a.work(a.COMBINE,p,Vector2.UP,0)
        a.work(a.TRACTOR,p,Vector2.UP,0)
    check(a.cut==cut and pay==floori(cut/20.) and a.sown>0,"No double payment on a second pass")
    var b:=W.Ings.new()
    check(W.Ings.valid(a.pack(),V.Reach.MIN,V.Reach.MAX),"Parcel validates")
    var copy:Array=bytes_to_var(var_to_bytes(a.pack()))
    b.unpack(copy)
    check(b.cut==a.cut and b.sown==a.sown and b.quality(50)>b.quality(0),"Cover crop improves soil over time")
    b.next_crop(365)
    check(b.cut==0 and b.humus>=18,"Fresh growing year")
    print("BOTTOMS ",passed," failed=",failed)
    quit(int(failed))
