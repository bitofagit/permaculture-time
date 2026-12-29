extends "res://render_3d/joinery.gd"
## Every piece lives in the original walking rig's local coordinates.
## Resolve fabric and footwear through the same rules as the menu. A
## linked garment never needs to overwrite the player's saved separates.
const F:=preload("res://sim/farmers.gd")
const G:=F.Garment
const B:=F.Bottom
const S:=F.Foot
const GOLD:="edb954"
const DARK:="352a24"
const BOOT_HEIGHT:Array[float]=[.315,.429,.435,.42,.263,.368,.496,.502,.508,.516,.537,.544,.536,.558,.57]
var look:PackedInt32Array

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

func accessories(radius:float)->void:
    var trim:=dye(F.TRIM)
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
    box(Vector3(0,.998,.212),Vector3(.333,.324,.19),dye(F.PACK_DYE))
    box(Vector3(0,1.083,.304),Vector3(.35,.143,.055),tint(dye(F.PACK_DYE),.21))
    box(Vector3(0,1.013,.341),Vector3(.06,.055,.019),GOLD)
    if look[F.PACK]==0:
        rod(Vector3(-.204,1.21,.261),Vector3(.204,1.21,.261),.061,dye(F.ROLL),12)
        for side:float in [-1.,1.]:
            rod(Vector3(.11*side,1.21,.261),Vector3(.14*side,1.21,.261),.066,trim,12)


func leg(side:float)->void:
    var lower:=F.legs(look)
    var shoe:=F.footwear(look)
    var cloth:=dye(F.PANTS)
    var girth:float=[1.,.91,1.055,1.07][look[F.BUILD]]
    # Continuous drapes hang from the torso. Keep shins and feet on the
    # animated legs, without two trouser tubes cutting through the skirt.
    var draped:=F.long_cut(look[F.CUT]) or F.skirt(lower)
    var hem:float=[.529,.526,.514,.406,.313,.205,.26,.542,.531,.495,.3,.3,.3,.49,.432,.54,.3][lower]
    if draped:hem=.21
    var boot_top:float=BOOT_HEIGHT[shoe]
    # Ankle and shin remain continuous under rolled trousers and shorts.
    var ankle:=Vector3(0,-.581,0)
    var knee:=Vector3(0,-.25,.007)
    var leg_top:=Vector3(0,.047,0)
    if hem<boot_top+.015:
        var calf:=Vector3(0,-.331,.015)
        cone(knee+Vector3.UP*.09,calf,.073,.078,dye(F.SKIN))
        cone(calf,ankle,.078,.052,dye(F.SKIN))
    if F.socks_visible(look) and look[F.SOCK]!=0:
        var sock:=dye(F.SOCK_DYE)
        var edge:float=[.562,.457,.345,.337,.26][look[F.SOCK]]
        edge=minf(edge,boot_top-.035)
        var start:=Vector3(0,-edge,.009)
        cone(start,ankle,.083,.059,sock,12)
        rod(start,start+Vector3.DOWN*.027,.085,sock,12)
        if look[F.SOCK]==3:
            for n:int in 2:
                var at:=start+Vector3.DOWN*(.01+n*.024)
                rod(at,at+Vector3.DOWN*.012,.086,dye(F.CUFF),12)
    if draped:
        footwear(shoe,boot_top,side)
        return
    var thigh:=.108*girth
    var width:float=[.08,.074,.09,.086,.082,.102,.104,.097,.081,.074,.1,.1,.1,.073,.079,.12,.1][lower]
    var end:=Vector3(0,-minf(hem,boot_top+.03),.008)
    var mid:=leg_top.lerp(end,.54)
    var centre:=.5*(width+thigh)
    if lower in [B.SHALWAR,B.GATHERED]:centre=.129 if lower==B.SHALWAR else .117
    cone(leg_top,mid,thigh,centre,cloth,14)
    if lower in [B.SHALWAR,B.GATHERED]:
        var gather:=end+Vector3.UP*.069
        cone(mid,gather,centre,.107,cloth,14)
        cone(gather,end,.107,width,tint(cloth,.08),14)
        rod(end,end+Vector3.UP*.033,width+.01,tint(cloth,.26),14)
    else:cone(mid,end,centre,width,cloth,14)
    if hem<boot_top or lower in [B.ROLLED,B.COTTON,B.JOGGERS]:
        var border:=tint(cloth,.11)
        if lower==B.ROLLED:border=Color(cloth).lightened(.26).to_html(false)
        if lower==B.JOGGERS:border=tint(cloth,.29)
        cone(end+Vector3.UP*.043,end,.006+width,.008+width,border,14)
    if lower in [B.CARGO,B.POCKET_SHORTS]:
        var pocket:=Vector3(side*.103,-.135,0.)
        box(pocket,Vector3(.042,.139,.131),tint(cloth,.12))
        box(pocket+Vector3(.01*side,.056,0),Vector3(.045,.041,.14),cloth)
        oval(pocket+Vector3(.034*side,.05,0),Vector3.ONE*.01,GOLD,6)
    if lower==B.PATCHED or look[F.CUT]==G.OVERALLS:
        box(Vector3(0,-.249,-.079),Vector3(.123,.128,.033),dye(F.TRIM))
        for k:int in 4:
            box(Vector3(-.048+k*.032,-.202,-.096),Vector3(.015,.005,.005),cloth)
    if lower==B.JEANS:
        rod(Vector3(.108*side,.018,0),Vector3(.077*side,end.y,0),.0045,"d39b63",5)
        box(Vector3(.047*side,-.026,.085),Vector3(.103,.132,.025),tint(cloth,.18))
    if lower==B.BREECHES:
        rod(end,end+Vector3.UP*.045,.096,dye(F.TRIM),14)
    footwear(shoe,boot_top,side)

# The bottom of every sole stays at the same height. Different uppers
# never change the player's eye height, step clearance or jump reach.
func footwear(shoe:int,top:float,side:float)->void:
    var colour:=dye(F.BOOT)
    var sole:=dye(F.SOLE)
    var laces:=dye(F.LACES)
    var sock:=dye(F.SOCK_DYE) if F.socks_visible(look) and look[F.SOCK]!=0 else dye(F.SKIN)
    var foot:=Vector3(0,-.598,-.058)
    var open_toe:=shoe in [S.SANDALS,S.TRAIL,S.FLIPS,S.BARE]
    if shoe!=S.BARE:
        var thick:=.023 if shoe in [S.HIKING,S.WORK,S.SNOW,S.CLOGS] else .015
        oval(Vector3(0,-.664+thick,-.061),Vector3(.105,thick,.176),sole,18)
        if shoe in [S.HIKING,S.WORK,S.SNOW,S.TRAIL]:
            for j:int in 6:box(Vector3(0,-.651,.052-.044*j),Vector3(.174,.024,.024),sole)
        if shoe in [S.BROGUES,S.CHELSEA,S.RIDING,S.CLOGS]:
            box(Vector3(0,-.636,.047),Vector3(.15,.05,.105),sole)
    if open_toe or shoe==S.CLOGS:
        var bare:=shoe==S.BARE
        var center:=Vector3(0,-.612 if bare else -.595,-.041)
        oval(center,Vector3(.087,.049,.145),sock,16)
        oval(Vector3(0,-.574,.023),Vector3(.069,.08,.076),sock,12)
        # Closed clogs and the rubber bumper on trail sandals cover the toes.
        for k:int in (0 if shoe in [S.CLOGS,S.TRAIL] else 5):
            var toe:=Vector3(side*(-.062+.032*k),center.y-.009,-.192+.008*k)
            oval(toe,Vector3(.019,.026,.038-.003*k),sock,8)
        if bare:return
        if shoe==S.CLOGS:
            oval(foot+Vector3(0,.01,-.046),Vector3(.11,.084,.135),colour,16)
            for k:int in 3:oval(Vector3(.035*(k-1),-.509,-.124),Vector3(.008,.005,.012),tint(colour,.52),7)
            rod(Vector3(-.086,-.529,-.067),Vector3(.086,-.529,-.067),.015,dye(F.TRIM))
            return
        if shoe==S.FLIPS:
            for edge:float in [-1.,1.]:
                rod(Vector3(edge*.082,-.601,-.033),Vector3(0,-.541,-.126),.017,colour)
            rod(Vector3(0,-.541,-.126),Vector3(-side*.03,-.58,-.18),.013,colour)
        else:
            for j:int in 2:
                var z:=-.152+.095*j
                var arch:=.551 if j==0 else .525
                for edge:float in [-1.,1.]:
                    var tip:=Vector3(edge*.063,-arch,z)
                    beam(Vector3(edge*.082,-.615,z),tip,.039,colour)
                    beam(tip,Vector3(0,-arch+.011,z),.039,colour)
                box(Vector3(side*.056,-arch+.024,z),Vector3(.026,.009,.032),GOLD if shoe==S.SANDALS else dye(F.TRIM))
            if shoe==S.TRAIL:
                rod(Vector3(0,-.49,.005),Vector3(0,-.526,.005),.084,colour,12)
                oval(Vector3(0,-.591,-.179),Vector3(.084,.059,.064),tint(colour,.32))
        return
    var tall:=shoe in [S.WELLIES,S.RIDING,S.SNOW]
    var rim:=Vector3(0,-top,.007)
    var ankle:=Vector3(0,-.588,.015)
    var thick:=.105 if tall else .089
    cone(rim,ankle,thick,.085,colour,14)
    var trim:=dye(F.TRIM)
    if shoe in [S.WELLIES,S.RIDING,S.SNOW,S.HIKING,S.WORK]:
        var lip:="f0e0c0" if shoe==S.SNOW else trim
        rod(rim+Vector3.UP*.007,rim+Vector3.DOWN*(.059 if shoe==S.SNOW else .031),thick+.006,lip,14)
    if shoe in [S.RIDING,S.CHELSEA]:
        box(rim+Vector3(0,.01,.079),Vector3(.037,.085,.022),trim)
        box(Vector3(side*.083,-.483,.017),Vector3(.019,.101,.082),tint(colour,.43))
    var rise:=.082 if shoe in [S.SNOW,S.WELLIES,S.WORK,S.HIKING] else .067
    oval(foot+Vector3.UP*.012,Vector3(.1,rise,.173),colour,16)
    if shoe in [S.WORK,S.CANVAS,S.BROGUES,S.HIKING]:
        var cap:=sole if shoe in [S.CANVAS,S.WORK] else tint(colour,.22)
        oval(Vector3(0,-.589,-.168),Vector3(.089,.059,.072),cap,14)
        if shoe==S.BROGUES:
            for i:int in 5:
                oval(Vector3((i-2)*.024,-.532,-.164+.016*absf(i-2)),Vector3.ONE*.006,sole,6)
    if shoe==S.HIKING:
        for edge:float in [-1.,1.]:
            var at:=Vector3(edge*.086,-.482,-.016)
            beam(at,Vector3(edge*.092,-.594,-.09),.022,trim)
            beam(at,Vector3(edge*.082,-.599,.054),.024,trim)
        rod(rim+Vector3.DOWN*.026,rim+Vector3.DOWN*.054,thick+.007,sole,14)
    if shoe==S.TRAINERS:
        for j:int in 3:
            rod(Vector3(.094*side,-.606,.016-j*.029),Vector3(.084*side,-.547,-.023-j*.029),.008,laces)
    if shoe==S.ESPADRILLES:
        for j:int in 2:oval(foot-Vector3.UP*(.029+j*.014),Vector3(.105,.015,.174),"c9a56a",16)
    if F.locked(look,F.LACES)=="":
        var count:=5 if shoe in [S.WORK,S.SNOW,S.HIKING] else 3
        var start:=Vector3(0,-.526,-.119)
        # A raised leather tongue carries each crossing.
        var tongue:=Vector3(0,-minf(top+.026,.493),-.084)
        prism(start+Vector3.BACK*.009,tongue+Vector3.BACK*.009,Vector3.RIGHT*.054,Vector3.BACK*.011,tint(colour,.18))
        var finish:=tongue
        for j:int in count:
            var point:=start.lerp(finish,j/float(count-1))
            rod(point-Vector3.RIGHT*.047,point+Vector3.RIGHT*.047,.006,laces,6)
            for edge:float in [-1.,1.]:
                oval(point+Vector3.RIGHT*.046*edge,Vector3.ONE*.008,trim,6)

func arm(side:float)->void:
    var cut:=look[F.CUT]
    var cloth:=dye(F.sleeve(look))
    var skin:=dye(F.SKIN)
    var wrist:=dye(F.CUFF)
    var glove:=dye(F.GLOVE)
    var shoulder:=Vector3(0,-.01,0)
    var elbow:=Vector3(.072*side,-.304,-.04)
    var palm:=Vector3(.06*side,-.407,-.12)
    var rolled:=cut in [G.LINEN,G.CHECK,G.SAFARI,G.APRON]
    var short:=F.short_sleeve(look)
    var reach:=.52 if short else (.84 if rolled else 1.)
    var end:=shoulder.lerp(elbow,reach)
    var wide:=cut in [G.BOUBOU,G.AGBADA,G.HANBOK,G.ABAYA,G.HUIPIL,G.DASHIKI,G.NORAGI,G.DJELLABA]
    var r:=.076 if cut==G.VEST else (.114 if wide else .103)
    oval(shoulder,Vector3(r,r*1.19,r),cloth)
    cone(shoulder,end,r,.069 if cut==G.VEST else .084,cloth,12)
    if wide:
        var bell:=.157 if cut in [G.AGBADA,G.BOUBOU] else .115
        var edge:=end if short else end.lerp(palm,.22)
        cone(shoulder,edge,r,bell,cloth,16)
        cone(edge+Vector3.UP*.044,edge,bell+.004,bell+.009,wrist,16)
    if cut==G.HI_VIS:
        for at:float in [.37,.59]:
            rod(shoulder.lerp(end,at),shoulder.lerp(end,at+.12),.106,"e8eed9",14)
    if short or rolled:
        if cut!=G.VEST:cone(end-Vector3.DOWN*(.067 if rolled else .035),end,.095,.091,wrist,12)
        cone(end-Vector3.DOWN*.015,elbow,.068,.064,skin,12)
        oval(elbow,Vector3.ONE*.064,skin,10)
        cone(elbow,palm,.064,.05,skin,10)
    else:
        cone(elbow+Vector3.UP*.02,palm,.084,.059,cloth,12)
        cone(elbow.lerp(palm,.24),elbow.lerp(palm,.69),.084,.073,wrist,12)
    if cut in [G.BRETON,G.ARAN,G.CHECK]:
        for i:int in 5:
            var at:=.16+i*.158
            var radius:=lerpf(r,.084,at)+.004
            var stripe:=wrist if cut==G.BRETON else tint(cloth,.17)
            rod(shoulder.lerp(end,at),shoulder.lerp(end,at+.07),radius,stripe,12)
    if cut==G.TEE:rod(shoulder.lerp(end,.59),shoulder.lerp(end,.69),.098,wrist)
    if cut in [G.SUN,G.OVERALLS,G.SAFARI]:
        box(shoulder.lerp(end,.43)+Vector3(.083*side,0,0),Vector3(.038,.103,.118),tint(cloth,.16))
    var kind:=look[F.HAND]
    var size:=.063 if kind==1 else (.081 if kind==4 else .074)
    if kind==3:cone(elbow.lerp(palm,.15),palm,.091,.078,glove)
    oval(palm,Vector3(size,size*1.31,size),glove)
    oval(palm+Vector3(-.053*side,.011,-.043),Vector3(.04,.056,.046),skin if kind==2 else glove,9)
    if kind in [1,2]:
        for k:int in 4:
            oval(palm+Vector3(side*(k-1.5)*.024,-.063,-.025),Vector3(.019,.042,.034),skin,8)
    if kind==4:rod(elbow.lerp(palm,.49),elbow.lerp(palm,.67),.079,"eddfbe",12)

func panel_colour(cut:int,row:int,column:int)->String:
    var main:=dye(F.COAT)
    if cut==G.CHECK:
        var cross:=int(column%4==0)+int(row%4==0)
        if cross==2:return dye(F.TRIM)
        if cross==1:return Color(main).lerp(Color(dye(F.TRIM)),.46).to_html(false)
    if cut==G.BRETON and row%3==1:return dye(F.CUFF)
    if cut==G.TWEED:return tint(main,.125 if (row+column)%2==0 else .025)
    if cut==G.ARAN:return tint(main,.09 if column%2==0 else .0)
    return main

func textile(cut:int,hem:float,radius:float)->void:
    # Continuous rings around the chest keep checks and stripes readable
    # on the side and back, including in the rotating wardrobe portrait.
    var rows:=21 if cut in [G.CHECK,G.BRETON,G.TWEED,G.ARAN] else 9
    var n:=28
    var last:=PackedVector3Array()
    for i:int in rows+1:
        var y:=lerpf(hem,1.263,i/float(rows))
        var r:=radius+.032*(1.-smoothstep(hem,1.,y))+.018*smoothstep(1.,1.16,y)
        if cut in [G.TUNIC,G.SMOCK,G.LINEN]:r+=.049*(1.-smoothstep(hem,1.1,y))
        if cut in [G.HOODIE,G.FLEECE,G.ARAN]:r+=.021
        if cut==G.VEST:r-=.011
        r=lerpf(r,.146,smoothstep(1.18,1.263,y))
        var ring:=PackedVector3Array()
        for j:int in n+1:
            var a:=j*TAU/n
            var rr:=r
            if cut==G.ARAN:rr+=.006*cos(a*14.+.8*sin(i*.9))
            if cut in [G.TUNIC,G.SMOCK,G.LINEN]:rr+=.007*cos(a*9.+y*3.)
            var p:=Vector3(cos(a)*rr*1.12,y,sin(a)*rr)
            ring.append(p)
            if i==0:
                if j>0:tri(ring[j-1],p,Vector3.UP*y,dye(F.COAT))
                continue
            if j==0:continue
            var colour:=panel_colour(cut,i,j)
            if cut in [G.BIB,G.SHORT_BIB,G.WADERS,G.APRON] and y>.876:colour=dye(F.SHIRT)
            if i==1 and cut in [G.ARAN,G.HOODIE,G.TUNIC,G.SMOCK,G.SUN]:colour=dye(F.CUFF)
            tri(last[j-1],last[j],p,colour)
            tri(last[j-1],p,ring[j-1],colour)
            if i==rows:tri(ring[j-1],Vector3.UP*y,p,colour)
        last=ring

func body()->void:
    var main:=dye(F.COAT)
    var trim:=dye(F.TRIM)
    var cuff:=dye(F.CUFF)
    var cut:=look[F.CUT]
    var hem:float=[.59,.69,.633,.688,.64,.653,.674,.617,.61,.657,.642,.662,.673,.654,.635,.502,.636,.49,.637,.553,.641,.612,.579,.66][cut]
    var radius:float=[.19,.16,.195,.229][look[F.BUILD]]
    textile(cut,hem,radius)
    var front:=radius+.021
    if cut in [G.BIB,G.SHORT_BIB,G.WADERS,G.APRON]:
        var width:=.385 if cut==G.WADERS else .31
        box(Vector3(0,.994,-radius),Vector3(width,.294,.059),main)
        box(Vector3(0,1.008,-front-.022),Vector3(.19,.117,.028),tint(main,.105))
        if cut==G.APRON:
            box(Vector3(0,.729,-front-.044),Vector3(.424,.424,.043),main)
            box(Vector3(0,.704,-front-.067),Vector3(.315,.155,.024),tint(main,.16))
            box(Vector3(0,.699,-front-.084),Vector3(.012,.142,.011),trim)
        for side:float in [-1.,1.]:
            var clasp:=Vector3(.111*side,1.111,-front-.017)
            var shoulder:=Vector3(.15*side,1.252,-.079)
            var strap:=trim if cut==G.WADERS else main
            beam(clasp,shoulder,.047,strap)
            beam(shoulder,Vector3(.07*side,.875,radius),.045,strap)
            rod(clasp,clasp+Vector3.FORWARD*.023,.016,GOLD,10)
    if cut in [G.RAIN,G.FIELD,G.OVERALLS,G.SUN,G.WAX,G.FLEECE,G.PUFFER,G.HOODIE]:
        if cut==G.PUFFER:
            for i:int in 4:
                var band:=Vector3.UP*(.711+i*.115)
                cone(band,band+Vector3.UP*.107,radius+.033,radius+.044,main,20)
        var z:=front+(.027 if cut==G.PUFFER else 0.)
        if cut in [G.SUN,G.HOODIE,G.FLEECE]:z+=.013
        rod(Vector3(0,hem+.028,-radius-.045),Vector3(0,1.,-z),.009,trim)
        rod(Vector3(0,1.,-z),Vector3(0,1.206,-z),.009,trim)
        box(Vector3(0,1.152,-z-.008),Vector3(.019,.056,.019),GOLD)
    if cut in [G.TWEED,G.FIELD,G.LINEN,G.CHECK,G.WAX,G.CAMP,G.SAFARI,G.RAIN]:
        for j:int in 4:
            var z:=radius+.041*absf(j-2.15)*.5+.011
            rod(Vector3(0,.799+.112*j,-z+.014),Vector3(0,.799+.112*j,-z-.009),.014,GOLD,9)
    if cut in [G.FIELD,G.TWEED,G.CHECK,G.LINEN,G.CAMP,G.SAFARI,G.WAX]:
        for side:float in [-1.,1.]:
            var a:=Vector3(side*.046,1.218,-front)
            var b:=Vector3(.148*side,1.166,-front+.004)
            var d:=Vector3(.062*side,.976 if cut==G.TWEED else 1.092,-front-.013)
            tri(a,b,d,trim if cut in [G.WAX,G.TWEED,G.CAMP] else tint(main,.22))
    if cut in [G.HOODIE,G.SUN,G.RAIN]:
        oval(Vector3(0,1.169,.136),Vector3(.222,.126,.134),tint(main,.12))
        if cut==G.HOODIE:
            box(Vector3(0,.837,-front-.013),Vector3(.284,.141,.049),tint(main,.08))
            for side:float in [-1.,1.]:
                rod(Vector3(.046*side,1.237,-front-.007),Vector3(.059*side,1.016,-front-.03),.008,cuff)
    if cut in [G.FIELD,G.SAFARI,G.OVERALLS,G.WAX,G.SMOCK,G.TWEED,G.RAIN]:
        for side:float in [-1.,1.]:
            var height:=1.035 if cut in [G.SAFARI,G.OVERALLS] else .81
            var depth:=radius-.02+(.023 if cut==G.SMOCK else 0.)
            box(Vector3(.118*side,height,-depth),Vector3(.129,.127,.05),tint(main,.14))
            box(Vector3(.118*side,height+.047,-depth-.028),Vector3(.132,.045,.013),trim)
    if cut in [G.OVERALLS,G.SAFARI,G.WAX,G.WADERS]:
        rod(Vector3.UP*.836,Vector3.UP*.887,radius+.039,trim,20)
        box(Vector3(0,.862,-radius-.037),Vector3(.071,.04,.028),GOLD)
    if cut==G.CAMP:
        for j:int in 5:
            for i:int in 9:
                var a:=TAU*(i+.5*(j%2))/9.
                var p:=Vector3(cos(a)*1.107,.0,sin(a))*(radius+.02+.007*absf(j-2.))+Vector3.UP*(.736+j*.095)
                for k:int in 5:
                    var b:=k*TAU/5.
                    var tip:=p+Vector3(-sin(a)*cos(b),sin(b),cos(a)*cos(b))*.025
                    rod(p,tip,.008,cuff,5)
                oval(p,Vector3.ONE*.012,GOLD,6)
    if cut==G.PONCHO:
        # Shoulder yoke over the base shirt. Keep a triangular fold in front.
        cone(Vector3.UP*.993,Vector3.UP*1.253,.322,.169,main,24)
        cone(Vector3.UP*.855,Vector3.UP*.997,.364,.323,main,24)
        cone(Vector3.UP*.84,Vector3.UP*.882,.375,.36,cuff,24)
        tri(Vector3(-.232,.862,-.302),Vector3(.232,.862,-.302),Vector3(0,.54,-.37),main)
        for j:int in 5:
            var a:=Vector3.UP*(.566+.136*j)
            var large:=.398-.048*j
            cone(a,a+Vector3.UP*.137,large,large-.048,main,24)
            if j in [0,1,3]:cone(a,a+Vector3.UP*.036,large+.004,large-.009,cuff,24)
    if cut in [G.ARAN,G.VEST,G.BRETON,G.TEE,G.FLEECE,G.SMOCK,G.TUNIC]:
        rod(Vector3.UP*1.207,Vector3.UP*(1.279 if cut in [G.ARAN,G.FLEECE] else 1.249),.161,cuff if cut!=G.VEST else main,18)
    if cut==G.SMOCK:
        for i:int in 4:rod(Vector3(-.05,1.057+i*.04,-front),Vector3(.05,1.083+i*.04,-front),.007,trim)
    neckwear(radius)
    accessories(radius+(.05 if cut==G.PONCHO else .0))

# Alternating diamond weave, selvedge stripes and tassels are built into
# the same painted surface. No textures or per-thread scene nodes.
func weave(i:int,j:int,ink:String)->String:
    var paper:="f9f3df" if Color(ink).get_luminance()<.68 else "37363b"
    if j in [1,3,18,20] or i in [2,4]:return ink
    if posmod(i+j,6)==0 or posmod(i-j,6)==0:return Color(paper).lerp(Color(ink),.82).to_html(false)
    if i%3==0 and j%3==0:return ink
    return paper

func neckwear(radius:float)->void:
    var style:=look[F.NECK]
    var tone:=dye(F.SCARF)
    rod(Vector3.UP*1.224,Vector3.UP*1.367,.12,dye(F.SKIN),14)
    if look[F.HAT]==12:
        oval(Vector3(0,1.262,.007),Vector3(.237,.102,.207),dye(F.HAT_DYE),20)
        return
    if style==1:return
    if style==0:
        oval(Vector3(0,1.267,0),Vector3(.191,.078,.189),tone,18)
        return
    if style==2:
        for i:int in 3:
            oval(Vector3(0,1.207+.046*i,0),Vector3(.192,.061,.194),tint(tone,i*.08),16)
        box(Vector3(.139,1.039,-radius-.015),Vector3(.11,.346,.055),tone)
        for i:int in 6:
            var tip:=Vector3(.095+.017*i,.869,-radius-.013)
            rod(tip,tip+Vector3.DOWN*.042,.006,tone)
        return
    if style==4:
        rod(Vector3.UP*1.218,Vector3.UP*1.29,.177,tone,18)
        tri(Vector3(-.147,1.275,-.125),Vector3(.15,1.275,-.125),Vector3(.025,1.085,-radius-.055),tone)
        return
    var previous:=PackedVector3Array()
    for i:int in 13:
        var t:=i/12.
        var row:=PackedVector3Array()
        for j:int in 23:
            var x:=j/11.-1.
            var y:=1.33-.048*(1.-x*x)-t*(.096+.17*(1.-absf(x)))
            var z:=-.199-.04*t-.011*sin(18.*x+t*4.)+.13*x*x-minf(.0,.188-radius)
            var p:=Vector3(x*(.203-.035*t),y,z)
            row.append(p)
            if i>0 and j>0:
                var paint:=weave(i,j,tone)
                tri(previous[j-1],previous[j],p,paint)
                tri(previous[j-1],p,row[j-1],paint)
            if i==12 and j%2==0:rod(p,p+Vector3.DOWN*.03,.005,tone,5)
        previous=row

func head_wrap(ink:String)->void:
    # The crown and the drape overlap under the double drawcord. Keep
    # the front open for the eyes and for either goggle resting position.
    oval(Vector3(0,.39,0),Vector3(.266,.126,.251),"f5ecda",24)
    var prev:=PackedVector3Array()
    for i:int in 25:
        var t:=i/24.
        var ring:=PackedVector3Array()
        for j:int in 45:
            var u:=j/44.
            var a:=lerpf(-.68,PI+.68,u)
            var fold:=.016*sin(12.*a+t*2.)*t
            var r:=.257+.038*t+fold
            var tail:=pow(absf(2.*u-1.),6.)
            var p:=Vector3(cos(a)*r,.39-t*(.56+.095*tail)+.026*sin(a*7.)*t*t,sin(a)*r)
            p.x-=signf(p.x)*.066*tail*t*t
            p.z-=.074*tail*t*t
            ring.append(p)
            if i>0 and j>0:
                var paint:=weave(i,mini(j,45-j),ink)
                tri(prev[j-1],prev[j],p,paint)
                tri(prev[j-1],p,ring[j-1],paint)
            if i==24 and j%2==0:rod(p,p+Vector3.DOWN*.037,.005,ink,5)
        prev=ring
    for i:int in 2:
        var y:=.382+i*.034
        var r:=.266-.019*i
        for j:int in 32:
            var a:=j*TAU/32.
            var b:=(j+1)*TAU/32.
            rod(Vector3(r*cos(a),y,r*sin(a)),Vector3(r*cos(b),y,r*sin(b)),.017,"2f2722")
    for j:int in 20:
        var a:=j*TAU/20.
        var p:=Vector3(.241*cos(a),.422,.233*sin(a))
        var m:=Vector3(.16*cos(a),.494,.157*sin(a))
        rod(p,m,.005,ink,5)
        rod(m,Vector3.UP*.514,.004,ink,5)

func summer_hat(hat:int,felt:String)->void:
    var trim:=dye(F.TRIM)
    match hat:
        6:head_wrap(felt)
        7,11:
            var broad:=hat==7
            var brim:=.412 if broad else .344
            cone(Vector3.UP*(.282 if broad else .302),Vector3.UP*.339,brim,.249,felt,32)
            cone(Vector3.UP*.33,Vector3.UP*.498,.248,.189,felt,26)
            cone(Vector3.UP*.331,Vector3.UP*.389,.254,.235,trim,28)
            for i:int in 4:
                var y:=.407+.019*i
                rod(Vector3.UP*y,Vector3.UP*(y+.004),.225-.007*i,tint(felt,.17),26)
            if broad:
                rod(Vector3.UP*.277,Vector3.UP*.289,brim,tint(felt,.14),32)
                for side:float in [-1.,1.]:
                    rod(Vector3(.229*side,.291,-.018),Vector3(.036*side,-.076,-.17),.005,trim)
            else:
                box(Vector3(.212,.364,-.085),Vector3(.048,.063,.12),trim)
        8,10:
            oval(Vector3(0,.321,-.207),Vector3(.227,.021,.192),felt,18)
            rod(Vector3.UP*.294,Vector3.UP*.353,.25,felt,20)
            if hat==8:
                oval(Vector3(0,.352,0),Vector3(.256,.151,.246),felt,20)
                for j:int in 18:
                    var a:=j*PI/18.
                    var b:=(j+1)*PI/18.
                    var p:=Vector3(.251*cos(a),.325,.24*sin(a))
                    var q:=Vector3(.251*cos(b),.325,.24*sin(b))
                    var m:=Vector3(.271*cos(a),-.075,.272*sin(a))
                    var n:=Vector3(.271*cos(b),-.075,.272*sin(b))
                    tri(p,q,m,tint(felt,.035*(j%3)))
                    tri(q,n,m,tint(felt,.035*(j%3)))
        9:
            cone(Vector3.UP*.275,Vector3.UP*.347,.325,.245,felt,26)
            cone(Vector3.UP*.34,Vector3.UP*.497,.251,.225,felt,24)
            rod(Vector3.UP*.335,Vector3.UP*.355,.253,trim,24)
            for side:float in [-1.,1.]:
                oval(Vector3(.235*side,.403,-.042),Vector3(.014,.016,.016),GOLD,8)
