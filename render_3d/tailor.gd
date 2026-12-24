extends "res://render_3d/joinery.gd"
## A fitting changes the six painted meshes, never the skeleton. Pivots
## match tools/craft.py so climbing, tools and previews share one rig.
const F:=preload("res://sim/farmers.gd")
const GOLD:="edb954"
const DARK:="352a24"
const PARTS:Array[String]=["Head","Coat","Leg0","Leg1","Arm0","Arm1"]
var look:PackedInt32Array
var piece:=0

static func sew(pattern:PackedInt32Array)->Dictionary[String,Mesh]:
    var result:Dictionary[String,Mesh]={}
    for i:int in PARTS.size():
        var tailor:=new()
        tailor.look=pattern
        tailor.piece=i
        result[PARTS[i]]=tailor.bake()
    return result

static func wear(rig:Node3D,clothes:Dictionary[String,Mesh])->void:
    if not rig or clothes.is_empty():return
    for key:String in clothes:
        var part:=rig.find_child(key,true,false) as MeshInstance3D
        if part:part.mesh=clothes[key]

func dye(k:int)->String:return F.dye(look,k)

func tint(shade:String,amount:float)->String:
    return Color(shade).darkened(amount).to_html(false)

# Rings allow a slightly squarer jaw, without altering the eye sockets.
func oval(p:Vector3,r:Vector3,col:String,n:int=12,jaw:bool=false)->void:
    var prev:=PackedVector3Array()
    var bands:=maxi(4,floori(n*.5))
    for i:int in bands+1:
        var t:=PI*(float(i)/bands-.5)
        var w:=cos(t)
        if jaw and t<0. and look[F.SHAPE]==3:w=pow(maxf(0.,w),.59)
        var row:=PackedVector3Array()
        for j:int in n+1:
            var a:=TAU*j/n
            var v:=p+r*Vector3(w*cos(a),sin(t),cos(t)*sin(a))
            row.append(v)
            if i>0 and j>0:
                tri(prev[j-1],prev[j],v,col)
                tri(prev[j-1],v,row[j-1],col)
        prev=row

func face()->void:
    var skin:=dye(F.SKIN)
    var hair:=dye(F.HAIR)
    var width:float=[.217,.233,.2,.221][look[F.SHAPE]]
    var tall:float=[.242,.218,.262,.235][look[F.SHAPE]]
    oval(Vector3(0,.21,0),Vector3(width,tall,.203),skin,24,true)
    var beard:=look[F.BEARD]
    var glass:=look[F.SPECS]
    var frame:=GOLD if glass==1 else DARK
    for s:float in [-1.,1.]:
        oval(Vector3(s*width,.196,0),Vector3(.041,.057,.04),skin)
        var eye:=Vector3(s*.085,.20,-.187)
        oval(eye,Vector3(.025,.035,.014),dye(F.EYES))
        oval(eye+Vector3(0,0,-.011),Vector3(.013,.024,.006),"211e1d")
        oval(eye+Vector3(.007,.012,-.016),Vector3(.007,.008,.004),"fff5cd",8)
        var brow:=look[F.BROWS]
        var mid:=Vector3(.086*s,.269+(.012 if brow==1 else 0.),-.181)
        var th:=.012 if brow==2 else .007
        rod(Vector3(.046*s,.262,-.196),mid,th,hair)
        cone(mid,Vector3(.125*s,.251 if brow!=3 else .265,-.157),th,.004,hair)
        var detail:=look[F.DETAIL]
        if detail==1:
            for j:int in 5:
                var x:=.092+.018*(j%3)+.01*floori(j/3.)
                var y:=.14+.015*floori(j/3.)+.003*sin(j*4.)
                var z:=-.204*sqrt(1.-pow(x/width,2)-pow((y-.21)/tall,2))
                oval(Vector3(s*x,y,z),Vector3(.005,.005,.003),tint(skin,.36),6)
        if detail==2:oval(Vector3(s*.087,.116,-.17),Vector3(.011,.009,.004),tint(skin,.22),8)
        if detail==3:
            for j:int in 2:rod(Vector3(s*.115,.186-j*.012,-.175),Vector3(s*.14,.19-j*.018,-.155),.003,tint(skin,.25))
        if detail==4 and s>0.:rod(Vector3(.12,.307,-.15),Vector3(.101,.239,-.183),.004,"d79b82")
        if glass:
            var origin:=Vector3(s*.086,.197,-.223)
            for j:int in 18:
                var a:=j*TAU/18.
                var b:=(j+1)*TAU/18.
                var r:=Vector3(.071,.043 if glass==3 else .07,0.)
                rod(origin+r*Vector3(cos(a),sin(a),0),origin+r*Vector3(cos(b),sin(b),0),.006,frame,5)
            rod(origin+Vector3(.07*s,0,0),Vector3(s*width,.219,-.01),.005,frame)
        if beard in [1,2,3]:
            cone(Vector3(.003*s,.117,-.2),Vector3(.079*s,.096,-.17),.021,.012,hair)
        if beard in [2,3]:
            cone(Vector3(.177*s,.144,-.11),Vector3(.097*s,.048,-.121),.022,.061,hair)
        rod(Vector3(0,.084,-.181),Vector3(s*.038,.093,-.176),.005,tint(skin,.57))
    if glass:rod(Vector3(-.018,.202,-.223),Vector3(.018,.202,-.223),.006,frame)
    if beard>=2:
        var full:=beard==3
        oval(Vector3(0,.031,-.104),Vector3(.066 if beard==4 else .146,.108 if full else .048,.084),hair,14)
    var nose:Vector3=[Vector3(.036,.03,.037),Vector3(.052,.035,.04),Vector3(.026,.034,.029),Vector3(.032,.042,.052)][look[F.NOSE]]
    oval(Vector3(0,.155,-.198),nose,skin)
    hairdo(hair)

func hairdo(hair:String)->void:
    var style:=look[F.STYLE]
    var hat:=look[F.HAT]
    var felt:=dye(F.HAT_DYE)
    if style!=6:
        oval(Vector3(0,.25,.065),Vector3(.231,.222,.193),hair,16)
        oval(Vector3(0,.343,.005),Vector3(.217,.123,.205),hair,16)
        for i:int in 11:
            var a:=PI*i/10.
            var p:=Vector3(.199*cos(a),.217,.022+.163*sin(a))
            if style in [0,2,3]:
                var r:=.19 if style==2 else .093
                oval(p-Vector3.UP*(r-.09),Vector3(.061,r,.073),hair)
            if style==3:
                oval(p+Vector3.UP*(.085+.019*sin(4.*a)),Vector3(.08,.08,.08),hair)
                if i<7:oval(Vector3(.186*cos(i*PI/6.),.34,-.145*sin(i*PI/6.)),Vector3(.077,.072,.075),hair)
        if style==4:
            for s:float in [-1.,1.]:
                for i:int in 6:
                    var p:=Vector3((.191+.014*sin(4.*i))*s,.174-i*.059,.124-.05*i)
                    oval(p,Vector3(.052,.067,.055),hair)
                    if i==4:rod(p,p+Vector3.UP*.026,.058,dye(F.SCARF))
        if style==5:oval(Vector3(0,.283,.253),Vector3(.121,.114,.113),hair)
    match hat:
        0,3:
            var straw:=hat==3
            cone(Vector3.UP*.311,Vector3.UP*.328,.368 if straw else .328,.325,felt,32)
            cone(Vector3.UP*.325,Vector3.UP*.504,.252,.189,felt,24)
            cone(Vector3.UP*.33,Vector3.UP*.399,.255,.23,dye(F.TRIM),24)
            if straw:
                for k:int in 3:rod(Vector3.UP*(.422+.025*k),Vector3.UP*(.427+.025*k),.226-k*.009,tint(felt,.14),24)
            else:
                for s:float in [-1.,1.]:
                    var p:=Vector3(.09*s,.403,-.211)
                    rod(p,p+Vector3.FORWARD*.046,.087,GOLD,18)
                    rod(p,p+Vector3.FORWARD*.052,.068,"204448",18)
                    oval(p+Vector3(.019,.023,-.053),Vector3(.019,.015,.004),"c3e3c7",8)
        1:
            oval(Vector3(0,.326,-.136),Vector3(.214,.018,.179),tint(felt,.23))
            oval(Vector3(0,.389,-.016),Vector3(.256,.111,.253),felt,18)
            oval(Vector3(0,.494,0),Vector3(.02,.014,.02),dye(F.TRIM))
        2:
            oval(Vector3.UP*.395,Vector3(.247,.164,.236),felt,18)
            rod(Vector3.UP*.299,Vector3.UP*.382,.258,tint(felt,.15),22)
            oval(Vector3.UP*.559,Vector3(.069,.068,.071),dye(F.SCARF))
        4:rod(Vector3.UP*.299,Vector3.UP*.349,.243,felt,24)

func build()->void:
    if piece==0:
        face()
        return
    var s:=-1. if piece%2==0 else 1.
    var coat:=dye(F.COAT)
    var trim:=dye(F.TRIM)
    var cloth:=dye(F.PANTS)
    var leather:=dye(F.GLOVE)
    var boot:=dye(F.BOOT)
    var cut:=look[F.CUT]
    var hem:float=[.61,.69,.64,.69][cut]
    var girth:float=[1.,.88,1.1,1.13][look[F.BUILD]]
    var radius:float=[.19,.16,.195,.229][look[F.BUILD]]
    if piece in [2,3]:
        cone(Vector3(0,.025,0),Vector3(0,-.395,.024),.111*girth,.082,cloth)
        rod(Vector3(0,-.316,.023),Vector3(0,-.544,0),.094,boot)
        rod(Vector3(0,-.306,.023),Vector3(0,-.343,.023),.101,trim)
        oval(Vector3(0,-.57,-.062),Vector3(.104,.102,.166),boot)
        box(Vector3(0,-.618,-.05),Vector3(.198,.077,.286),DARK)
        return
    if piece>=4:
        var sleeve:=coat if cut<2 else dye(F.SCARF)
        var elbow:=Vector3(.072*s,-.304,-.04)
        cone(Vector3(0,-.016,0),elbow,.103,.084,sleeve)
        oval(Vector3(0,-.01,0),Vector3(.101,.122,.107),sleeve)
        cone(elbow+Vector3.UP*.016,Vector3(.06*s,-.376,-.119),.085,.076,trim)
        oval(Vector3(.06*s,-.407,-.12),Vector3(.074,.10,.075),leather)
        oval(Vector3(.007*s,-.396,-.163),Vector3(.042,.061,.046),leather,8)
        return
    var waist:=Vector3.UP*1.01
    cone(Vector3.UP*hem,waist,radius+.034,radius,coat,18)
    cone(waist,Vector3.UP*1.18,radius,radius+.017,coat if cut!=2 else dye(F.SCARF),18)
    cone(Vector3.UP*1.18,Vector3.UP*1.263,radius+.017,.155,coat if cut!=2 else dye(F.SCARF),18)
    if cut==3:
        for i:int in 4:
            var band:=Vector3.UP*(.715+i*.112)
            cone(band,band+Vector3.UP*.103,radius+.033,radius+.042,coat,18)
    if cut==2:
        box(Vector3(0,1.045,-radius),Vector3(.237,.206,.049),coat)
        for side:float in [-1.,1.]:
            rod(Vector3(.103*side,1.11,-radius),Vector3(.151*side,1.24,-.09),.03,coat)
    else:
        for j:int in 4:
            var z:=radius+.038*absf(j-2.15)*.5+(.04 if cut==3 else .0)
            rod(Vector3(0,.8+.109*j,-z+.014),Vector3(0,.8+.109*j,-z-.009),.017,GOLD,9)
    for side:float in [-1.,1.]:
        box(Vector3(.118*side,.811,-radius+.028),Vector3(.117,.127,.044),tint(coat,.12))
        box(Vector3(.118*side,.867,-radius+.002),Vector3(.125,.034,.014),trim)
    oval(Vector3(0,1.267,0),Vector3(.191,.078,.189),dye(F.SCARF),18)
    var pin:=Vector3(-.117,1.11,-radius-.02)
    match look[F.PIN]:
        1:
            for k:int in 7:
                var a:=k*TAU/7.
                oval(pin+Vector3(cos(a),sin(a),0)*.024,Vector3(.017,.017,.008),"fff0d5",7)
            oval(pin+Vector3.FORWARD*.006,Vector3(.021,.021,.01),GOLD,8)
        2:
            cone(pin-Vector3.UP*.032,pin+Vector3(.017,.04,0),.028,.002,"85ba66")
        3:rod(pin,pin+Vector3.FORWARD*.014,.032,GOLD)
    if look[F.PACK]==2:return
    for side:float in [-1.,1.]:
        rod(Vector3(.164*side,1.218,.042),Vector3(.157*side,.807,.19),.035,trim)
    box(Vector3(0,.998,.212),Vector3(.333,.324,.19),trim)
    box(Vector3(0,1.083,.304),Vector3(.35,.143,.055),tint(trim,.21))
    box(Vector3(0,1.013,.341),Vector3(.06,.055,.019),GOLD)
    if look[F.PACK]==0:
        rod(Vector3(-.204,1.21,.261),Vector3(.204,1.21,.261),.061,dye(F.SCARF),12)
        for side:float in [-1.,1.]:
            rod(Vector3(.11*side,1.21,.261),Vector3(.14*side,1.21,.261),.066,trim,12)
