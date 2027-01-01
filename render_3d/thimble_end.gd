extends Node3D
## Behind the last terrace, an unbroken sightline from the high street
## to the cistern. Keep the entrance clear, including the walking lane
## between each pair of plots. The model and the book share one survey.
const V:=preload("res://sim/valley.gd")
const L:=preload("res://sim/thirteen.gd")
const I:=preload("res://sim/ings.gd")
const J:=preload("res://render_3d/joinery.gd")
const Actor:=preload("res://render_3d/walker.gd")
const Dress:=preload("res://render_3d/chapel.gd")
const GOLD:="ECC26E"
const PINE:="285E50"
const BLACK:="332D39"
var whole:=J.new()
var slab:Callable
var club:Array[Actor]=[]
var shutter:MeshInstance3D
var lock_model:MeshInstance3D
var beneath:MeshInstance3D
var keys:Array[MeshInstance3D]=[]
var drops:Array[MeshInstance3D]=[]
var clock:=0.

func site(x:float,z:float,h:=0.)->Vector3:return V.point(L.CENTRE+Vector2(x,z),h)

func finish(m:J)->MeshInstance3D:
    var piece:=MeshInstance3D.new()
    piece.mesh=m.bake()
    piece.visibility_range_end=128
    add_child(piece)
    return piece

func block(p:Vector3,width:float,depth:float,h:float)->void:
    slab.call(Vector2(p.x,p.z),Vector2(width,depth),p.y+h)

func signboard(p:Vector3,title:String,width:float,colour:String,scale_m:float)->void:
    whole.box(p,Vector3(width,.61,.13),colour)
    for s:float in [-1.,1.]:whole.box(p+Vector3(0,s*.275,.071),Vector3(width-.06,.025,.02),GOLD)
    var label:=Label3D.new()
    label.font=preload("res://art/DMSans.ttf")
    label.font_size=46
    label.pixel_size=scale_m
    label.text=title.to_upper()
    label.modulate=Color("FFE6AE")
    label.position=p+Vector3.BACK*.08
    label.visibility_range_end=48.
    add_child(label)

func railing(a:Vector2,b:Vector2)->void:
    var n:=ceili(a.distance_to(b)/2.5)
    var last:=V.point(a+L.CENTRE)
    for i:int in n+1:
        var r:=a.lerp(b,float(i)/n)
        var p:=V.point(r+L.CENTRE)
        whole.box(p+Vector3.UP*.57,Vector3(.14,1.28,.14),"725139")
        if i:
            var mid:=(p+last)*.5
            block(mid,absf(p.x-last.x)+.14,absf(p.z-last.z)+.14,1.03)
            for h:float in [.42,.94]:whole.beam(last+Vector3.UP*h,p+Vector3.UP*h,.115,"B48D65")
        last=p

func shed(x:float,z:float,paint:String)->void:
    var p:=site(x,z)
    block(p,3.74,2.7,2.81)
    whole.box(p+Vector3.UP,Vector3(3.74,2.19,2.7),paint)
    for j:int in 13:whole.box(p+Vector3(0,.1+j*.16,1.36),Vector3(3.75,.033,.05),"564736")
    for s:float in [-1.,1.]:
        var peak:=p+Vector3.UP*2.9
        var edge:=p+Vector3(s*2.16,1.99,0)
        whole.prism(peak,edge,Vector3.BACK*1.61,Vector3.UP*.087,"4E5550")
        whole.tri(p+Vector3(0,2.,1.34),peak+Vector3.BACK*1.34,edge+Vector3.BACK*1.34,paint)
        whole.beam(peak+Vector3.BACK*1.63,edge+Vector3.BACK*1.63,.125,"DBC698")
    whole.box(p+Vector3(-.69,.95,1.42),Vector3(1.08,1.91,.08),"43382D")
    whole.box(p+Vector3(.74,1.23,1.42),Vector3(1.18,.83,.06),"A3CAD2")
    for s:float in [-.59,0.,.59]:whole.box(p+Vector3(.74+s,1.23,1.47),Vector3(.061,.88,.04),"EEE2BD")
    whole.box(p+Vector3(.74,1.27,1.47),Vector3(1.23,.069,.04),"EEE2BD")
    var butt:=p+Vector3(2.54,0,0)
    whole.rod(butt,butt+Vector3.UP*1.18,.51,"466467",12)
    whole.rod(butt+Vector3.UP*1.18,butt+Vector3.UP*1.24,.53,"314445",12)
    whole.rod(butt+Vector3.UP,edge_point(p),.07,"574E46")

func edge_point(p:Vector3)->Vector3:return p+Vector3(2.14,1.97,0)

func plot(x:float,z:float,id:int)->void:
    var p:=site(x,z)
    var free:=x<0.
    var paint:=PINE if free else BLACK
    var edge:="9F704A" if free else "79533E"
    whole.box(p+Vector3.UP*.069,Vector3(5.7,.21,4.7),"61402D" if free else "513625")
    block(p,5.7,4.7,.21)
    for s:float in [-1.,1.]:
        whole.box(p+Vector3(2.84*s,.125,0),Vector3(.111,.28,4.84),edge)
        whole.box(p+Vector3(0,.125,2.36*s),Vector3(5.73,.28,.124),edge)
    var stake:=p+Vector3(2.33 if free else -2.33,0,2.31)
    whole.box(stake+Vector3.UP*.43,Vector3(.08,.92,.08),"AF8961")
    signboard(stake+Vector3.UP*.81,"%02d"%id,.68,paint,.008)
    # One side interplants, the other puts each crop on its own line.
    # All foliage and flowers are baked into a single surface per site.
    for i:int in 7:
        for j:int in 5:
            var wobble:=Vector3(.13*cos(i*8+j),0,.14*sin(i+j*7)) if free else Vector3.ZERO
            var q:=p+Vector3((i-3)*.77,.17,(j-2)*.84)+wobble
            var kind:=(i*5+j+id)%5 if free else (id+i/3)%5
            if kind==0:
                whole.rod(q,q+Vector3.UP*1.53,.033,"AB945F",5)
                for k:int in 5:
                    var r:=q+Vector3.UP*(.25+.23*k)
                    whole.cone(r,r+Vector3(.22 if k%2 else -.22,.17,.1),.162,.018,"609349",5)
                    if k>2:whole.rod(r,r+Vector3(.08,-.15,.054),.043,"C65338",5)
            elif kind==1:
                whole.rod(q,q+Vector3.UP*.69,.025,"799442",5)
                whole.cone(q+Vector3.UP*.58,q+Vector3.UP*.73,.04,.16,"F4B12C" if j%2 else "CD623A",7)
                whole.rod(q+Vector3.UP*.73,q+Vector3.UP*.764,.071,"6E482A")
            elif kind==2:
                for k:int in 4:
                    var lean:=Vector3(.14*cos(k*1.7),.49+.11*cos(k),.16*sin(k*1.7))
                    whole.cone(q,q+lean,.047,.019,"819A5B" if k%2 else "657D42",4)
            else:
                for k:int in 5:
                    var r:=Vector3(cos(k*1.257),0,sin(k*1.257))
                    whole.cone(q+r*.06,q+r*.29+Vector3.UP*.25,.031,.14,"82994A" if kind==3 else "63866A",5)
                whole.cone(q+Vector3.UP*.12,q+Vector3.UP*.42,.231,.121,"C7D571" if kind==3 else "A3BE8B",6)

func relics()->void:
    var stone:=V.point(L.point(L.STONE))
    whole.cone(stone-Vector3.UP*.1,stone+Vector3.UP*1.7,.89,.61,"827965",7)
    block(stone,1.48,1.48,1.7)
    var last:=stone+Vector3(0,.96,.81)
    for j:int in range(1,43):
        var a:=float(j)*.37
        var q:=stone+Vector3(.01*j*cos(a),.96+.01*j*sin(a),.81)
        whole.rod(last,q,.039,GOLD,5)
        last=q
    var hive:=V.point(L.point(L.SKEP))
    whole.box(hive+Vector3.UP*.27,Vector3(1.31,.56,1.31),"766048")
    block(hive,1.27,1.27,1.65)
    for j:int in 10:
        var q:=hive+Vector3.UP*(.55+j*.11)
        var radius:=.63-.005*j*j
        whole.cone(q,q+Vector3.UP*.112,radius,radius-.036,"CC933F" if j%2 else "E8BD65",14)
    whole.box(hive+Vector3(0,.73,.586),Vector3(.23,.135,.085),BLACK)
    var book:=V.point(L.point(L.BOOK))
    block(book,1.7,.92,.91)
    whole.box(book+Vector3.UP*.85,Vector3(1.7,.12,.92),"845133")
    for s:float in [-1.,1.]:
        whole.box(book+Vector3(s*.69,.44,0),Vector3(.11,.92,.71),"735538")
        whole.box(book+Vector3(s*.27,.954,0),Vector3(.52,.081,.72),"DBC898")
        for i:int in 5:whole.box(book+Vector3(s*.27,1.,-.19+i*.079),Vector3(.37,.012,.014),"705A37")
    for i:int in range(L.BOOK,L.TAP):
        var d:=V.point(L.point(i))+Vector3(0,0,-1.)
        whole.rod(d,d+Vector3.UP*2.19,.046,"785634")
        signboard(d+Vector3.UP*2.1,L.NAMES[i],2.68,BLACK,.0057)

func cistern()->void:
    var p:=V.point(L.point(L.TAP))
    block(p,3.63,2.46,1.81)
    for j:int in 5:
        for i:int in 6:
            whole.box(p+Vector3((i-2.5)*.61,j*.345+.16,0),Vector3(.598,.333,2.46),"766E61" if (i+j)%3 else "948A74")
    whole.box(p+Vector3.UP*1.75,Vector3(3.91,.19,2.72),"ACA58F")
    for j:int in 3:
        var dial:=p+Vector3((j-1)*.94,1.21,1.26)
        whole.rod(dial,dial+Vector3.BACK*.15,.367,GOLD,18)
        whole.rod(dial+Vector3.BACK*.15,dial+Vector3.BACK*.19,.237,PINE,14)
        whole.box(dial+Vector3(0,.164,.21),Vector3(.07,.27,.034),GOLD)
    var spout:=p+Vector3(0,.57,1.2)
    whole.rod(spout,spout+Vector3.BACK*.64,.152,"B39254")
    var lid:=J.new()
    lid.box(Vector3(0,.081,-1.14),Vector3(3.55,.16,2.28),"774C38")
    for s:float in [-1.,1.]:lid.box(Vector3(s*1.08,.16,-1.14),Vector3(.18,.04,2.27),GOLD)
    shutter=finish(lid)
    shutter.position=p+Vector3(0,1.84,-1.13)
    var r:=site(0,-5.7)
    whole.box(r+Vector3.UP*.12,Vector3(3.38,.27,4.14),"624638")
    block(r,3.38,4.14,.28)
    for s:float in [-1.,1.]:
        whole.box(r+Vector3(s*1.69,.16,0),Vector3(.14,.32,4.26),"A88756")
        whole.box(r+Vector3(0,.16,s*2.07),Vector3(3.45,.32,.14),"A88756")
        whole.box(r+Vector3(s*.18,.08,-2.98),Vector3(.08,.2,1.93),"979381")
    var water:=J.new()
    water.box(r+Vector3(0,.114,-2.98),Vector3(.29,.08,1.94),"689EAE")
    water.rod(spout+Vector3.BACK*.63,spout+Vector3(0,-.47,.63),.073,"B9DFDA")
    water.box(r+Vector3(0,.262,0),Vector3(3.29,.024,4.06),"533627")
    water.box(p+Vector3.UP*1.856,Vector3(3.47,.03,2.26),"578995")
    for i:int in 3:
        var m:=J.new()
        m.box(Vector3.ZERO,Vector3(.12,.023,.056),"D7F0DA")
        drops.append(finish(m))
    var plaque:=r+Vector3(0,.63,2.07)
    whole.rod(plaque-Vector3.UP*.61,plaque,.046,"805739")
    water.box(plaque+Vector3.BACK*.08,Vector3(1.22,.57,.118),PINE)
    for i:int in 3:
        var t:=plaque+Vector3(.074+i*.149,0,.16)
        water.box(t,Vector3(.037,.29,.03),GOLD)
    water.beam(plaque+Vector3(-.45,-.15,.16),plaque+Vector3(-.18,.15,.16),.041,GOLD)
    water.beam(plaque+Vector3(-.45,.15,.16),plaque+Vector3(-.18,-.15,.16),.041,GOLD)
    # Opening the cistern reveals the hidden plot number. New canes and
    # young transplants appear only once the tenant has the key.
    beneath=finish(water)
    for j:int in 2:
        var standard:=J.new()
        var stick:=r+Vector3(1.54,0,-1.91)
        standard.rod(stick,stick+Vector3.UP*2.03,.04,"866A43")
        for k:int in 2:standard.box(stick+Vector3(-.37,1.94-.21*k,0),Vector3(.74,.21,.033),PINE if j==0 else str([BLACK,GOLD][k]))
        for s:float in [-1.,1.]:
            for stem:int in 5:
                var at:=r+Vector3(s*.9,.28,stem*.73-1.51)
                var high:=at+Vector3(-s*.76,1.65,0)
                standard.rod(at,high,.037,"DAB778",6)
                for leaf:int in 4:
                    var mid:=at.lerp(high,.06+.069*leaf)
                    var tip:=mid+Vector3(.15 if leaf%2 else -.15,.09,.072)
                    standard.cone(mid,tip,.032,.123,"8BA14D",5)
        keys.append(finish(standard))

func build(add_slab:Callable)->void:
    name="Thimble End"
    slab=add_slab
    for s:float in [-1.,1.]:
        railing(Vector2(2.34*s,14),Vector2(17.2*s,14))
        railing(Vector2(17.2*s,14),Vector2(17.2*s,-14.6))
        var post:=site(2.34*s,14)
        whole.box(post+Vector3.UP*1.82,Vector3(.24,3.81,.24),"523F31")
        block(post,.25,.25,3.71)
        for x:float in [4.,10.]:
            var stake:=site((x-1.72)*s,13.94)
            whole.box(stake+Vector3.UP*.98,Vector3(.132,2.04,.121),"715039")
        signboard(site(s*5.27,14.,1.76),I.GROUP_NAME if s<0 else L.RIVALS,5.60,PINE if s<0 else BLACK,.00798)
        for j:int in 3:
            for k:int in 2:
                plot((5.59+7.68*k)*s,8.-7.*j,1+j*2+k+(6 if s>0 else 0))
        shed(13.66*s,-11.87,PINE if s<0 else "60463B")
    railing(Vector2(-17.2,-14.6),Vector2(-4.4,-14.6))
    railing(Vector2(4.4,-14.6),Vector2(17.2,-14.6))
    signboard(site(5.95,-14.6,1.43),"More plots  •  Windfall Lane",3.4,"284D3B",.0055)
    signboard(site(0,14,3.49),"Thimble End   •   Allotments",5.89,"583B31",.0069)
    var lane:=site(0,24.95)
    whole.box(lane+Vector3.UP*.025,Vector3(3.92,.069,21.9),"977D61")
    for s:float in [-1.,1.]:
        whole.box(lane+Vector3(s*.86,.063,0),Vector3(.51,.018,21.91),"AB906C")
    signboard(site(-3.56,26.45,1.41),"Allotments",2.41,"543729",.007)
    whole.rod(site(-3.56,26.45),site(-3.56,26.45,1.55),.076,"60442F")
    # Sal's seed box and Bert's conspicuously oversized padlock.
    var box:=site(-3.92,12.75)
    block(box,1.28,.71,1.)
    whole.box(box+Vector3.UP*.46,Vector3(1.28,.9,.71),PINE)
    whole.box(box+Vector3.UP*.93,Vector3(1.35,.1,.77),"B46E40")
    signboard(box+Vector3(0,.44,.377),"Free beans",1.21,"60412F",.00384)
    var padlock:=J.new()
    padlock.box(box+Vector3(0,.91,.465),Vector3(.27,.26,.12),GOLD)
    for s:float in [-1.,1.]:padlock.rod(box+Vector3(.089*s,.96,.46),box+Vector3(.089*s,1.16,.46),.029,"807971")
    padlock.rod(box+Vector3(-.09,1.16,.46),box+Vector3(.09,1.16,.46),.03,"807971")
    lock_model=finish(padlock)
    relics()
    cistern()
    finish(whole)
    for i:int in 4:
        var person:=Actor.new()
        add_child(person)
        person.setup(i%2==0)
        var style:int=[4,3,6,7][i]
        Dress.dress(person,style)
        person.position=V.point(L.point(i))
        person.name=L.NAMES[i]
        club.append(person)
    hide()

func update(a:L,p:Vector2,dt:float)->void:
    visible=p.distance_squared_to(L.CENTRE)<123.*123.
    if not visible:return
    clock+=dt
    for i:int in club.size():
        var person:=club[i]
        var d:=p-L.point(i)
        person.move_to(L.point(i),Vector2.ZERO,dt)
        person.rotation.y=atan2(-d.x,-d.y) if d.length_squared()<36. else (1.56 if i%2==0 else -1.56)
        person.arms[i%2].rotation.x=.76+.48*sin(clock*2.4+i)
    lock_model.visible=a.pact==0
    var opened:=a.turns==3
    shutter.rotation.x=move_toward(shutter.rotation.x,1.36 if opened else 0.,dt*1.6)
    beneath.visible=opened
    for i:int in 2:keys[i].visible=a.pact==i+1
    for i:int in drops.size():
        drops[i].visible=opened
        if opened:drops[i].position=site(.064*sin(clock*4.+i),-9.53+fmod(clock*.87+i*.58,1.74),.168)
