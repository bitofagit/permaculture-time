# One farm in memory. On the main node this object is called state. Look at advance()
# for one minute of life, grow() for a planting and snapshot() for the pieces that
# must survive a save or rewind. You can create a WalkState in a test without
# displaying a valley.

class_name WalkState
extends RefCounted
const Beck:=preload("res://sim/beck.gd")
var story:=Beck.new()
const Ings:=preload("res://sim/ings.gd")
var ings:=Ings.new()
const Parish:=preload("res://sim/neighbours.gd")
var parish:=Parish.new()
const Lots:=preload("res://sim/thirteen.gd")
var lots:=Lots.new()
const Haul:=preload("res://sim/haul.gd")
var trailer:=Haul.new()
const Turf:=preload("res://sim/turf_care.gd")
var turf:=Turf.new()
const Outer:=preload("res://sim/field_soil.gd")
var outer:=Outer.new()

func begin_story()->void:
    story.active=true
    story.due=floori(minute/1440.)+28
    trade.pennies=6
    player=Vector2(9.65,21.3)
    var kinds:=["damson","blackcurrant","comfrey_b14","rosemary","white_clover"]
    var spots:Array[Vector2]=[Vector2(9.4,16.4),Vector2(8.6,18.),Vector2(5.1,19.1),Vector2(6.1,20.55),Vector2(4.9,16.4)]
    for i:int in kinds.size():
        garden.plant(garden.ids[kinds[i]],spots[i],4,minute)

const V:=preload("res://sim/valley.gd")
const Field:=preload("res://sim/rain_field.gd")
enum Mode { FARM, CREATIVE, DEV }
const TOOLS:Array[String]=["Hands","Spade","Rake","Hoe","Rotavator","Hosepipe"]
const PURPOSE:Array[String]=["Observe","Dig 20 cm","Level beds","Cut furrows","Loosen soil","Water · 8 L"]
const MODES:Array[String]=["Farm","Creative","Dev"]
const MONTHS:Array[String]=["Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"]
const Climate:=preload("res://sim/climate.gd")
const Season:=preload("res://sim/season.gd")
const DAYS:=Season.DAYS
const START:=7*60+40
const STORM:=9*60
const USES:=3
const Home:=preload("res://sim/homestead.gd")
const Pasture:=preload("res://sim/pasture.gd")
const Holding:=preload("res://sim/holding.gd")
var holding:=Holding.new()
var home:=Home.new()
const Notes:=preload("res://sim/field_notes.gd")
var diary:=Notes.new()
var water:=Field.new()
const Trade:=preload("res://sim/trade.gd")
var trade:=Trade.new()
const Common:=preload("res://sim/common_table.gd")
var common:=Common.new()
var garden:=preload("res://sim/garden.gd").new()
var mode:=Mode.FARM
# Absolute game minutes since midnight on the farm's first day. At 07:40 on day zero
# this is 460. It keeps counting after midnight.
var minute:=START
# Stored per trunk in the snapshot. Add elapsed time instead of mutating
# fifty-two counters during replay. The original apple also lives in Garden.
var tree_years_at_start:Dictionary[Vector2,int]={}
var tree_species:Dictionary[Vector2,String]={}
var forced:=-10000
# Player and helper are positions on a flat map in metres. V.point() looks up the
# height of the land when we need a 3D position.
var player:=V.SPAWN
var pace:=Vector2.ZERO
var helper:=Vector2(-3,14)
var pace_helper:=Vector2.ZERO
var stamina:=100
var duty:=0
# Ponder works in visible walking seconds. Pinned trials keep minute steps.
var live_actor:=0 # 1 farmer, 2 Nell
var stroke_time:=0.
var live_route:=PackedVector2Array()
var route:=PackedVector2Array()
var orders:=PackedInt32Array()
var finished:=0
var last_job_tip:=Vector2.INF
var last_job_tool:=0
var blocked:=0
var experience:=PackedInt32Array([0,0,0,0,0,0])
var kit:=0
var held:=0
var survey:=PackedByteArray()
var seen:=0
var studied:=0
var flag:=-1
var flag_peak:=0
var flag_time:=0
var flag_flow:=0
var flag_rain:=0
var flag_was_wet:=false
var stamps:=0
var last_stamp:=""
var net:=AStarGrid2D.new()
var valid:=PackedByteArray()
var tick_rain:=0
var reason:=""
var home_read:=false
var observer:=0
var notes:=0

## Connect the parts of one farm. A signal is a message sent when something happens.
## Here a harvest calls on_harvest() even though the garden knows nothing about the
## screen.
func _init() -> void:
    garden.census(water,minute)
    garden.picked.connect(on_harvest)
    # These two variables point to the same scenario settings. Choosing Solo needs to
    # affect both the garden and the village.
    trade.rules=garden.rules
    water.farm()
    water.patch.holding=holding
    water.earth.foundations=holding.fields
    outer.setup()
    outer.initialise(story,ings,day(),0)
    water.earth.outer=outer
    holding.groundcover=garden.soil.living
    survey.resize(V.COUNT)
    valid.resize(V.COUNT)
    valid.fill(1)
    net.region=Rect2i(-40,-40,81,81)
    net.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
    net.update()

func on_harvest()->void:
    # The current board may have been replaced by a seek or load.
    common.practise(Common.FARMER)

# A hand pull uses the normal harvest, including journal, practice and guild
# bonuses. Reserve exactly one head, leaving any extra portions in the basket.
func pull_cabbage(i:int)->bool:
    var cart:=holding.barrow
    if cart.carried or cart.pushing or i<0 or i>=garden.sites.size():return false
    var k:=Trade.crop(0)
    var units:=Trade.need(0)
    if garden.kinds[i]!=k or garden.stage(i)<5 or garden.yield_count(i)<units:return false
    if garden.harvest(i)==0:return false
    garden.basket[k]-=units
    cart.carried=true
    return true

# Reuse the barrow's loose heads so a spill and a deliberate placement can
# both be picked up, with a single owner and a single set of world locations.
func can_put_cabbage(p:Vector2)->bool:
    var cart:=holding.barrow
    if not cart.carried or cart.fallen.size()>=cart.MAX_DROPS:return false
    if not V.Reach.bounded(p) or V.blocked(p) or holding.fields.solid(p) or holding.in_bin(p):return false
    if water.depth(p)>.12 or V.river_depth(p)>.12 or garden.nearest(p,.32)>=0:return false
    for q:Vector2 in cart.fallen:
        if p.distance_squared_to(q)<.16:return false
    return true

func put_cabbage(p:Vector2)->bool:
    if not can_put_cabbage(p):return false
    var cart:=holding.barrow
    cart.fallen.append(p)
    cart.roll_time=1.
    cart.carried=false
    return true

func lift_cabbage(i:int)->bool:
    var cart:=holding.barrow
    if cart.carried or cart.pushing or i<0 or i>=cart.fallen.size():return false
    cart.fallen.remove_at(i)
    cart.roll_time=1.
    cart.carried=true
    return true

func stow_cabbage()->bool:
    if not holding.barrow.carried:return false
    garden.basket[Trade.crop(0)]+=Trade.need(0)
    holding.barrow.carried=false
    return true

func set_solid(i:int) -> void:
    net.set_point_solid(Vector2i(V.position_of(i)))
    valid[i]=0

func tree_age(p:Vector2) -> int:
    return tree_years_at_start[p]+floori(day()/365.)

func tree_label(p:Vector2) -> String:
    return "%s · ~%d yr"%[tree_species[p].capitalize(),tree_age(p)]

func day() -> int:
    return floori(minute/1440.)

static func stamp(time:int,with_day:bool=true) -> String:
    var hour:=floori(time/60.)%24
    var s:="%02d:%02d"%[hour,time%60]
    if not with_day:return s
    var day_id:=Season.day_of_year(time)
    for m:int in 12:
        if day_id<int(DAYS[m]):return "%d %s   %s"%[day_id+1,MONTHS[m],s]
        day_id-=int(DAYS[m])
    return s

func sun_direction(frac:float=0.) -> Vector3:
    return sun_at(minute+frac)

func sun_at(when:float) -> Vector3:
    var daylight:=water.climate.daylight_hours(floori(when))*60.
    var offset:=fposmod(when,1440.)-720.
    var angle:=offset*PI/daylight
    if absf(offset)>daylight*.5:
        angle=signf(offset)*(PI*.5+(absf(offset)-daylight*.5)*PI/(1440.-daylight))
    var elevation:=deg_to_rad(37.+(daylight/60.-12.)*4.7)
    return (-V.EAST*sin(angle)+(Vector3.UP*sin(elevation)+V.SOUTH*cos(elevation))*cos(angle)).normalized()

func shower_at(t:int) -> int:
    return water.climate.precip(t,water.weather_seed,forced)

func air() -> Climate.Air:
    return water.climate.at(minute,water.weather_seed)

func rain() -> float:return tick_rain/315.
func volume_at(p:Vector2) -> float:return water.depth(p)

func can_use(t:int) -> bool:
    return t==0 or mode!=Mode.FARM or (kit&(1<<t))!=0

func learned(t:int) -> bool:
    return t==0 or mode!=Mode.FARM or experience[t]>=USES

func points() -> int:
    var bonus:=mini(12,floori(seen/180.)+floori(studied/24.))
    for i:int in range(1,6):
        if experience[i]>=USES:bonus+=2
    return 6+floori(holding.discoveries()/5.)+int(holding.morale>=85)+int(diary.calm(minute))+garden.discoveries()+bonus+observer+int(home_read)*2+int((stamps&1)!=0)+int((stamps&2)!=0)+int((stamps&4)!=0)

func mark(q:Vector2) -> void:
    flag=V.cell(q)
    flag_time=minute
    flag_rain=0
    flag_flow=0
    flag_was_wet=false
    last_stamp=""
    flag_peak=water.surface[flag]

func note(i:int,level:int) -> bool:
    if survey[i]>=level:return false
    if survey[i]==0:seen+=1
    if level==3:studied+=1
    survey[i]=level
    return true

func practicable(i:int) -> bool:
    if i<0 or i>=V.COUNT or valid[i]==0:return false
    var p:=V.position_of(i)
    if V.paved(p) or (p.y>26. and absf(p.y-V.lane(p.x))<1.55):return false
    if holding.fields.solid(p) or holding.in_bin(p):return false
    return not V.inside(p) and not V.shed(p) and not water.roof.has(i)

# Farm mode reserves the filling-out stage of winter cabbage for the
# three pots. A queued pot is only spent when planting actually succeeds.
func is_pot(kind:int,stage:int)->bool:
    return mode==Mode.FARM and stage==Trade.POT_STAGE and kind==Trade.crop(0)

func pots_free()->int:
    var spare:=trade.booking.plants
    if spare>0:
        var job:=garden.job(Trade.crop(0),Trade.POT_STAGE)
        for code:int in orders:
            var task:=order_tool(code)
            if task==job or task==job+garden.BED_OFFSET:spare-=1
    return maxi(0,spare)

# A small compost heap supplies six portions each March. A queued
# planting reserves one but only a successful planting spends it. No
# mutable reservation counter to unwind on undo, cancellation or a seek.
func compost_season()->int:
    return floori((minute/1440.+Season.START_DAY-59.)/365.)

func compost_left(include_orders:bool=true)->int:
    if mode!=Mode.FARM:return garden.LIMIT
    var left:=garden.COMPOST_BATCH+holding.extra
    if garden.compost_year==compost_season():left-=garden.compost_used
    if include_orders:
        for code:int in orders:
            if garden.with_compost(order_tool(code)):left-=1
    return maxi(0,left)

func spread_issue(i:int,planning:bool=true,carried:bool=false)->String:
    if not practicable(i) or garden.soil.ivy.has(i):return "Choose open ground or a crop"
    if planning and not known_plot(i,garden.SPREAD):return "Scan this bed with goggles first"
    if planning and reserved(i):return "Job already planned here"
    if garden.soil.dressings.has(i) and minute-garden.soil.dressings[i][0]<1440:return "Already fed in the last day"
    if not carried and compost_left(planning)<=0:return "No free compost  ·  check the heap"
    if planning and orders.size()>=120:return "Job list full"
    return ""

# The same dose is used for no-dig planting and for spreading on
# established crops. Stock changes only after a successful job.
func draw_compost()->bool:
    var manure:=holding.manure_ready>0
    # Unlimited modes can sample a batch without eating into Farm stores.
    if mode==Mode.FARM:
        if manure:holding.manure_ready-=1
        if holding.extra>0:holding.extra-=1
        else:
            if garden.compost_year!=compost_season():
                garden.compost_year=compost_season()
                garden.compost_used=0
            garden.compost_used+=1
    return manure

func use_compost(i:int)->void:
    dress_plot(i,draw_compost())

func fill_barrow()->bool:
    var cart:=holding.barrow
    if cart.heads or cart.raw or cart.ripe>=cart.RIPE_MAX or not compost_left():return false
    cart.load_dose(draw_compost())
    return true

func dress_plot(i:int,manure:bool)->void:
    var j:=garden.in_bed(i)
    garden.soil.dress(i,minute,manure,garden.kinds[j] if j>=0 else -1,
        garden.planted_at[j] if j>=0 else 0,garden.progress(j) if j>=0 else 0)
    water.life.dress(i)
    water.treatment[i]=water.patch.MULCH
    water.revision+=1

func spread_compost(i:int,by_hand:bool,carried:bool=false)->bool:
    if spread_issue(i,by_hand,carried)!="":return false
    if carried:
        var cart:=holding.barrow
        if not cart.ripe:return false
        dress_plot(i,bool(cart.origins&1))
        cart.unload_dose()
    else:use_compost(i)
    if by_hand:common.practise(Common.FARMER)
    var p:=V.position_of(i)
    water.tracks.sweep(p,p,5)
    return true

## Try to plant one crop. Both the farmer and a queued job use these checks. Only
## spend a cabbage pot or a dose of compost once the garden has accepted the plant.
func grow(kind:int,p:Vector2,stage:int,by_hand:bool,mulch:bool=false) -> bool:
    var cell:=V.cell(p)
    var spread:=mulch and water.treatment[cell]!=water.patch.MULCH
    if spread and compost_left(by_hand)<=0:return false
    var pot:=is_pot(kind,stage)
    if pot and (trade.booking.plants<=0 or (by_hand and pots_free()<=0)):return false
    if garden.soil.ivy.has(cell) or holding.fields.solid(p) or not practicable(V.cell(p)) or not garden.plant(kind,p,stage,minute):return false
    if story.in_plot(p):story.sown=true
    if pot:
        trade.booking.plants-=1
        garden.ages[-1]=Trade.pot_age()
    if spread:
        use_compost(cell)
    # A planting hole is visual only. It cannot award a hoed bed.
    water.tracks.sweep(p,p,5 if water.treatment[cell]==water.patch.MULCH else 3)
    if by_hand:
        note(V.cell(p),3)
        if mode==Mode.FARM:exercise(minute,water.patch.light(cell)!="Open sun",air().temp>22.)
    else:garden.journal|=1<<11
    return true

# Keep the garden's original address range. One extra job block handles
# the wheat field without turning a distant tool pass into a garden job.
const WHEAT_JOB:=Trade.Garden.JOB_END*V.COUNT

static func wheat_cell(p:Vector2)->int:
    if not p.is_finite():return -1
    var k:=Ings.cell(p)
    return V.COUNT+k if k>=0 else -1

static func order_cell(code:int)->int:
    return V.COUNT+code-WHEAT_JOB if code>=WHEAT_JOB else code%V.COUNT

static func order_tool(code:int)->int:
    return 4 if code>=WHEAT_JOB else floori(float(code)/V.COUNT)

static func plan_position(i:int)->Vector2:
    return Ings.centre(i-V.COUNT) if i>=V.COUNT else V.position_of(i)

func farmer_for_job()->bool:
    if orders.is_empty() or holding.barrow.pushing or holding.barrow.carried:return false
    if orders[0]>=WHEAT_JOB:return wheat_cell(player)>=0
    return order_tool(orders[0])<6 and V.Reach.plot(player) and practicable(V.cell(player))

# Keep world-space tips out of V.cell(), which clamps distant points
# onto the last row of the home garden.
func field_dig(tip:Vector2)->bool:
    var i:=outer.at(tip)
    if i<0 or not Ings.owns(player) or not can_use(1) or tip.distance_squared_to(player)>7.:return false
    var temp:=air().temp
    water.life.cover_outer(i)
    water.life.record(tip,minute,outer.water_class(i,water.earth.rain),outer.packing[i],
        outer.food[i],outer.stock[i],outer.damp_days[i],temp)
    outer.dig(i)
    water.earth.disturb(tip,.31)
    water.earth.spray.emit(tip,tip.direction_to(player),water.damp(tip),.58,.18)
    if mode==Mode.FARM:exercise(minute,false,temp>22.)
    experience[1]+=1
    return true

func exercise(at:int,shade:bool,hot:bool)->void:
    holding.drill(at,shade,hot)
    common.practise(Common.FARMER)

# A small test strip can be under-sown without harvesting or completing a
# story job. Reserve garden orders before spending any of the heap.
func field_issue(i:int,feed:bool)->String:
    if i<0 or i>=Outer.SIZE or not outer.base[i] or outer.terrain[i]==Outer.LANE:return "Choose open soil off the track"
    if feed:
        if outer.dressing[i]:return "Compost is still breaking down"
        if compost_left()<=0:return "No spare compost in the heap"
    else:
        if outer.clover[i]:return "Clover already sown here"
        if mode==Mode.FARM and trade.pennies<1:return "Keep 1 p for clover seed"
    return ""

func field_trial(i:int,feed:bool)->bool:
    if field_issue(i,feed)!="":return false
    if feed:
        var rich:=draw_compost()
        outer.dressing[i]=35
        outer.food[i]=mini(100,outer.food[i]+(19 if rich else 15))
    else:
        if mode==Mode.FARM:trade.pennies-=1
        outer.clover[i]=90
    water.life.cover_outer(i)
    outer.revision+=1
    return true

# The field, combine, drill and soil simulation share four-metre parcels.
# Charge once when a parcel changes, not once per frame over the same soil.
func till_wheat(i:int,by_hand:bool,tip:Vector2,practice:bool)->bool:
    if i<V.COUNT or i>=V.COUNT+Ings.COUNT:return false
    if not tip.is_finite():tip=plan_position(i)
    if wheat_cell(tip)!=i:return false
    if by_hand and (not can_use(4) or not Ings.owns(player) or tip.distance_squared_to(player)>7.):return false
    if mode==Mode.FARM and home.charge<Home.PASS:return false
    var soil:=outer.at(tip)
    if soil<0 or outer.wheat[soil]!=i-V.COUNT or not ings.till(i-V.COUNT):return false
    if mode==Mode.FARM:home.charge-=Home.PASS
    water.life.cover_outer(soil)
    outer.rotavate(soil)
    var radius:=water.tracks.RADII[4]
    water.earth.disturb(tip,radius)
    water.earth.spray.emit(tip,tip.direction_to(player),water.damp(tip),.85,radius*.51)
    if by_hand and practice:
        if mode==Mode.FARM:exercise(minute,false,air().temp>22.)
        experience[4]+=1
    return true

func apply(i:int,t:int,by_hand:bool,tip:Vector2=Vector2.INF,previous:Vector2=Vector2.INF,practice:bool=true) -> bool:
    if i>=V.COUNT:return t==4 and till_wheat(i,by_hand,tip,practice)
    if i<0:return false
    if t==garden.SPREAD:return spread_compost(i,by_hand)
    if t>=6 and t<garden.JOB_END and not by_hand:return grow(garden.species(t),V.position_of(i),garden.initial_stage(t),false,garden.with_compost(t))
    if t<1 or t>5 or not practicable(i):return false
    if by_hand and (not can_use(t) or not practicable(i)):return false
    if t==4 and mode==Mode.FARM and home.charge<Home.PASS:return false
    if not tip.is_finite():tip=V.position_of(i)
    # Read the undisturbed spadeful before loosening it or resetting tyre pressure.
    if t==1:water.life.inspect(i,tip,minute,water,air().temp)
    if t<5:water.life.disturb(i,t)
    if not water.work(i,t):return false
    if t==4 and mode==Mode.FARM:home.charge-=Home.PASS
    if not by_hand:
        if last_job_tool==t and last_job_tip.distance_to(tip)<1.45:previous=last_job_tip
        last_job_tip=tip
        last_job_tool=t
    if t<5:
        if not previous.is_finite() or previous.distance_to(tip)>1.85:previous=tip
        if t==4:loosen(previous,tip)
        water.tracks.sweep(previous,tip,t)
        var radius:=water.tracks.RADII[t]
        water.earth.disturb(tip,radius)
        if tip.distance_to(previous)>radius:water.earth.disturb(previous.lerp(tip,.5),radius)
        water.earth.spray.emit(tip,tip.direction_to(player),water.damp(tip),.85 if t==4 else .58,radius*.51)
    if by_hand and practice:
        if mode==Mode.FARM:exercise(minute,water.patch.light(i)!="Open sun",air().temp>22.)
        experience[t]+=1
        note(i,3)
    return true

# Only cells whose centres fall under the actual pass get the drainage change.
func loosen(a:Vector2,b:Vector2) -> void:
    var radius:=water.tracks.RADII[4]
    var lower:=(a.min(b)-Vector2.ONE*radius).ceil()
    var upper:=(a.max(b)+Vector2.ONE*radius).floor()
    for z:int in range(int(lower.y),int(upper.y)+1):
        for x:int in range(int(lower.x),int(upper.x)+1):
            var p:=Vector2(x,z)
            var i:=V.cell(p)
            if not practicable(i) or water.treatment[i]==4:continue
            var nearest:=a if a==b else Geometry2D.get_closest_point_to_segment(p,a,b)
            if p.distance_squared_to(nearest)<=radius*radius:
                water.life.disturb(i,4)
                water.work(i,4)

func known_plot(i:int,t:int) -> bool:
    if mode!=Mode.FARM or survey[i]>0:return true
    # Soil within hand reach can also be used for a seed plan. This
    # grants no survey knowledge, experience or points.
    if t<6:return false
    var gap:=V.position_of(i)-player
    if gap.length()>3.55:return false
    for n:int in range(1,8):
        if not practicable(V.cell(player+gap*(n/8.))):return false
    return true

func reserved(i:int) -> bool:
    for other:int in orders:
        if order_tool(other)>=6 and order_cell(other)==i:return true
    return false

## Ask for work at cell i using job number t. Return true only when a new order was
## added. The worker still has to reach the site and do the work.
func queue_job(i:int,t:int) -> bool:
    if i>=V.COUNT:
        var k:=i-V.COUNT
        if t!=4 or k>=Ings.COUNT or not learned(t) or ings.tilled[k]:return false
        return add_order(WHEAT_JOB+k)
    if t<1 or t>=garden.JOB_END or not practicable(i):return false
    if t==garden.SPREAD:
        if spread_issue(i)!="":return false
    elif t>=6:
        if garden.with_compost(t) and compost_left()<=0:return false
        if mode==Mode.FARM and garden.initial_stage(t)>1:
            if not is_pot(garden.species(t),garden.initial_stage(t)) or pots_free()<=0:return false
        if not garden.allowed(garden.species(t),V.position_of(i)):return false
        if reserved(i):return false
    elif not learned(t):return false
    if not known_plot(i,t):return false
    # One integer stores a pair. Each job gets a block of V.COUNT addresses. The
    # remainder after division (%) recovers the cell. Whole blocks give the job
    # number. work_frame() unpacks it below.
    return add_order(t*V.COUNT+i)

func add_order(code:int)->bool:
    if orders.has(code) or orders.size()>=120:return false
    orders.append(code)
    return true

# The home A* graph does not extend to Lower Ings. Nell joins a run of
# field work at the first strip, walks between parcels in the open field,
# and resumes at her previous garden position when that run ends.
func meet_field(target:Vector2)->void:
    if ings.helper_home.is_finite():return
    ings.helper_home=helper
    helper=target+Vector2(0.,3. if target.y<Ings.CENTRE.y else -3.)
    route.clear()
    duty=0

func leave_field()->void:
    if not ings.helper_home.is_finite():return
    if not orders.is_empty() and orders[0]>=WHEAT_JOB:return
    helper=ings.helper_home
    ings.helper_home=Vector2.INF
    pace_helper=Vector2.ZERO
    route.clear()

func end_work() -> void:
    leave_field()
    if live_actor==1:pace=Vector2.ZERO
    if live_actor==2:pace_helper=Vector2.ZERO
    live_actor=0
    stroke_time=0.
    live_route.clear()
    duty=0
    route.clear()

# Work from the path beside the plant. Both live walking and the minute
# replay use a deterministic, accessible neighbour for the final step.
func work_target(cell:int,tool:int)->Vector2:
    var p:=plan_position(cell)
    if tool==garden.SPREAD:
        for side:Vector2 in [Vector2.UP,Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN]:
            var q:=p+side
            var i:=V.cell(q)
            if q==V.position_of(i) and practicable(i) and not net.is_point_solid(Vector2i(q)) and garden.in_bed(i)<0:
                return q
    return p

func finish_work(actor:int)->void:
    finished+=1
    common.practise(actor)
    if common.alongside(holding):common.hand_shift()
    elif holding.worker:common.recover(7) # Catch breath while the other worker carries on.

## Move a visible worker towards one order. dt is the elapsed time in seconds. If the
## route is blocked, remove that job and let the next one have a turn.
func work_frame(dt:float,farmer_available:bool) -> void:
    if orders.is_empty():return
    var code:=orders[0]
    var cell:=order_cell(code)
    var tool:=order_tool(code)
    var target:=work_target(cell,tool)
    if not live_actor:
        route.clear()
        duty=0
        live_actor=1 if farmer_available and farmer_for_job() else 2
        if cell>=V.COUNT and live_actor==2:meet_field(target)
        var start:=player if live_actor==1 else helper
        if cell>=V.COUNT:live_route=PackedVector2Array([target])
        else:live_route=net.get_point_path(Vector2i(start.round()),Vector2i(target))
        if live_route.is_empty():
            orders.remove_at(0)
            blocked+=1
            end_work()
            return
    var here:=player if live_actor==1 else helper
    while not live_route.is_empty() and here.distance_to(live_route[0])<.015:live_route.remove_at(0)
    var delta:=Vector2.ZERO
    if not live_route.is_empty() and here.distance_to(target)>.60:
        var next:=here.move_toward(live_route[0],dt*2.45)
        delta=(next-here)/maxf(.0001,dt)
        if live_actor==1:player=next
        else:helper=next
    else:
        var practice:=common.build(live_actor-1)
        var together:=common.alongside(holding)
        if together:practice+=common.build(Common.HAND)
        stroke_time+=dt*(1.+.16*practice)*(1.4 if together else (.8 if holding.energy<12 else 1.))
        duty=1 if stroke_time<.58 else 2
        if stroke_time>=1.16:
            if apply(cell,tool,false):
                finish_work(live_actor-1)
                if live_actor==2:stamina=maxi(0,stamina-common.cost(holding))
            else:blocked+=1
            orders.remove_at(0)
            end_work()
            return
    if live_actor==1:pace=delta
    else:pace_helper=delta

func crew() -> void:
    if live_actor:end_work()
    pace_helper=Vector2.ZERO
    if orders.is_empty():
        stamina=mini(100,stamina+1)
        common.recover(1)
        return
    var effort_cost:=common.cost(holding)
    if stamina<effort_cost:
        stamina+=1
        return
    var code:=orders[0]
    var cell:=order_cell(code)
    var tool:=order_tool(code)
    var target:=work_target(cell,tool)
    if cell>=V.COUNT:
        meet_field(target)
        if helper.distance_to(target)>.05:
            var from_here:=helper
            helper=helper.move_toward(target,1.)
            pace_helper=(helper-from_here)*4.
            return
    elif helper.distance_to(target)>.05:
        if route.is_empty():
            route=net.get_point_path(Vector2i(helper.round()),Vector2i(target))
            if route.is_empty():
                orders.remove_at(0)
                blocked+=1
                return
            if route.size()>1:route.remove_at(0)
        var last:=helper
        helper=route[0]
        route.remove_at(0)
        pace_helper=(helper-last)*4.
        return
    duty+=1
    if duty<(2 if common.alongside(holding) else 3):return
    if apply(cell,tool,false):finish_work(Common.NELL)
    else:blocked+=1
    stamina-=effort_cost
    duty=0
    orders.remove_at(0)
    leave_field()

## Run a single ordinary farm minute. Read from top to bottom for the order of events.
## A plant experiences the water left after rain, soaking and runoff.
func advance(working:bool=false) -> void:
    if not working:crew()
    tick_rain=shower_at(minute)
    var liquid:=water.liquid(tick_rain,air().temp,1)
    home.advance(minute,1,water.climate,water.weather_seed)
    # exported_ml is a running total. Subtract this reading later to find just the
    # water that left during this minute. Otherwise the wheel could earn power from
    # the same water over and over.
    var before:=water.exported_ml
    holding.roof_time=minute
    if (water.tick+1)%20==0:water.patch.root_map(garden)
    water.advance(liquid,air().drying)
    home.charge+=holding.generate(water.exported_ml-before,minute,home.CAPACITY-home.charge)
    chores(minute,1)
    garden.advance(water,minute)
    if flag>=0:
        flag_peak=maxi(flag_peak,water.surface[flag])
        flag_flow+=water.flow[flag]
        flag_rain+=liquid
        if liquid:flag_was_wet=true
        elif flag_was_wet:
            flag_was_wet=false
            var result:=4 if flag_peak>=100000 else (2 if flag_flow>flag_rain*.53 else 1)
            last_stamp="Pool" if result==4 else ("Runoff" if result==2 else "Soak")
            stamps|=result
    minute+=1
    # Show the weather for the minute that just began. The ledger above
    # only books a minute of rain once that full minute has elapsed.
    tick_rain=shower_at(minute)

# A byte snapshot owns copies of all value data. The immutable navigation grid stays local.
func values(obj:Object) -> Dictionary:
    var result:Dictionary={}
    for spec:Dictionary in obj.get_property_list():
        var usage:int=spec["usage"]
        if not (usage&PROPERTY_USAGE_SCRIPT_VARIABLE):continue
        var key:=str(spec["name"])
        if typeof(obj.get(key))!=TYPE_OBJECT:result[key]=obj.get(key)
    return result

## Freeze the farm as bytes so a later change to a living array cannot edit the past.
## A new lasting feature needs a matching restore path and a check in
## sim/farm_files.gd.
func snapshot() -> PackedByteArray:
    var data:={"garden":garden.pack(),"trade":values(trade),"walk":values(self),"field":values(water),"traces":water.tracks.pack()}
    # Optional sections preserve the original garden array layout.
    data["common"]=common.pack()
    data["holding"]=holding.pack()
    if holding.lambing.joined>=0:data["tupping"]=holding.lambing.joined
    if holding.leys.moves:data["leys"]=holding.leys.pack()
    if not holding.pollards.dates.is_empty():data["pollards"]=holding.pollards.living(garden.sites)
    if not holding.cut_dates.is_empty():data["verge"]=holding.cut_dates
    var cart:=holding.barrow
    if holding.litter or cart.carried or cart.heads or not cart.fallen.is_empty() or cart.pushing or cart.raw or cart.ripe or cart.waiting or cart.location!=cart.HOME or cart.yaw or cart.assigned():
        data["barrow"]=cart.pack()
    if holding.manure_pairs or holding.batch_length or holding.manure_ready:data["heap_record"]=holding.heap_record()
    if not garden.soil.dressings.is_empty():data["dressings"]=garden.soil.pack_dressings()
    var nutrients:=garden.soil.pack()
    if not nutrients.is_empty():data["root_zone"]=nutrients
    if not holding.fields.pens.is_empty():data["pastures"]=holding.fields.pack()
    if holding.tasks or holding.rounds or holding.last_task:data["rota"]=holding.rota()
    if not holding.scans.is_empty():data["scans"]=holding.scans
    data["fold"]=2
    data["ings"]=ings.pack()
    if ings.helper_home.is_finite():data["wheat_return"]=ings.helper_home
    if parish.visits:data["parish"]=parish.pack()
    if lots.heard:data["thimble"]=lots.pack()
    if trailer.changed:data["trailer"]=trailer.pack()
    if garden.flora.found or not garden.flora.rows.is_empty():data["flower_beds"]=[garden.flora.found,garden.flora.rows]
    data["earth"]=water.earth.pack()
    data["soil_life"]=water.life.pack()
    data["field_soil"]=outer.pack()
    if garden.compost_used:data["compost"]=PackedInt32Array([garden.compost_year,garden.compost_used])
    data["booking"]=trade.booking.pack()
    data["web"]=garden.web.history
    if garden.rules.active:data["scenario"]=garden.rules.values
    data["home"]=home.pack()
    data["diary"]=diary.pack()
    if story.active:data["beck"]=story.pack()
    elif story.timber!=2 or story.crates or story.sold:
        data["cottage"]=PackedInt64Array([story.timber,story.crates,story.sold])
    return var_to_bytes(data)

func move_to_fold(a:Dictionary,b:Dictionary,old_house:bool) -> void:
    # Rebase worked soil against the new terrain, preserving the depth of
    # each furrow in micrometres and leaving all water counters untouched.
    a.valid=valid
    b.roof=water.roof
    b.outlet=water.outlet
    for i:int in V.COUNT:
        var depth:int=b.grade[i]-b.base_grade[i]
        b.grade[i]=water.base_grade[i]+depth
        if old_house and V.paved(V.position_of(i)):
            b.grade[i]=water.base_grade[i]
            b.drainage[i]=water.base_drain[i]
            b.treatment[i]=0
    b.base_drain=water.base_drain
    b.base_grade=water.base_grade
    # Keep seed, age, vigour and yields if a new wall covers a saved crop.
    # Search nearby first. Only upgraded saves pay this one-off cost.
    for i:int in range(1,garden.sites.size()):
        var site:=garden.sites[i]
        var under_shed:=V.shed(site) or site.distance_to(V.BUTT)<.65 or water.roof.has(V.cell(site))
        if not under_shed and (not old_house or site.y<16. or site.x>10. or practicable(V.cell(site))):continue
        var distance:=INF
        var next:=site
        for j:int in V.COUNT:
            var p:=V.position_of(j)
            var d:=p.distance_squared_to(site)
            if d>=distance or maxf(absf(p.x),absf(p.y))>37. or not practicable(j):continue
            if garden.nearest(p,.70)>=0 or p.distance_to(V.NETTLE)<.65 or p.distance_to(V.MINT)<.65:continue
            distance=d
            next=p
        garden.sites[i]=next
    garden.refresh()
    for actor:String in ["player","helper"]:
        var p:Vector2=a[actor]
        var old:=(p-Vector2(-16,-12)).abs()
        var home:=(p-V.BARN).abs()
        if V.shed(p) or p.distance_to(V.BUTT)<.64:
            a[actor]=V.SHED+Vector2(0,3.1)
        elif old_house and ((old.x<7.4 and old.y<3.6) or (home.x<7.4 and home.y<3.6)):
            a[actor]=V.DOOR+Vector2(0,1.) if actor=="player" else Vector2(-3,14)
    var cart:=holding.barrow
    var restored_player:Vector2=a.player
    if V.shed(cart.location) or cart.location.distance_to(V.BUTT)<.7 or (cart.pushing and cart.location.distance_to(restored_player)>2.):
        cart.pushing=false
        cart.location=cart.HOME
    # Replan retained work on the new grid. Discard only jobs on lost soil.
    var pending:PackedInt32Array=a.orders
    for j:int in range(pending.size()-1,-1,-1):
        if pending[j]<WHEAT_JOB and not practicable(order_cell(pending[j])):pending.remove_at(j)

## Replace the current farm from a saved snapshot. If an older snapshot lacks a value,
## give it a fresh default here. Otherwise a second farm could inherit the first one's
## history.
func restore(raw:PackedByteArray) -> void:
    var was_built:=not holding.fields.pens.is_empty()
    if was_built:mark_yards(false)
    var all:Dictionary=bytes_to_var(raw)
    common=Common.new()
    if all.has("common"):
        var details:Array=all.common
        common.restore(details)
    story=Beck.new()
    trailer=Haul.new()
    if all.has("trailer"):
        var saved_trailer:Array=all.trailer
        trailer.restore(saved_trailer)
    lots=Lots.new()
    if all.has("thimble"):
        var saved_plots:PackedInt32Array=all.thimble
        lots.restore(saved_plots)
    parish=Parish.new()
    if all.has("parish"):
        var notes_from_valley:PackedInt32Array=all.parish
        parish.restore(notes_from_valley)
    ings=Ings.new()
    if all.has("ings"):
        var vale_data:Array=all.ings
        ings.unpack(vale_data)
        if all.has("wheat_return"):ings.helper_home=all.wheat_return
    else:
        var prior_day:int=all.walk.minute
        ings.season=floori(prior_day/525600.)
    if all.has("beck"):
        var book:PackedInt64Array=all.beck
        story.restore(book)
    elif all.has("cottage"):
        var craft:PackedInt64Array=all.cottage
        story.timber=craft[0]
        story.crates=craft[1]
        story.sold=craft[2]
    holding=Holding.new()
    if all.has("holding"):
        var ledger:PackedInt64Array=all.holding
        holding.restore(ledger)
    if all.has("tupping"):
        var visit:int=all.tupping
        holding.lambing.joined=visit
    if all.has("leys"):
        var fields:PackedInt32Array=all.leys
        holding.leys.restore(fields)
    if all.has("pollards"):
        var limbs:Dictionary=all.pollards
        holding.pollards.dates.assign(limbs)
    if all.has("verge"):
        var dates:Dictionary=all.verge
        holding.cut_dates.assign(dates)
    if all.has("barrow"):
        var cart:Array=all.barrow
        holding.barrow.restore(cart)
    if all.has("heap_record"):
        var batch:PackedInt64Array=all.heap_record
        holding.restore_heap(batch)
    if all.has("pastures"):
        var livestock:PackedInt64Array=all.pastures
        holding.fields.restore(livestock)
    if all.has("scans"):holding.scans=all.scans
    if all.has("rota"):
        var jobs:PackedInt64Array=all.rota
        holding.tasks=jobs[0]
        holding.next_task=jobs[1]
        holding.last_task=jobs[2]
        holding.rounds=jobs[3]
    water.patch.holding=holding
    water.earth.foundations=holding.fields
    if was_built or all.has("pastures"):water.patch.rescreen()
    var config:PackedInt32Array=all.get("scenario",PackedInt32Array())
    garden.rules.choose(config)
    if all.has("diary"):
        var record:Array=all.diary
        diary.restore(record)
    else:diary=Notes.new()
    # Version 0.2.23 had no home ledger. Always reset when loading it,
    # even after playing a solar-free challenge in this same process.
    if all.has("home"):
        var ledger:Array=all.home
        home.restore(ledger)
    else:home=Home.new()
    var crops:Array=all["garden"]
    garden.flora=garden.Flora.new()
    if all.has("flower_beds"):
        var saved_beds:Array=all.flower_beds
        garden.flora.found=saved_beds[0]
        garden.flora.rows=saved_beds[1]
    garden.restore(crops)
    var nutrients:PackedInt32Array=all.get("root_zone",PackedInt32Array())
    garden.soil.restore(nutrients)
    var history:PackedInt64Array=all.get("dressings",PackedInt64Array())
    garden.soil.restore_dressings(history)
    holding.groundcover=garden.soil.living
    var ledger_compost:PackedInt32Array=all.get("compost",PackedInt32Array([0,0]))
    garden.compost_year=ledger_compost[0]
    garden.compost_used=ledger_compost[1]
    garden.web=garden.Web.new()
    if all.has("web"):
        var records:PackedInt32Array=all.web
        garden.web.restore(records)
    var goods:Dictionary=all["trade"]
    for key:String in goods:trade.set(key,goods[key])
    var order:PackedInt64Array=all.get("booking",PackedInt64Array([0,0,0]))
    trade.booking.load_data(order)
    trade.update_help()
    var a:Dictionary=all["walk"]
    var b:Dictionary=all["field"]
    var moved:bool=all.get("fold",0)<2
    if moved:move_to_fold(a,b,not all.has("fold"))
    for key:String in a:set(key,a[key])
    if moved:end_work()
    for key:String in b:water.set(key,b[key])
    if not all.has("barrow"):holding.recover_bedding(minute)
    if all.has("pastures"):mark_yards(true)
    if not all.has("web"):garden.census(water,minute)
    var traces:PackedByteArray=all["traces"]
    water.tracks.restore(traces)
    var contact:Array=all.get("earth",[])
    water.earth.restore(contact)
    var life_data:Array=all.get("soil_life",[])
    water.life.restore(life_data,holding.fields)
    var hills:Array=all.get("field_soil",[])
    outer.restore(hills,story,ings,day(),water.earth.rain)
    water.patch.root_map(garden)

func unqueue() -> void:
    if orders.is_empty():return
    orders.remove_at(orders.size()-1)
    if orders.is_empty():end_work()

## Run scheduled work between absolute minute t and t + minutes. Count events at the
## end of the interval. The next call starts there and must skip them.
func chores(t:int,minutes:int)->void:
    for row:PackedInt64Array in holding.fields.pens:
        if not row[Pasture.ROOF]&Pasture.SOLAR:continue
        var now:=maxi(row[Pasture.READY],t)
        while now<t+minutes and home.charge<Home.CAPACITY:
            var air_at:=water.climate.at(now,water.weather_seed)
            var span:=mini(60-posmod(now,60),t+minutes-now)
            if absf(12.-floorf(posmod(now,1440)/60.)-.5)<air_at.day_length*.5 and air_at.cloud<.85:
                home.charge=mini(Home.CAPACITY,home.charge+span)
            now+=span
    # A daytime first collection is always earlier than the next dawn.
    # Process it even when a long skip crosses both appointments at once.
    if common.invitation>t and common.invitation<=t+minutes:
        common.exchange(trade,holding,common.invitation)
    var from_time:=t
    var day_id:=floori(t/1440.)
    # There are 1,440 minutes in a day and 420 before 07:00. Use a loop because a fast
    # forecast can cross several mornings in one call.
    var dawn:=day_id*1440+420
    if dawn<=t:dawn+=1440
    while dawn<=t+minutes:
        # Settle exactly the wages and batches due before this shift.
        trade.pennies=holding.work_time(from_time,dawn-from_time,trade.pennies)
        from_time=dawn
        var d:=floori(dawn/1440.)
        if story.active:trade.pennies=story.dawn(d,trade.pennies)
        ings.next_crop(d)
        common.morning(trade,holding,dawn)
        morning_round(dawn)
        var h:=holding
        h.slugs=mini(100,h.slugs+7)
        if h.duck_auto:h.let_out(d,dawn)
        if h.hens>=0:
            h.hen_days+=1
            h.add_litter(Holding.Cart.HENS,1)
            animal_soil(h.RUNS[h.hens],false,h.hen_days)
        if h.pigs>=0:
            h.pig_days+=1
            h.add_litter(Holding.Cart.PIGS,2)
            animal_soil(h.PADDOCKS[h.pigs],true,h.pig_days)
        var temp:=water.climate.at(dawn,water.weather_seed).temp
        water.patch.root_map(garden)
        water.life.dawn(water,garden.soil,temp)
        outer.dawn(d,temp,water.earth.rain,story,ings)
        garden.soil.dawn(water.absorbed,temp,Season.factor("hardy",dawn))
        pasture_round(dawn)
        dawn+=1440
    trade.pennies=holding.work_time(from_time,t+minutes-from_time,trade.pennies)

func animal_soil(p:Vector2,pig:bool,days:int)->void:
    # A daily strip rather than a per-hoof soil simulation. Repeated
    # trampling on wet ground reduces intake, even after the pen moves.
    for x:int in range(-1,2):
        var q:=p+Vector2(x,posmod(days-1,3)-1)
        var i:=V.cell(q)
        if not practicable(i) or garden.nearest(q,.72)>=0:continue
        var damage:=days>5 or (pig and (water.surface[i]>0 or water.absorbed[i]>16500))
        if damage and water.treatment[i]!=8:
            water.drainage[i]=maxi(18,water.drainage[i]>>1)
            holding.compacted+=1
        var kind:=8 if damage else (7 if pig else 6)
        water.life.disturb(i,kind)
        if water.treatment[i]!=kind:
            water.treatment[i]=kind
            water.tracks.sweep(q,q,1 if damage else (3 if pig else 2))
            water.revision+=1
        if pig:holding.last_rooted=i
        else:holding.last_scratched=i

func place_cover(at:Vector2,kind:int)->bool:
    if not at.is_finite() or kind not in [1,2]:return false
    var p:=at.round()
    if maxf(absf(p.x),absf(p.y))>36. or holding.fields.overlaps(p,2.5):return false
    for x:int in range(-2,3):
        for z:int in range(-2,3):
            var q:=p+Vector2(x,z)
            if not practicable(V.cell(q)) or q.distance_to(holding.BIN)<2.:return false
            var crop:=garden.nearest(q,.71)
            if crop>=0 and garden.card(crop).is_tree:return false
    holding.centre=V.cell(p)
    holding.cover=kind
    return true

# Move a shelter only if the same pitch that manual placement would use
# is free. Running in the morning before scratching prevents a sixth pass
# through one strip. Saturated soil can still be damaged by a fresh move.
func move_pen(at:int,hen:bool)->bool:
    var h:=holding
    var spot:=(1+(h.hens if hen else h.pigs))%3
    var p:=h.RUNS[spot] if hen else h.PADDOCKS[spot]
    if garden.nearest(p,3.)>=0 or h.fields.overlaps(p,2.2):return false
    if hen:h.hens=spot
    else:h.pigs=spot
    h.improve(at,hen)
    return true

func morning_round(at:int)->void:
    var h:=holding
    if not h.tasks:return
    if not h.worker:
        h.last_task=8
        return
    if h.spirit<38:
        h.last_task=6
        return
    # One helper can do one ready job. Start after yesterday's job so
    # endless bedding never starves the compost heap or the pens.
    h.last_task=5
    for step:int in 4:
        var job:=(h.next_task+step)%4
        if (h.tasks&(1<<job))==0:continue
        match job:
            0:
                if not h.take_bedding():continue
            1:
                if h.heap>=0 or h.green<1 or h.brown<1:continue
                h.mix(at)
            2,3:
                var hen:=job==2
                if (h.hens if hen else h.pigs)<0 or (h.hen_days if hen else h.pig_days)<4:continue
                if not move_pen(at,hen):
                    h.last_task=7
                    continue
        h.next_task=(job+1)%4
        h.last_task=job+1
        h.rounds+=1
        common.hand_shift()
        # A practised hand paces the round without exhausting themselves.
        if common.build(Common.HAND)<.5 or h.rounds%3==0:h.spirit-=1
        return

# Dynamic structures stay out of the immutable navigation signature in
# older saves. Validate the whole footprint again when committing a plan.
func to_clear(k:int,p:Vector2,turn:int)->Array[Vector2]:
    var result:Array[Vector2]=[]
    for cell:int in garden.soil.ivy:
        var point:=V.position_of(cell)
        if Pasture.clears(k,p,turn,point):result.append(point)
    for i:int in range(1,garden.sites.size()):
        var q:=garden.sites[i]
        if Pasture.clears(k,p,turn,q):result.append(q)
    for q:Vector2 in tree_species:
        if not holding.fields.removed(q) and Pasture.clears(k,p,turn,q):result.append(q)
    return result

# Static walkability is part of the save schema. Keep player construction
# separate and reapply it to the route grid after a seek or load.
func mark_yards(enabled:bool)->void:
    for row:PackedInt64Array in holding.fields.pens:
        var origin:=Pasture.site(row)
        var r:=Pasture.span(row[Pasture.KIND])
        for x:int in range(-r,r+1):
            for z:int in range(-r,r+1):
                var p:=origin+Vector2(x,z)
                net.set_point_solid(Vector2i(p),not valid[V.cell(p)] or (enabled and holding.fields.solid(p)))

    if enabled:
        var id:=holding.fields.index(Pasture.DUCK)
        if id>=0:
            var row:=holding.fields.pens[id]
            holding.walk_to_water=water_walk(Pasture.site(row),row[Pasture.TURN])

func site_issue(k:int,p:Vector2,turn:int=0)->String:
    var r:=Pasture.span(k)
    var h:=holding
    if not p.is_finite() or maxf(absf(p.x),absf(p.y))+r>37.:return "Outside the farm"
    if h.fields.overlaps(p,r):return "Another enclosure occupies this ground"
    for q:Vector2 in [player,helper,h.BIN,h.DUCKS,h.POOL,h.WALL,V.WELL,V.BUTT]:
        var d:=(q-p).abs()
        if maxf(d.x,d.y)<r+1.7:return "Leave space around people and facilities"
    for j:int in 2:
        var site_id:=h.hens if j==0 else h.pigs
        if site_id>=0:
            var delta:=(p-(h.RUNS[site_id] if j==0 else h.PADDOCKS[site_id])).abs()
            if maxf(delta.x,delta.y)<r+2.65:return "Occupied by a mobile pen"
    # Keep pasture plants inside the fence. Clear only the foundation
    # plus its half-metre apron. The starting apple is a permanent landmark.
    if Pasture.clears(k,p,turn,V.TREE):return "Keep the original orchard apple"
    for q:Vector2 in tree_species:
        var d:=(q-p).abs()
        if maxf(d.x,d.y)<=r+.5 and not Pasture.clears(k,p,turn,q):
            if k!=Pasture.BEE and maxf(d.x,d.y)>=r-.6:return "Move the fence clear of the trunk"
    for z:int in range(-r,r+1):
        for x:int in range(-r,r+1):
            var q:=p+Vector2(x,z)
            var i:=V.cell(q)
            if V.blocked(q) or h.contains(i) or V.paved(q) or V.inside(q) or water.roof.has(i):return "Obstruction or hard ground"
            if not practicable(i):
                var trunk:=false
                for tree:Vector2 in tree_species:
                    if q.distance_squared_to(tree)<1.4:trunk=true;break
                if not trunk:return "Obstruction or hard ground"
            if absf(V.channel(q.y)-q.x)<1.75 or water.surface[i]>20000:return "Flooded or too close to the beck"
            if water.patch.ground[i]==water.patch.PATH:return "Keep the track clear"
    return ""

func start_field(k:int,p:Vector2,f:int,turn:int=0,roof:int=0)->String:
    if k<0 or k>=Pasture.NAMES.size() or not p.is_finite():return "Choose a species and site"
    if holding.fields.index(k)>=0:return "This group already has a home"
    if f<0 or f>2 or (f==2 and not Pasture.nettable(k)) or (k==Pasture.BEE and f!=0):return "Choose a suitable boundary"
    p=p.round()
    if turn<0 or turn>3 or roof<0 or roof>3:return "Invalid plan"
    var issue:=site_issue(k,p,turn)
    if issue!="":return issue
    if k==Pasture.DUCK and water_walk(p,turn).is_empty():return "Turn the gate or choose a clear route to water"
    var timber:=Pasture.cost(k,f)
    if mode==Mode.FARM:
        if trade.pennies<Pasture.PRICES[roof]:return "Choose a cheaper roof or sell produce in town"
        if holding.logs<timber:return "Buy logs in town or choose a simpler enclosure"
        holding.logs-=timber
        trade.pennies-=Pasture.PRICES[roof]
    for cell:int in garden.soil.ivy.keys():
        if Pasture.clears(k,p,turn,V.position_of(cell)):garden.soil.ivy.erase(cell)
    var cleared:=0
    var harvest:=0
    for i:int in range(garden.sites.size()-1,0,-1):
        if Pasture.clears(k,p,turn,garden.sites[i]):
            if garden.card(i).is_tree and garden.stage(i)>=2:harvest+=1
            garden.lift_plant(i)
            cleared+=1
    if cleared:garden.refresh()
    for q:Vector2 in tree_species:
        if not holding.fields.removed(q) and Pasture.clears(k,p,turn,q):harvest+=3
    holding.logs+=harvest
    holding.fields.add(k,p,f,minute,turn,roof,harvest)
    water.life.build(holding.fields)
    var span:=Pasture.span(k)+1
    for x:int in range(-span,span+1):
        for z:int in range(-span,span+1):
            var at:=p+Vector2(x,z)
            if Pasture.clears(k,p,turn,at):water.earth.disturb(at,.71)
    end_work()
    mark_yards(true)
    if harvest:water.patch.rescreen()
    water.patch.root_map(garden)
    return ""

func forage_flower(p:Vector2)->int:
    var best:=-1
    var distance:=100.
    for i:int in garden.sites.size():
        var d:=p.distance_squared_to(garden.sites[i])
        if d>distance or garden.stage(i)!=3:continue
        if garden.card(i).id not in ["apple","damson","squash","gooseberry","blackcurrant","alpine_strawberry","rosemary","white_clover","broad_bean"]:continue
        best=i
        distance=d
    return best

func pasture_round(t:int)->void:
    var h:=holding
    if h.fields.pens.is_empty():return
    var day_id:=floori(t/1440.)
    var weather:=water.climate.at(t,water.weather_seed)
    for row:PackedInt64Array in h.fields.pens:
        if t<row[Pasture.READY]:continue
        var k:=row[Pasture.KIND]
        var p:=Pasture.site(row)
        var yield_count:=0
        if k==Pasture.BEE:
            var fly:=weather.temp>11. and weather.gust<12. and forage_flower(p)>=0
            row[Pasture.LAST]=Pasture.VISITED if fly else Pasture.QUIET
            if fly:row[Pasture.GOODS_HELD]=mini(99,row[Pasture.GOODS_HELD]+1)
            continue
        # Count the departure once. Larger animals need an actual roundup.
        var new_trip:=not row[Pasture.LOOSE] and not row[Pasture.REST] and Pasture.breaks_out(row,day_id,water.weather_seed)
        var loose:=new_trip or (row[Pasture.LOOSE]!=0 and Pasture.urgent(k))
        row[Pasture.LOOSE]=int(loose)
        if new_trip:row[Pasture.TRIPS]+=1
        if loose and Pasture.urgent(k):
            row[Pasture.LAST]=Pasture.QUIET
            continue
        row[Pasture.COMPANY]=0
        if k in [Pasture.HEN,Pasture.GUINEA]:
            for other:PackedInt64Array in h.fields.pens:
                if Pasture.grazes(other[Pasture.KIND]) and other[Pasture.READY]<=t and p.distance_squared_to(Pasture.site(other))<=169.:
                    row[Pasture.COMPANY]=1
                    break
        if row[Pasture.REST]:
            row[Pasture.COVER]=mini(100,row[Pasture.COVER]+21)
            row[Pasture.LAST]=Pasture.RESTED
            continue
        if not row[Pasture.WATER]:
            row[Pasture.LAST]=Pasture.DRY
            continue
        row[Pasture.WATER]-=1
        h.add_litter(Holding.Cart.FIRST_PEN+k,2 if Pasture.large(k) or k==Pasture.PIG else 1)
        var grazing:=15 if k==Pasture.PIG else (6 if Pasture.bird(k) else 10)
        if k==Pasture.SHEEP:grazing+=holding.lambing.grazing(t)
        row[Pasture.COVER]=maxi(0,row[Pasture.COVER]-grazing)
        row[Pasture.LAST]=Pasture.GRAZED
        var i:=V.cell(p)
        if k in [Pasture.PIG,Pasture.HEN,Pasture.GUINEA]:
            animal_soil(p,k==Pasture.PIG,1+day_id%3)
            row[Pasture.LAST]=Pasture.ROOTED if k==Pasture.PIG else Pasture.SCRATCHED
        if k in [Pasture.DUCK,Pasture.PEAFOWL,Pasture.GUINEA,Pasture.HEN]:
            h.slugs=maxi(0,h.slugs-6-row[Pasture.COMPANY]*4)
            row[Pasture.LAST]=Pasture.HUNTED
        if Pasture.large(k) and (water.absorbed[i]>16500 or water.surface[i]>0 or row[Pasture.COVER]<20):
            if water.treatment[i]!=8:
                water.treatment[i]=8
                water.drainage[i]=maxi(18,water.drainage[i]>>1)
                water.revision+=1
                h.compacted+=1
            row[Pasture.LAST]=Pasture.COMPACTED
        if Pasture.grazes(k) or k==Pasture.GOOSE or loose:
            var reach:=float(Pasture.span(k))
            for j:int in garden.sites.size():
                var diff:=(garden.sites[j]-p).abs()
                if maxf(diff.x,diff.y)>reach or garden.stage(j) not in [1,2,3]:continue
                if garden.card(j).is_tree and k not in [Pasture.GOAT,Pasture.CAMEL]:continue
                # Keep the crop's identity and stage. Browsing delays the
                # next stage without deleting a plant or undoing a harvest.
                var floor_age:int=garden.card(j).levels[garden.stage(j)]
                garden.ages[j]=maxi(floor_age,garden.ages[j]-360)
                row[Pasture.LAST]=Pasture.BROWSED
                break
        if row[Pasture.COVER]>=20 and not loose:yield_count=1+row[Pasture.COMPANY]
        row[Pasture.GOODS_HELD]=mini(99,row[Pasture.GOODS_HELD]+yield_count)

# Ask the same navigation grid that Nell uses. A proposed duck run blocks
# its own footprint during the query. Restore all bits before returning.
func water_walk(centre:Vector2,turn:int)->PackedVector2Array:
    var result:=PackedVector2Array()
    if not centre.is_finite() or maxf(absf(centre.x),absf(centre.y))>34.:return result
    var dir:=Vector2.DOWN.rotated(-Pasture.axis(turn)).round()
    var r:=Pasture.span(Pasture.DUCK)
    var start:=Vector2i(centre+dir*(r+1))
    var end:=Vector2i(Holding.MERE.round())
    if net.is_point_solid(start) or net.is_point_solid(end):return result
    var masked:Array[Vector2i]=[]
    for z:int in range(-r,r+1):
        for x:int in range(-r,r+1):
            var tile:=Vector2i(centre)+Vector2i(x,z)
            if not net.is_point_solid(tile):
                masked.append(tile)
                net.set_point_solid(tile)
    var path:=net.get_point_path(start,end)
    for cell:Vector2i in masked:net.set_point_solid(cell,false)
    if path.is_empty():return result
    result.append(centre+dir*r)
    # Greedy line of sight removes the right angles on open pasture.
    var i:=0
    while i<path.size():
        result.append(path[i])
        var j:=path.size()-1
        while j>i+1:
            var direct:=true
            var steps:=ceili(path[i].distance_to(path[j])*4.)
            for n:int in steps:
                var test:=path[i].lerp(path[j],float(n)/steps)
                if net.is_point_solid(Vector2i(test.round())):
                    direct=false
                    break
            if direct:break
            j-=1
        i=maxi(i+1,j)
    result.append(Holding.MERE)
    return result
