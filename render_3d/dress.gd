extends "res://render_3d/clothes.gd"
## Garments share the existing rigid body rig. Build folds, painted cloth
## and fastenings once at fitting time, never per tick or per camera.
const LENGTHS:Array[float]=[.58,.604,.406,.394,.707,.57,.599,.644,.68,1.008,.609,.741,
    .748,.71,.742,.762,.574,.579,.692,.566,.62,.665,.605,.754]

func body()->void:
    var cut:=look[F.CUT]
    var radius:float=[.19,.16,.195,.229][look[F.BUILD]]
    if cut<G.NORAGI:
        super.body()
    else:
        var hem:=LENGTHS[cut-G.NORAGI]
        textile(cut,hem,radius)
        detail(cut,radius)
        neckwear(radius)
        accessories(radius)
    if F.long_cut(cut) or F.skirt(F.legs(look)) or cut==G.AO_DAI:
        drape(cut,radius)

# A change of scale, border and weave is often as important as a dye.
# These are new geometric prints, never insignia or ceremonial emblems.
func panel_colour(cut:int,row:int,column:int)->String:
    if cut<G.NORAGI:return super.panel_colour(cut,row,column)
    var main:=dye(F.COAT)
    var trim:=dye(F.TRIM)
    match cut:
        G.SARI,G.HANBOK:return dye(F.SHIRT)
        G.BATIK,G.PULETASI:
            if row in [1,9]:return trim
            var a:=posmod(column+2*(floori(row/3.)),4)
            if a==0 and row%3==1:return dye(F.CUFF)
            if (a==0 and row%3!=1) or (a in [1,3] and row%3==1):return trim
            return main
        G.NORAGI:
            if column%8 in [2,3,4] and row in [2,3,4,7,8]:return tint(main,.32)
            if row in [1,9]:return trim
            if column%6 in [0,1] and row in [5,6]:return Color(main).lightened(.18).to_html(false)
        G.HUIPIL,G.DASHIKI:
            if row in [1,6,8]:return trim
            if row==7:return main if column%2==0 else dye(F.CUFF)
            if cut==G.HUIPIL and column%7==0:return dye(F.CUFF)
        G.HI_VIS:
            if row in [2,4]:return "e8eed9"
            if row>=4 and column in [4,11,18,25]:return "e8eed9"
            if row==1:return dye(F.CUFF)
        G.KAMEEZ,G.KURTA,G.KEBAYA,G.TANG:
            if row==1:return trim
        G.BARONG:
            if column%3==0:return tint(main,.075)
    return main

func drape(cut:int,radius:float)->void:
    var bottom:=F.legs(look)
    var single:=F.long_cut(cut)
    var split:=cut==G.AO_DAI
    var loose:=cut in [G.HANBOK,G.AGBADA,G.BOUBOU,G.DRESS]
    var tone:=dye(F.COAT if single or split else F.PANTS)
    var border:=dye(F.TRIM)
    var waist:=1.074 if cut==G.HANBOK else .797
    var hem:=.184
    if cut in [G.AGBADA,G.BOUBOU,G.DRESS]:hem=.285
    if not single and not split:
        if bottom==B.SULU:hem=.35
        elif bottom==B.PLEATS:hem=.322
        elif bottom==B.WRAP:hem=.233
    var folds:=cut in [G.HANBOK,G.SARI,G.DRESS] or bottom==B.PLEATS
    var count:=48 if folds else 32
    var last:=PackedVector3Array()
    for i:int in 13:
        var t:=i/12.
        var row:=PackedVector3Array()
        var y:=lerpf(waist,hem,t)
        # The waistband stays underneath the shirt on slim builds too.
        # Give the swinging knees clearance under a continuous hem.
        var flare:=smoothstep(.0,1.,t)
        var width:=lerpf(radius*1.1+.016,.382 if loose else .284,flare)
        var depth:=lerpf(radius+.012,.349 if loose else .297,flare)
        if not single and not split:
            width*=.84+.16*smoothstep(.0,.5,t)
            depth*=.84+.16*smoothstep(.0,.5,t)
        if cut==G.HANBOK:width+=.03*sin(t*PI)
        if cut in [G.AGBADA,G.BOUBOU]:width+=.126*(1.-t)
        for j:int in count+1:
            var a:=j*TAU/count
            var f:=.014*cos(16.*a) if folds else .006*cos(8.*a+.7*t)
            var p:=Vector3(cos(a)*(width+f),y,sin(a)*(depth+f))
            row.append(p)
            if i==0 or j==0:continue
            var angle:=a-PI/count
            if split and absf(cos(angle))>.82:continue
            var col:=tone
            if i==12 or (i==10 and cut in [G.SARI,G.PULETASI,G.DJELLABA,G.AGBADA]):
                col=border
            elif i in [9,10] and (bottom in [B.WRAP,B.SARONG] or cut==G.PULETASI):
                col=border if (j+i)%2==0 else dye(F.CUFF)
            elif bottom==B.SARONG and (i%4==1 or j%5==0):
                col=tint(tone,.22)
            elif bottom in [B.WRAP,B.SULU] and j==22:
                col=border
            elif cut in [G.DJELLABA,G.THOBE,G.ABAYA] and j%4==0:
                col=tint(tone,.083)
            if cut==G.ABAYA and j in [24,25]:col=border
            tri(last[j-1],last[j],p,col)
            tri(last[j-1],p,row[j-1],col)
        last=row

func button_row(z:float,n:int,space:float,colour:String)->void:
    for i:int in n:
        var pt:=Vector3(0,1.177-i*space,-z)
        rod(pt,pt+Vector3.FORWARD*.013,.013,colour,8)

func collar(front:float,colour:String)->void:
    for s:float in [-1.,1.]:
        tri(Vector3(.029*s,1.246,-front),Vector3(.139*s,1.194,-front),Vector3(.081*s,1.106,-front-.013),colour)

func lapels(front:float,colour:String)->void:
    for s:float in [-1.,1.]:
        var top:=Vector3(.126*s,1.241,-front+.045)
        var mid:=Vector3(.085*s,1.134,-front-.009)
        var end:=Vector3(.025*s,.99,-front-.005)
        beam(top,mid,.031,colour)
        beam(mid,end,.024,colour)

func stitching(z:float,colour:String,n:int,step:float)->void:
    for s:float in [-1.,1.]:
        for j:int in n:
            var p:=Vector3(s*.076,1.164-j*step,-z)
            var q:=p+Vector3(s*.041,-.032,.0)
            beam(p,q,.009,colour)
            beam(q,p-Vector3.UP*.064,.009,colour)
            rod(q,q+Vector3.FORWARD*.008,.009,GOLD,6)

func detail(cut:int,radius:float)->void:
    var main:=dye(F.COAT)
    var trim:=dye(F.TRIM)
    var wrist:=dye(F.CUFF)
    var front:=radius+.031
    var hem:=LENGTHS[cut-G.NORAGI]
    var low:=Vector3(0,hem+.036,-front-.015)
    var high:=Vector3(0,1.212,-front)
    var seam:=tint(main,.24)
    if cut in [G.KURTA,G.TANG,G.THOBE,G.BANDHGALA,G.AO_DAI]:
        cone(Vector3.UP*1.213,Vector3.UP*1.293,.16,.137,main,22)
        rod(Vector3.UP*1.269,Vector3.UP*1.291,.146,trim,20)
    match cut:
        G.NORAGI,G.DRESS,G.HANBOK:
            var ends:=.81 if cut!=G.HANBOK else 1.067
            var side:=Vector3(.14,ends,-front)
            var neck:=Vector3(-.132,1.238,-front+.036)
            var v:=Vector3(.005,1.124,-front-.009)
            beam(neck,v,.046,trim)
            beam(Vector3(.127,1.235,-front+.032),v,.041,trim)
            beam(v,side,.042,trim)
            if cut==G.NORAGI:
                for i:int in 5:
                    var p:=Vector3(-.12,.741+i*.029,-front+.013)
                    beam(p,p+Vector3(.022,.01,0),.005,"eadcca")
            else:
                rod(Vector3.UP*ends,Vector3.UP*(ends+.057),radius+.041,trim,22)
                var knot:=Vector3(.071,ends+.008,-front-.031)
                oval(knot,Vector3(.068,.024,.023),trim)
                for s:float in [-1.,1.]:
                    beam(knot,knot+Vector3(.041*s,-.128-.031*s,-.012),.024,trim)
        G.GUAYABERA:
            collar(front,seam)
            button_row(front,6,.098,trim)
            for s:float in [-1.,1.]:
                for j:int in 3:
                    var x:=s*(.056+j*.016)
                    beam(Vector3(x,.641,-front-.004),Vector3(x,1.183,-front),.007,trim)
                for y:float in [.754,1.03]:
                    var p:=Vector3(.124*s,y,-front+.01)
                    box(p,Vector3(.118,.11,.019),main)
                    box(p+Vector3(0,.047,-.014),Vector3(.122,.023,.013),seam)
                    rod(p,p+Vector3.FORWARD*.016,.01,GOLD)
        G.KURTA,G.KAMEEZ,G.THOBE,G.DJELLABA:
            var end:=Vector3(0,.918,-front)
            beam(high,end,.026,trim)
            button_row(front+.012,4,.069,GOLD)
            if cut==G.KAMEEZ:
                lapels(front+.009,trim)
                stitching(front,trim,4,.079)
            if cut==G.DJELLABA:
                oval(Vector3(0,1.187,.142),Vector3(.209,.109,.143),main)
                cone(Vector3(0,1.176,.223),Vector3(0,.822,.277),.137,.012,main,14)
                beam(high,low,.014,trim)
                oval(Vector3(0,.821,.278),Vector3.ONE*.027,trim)
        G.SARI:
            # Over the left shoulder, across the chest, then down the back.
            var last_a:=Vector3.ZERO
            var last_b:=Vector3.ZERO
            for i:int in 15:
                var t:=i/14.
                var angle:=lerpf(-.93,1.08,t)
                var p:=Vector3(-sin(angle)*(radius+.056),.797+.434*t,-cos(angle)*(radius+.047))
                var a:=p+Vector3(.048,.087,.006)
                var b:=p+Vector3(-.038,-.085,.004)
                if i:
                    tri(last_a,last_b,a,main)
                    tri(last_b,b,a,main)
                    beam(last_a,a,.019,trim)
                    beam(last_b,b,.014,trim)
                last_a=a
                last_b=b
            box(Vector3(-.156,1.243,.016),Vector3(.144,.075,.273),main)
            box(Vector3(-.148,.92,radius+.021),Vector3(.171,.694,.032),main)
            box(Vector3(-.148,.624,radius+.042),Vector3(.178,.051,.012),trim)
        G.KEBAYA,G.BARONG:
            if cut==G.BARONG:
                collar(front,trim)
                button_row(front,4,.072,seam)
                stitching(front,trim,6,.085)
            else:
                lapels(front,trim)
                for k:int in 3:
                    var pin:=Vector3(0,.964-k*.079,-front-.017)
                    oval(pin,Vector3(.026,.022,.016),GOLD,8)
                stitching(front,trim,4,.106)
            beam(high if cut==G.BARONG else Vector3(0,.999,-front),low,.012,trim)
        G.BATIK,G.HI_VIS:
            collar(front,seam)
            beam(high,low,.028,seam)
            if cut==G.BATIK:button_row(front+.021,5,.11,wrist)
            else:
                box(Vector3(.122,.963,-front),Vector3(.124,.133,.023),dye(F.CUFF))
                box(Vector3(.121,1.01,-front-.017),Vector3(.114,.019,.01),"d8e6cb")
        G.AO_DAI:
            beam(high,Vector3(.19,1.107,-front+.071),.014,trim)
            for k:int in 4:
                oval(Vector3(.14+.018*k,1.164-.035*k,-front+.048),Vector3.ONE*.012,GOLD,8)
            for i:int in 3:
                var p:=Vector3(-.098+i*.04,.822+i*.083,-front)
                for j:int in 5:
                    var a:=j*TAU/5.
                    beam(p,p+.033*Vector3(cos(a),sin(a),0),.014,trim)
                oval(p,Vector3.ONE*.014,GOLD,8)
        G.TANG:
            beam(high,low,.019,trim)
            for k:int in 5:
                var p:=Vector3(0,1.157-k*.112,-front-.014)
                rod(p+Vector3.LEFT*.079,p+Vector3.RIGHT*.079,.008,wrist)
                for x:float in [-.075,.0,.075]:oval(p+Vector3.RIGHT*x,Vector3(.014,.013,.011),trim,8)
        G.ABAYA:
            for s:float in [-1.,1.]:
                var x:=Vector3.RIGHT*.023*s
                beam(high+x,low+x,.03,trim)
            stitching(front,trim,3,.088)
        G.BOUBOU,G.AGBADA,G.DASHIKI:
            var width:=.372 if cut==G.DASHIKI else .46
            var length:=.672 if cut==G.DASHIKI else .837
            for side:float in [-1.,1.]:
                var a:=Vector3(.141*side,1.233,-.106)
                var b:=Vector3(side*width,1.11,-.091)
                var c:=Vector3(side*(width-.041),length,-.141)
                var d:=Vector3(side*.119,length,-front+.008)
                for back:int in 2:
                    tri(a,b,c,main)
                    tri(a,c,d,main)
                    beam(b,c,.028,trim)
                    a.z*=-1.
                    b.z*=-1.
                    c.z*=-1.
                    d.z*=-1.
            var bib:=Vector3(0,1.035,-front)
            box(bib,Vector3(.245,.319,.029),trim)
            box(bib+Vector3.FORWARD*.017,Vector3(.193,.294,.013),main)
            beam(high+Vector3.FORWARD*.029,bib-Vector3(0,.068,.032),.029,trim)
            stitching(front+.031,wrist,4,.073)
        G.HUIPIL:
            box(Vector3(0,1.187,-front),Vector3(.263,.092,.014),trim)
            for i:int in 7:
                var p:=Vector3(.035*(i-3),1.163,-front-.014)
                beam(p,p+Vector3(.021,.044,0),.013,wrist)
        G.PULETASI:
            rod(Vector3.UP*.779,Vector3.UP*.813,radius+.035,trim,24)
            rod(Vector3.UP*1.21,Vector3.UP*1.252,.169,trim,20)
        G.BANDHGALA,G.SUIT:
            beam(high,low,.015,seam)
            button_row(front+.009,5,.108,GOLD)
            if cut==G.SUIT:
                var tip:=Vector3(0,.921,-front-.013)
                tri(Vector3(-.124,1.244,-front),Vector3(.124,1.244,-front),tip,dye(F.SHIRT))
                beam(high+Vector3.FORWARD*.027,tip+Vector3.FORWARD*.019,.049,trim)
                lapels(front+.035,seam)
            box(Vector3(-.128,1.033,-front),Vector3(.108,.027,.023),trim)
        G.RUANA:
            for side:float in [-1.,1.]:
                for direction:float in [-1.,1.]:
                    var a:=Vector3(side*.02,1.257,direction*.146)
                    var b:=Vector3(side*.326,1.218,direction*.098)
                    var c:=Vector3(side*.408,.593,direction*.217)
                    var d:=Vector3(side*.027,.591,direction*.293)
                    tri(a,b,c,main)
                    tri(a,c,d,main)
                    beam(a,d,.026,trim)
                    for j:int in [1,2,4]:
                        beam(d.lerp(a,j*.036),c.lerp(b,j*.036),.017,trim)
                    for j:int in 13:
                        var point:=d.lerp(c,j/13.)
                        rod(point,point+Vector3.DOWN*.039,.006,main,5)

func headwear(hat:int,cloth:String)->void:
    var trim:=dye(F.TRIM)
    var edge:=tint(cloth,.25)
    match hat:
        12: # Hair and ears are tucked inside. The brow frames the face.
            oval(Vector3(0,.269,.032),Vector3(.241,.226,.224),cloth,28)
            var last:=PackedVector3Array()
            for i:int in 19:
                var t:=i/18.
                var row:=PackedVector3Array()
                for j:int in 33:
                    var angle:=lerpf(-.696,PI+.696,j/32.)
                    var fold:=.009*cos(angle*10.+t*4.)
                    var r:=.234+fold+.05*t*t
                    var at:=Vector3(cos(angle)*r,.347-.467*t,sin(angle)*r)
                    var wrap:=pow(absf(j/16.-1.),5.)
                    at.x*=1.-.53*t*t*wrap
                    at.z-=.068*t*wrap
                    row.append(at)
                    if i and j:
                        var colour:=edge if j in [1,32] else cloth
                        tri(last[j-1],last[j],at,colour)
                        tri(last[j-1],at,row[j-1],colour)
                last=row
            oval(Vector3(.012,-.037,-.064),Vector3(.227,.088,.169),cloth,20)
        13,14:
            oval(Vector3(0,.347,.011),Vector3(.268,.207,.255),cloth,24)
            for level:int in 4:
                var last:=Vector3.ZERO
                for j:int in 33:
                    var a:=TAU*j/32.
                    var height:=.328+level*.041+.047*cos(a+level*1.48)
                    var r:=.243-.016*level
                    var at:=Vector3(r*cos(a),height,r*sin(a))
                    if j:rod(last,at,.035,tint(cloth,.09*(level%3)),9)
                    last=at
            if hat==13:
                for i:int in 5:
                    var a:=TAU*i/5.
                    var p:=Vector3(.117+.086*cos(a),.501+.067*sin(a),-.043)
                    oval(p,Vector3(.099,.077,.117),cloth if i%2==0 else edge,14)
            else:
                beam(Vector3(-.182,.423,-.163),Vector3(.035,.331,-.26),.049,cloth)
                beam(Vector3(.035,.331,-.26),Vector3(.165,.431,-.162),.044,edge)
        15:
            cone(Vector3.UP*.31,Vector3.UP*.615,.425,.012,cloth,32)
            rod(Vector3.UP*.302,Vector3.UP*.315,.43,edge,32)
            for i:int in 4:
                var y:=.349+.062*i
                var radius:=.428-(y-.307)*1.36
                cone(Vector3.UP*y,Vector3.UP*(y+.008),radius,radius-.011,edge,32)
            for s:float in [-1.,1.]:
                rod(Vector3(.247*s,.325,-.023),Vector3(.171*s,.002,-.096),.009,trim)
        16,18:
            var tall:=hat==18
            var y:=.56 if tall else .49
            cone(Vector3.UP*.321,Vector3.UP*y,.241,.212,cloth,28)
            rod(Vector3.UP*.319,Vector3.UP*.348,.245,edge if tall else trim,28)
            if not tall:
                for j:int in 22:
                    var p:=Vector3(.228*cos(j*TAU/22.),.391,.228*sin(j*TAU/22.))
                    rod(p,p+Vector3.UP*.036,.012,trim,6)
        17:
            oval(Vector3(0,.342,0),Vector3(.266,.173,.255),cloth,24)
            oval(Vector3(0,.32,-.063),Vector3(.296,.031,.31),cloth,24)
            box(Vector3(0,.493,0),Vector3(.077,.052,.262),cloth)
            for s:float in [-1.,1.]:
                box(Vector3(.244*s,.383,0),Vector3(.023,.045,.121),edge)
        19:
            cone(Vector3.UP*.326,Vector3.UP*.604,.256,.063,cloth,24)
            rod(Vector3.UP*.31,Vector3.UP*.366,.257,trim,24)
            oval(Vector3.UP*.621,Vector3.ONE*.058,trim,10)
            for s:float in [-1.,1.]:
                var flap:=Vector3(.223*s,.042,.019)
                cone(flap,flap+Vector3.UP*.285,.038,.106,cloth,14)
                rod(flap,flap+Vector3.DOWN*.113,.014,trim)
                cone(flap+Vector3.DOWN*.162,flap+Vector3.DOWN*.092,.035,.015,trim)
