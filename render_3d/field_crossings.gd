extends RefCounted
## Draw all the banks as a single batch. All vertices are relative to the
## undisturbed soil, so a new crossing cannot lift the wall underneath it.
const V:=preload("res://sim/valley.gd")
const B:=V.Banks
const J:=preload("res://render_3d/joinery.gd")
const VERGE:Array[String]=["838044","8a8848","94964e","86884b","90924e","9c9755"]
const PLANK:Array[String]=["9b7148","a77e52","b49463","896644","bb9562"]

static func point(b:B.Bank,t:float,s:float)->Vector3:
    return V.point(b.at+b.normal*t+b.along*s,b.local_height(t,s))

static func draw(m:J)->void:
    var rand:=RandomNumberGenerator.new()
    rand.seed=6024
    for b:B.Bank in B.sites:
        if b.timber:deck(m,b,rand)
        else:bank(m,b,rand)

static func deck(m:J,b:B.Bank,rand:RandomNumberGenerator)->void:
    var u:=Vector3.UP
    var axis:=Vector3(b.along.x,0,b.along.y)
    for face:float in [-1.,1.]:
        # Two old bearers, then the broad boards, cleats and coach bolts.
        for s:float in [-1.12,1.12]:
            m.beam(point(b,face*b.run,s)-u*.14,point(b,face*.26,s)-u*.14,.154,"5b4831")
        for j:int in 11:
            var along:=(j-5.)*.296
            var toe:=face*(b.run+rand.randf_range(-.12,.15))
            var wood:=rand.randi_range(0,4)
            var start:=point(b,toe,along)-u*.048
            for k:int in 4:
                var end:=point(b,lerpf(toe,0.,(k+1)*.25),along)-u*.048
                m.prism(start,end,axis*.143,u*.058,PLANK[wood])
                start=end
        for k:int in 5:
            var t:=face*(.3+k*.88)
            var a:=point(b,t,-1.52)+u*.029
            var c:=point(b,t,1.52)+u*.029
            m.prism(a,c,Vector3(b.normal.x,0,b.normal.y)*.052,u*.029,"765437")
            for f:float in [.13,.87]:
                var nail:=a.lerp(c,f)
                m.rod(nail,nail+u*.042,.023,"433f38",5)

static func bank(m:J,b:B.Bank,rand:RandomNumberGenerator)->void:
    # Two faded ruts, a grassy central strip and scattered tufts make a
    # route legible at speed, even when driving back towards the house.
    for j:int in 20:
        var t:=b.run*(j*.1-1.)
        for k:int in 16:
            var s:=b.width*(k*.125-1.)
            var a:=point(b,t,s)
            var c:=point(b,t+b.run*.1,s)
            var d:=point(b,t+b.run*.1,s+b.width*.125)
            var e:=point(b,t,s+b.width*.125)
            var colour:String=VERGE[rand.randi_range(0,VERGE.size()-1)]
            if k in [6,9]:colour="a58957" if j%3!=0 else "967946"
            m.tri(a,c,d,colour)
            m.tri(a,d,e,colour)
    for j:int in 42:
        var p:=point(b,rand.randf_range(-4.8,4.8),rand.randf_range(1.68,3.19)*(-1. if j%2 else 1.))
        wisps(m,p,rand)

static func wisps(m:J,p:Vector3,rand:RandomNumberGenerator)->void:
    for i:int in 4:
        var leaf:=Vector3.RIGHT.rotated(Vector3.UP,rand.randf()*TAU)
        m.tri(p-leaf*.055,p+leaf*.055,p+Vector3.UP*rand.randf_range(.16,.41)+Vector3(leaf.z,0,-leaf.x)*.11,"a89c56" if i%2 else "777c3d")

static func ragged(m:J,centre:Vector2,along:Vector2)->void:
    var rand:=RandomNumberGenerator.new()
    rand.seed=roundi(centre.length_squared())
    var across:=along.orthogonal()
    for signum:float in [-1.,1.]:
        # A lower course at the sheared end tapers into a pile of loose
        # facing stones. Keep a clear track through the middle.
        for j:int in 36:
            var dist:=rand.randf_range(1.73,3.36)
            var side:=rand.randf_range(-1.58,1.58)
            var p:=centre+along*signum*dist+across*side
            var foot:=V.point(p)
            if j%4==0:
                wisps(m,foot,rand)
                continue
            var h:=maxf(0.,.71-.58*absf(dist-2.93)-.64*absf(side))
            var rock:=foot+Vector3.UP*(h+.021)
            var v:=Vector3(along.x,0,along.y).rotated(Vector3.UP,rand.randf_range(-.63,.63))*.22
            v.y=rand.randf_range(-.106,.11)
            var off:=Vector3(v.z,0.,-v.x)*.63
            m.prism(rock-v,rock+v,off,Vector3.UP*.125,"918372" if j%2 else "716e61")
        for j:int in 14:
            var p:=centre+along*rand.randf_range(-1.67,1.67)+across*rand.randf_range(-1.22,1.22)
            var foot:=V.point(p)
            m.cone(foot-Vector3.UP*.06,foot+Vector3.UP*.052,.156,.075,"958b77",5)
