extends Node3D
## Mossbeck's inbye walls. Each run is a continuous centre line in map
## metres. A break between runs is a genuine opening, never a hidden rail.
## The low-detail wall, loose facing stones and walking test use that same
## line, so the gate you see is also the gate the wheelbarrow can use.
const V:=preload("res://sim/valley.gd")
const R:=V.Reach
const J:=preload("res://render_3d/joinery.gd")
const STONE:Array[String]=["766E60","83796A","968974","887E6E","686659","A5977A","756F65"]
var rng:=RandomNumberGenerator.new()
var ribs:=J.new()
var corners:=J.new()
var blocks:Dictionary={}
var lines:Dictionary={}
var metres:=0.
var survey_lines:=PackedVector2Array()
var gates:Array[Vector2]=[]
const Cross:=preload("res://render_3d/field_crossings.gd")
var gaps:Array[Vector2]=[]
# Endpoints match wall runs below. Select stretches away from the holding.
const BROKEN:=[Vector2(-190,-127),Vector2(-207,-148),Vector2(-194,-226),
    Vector2(65,-117),Vector2(19,-140),Vector2(47,-200),Vector2(35,-222),
    Vector2(-230,-292),Vector2(-271,-289),Vector2(86,-394),Vector2(161,-472),
    Vector2(317,-428),Vector2(305,-387)]

func raise_walls()->void:
    rng.seed=1853
    # Longhouse and the little hay meadows. The barn sits at the end of
    # a gated branch, so a cart need not turn on the longhouse doorstep.
    run([-72,36,-85,39,-107,41,-127,38,-131,22,-130,8,-123,-12,-104,-14])
    run([-99,-14,-84,-10,-78,1,-74,16,-72,20])
    run([-74,16,-64,15,-55,16,-50,15])
    # The cowhouse makes up eight metres of the northern boundary.
    # Close its two yards back onto the old masonry. Hands and vehicles
    # use the gates, stock stay in the sheltered grazing strips.
    run([-130,8,-125,8])
    gate(Vector2(-125,8),Vector2(-120,8))
    run([-120,8,-115,8])
    run([-107,8,-102,8])
    gate(Vector2(-102,8),Vector2(-97,8))
    run([-97,8,-91,8,-84,8,-78,1])
    run([-104,-14,-104,8])
    # Cattle have their own entrance beside the stone byre.
    run([-91,8,-91,20,-106,20,-106,16])
    run([-106,12,-106,8])
    gate(Vector2(-106,12),Vector2(-106,16))
    run([-123,-12,-130,-32,-122,-48,-107,-55,-90,-55])
    run([-78,1,-68,1,-54,4,-50,5])
    run([-85,39,-86,46])
    gate(Vector2(-86,46),Vector2(-86.5,50.5))
    run([-86.5,50.5,-87,61,-113,65,-121,52,-127,38])
    run([-50.6,36,-54,49,-73,53,-87,61])
    run([-73,53,-74,43,-73,40])
    run([-50.6,36,-28,43,-14,43,-8,40])
    run([-8,45,-12,65,-27,77,-43,74,-54,49])
    gate(Vector2(-104,-14),Vector2(-99,-14))
    # Two sides of a drove lane. Vertical breaks let hives, stiles and
    # the sample point be reached on foot without crossing a solid wall.
    gate(Vector2(-50,10),Vector2(-50,5))
    gate(Vector2(-42.6,23),Vector2(-42,19))
    gate(Vector2(-8,40),Vector2(-8,45))
    run([-50,15,-50,10])
    run([-50,5,-50.3,1])
    gate(Vector2(-50.3,1),Vector2(-50.6,-3.5))
    run([-50.6,-3.5,-51,-8,-49,-12,-47.4,-13])
    run([-42.6,23,-39,23])
    run([-42,19,-42,9,-39,8.1])
    run([-42,9,-42,0,-42.6,-13])
    run([-42.6,-13,-41,-20,-39,-19.9])
    run([-41,-20,-41,-32,-39,-31.9])
    run([-49,-13,-50,-21,-50,-28])
    run([-50,-21,-69,-24,-78,1])
    run([-69,-24,-75,-27])
    gate(Vector2(-75,-27),Vector2(-79,-29))
    run([-79,-29,-87,-33,-103,-30,-123,-12])
    for sign_x:float in [-1.,1.]:
        var previous:=Vector2(-45.+sign_x*5.,-28.) if sign_x<0. else Vector2(-41,-32)
        for j:int in range(1,13):
            var z:=lerpf(-28. if sign_x<0. else -32.,-60.,j/12.)
            var p:=Vector2(R.track(z)+sign_x*4.65,z)
            if j==5 and sign_x<0.:gate(previous,p)
            else:length_of_wall(previous,p)
            previous=p
        stoop(previous)
    # Bank field, lower headlands, and turnout beside the tractor. Do
    # not run fences across the mill road, the silos or the sheep bridge.
    run([-164,-155,-167,-122,-164,-85,-155,-72,-122,-69,-93,-70,-86,-69])
    run([-164,-163,-167,-190,-165,-225,-159,-242,-157,-247])
    run([-68,-69,-50,-71,-39,-70])
    run([-30,-70,-14,-69,-9,-71])
    run([-107,-55,-127,-67,-122,-69])
    run([-167,-122,-175,-123])
    gate(Vector2(-175,-123),Vector2(-180,-125))
    run([-180,-125,-190,-127,-207,-148,-205,-169,-186,-181,-167,-190])
    run([-165,-225,-176,-225])
    gate(Vector2(-176,-225),Vector2(-181,-226))
    run([-181,-226,-194,-226,-205,-202,-205,-169])
    run([-157,-247,-164,-250])
    run([-76,-247,-55,-249,-25,-247,-6,-244])
    run([-72,-60,-57,-58,-31,-55,-13,-59])
    run([-31,-55,-27,-46,-16,-44])
    gate(Vector2(-164,-155),Vector2(-164,-163))
    # Garden walls end in the old orchard mesh at x=39. Carry each
    # through to an actual intake, with openings onto the high lane.
    run([38.7,23,44,23.3])
    gate(Vector2(44,23.3),Vector2(48.4,23.6))
    run([48.4,23.6,57,24,81,28,98,32])
    run([38.7,7.8,44,8.1])
    gate(Vector2(44,8.1),Vector2(48.1,8.4))
    run([48.1,8.4,58,9,84,7,89,15,81,28])
    run([57,24,57.4,19])
    gate(Vector2(57.4,19),Vector2(57.6,15))
    run([57.6,15,58,9])
    run([38.7,-20.2,43,-19.8])
    gate(Vector2(43,-19.8),Vector2(47,-19.5))
    run([47,-19.5,53,-19,73,-24,86,-10,84,7])
    run([38.7,-32.2,43,-32.1])
    gate(Vector2(43,-32.1),Vector2(47,-32))
    run([47,-32,55,-32,73,-24])
    run([53,-19,56,-6,57,4])
    run([55,-32,51,-45,36,-53,19,-54,12,-46])
    run([51,-45,63,-48,72,-58,81,-76,73,-95,64.9,-92])
    run([55.1,-92,43,-89,27,-85,24,-73,20,-67])
    run([73,-95,69,-104])
    gate(Vector2(69,-104),Vector2(67.5,-108))
    run([67.5,-108,65,-117,34,-140,26,-129,27,-85])
    run([26,-129,24,-132])
    gate(Vector2(24,-132),Vector2(21.9,-135))
    run([21.9,-135,19,-140,23,-170,37,-182,62,-159,34,-140])
    run([37,-182,47,-200,35,-222,16,-234])
    run([21,44,30,43])
    gate(Vector2(30,43),Vector2(35,42.5))
    run([35,42.5,43,42,60,41,84,48,100,45,103,39])
    run([21,44,27,63,58,73,74,65,84,48])
    run([43,42,42,47])
    gate(Vector2(42,47),Vector2(41,51))
    run([41,51,40,58,39,66.8])
    run([98,32,101,28])
    gate(Vector2(101,28),Vector2(104,24.5))
    run([104,24.5,109,19,102,1,84,7])
    # Small closes at the market, beyond the crossing.
    run([-182,-293,-182,-296])
    gate(Vector2(-182,-296),Vector2(-181,-300))
    run([-181,-300,-181,-307,-203,-315,-215,-310])
    gate(Vector2(-215,-310),Vector2(-215.8,-304))
    run([-215.8,-304,-217,-294,-210,-289])
    run([-182,-293,-181,-292.4])
    gate(Vector2(-181,-292.4),Vector2(-178,-290.6))
    run([-178,-290.6,-177,-290,-171,-300,-171,-317,-191,-319,-203,-315])
    run([-217,-294,-225,-292.5])
    gate(Vector2(-225,-292.5),Vector2(-230,-292))
    run([-230,-292,-242,-290,-252,-310,-248,-318])
    # Follow the north verge, then turn the two ends up either side
    # of Market Lane. The bank above the market is still jumpable.
    gate(Vector2(-248,-318),Vector2(-243,-319))
    run([-243,-319,-237,-317,-236,-302])
    run([-224,-316,-224,-319,-215,-319,-215,-310])
    run([-242,-290,-243,-287])
    gate(Vector2(-243,-287),Vector2(-245,-283))
    run([-245,-283,-247,-279,-262,-274,-271,-289,-252,-310])
    # The field headlands stay open for a full header. The old wall and
    # mill yard have both a low shortcut and a cart-sized way round.
    run([-157,-327,-157,-305,-117,-295,-105,-295])
    run([-88,-295,-87,-300])
    run([-157,-344,-148,-344])
    run([-110,-344,-88,-344])
    run([-71,-344,-56,-344])
    run([-39,-344,-14,-344,-12,-381])
    run([-12,-402,-12,-432])
    grid(Vector2(-12,-432),Vector2(-12,-440))
    run([-12,-440,-12,-466,-18,-482])
    run([-165,-353,-166,-418,-165,-423])
    run([-153,-499,-89,-503,-47,-499,-18,-490])
    # Mill Lane crosses at a stock grid. The wheat field has five
    # working entrances for the header and the drill, each with a gate.
    grid(Vector2(-166,-423),Vector2(-164,-429))
    run([-164,-429,-160,-466,-160,-489])
    gate(Vector2(-160,-489),Vector2(-153,-499))
    run([-165,-353,-165,-344,-157,-344])
    gate(Vector2(-148,-344),Vector2(-139,-344))
    run([-139,-344,-126,-344])
    gate(Vector2(-126,-344),Vector2(-117,-344))
    run([-117,-344,-110,-344])
    gate(Vector2(-88,-344),Vector2(-80,-344))
    run([-80,-344,-71,-344])
    gate(Vector2(-56,-344),Vector2(-47,-344))
    run([-47,-344,-39,-344])
    run([-12,-381,-12,-390])
    grid(Vector2(-12,-390),Vector2(-12,-398))
    run([-12,-398,-12,-402])
    run([-18,-482,-18,-490])
    # The loading stage faces the mill yard. Leave the whole High
    # Street, both kerbs and the sight line past the chapel unbroken.
    run([-256,-392,-247,-392,-247,-388,-247,-381,-237,-381])
    run([-223,-381,-218,-381])
    run([222,-465,222,-442])
    run([222,-430,222,-413])
    run([49,-405,86,-394,137,-406,183,-408])
    run([43,-451,96,-460,161,-472,201,-461])
    run([255,-457,288,-459,317,-428,305,-387,270,-368,255,-367])
    Cross.draw(corners)
    finish()

func run(points:Array[float])->void:
    var a:=Vector2(float(points[0]),float(points[1]))
    for j:int in range(2,points.size(),2):
        var b:=Vector2(float(points[j]),float(points[j+1]))
        length_of_wall(a,b)
        a=b

func gate(a:Vector2,b:Vector2)->void:
    gates.append((a+b)*.5)
    stoop(a)
    stoop(b)
    if R.Vale.owns((a+b)*.5) or a.x== -164. or a.x== -160.:
        for edge:Vector2 in [a,b]:
            var hinge:=V.point(edge)
            var half:=V.point((a+b)*.5)-hinge
            var end:=Vector3(Vector2(half.x,half.z).length(),half.y,0.)
            var m:=J.new()
            for j:int in 5:
                var lift:=Vector3.UP*(.25+.215*j)
                m.beam(lift,end+lift,.097,"956F49" if j<4 else "C49661")
            for tip:Vector3 in [Vector3.ZERO,end]:
                m.box(tip+Vector3.UP*.68,Vector3(.105,1.08,.126),"614632")
            m.beam(Vector3.UP*.28,end+Vector3.UP*1.12,.109,"785135")
            m.box(end+Vector3.UP*.92,Vector3(.17,.08,.168),"34433C")
            var leaf:=MeshInstance3D.new()
            leaf.mesh=m.bake()
            leaf.position=hinge
            leaf.rotation.y=-atan2(half.z,half.x)
            add_child(leaf)
            swings.append(leaf)
            closed.append(leaf.rotation.y)
            mouths.append((a+b)*.5)
        return
    # Open oak gate against the wall, hinges on the uphill stoop.
    var along:=(a-b).normalized()
    var off:=along.orthogonal()*.44
    var left:=V.point(a+off)
    var right:=V.point(a+off+along*3.15)
    for j:int in 5:
        var h:=Vector3.UP*(.26+.20*j)
        corners.beam(left+h,right+h,.087,"977049")
    for p:Vector3 in [left,right]:corners.box(p+Vector3.UP*.65,Vector3(.13,1.12,.13),"674831")
    corners.beam(left+Vector3.UP*.26,right+Vector3.UP*1.06,.083,"76523B")

var swings:Array[MeshInstance3D]=[]
var mouths:Array[Vector2]=[]
var closed:PackedFloat32Array=[]
var grids:Array[Vector2]=[]

func attend(p:Vector2,dt:float)->void:
    # Begin swinging well before a fast quad reaches the threshold.
    # A camera pan or a member of the herd cannot open a gate.
    for i:int in swings.size():
        var d:=mouths[i].distance_to(p)
        var opening:=1.-smoothstep(6.,16.,d)
        var turn:=1.52 if i%2 else -1.52
        var target:=closed[i]+turn*opening
        swings[i].rotation.y=target if d<5. else move_toward(swings[i].rotation.y,target,dt*8.)

func grid(a:Vector2,b:Vector2)->void:
    grids.append((a+b)*.5)
    stoop(a)
    stoop(b)
    var normal:=a.direction_to(b).orthogonal()
    for j:int in range(-7,8):
        var side:=normal*(j*.155)
        corners.beam(V.point(a+side,.046),V.point(b+side,.046),.105,"454944" if j%2 else "69706D")

func stoop(p:Vector2)->void:
    var foot:=V.point(p)
    corners.box(foot+Vector3.UP*.57,Vector3(.47,1.62,.52),"84796A")
    corners.box(foot+Vector3.UP*1.39,Vector3(.52,.12,.55),"AA9E86")

func length_of_wall(a:Vector2,b:Vector2)->void:
    if a in BROKEN and a.distance_to(b)>14.:
        var c:=a.lerp(b,.49)
        # Protect the whole footprint of the fallen stones, including
        # boundary walls where only one side belongs to the player.
        var outside:=true
        for plot:Rect2 in R.Vale.DEED:
            if plot.grow(10.).intersects(Rect2(a,b-a).abs().grow(.25)):outside=false
        if outside:
            var tangent:=a.direction_to(b)
            gaps.append(c)
            Cross.ragged(corners,c,tangent)
            solid_run(a,c-tangent*2.83)
            solid_run(c+tangent*2.83,b)
            return
    solid_run(a,b)

func solid_run(a:Vector2,b:Vector2)->void:
    # Keep each intact span once for the M map, before splitting into physics bins.
    survey_lines.append(a)
    survey_lines.append(b)
    var span:=a.distance_to(b)
    metres+=span
    var dir:=(b-a)/span
    var heading:=Basis(Vector3.UP,-atan2(dir.y,dir.x))
    var side:=Vector3(-dir.y,0.,dir.x)
    # Split at short intervals so both steep descents and shallow banks
    # have foundations. Index each segment locally. The query only
    # needs one bin since we insert into every bin the padded line touches.
    var count:=ceili(span/1.35)
    for j:int in count:
        var p:=a.lerp(b,float(j)/count)
        var q:=a.lerp(b,float(j+1)/count)
        var lo:=Vector2i(((p.min(q)-Vector2.ONE*2.)/8.).floor())
        var hi:=Vector2i(((p.max(q)+Vector2.ONE*2.)/8.).floor())
        for z:int in range(lo.y,hi.y+1):
            for x:int in range(lo.x,hi.x+1):
                var key:=Vector2i(x,z)
                if not lines.has(key):lines[key]=PackedVector2Array()
                var data:PackedVector2Array=lines[key]
                data.append(p)
                data.append(q)
        var left:=V.point(p)
        var right:=V.point(q)
        var depth:=side*.18
        var u:=Vector3.UP
        var top:=.94+.045*sin(q.x*.9+q.y)
        # Continuous rubble core is also the far silhouette.
        var edge:=right-left
        ribs.prism(left-edge*.025+u*.27,right+edge*.025+u*.27,depth,u*top*.62,"786F61")
        ribs.prism(left+u*.89,right+u*.89,depth*1.16,u*.115,"948975")
        var key:=Vector2i(((p+q)/96.).floor())
        if not blocks.has(key):blocks[key]=[]
        var section:Array=blocks[key]
        for tier:int in 4:
            var n:=3 if tier==3 else 2
            for k:int in n:
                var t:=(float(k)+.5)/n
                var h:=.16+.233*tier+rng.randf_range(-.032,.032)
                var base:=left.lerp(right,t)+u*h
                var size:=Vector3(span/count/n*1.04,.326 if tier==3 else .283,.62-.043*tier)
                var rot:=heading*Basis(Vector3.UP,rng.randf_range(-.11,.11))*Basis(Vector3.BACK,rng.randf_range(-.12,.12))
                section.append(Transform3D(rot.scaled_local(size),base))

func blocks_path(p:Vector2,gap:float)->bool:
    var key:=Vector2i((p/8.).floor())
    if not lines.has(key):return false
    var data:PackedVector2Array=lines[key]
    for i:int in range(0,data.size(),2):
        var near:=Geometry2D.get_closest_point_to_segment(p,data[i],data[i+1])
        if p.distance_squared_to(near)<(.27+gap)*(.27+gap):return true
    return false

func finish()->void:
    for builder:J in [ribs,corners]:
        var item:=MeshInstance3D.new()
        item.mesh=builder.bake()
        item.name="Gritstone" if builder==ribs else "Gateposts"
        add_child(item)
    var rock:=BoxMesh.new()
    var mat:=StandardMaterial3D.new()
    mat.vertex_color_use_as_albedo=true
    rock.material=mat
    for key:Vector2i in blocks:
        var section:Array=blocks[key]
        var stones:=MultiMesh.new()
        stones.transform_format=MultiMesh.TRANSFORM_3D
        stones.use_colors=true
        stones.mesh=rock
        stones.instance_count=section.size()
        for i:int in section.size():
            var pose:Transform3D=section[i]
            stones.set_instance_transform(i,pose)
            stones.set_instance_color(i,Color(STONE[rng.randi_range(0,STONE.size()-1)]).srgb_to_linear())
        var facing:=MultiMeshInstance3D.new()
        facing.name="Coping %d %d"%[key.x,key.y]
        facing.multimesh=stones
        facing.visibility_range_end=108.
        facing.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(facing)
    blocks.clear()

# A small stone cowhouse with a hay loft. Local north faces the cart track.
static func cowhouse(m:J)->void:
    var random:=RandomNumberGenerator.new()
    random.seed=1987
    m.box(Vector3(0,1.56,0),Vector3(8.,3.65,5.8),"887969")
    for side:float in [-1.,1.]:
        for j:int in 12:
            for k:int in 10:
                var x:=-3.64+.79*k+.12*float(j%2)
                var y:=.12+.27*j
                var colour:=STONE[random.randi_range(0,STONE.size()-1)]
                m.box(Vector3(x,y,side*2.9),Vector3(.78,.26,.13),colour)
                if k<7:m.box(Vector3(side*4.,y,-2.4+k*.8),Vector3(.2,.25,.79),colour)
        m.tri(Vector3(4.*side,3.3,-3.),Vector3(4.*side,5.23,0),Vector3(4.*side,3.3,3.),"807362")
        var verge:=Vector3(0.,3.27,side*3.28)
        var ridge:=Vector3.UP*5.3
        for j:int in 11:
            var a:=verge.lerp(ridge,j/11.)
            var b:=verge.lerp(ridge,(j+1)/11.)
            m.prism(a,b,Vector3.RIGHT*4.38,Vector3.UP*.085,"3B4242" if j%3 else "505556")
        for j:int in 3:
            m.box(Vector3(side*4.115,3.1,-1.24+1.24*j),Vector3(.04,.67,.16),"242C2B")
    m.beam(Vector3(-4.45,5.3,0),Vector3(4.45,5.3,0),.25,"6B6C61")
    for aperture:Vector2 in [Vector2(1.85,1.19),Vector2(-2.1,2.21)]:
        var pos:=Vector3(aperture.x,aperture.y,3.01)
        var h:=2.38 if aperture.x>0. else 1.31
        m.box(pos,Vector3(1.78,h,.09),"252823")
        for j:int in 8:m.box(pos+Vector3(-.74+j*.21,0,.062),Vector3(.20,h-.05,.055),"4E4940" if j%2 else "5A5546")
        m.box(pos+Vector3(0,h*.5+.11,0),Vector3(2.4,.26,.29),"B4A38A")
        for side:float in [-1.,1.]:
            m.box(pos+Vector3(.998*side,0,0),Vector3(.24,h,.24),"A9987A")
            m.box(pos+Vector3(0,side*.33*h,.12),Vector3(1.71,.125,.07),"44342A")
        m.beam(pos+Vector3(-.71,-h*.31,.12),pos+Vector3(.71,h*.31,.12),.12,"826B47")
    for j:int in 3:
        m.box(Vector3(-2.76+j*.97,.43,3.66),Vector3(.94,.84,1.19),"C19847")
        for side:float in [-1.,1.]:
            m.box(Vector3(-2.76+j*.97+side*.24,.43,3.66),Vector3(.046,.86,1.21),"856135")

func nearest_stone(p:Vector2,gap:float)->Vector3:
    var key:=Vector2i((p/8.).floor())
    if not lines.has(key):return Vector3.INF
    var data:PackedVector2Array=lines[key]
    var score:=gap*gap
    var best:=Vector3.INF
    for i:int in range(0,data.size(),2):
        var q:=Geometry2D.get_closest_point_to_segment(p,data[i],data[i+1])
        if q.distance_squared_to(p)>=score:continue
        score=q.distance_squared_to(p)
        best=V.point(q,1.045)
    return best
