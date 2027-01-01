extends RefCounted
## The housing of a drawing rig and an animal's address are independent.
## Keep the original fourteen home ranges, then thin out over the moor.
## Remember any ranges left behind. Recycle only beyond the far fog.
const Guest:=preload("res://render_3d/visitors.gd")
const T:=preload("res://sim/trails.gd")
const Country:=preload("res://render_3d/marches.gd")
const Reach:=preload("res://sim/reach.gd")
const ENTER:=176.
const RELEASE:=199.
var memory:Dictionary[int,PackedFloat64Array]={}
var used:Dictionary[int,Guest]={}
var spare:Array[Guest]=[]
var anchor:=Vector2.INF

func mark(i:int,j:int)->int:
    if absi(i)<=15 and absi(j)<=15:return 100+(i+16)*33+j+16
    return 1200+(i+21)*43+j+21

func occupant(all:Array[Guest],parent:Node3D,id:int,kind:int,p:Vector2)->void:
    if used.has(id):return
    var g:Guest
    for i:int in spare.size():
        if spare[i].species==kind:
            g=spare[i]
            spare.remove_at(i)
            break
    var phase:=fposmod(id*1.792,89.)
    if not g:
        g=Guest.new()
        parent.add_child(g)
        g.setup(kind,p,phase)
    g.occupy(id,p,phase)
    if memory.has(id):
        g.recall(memory[id])
        memory.erase(id)
    used[id]=g
    all.append(g)

func retire(guest:Guest)->void:
    memory[guest.identity]=guest.pack()
    used.erase(guest.identity)
    guest.hide()
    # Avoid building a high-water mark of every biome's most common species.
    if spare.size()<24:spare.append(guest)
    else:guest.queue_free()

func move(parent:Node3D,all:Array[Guest],p:Vector2)->void:
    if anchor.distance_squared_to(p)<64.:return
    anchor=p
    for i:int in range(all.size()-1,13,-1):
        var guest:=all[i]
        if p.distance_squared_to(guest.nest)>RELEASE*RELEASE:
            retire(guest)
            all.remove_at(i)
    var key:=Country.tile(p)
    for x:int in range(maxi(-21,key.x-5),mini(22,key.x+6)):
        for z:int in range(maxi(-21,key.y-5),mini(22,key.y+6)):
            var id:=mark(x,z)
            if used.has(id):continue
            var q:=Country.centre(Vector2i(x,z))+Vector2(15.*sin(id*1.31),15.*cos(id*3.1))
            if q.length_squared()<76.*76. or q.distance_squared_to(Country.TOWN)<27.*27.:continue
            if maxf(absf(q.x),absf(q.y))>T.LIMIT-19.:continue
            if p.distance_squared_to(q)>ENTER*ENTER:continue
            var kind:=posmod(id*19+x*x*13+z*17,7)
            match T.habitat(q):
                "Beckside":
                    kind=2 if id%3 else 1
                    q.x=T.channel(q.y)+(5.3 if q.x>T.channel(q.y) else -5.3)
                "North woods":
                    if kind in [1,2,3]:kind=5 if id%2 else 0
                "High ridge","South moor":
                    if kind==0:kind=3
                    if kind==5:kind=4
                _:
                    if kind==2:kind=4 if id%2 else 1
            if q.x>18. and absf(q.y-T.arm_z(q.x))<6.:q.y=T.arm_z(q.x)+7.
            # On the farm the beck and terrain use their own coordinate system.
            if Reach.apron(q+Reach.ORIGIN)>-18.:continue
            if Reach.Vale.Canal.reserved(q+Reach.ORIGIN):continue
            occupant(all,parent,id,kind,q)
    if p.distance_squared_to(Reach.Vale.Canal.MOSS-Reach.ORIGIN)<260.*260.:
        var sites:Array[Vector2]=[Vector2(-1122,-403),Vector2(-1090,-398),Vector2(-1144,-341),Vector2(-1102,-394),Vector2(-1089,-426),Vector2(-1097,-385),Vector2(-1116,-374)]
        for i:int in sites.size():
            var q:=sites[i]-Reach.ORIGIN
            if q.distance_squared_to(p)<ENTER*ENTER:occupant(all,parent,3100+i,PackedInt32Array([2,1,2,1,3,2,0])[i],q)

func save(all:Array[Guest])->Dictionary:
    var saved:Dictionary=memory.duplicate()
    for animal:Guest in all:saved[animal.identity]=animal.pack()
    return saved

func restore(all:Array[Guest],sites:Array[Vector2],raw:Variant)->void:
    for i:int in range(all.size()-1,13,-1):
        retire(all[i])
        all.remove_at(i)
    memory.clear()
    anchor=Vector2.INF
    if raw is Dictionary:
        var records:Dictionary=raw
        if records.size()<=1900:
            for k:Variant in records:
                if not k is int or not records[k] is PackedFloat64Array:continue
                var key:int=k
                var v:PackedFloat64Array=records[k]
                if key>=0 and key<3110 and v.size()==19:memory[key]=v
    for i:int in sites.size():
        var guest:=all[i]
        guest.occupy(i,sites[i],i*1.792)
        if memory.has(i):
            guest.recall(memory[i])
            memory.erase(i)
