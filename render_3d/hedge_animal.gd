extends Node3D
## Feet at the origin, nose along +Z. Each articulated part has one painted
## surface. The simulation owns the root, even during the flight of a hop.
const J:=preload("res://render_3d/joinery.gd")
const CREAM:="F5DEB6"
const BLACK:="241B1A"
const EYE:="100F14"
const FEATHER:="574236"
var species:=""
var phase:=0.
var frame:=Node3D.new()
var body:MeshInstance3D
var face:MeshInstance3D
var brush:MeshInstance3D
var feet:Array[MeshInstance3D]=[]
var ears:Array[MeshInstance3D]=[]
var wings:Array[MeshInstance3D]=[]
var neck:=Vector3.ZERO
var hip_height:=0.

static func part(parent:Node3D,m:J,at:Vector3)->MeshInstance3D:
    var item:=MeshInstance3D.new()
    item.position=at
    item.mesh=m.bake()
    parent.add_child(item)
    return item

# Four curved bands give a round rump, cheeks and eye highlights. The lower
# two can be painted separately for the pale underside of a coat.
static func oval(m:J,at:Vector3,radii:Vector3,coat:String,belly:String="",n:int=8)->void:
    for j:int in n:
        var a:=j*TAU/n
        var b:=(j+1)*TAU/n
        var u:=Vector3(cos(a),sin(a),0.)*radii
        var v:=Vector3(cos(b),sin(b),0.)*radii
        var z:=Vector3.BACK*radii.z
        var paint:=belly if belly!="" and sin((a+b)*.5)<-.42 else coat
        for side:float in [-1.,1.]:
            var left:=u if side>0. else v
            var right:=v if side>0. else u
            var band:=at+z*side*.66
            var p:=band+left*.78
            var q:=band+right*.78
            m.tri(at+left,p,at+right,paint)
            m.tri(at+right,p,q,paint)
            m.tri(p,at+z*side,q,paint)

static func eye(m:J,side:float,p:Vector3,r:float,rim:String)->void:
    oval(m,p,Vector3(r,r*.92,r*1.16),rim,"",6)
    oval(m,p+Vector3(.32*side,0,.32)*r,Vector3(.91,.88,.93)*r,EYE,"",6)
    oval(m,p+Vector3(side,.32,.67)*r,Vector3.ONE*r*.222,"FFF3D3","",4)

func build(kind:String,index:int)->void:
    species=kind
    phase=2.39996*index
    add_child(frame)
    var size:=1.+sin(phase)*.058
    if kind=="fox":fox()
    elif kind=="robin":robin()
    else:
        long_ears(kind=="hare")
        if kind=="rabbit":size*=.72
    frame.scale=Vector3.ONE*size
    neck=face.position
    pose(0.,0.,0.,0.,0.,0.)

func long_ears(hare:bool)->void:
    var brown:="A9713E" if hare else ("8D7963" if sin(phase)>.1 else "A48B72")
    var dark:="71422A" if hare else "68584E"
    var pale:="D39D61" if hare else "C5AB90"
    hip_height=.15
    var m:=J.new()
    oval(m,Vector3(0,0,-.069),Vector3(.112,.127,.182),brown,CREAM)
    oval(m,Vector3(0,.014,.073),Vector3(.085,.095,.131),brown,CREAM)
    oval(m,Vector3(0,.048,.119),Vector3(.061,.074,.07),pale,CREAM)
    oval(m,Vector3(0,.03,-.242),Vector3(.042,.043,.047),dark if hare else CREAM,CREAM)
    for s:float in [-1.,1.]:
        for i:int in 4:
            var a:=Vector3(s*(.055+.009*(i%2)),.099,-.155+i*.047)
            m.tri(a,a+Vector3(s*.014,-.004,.031),a+Vector3(-s*.013,.017,.034),dark if i%2 else pale)
    body=part(frame,m,Vector3.UP*hip_height)
    var h:=J.new()
    oval(h,Vector3(0,.029,.041),Vector3(.07,.072,.095),brown,pale)
    oval(h,Vector3(0,.008,.105),Vector3(.046,.037,.047),pale,CREAM)
    oval(h,Vector3(0,.012,.15),Vector3(.015,.01,.009),"533633","",6)
    for s:float in [-1.,1.]:
        oval(h,Vector3(.022*s,-.003,.125),Vector3(.025,.018,.025),CREAM)
        eye(h,s,Vector3(.058*s,.048,.077),.015,"DBAD5B" if hare else "643F2F")
        m_whiskers(h,s,Vector3(.032*s,.001,.133),.061)
        h.rod(Vector3(.059*s,.064,.046),Vector3(.053*s,.065,.092),.005,CREAM,5)
    face=part(body,h,Vector3(0,.074,.14))
    for s:float in [-1.,1.]:
        var e:=J.new()
        var length:=.166 if hare else .123
        var root:=Vector3(0,-.017,0)
        var edge:=Vector3(s*.009,length*.51,-.009)
        var end:=Vector3(s*.011,length*.84,-.016)
        var tip:=Vector3(s*.01,length,-.02)
        e.cone(root,edge,.013,.022,brown,7)
        e.cone(edge,end,.022,.015,pale,7)
        e.cone(end,tip,.015,.004,BLACK if hare else dark,7)
        var centre:=edge+Vector3.BACK*.022
        var top:=end+Vector3.BACK*.016
        var low:=Vector3(0,.017,.017)
        for j:float in [-1.,1.]:
            var lip:=centre+Vector3.RIGHT*.014*j
            e.tri(low,lip,centre,"C17C68")
            e.tri(top,lip,centre,"D6917D")
        ears.append(part(face,e,Vector3(.029*s,.078,.011)))
        var rear:=J.new()
        oval(rear,Vector3(0,-.008,.016),Vector3(.054,.111,.089),brown,pale)
        rear.cone(Vector3(0,-.055,.043),Vector3(0,-.124,-.035),.046,.019,dark,6)
        oval(rear,Vector3(0,-.13,.027),Vector3(.027,.02,.09),pale,CREAM,6)
        feet.append(part(frame,rear,Vector3(.073*s,hip_height,-.12)))
        var fore:=J.new()
        fore.cone(Vector3.ZERO,Vector3(0,-.066,-.021),.033,.019,brown,6)
        fore.cone(Vector3(0,-.066,-.021),Vector3(0,-.136,.003),.02,.014,pale,6)
        oval(fore,Vector3(0,-.136,.023),Vector3(.021,.014,.036),CREAM,"",6)
        feet.append(part(frame,fore,Vector3(.048*s,hip_height,.113)))

static func m_whiskers(m:J,s:float,at:Vector3,width:float)->void:
    for i:int in 3:
        var end:=at+Vector3(s*width,(i-1)*.023,(i-1)*.018)
        m.tri(at,at+Vector3.UP*.0028,end,"DCC4A8")

func fox()->void:
    var rust:="C46129" if cos(phase)>.15 else "AF4B23"
    var flame:="E08037"
    var smoke:="823521"
    hip_height=.305
    var m:=J.new()
    oval(m,Vector3.ZERO,Vector3(.122,.132,.334),rust,CREAM)
    oval(m,Vector3(0,.012,.19),Vector3(.119,.143,.148),rust,CREAM)
    m.cone(Vector3(0,.011,.185),Vector3(0,.099,.296),.126,.081,flame)
    oval(m,Vector3(0,-.024,.273),Vector3(.078,.103,.073),CREAM)
    for i:int in 4:
        var a:=Vector3(0,.136,-.17+.082*i)
        m.tri(a+Vector3(-.044,-.015,0),a+Vector3(.044,-.015,0),a-Vector3.BACK*.09,smoke)
    body=part(frame,m,Vector3.UP*hip_height)
    var h:=J.new()
    oval(h,Vector3(0,.011,.041),Vector3(.107,.093,.111),rust,CREAM)
    h.cone(Vector3(0,-.002,.091),Vector3(0,-.03,.198),.066,.026,flame,7)
    h.cone(Vector3(0,-.035,.076),Vector3(0,-.045,.192),.052,.016,CREAM,7)
    oval(h,Vector3(0,-.026,.199),Vector3(.025,.019,.021),BLACK,"",6)
    for s:float in [-1.,1.]:
        eye(h,s,Vector3(s*.061,.029,.117),.015,"D79624")
        h.cone(Vector3(.052*s,-.025,.063),Vector3(.144*s,-.061,-.011),.054,.004,CREAM,6)
        h.tri(Vector3(s*.104,.014,.058),Vector3(s*.143,-.038,-.029),Vector3(s*.076,.054,.028),flame)
        h.tri(Vector3(s*.052,.008,.149),Vector3(s*.079,.028,.109),Vector3(s*.044,-.008,.16),BLACK)
        h.rod(Vector3(s*.048,.048,.124),Vector3(s*.081,.06,.085),.006,flame,5)
        m_whiskers(h,s,Vector3(.026*s,-.037,.166),.066)
    face=part(body,h,Vector3(0,.087,.264))
    for s:float in [-1.,1.]:
        var e:=J.new()
        var tip:=Vector3(s*.033,.119,-.022)
        var inside:=Vector3(-s*.042,-.009,.009)
        var outside:=Vector3(s*.049,-.012,.015)
        var back:=Vector3(0,.012,-.041)
        e.tri(inside,tip,back,BLACK)
        e.tri(back,tip,outside,BLACK)
        e.tri(inside,outside,tip,rust)
        e.tri(inside.lerp(outside,.19)+Vector3.BACK*.004,inside.lerp(outside,.88)+Vector3.BACK*.004,tip*.85+Vector3.BACK*.006,"553027")
        ears.append(part(face,e,Vector3(s*.054,.066,.014)))
        for j:int in 2:
            var leg:=J.new()
            var knee:=Vector3(0,-.105,.045 if j==0 else -.015)
            var ankle:=Vector3(0,-.199,-.054 if j==0 else .006)
            leg.cone(Vector3(0,.034,0),knee,.059,.042,rust,7)
            leg.cone(knee,ankle,.043,.025,smoke,7)
            leg.cone(ankle,Vector3(0,-.28,.004),.025,.019,BLACK,6)
            oval(leg,Vector3(0,-.282,.026),Vector3(.028,.023,.05),BLACK,"",6)
            feet.append(part(frame,leg,Vector3(s*.076,hip_height,-.195 if j==0 else .195)))
    var tail:=J.new()
    var mid:=Vector3(0,-.098,-.235)
    var band:=Vector3(0,-.128,-.383)
    tail.cone(Vector3.ZERO,mid,.039,.087,rust)
    tail.cone(mid,band,.087,.066,flame)
    tail.cone(band,Vector3(0,-.1,-.502),.066,.008,CREAM)
    brush=part(body,tail,Vector3(0,.048,-.267))

func robin()->void:
    var mantle:="866248" if sin(phase)>.1 else "7B6045"
    var bib:="DF621A"
    hip_height=.066
    var m:=J.new()
    oval(m,Vector3.ZERO,Vector3(.038,.042,.063),mantle,"EBDEBE")
    oval(m,Vector3(0,.004,.032),Vector3(.034,.033,.037),bib,"F38B35")
    for side:float in [-1.,1.]:
        var p:=Vector3(side*.013,-.016,0)
        var heel:=Vector3(side*.015,-.063,-.007)
        m.rod(p,heel,.0028,FEATHER,5)
        for j:int in 3:
            var toe:=heel+Vector3((j-1)*.008,-.001,-.014 if j==1 else .021)
            m.rod(heel,toe,.0017,BLACK,4)
    body=part(frame,m,Vector3.UP*hip_height)
    var h:=J.new()
    oval(h,Vector3.ZERO,Vector3(.033,.032,.034),mantle)
    oval(h,Vector3(0,-.007,.014),Vector3(.031,.026,.027),bib)
    h.cone(Vector3(0,-.004,.031),Vector3(0,-.005,.056),.007,.0005,BLACK,5)
    for side:float in [-1.,1.]:
        eye(h,side,Vector3(.026*side,.002,.019),.0065,"E6BD7E")
    face=part(body,h,Vector3(0,.036,.036))
    var tail:=J.new()
    for j:int in 4:
        var left:=Vector3(.007*(j-2),0.,-.074)
        var right:=left+Vector3(.007,0.,.003)
        tail.tri(Vector3.ZERO,left,right,FEATHER if j%2 else mantle)
    brush=part(body,tail,Vector3(0,.006,-.042))
    for s:float in [-1.,1.]:
        var wing:=J.new()
        var root:=Vector3(s*.008,0,0)
        oval(wing,Vector3(s*.011,0,-.035),Vector3(.011,.02,.043),mantle,FEATHER)
        for j:int in 6:
            var a:=Vector3(.013*s,.018-.006*j,-.041)
            var tip:=Vector3(.014*s,.014-.005*j,-.102+j*.006)
            wing.tri(a,tip,a-Vector3.UP*.012,FEATHER if j%2 else "705138")
            wing.tri(a,root,tip,"695044")
            wing.rod(a,a-Vector3.UP*.004,.0018,"BC945E",4)
        wings.append(part(body,wing,Vector3(.025*s,.011,.021)))

func pose(t:float,stride:float,speed:float,watch:float,feed:float,airborne:float)->void:
    var moving:=smoothstep(.01,.61,speed)
    var chew:=feed*(1.-moving)*(1.-watch)
    var ears_up:=watch*(1.-moving)
    var breath:=sin(t*3.64+phase)
    var scan:=sin(t*1.83+phase)*cos(t*.56-phase)
    var pounce:=smoothstep(1.,5.,speed)
    if species=="robin":
        var hop:=absf(sin(stride*PI/.113))*moving*(1.-airborne)
        var peck:=pow(maxf(0.,sin(t*9.+phase)),4.)*chew
        var flap:=sin(t*TAU*9.1+phase)*(.73+.17*sin(t*10.))
        body.position.y=hip_height+hop*.028+.002*breath+.006*airborne*flap
        body.rotation.x=.46*airborne+.62*peck
        face.rotation=Vector3(.68*peck-.24*watch-.29*airborne,scan*(1.-airborne)*.91,.22*scan)
        brush.rotation.x=.21+maxf(0.,sin(t*3.6+phase))*.26-.18*airborne
        for i:int in 2:
            var s:=-1. if i==0 else 1.
            # Open the folded feathers, turn the wing flat, then beat it.
            wings[i].basis=Basis(Vector3.BACK,s*airborne*flap)*Basis(Vector3.UP,-s*airborne*1.44)*Basis(Vector3.BACK,-s*airborne*1.4)
        return
    var canine:=species=="fox"
    var gait:=stride*TAU/(1.32 if canine else (1.44 if species=="hare" else .94))
    var flight:=maxf(0.,sin(gait))*moving
    var rise:=(.02*absf(sin(gait))*moving if canine else flight*(.068+.071*pounce))
    body.position.y=hip_height+rise+.004*breath
    body.rotation.x=(.055 if canine else .22)*cos(gait)*moving-.132*ears_up+.16*chew
    face.position=neck-Vector3.UP*chew*(.113 if canine else .058)
    face.rotation.x=(.97 if canine else .78)*chew+.054*sin(t*14.)*chew-.07*watch-.36*body.rotation.x
    face.rotation.y=(.31*ears_up+.18*(1.-moving))*scan
    face.rotation.z=.056*scan
    if canine:
        brush.rotation.y=.17*scan+.087*sin(gait)*moving
        brush.rotation.x=-.23+.34*moving+.045*breath-.07*ears_up
    for i:int in 2:
        var s:=-1. if i==0 else 1.
        var twitch:=pow(maxf(0.,sin(t*2.3+phase+i*.93)),22.)
        ears[i].rotation.x=(-.13-.28*pounce if canine else -.34+.27*ears_up-.72*pounce)-.43*chew
        ears[i].rotation.z=-s*(.11+.13*twitch+.08*chew)
        ears[i].rotation.y=s*(.24+.47*twitch)+.33*scan
    for i:int in 4:
        var front:=i%2==1
        var shift:=PI if front else 0.
        if i>=2:shift+=PI if canine else .17
        var cycle:=gait+shift
        var angle:=cos(cycle)*moving*(.38+.26*pounce if canine else .43+.34*pounce)
        var lift:=maxf(0.,sin(cycle))*moving*(.062 if canine else .035)
        var leg:=feet[i]
        leg.rotation.x=angle
        # Roll from heel to toe without forcing the long rear feet below
        # ground. Ellipse projected on the vertical after rotating at the hip.
        var foot:=Vector3(.282,.026,.05) if canine else (Vector3(.136,.023,.036) if front else Vector3(.13,.027,.09))
        var ca:=cos(angle)
        var sa:=sin(angle)
        var clearance:=Vector2((hip_height-foot.x)*ca,foot.z*sa).length()
        leg.position.y=foot.x*ca+foot.y*sa+clearance+rise+lift
