extends Node3D
## Each room's axes run from the central passage towards its window.
## Furniture shares the same local landmarks for interaction and collision.
const J:=preload("res://render_3d/joinery.gd")
const Details:=preload("res://render_3d/room_details.gd")
# Looking at the dresser or the accounts table selects the same household
# action as its paired station. No second copy of the player's supplies.
const SIDE_ACTION:Array[int]=[6,0,1,2,4,5]
const Fit:=preload("res://render_3d/fittings.gd")
const Rooms:Array[String]=["Dairy workshop","Kitchen","Farm office","Potting room","Sitting room","Dad’s room"]
const At:Array[String]=["The range","Dad’s desk","Seed trays","Workbench","The settle","Wardrobe","Cowbell","Wireless","Patchwork quilt","Field atlas"]
const RoomOf:=[1,2,3,0,4,5,0,4,5,2]
const Across:Array[float]=[0.,-.95,0.,-.96,-1.,1.65,1.64,1.54,-1.19,1.62]
const Walls:Array[String]=["396865","7F493E","344F59","4C6741","8C543B","405572"]
const Shell:=preload("res://render_3d/longhouse_stone.gd")
var roof_node:MeshInstance3D
var solids:Array[Rect2]=[]
var stations:Array[Vector2]=[]
var bobbers:Array[Node3D]=[]
var current:=-1
var elapsed:=0.
var bills:MeshInstance3D
var paper_count:=-1

func mail(amount:int)->void:
    if paper_count==amount:return
    paper_count=amount
    var prop:=J.new()
    Details.post(prop,amount)
    if not bills:
        bills=mesh_at(self,prop)
        bills.position=Vector3(4.09,0,-4.15)
        bills.rotation.y=PI*.5
    else:bills.mesh=prop.bake()

static func mesh_at(host:Node3D,builder:J)->MeshInstance3D:
    var node:=MeshInstance3D.new()
    node.mesh=builder.bake()
    host.add_child(node)
    return node

func block(p:Vector2,foot:Vector2)->void:
    solids.append(Rect2(p-foot*.5,foot))

func wall(m:J,p:Vector2,foot:Vector2,paint:String)->void:
    block(p,foot)
    for row:Array in [[1.7,3.4,0.,"E8CF9E"],[.56,1.12,.04,paint],[1.14,.08,.08,"81462C"],[.09,.18,.07,"593525"],[3.13,.25,.07,"583528"]]:
        var extra:float=row[2]
        var y:float=row[0]
        var height:float=row[1]
        var tone:String=row[3]
        m.box(Vector3(p.x,y,p.y),Vector3(foot.x+extra,height,foot.y+extra),tone)

func build_house()->void:
    var m:=J.new()
    for i:int in 80:
        var wood:String=["9E6946","AC7651","A8714B","AB7248","966140"][i%5]
        m.box(Vector3(0,-.04,-7.9+i*.2),Vector3(21.1,.08,.198),wood)
    Shell.facade(m)
    var roof:=J.new()
    Shell.roof(roof)
    roof.box(Vector3(0,3.48,0),Vector3(21.2,.2,16.2),"E6C69E")
    for sign_x:float in [-1.,1.]:
        m.box(Vector3(sign_x*10.5,3.05,0),Vector3(.24,.7,2.2),"593525")
        for s:float in [-1.,1.]:
            wall(m,Vector2(sign_x*10.5,s*4.55),Vector2(.18,6.9),"425953")
        for sign_z:float in [-1.,1.]:
            wall(m,Vector2(sign_x*3.5,sign_z*4.75),Vector2(.17,6.5),"425953")
    rug(m,Vector3.ZERO,Vector2(19.8,1.95),"823C33")
    for r:int in 6:
        var x:=float(r%3-1)*7.
        var s:=-1. if r<3 else 1.
        var colour:String=Walls[r]
        wall(m,Vector2(x,s*8.),Vector2(7.,.16),colour)
        for side:float in [-1.,1.]:
            wall(m,Vector2(x+side*2.3,s*1.5),Vector2(2.4,.2),colour)
            m.box(Vector3(x+side*1.12,1.33,s*1.5),Vector3(.15,2.66,.3),"643822")
            for k:int in 4:
                m.box(Vector3(x+side*(1.28+k*.12),2.,s*7.73),Vector3(.136,2.,.18),"A64734" if k%2 else "843527")
        m.box(Vector3(x,2.97,s*1.5),Vector3(2.3,.8,.21),"673D2B")
        m.box(Vector3(x,2.85,s*1.36),Vector3(2.7,.47,.095),colour)
        var nameplate:=Label3D.new()
        nameplate.text=Rooms[r]
        nameplate.font_size=63
        nameplate.pixel_size=.0044
        nameplate.modulate=Color("FFDE99")
        nameplate.no_depth_test=false
        nameplate.position=Vector3(x,2.85,s*1.29)
        nameplate.rotation.y=PI if s>0. else 0.
        add_child(nameplate)
        m.box(Vector3(x,2.,s*7.86),Vector3(2.65,1.75,.12),"664535")
        for i:int in 4:
            for j:int in 3:
                m.box(Vector3(x+(i-1.5)*.61,2.+(j-1)*.55,s*7.78),Vector3(.568,.505,.06),"B0C794" if not j else "DAF3ED")
        m.box(Vector3(x,3.24,s*4.6),Vector3(7.,.26,.22),"603B27")
        m.rod(Vector3(x,3.29,s*4.6),Vector3(x,2.85,s*4.6),.023,"513523")
        m.cone(Vector3(x,2.72,s*4.6),Vector3(x,2.96,s*4.6),.37,.11,colour,12)
        m.rod(Vector3(x,2.68,s*4.6),Vector3(x,2.74,s*4.6),.26,"FFDE8E",12)
        rug(m,Vector3(x,0,s*4.),Vector2(4.3,3.4),colour)
        var vignette:=J.new()
        Details.dress(vignette,r)
        var item:=mesh_at(self,vignette)
        item.position=Vector3(x-2.91,0,s*4.15)
        item.rotation.y=PI*.5
        block(Vector2(x-2.91,s*4.15),Vector2(1.,3.22))
        # Window-side details, with grounds and crops changing from
        # a family orchard at one end to industrial fields at the other.
        for shelf:int in 2:
            var centre:=Vector3(x+3.34,1.43+shelf*.56,s*4.15)
            m.box(centre,Vector3(.27,.065,2.4),"70462B")
            for k:int in 6:
                var v:=centre+Vector3(-.06,.06,(k-2.5)*.34)
                var glaze:String=["9F5834","6B9184","D99642","49615D","ECE0B0"][(k+shelf+r)%5]
                var jar_height:=.17+.06*((k+r*2+shelf)%3)
                m.cone(v,v+Vector3.UP*jar_height,.12,.088,glaze)
                m.rod(v+Vector3.UP*jar_height,v+Vector3.UP*(jar_height+.04),.089,"B97E4C")
        block(Vector2(x+3.33,s*4.15),Vector2(.35,2.55))
        # Pictures accumulate in the passage. Each one is an older view
        # of the same hillside, painted on small wooden panels.
        for side:float in [-1.,1.]:
            var f:=Vector3(x+side*2.24,1.9,s*1.36)
            m.box(f,Vector3(1.2,.88,.085),"774928")
            m.box(f-Vector3(0,0,s*.05),Vector3(1.1,.78,.036),"E5AC56")
            m.box(f-Vector3(0,0,s*.08),Vector3(.99,.69,.024),"8FB3BA")
            m.box(f-Vector3(0,.19,s*.1),Vector3(.99,.31,.021),"6D8042")
            m.box(f+Vector3(.12,-.05,-s*.12),Vector3(.31,.23,.02),"F7DA9C")
            m.box(f+Vector3(.12,.09,-s*.135),Vector3(.38,.087,.02),"873C2D")
            m.rod(f+Vector3(.31,.21,-s*.12),f+Vector3(.31,.21,-s*.14),.073,"FFE0A1",10)
            for k:int in 3:
                var stem:=f+Vector3(-.38+k*.11,-.18,-s*.14)
                var h:=.15+.1*(1.+sin(k*2.+r+side))
                m.rod(stem,stem+Vector3.UP*h,.013,"5B3F20")
                m.cone(stem+Vector3.UP*.09,stem+Vector3.UP*(h+.12),.083,.006,colour,6)
    mesh_at(self,m)
    for i:int in At.size():
        var r:int=RoomOf[i]
        var s:=-1. if r<3 else 1.
        var p:=Vector2(float(r%3-1)*7.+Across[i],s*(6.6 if i==8 else 7.03))
        stations.append(p)
        block(p,Vector2(2.12,2.14 if i==8 else 1.15))
        var prop:=J.new()
        Fit.fit(prop,i,Vector3.ZERO)
        var obj:=mesh_at(self,prop)
        obj.position=Vector3(p.x,0,p.y)
        obj.rotation.y=PI if s>0. else 0.
        var tag:=J.new()
        tag.cone(Vector3.DOWN*.13,Vector3.ZERO,.008,.075,"E59E36")
        tag.cone(Vector3.ZERO,Vector3.UP*.13,.075,.008,"FFE699")
        var spark:=mesh_at(self,tag)
        spark.position=Vector3(p.x,1.5,p.y-s*(1.18 if i==8 else .7))
        bobbers.append(spark)
    roof_node=mesh_at(self,roof)
    roof_node.name="Slate roof"

func rug(m:J,p:Vector3,d:Vector2,tone:String)->void:
    m.box(p+Vector3.UP*.006,Vector3(d.x,.01,d.y),tone)
    for s:float in [-1.,1.]:
        for a:float in [.1,.21]:
            m.box(p+Vector3(0,.014,s*(d.y*.5-a)),Vector3(d.x-a*2.,.004,.04),"E4BC7B")
            m.box(p+Vector3(s*(d.x*.5-a),.014,0),Vector3(.045,.004,d.y-a*2.),"E4BC7B")

func room(p:Vector2)->String:
    if absf(p.y)<1.56:return "Long passage"
    return Rooms[clampi(roundi(p.x/7.)+1,0,2)+(3 if p.y>0 else 0)]

func free_at(p:Vector2,gap:float)->bool:
    for rect:Rect2 in solids:
        if rect.grow(gap).has_point(p):return false
    return true

func find_station(p:Vector2,forward:Vector2,dt:float)->void:
    elapsed+=dt
    current=-1
    var best:=4.
    for i:int in stations.size():
        var d:=stations[i]-p
        var facing:=d.normalized().dot(forward)
        var score:=d.length()+(1.-facing)*1.55
        if d.length()<3.15 and facing>.36 and score<best and room(p)==Rooms[RoomOf[i]]:
            current=i
            best=score
        bobbers[i].position.y=(2.32 if i in [5,9] else 1.54)+.038*sin(elapsed*2.5+i)
    for r:int in 6:
        var d:=Vector2(float(r%3-1)*7.-2.91,(-4.15 if r<3 else 4.15))-p
        if room(p)==Rooms[r] and d.length()<3.18 and d.normalized().dot(forward)>.72:
            current=SIDE_ACTION[r]
    for i:int in bobbers.size():
        bobbers[i].scale=Vector3.ONE*(.79 if i==current else .42)
