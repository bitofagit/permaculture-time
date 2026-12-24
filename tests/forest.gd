extends SceneTree
const G:=preload("res://sim/garden.gd")
func _initialize()->void:
    var g:=G.new(false)
    var tree:=G.ids["damson"]
    var bush:=G.ids["gooseberry"]
    var low:=G.ids["wild_garlic"]
    assert(g.plant(tree,Vector2.ZERO,5))
    assert(g.plant(bush,Vector2(2.,0.),1))
    var p:=Vector2(1.,1.)
    var point:=g.profile(G.cards[low],p)
    assert(point.mask==7 and point.change==5)
    assert(g.sites.size()==2 and g.structure[1]==0)
    assert(g.plant(low,p,0))
    assert(g.structure[1]==0)
    g.ages[2]=g.card(2).levels[1]
    g.refresh()
    assert(g.structure[1]==5)
    assert(g.profile(G.cards[G.ids["tomato"]],Vector2(1,0)).change==-10)
    assert(g.profile(G.cards[bush],Vector2(2.72,0)).change==-12)
    assert(g.profile(G.cards[low],Vector2(6,0)).mask==4)
    var old:=G.new(false)
    old.restore(g.pack())
    assert(old.structure==g.structure)
    assert(G.cards[G.ids["reed"]].band==1)
    assert(G.cards[G.ids["tomato"]].band==1)
    print("PASS forest structure, future and present, crowding, shade, reload and classifications")
    quit()
