extends "res://render_3d/dress.gd"
## A fitting changes the six painted parts and separate field goggles. Pivots
## match tools/craft.py so climbing, tools and previews share one rig.
const Mount:=preload("res://render_3d/goggle_mount.gd")
const PARTS:Array[String]=["Head","Coat","Leg0","Leg1","Arm0","Arm1","FieldGoggles"]
var piece:=0

static func sew(pattern:PackedInt32Array)->Dictionary[String,Mesh]:
    var result:Dictionary[String,Mesh]={}
    for i:int in PARTS.size():
        var tailor:=new()
        tailor.look=pattern
        tailor.piece=i
        var mesh:=tailor.bake()
        if PARTS[i]=="FieldGoggles":
            mesh.set_meta("neck",F.around_neck(pattern))
            mesh.set_meta("rest",tailor.bridge())
        result[PARTS[i]]=mesh
    return result

static func wear(rig:Node3D,clothes:Dictionary[String,Mesh])->void:
    if not rig or clothes.is_empty():return
    for key:String in clothes:
        var part:=rig.find_child(key,true,false) as MeshInstance3D
        if key=="FieldGoggles":
            var mount:=part as Mount
            if not mount:
                mount=Mount.new()
                mount.name=key
            mount.fit(rig,clothes[key])
        elif part:part.mesh=clothes[key]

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
        if look[F.HAT]!=12:oval(Vector3(s*width,.196,0),Vector3(.041,.057,.04),skin)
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
    hairdo(hair,width,tall)

func hairdo(hair:String,width:float,tall:float)->void:
    var style:=look[F.STYLE]
    var hat:=look[F.HAT]
    var felt:=dye(F.HAT_DYE)
    if style!=6 and hat not in [6,12,13,14]:
        hair_cap(hair,width,tall,style)
        for i:int in 11:
            var a:=PI*i/10.
            var p:=Vector3((width-.012)*cos(a),.217,.022+.166*sin(a))
            if style in [2,3]:
                var r:=.19 if style==2 else .093
                oval(p-Vector3.UP*(r-.09),Vector3(.061,r,.073),hair)
            if style==3:
                oval(p+Vector3.UP*(.085+.019*sin(4.*a)),Vector3(.08,.08,.08),hair)
                if i<7:oval(Vector3(.186*cos(i*PI/6.),.34,-.145*sin(i*PI/6.)),Vector3(.077,.072,.075),hair)
        # Fill the top as well as the fringe. The shell under the curls
        # closes the scalp even where individual locks diverge.
        if style==3 and hat in [4,5]:
            for j:int in 30:
                var azimuth:=j*2.399963
                var latitude:=.06+1.13*sqrt(j/29.)
                var radial:=Vector3(cos(azimuth)*sin(latitude),cos(latitude),sin(azimuth)*sin(latitude))
                var p:=Vector3.UP*.21+radial*Vector3(width+.009,tall+.012,.215)
                var r:=.063+.01*sin(j*7.5)
                oval(p,Vector3(r,r*.92,r),tint(hair,.044*(1.+sin(j*1.8))),10)
        if style==0:
            for j:int in 12:
                var a:=PI*j/11.
                var centre:=Vector3((width-.012)*cos(a),.188+.033*cos(a*5.),.184*sin(a))
                oval(centre,Vector3(.041,.084+.018*sin(a*7.),.043),hair,10)
        if style==4:
            for s:float in [-1.,1.]:
                for i:int in 6:
                    var p:=Vector3((.191+.014*sin(4.*i))*s,.174-i*.059,.124-.05*i)
                    oval(p,Vector3(.052,.067,.055),hair)
                    if i==4:rod(p,p+Vector3.UP*.026,.058,dye(F.TRIM))
        if style==5:oval(Vector3(0,.283,.253),Vector3(.121,.114,.113),hair)
    if hat>=12:
        headwear(hat,felt)
        return
    if hat>=6:
        summer_hat(hat,felt)
        return
    match hat:
        0,3:
            var straw:=hat==3
            cone(Vector3.UP*.311,Vector3.UP*.328,.368 if straw else .328,.325,felt,32)
            cone(Vector3.UP*.325,Vector3.UP*.504,.252,.189,felt,24)
            cone(Vector3.UP*.33,Vector3.UP*.399,.255,.23,dye(F.TRIM),24)
            if straw:
                for k:int in 3:rod(Vector3.UP*(.422+.025*k),Vector3.UP*(.427+.025*k),.226-k*.009,tint(felt,.14),24)
        1:
            oval(Vector3(0,.326,-.136),Vector3(.214,.018,.179),tint(felt,.23))
            oval(Vector3(0,.389,-.016),Vector3(.256,.111,.253),felt,18)
            oval(Vector3(0,.494,0),Vector3(.02,.014,.02),dye(F.TRIM))
        2:
            oval(Vector3.UP*.395,Vector3(.247,.164,.236),felt,18)
            rod(Vector3.UP*.299,Vector3.UP*.382,.258,tint(felt,.15),22)
            oval(Vector3.UP*.559,Vector3(.069,.068,.071),dye(F.TRIM))
        4:rod(Vector3.UP*.299,Vector3.UP*.349,.243,felt,24)

func build()->void:
    if piece==6:
        field_goggles()
        return
    if piece==0:
        face()
        return
    var side:=-1. if piece%2==0 else 1.
    if piece in [2,3]:leg(side)
    elif piece>=4:arm(side)
    else:body()

# A single continuous shell follows the selected face. In particular its
# pole sits ABOVE the true crown even with a long face. Fringes add detail
# on top. Their gaps can never expose a ring of skin on the back or crown.
func hair_cap(hair:String,width:float,tall:float,style:int)->void:
    var prev:=PackedVector3Array()
    var n:=48
    var centre:=Vector3.UP*.21
    var volume:float=[.025,.013,.032,.034,.022,.021][style]
    for band:int in 14:
        var f:=maxf(0.,float(band-1)/12.)
        var row:=PackedVector3Array()
        for j:int in n+1:
            var a:=TAU*(j%n)/n
            var front:=-sin(a)
            var hairline:=-.91+.88*smoothstep(-1.,.04,front)+.57*smoothstep(.06,.81,front)
            hairline+=.051*sin(5.*a+.5)+.034*sin(11.*a)
            if style==1:hairline+=.095
            if style in [4,5]:hairline+=.058*front
            var phi:=lerpf(hairline,PI*.5,f)
            var tuft:=(1.-f)*(.0034*sin(13.*a+2.*f)+.0027*cos(8.*a-3.*f))
            var thick:=volume+tuft if band>0 else -.012
            var normal:=Vector3(cos(a)*cos(phi),sin(phi),sin(a)*cos(phi))
            var point:=centre+normal*(Vector3(width,tall,.203)+Vector3.ONE*thick)
            if band==13:point=centre+Vector3.UP*(tall+volume)
            row.append(point)
            if band>0 and j>0:
                var shade:=tint(hair,.047*(1.+sin(2.4*j))*(1.-f))
                tri(prev[j-1],prev[j],row[j],shade)
                tri(prev[j-1],row[j],row[j-1],shade)
        prev=row
    # Short temple locks ease the transition between sideburn and ear.
    for side:float in [-1.,1.]:
        oval(Vector3((width-.015)*side,.265,-.073),Vector3(.033,.079,.034),hair,10)

# The bridge is local to the head for raised goggles, and local to the
# jacket when carried. Hat-specific offsets keep barrels clear of brims.
func bridge()->Vector3:
    if F.around_neck(look):
        var bulky:=look[F.CUT] in [G.PUFFER,G.PONCHO,G.HOODIE,G.APRON,G.BIB,G.SHORT_BIB,G.WADERS]
        var depth:=.252+(.042 if bulky else 0.)+(.035 if look[F.BUILD]==3 else 0.)
        if look[F.CUT]==G.PONCHO:depth=.339
        if look[F.CUT] in [G.RUANA,G.SARI,G.AGBADA,G.BOUBOU,G.HANBOK]:depth+=.044
        if look[F.HAT]==12 or look[F.NECK] in [2,3]:depth+=.033
        return Vector3(0,1.024 if look[F.NECK]==3 else 1.062,-depth)
    var hat:=look[F.HAT]
    var h:float=[.411,.407,.371,.418,.367,.368,.395,.429,.424,.421,.427,.413,.37,.41,.42,.427,.405,.425,.412,.418][hat]
    var depth:float=[.24,.251,.254,.24,.231,.191,.279,.249,.238,.248,.23,.24,.248,.268,.276,.298,.239,.262,.234,.238][hat]
    if hat==5:
        if look[F.STYLE]==6:depth=.155
        if look[F.STYLE]==3:depth=.245
    return Vector3(0,h,-depth)

func field_goggles()->void:
    var metal:=dye(F.METAL)
    var leather:=dye(F.TRIM)
    var neck:=F.around_neck(look)
    var base:=bridge()
    var barrel:=.073 if neck else .082
    var x:=barrel+.009
    rod(Vector3(-x,.014,.003),Vector3(x,.014,.003),.014,metal,9)
    for side:float in [-1.,1.]:
        var p:=Vector3(side*x,0,0)
        rod(p+Vector3.BACK*.043,p,barrel,leather,20)
        rod(p,p+Vector3.FORWARD*.036,barrel,metal,24)
        rod(p,p+Vector3.FORWARD*.038,barrel*.84,tint(metal,.54),24)
        rod(p,p+Vector3.FORWARD*.041,barrel*.745,"17434a",24)
        oval(p+Vector3(.019,.023,-.043),Vector3(.017,.012,.003),"b6e3d8",8)
        oval(p+Vector3(-.006,.033,-.043),Vector3(.006,.006,.003),"e6f8ce",6)
        var lug:=Vector3(side*(x+barrel),.009,.017)
        box(lug,Vector3(.03,.042,.031),metal)
        if neck:
            var upper:=Vector3(side*.15,1.232,-.131)-base
            rod(lug,upper,.015,leather)
            rod(upper,Vector3(.115*side,1.237,.12)-base,.015,leather)
            rod(lug.lerp(upper,.43),lug.lerp(upper,.56),.018,metal)
        else:
            # Follow the contour of the hat with a leather half loop.
            var r:=.258 if look[F.HAT] in [1,2,4] else .238
            if look[F.HAT] in [6,12,13,14,15,17]:r=.274
            if look[F.HAT]==5:r=.216 if look[F.STYLE]!=6 else .182
            var prev:=lug
            for i:int in 17:
                var a:=lerpf(-.76,PI*.5,i/16.)
                var point:=Vector3(side*r*cos(a),0.,r*sin(a)-base.z)
                rod(prev,point,.018,leather,8)
                if i==6:box(point,Vector3(.019,.053,.042),metal)
                prev=point
