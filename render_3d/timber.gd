extends Node3D
## Cosmetic movement follows the recorded cut. Restoring a snapshot rebuilds
## the crown from its dates without replaying the fall or paying a second time.
const J:=preload("res://render_3d/joinery.gd")
const P:=preload("res://sim/pollard.gd")
const W:=preload("res://sim/walk.gd")
const V:=preload("res://sim/valley.gd")
const Age:=preload("res://sim/tree_age.gd")
const Season:=preload("res://sim/season.gd")
const Cut:=preload("res://sim/cutting.gd")
signal cue(id:String)

class WoodStand:
    var base:=Node3D.new()
    var stem:MeshInstance3D
    var arms:Array[MeshInstance3D]=[]
    var species:String
    var seen:=0
    var season:=-1

class Fall:
    var node:=Node3D.new()
    var arm:bool
    var axis:Vector3
    var outward:Vector3
    var origin:Vector3
    var probes:=PackedVector3Array()
    var clock:=0.
    var tilt:=0.
    var speed:=0.
    var rush:=false
    var landed:=-1.
    var bounce:=0.
    var settled:=false
    var chips:Array[MeshInstance3D]=[]

var trees:Dictionary[Vector2,WoodStand]={}
var falls:Array[Fall]=[]
var shapes:Dictionary[String,ArrayMesh]={}
var serial:=0
var holding:W.Holding
var minute:=-1

static func spray(m:J,centre:Vector3,r:Vector3,shade:String,light:String,turn:float)->void:
    var bottom:=centre-Vector3.UP*r.y*.76
    var top:=centre+Vector3.UP*r.y
    for n:int in 7:
        var a:=turn+n*TAU/7.
        var b:=turn+(n+1)*TAU/7.
        var p:=centre+r*Vector3(cos(a),-.22+.11*sin(3.*a),sin(a))
        var q:=centre+r*Vector3(cos(b),-.22+.11*sin(3.*b),sin(b))
        var u:=centre+r*Vector3(.81*cos(a+.32),.45,.81*sin(a+.32))
        var v:=centre+r*Vector3(.81*cos(b+.32),.45,.81*sin(b+.32))
        m.tri(bottom,q,p,shade)
        m.tri(p,q,u,shade)
        m.tri(u,q,v,light if n%3 else shade)
        m.tri(u,v,top,light)

static func branch(m:J,id:String,arm:int,bark:String,season:int)->void:
    var tall:=1. if id=="hazel" else (1.42 if id=="alder" else 1.25)
    var gold:=id=="hazel"
    var droop:=id=="willow"
    var shade:="5c7832" if gold else ("4f7960" if droop else "305940")
    var light:="a4b843" if gold else ("89a963" if droop else "628d3e")
    var flush:="ccba4f" if gold else ("b2c979" if droop else "93aa46")
    if season==1:
        shade="a25b25" if gold else "77662e"
        light="da8e32" if gold else "b09139"
        flush="efbd4c"
    var knot:=Vector3(.39,.52*tall,.11*cos(arm*1.4))
    m.cone(Vector3.ZERO,knot,.072,.051,bark)
    m.rod(Vector3.LEFT*.009,Vector3.RIGHT*.014,.061,"efcc8c")
    for k:int in 5:
        var phi:=arm*2.31+k*2.4
        var end:=Vector3(.65+.38*cos(phi),(.72+.25*k+.11*sin(phi))*tall,.43*sin(phi))
        var fork:=knot.lerp(end,.58)+Vector3(-.11,.03,.05)
        m.cone(knot,fork,.039,.026,bark,6)
        m.cone(fork,end,.027,.011,"79533a",5)
        var side:=end+Vector3(.24,.11,.17*cos(phi))
        m.cone(fork,side,.018,.006,bark,5)
        if season==2:
            for j:int in 3:
                var bud:=end+Vector3(.18*cos(phi+j*2.),.12+.036*j,.18*sin(phi+j*2.))
                m.cone(end,bud,.009,.003,bark,4)
                if gold:m.cone(bud,bud-Vector3.UP*.085,.012,.008,"b79244",4)
            continue
        spray(m,end,Vector3(.45,.42*tall,.46),shade,light,phi)
        spray(m,side,Vector3(.36,.34,.37),light,flush if k%2 else light,phi+.5)
        if droop:
            for a:int in 4:
                var at:=side+Vector3(.18,0.,.11*(a-2))
                var tip:=at+Vector3(.13,-.75-.26*sin(a+phi),-.09)
                m.cone(at,tip,.017,.003,"a3ac58",4)
                for j:int in 5:
                    var stem:=at.lerp(tip,.2*j)
                    m.tri(stem,stem+Vector3(.043,-.18,.06),stem+Vector3(-.02,-.31,.08),light)
        elif gold:
            for i:int in 2:
                var seed:=side+Vector3(.09*i,-.24,.13)
                m.cone(seed,seed+Vector3(.01,-.105,.03),.044,.022,"c99047",5)

func shape(id:String,part:int,season:int=0)->ArrayMesh:
    var key:=id+str(part)+"_"+str(season)
    if shapes.has(key):return shapes[key]
    var m:=J.new()
    var bark:="67412c" if id=="hazel" else ("77604b" if id=="willow" else "483c31")
    if part==-2:
        m.cone(Vector3.DOWN*.14,Vector3.UP*P.LOW,.225,.151,bark,10)
        m.rod(Vector3.UP*P.LOW,Vector3.UP*(P.LOW+.004),.133,"d7a469",10)
        m.rod(Vector3.UP*P.LOW,Vector3.UP*(P.LOW+.007),.085,"f1cd87",10)
        for j:int in 5:
            var tip:=Vector3.RIGHT.rotated(Vector3.UP,j*1.257)*.4
            m.cone(Vector3.UP*.24,tip-Vector3.UP*.05,.115,.047,bark,6)
    elif part==-1:
        var fork:=Vector3.UP*.97+Vector3(.034,0.,-.032)
        m.cone(Vector3.UP*P.LOW,fork,.152,.125,bark,10)
        m.cone(fork,Vector3.UP*1.82,.125,.119,bark,10)
        for k:int in 7:
            var side:=Vector3.RIGHT.rotated(Vector3.UP,k*.897)
            m.cone(Vector3.UP*.4+side*.142,fork+side*.118,.017,.012,"845638",4)
            m.cone(fork+side*.118,Vector3.UP*1.73+side*.11,.012,.01,"845638",4)
        for i:int in P.COUNT:
            var dir:=Vector3.RIGHT.rotated(Vector3.UP,-i*PI*.5)
            var start:=Vector3.UP*P.union_height(i)
            m.cone(start-Vector3.UP*.078,start+dir*.21,.11,.073,bark)
            m.rod(start+dir*.207,start+dir*.219,.062,"f6d395")
        m.rod(Vector3.UP*1.82,Vector3.UP*1.824,.10,"ecc489")
    elif part==P.COUNT:
        m.cone(Vector3.ZERO,Vector3(.06,.025,.151),.024,.002,"dbad6b",4)
    else:branch(m,id,part,bark,season)
    shapes[key]=m.bake()
    return shapes[key]

func mesh_node(parent:Node3D,mesh:ArrayMesh)->MeshInstance3D:
    var n:=MeshInstance3D.new()
    n.mesh=mesh
    parent.add_child(n)
    return n

func grow(w:W,p:Vector2,id:String,born:int,size:float,when:int)->void:
    var day:=Season.day_of_year(when)
    var leaf_state:=2 if day<74 or day>320 else (1 if day>=272 else 0)
    if trees.has(p) and trees[p].species!=id:
        trees[p].base.queue_free()
        trees.erase(p)
    if not trees.has(p):
        var t:=WoodStand.new()
        trees[p]=t
        t.species=id
        t.season=leaf_state
        add_child(t.base)
        mesh_node(t.base,shape(id,-2))
        t.stem=mesh_node(t.base,shape(id,-1))
        t.stem.rotation.y=-P.direction(p,0).angle()
        for i:int in P.COUNT:
            var arm:=mesh_node(t.base,shape(id,i,leaf_state))
            t.arms.append(arm)
            var dir:=P.direction(p,i)
            arm.position=Vector3(dir.x*.21,P.union_height(i),dir.y*.21)
            arm.rotation.y=-dir.angle()
    var tree:=trees[p]
    tree.seen=serial
    if tree.season!=leaf_state:
        tree.season=leaf_state
        for i:int in P.COUNT:tree.arms[i].mesh=shape(id,i,leaf_state)
    tree.base.position=V.point(p,w.water.offset(p))
    tree.base.scale=Vector3.ONE*(.29+.71*size)
    if born>=0 and id!="hazel":
        var age:=Age.growth(id,0,Age.seasons(when)-Age.seasons(born))
        tree.base.scale*=age
    tree.stem.visible=size>.065
    for k:int in P.COUNT:
        var progress:=w.holding.pollards.fraction(p,born,k,w.minute)
        tree.arms[k].visible=tree.stem.visible and progress>.004
        if tree.arms[k].visible:tree.arms[k].scale=Vector3.ONE*progress

func carry(f:Fall,n:MeshInstance3D)->void:
    var copy:=mesh_node(f.node,n.mesh as ArrayMesh)
    copy.global_transform=n.global_transform
    n.visible=false
    # The bole mesh begins partway up its local Y axis. Its origin is
    # underground after rotating. Probe the actual cut plane instead.
    f.probes.append(Vector3.ZERO if copy.position.y<0. else copy.position)
    if n.mesh:
        var bounds:=n.mesh.get_aabb()
        # Branch tips compress through the outer leaves on contact.
        for side:int in [3,7]:
            f.probes.append(copy.transform*(bounds.get_endpoint(side)*.92))

func drop(p:Vector2,limb:int,forward:Vector2)->Vector3:
    if not trees.has(p):return V.point(p,P.LOW)
    var tree:=trees[p]
    var f:=Fall.new()
    f.arm=limb>=0
    var dir:=P.direction(p,limb) if f.arm else forward.rotated(.12*sin(p.x*3.))
    f.outward=Vector3(dir.x,0.,dir.y).normalized()
    f.axis=Vector3.UP.cross(f.outward)
    f.origin=tree.arms[limb].global_position if f.arm else tree.base.to_global(Vector3.UP*P.LOW)
    add_child(f.node)
    f.node.global_position=f.origin
    f.speed=.85 if f.arm else .39
    if f.arm:carry(f,tree.arms[limb])
    else:
        carry(f,tree.stem)
        f.probes.append(Vector3.UP*1.44*tree.base.scale.y)
        for n:MeshInstance3D in tree.arms:
            if n.visible:carry(f,n)
    if falls.size()>=12:
        falls[0].node.queue_free()
        falls.remove_at(0)
    falls.append(f)
    cue.emit("limb_snap" if f.arm else "trunk_crack")
    return f.origin

func ground(v:Vector3)->float:
    return V.track_height(Vector2(v.x,v.z))

func advance(f:Fall,dt:float)->void:
    f.clock+=dt
    if not f.rush and f.clock>=(.16 if f.arm else .31):
        f.rush=true
        cue.emit("limb_rush" if f.arm else "trunk_rush")
    var c:=f.clock
    var offset:=Vector3.ZERO
    if f.landed<0.:
        # The last fibres of a bole act as a hinge. A lighter branch pulls
        # away from the collar and falls freely after its first short tug.
        f.speed+=dt*(3.8 if f.arm else .48+6.4*sin(f.tilt))
        f.tilt+=dt*f.speed
        var loose:=maxf(0.,c-(.16 if f.arm else .86))
        offset=f.outward*(loose*(1.05 if f.arm else .5))-Vector3.UP*4.905*loose*loose
        f.node.global_position=f.origin+offset
        f.node.basis=Basis(f.axis,f.tilt)*Basis(Vector3.UP,.12*sin(c*4.))
        var gap:=INF
        var point:=f.origin
        for probe:Vector3 in f.probes:
            var pos:=f.node.to_global(probe)
            var clearance:=pos.y-ground(pos)-.075
            if clearance<gap:
                gap=clearance
                point=pos
        if gap<=0. and f.rush:
            f.landed=c
            f.node.position.y-=gap
            f.origin=f.node.global_position
            f.bounce=minf(.17,.032*f.speed)
            for j:int in (7 if f.arm else 16):
                var chip:=mesh_node(f.node,shape("chips",P.COUNT))
                chip.global_position=point
                f.chips.append(chip)
            cue.emit("limb_land" if f.arm else "trunk_land")
    else:
        var elapsed:=c-f.landed
        var hop:=absf(sin(elapsed*14.))*exp(-elapsed*5.6)
        f.node.global_position=f.origin+Vector3.UP*f.bounce*hop+f.outward*(.14*(1.-exp(-elapsed*5.)))
        f.node.basis=Basis(f.axis,f.tilt-.081*hop)*Basis(Vector3.UP,.12*sin(f.landed*4.))
        if elapsed>=.23 and not f.settled:
            f.settled=true
            cue.emit("twig_settle")
        for i:int in f.chips.size():
            var chip:=f.chips[i]
            if not chip.visible:continue
            var v:=Vector3(cos(i*2.4),1.4+.32*(i%6)-9.81*elapsed,sin(i*2.4))
            chip.global_position+=v*dt
            chip.rotate_x(dt*9.)
            if elapsed>.16 and chip.global_position.y<ground(chip.global_position):chip.visible=false
        if elapsed>2.75:
            f.node.scale=Vector3.ONE*maxf(.001,1.-smoothstep(2.75,3.58,elapsed))

const Sprouts:=preload("res://sim/sprouts.gd")
func sync(w:W,c:Cut,dt:float,sprouts:Sprouts=null)->void:
    var projected:=sprouts!=null and sprouts.active
    var when:=sprouts.minute(w.minute) if projected else w.minute
    if holding!=w.holding or minute>w.minute or w.minute-minute>1440:
        for f:Fall in falls:f.node.queue_free()
        falls.clear()
        holding=w.holding
    minute=w.minute
    serial+=1
    for j:int in c.sites.size():
        if c.kinds[j]==4 and c.standing(w,j):
            grow(w,c.sites[j],"hazel",-1,c.regrowth(w,j),when)
    var g:=w.garden
    for i:int in range(1,g.sites.size()):
        if not P.species(g.card(i).id):continue
        var age:=sprouts.age(g,i,w.minute) if projected else g.ages[i]
        if age>=g.card(i).levels[4]:grow(w,g.sites[i],g.card(i).id,g.planted_at[i],1.,when)
    for key:Vector2 in trees.keys():
        if trees[key].seen!=serial:
            trees[key].base.queue_free()
            trees.erase(key)
    if dt<=0.:return
    var steps:=maxi(1,ceili(dt*90.))
    for i:int in range(falls.size()-1,-1,-1):
        var f:=falls[i]
        for j:int in steps:advance(f,dt/steps)
        if f.clock>5.8 or (f.landed>=0. and f.clock-f.landed>=3.58):
            f.node.queue_free()
            falls.remove_at(i)
