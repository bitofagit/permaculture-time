extends Node3D
## One set of scenery, one pair of boots. Survey mode borrows the walking
## country's optics and interactions in place. No scene swap on a doorstep.
const V:=preload("res://sim/valley.gd")
const R:=V.Reach
const D:=preload("res://render_3d/district.gd")
const W:=preload("res://sim/walk.gd")
const Crossing:=preload("res://render_3d/crossings.gd")
const Mill:=preload("res://render_3d/waterworks.gd")
const H:=preload("res://render_3d/longhouse.gd")
const J:=H.J
var house:=H.new()
const Flight:=preload("res://render_3d/murmuration.gd")
var starlings:=Flight.new()
var beck_flock:=Flight.new()
var canal:=preload("res://render_3d/navigation.gd").new()
const Quarter:=preload("res://render_3d/garden_quarter.gd")
var quarter:=Quarter.new()
var outer_fields:=preload("res://render_3d/outer_fields.gd").new()
var trail:=preload("res://render_3d/fell_walk.gd").new()
var fields:D
var parked:=Node3D.new()
var rotor:MeshInstance3D
var becks:=ShaderMaterial.new()
const Fowl:=preload("res://render_3d/waterbirds.gd")
const Mail:=preload("res://render_3d/postbox.gd")
var ducks:Array[MeshInstance3D]=[]
var beds:=-1
var budget:=0.
var lights:Array[OmniLight3D]=[]
var high:=true
var pasture:ShaderMaterial
var precinct:=preload("res://render_3d/precinct.gd").new()
var neighbours:=preload("res://render_3d/neighbour_farms.gd").new()
var allotments:=preload("res://render_3d/thimble_end.gd").new()
var intakes:=preload("res://render_3d/intakes.gd").new()
var current:=-1
var section:=-1
var clockwork:=0.
var obstacles:Array[Rect2]=[]
var detail_anchor:=Vector2.INF
var blueprint:Dictionary[String,ArrayMesh]={}

func setup(w:W,leaves:ShaderMaterial,grass:ShaderMaterial,full:bool)->void:
    high=full
    add_child(house)
    house.name="Mossbeck Longhouse"
    house.position=Vector3(R.HOUSE.x,R.HOUSE_Y,R.HOUSE.y)
    house.build_house()
    for i:int in 8:
        var globe:=OmniLight3D.new()
        globe.position=Vector3(float(i%3-1)*7.,2.55,-4.6 if i<3 else 4.6) if i<6 else Vector3(-5. if i==6 else 5.,2.46,0)
        globe.light_color=Color("FFD299")
        globe.light_energy=1.27 if i<6 else .65
        globe.omni_range=6.
        house.add_child(globe)
        lights.append(globe)
    house.mail(w.story.arrears if w.story.active else 0)
    add_child(trail)
    trail.country.shared_site=true
    trail.position=Vector3(R.ORIGIN.x,R.DROP,R.ORIGIN.y)
    trail.pos=w.player-R.ORIGIN
    trail.setup(w,leaves,grass,full)
    trail.boots_view.hide()
    watercourse()
    place(Crossing.bridge,R.BRIDGE,0.,0.)
    place(Crossing.bridge,R.TAIL,PI*.5)
    place(Crossing.finger,Vector2(-42.6,30.7))
    place(Crossing.finger,Vector2(-9,-61.5))
    place(Crossing.finger,Vector2(-84,-66.9))
    place(Crossing.gate,Vector2(-45,-13))
    place(Mill.mill,R.MILL)
    rotor=place(Mill.wheel,R.MILL)
    rotor.position+=Vector3(5.25,1.2,0)
    place(Mill.sluice,Vector2(.9,-91))
    solid(R.MILL,Vector2(9.25,7.28))
    solid(R.PARK,Vector2(2.22,4.15))
    for i:int in 3:solid(Vector2(-134.+10.*i,-247.),Vector2(5.3,5.3))
    solid(Vector2(-149,-248),Vector2(14.,8.))
    solid(Vector2(-202,-296),Vector2(2.,7.))
    solid(Vector2(-190,-294),Vector2(2.,3.))
    add_child(parked)
    var iron:=D.new()
    iron.detailed=high
    iron.tractor()
    var vehicle:=iron.machine
    vehicle.reparent(parked,false)
    parked.position=V.point(R.PARK,.07)
    iron.free()
    refreshments(w,true)
    intakes.name="Intakes and hay meadows"
    add_child(intakes)
    intakes.raise_walls()
    add_child(precinct)
    precinct.crop.surface=pasture
    precinct.build()
    add_child(neighbours)
    neighbours.build(precinct.add_slab)
    add_child(allotments)
    allotments.build(precinct.add_slab)
    add_child(canal)
    canal.build(solid)
    add_child(starlings)
    starlings.build(true)
    add_child(beck_flock)
    beck_flock.build(false)
    add_child(quarter)
    quarter.build(solid)
    add_child(outer_fields)
    outer_fields.build(solid)
    trail.crossing=passable
    solid(R.BYRE,Vector2(8.2,6.1))
    roadside()
    skyline()

func solid(p:Vector2,span:Vector2)->void:
    obstacles.append(Rect2(p-span*.5,span))

func hold_at(p:Vector2)->Vector3:
    var base:=intakes.nearest_stone(p,.55)
    if base.is_finite():return base
    return precinct.ledge(p)

func passable(p:Vector2,gap:float,clearance:float=0.)->bool:
    if not R.bounded(p) or R.Vale.Canal.blocked(p,gap):return false
    if clearance<1.24 and intakes.blocks_path(p,gap):
        # A raised crossing carries the front wheels onto the cap while
        # the axle is still a metre back. Keep the rest of the wall solid.
        if clearance<.86 or V.Banks.rise(p)<.84:return false
    if not precinct.clear_at(p,gap,clearance):return false
    if R.indoors(p,1.) and not house.free_at(p-R.HOUSE,gap):return false
    if absf(p.x+161.)>1.52 and absf(p.x+161.)<2.2 and absf(p.y+262.)<5.9:return false
    if absf(p.y+64.)>1.52 and absf(p.y+64.)<2.2 and absf(p.x-6.)<5.9:return false
    for rect:Rect2 in obstacles:
        if rect.grow(gap).has_point(p):return false
    return true

func safe_return(p:Vector2)->Vector2:
    # A save may pre-date the clubhouse, an awning or the intakes.
    # Retain a clear spot exactly, otherwise find the closest clear ring.
    if R.plot(p):return p
    var blocked:=not precinct.clear_at(p,.29)
    if not blocked and passable(p,.29):return p
    for radius:int in range(1,19):
        for k:int in 24:
            var q:=p+Vector2.from_angle(k*TAU/24.)*(.5*radius)
            if not R.plot(q) and passable(q,.36):return q
    return p

func place(make:Callable,p:Vector2,angle:=0.,rise:=0.)->MeshInstance3D:
    var key:=str(make.get_method())
    if not blueprint.has(key):
        var m:=J.new()
        make.call(m)
        blueprint[key]=m.bake()
    var node:=MeshInstance3D.new()
    node.mesh=blueprint[key]
    node.name=key.capitalize()
    node.position=V.point(p,rise)
    node.rotation.y=angle
    add_child(node)
    return node

func watercourse()->void:
    var st:=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    # A graded stream and a tributary meet over the tile join. The
    # lower reach colour follows the campaign index, never a second tank.
    for i:int in 224:
        var z:=-40.-i
        st.set_color(Color(1.-smoothstep(.3,1.4,R.T.Bed.main(z)),0,0))
        for side:float in [-1.,1.]:st.add_vertex(Vector3(R.bank_x(z)+R.width(z)*side,R.water(z),z))
        if i>0:
            var a:=i*2
            for k:int in [a-2,a-1,a,a,a-1,a+1]:st.add_index(k)
    for i:int in 305:
        var x:=8.-i
        st.set_color(Color(1.-smoothstep(.3,1.4,R.T.Bed.branch(x)),0,0))
        for side:float in [-1.,1.]:st.add_vertex(Vector3(x,R.T.arm_y(x+304.)+R.DROP,R.T.arm_z(x+304.)+R.ORIGIN.y+side*2.6))
        if i>0:
            var a:=448+i*2
            for k:int in [a-2,a-1,a,a,a-1,a+1]:st.add_index(k)
    st.generate_normals()
    var water:=MeshInstance3D.new()
    water.mesh=st.commit()
    becks.shader=preload("res://render_3d/beck_water.gdshader")
    water.material_override=becks
    water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(water)
    # Paint the actual shallow shelves and give each approach two
    # striped depth posts. They are markers, never invisible barriers.
    var signs:=J.new()
    var sites:=R.crossings()
    for i:int in sites.size():
        var centre:=sites[i]
        var across:=Vector2.DOWN if i>=3 and i<6 else Vector2.RIGHT
        var along:=across.orthogonal()
        var span:=R.width(centre.y) if i<3 else 2.62
        for side:float in [-1.,1.]:
            for edge:float in [-1.,1.]:
                var foot:=V.point(centre+across*side*(span+.67)+along*edge*3.33)-.22*Vector3.UP
                signs.rod(foot,foot+Vector3.UP*1.64,.092,"634433")
                for band:int in 3:
                    var top:=foot+Vector3.UP*(1.18+band*.139)
                    signs.rod(top,top+Vector3.UP*.141,.098,"f4e7c5" if band==1 else "ed9d39")
            for k:int in 17:
                var stone:=centre+across*span*(k-8.)/7.7+along*side*(2.96+.28*sin(float(k)*13.))
                var point:=V.point(stone)
                point.y=maxf(point.y,R.waterline(stone))
                signs.cone(point-Vector3.UP*.09,point+Vector3.UP*.055,.16,.078,"b1a88d" if k%3==0 else "867964",5)
    var marks:=MeshInstance3D.new()
    marks.mesh=signs.bake()
    add_child(marks)

func refreshments(w:W,immediate:=false)->void:
    var day:=floori(w.minute/1440.)
    var b:=w.story
    var digest:=D.Seasons.quarter(w.minute)
    for i:int in 4:digest=digest*9+floori(8.*b.progress(i,day))
    becks.set_shader_parameter("stress",b.pressure*.01 if b.active else .14)
    if beds==digest:return
    if not immediate and budget>0.:return
    beds=digest
    budget=.6
    if fields:
        remove_child(fields)
        fields.queue_free()
    fields=D.new()
    fields.position=Vector3(R.FIELDS.x,R.FIELD_Y,R.FIELDS.y)
    fields.detailed=high
    fields.build_fields(b,day)
    if pasture:pasture.set_shader_parameter("recovery",fields.recovery)
    add_child(fields)

func quality(full:bool)->void:
    if high==full:return
    high=full
    beds=-1
    trail.country.radius=3 if high else 2
    trail.country.core=Vector2i(-999,-999)
    trail.eye.far=153. if high else 102.
    if trail.eye.environment:trail.eye.environment.fog_depth_end=trail.eye.far-9.

func update(w:W,p:Vector2,look:Vector2,over:bool,dt:float,halted:bool)->void:
    intakes.attend(w.player,dt)
    neighbours.update(w,p,0. if halted else dt)
    allotments.update(w.lots,p,0. if halted else dt)
    precinct.refresh(w.ings,w.day(),dt,w.minute)
    precinct.chapel.update(w.ings,p,precinct.t,dt)
    var q:=w.player-R.HOUSE
    trail.world=w
    trail.country.month=D.Seasons.month(w.minute)
    trail.country.winter=trail.country.month in [11,0,1]
    trail.country.snow=clampf(w.water.snow/22000.,0.,1.)
    var centre:=p-R.ORIGIN
    trail.country.move(centre,detail_anchor.distance_squared_to(centre)>48.*48.)
    detail_anchor=centre
    if R.apron(w.player)<0. and not over:
        trail.pos=w.player-R.ORIGIN
        trail.yaw=atan2(-look.x,-look.y)
        trail.stop_animals=halted or wildlife_hold
        trail.update(dt,Vector2.ZERO)
        trail.boots_view.hide()
    if not halted:clockwork+=dt
    rotor.rotation.x=-clockwork*.47
    # Keep brass prompts out of long-distance views and the map.
    for item:Node3D in house.bobbers:item.visible=R.indoors(p,13.)
    house.roof_node.visible=not (over and R.indoors(p,2.))
    for globe:OmniLight3D in lights:globe.visible=R.indoors(p,11.)
    house.mail(w.story.arrears if w.story.active else 0)
    current=-1
    if R.indoors(w.player) and not over:
        house.find_station(q,look,dt)
        current=house.current
    section=R.in_field(p)
    budget-=dt
    refreshments(w)

# The hills are always present. Stream only small props, grass and near
# woodland. The old depressed backdrop exposed the unloaded tile edges.
# Chunk borders use the same vertex positions, including every second
# metre along the farm seam. Beyond the watershed the pitch can widen.
func skyline()->void:
    var coords:=PackedInt32Array([-1488,-1080,-744,-624])
    for i:int in range(-504,505,144):coords.append(i)
    coords.append_array(PackedInt32Array([624,744,1080,1488]))
    # These cuts are the actual edges of the farm insert in reserve space.
    for bound:int in [120,456]:
        coords.insert(coords.bsearch(bound),bound)
    for i:int in coords.size()-1:
        for k:int in coords.size()-1:
            var a:=Vector2i(coords[i],coords[k])
            var b:=Vector2i(coords[i+1],coords[k+1])
            if a.x>=120 and b.x<=456 and a.y>=72 and b.y<=456:continue
            landscape_chunk(a,b)
    # Low Beck continues under the main bridge and out of sight. The
    # surface used to be clipped to the moving window of scenery tiles.
    var river:=SurfaceTool.new()
    river.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i:int in 2861:
        var z:=float(i-1430)
        river.set_color(Color(1.-smoothstep(.3,1.4,R.T.Bed.reserve(z)),0,0))
        for side:float in [-1.,1.]:
            river.add_vertex(Vector3(R.T.channel(z)+side*2.45+R.ORIGIN.x,R.T.water_y(z)+R.DROP,z+R.ORIGIN.y))
        if i:
            var j:=i*2
            for n:int in [j-2,j-1,j+1,j-2,j+1,j]:river.add_index(n)
    river.generate_normals()
    var water:=MeshInstance3D.new()
    water.name="Low Beck"
    water.mesh=river.commit()
    water.material_override=becks
    water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(water)

func landscape_chunk(a:Vector2i,b:Vector2i)->void:
    var step_x:=2 if a.x>=-504 and b.x<=504 else (4 if a.x>=-1080 and b.x<=1080 else 12)
    var step_z:=2 if a.y>=-504 and b.y<=504 else (4 if a.y>=-1080 and b.y<=1080 else 12)
    var cols:=1+floori(float(b.x-a.x)/step_x)
    var st:=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    var idx:=0
    for z:int in range(a.y,b.y+1,step_z):
        var bed:=R.T.channel(z)
        for x:int in range(a.x,b.x+1,step_x):
            var q:=Vector2(x,z)
            var h:=R.T.countryside(q)+R.DROP
            var heather:=maxf(smoothstep(10.,57.,h),smoothstep(64.,151.,-z))
            var tint:=Color("799843").lerp(Color("896550"),heather)
            if absf(x-bed)<3.:tint=Color("796b56")
            st.set_color(tint.srgb_to_linear())
            st.add_vertex(Vector3(x+R.ORIGIN.x,h,z+R.ORIGIN.y))
            if x>a.x and z>a.y:
                st.add_index(idx-cols-1)
                st.add_index(idx-cols)
                st.add_index(idx)
                st.add_index(idx-cols-1)
                st.add_index(idx)
                st.add_index(idx-1)
            idx+=1
    st.generate_normals()
    var back:=MeshInstance3D.new()
    back.name="Moor %d %d"%[a.x,a.y]
    back.mesh=st.commit()
    back.material_override=pasture
    back.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(back)

const Verge:=preload("res://render_3d/edges.gd")
const Way:=preload("res://render_3d/wayside.gd")
const Dairy:=preload("res://render_3d/dairy_lane.gd")
const Bee:=preload("res://render_3d/bee_lane.gd")
const Bird:=preload("res://render_3d/flight.gd")
const Wet:=preload("res://render_3d/waterside.gd")
var sky:Array[MeshInstance3D]=[]
var heron:MeshInstance3D
var hare_stop:=-1
var wildlife_hold:=false
var hedges:=preload("res://render_3d/hedge_life.gd").new()
var river:=preload("res://render_3d/river_life.gd").new()
var stops:Array[Vector2]=[]
var tags:Array[String]=[]
var tales:Array[String]=[]

func stop(model:Callable,p:Vector2,tag:String,story:String,angle:=0.)->void:
    place(model,p,angle)
    stops.append(p)
    tags.append(tag)
    tales.append(story)

func roadside()->void:
    place(intakes.cowhouse,R.BYRE)
    stop(Waymarks.milestone,R.BYRE+Vector2(4.65,3.85),"Hay mew","Hay upstairs, cattle below. Dad said the best thing about this barn was all the cart journeys it saved.")
    stop(Dairy.dairy,Vector2(-44,24),"Milk stand","Two dozen churns went out each dawn. Dad kept these two for the roses.")
    stop(Way.trough,Vector2(-52,17.6),"Stone trough","Look at the overflow. Where could the water pool before it runs downhill?")
    stop(Bee.apiary,Vector2(-48.7,7),"Hives","When the fruit trees finish flowering, what will the bees visit next?")
    place(Bee.apiary,Vector2(-49.9,7))
    stop(Bee.hotel,Vector2(-41.4,-4),"Hollow stems","A nest is half the job. Look for flowers within a short flight.")
    stop(Bee.stile,Vector2(-49,-13),"Old stile","The old field boundary ran all the way to the mill.")
    stop(Way.bench,Vector2(-48.4,19.),"Nell’s seat","Nell carved a little owl under here. She swears she saw it wink.",PI)
    stop(Way.cart,Vector2(-42,-19),"Fern cart","The wheels seized up years ago. A whole little wood is making a start in there.")
    stop(Dairy.plough,Vector2(-57,-37),"Last furrow","Dad scratched a date into the steel. The last year the big field paid its way.")
    stop(Dairy.scarecrow,Vector2(-85,-78),"Albert","That crow’s been commuting here on Albert’s shoulder since Easter.")
    stop(Way.shelter,Vector2(18,-71),"Shepherd’s shelter","Sit out a shower here and watch the water pass under the bridge.")
    stop(Wet.gauge,Vector2(1.5,-68),"Flood gauge","The notch above your head marks the year the Ings became a lake.")
    stop(Wet.sampler,Vector2(-1,-72),"Beck samples","Compare the beck after a shower with the bare ground uphill.")
    stop(Wet.hide,Vector2(14,-122),"Kingfisher hide","Wait for a flash of blue just above the water.",PI*.5)
    hare_stop=stops.size()
    stops.append(Vector2(-72,-68))
    tags.append("Hare")
    tales.append("The one pair of ears that hears the tractor before Dad starts it.")
    for i:int in 5:
        var make:=Bird.kite if i==0 else (Bird.lapwing if i<4 else Bird.fisher)
        sky.append(place(make,Vector2.ZERO))
    footpath()
    place(Mail.bootbrush,Vector2(-49.9,26.6),PI*.5)
    place(Mail.postbox,Vector2(-199,-289))
    place(Mail.board,Vector2(-42.4,25.45),PI*.5)
    place(Mail.board,Vector2(-85.,-66.),.5)
    heron=place(Fowl.heron,Vector2(9.78,-97.),-.8)
    for i:int in 5:ducks.append(place(Fowl.mallard_hen if i==0 else Fowl.duckling,Vector2.ZERO))
    var rng:=RandomNumberGenerator.new()
    rng.seed=6092
    var hedge:Array[Transform3D]=[]
    var flowers:Array[Transform3D]=[]
    var reeds:Array[Transform3D]=[]
    var heath:Array[Transform3D]=[]
    for i:int in 24:
        var z:=24.-4.*i
        var p:=Vector2(R.track(z),z)
        var tangent:=(p-Vector2(R.track(z-1.),z-1.)).normalized()
        var rotation_y:=-atan2(tangent.y,tangent.x)
        for side:float in [-1.,1.]:
            var offset:=tangent.orthogonal()*side
            var a:=p+offset*3.6
            if i%6<4 and absf(z+13.)>3. and absf(z-7.)>2.:
                var t:=Transform3D(Basis(Vector3.UP,rotation_y),V.point(a,-.12))
                if side>0. and z< -26. and z> -53.:hedge.append(t)
            for j:int in 2:
                var b:=p+offset*rng.randf_range(2.2,2.9)+tangent*rng.randf_range(-1.8,1.8)
                flowers.append(Transform3D(Basis(Vector3.UP,TAU*rng.randf()).scaled(Vector3.ONE*rng.randf_range(.58,1.09)),V.point(b,-.08)))
    for i:int in 140:
        var z:=rng.randf_range(-248.,-48.)
        if absf(z+64.)<3. or absf(z+85.)<4.:continue
        var p:=Vector2(R.bank_x(z)+(R.width(z)+.68)*(-1. if i%2 else 1.),z)
        reeds.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU),V.point(p,-.11)))
        var q:=Vector2(rng.randf_range(22.,83.),rng.randf_range(-130.,-45.))
        if R.lane_distance(q)>3.:heath.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU),V.point(q,-.07)))
    # Hawthorn breaks along the still-exposed field boundary. Leave
    # open bays at each gate and stagger the bushes away from the track.
    for j:int in 39:
        var z:=-80.-4.1*j
        if absf(z+159.)<6. or j%11==3:continue
        var p:=Vector2(-162.5+.85*sin(z*.12),z)
        hedge.append(Transform3D(Basis(Vector3.UP,PI*.5+.04*sin(z)),V.point(p,-.17)))
    for j:int in 56:
        var x:=-282.+j*5.
        if absf(x+161.)<9.:continue
        var z:=R.T.arm_z(x+304.)+R.ORIGIN.y
        var p:=Vector2(x,z+(-1. if j%2 else 1.)*3.31)
        reeds.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU),V.point(p,-.12)))
    batch(Verge.hedge,hedge)
    batch(Verge.reeds,reeds)
    batch(Verge.foxgloves,flowers)
    batch(Verge.heather,heath)

func batch(make:Callable,poses:Array[Transform3D])->void:
    var m:=J.new()
    make.call(m)
    var group:=MultiMeshInstance3D.new()
    group.multimesh=MultiMesh.new()
    group.multimesh.transform_format=MultiMesh.TRANSFORM_3D
    group.multimesh.mesh=m.bake()
    group.multimesh.instance_count=poses.size()
    for i:int in poses.size():group.multimesh.set_instance_transform(i,poses[i])
    group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(group)

func nature(w:W,where:Vector2,dt:float,loud:float)->void:
    canal.sync(dt)
    starlings.sync(w,where,dt)
    beck_flock.sync(w,where,dt)
    outer_fields.update(where,dt)
    hedges.sync(w,where,dt,loud)
    stops[hare_stop]=hedges.hare.pos
    river.observer=where
    river.sync(w,ducks,sky,heron,dt,loud)

func remember_wildlife()->Dictionary:
    return {"starlings":starlings.pack(),"beck_flock":beck_flock.pack(),"navigation":canal.elapsed,"land":hedges.pack(),"tracks":hedges.tracks(),"beck":river.pack(),"reserve":trail.ranges.save(trail.actors),"wood":neighbours.wood.pack()}

func recall_wildlife(w:W,raw:Variant)->void:
    var d:Dictionary={}
    if raw is Dictionary:d=raw
    canal.elapsed=0.
    if d.get("navigation") is float:
        var canal_time:float=d.navigation
        if is_finite(canal_time):canal.elapsed=clampf(canal_time,0.,1.e8)
    outer_fields.elapsed=canal.elapsed
    starlings.restore(d.get("starlings"))
    beck_flock.restore(d.get("beck_flock"))
    trail.restore_animals(d.get("reserve",{}))
    if d.get("wood") is PackedFloat64Array:
        var wood_data:PackedFloat64Array=d.wood
        neighbours.wood.restore(wood_data)
    else:neighbours.wood.reset()
    if d.get("land") is PackedFloat64Array:
        var land:PackedFloat64Array=d.land
        hedges.restore(land)
        if d.get("tracks") is PackedFloat64Array and hedges.valid(land):
            var prints:PackedFloat64Array=d.tracks
            hedges.recall_tracks(prints)
    else:hedges.reset()
    if d.get("beck") is PackedFloat64Array:
        var water:PackedFloat64Array=d.beck
        river.restore(water)
    else:river.reset()
    nature(w,w.player,0.,0.)

func nearest(p:Vector2)->int:
    var best:=3.25
    var index:=-1
    for i:int in stops.size():
        var d:=p.distance_to(stops[i])
        if d<best:
            index=i
            best=d
    return index

func read(w:W)->String:
    var i:=nearest(w.player)
    if i<0:return ""
    if i==hare_stop:
        if hedges.hare.alarm>0.:return "Hare   ·   Long hind prints in front of the forefeet. Stand back and watch the field edge."
        if hedges.hare.state==hedges.LOOK:return "Hare   ·   Head up. Both ears turned towards us. Stay still."
    if tags[i]=="Beck samples" and w.story.active:
        return "Beck stress %d / 100   ·   Nitrogen %d   ·   Residues %d"%[w.story.pressure,w.story.nitrogen,w.story.residues]
    return tales[i]

func hint(w:W)->String:
    var p:=w.player
    if current>=0:return "E    "+house.At[current]
    if R.indoors(p):return house.room(p-R.HOUSE)+"    ·    Look towards the brass glints"
    if R.apron(p)<=0.:
        if p.distance_to(R.PLACES[7])<13. and not trail.near_town:return "Mossbeck market   ·   Walk under the bunting"
        if trail.near_town:return "E    Mossbeck market"
        if trail.on_hill:return "E    Rest at the stones"
        if trail.monument>=0:return "E    "+R.T.PLACES[trail.monument]
        return ""
    if p.distance_to(R.PARK)<4. and w.story.active:return "E    Tractor   ·   Take a contract"
    if section>=0 and w.story.active:return "E    "+D.Ledger.FIELDS[section]+"     /     "+D.Ledger.FIX[section]
    var i:=nearest(p)
    if i>=0:return "E    "+tags[i]
    if p.distance_to(R.CORNER)<6.:return "Longhouse east   ·   Lower fields south   ·   E    Map"
    return ""

const Bank:=preload("res://render_3d/restoration.gd")
const Waymarks:=preload("res://render_3d/wayfarer.gd")
const Row:=preload("res://render_3d/lane_house.gd")
const Fair:=preload("res://render_3d/trader.gd")
const Clough:=preload("res://render_3d/clough.gd")

func footpath()->void:
    stop(Bank.lysimeter,Vector2(-48,-8),"Soil window","See the old root holes? Rain has a way in. Compare the bare wheelings below.")
    stop(Bank.bundles,Vector2(-34,-67),"Willow hurdle","The cut rods make hurdles. The living strip slows the water reaching the beck.")
    stop(Bank.nursery,Vector2(-72,-67),"Plug nursery","These are for the Ings. Leave room for the beck to spread out in winter.")
    place(Clough.ruin,R.RUIN)
    # Broken parapets follow the actual courses in Clough.ruin. The
    # low eastern end leads to the high gable in reachable steps.
    var level:=V.point(R.RUIN).y+.07
    var ends:Array[float]=[5.55,6.05,6.55,7.05,6.85,6.25,5.45,5.15,3.35,2.55,1.85,2.95,3.65,2.15,1.55,2.75]
    var faces:Array[float]=[5.25,4.85,5.55,4.65,3.95,4.35,4.75,5.15,4.35,3.55,2.85,3.25]
    for k:int in 16:
        var p:=R.RUIN+Vector2(-4.76 if k<8 else 4.76,k%8-3.5)
        precinct.add_slab(p,Vector2(.50,1.),level+ends[k])
    for k:int in 12:
        var p:=R.RUIN+Vector2((-4.15 if k%6<3 else 1.85)+k%3*1.15,-3.76 if k<6 else 3.76)
        precinct.add_slab(p,Vector2(1.12,.5),level+faces[k])
    for side:float in [-1.,1.]:
        precinct.add_slab(R.BRIDGE+Vector2(0,1.8*side),Vector2(11.4,.25),V.point(R.BRIDGE).y+.66)
        precinct.add_slab(R.TAIL+Vector2(1.8*side,0),Vector2(.25,11.4),V.point(R.TAIL).y+.66)
    stop(Waymarks.cairn,Vector2(63,-81),"Clough lookout","Dad’s first map calls this a farmhouse. The next one simply says ‘excellent blackberries’.")
    stop(Waymarks.cairn_seat,Vector2(54,-77),"The high seat","From here, pick out the pale scars where the tractors used to turn.",PI)
    for p:Vector2 in [Vector2(-26,27),Vector2(-48,-24),Vector2(-57,-46),Vector2(-78,-106),Vector2(-84,-185),Vector2(-84,-251),Vector2(-120,-251),Vector2(-158,-254),Vector2(-164,-275),Vector2(-179,-288)]:
        place(Waymarks.milestone,p)
    for p:Vector2 in [Vector2(-192,-292),Vector2(-200,-292),Vector2(-188,-298),Vector2(-204,-298)]:
        place(Waymarks.lantern,p)
    place(Row.bunting,Vector2(-196,-291))
    for side:float in [-1.,1.]:
        var frontage:=Vector2(-196.+9.5*side,-292.)
        place(Row.cottage,frontage,-side*PI*.5)
        solid(frontage,Vector2(5.,7.))
    place(Fair.orchard_stall,Vector2(-202,-294),PI*.5)
    place(Fair.bakery,Vector2(-190,-294),-PI*.5)
    place(Fair.wool_stall,Vector2(-202,-298),PI*.5)
    # Seeded, spatially binned verge grass uses the existing weather
    # material. Only batches within walking distance reach the GPU.
    var rng:=RandomNumberGenerator.new()
    rng.seed=846
    var crops:Dictionary={}
    for i:int in 13500:
        var p:=Vector2(rng.randf_range(-103.,90.),rng.randf_range(-114.,72.))
        if maxf(absf(p.x),absf(p.y))<40. or R.indoors(p,1.) or R.lane_distance(p)<1.94:continue
        if p.y< -70. and p.x<12. or p.y< -40. and absf(p.x-6.)<5. or p.distance_to(R.RUIN)<7.:continue
        var k:=Vector2i((p/28.).floor())
        if not crops.has(k):
            var list:Array[Transform3D]=[]
            crops[k]=list
        var batch_list:Array[Transform3D]=crops[k]
        batch_list.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*rng.randf_range(.65,1.46)),V.point(p,-.064)))
    for key:Vector2i in crops:
        var group:Array[Transform3D]=crops[key]
        trail.country.add_batch(self,trail.country.meadow,group,true)
