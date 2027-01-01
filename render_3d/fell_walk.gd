extends Node3D
## A streamed walking area beyond the farm. Generated only when visited.
## The valley is intentionally outside the 81 x 81 water ledger. Its beck
## and vegetation are scenery and do not create water or farm grid cells.
const W:=preload("res://sim/walk.gd")
const Notes:=preload("res://sim/field_notes.gd")
const Season:=preload("res://sim/season.gd")
const Grove:=preload("res://render_3d/orchard.gd")
const Guest:=preload("res://render_3d/visitors.gd")
const Walker:=preload("res://render_3d/walker.gd")
const CIRCLE:=Vector2(-47,-49)
const BEDS:Array[Vector2]=[Vector2(-1.7,29),Vector2(7.2,20),Vector2(-9,15),Vector2(-31,-19),Vector2(21,-23),Vector2(-9,-40)]
const SITES:Array[Vector2]=[Vector2(.31,28),Vector2(-4.,20.),Vector2(9.5,11),Vector2(6,-5),Vector2(-14,18),Vector2(-24,-22),Vector2(26,-36),Vector2(-5,-23),Vector2(18,6),Vector2(43,42),Vector2(-36,7),Vector2(-29,-53),Vector2(8,-47),Vector2(35,-11)]
var actors:Array[Guest]=[]
var shrubs:Array[Node3D]=[]
var eye:=Camera3D.new()
var walker:=Walker.new()
var boots_view:=preload("res://render_3d/first_person.gd").new()
var pos:=Vector2(0,34)
var yaw:=0.
var pitch:=-.215
var binoculars:=false
var zoom:=18.
var journal:=false
var seated:=false
var quiet:=0.
var prompt:=""
var notice:=""
var duration:=0.
var focus:=-1
var patch:=-1
var on_hill:=false
var world:W
var elapsed:=0.

const T:=preload("res://sim/trails.gd")
const Country:=preload("res://render_3d/marches.gd")
var country:=Country.new()
var destination:=0
var monument:=-1
var atlas:=false
var page:=0
var near_town:=false
var town:=false
var report:=""
var wander:=-1
var old_chunk:=Vector2i(-999,-999)

static func terrain(p:Vector2)->float:
    return T.deck(p) if absf(p.y)<1.4 and absf(p.x-14.)<4.7 else Country.level(p)
static func point(p:Vector2,lift:float=0.)->Vector3:return Vector3(p.x,terrain(p)+lift,p.y)

func travel_to(id:int)->void:
    high_water=false
    destination=clampi(id,0,29)
    page=floori(destination/5.)
    var anchor:=T.SITES[destination]
    pos=anchor+Vector2(0,7)
    if id==1:pos=Vector2(7,1)
    if id==20:pos=Country.TOWN+Vector2(0,3)
    var d:=(Country.TOWN if id==20 else anchor)-pos
    yaw=atan2(-d.x,-d.y)
    pitch=-.16
    binoculars=false
    seated=false
    walker.hide()
    journal=false
    town=false
    atlas=false
    duration=0.
    kit=0
    country.move(pos,true)
    update(0.,Vector2.ZERO)

var ranges:=preload("res://render_3d/range_book.gd").new()
var loudness:=0.
var stop_animals:=false

func focus_area()->void:
    old_chunk=Country.tile(pos)
    ranges.move(self,actors,pos)

func restore_animals(data:Variant)->void:
    focus=-1
    ranges.restore(actors,SITES,data)
    for animal:Guest in actors:animal.position=point(animal.place,animal.height)

func setup(s:W,foliage:ShaderMaterial,meadow:ShaderMaterial,high:bool=true)->void:
    world=s
    if not country.shared_site:position.x=4900.
    add_child(eye)
    set_range()
    eye.far=153. if high else 102.
    eye.make_current()
    var sky:=get_world_3d().environment
    if sky:
        eye.environment=sky.duplicate() as Environment
        eye.environment.fog_mode=Environment.FOG_MODE_DEPTH
        eye.environment.fog_depth_begin=21.
        eye.environment.fog_depth_end=eye.far-9.
        eye.environment.fog_density=1.
        eye.environment.fog_depth_curve=1.75
    add_child(country)
    country.init(high,foliage,meadow,Season.month(s.minute),clampf(s.water.snow/22000.,0.,1.))
    country.move(pos,true)
    var rnd:=RandomNumberGenerator.new()
    rnd.seed=5053
    var stones:=StandardMaterial3D.new()
    stones.albedo_color=Color("716f60")
    for j:int in 9:
        var rock:=MeshInstance3D.new()
        var stone:=CylinderMesh.new()
        stone.radial_segments=5
        stone.rings=1
        stone.height=rnd.randf_range(2.09,3.16)
        stone.top_radius=.48
        stone.bottom_radius=.78
        rock.mesh=stone
        rock.material_override=stones
        rock.rotation=Vector3(rnd.randf_range(-.14,.13),j*2.4,.12)
        rock.position=point(CIRCLE+Vector2.RIGHT.rotated(j*TAU/9.)*4.8,.82)
        add_child(rock)
    for i:int in BEDS.size():
        var item:=Grove.obj("crops/"+Notes.GOODS[i%3])
        item.scale=Vector3.ONE*PackedFloat32Array([1.46,2.46,.64])[i%3]
        for n:Node in item.get_children():
            if n is MeshInstance3D:(n as MeshInstance3D).material_override=preload("res://render_3d/botanical.tres")
        item.position=point(BEDS[i])
        shrubs.append(item)
        add_child(item)
    for i:int in SITES.size():
        var animal:=Guest.new()
        add_child(animal)
        animal.setup(i%7,SITES[i],i*1.792)
        actors.append(animal)
    add_child(walker)
    walker.setup(false)
    add_child(boots_view)
    boots_view.setup(walker.rig)
    walker.hide()
    eye.fov=69.
    update(0.,Vector2.ZERO)

func tell(text:String)->void:
    notice=text
    duration=3.6

func interact()->void:
    if not journal and not seated and not binoculars and kit!=0:
        fire_at_straw()
        return
    if journal:return
    if seated:
        seated=false
        walker.hide()
        return
    if focus>=0 and binoculars:
        var kind:=actors[focus].species
        var fresh:=world.diary.record(kind)
        tell(Notes.NAMES[kind]+(" added to your bestiary" if fresh else "   ·   "+actors[focus].behaviour))
    elif near_town:
        town=true
        journal=true
        report="The market bell rings. A neighbour waves you over."
    elif monument>=0:
        var fresh:=world.holding.discover(monument)
        tell(("New entry   ·   " if fresh else "")+T.HINTS[monument])
        if fresh:
            if monument%2:world.holding.brown+=1
            else:world.holding.green+=1
            if monument%5==0:world.holding.logs+=1
            destination=posmod(monument+1,30)
    elif patch>=0:
        var k:=patch%3
        var window:=Notes.INTERVALS[k]
        var today:=Season.day_of_year(world.minute)
        if today<window.x or today>window.y:tell("Out of season   ·   "+Notes.CROP[k])
        elif world.diary.picked[patch]==world.day():tell("Already gathered here today")
        else:
            world.diary.picked[patch]=world.day()
            var index:int=world.garden.ids[Notes.GOODS[k]]
            world.garden.basket[index]+=2
            tell(Notes.CROP[k]+"   ·   +2 in the basket")
    elif on_hill:
        binoculars=false
        seated=true
        quiet=0.
        walker.position=point(pos)
        walker.rotation.y=yaw
        walker.rig.position.y=-.43
        for leg:Node3D in walker.legs:leg.rotation.x=1.38
        for arm:Node3D in walker.arms:arm.rotation.x=.86
        walker.show()
        tell("Sit quietly for a moment")

const Canal:=T.Vale.Canal
const Origin:=Vector2(-304,-350)
var high_water:=false
var crossing:Callable
var edge_contact:=false
func update(dt:float,motion:Vector2,sprint:bool=false)->void:
    edge_contact=false
    if journal:return
    elapsed+=dt
    duration-=dt
    var last_pos:=pos
    if seated:
        quiet+=dt
        if quiet>=4. and quiet-dt<4.:
            world.diary.rest(world.minute)
            tell("Peace of mind   ·   +1 time point for a day")
    else:
        var speed:=1.9 if binoculars else (7.4 if sprint else 5.1)
        var next:=pos+motion.rotated(-yaw)*dt*speed
        var target_pos:=next.clamp(Vector2.ONE*-T.LIMIT,Vector2.ONE*T.LIMIT)
        for axis:int in 2:
            if pos[axis]==target_pos[axis]:continue
            var q:=pos
            q[axis]=target_pos[axis]
            var at:=pos+Origin
            var tip:=q+Origin
            var route:=Canal.passage(at,tip,high_water or not Canal.span(at.y))
            if route<0 or (route==0 and crossing.is_valid() and not crossing.call(tip,.29)):continue
            if route==1 or not Canal.span(tip.y):high_water=route==1
            pos=q
        edge_contact=pos!=next
    country.move(pos)
    focus_area()
    monument=-1
    near_town=pos.distance_to(Country.TOWN)<7.
    for i:int in T.SITES.size():
        if pos.distance_to(T.SITES[i])<5.1:monument=i
    var boot:=point(pos)
    if high_water and Canal.deck(pos+Origin) or Canal.on_bank(pos+Origin):boot.y=Canal.PATH+4.
    eye.position=boot+Vector3.UP*1.61
    eye.rotation=Vector3(pitch,yaw,0.)
    eye.fov=zoom if binoculars else 69.
    if seated or binoculars:boots_view.hide()
    else:boots_view.pose(boot,yaw,pitch,(pos-last_pos)/maxf(dt,.00001),dt,kit)
    if seated:
        eye.position+=Vector3(sin(yaw+.62)*3.3,1.12,cos(yaw+.62)*3.3)
        eye.look_at(global_position+point(pos,.86))
    on_hill=pos.distance_to(CIRCLE)<4.
    patch=-1
    for i:int in BEDS.size():
        if pos.distance_to(BEDS[i])<2.36:patch=i
    focus=-1
    var closest:=.0
    for i:int in actors.size():
        var guest:=actors[i]
        guest.loud=0. if seated else maxf(loudness,motion.length()*(.06 if binoculars else (.82 if sprint else .22)))
        var height:=guest.advance(0. if stop_animals else dt,pos,seated)
        guest.position=point(guest.place,height)
        var target:=guest.position+Vector3.UP*(.71 if guest.species==5 else .26)
        var ray:=target-eye.position
        if ray.length()>57.:continue
        var match_dot:=-eye.basis.z.dot(ray.normalized())
        if match_dot<maxf(closest,cos(deg_to_rad(zoom*.118 if binoculars else 4.4))):continue
        var clear:=true
        for j:int in range(1,12):
            var check:=eye.position.lerp(target,j/12.)
            if check.y<terrain(Vector2(check.x,check.z)):
                clear=false
                break
        if clear:
            closest=match_dot
            focus=i
    prompt="Follow the winding path   ·   Look for movement near the beck"
    if pos.length()>74.:prompt=T.PLACES[destination]+"   ·   "+T.bearing(T.SITES[destination]-pos)+"   ·   "+str(roundi(pos.distance_to(T.SITES[destination])))+" m"
    if maxf(absf(pos.x),absf(pos.y))>T.LIMIT-4.:prompt="Boundary wall   ·   B to choose another trail"
    if patch>=0:prompt="E   Gather "+Notes.CROP[patch].to_lower()
    if on_hill:prompt="E   Sit among the stones"
    if focus>=0:
        var animal:=actors[focus]
        if binoculars:prompt="E   Record "+Notes.NAMES[animal.species]+"   ·   "+animal.behaviour
        elif patch<0 and not on_hill:prompt="G   Watch wildlife"
    if monument>=0 and not binoculars:prompt="E   Observe   ·   "+T.PLACES[monument]+"   ·   Add a field note"
    if near_town and not binoculars:prompt="E   Visit Mossbeck market   ·   Talk, trade and share"
    sport_tick(dt)
    if seated:prompt="E   Stand up   ·   "+("Peace of mind" if quiet>=4. else "Listening…")

# An opt-in target game in the reserve. Only the straw disc can score.
# The line of sight chooses the end point. The arc is presentation only.
const Joinery:=preload("res://render_3d/joinery.gd")
const BUTTS:=Vector2(-5.,24.)
var kit:=0
var props:Array[MeshInstance3D]=[]
var flight:=0.
var tossed:=MeshInstance3D.new()
var origin:=Vector3.ZERO
var finish:=Vector3.ZERO
var bull:=Vector3.ZERO
var points:=0

func set_range()->void:
    var board:=country.asset("archery")
    add_child(board)
    board.position=point(BUTTS)
    bull=board.position+Vector3.UP*1.35
    for k:int in 3:
        var tool:=MeshInstance3D.new()
        var body:=Joinery.new()
        match k:
            0:body.rod(Vector3.DOWN*.033,Vector3.UP*.032,.043,"84857D",6)
            1:
                body.rod(Vector3.DOWN*.16,Vector3.ZERO,.023,"9E6736")
                for s:int in [-1,1]:
                    var p:=Vector3(.105*s,.16,0)
                    body.rod(Vector3.ZERO,p,.019,"9E6736")
                    body.rod(p,Vector3(0,.07,.19),.006,"DEAD69")
            2:
                for side:int in [-1,1]:
                    var a:=Vector3.ZERO
                    for j:int in range(1,8):
                        var b:=Vector3(0.,side*j*.076,j*j*.0048)
                        body.rod(a,b,.013,"B88747")
                        a=b
                    body.rod(a,Vector3(0,0,.28),.0025,"EFDFBA")
                body.rod(Vector3(0,0,.28),Vector3(0,0,-.46),.006,"EFDAB1")
                body.cone(Vector3(0,0,-.44),Vector3(0,0,-.51),.018,0.,"8D948C")
        tool.mesh=body.bake()
        eye.add_child(tool)
        tool.position=Vector3(.256,-.18,-.56)
        tool.visible=false
        props.append(tool)
    add_child(tossed)
    tossed.mesh=props[0].mesh
    tossed.hide()

func equip(k:int)->void:
    if seated or journal:return
    kit=k
    binoculars=false
    if k==0:return
    var h:=world.holding
    if pos.distance_to(BUTTS)>24.:
        kit=0
        tell("Target practice is by the valley entrance.")
        return
    if k!=3 and h.stones==0:
        h.stones=6
        tell("Six pebbles picked up by the butts")
    h.bow=h.bow or k==3
    h.sling=h.sling or k==2
    if pos.distance_to(Vector2(0,34))<2.:
        yaw=atan2(pos.x-BUTTS.x,pos.y-BUTTS.y)
        pitch=atan2(bull.y-point(pos,1.61).y,pos.distance_to(BUTTS))

func fire_at_straw()->void:
    if flight>0.:return
    var h:=world.holding
    if pos.distance_to(BUTTS)>24.:
        tell("The straw target is just west of the valley entrance.")
        return
    if kit!=3 and not h.stones:
        h.stones=6
        tell("You collect six more pebbles.")
        return
    var ray:=-eye.basis.z
    var span:=(bull-eye.position).dot(ray)
    origin=eye.position+eye.basis*Vector3(.24,-.12,-.49)
    finish=eye.position+ray*span
    var error:=finish.distance_to(bull)
    if span<1. or error>1.6:
        tell("Aim at the straw disc to take a turn.")
        return
    if kit!=3:h.stones-=1
    h.spent+=1
    points=3 if error<.19 else (1 if error<.83 else 0)
    flight=.4
    tossed.show()

func sport_tick(dt:float)->void:
    if pos.distance_to(BUTTS)>24.:kit=0
    for i:int in props.size():
        props[i].visible=kit==i+1 and not seated and not binoculars
        props[i].rotation.x=-flight*.7
    if flight>0.:
        flight=maxf(0.,flight-dt)
        var a:=1.-flight/.4
        tossed.position=origin.lerp(finish,a)+Vector3.UP*.8*a*(1.-a)
        if flight==0.:
            tossed.hide()
            world.holding.targets+=points
            tell(("Gold!" if points==3 else ("On the straw" if points else "Just wide"))+"    ·    %d points"%world.holding.targets)
    if kit and not binoculars:
        prompt=str(["","Pebble","Slingshot","Bow"][kit])+"    ·    E   Try the straw target     0   Stow"
    elif pos.distance_to(Vector2(0,34))<2.:
        prompt="Target practice    1   Pebble    2   Slingshot    3   Bow    ·    Pad right to cycle"
