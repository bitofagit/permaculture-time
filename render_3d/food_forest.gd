extends Node3D
## Pear Tree Croft. Positions are metres from Rani's gate, on the original
## valley ground. Only the parts a walker can hit add to the collision list.
const V:=preload("res://sim/valley.gd")
const N:=preload("res://sim/neighbours.gd")
const J:=preload("res://render_3d/joinery.gd")
const STOP_NAMES:Array[String]=["Observe","Soil","Water","Layers","Habitat","Harvest"]
const SIGNS:Array[Vector2]=[Vector2(-1.08,3.21),Vector2(3.15,2.08),Vector2(10.38,2.57),Vector2(10.42,8.1),Vector2(6.37,12.12),Vector2(-.72,10.24)]
const TIMBER:="66452F"
const OAK:="A36A3D"
const RIM:="D3A05D"
const TEAL:="184E45"
const LEAF:Array[String]=["326947","568546","729945","96AA45","497B49"]
const PETAL:Array[String]=["FFD25F","FAECCA","AA85D0","F47E56","F8AEAF"]
const UP:=Vector3.UP
var origin:=N.AT[N.ORCHARD]
var wood:=J.new()
var fine:=J.new()
var solid:Callable
var markers:Array[Label3D]=[]
var pointer:=MeshInstance3D.new()
var previous:=-2

func land(d:Vector2,h:=0.)->Vector3:
    return V.point(origin+d,h)

func barrier(d:Vector2,size:Vector2,h:float)->void:
    solid.call(origin+d,size,land(d,h).y)

func ray(angle:float)->Vector3:
    return Vector3(cos(angle),0,sin(angle))

func label(on:Node3D,words:String,where:Vector3,pixels:float,paint:="FFF0B9")->Label3D:
    var letters:=Label3D.new()
    letters.text=words
    letters.font=preload("res://art/DMSans.ttf")
    letters.font_size=44
    letters.outline_size=3
    letters.pixel_size=pixels
    letters.modulate=Color(paint)
    letters.position=where
    letters.visibility_range_end=24.
    on.add_child(letters)
    return letters

# Folded leaf blades, berries and irregular overlapping crowns give each
# layer a different silhouette. All detail shares one distance-limited mesh.
func leaf(a:Vector3,across:Vector3,rise:float,width:float,tone:String)->void:
    var tip:=a+across+UP*rise
    var ridge:=a.lerp(tip,.49)+UP*width*.67
    var wing:=across.cross(UP).normalized()*width
    var mid:=a.lerp(tip,.53)
    fine.tri(a,ridge,mid+wing,tone)
    fine.tri(mid+wing,ridge,tip,tone)
    fine.tri(a,mid-wing,ridge,tone)
    fine.tri(mid-wing,tip,ridge,tone)

func berry(a:Vector3,r:float,tone:String)->void:
    for i:int in 4:
        var left:=a+ray(i*PI*.5)*r
        var right:=a+ray((i+1)*PI*.5)*r
        fine.tri(a+UP*r,left,right,tone)
        fine.tri(a-UP*r,right,left,tone)

func mass(a:Vector3,r:float,h:float,lower:String,upper:String)->void:
    var top:=a+UP*h*.91
    var base:=a-UP*h*.88
    var offset:=sin(a.x*7.+a.z)
    for k:int in 7:
        var u:=offset+TAU*k/7.
        var v:=offset+TAU*(k+1)/7.
        var b:=a+ray(u)*r*(.94+.11*sin(u*3.))-UP*h*.33
        var c:=a+ray(v)*r*(.94+.11*sin(v*3.))-UP*h*.33
        var d:=a+ray(u+.34)*r*.78+UP*h*(.32+.22*sin(u*2.))
        var e:=a+ray(v+.34)*r*.78+UP*h*(.32+.22*sin(v*2.))
        wood.tri(base,c,b,lower)
        wood.tri(b,c,d,lower)
        wood.tri(d,c,e,upper if k%3 else lower)
        wood.tri(d,e,top,upper)

func pear(a:Vector3,scale:float)->void:
    var hip:=a+UP*(.071*scale)
    var neck:=a+UP*(.207*scale)
    fine.cone(a,hip,.042*scale,.09*scale,"EBA542",6)
    fine.cone(hip,neck,.09*scale,.032*scale,"FFCD55",6)
    fine.beam(neck,neck+Vector3(.031,.064,0)*scale,.014*scale,TIMBER)

func orchard_tree(d:Vector2,height:float,spin:float,fruit:bool)->void:
    var a:=land(d)
    var limb:=a+UP*(height*.39)+ray(spin)*.24
    var bole:=a+UP*(height*.74)
    wood.cone(a-UP*.35,limb,.231,.137,TIMBER)
    wood.cone(limb,bole,.146,.064,"765136")
    barrier(d,Vector2(.44,.44),limb.y-a.y+.33)
    for k:int in 8:
        var dir:=ray(spin+2.4*k)
        var start:=limb.lerp(bole,k*.086)
        var joint:=start+dir*height*.169+UP*.325
        var tip:=joint+dir*(height*.123)+UP*(.75+.18*sin(k*2.7))
        wood.cone(start,joint,.088,.059,TIMBER,5)
        wood.cone(joint,tip,.059,.034,"845836",5)
        mass(tip,height*.236,height*.16,"356442" if fruit else "265B48",LEAF[1+(k%3)] if fruit else "548451")
        for j:int in 3:
            var lip:=tip+ray(spin+2.4*k+j-1.)*height*.165-UP*height*.093
            if fruit:pear(lip-UP*.195,.82+.16*sin(j+spin))
            leaf(lip,dir*.21,.045,.067,"86AA55")
    mass(bole+UP*height*.167,height*.271,height*.183,"4A7138","91A943" if fruit else "67934C")

func shrub(d:Vector2,r:float,kind:int)->void:
    var foot:=land(d)
    var berries:="B83242" if kind%2 else "472E59"
    for j:int in 4:
        var dir:=ray(j*2.4+d.x)
        var top:=foot+dir*r*.48+UP*r*(.81+j*.168)
        wood.beam(foot-UP*.1,top,.043,TIMBER)
        mass(top,.61*r,.63*r,"356D41",LEAF[1+(j+kind)%4])
        var lip:=top+dir*r*.56
        for k:int in 4:
            berry(lip+ray(k*2.18)*.041-UP*k*.054,.055,berries)
        leaf(lip,ray(j*2.4+1.3)*.15,.042,.057,"96B459")

func rosette(a:Vector3,r:float,style:int)->void:
    for k:int in 8:
        var dir:=ray(2.4*k+a.x)
        leaf(a,dir*r*(.68+.13*(k%3)),r*(.39+.28*(k%4)),r*.179,LEAF[(k+style)%5])

func bloom(a:Vector3,size:float,kind:int)->void:
    var end:=a+UP*size+ray(size*23.)*.061
    fine.beam(a,end,.014,"527F43")
    if kind==2:
        for j:int in 6:
            var p:=end-UP*j*.061+ray(j*2.4)*.041
            fine.cone(p,p-UP*.064,.031,.052,"AD87D9" if j%2 else "875EBD",5)
    else:
        for j:int in 5:
            var angle:=j*TAU/5.
            fine.tri(end,end+ray(angle-.51)*.1+UP*.037,end+ray(angle+.51)*.1+UP*.04,PETAL[kind])
        berry(end+UP*.029,.036,"EA982D")

func patch(d:Vector2,r:float,kind:int)->void:
    var a:=land(d,.016)
    rosette(a,r,kind)
    for j:int in 3:
        var base:=a+ray(j*2.4)*r*.35
        bloom(base,r*(1.23+j*.24)+(.28 if kind==2 else 0.),kind)

# Level the sign from its own position, never the lower side of the path.
func sign(i:int)->void:
    var d:=SIGNS[i]
    var aim:=N.STATIONS[i]-d
    var board:=J.new()
    board.box(UP*.64,Vector3(.104,1.73,.104),TIMBER)
    board.box(UP*1.35,Vector3(1.15,.43,.103),RIM)
    board.box(UP*1.35,Vector3(1.085,.369,.118),TEAL)
    board.box(Vector3(-.313,1.35,.064),Vector3(.014,.26,.015),RIM)
    var panel:=MeshInstance3D.new()
    add_child(panel)
    panel.mesh=board.bake()
    panel.position=land(d)
    panel.rotation.y=atan2(aim.x,aim.y)
    panel.visibility_range_end=48.
    barrier(d,Vector2(.16,.16),1.58)
    markers.append(label(panel,str(i+1),Vector3(-.421,1.35,.069),.0059,"FFE281"))
    var _name:=label(panel,STOP_NAMES[i],Vector3(.112,1.35,.07),.0044)
    var back:=label(panel,str(i+1)+"   "+STOP_NAMES[i],Vector3(0,1.35,-.069),.00445)
    back.rotation.y=PI

# Angular brown paths follow the same six walking destinations as the course.
func path(a:Vector2,b:Vector2)->void:
    var heading:=(b-a).normalized()
    var edge:=Vector2(-heading.y,heading.x)
    var count:=ceili(a.distance_to(b)/.46)
    var last_l:=land(a-edge*.82,.044)
    var last_r:=land(a+edge*.82,.044)
    for j:int in range(1,count+1):
        var q:=a.lerp(b,float(j)/count)
        var l:=land(q-edge*(.79+.065*sin(q.x*2.+q.y)),.044)
        var r:=land(q+edge*(.79+.065*cos(q.x-q.y*3.)),.044)
        wood.tri(last_l,l,r,"B89361")
        wood.tri(last_l,r,last_r,"C09D6C")
        for k:int in 3:
            var chip:=l.lerp(r,.49+.44*sin(j*2.7+k*2.1))+UP*.018
            fine.beam(chip,chip+ray(j+k)*.095,.022,"926B46" if k else "DFC187")
        for side:float in [-1.,1.]:
            var bead:=land(q+edge*side*.84,.035)
            fine.cone(bead-UP*.092,bead+UP*.059,.119,.092,"94836C" if j%2 else "B6A281",5)
        last_l=l
        last_r=r

func vine(d:Vector2,rise:float,side:float)->void:
    var a:=land(d)
    var last:=a
    for k:int in range(1,17):
        var dir:=ray(k*.58+side)
        var p:=a+UP*rise*k/16.+dir*.145
        fine.beam(last,p,.041,"485B35")
        leaf(p,dir*.29,.085,.106,LEAF[k%5])
        if k%5==0:
            for j:int in 6:berry(p+dir*.13-UP*(j*.056),.092-j*.009,"9569B2")
        last=p

func arch(centre:Vector2,half:float,gate:bool)->void:
    var a:=land(centre,2.78)
    for s:float in [-1.,1.]:
        var d:=centre+Vector2(s*half,0.)
        var tip:=a+Vector3.RIGHT*s*half
        wood.beam(land(d,-.22),tip,.182,TIMBER)
        wood.beam(tip-UP*.57,tip-Vector3.RIGHT*s*.51,.128,OAK)
        barrier(d,Vector2.ONE*.22,2.84)
        vine(d,2.77,s)
    wood.box(a,Vector3(half*2.+.73,.2,.225),OAK)
    for j:int in 9:
        var p:=a+Vector3((j-4)*half*.275,.151,0)
        wood.box(p,Vector3(.104,.144,.77),TIMBER)
        mass(p+UP*.13,.365,.271,"326348",LEAF[1+j%3])
        if j%2:
            for k:int in 6:berry(p+Vector3(.043*sin(k),.021-k*.066,-.382),.094-.011*k,"B285D5")
    if gate:
        var plaque:=a-UP*.29
        wood.box(plaque,Vector3(2.34,.511,.133),RIM)
        wood.box(plaque,Vector3(2.27,.449,.15),TEAL)
        var header:=label(self,"RANI’S FOREST GARDEN",plaque+Vector3.FORWARD*.081,.00441)
        header.rotation.y=PI
    else:
        # Pennants under the second span, beyond the rain garden.
        for k:int in 8:
            var p:=a+Vector3((k-3.5)*.258,-.103,-.104)
            fine.tri(p-Vector3.RIGHT*.124,p+Vector3.RIGHT*.124,p-UP*(.25+.043*sin(k)),PETAL[k%5])

func observation()->void:
    # Topographic model painted on the gate-side reading board.
    var d:=Vector2(-1.5,4.43)
    var q:=land(d,1.3)
    wood.box(q,Vector3(.12,1.06,1.29),TIMBER)
    wood.box(q+Vector3.RIGHT*.06,Vector3(.047,.95,1.17),"EED79F")
    for s:float in [-1.,1.]:
        wood.box(q+Vector3(0,-.78,.55*s),Vector3(.092,1.4,.102),OAK)
    var last:=q+Vector3(.1,-.37,.36)
    for k:int in 7:
        var step:=N.STATIONS[k%6]
        var pin:=q+Vector3(.1,(step.y-7.35)*.083,(step.x-4.5)*.094)
        fine.beam(last,pin,.029,TEAL)
        fine.rod(pin,pin+Vector3.RIGHT*.04,.058,"B94A31" if k else TEAL)
        last=pin
    barrier(d,Vector2(.16,1.29),1.84)

func compost()->void:
    var d:=Vector2(4.61,1.72)
    var q:=land(d)
    for k:int in 3:
        for s:float in [-1.,1.]:
            wood.box(q+Vector3(k-1.,.45,s*.45),Vector3(.1,1.29,.1),TIMBER)
        for j:int in 6:wood.box(q+Vector3(k-1.,.092+j*.161,0),Vector3(.074,.131,.9),OAK)
    for j:int in 6:
        wood.box(q+Vector3(0,.092+j*.161,-.464),Vector3(2.1,.131,.073),RIM)
        if j<4:wood.box(q+Vector3(0,.092+j*.161,.464),Vector3(2.1,.131,.073),OAK)
    for k:int in 2:
        var pile:=q+Vector3(k-.5,.357,0)
        wood.box(pile,Vector3(.92,.806,.837),"644230" if k else "968043")
        for j:int in 17:
            var dir:=ray(j*2.4)
            var p:=pile+dir*(.38*sqrt(float(j)/17.))+UP*(.521-.007*j)
            if k:mass(p,.107,.061,"583927","694C39")
            else:leaf(p,-dir*.19,.083,.079,LEAF[j%5])
    # A fork leans against the outside rail.
    var fork:=q+Vector3(1.164,.398,.275)
    fine.beam(fork,fork+Vector3(.272,1.082,0),.067,RIM)
    fine.beam(fork-Vector3.RIGHT*.17,fork+Vector3.RIGHT*.17,.042,"4F5D5A")
    for j:int in 4:
        var tooth:=fork+Vector3.RIGHT*(j-1.5)*.095
        fine.beam(tooth,tooth-Vector3(.076,.41,0),.026,"4F5D5A")
    barrier(d,Vector2(2.16,1.04),1.)

func rain()->void:
    # A sloped roof draining into a stave tank and on into a shallow pool.
    var roof:=land(Vector2(12.23,4.41),2.46)
    for k:float in [-1.,1.]:
        for s:float in [-1.,1.]:
            var leg:=Vector2(12.23+k*.86,4.41+s*1.07)
            wood.beam(land(leg,-.22),roof+Vector3(k*.86,k*.249,s*1.07),.123,TIMBER)
            barrier(leg,Vector2(.13,.13),2.46)
    for j:int in 9:
        var p:=roof+Vector3(0,.057,(j-4)*.293)
        wood.beam(p-Vector3(1.06,.301,0),p+Vector3(1.06,.301,0),.297,"32635D" if j%2 else "3B7165")
    var gutter:=roof-Vector3(1.11,.411,0.)
    wood.beam(gutter-Vector3.BACK*1.4,gutter+Vector3.BACK*1.4,.145,"AF6A38")
    var barrel:=land(Vector2(11.69,3.92))
    wood.rod(gutter-Vector3.BACK*.477,barrel+UP*1.31,.061,"BB7441")
    wood.cone(barrel-UP*.29,barrel+UP*1.38,.526,.579,"976035",14)
    for k:float in [.19,.81,1.31]:
        wood.rod(barrel+UP*k,barrel+UP*(k+.071),.594,"394D47",14)
    barrier(Vector2(11.69,3.92),Vector2(1.08,1.08),1.4)
    var pool:=land(Vector2(10.82,5.05))
    var spout:=pool+Vector3(.034,.846,-.236)
    wood.rod(barrel+UP*.849,spout,.067,"AC6733")
    wood.rod(spout,spout-UP*.13,.071,"C27B47")
    fine.rod(spout-UP*.131,spout-UP*.53,.022,"A2E1E4")
    wood.rod(pool-UP*.46,pool+UP*.306,.834,"756D5C",16)
    wood.rod(pool+UP*.309,pool+UP*.324,.785,"368E90",16)
    barrier(Vector2(10.82,5.05),Vector2(1.4,1.4),.36)
    for j:int in 17:
        var p:=pool+ray(TAU*j/17.)*.804+UP*.327
        wood.cone(p-UP*.151,p+UP*(.112+.039*sin(j)),.201,.17,"998E70" if j%2 else "ABA788",6)
        if j<5:rosette(p+UP*.084,.306,j)
    for i:int in 4:
        var lily:=pool+ray(i*1.2)*.451+UP*.34
        fine.rod(lily,lily+UP*.021,.137,"8FBF60",8)
        if i%2:bloom(lily,.083,4)
    for rad:float in [.129,.289]:
        for n:int in 11:
            var p:=spout-UP*.505
            fine.beam(p+ray(n*.52)*rad,p+ray((n+1)*.52)*rad,.013,"96D3C8")

func habitat()->void:
    # Old logs with visible end grain. A little clay-tiled roof shelters
    # drilled timber and open-ended stems above a flowering bank.
    var d:=Vector2(4.63,12.91)
    var q:=land(d)
    for j:int in 3:
        for k:int in 4-j:
            var a:=q+Vector3((k-1.5+.5*j)*.329,.131+j*.28,-.37+.075*sin(j*4.+k))
            wood.rod(a,a+Vector3.BACK*.881,.162,TIMBER,9)
            fine.rod(a,a-Vector3.BACK*.012,.127,RIM,9)
            fine.rod(a,a-Vector3.BACK*.019,.071,OAK,8)
    var box:=q+UP*1.33
    wood.box(box,Vector3(1.041,.842,.714),TIMBER)
    wood.box(box-Vector3.BACK*.366,Vector3(.913,.691,.044),"D4A266")
    for j:int in 5:
        for k:int in 7:
            var hole:=box+Vector3((k-3)*.122,(j-2)*.121,-.391)
            fine.rod(hole,hole-Vector3.BACK*.041,.046 if (k+j)%3 else .031,"472E25",6)
    for s:float in [-1.,1.]:
        wood.prism(box+UP*.619,box+Vector3(.666*s,.361,0),Vector3.BACK*.498,UP*.064,"BA6745")
    barrier(d,Vector2(1.32,.92),2.)
    for j:int in 18:
        var hedge:=Vector2(-1.+j*.802,14.3+.165*sin(j))
        var bush:=land(hedge,.57)
        mass(bush,.791,.948,"265440","4D7938")
        mass(bush+UP*.69,.635,.701,"396335",LEAF[1+j%3])
        for i:int in 4:berry(bush+Vector3(.18*i-.3,.57+sin(i+j)*.162,-.559),.065,"DA513C")
    for k:int in 10:
        var xy:=Vector2(1.86+k*.63,13.53)
        wood.beam(land(xy,-.075),land(xy,1.06),.09,TIMBER)
        for n:int in 7:
            var s:=1. if (n+k)%2 else -1.
            var h:=.127+n*.122
            wood.beam(land(xy+Vector2(0,s*.061),h),land(xy+Vector2(.63,-s*.061),h),.053,OAK)
    for j:int in 11:
        var a:=Vector2(6.85+.74*sin(j*2.4),11.97+.687*cos(j*2.4))
        var p:=land(a,.031)
        pear(p,.94)
        for k:int in 6:leaf(p+ray(k)*.16,ray(k)*.082,.217+.099*sin(j+k),.024,LEAF[k%5])

func harvest()->void:
    var d:=Vector2(-1.,8.279)
    var q:=land(d)
    wood.box(q+UP*.814,Vector3(.795,.116,2.157),RIM)
    for s:float in [-1.,1.]:
        for t:float in [-1.,1.]:
            wood.box(q+Vector3(.285*s,.286,.884*t),Vector3(.128,1.074,.128),TIMBER)
    barrier(d,Vector2(.79,2.152),1.11)
    for k:int in 2:
        var tray:=q+Vector3(0,.927,k*1.343-.648)
        wood.box(tray,Vector3(.682,.106,.663),OAK)
        for s:float in [-1.,1.]:
            wood.box(tray+Vector3(.323*s,.072,0),Vector3(.041,.196,.701),RIM)
            wood.box(tray+Vector3(0,.073,.314*s),Vector3(.627,.194,.046),RIM)
        for i:int in 3:
            for j:int in 3:
                var fruit:=tray+Vector3((i-1)*.17,.061,(j-1)*.168)
                if k:pear(fruit,1.)
                else:
                    for n:int in 4:berry(fruit+ray(n*2.4)*.068+UP*(.068+.02*n),.063,"AF2841")
    for i:int in 4:
        var pack:=q+Vector3(-.221+i*.053,.894,-.081+i*.024)
        fine.box(pack,Vector3(.242,.027,.157),"FFE2B0")
        fine.box(pack+UP*.016,Vector3(.086,.011,.116),TEAL)
    var stool:=Vector2(1.93,7.92)
    var stem:=land(stool)
    for j:int in 9:
        var dir:=ray(j*2.4)
        var end:=stem+dir*.647+UP*(1.77+.484*sin(j*1.3))
        wood.cone(stem+dir*.138-UP*.236,end,.069,.027,"946845",6)
        mass(end,.336,.384,"45744A",LEAF[1+j%3])
    barrier(stool,Vector2(.44,.44),2.)
    var poles:=land(Vector2(-1.,6.407))
    for i:int in 9:
        var foot:=poles+ray(i*2.4)*.123
        wood.rod(foot-UP*.112,foot+Vector3(-.186,1.69+.17*sin(i),.11),.041,RIM,5)
    for h:float in [.49,1.23]:
        var knot:=poles+Vector3(-.11*h,h,.067*h)
        wood.rod(knot,knot+UP*.062,.175,TIMBER)

func garden()->void:
    # The original orchard remains legible above the shrub and herb layers.
    orchard_tree(Vector2(4.29,6.55),5.43,.477,true)
    orchard_tree(Vector2(7.04,8.42),4.39,1.72,true)
    orchard_tree(Vector2(11.74,8.95),5.84,.13,true)
    orchard_tree(Vector2(10.57,12.47),4.16,1.2,true)
    orchard_tree(Vector2(2.48,13.49),5.34,2.21,true)
    orchard_tree(Vector2(-.32,13.95),4.78,2.58,true)
    orchard_tree(Vector2(13.38,11.48),7.78,2.414,false)
    orchard_tree(Vector2(7.94,14.74),7.24,.7,false)
    var under:Array[Vector2]=[Vector2(2.12,5.41),Vector2(3.17,7.59),Vector2(4.95,8.98),
        Vector2(6.6,5.3),Vector2(7.2,6.56),Vector2(10.98,7.395),Vector2(11.26,10.27),
        Vector2(8.44,12.49),Vector2(1.54,12.01),Vector2(6.94,1.771),Vector2(8.41,1.644)]
    for k:int in under.size():
        var d:=under[k]
        shrub(d,.56+.117*sin(k*2.),k)
        for j:int in 3:
            var rim:=Vector2.from_angle(k+2.4*j)*.699
            patch(d+rim,.292+.057*sin(k+j),(k+j)%5)
    for i:int in 28:
        var a:=Vector2(4.69,6.98)+Vector2(sin(i*2.4)*2.34,cos(i*2.4)*1.674)*sqrt(float(i)/28.)
        var p:=land(a,.014)
        rosette(p,.276+.068*sin(i),i)
        if i%3==0:
            for j:int in 3:berry(p+ray(j*2.4)*.174+UP*.146,.053,"E55344")
    for i:int in 7:patch(Vector2(1.74+i*.857,4.684+.12*sin(i)),.242+(i%3)*.072,i%5)
    for i:int in 5:patch(Vector2(10.548+.094*sin(i),6.51+i*.857),.301,i%5)
    for i:int in 4:patch(Vector2(1.751+i*.736,12.38-.069*i),.309,i%5)

func build(add_slab:Callable)->void:
    solid=add_slab
    name="Rani's forest garden"
    path(Vector2.ZERO,N.STATIONS[0])
    for i:int in N.STATIONS.size():
        var d:=N.STATIONS[i]
        var p:=land(d,.063)
        path(d,N.STATIONS[(i+1)%N.STATIONS.size()])
        # A flush stone roundel marks the exact interaction point.
        for j:int in 12:
            var a:=Vector2.from_angle(TAU*j/12.)
            var b:=Vector2.from_angle(TAU*(j+1)/12.)
            wood.tri(p,land(d+a*.824,.064),land(d+b*.824,.064),"C4A979" if j%2 else "D0B681")
            wood.tri(p+UP*.011,land(d+a*.33,.075),land(d+b*.33,.075),"9B784F" if j%2 else "B7925F")
        sign(i)
    arch(Vector2(0,1.41),1.71,true)
    arch(Vector2(9.07,6.616),1.148,false)
    observation()
    compost()
    rain()
    habitat()
    harvest()
    garden()
    var grove:=MeshInstance3D.new()
    var flowers:=MeshInstance3D.new()
    add_child(grove)
    add_child(flowers)
    grove.mesh=wood.bake()
    flowers.mesh=fine.bake()
    wood=null
    fine=null
    grove.visibility_range_end=169.
    flowers.visibility_range_end=46.
    flowers.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var golden:=J.new()
    golden.cone(Vector3.ZERO,UP*.249,0.,.185,"E5A83D",6)
    golden.cone(UP*.249,UP*.412,.185,0.,"FFE398",6)
    pointer.mesh=golden.bake()
    pointer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    pointer.hide()
    add_child(pointer)

func update(p:Vector2,completed:int,enrolled:bool,t:float)->void:
    visible=p.distance_squared_to(origin+Vector2(5.,7.))<178.*178.
    if not visible:return
    var current:=completed if enrolled else -1
    if current!=previous:
        for i:int in markers.size():
            markers[i].text="✓" if i<current else str(i+1)
            markers[i].modulate=Color("B9F9B3" if i<current else "FFE281")
        previous=current
    pointer.visible=current>=0 and current<SIGNS.size() and p.distance_squared_to(origin)<38.*38.
    if pointer.visible:
        pointer.position=land(SIGNS[current],1.77+.055*sin(t*2.94))
        pointer.rotation.y=t*1.44
