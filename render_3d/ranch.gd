extends Node3D
## Derived scene cache. The minute ledger owns all effects and payouts.
## A seek or load can replace the whole ledger without replaying visuals.
const P:=preload("res://sim/pasture.gd")
const V:=preload("res://sim/valley.gd")
const W:=preload("res://sim/walk.gd")
const J:=preload("res://render_3d/joinery.gd")
const Byre:=preload("res://render_3d/byre.gd")
const Animal:=preload("res://render_3d/stock_animal.gd")
const Builder:=preload("res://render_3d/walker.gd")
const Grove:=preload("res://render_3d/orchard.gd")
const Crops:=preload("res://render_3d/crops.gd")
var last_fields:P
var revision:=-1
var frames:Array[MeshInstance3D]=[]
var groups:Array[Array]=[]
var nursery:Array[Animal]=[]
var workers:Array[Builder]=[]
var phase:=0.
var ghost:=MeshInstance3D.new()
var marker:=StandardMaterial3D.new()
var warning:=StandardMaterial3D.new()
var previous:Dictionary[MeshInstance3D,Material]={}
var obscuring:Array[Node3D]=[]
var last_plan:=PackedInt64Array()
var elapsed:=0.

func _ready()->void:
    marker.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    marker.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    marker.cull_mode=BaseMaterial3D.CULL_DISABLED
    ghost.material_override=marker
    ghost.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    ghost.hide()
    add_child(ghost)
    warning.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    warning.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    warning.render_priority=4
    warning.no_depth_test=true
    warning.cull_mode=BaseMaterial3D.CULL_DISABLED

func clear_preview()->void:
    ghost.hide()
    for tree:Node3D in obscuring:
        if is_instance_valid(tree):tree.show()
    obscuring.clear()
    for m:MeshInstance3D in previous:
        if is_instance_valid(m):m.material_overlay=previous[m]
    previous.clear()
    last_plan.clear()

func flash(root:Node3D)->void:
    var parts:=root.find_children("*","MeshInstance3D",true,false)
    if root is MeshInstance3D:parts.append(root)
    for part:Node in parts:
        var m:=part as MeshInstance3D
        previous[m]=m.material_overlay
        m.material_overlay=warning

func preview(w:W,g:Grove,c:Crops,k:int,p:Vector2,f:int,turn:int,roof:int,dt:float)->void:
    elapsed+=dt
    warning.albedo_color=Color(1.,.016,.019,.59+.39*sin(elapsed*9.))
    var key:=PackedInt64Array([k,V.cell(p),f,turn,roof])
    if key==last_plan:return
    clear_preview()
    last_plan=key
    var layout:=P.new()
    layout.add(k,p,f,w.minute,turn,roof)
    ghost.mesh=Byre.new().shelter(layout.pens[0],3)
    ghost.position=V.point(p)
    ghost.rotation.y=P.axis(turn)
    ghost.show()
    marker.albedo_color=Color("8bf7d475") if w.site_issue(k,p,turn)=="" else Color("ffa05282")
    var losses:=w.to_clear(k,p,turn)
    # Open the canopy locally while sighting a building. Picking a
    # different site or leaving the tool restores it immediately.
    for q:Vector2 in g.trees:
        if g.trees[q].visible and not losses.has(q) and q.distance_squared_to(p)<121.:
            obscuring.append(g.trees[q])
            g.trees[q].hide()
    for q:Vector2 in losses:
        if g.trees.has(q):flash(g.trees[q])
        if c.wall_plants.has(q):flash(c.wall_plants[q])
        var i:=w.garden.sites.find(q)
        if i>0 and i<=c.models.size():flash(c.models[i-1])
        for seed:MeshInstance3D in c.seeds:
            if seed.visible and Vector2(seed.position.x,seed.position.z).distance_squared_to(q)<.01:flash(seed)

func implement(arm:Node3D,name_id:String,b:J)->void:
    var prop:=MeshInstance3D.new()
    prop.mesh=b.bake()
    prop.name=name_id
    prop.position=Vector3(.044,-.415,-.135)
    arm.add_child(prop)

func builder()->Builder:
    var person:=Builder.new()
    add_child(person)
    person.setup(true)
    var hammer:=J.new()
    hammer.rod(Vector3.DOWN*.12,Vector3.UP*.417,.031,"af7648")
    hammer.box(Vector3.UP*.386,Vector3(.112,.125,.294),"55616a")
    implement(person.arms[1],"Hammer",hammer)
    var axe:=J.new()
    axe.rod(Vector3.DOWN*.19,Vector3.UP*.56,.034,"aa612c")
    axe.box(Vector3(0,.478,-.094),Vector3(.103,.199,.286),"c3cecf")
    axe.box(Vector3(0,.478,-.237),Vector3(.056,.232,.047),"68777a")
    implement(person.arms[1],"Axe",axe)
    var ruler:=J.new()
    ruler.box(Vector3.ZERO,Vector3(1.34,.122,.079),"dba66b")
    for i:int in 16:ruler.box(Vector3(-.62+.081*i,0,-.041),Vector3(.009,.079,.009),"673929")
    implement(person.arms[0],"Plank",ruler)
    return person

func rebuild(w:W,g:Grove)->void:
    for frame:MeshInstance3D in frames:frame.queue_free()
    for group:Array in groups:
        for a:Animal in group:a.queue_free()
    for person:Builder in workers:
        if is_instance_valid(person):person.queue_free()
    for lamb:Animal in nursery:lamb.queue_free()
    nursery.clear()
    frames.clear()
    groups.clear()
    workers.clear()
    last_fields=w.holding.fields
    revision=last_fields.revision
    for q:Vector2 in g.trees:g.trees[q].visible=not last_fields.removed(q)
    g.cleared_by=last_fields
    for row:PackedInt64Array in last_fields.pens:
        var frame:=MeshInstance3D.new()
        add_child(frame)
        frame.position=V.point(P.site(row))
        frame.rotation.y=P.axis(row[P.TURN])
        frames.append(frame)
        groups.append([])
        workers.append(null)

func work(row:PackedInt64Array,j:int,stage:int,dt:float)->void:
    var man:=workers[j]
    if not man:
        man=builder()
        workers[j]=man
    var k:=row[P.KIND]
    var angle:=P.axis(row[P.TURN])
    var cutting:=stage==0 and row[P.TIMBER]>0
    var measure:=stage==1 or (stage==0 and not cutting)
    var x:=.08*sin(phase*1.77) if cutting else .63*sin(phase*1.77)
    var q:=P.pivot(k)+Vector2(x,1.72 if cutting else (1.32 if stage!=1 else 1.52))
    man.move_to(P.site(row)+q.rotated(-angle),Vector2(.56*cos(phase*1.77),0),dt)
    man.rotation.y=angle
    var beat:=sin(phase*(5.7 if cutting else 8.1))
    man.arms[1].rotation.x=1.1+beat*.95
    man.arms[0].rotation.x=1.06+.36*cos(phase*2.4) if measure else .36
    man.rig.rotation.x=-.18*(beat+1.)
    (man.arms[1].get_node("Hammer") as MeshInstance3D).visible=not measure and not cutting
    (man.arms[1].get_node("Axe") as MeshInstance3D).visible=cutting
    (man.arms[0].get_node("Plank") as MeshInstance3D).visible=measure

func livestock(row:PackedInt64Array,j:int,w:W,dt:float)->void:
    var group:=groups[j]
    var k:=row[P.KIND]
    var p:=P.site(row)
    var r:=P.span(k)
    var turn:=P.axis(row[P.TURN])
    # The smallholding rig takes the flock through its gate on release.
    if k==P.DUCK:
        for bird:Animal in group:bird.visible=w.holding.release!=w.day()
        if w.holding.release==w.day():return
    if group.is_empty():
        for i:int in (7 if k==P.BEE else (4 if k in [P.DUCK,P.SHEEP] else (3 if P.bird(k) and k!=P.PEAFOWL else 2))):
            var a:=Animal.new()
            a.make(k,i)
            add_child(a)
            group.append(a)
    var hour:=posmod(w.minute,1440)
    var resting:=hour<360 or hour>1170 or row[P.REST]!=0
    if k==P.BEE:
        var flower:=w.forage_flower(p)
        var fly:=not resting and w.air().temp>11. and w.air().gust<12.
        var end:=V.point(w.garden.sites[flower],.91) if flower>=0 else V.point(p+Vector2(1.8,1.6),1.2)
        for i:int in group.size():
            var bee:Animal=group[i]
            bee.visible=fly
            if not fly:continue
            var u:=phase+i*1.31
            var q:=V.point(p,1.).lerp(end,.5-.5*cos(u*.68))
            bee.animate(q+Vector3(sin(4.*u)*.25,.29*sin(3.*u),.36*cos(2.*u)),dt,false,false,true)
        return
    var leader:=Vector2.ZERO
    var cycle:=fposmod(phase+j*3.49,25.)
    for i:int in group.size():
        var a:Animal=group[i]
        var sign_x:=-1. if i==0 else 1.
        var u:=phase*.47+i*2.18
        var q:=Vector2(cos(u)*1.39,.55+sin(u*.83)*1.16)
        var dip:=false
        var airborne:=false
        var lift:=.0
        if i:
            # Keep companions loosely grouped and yield to their neighbours.
            q=q.lerp(leader,.29)
            var gap:=.62 if P.bird(k) else 1.17
            for m:int in i:
                var other:Animal=group[m]
                var nearby:=(Vector2(other.position.x,other.position.z)-p).rotated(turn)
                if q.distance_to(nearby)<gap:
                    q=nearby+Vector2(sign_x,0).rotated(.31*i)*gap
        if resting:
            q=Vector2((i-.5*(group.size()-1))*.67,-r+1.53)
            dip=true
        elif cycle<5. and row[P.WATER]:
            q=Vector2(r-1.66-.19*i,-.31+i*(.77 if P.bird(k) else 1.52))
            dip=true
        elif cycle<12.:
            dip=true
            if k==P.GOAT and not i:
                q=Vector2(-1.,0)
                lift=.414
            elif k in [P.DUCK,P.GOOSE,P.BUFFALO]:
                q=Vector2(-1.+sign_x*.34,.68+.29*cos(u))
                lift=.079
            else:
                var crop:=w.garden.nearest(p,r-.64)
                if crop>=0:q=(w.garden.sites[crop]-p).rotated(turn)+Vector2(.43*sign_x,0)
        elif cycle<17. and i:
            q=leader+Vector2(1.08,.41*sign_x)
        q=q.clamp(Vector2(-r+.79,-r+1.94),Vector2(r-1.48,r-.72))
        if i and k==P.SHEEP:
            # Four sheep cannot drink at the same time. Check positions
            # after clamping to the rail, where the last pair used to stack.
            var free:=q
            var best:=-INF
            for spot:int in 13:
                var option:=q if not spot else Vector2(-1.81+(spot-1)%4*1.01,-.84+floori((spot-1)/4.)*1.32)
                var gap:=1.15
                for m:int in i:
                    var other:Animal=group[m]
                    var local:=(Vector2(other.position.x,other.position.z)-p).rotated(turn)
                    gap=minf(gap,local.distance_to(option))
                if not spot and gap>.94:break
                var score:=gap-.119*option.distance_to(q)
                if score>best:
                    free=option
                    best=score
            q=free
        if not i:leader=q
        if not i and row[P.LOOSE]:
            # An open run gives ranging birds a foraging circuit. Ground
            # animals stay near their own gate, even at the map boundary.
            var radius:=2.79 if P.ranging(k) else 1.94
            q=Vector2(radius*sin(.71*u),r+1.21+.52*cos(u))
            dip=sin(u)>.2
            resting=false
            var z:=(Vector2(a.position.x,a.position.z)-p).rotated(turn).y
            airborne=P.bird(k)
            lift=(P.HEIGHTS[row[P.FENCE]]+.51)*maxf(0.,1.-absf(z-r)*.74)
        var target:=p+q.rotated(-turn)
        target=target.clamp(Vector2(-39,-39),Vector2(39,39))
        a.animate(V.point(target,.012+lift),dt,dip,resting,airborne)

    if k==P.SHEEP:
        var mother:Animal=group[1]
        follow_ewe(w,row,mother,group,dt,resting)

# Young follow the second ewe. The first may go missing. Keep offsets in
# local pen space, so a quarter turn still keeps a lamb inside its gate.
func follow_ewe(w:W,row:PackedInt64Array,mother:Animal,group:Array,dt:float,resting:bool)->void:
    var family:=w.holding.lambing
    var number:=family.count(w.minute)
    while nursery.size()>number:
        nursery[-1].queue_free()
        nursery.remove_at(nursery.size()-1)
    while nursery.size()<number:
        var animal:=Animal.new()
        animal.make(P.SHEEP,3+nursery.size())
        nursery.append(animal)
        add_child(animal)
    if not number:return
    var centre:=P.site(row)
    var turn:=P.axis(row[P.TURN])
    var side:=P.span(P.SHEEP)
    var local:=(Vector2(mother.position.x,mother.position.z)-centre).rotated(turn)
    for i:int in number:
        var lamb:=nursery[i]
        var u:=phase+i*2.52
        var near:=family.age(w.minute)<42
        var q:=local
        var best:=-INF
        # Favour the open side of the fold. When the ewe drinks, the
        # trough and her neighbours can otherwise hide the entire litter.
        for j:int in 12:
            var bearing:=(j+.5)*TAU/12.
            var option:=local+Vector2.from_angle(bearing)*(.91+.13*sin(u*1.6)+.25*i)
            option=option.clamp(Vector2(.59-side,1.92-side),Vector2(side-1.38,side-.64))
            var trial:=centre+option.rotated(-turn)
            var clear:=1.12
            for adult:Animal in group:
                clear=minf(clear,trial.distance_to(Vector2(adult.position.x,adult.position.z)))
            if i:
                var sibling:=nursery[0].position
                clear=minf(clear,trial.distance_to(Vector2(sibling.x,sibling.z)))
            var score:=clear+.082*(option.y-local.y)-.045*(option.x-local.x)
            if lamb.initialized:score-=.06*trial.distance_to(Vector2(lamb.position.x,lamb.position.z))
            if score>best:
                best=score
                q=option
        var target:=centre+q.rotated(-turn)
        var spring:=sin(PI*clampf(fposmod(u,4.38)/.38,0.,1.)) if near and not resting else 0.
        lamb.scale=Vector3.ONE*family.stature(w.minute)
        lamb.animate(V.point(target,.012),dt,not near and cos(u)>.3,resting,false)
        lamb.position.y=V.point(Vector2(lamb.position.x,lamb.position.z),.012+spring*.175).y
        lamb.rotation.z=.112*spring
        if near:lamb.neck.rotation.x=.19+.18*sin(u*4.)

func sync(w:W,g:Grove,dt:float)->void:
    var yards:=w.holding.fields
    if yards!=last_fields or revision!=yards.revision:rebuild(w,g)
    phase+=dt
    for j:int in yards.pens.size():
        var row:=yards.pens[j]
        var stage:=P.stage(row,w.minute)
        var frame:=frames[j]
        var tag:=stage*2+int(row[P.WATER]>0)
        if frame.get_meta("step",-1)!=tag:
            frame.mesh=Byre.new().shelter(row,stage)
            frame.set_meta("step",tag)
        if stage==3:
            if workers[j]:
                workers[j].queue_free()
                workers[j]=null
            livestock(row,j,w,dt)
        else:work(row,j,stage,dt)
