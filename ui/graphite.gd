extends RefCounted
## Drawing tools for the field journal. The ink on a paused page must stay
## still. Never draw randomness from the world or move an observation.
const LEAD:=Color("35332d")
const FAWN:=Color("845733")
const MOSS:=Color("3a5442")
const PARCHMENT:=Color("f8edcf")

# Every intermediate nick tapers to nothing at a measured point. A second
# lighter pass gives the edge some tooth without rounding off actual peaks.
static func stroke(points:PackedVector2Array,seed_value:int,rough:float)->PackedVector2Array:
    if points.size()<2:return points
    var line:=PackedVector2Array([points[0]])
    var phase:=float(seed_value)*12.81
    for j:int in range(1,points.size()):
        var a:=points[j-1]
        var b:=points[j]
        var normal:=(b-a).orthogonal().normalized()
        var pieces:=clampi(ceili(a.distance_to(b)/3.4),2,128)
        for step:int in range(1,pieces):
            var t:=float(step)/pieces
            phase+=1.41
            var pressure:=.68*sin(phase)+.37*cos(phase*2.81)+.42*sin(phase*.31)
            line.append(a.lerp(b,t)+normal*pressure*rough*sin(PI*t))
        line.append(b)
    return line

static func trace(c:CanvasItem,points:PackedVector2Array,tone:Color,width:float,key:int)->void:
    if points.size()<2:return
    var dark:=stroke(points,key,.92)
    c.draw_polyline(dark,Color(tone,.18),width+2.1,true)
    c.draw_polyline(dark,Color(tone,.89),width,true)
    c.draw_polyline(stroke(points,key+7,1.64),Color(tone,.56),width*.53,true)

static func dot(c:CanvasItem,p:Vector2,tone:Color,radius:float)->void:
    c.draw_circle(p,radius,tone,true,-1.,true)
    c.draw_arc(p+Vector2(.55,-.36),radius+.53,.1,5.24,16,Color(tone,.66),1.4,true)

# Original margin studies, laid out in local drawing coordinates. Cache the
# graphite paths once per open book. Only the charts depend on farm data.
class Mark:
    var shape:PackedVector2Array
    var colour:Color
    var thickness:float
    func _init(points:PackedVector2Array,tone:Color,width:float)->void:
        shape=points
        colour=tone
        thickness=width
var sheets:Dictionary={}
var marks:Array[Mark]=[]

func line(a:Vector2,b:Vector2,w:float=1.55,tone:Color=LEAD)->void:
    var pts:=PackedVector2Array([a,b])
    marks.append(Mark.new(stroke(pts,marks.size(),minf(w*.35,.78)),tone,w))

func curve(p:PackedVector2Array,w:float=2.,tone:Color=LEAD)->void:
    var path:=PackedVector2Array([p[0]])
    for i:int in range(1,p.size(),3):
        for k:int in range(1,15):
            path.append(p[i-1].bezier_interpolate(p[i],p[i+1],p[i+2],k/14.))
    marks.append(Mark.new(stroke(path,marks.size(),.27),tone,w))
    if w>=2.:
        marks.append(Mark.new(stroke(path,marks.size(),.48),Color(tone,.25),w+1.6))

func oval(p:Vector2,r:Vector2,tilt:float,w:float,tone:Color,fill:Color)->void:
    var pts:=PackedVector2Array()
    for i:int in 35:
        var angle:=i*TAU/35.
        pts.append(p+(Vector2.from_angle(angle)*r*(1.+.02*sin(angle*5.))).rotated(tilt))
    marks.append(Mark.new(pts,fill,0.))
    pts.append(pts[0])
    marks.append(Mark.new(stroke(pts,marks.size(),.36),tone,w))

func sprig()->void:
    curve([Vector2(0,69),Vector2(31,42),Vector2(66,61),Vector2(114,7)],2.6,MOSS)
    var roots:Array[Vector2]=[Vector2(23,56),Vector2(44,50),Vector2(61,44),Vector2(80,35),Vector2(99,22)]
    var lengths:Array[Vector2]=[Vector2(1,-45),Vector2(42,13),Vector2(-3,-40),Vector2(43,4),Vector2(30,-20)]
    for i:int in 5:
        var a:=roots[i]
        var d:=lengths[i]
        var v:=d.orthogonal()*.35
        curve([a,a+d*.24+v,a+d*.66+v*.7,a+d,a+d*.55-v,a+d*.25-v*.71,a],1.7,MOSS)
        line(a,a+d*.9,1.35,MOSS)
        for j:int in range(2,9):
            var q:=a+d*(j*.089)
            var side:=1. if j%2 else -1.
            line(q,q+d*.078+v*side*.53*sin(j*.31),1.2,Color(MOSS,.85))

func bee()->void:
    # Side study. Two veined wings, three jointed legs on the near side,
    # a pollen basket, and short hatched bands following the abdomen.
    var root:=Vector2(110,79)
    for wing:int in 2:
        var tip:=Vector2(28+41*wing,13-10*wing)
        var axis:=tip-root
        var cross:=axis.orthogonal()*.26
        curve([root,root+axis*.5+cross,tip+cross*1.36,tip,tip-cross,root+axis*.38-cross,root],2.,LEAD)
        line(root,tip,1.15)
        for j:int in range(1,6):
            var joint:=root+axis*j*.14
            line(joint,joint+axis*.12+cross*(.51 if j%2 else -.56),1.12,Color(LEAD,.8))
    oval(Vector2(70,89),Vector2(48,28),-.14,2.7,LEAD,Color("ddaf55"))
    for n:int in 77:
        var t:=(n-38.)/39.
        var half:=27.*sqrt(1.-t*t)
        var a:=Vector2(70+t*46,89.-t*6)
        var dark:=n<8 or (n>18 and n<31) or (n>44 and n<59)
        var ink:=Color(LEAD,.93) if dark else Color(FAWN,.42)
        curve([a+Vector2(0,-half),a+Vector2(-6,-half*.5),a+Vector2(6,half*.51),a+Vector2(9,half)],1.63 if dark else .85,ink)
    oval(root,Vector2(29,28),.42,2.4,LEAD,Color("b7863a"))
    for i:int in 84:
        var a:=TAU*i/84.
        var dir:=Vector2.from_angle(a)
        var radius:=28.+sin(i*11.)*2.8
        var dark:=dir.x<-.3 or dir.y>.33
        line(root+dir*(9.+sin(i*3.)*6.),root+dir*radius+dir.orthogonal()*5.,2.4 if dark else 1.16,Color(LEAD,.92 if dark else .67))
    oval(Vector2(144,83),Vector2(20,21),-.3,2.2,LEAD,Color("524834"))
    oval(Vector2(148,79),Vector2(7,10),-.31,1.8,LEAD,Color("272923"))
    oval(Vector2(150,75),Vector2(2,2),0.,1.,PARCHMENT,PARCHMENT)
    curve([Vector2(153,69),Vector2(151,49),Vector2(165,42),Vector2(178,46)],2.2)
    curve([Vector2(160,73),Vector2(173,54),Vector2(179,57),Vector2(189,59)],2.1)
    line(Vector2(156,95),Vector2(165,103),2.4)
    for j:int in 3:
        var hip:=Vector2(96+17*j,96)
        var knee:=Vector2(73+34*j,111+3*j)
        var ankle:=Vector2(55+52*j,132-3*j)
        line(hip,knee,4.)
        line(knee,ankle,3.)
        if j==0:oval(knee.lerp(ankle,.51),Vector2(7,12),.75,2.,LEAD,Color("ca862e"))
        line(ankle,ankle+Vector2(-12 if j<2 else 13,5),2.2)
    for j:int in 10:line(Vector2(42+j*9,149),Vector2(72+j*8,146+j%4),.84,Color(LEAD,.31))

func robin()->void:
    curve([Vector2(4,137),Vector2(39,125),Vector2(114,143),Vector2(184,118)],3.1,FAWN)
    line(Vector2(120,132),Vector2(155,143),2.,FAWN)
    for j:int in 2:
        var claw:=Vector2(85+j*20,132)
        line(claw,claw+Vector2(-5,-23),2.)
        line(claw,claw+Vector2(12,-2),1.9)
    for j:int in 6:line(Vector2(83,82+2*j),Vector2(12+j,120+j),2.5)
    oval(Vector2(92,82),Vector2(50,39),-.37,2.6,LEAD,Color("dfcdab"))
    oval(Vector2(124,49),Vector2(33,31),0.,2.5,LEAD,Color("93805c"))
    oval(Vector2(129,70),Vector2(24,31),.49,1.,FAWN,Color("bc673a"))
    oval(Vector2(138,43),Vector2(5,5),0.,2.,LEAD,LEAD)
    oval(Vector2(140,41),Vector2(1,1),0.,1.,PARCHMENT,PARCHMENT)
    line(Vector2(154,45),Vector2(175,52),3.)
    line(Vector2(154,55),Vector2(175,52),2.)
    for j:int in 12:
        curve([Vector2(99,51+j*2),Vector2(80,45+j*3),Vector2(51,64+j*3),Vector2(38,105)],1.8,Color(LEAD,.81))
    for j:int in 18:line(Vector2(105+j*2,75+6*sin(j*.43)),Vector2(114+j*2,92+4*sin(j*.5)),1.2,Color(FAWN,.7))

func study(c:CanvasItem,id:String,origin:Vector2,zoom:float,tilt:float=0.)->void:
    if not sheets.has(id):
        marks=[]
        match id:
            "bee":bee()
            "sprig":sprig()
            "robin":robin()
        sheets[id]=marks
    c.draw_set_transform(origin,tilt,Vector2.ONE*zoom)
    for mark:Mark in sheets[id]:
        if mark.thickness==0.:c.draw_colored_polygon(mark.shape,mark.colour)
        else:c.draw_polyline(mark.shape,mark.colour,mark.thickness,true)
    c.draw_set_transform(Vector2.ZERO)
