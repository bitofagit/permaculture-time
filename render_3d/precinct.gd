extends Node3D
## One survey for street furniture, roofs and ledges. Slabs are given an
## absolute top so the camera, hands and tyres agree on sloping streets.
const V:=preload("res://sim/valley.gd")
const I:=preload("res://sim/ings.gd")
const J:=preload("res://render_3d/joinery.gd")
const Actor:=preload("res://render_3d/walker.gd")
const PAINT:Array[String]=["295C59","A14D3F","405876","B47F33","577047","735065"]
# Address order follows terrace() below. Empty shop fronts are people's
# houses, with a small number plate and boxes of flowers by the windows.
const SHOP:Array[String]=[
    "SEED EXCHANGE","LIBRARY","TEA ROOMS","PYE’S BAKERY","THE SHUTTLE","OLD STATION",
    "MOSSBECK SCHOOL","SCHOOL HALL","THE LOOM","MILL STORES","CLOCKMAKER",
    "THE ORCHARD INN","","","","","","","POST OFFICE","WEST RIDING",
    "MARKET HALL","CYCLE REPAIRS","BAND ROOM","THE CO-OP"]
const STONE:Array[String]=["A48C74","877C68","AE987A","978777","9A836A"]
# Walk these circuits at ankle height, pausing at windows and stalls.
# The mill jump stays clear. Different walking speeds let friends cross.
const WALKS:Array[Array]=[
    [I.GROUP],
    [Vector2(-185,-354),Vector2(-199,-354),Vector2(-199,-357),Vector2(-199,-353),Vector2(-185,-351)],
    [Vector2(-238,-354),Vector2(-236,-351),Vector2(-225,-351),Vector2(-217,-356),Vector2(-225,-353)],
    [Vector2(-193,-385),Vector2(-189,-391),Vector2(-195,-398),Vector2(-193,-391)],
    [Vector2(-253,-429),Vector2(-262,-429),Vector2(-262,-423),Vector2(-242,-423),Vector2(-241,-429)],
    [Vector2(-210,-412),Vector2(-203,-412),Vector2(-203,-420),Vector2(-204,-421),Vector2(-204,-415)],
    [Vector2(-221,-371),Vector2(-219,-375),Vector2(-205,-375),Vector2(-202,-380),Vector2(-219,-375)]]
const PEOPLE:Array[String]=["Jo","Iris","Mo","Sid","June","Tariq","Kit"]
const CHAT:Array[String]=["",
    "My shift’s up at the club. Look for a red six on the bus stop, just past the tea rooms.",
    "We take turns watering at the old station. Don’t let me forget the can this time.",
    "Go round the back of the band room. They’re trying to match pans to lids at the chapel.",
    "The little houses along Weavers’ Row all share that one apple press. Our turn on Sunday.",
    "I took enough apples for a crumble. Left the windfalls with the blackbirds.",
    "See that ramp by the mill? My dad says it’s for deliveries. I’ve seen him on it on a quad."]
var at:Array[Vector2]=[]
var next_stop:Array[int]=[]
var linger:Array[float]=[]
var hands:Array[MeshInstance3D]=[]
var spans:Array[Rect2]=[]
var tops:PackedFloat32Array=[]
var bins:Dictionary={}
var roofs:Array[Node3D]=[]
var beds:Array[Node3D]=[]
var villagers:Array[Actor]=[]
var t:=0.
var last_plots:=-1
var caps:Node3D=Node3D.new()
var chapel:=preload("res://render_3d/chapel.gd").new()
var crop:=preload("res://render_3d/wheat.gd").new()
var rng:=RandomNumberGenerator.new()
var number:=0

func mesh_for(m:J,parent:Node3D,at:Vector3=Vector3.ZERO)->MeshInstance3D:
    var piece:=MeshInstance3D.new()
    piece.mesh=m.bake()
    piece.position=at
    parent.add_child(piece)
    return piece

func add_slab(p:Vector2,span:Vector2,top:float)->void:
    var r:=Rect2(p-span*.5,span)
    var id:=spans.size()
    spans.append(r)
    tops.append(top)
    var a:=Vector2i(((r.position-Vector2.ONE*3.5)/12.).floor())
    var b:=Vector2i(((r.end+Vector2.ONE*3.5)/12.).floor())
    for z:int in range(a.y,b.y+1):
        for x:int in range(a.x,b.x+1):
            var key:=Vector2i(x,z)
            if not bins.has(key):bins[key]=[]
            var indices:Array=bins[key]
            indices.append(id)

func ledge(p:Vector2)->Vector3:
    var key:=Vector2i((p/12.).floor())
    if not bins.has(key):return Vector3.INF
    var indices:Array=bins[key]
    var top:=-INF
    var winner:=-1
    for i:int in indices:
        if tops[i]>top and spans[i].grow(.275).has_point(p):
            top=tops[i]
            winner=i
    if winner<0:return Vector3.INF
    var r:=spans[winner].grow(-.08)
    var q:=p.clamp(r.position,r.end)
    return Vector3(q.x,top,q.y)

func clear_at(p:Vector2,gap:float,h:float=0.)->bool:
    var key:=Vector2i((p/12.).floor())
    if not bins.has(key):return true
    var indices:Array=bins[key]
    for i:int in indices:
        if spans[i].grow(gap).has_point(p) and V.height(p.x,p.y)+h<tops[i]+.1:return false
    return true

func lettering(parent:Node3D,where:Vector3,title:String,scale_m:float=.012)->void:
    var text:=Label3D.new()
    text.font=preload("res://art/DMSans.ttf")
    text.text=title
    text.font_size=38
    text.pixel_size=scale_m
    text.modulate=Color("FFEDC0")
    text.outline_size=3
    text.visibility_range_end=76.
    text.position=where
    parent.add_child(text)

func terrace(p:Vector2,n:int,reverse:bool=false)->void:
    var root:=Node3D.new()
    root.name="Terrace "+str(number)
    add_child(root)
    root.position=V.point(p)
    root.rotation.y=PI if reverse else 0.
    var m:=J.new()
    for i:int in n:
        var x:=(i-(n-1)*.5)*8.
        var spot:=p+Vector2(-x if reverse else x,0)
        var h:=5.6+.38*(number%3)
        var front:=PAINT[number%PAINT.size()]
        var wall:=STONE[number%STONE.size()]
        var o:=Vector3.RIGHT*x
        add_slab(spot,Vector2(7.96,7.4),root.position.y+h+.2)
        m.box(o+Vector3.UP*(h*.5-1.),Vector3(7.99,h+2.,7.4),wall)
        for sign_z:float in [-1.,1.]:
            for y:float in [0.,2.93,h-.19]:
                m.box(o+Vector3(0,y,3.71*sign_z),Vector3(7.98,.18,.18),"CEB697")
            for k:int in 3:
                var c:=o+Vector3((k-1)*2.41,4.19,sign_z*3.73)
                m.box(c,Vector3(1.53,1.83,.14),"DEC9A6")
                m.box(c+Vector3(0,0,.072*sign_z),Vector3(1.27,1.58,.08),"38505A")
                m.box(c+Vector3(0,.03,.14*sign_z),Vector3(1.32,.089,.075),"FFE6BC")
                m.box(c+Vector3(0,.03,.14*sign_z),Vector3(.079,1.63,.08),"E9D9AD")
                m.box(c+Vector3(0,-.94,.08*sign_z),Vector3(1.86,.14,.41),"B1987C")
        m.box(o+Vector3(0,1.3,3.74),Vector3(7.78,2.69,.19),front)
        for side:float in [-1.,1.]:
            var c:=o+Vector3(2.26*side,1.37,3.88)
            m.box(c,Vector3(2.63,1.59,.08),"233F42")
            for j:int in 5:
                m.box(c+Vector3(.48*(j-2),-.47,.062),Vector3(.34,.29+.1*(j%3),.1),PAINT[(number+j)%6])
            m.box(c+Vector3(0,.0,.13),Vector3(.07,1.68,.11),"E8C68A")
        m.box(o+Vector3(0,1.,3.88),Vector3(1.21,2.11,.1),"4B3426")
        m.box(o+Vector3(0,1.51,3.96),Vector3(.93,.84,.08),"627E7E")
        var title:=SHOP[number]
        if title.is_empty():
            m.box(o+Vector3(.94,1.6,3.94),Vector3(.44,.28,.08),"343B36")
            lettering(root,o+Vector3(.94,1.6,3.99),str(number-11),.0054)
            for s:float in [-1.,1.]:
                var box:=o+Vector3(2.28*s,.63,4.08)
                m.box(box,Vector3(2.62,.27,.41),"A95D3D")
                for j:int in 9:
                    var base:=box+Vector3((j-4)*.27,.1,0)
                    m.cone(base,base+Vector3.UP*.31,.2,.082,"668043")
                    m.rod(base+Vector3.UP*.29,base+Vector3.UP*.39,.105,str(["F4C53F","DC554A","EFE6CC"][j%3]),6)
        else:
            m.box(o+Vector3(0,2.62,3.95),Vector3(7.91,.65,.23),front)
            lettering(root,o+Vector3(0,2.62,4.08),title)
        if number%3!=1 and not title.is_empty():
            for j:int in 15:
                var a:=o+Vector3(-3.5+j*.5,2.27,4.)
                m.prism(a,a+Vector3(0,-.32,1.18),Vector3.RIGHT*.25,Vector3.UP*.047,front if j%2 else "EDD193")
            add_slab(spot+Vector2(0,-4.56 if reverse else 4.56),Vector2(7.48,1.08),root.position.y+2.13)
        m.box(o+Vector3.UP*(h+.02),Vector3(8.,.38,7.98),"484955")
        for side:float in [-1.,1.]:
            m.box(o+Vector3(0,h+.2,side*3.9),Vector3(7.96,.33,.25),"6B6760")
        m.box(o+Vector3(2.8,h+.66,-1.79),Vector3(1.19,1.32,.82),"86695A")
        for j:int in 2:m.rod(o+Vector3(2.5+j*.58,h+1.21,-1.79),o+Vector3(2.5+j*.58,h+1.86,-1.79),.19,"9E5941",7)
        # Delivery crates, canopy and stepped stone returns form a climb
        # from the pavement to the roof at every end of a terrace.
        if i==0:
            for step:int in 5:
                var at:=Vector3(x-5.33,0.,4.2-step*1.65)
                # End of the row by the bus. Tuck the steps along its back.
                if p.x==-187.5:at=Vector3(x+step*1.65,0.,-5.15)
                var top:=(h+.18)*(step+1)/5.6
                var world:=root.to_global(at)
                add_slab(Vector2(world.x,world.z),Vector2(2.29,1.56),root.position.y+top)
                m.box(at+Vector3.UP*(top*.5-.3),Vector3(2.29,top+.6,1.56),"856747" if step<2 else wall)
                m.box(at+Vector3.UP*(top-.08),Vector3(2.34,.16,1.62),"CFAC78")
        number+=1
    mesh_for(m,root)

func bed(p:Vector2,i:int)->void:
    var pot:=J.new()
    pot.box(Vector3.UP*.28,Vector3(3.15,.66,1.52),"906348")
    pot.box(Vector3.UP*.64,Vector3(2.96,.1,1.36),"503626")
    for j:int in 3:
        pot.box(Vector3(0,.14+j*.22,.77),Vector3(3.2,.052,.07),"CAA36E")
    for side:float in [-1.,1.]:pot.box(Vector3(side*1.47,.39,.76),Vector3(.13,.84,.16),"57472E")
    var post:=Vector3(1.25,1.,0.)
    pot.box(post,Vector3(.1,1.3,.12),"665237")
    pot.box(post+Vector3.UP*.54,Vector3(.64,.47,.09),"296457")
    pot.rod(post+Vector3(0,.42,.06),post+Vector3(-.14,.63,.06),.043,"B9CA76",5)
    pot.rod(post+Vector3(0,.44,.06),post+Vector3(.13,.56,.06),.061,"B9CA76",5)
    var base:=mesh_for(pot,self,V.point(p))
    add_slab(p,Vector2(3.15,1.52),base.position.y+.69)
    var leaves:=J.new()
    for k:int in 36:
        var a:=Vector3(rng.randf_range(-1.28,1.28),.68,rng.randf_range(-.49,.49))
        var h:=rng.randf_range(.27,.67)*(1.5 if i in [3,6] else .86)
        var b:=a+Vector3(.13*sin(k),h,.12*cos(k))
        leaves.cone(a,b,.104,.035,"538241" if k%2 else "93B449",5)
        if k%3==1:leaves.cone(b,b+Vector3.UP*.115,.095,.02,"E26045" if i%2 else "F2CE73",5)
    beds.append(mesh_for(leaves,base))

func ramp(i:int)->void:
    var pos:=I.FEET[i]
    var d:=I.DIR[i]
    var right:=-d.orthogonal()
    var w:=I.WIDTH[i]
    var m:=J.new()
    var a:=V.point(pos)
    var b:=V.point(pos+d*I.LENGTH[i])
    var len_m:=I.LENGTH[i]
    var along:=(b-a).normalized()
    var across:=Vector3(right.x,0,right.y)
    # All angles are derived from the same survey the physics uses.
    for j:int in 7:
        var off:=across*((j-3)*w*2./7.)
        m.prism(a+off,b+off,across*w*.14,Vector3.UP*.068,"936542" if j%2 else "C39258")
    for j:int in 4:
        var p:=a.lerp(b,.24+j*.23)
        m.prism(p-across*w,p+across*w,along*.12,Vector3.UP*.115,"60412A")
        for k:int in 3:
            var foot:=p+across*(k-1)*w*.58
            var floor_at:=V.ground(foot.x,foot.z)
            var depth:=maxf(.18,foot.y-floor_at-.12)
            if i%2:
                m.cone(foot-Vector3.UP*(depth+.28),foot-Vector3.UP*.14,w*.51,w*.28,"797268" if k%2 else "6F695F",7)
            else:
                m.box(foot-Vector3.UP*(.14+depth*.5),Vector3(w*.58,depth,1.83),"D2A045")
                for sign_x:float in [-1.,1.]:m.box(foot+Vector3(.42*sign_x,-.14-depth*.5,0),Vector3(.075,depth+.01,1.86),"856438")
    for side:float in [-1.,1.]:
        for j:int in (1 if i==2 else 4):
            var q:=pos+d*(len_m-2.-j*7.)+right*side*(w+.45)
            var foot:=V.point(q)
            m.rod(foot,foot+Vector3.UP*2.9,.047,"8A643E",6)
            var top:=foot+Vector3.UP*2.85
            m.tri(top,top-Vector3.UP*.62,top+across*side*.85-Vector3.UP*.3,"E1592F")
    mesh_for(m,self).name=I.RUNS[i]

func crossing()->void:
    var m:=J.new()
    for j:int in 40:
        var p:=Vector3(-81.,-1.98,-271.8+j*.4)
        m.box(p,Vector3(7.52,.25,.377),"926E49" if j%3 else "BB9265")
    for side:float in [-1.,1.]:
        var p:=Vector3(-81.+side*3.75,-1.44,-264.)
        m.box(p,Vector3(.2,.18,16.),"6E553C")
        for j:int in 9:m.box(p+Vector3(0,-.95,j*1.96-7.84),Vector3(.26,3.4,.28),"5B4837")
        add_slab(Vector2(p.x,p.z),Vector2(.28,16.),-1.34)
    mesh_for(m,self).name="Harvest bridge"

func arches()->void:
    var m:=J.new()
    for i:int in 10:
        var z:=-436.+(i-4.5)*18.
        var p:=Vector3(234.,0,z)
        m.box(p+Vector3.UP*7.,Vector3(7.4,24.,3.4),"897663")
        add_slab(Vector2(234,z),Vector2(7.4,3.4),19.)
        if i==9:continue
        for k:int in 17:
            var a:=k*PI/17.
            var b:=(k+1)*PI/17.
            var q:=p+Vector3(0,10.1,9.)
            var a1:=q+Vector3(0,sin(a),cos(a))*7.47
            var b1:=q+Vector3(0,sin(b),cos(b))*7.47
            m.prism(a1,b1,Vector3.RIGHT*3.86,(a1-q).normalized()*.64,STONE[k%5])
            var from:=(a1+b1)*.5
            m.box(Vector3(234.,(from.y+19.)*.5,from.z),Vector3(7.4,19.-from.y,absf(a1.z-b1.z)+.15),"867362")
    m.box(Vector3(234,19,-436),Vector3(9.2,1.2,166.),"64594D")
    mesh_for(m,self).name="Nine Arches"

func build()->void:
    name="Mossbeck and the Ings"
    rng.seed=461
    add_slab(I.Road.CLUB,Vector2(13.,7.4),V.height(I.Road.CLUB.x,I.Road.CLUB.y)+5.5)
    add_child(caps)
    add_child(crop)
    crop.build()
    add_child(chapel)
    chapel.build(add_slab)
    green()
    crossing()
    arches()
    for i:int in I.FEET.size():ramp(i)
    terrace(Vector2(-207.5,-365),3)
    terrace(Vector2(-250,-362),3)
    terrace(Vector2(-189,-407),2)
    terrace(Vector2(-248,-399),3,true)
    terrace(Vector2(-202,-436),4)
    terrace(Vector2(-247,-436),3)
    terrace(Vector2(-193,-339),2,true)
    terrace(Vector2(-248,-339),2,true)
    terrace(Vector2(-187.5,-365),2,true)
    for i:int in I.PATCHES.size():bed(I.PATCHES[i],i)
    for i:int in WALKS.size():
        at.append(WALKS[i][0])
        next_stop.append(1 if i else 0)
        linger.append(0.)
        var person:=Actor.new()
        add_child(person)
        person.setup(i%2==0)
        var guest:int=[6,1,2,5,0,4,2][i]
        chapel.dress(person,guest)
        villagers.append(person)
    market()
    for stop:Vector2 in I.Road.STOPS:
        add_slab(stop-Vector2(1.,0),Vector2(.74,4.56),V.point(stop).y+.55)
    var street:=J.new()
    for z:float in [-345.,-362.,-380.,-403.,-420.]:
        for x:float in [-263.5,-224.,-171.]:
            var base:=V.point(Vector2(x,z))
            street.rod(base,base+Vector3.UP*3.19,.087,"364947",7)
            street.box(base+Vector3.UP*3.31,Vector3(.4,.57,.4),"FAD692")
            street.cone(base+Vector3.UP*3.6,base+Vector3.UP*3.94,.42,.065,"33504C",5)
    fingerpost(Vector2(-236,-319),["CLOCK MILL   /   SOUTH","MARKET   /   FOOTPATH"])
    fingerpost(Vector2(-224,-347),["←  OLD STATION","LIBRARY   /   TEA   →"])
    var tower:=V.point(Vector2(-261,-389))
    street.box(tower+Vector3.UP*6.89,Vector3(6.2,14.,6.2),"986B4C")
    street.cone(tower+Vector3.UP*14.,tower+Vector3.UP*18.8,4.92,.31,"46505A",4)
    add_slab(Vector2(-261,-389),Vector2(6.2,6.2),14.+tower.y)
    for j:int in 4:
        var normal:=Vector3.BACK.rotated(Vector3.UP,j*PI*.5)
        var face:=tower+normal*3.19+Vector3.UP*11.4
        street.rod(face,face+normal*.13,1.74,"F8E3B3",20)
        for k:int in 12:
            var radial:=Vector3.UP.rotated(normal,k*PI/6.)
            street.beam(face+normal*.15+radial*1.33,face+normal*.15+radial*1.58,.085,"433525")
        for k:int in 2:
            var hand:=J.new()
            hand.beam(Vector3.ZERO,Vector3.UP*(1.23 if k else .83),.132 if k else .18,"2E3537")
            hands.append(mesh_for(hand,self,face+normal*(.22+k*.05)))
    mesh_for(street,self).name="Clock square"

func refresh(book:I,day:int,dt:float,minute:float=0.)->void:
    t+=dt
    if last_plots!=book.plots:
        last_plots=book.plots
        for i:int in beds.size():beds[i].visible=bool(last_plots&(1<<i))
    # Absolute farm time makes all four clock faces work in reverse too.
    for j:int in 4:
        var normal:=Vector3.BACK.rotated(Vector3.UP,j*PI*.5)
        hands[j*2].quaternion=Quaternion(normal,-TAU*fmod(minute,720.)/720.)
        hands[j*2+1].quaternion=Quaternion(normal,-TAU*fmod(minute,60.)/60.)
    for i:int in villagers.size():
        var person:=villagers[i]
        person.visible=i==0 or (fmod(minute,1440.)>=365.+13.*i and fmod(minute,1440.)<1300.-17.*i)
        if not person.visible:continue
        var old:=at[i]
        if i!=0 and linger[i]<=0.:
            var goal:Vector2=WALKS[i][next_stop[i]]
            at[i]=old.move_toward(goal,dt*(1.18+.083*i))
            if at[i]==goal:
                linger[i]=2.+fmod(2.*i+next_stop[i],4.)
                next_stop[i]=(next_stop[i]+1)%WALKS[i].size()
        else:linger[i]-=dt
        person.move_to(at[i],(at[i]-old)/maxf(.001,dt),dt)
        if i==0:person.rotation.y=PI
        if linger[i]>1.:
            person.arms[1].rotation.x=1.35+.18*sin(t*5.+i)
            person.head.rotation.y=.41
    crop.restate(book,day)

func market()->void:
    var m:=J.new()
    var site:=I.GROUP+Vector2(0,-1.58)
    for s:float in [-1.,1.]:
        m.box(Vector3(s*2.97,1.44,0.),Vector3(.14,2.96,.14),"6E5038")
    for j:int in 21:
        var a:=Vector3((j-10)*.32,2.96,0)
        var stripe:="30614B" if j%2 else "F6DC9E"
        for side:float in [-1.,1.]:
            var b:=a+Vector3(0,-.46,side*1.06)
            m.prism(a,b,Vector3.RIGHT*.16,Vector3.UP*.046,stripe)
            m.box(b-Vector3.UP*.12,Vector3(.32,.26,.07),stripe)
    m.box(Vector3(0,2.92,.94),Vector3(6.7,.72,.17),"225B47")
    for y:float in [2.59,3.25]:m.box(Vector3(0,y,1.04),Vector3(6.67,.052,.05),"E7AF5B")
    var stall:=mesh_for(m,self,V.point(site))
    lettering(stall,Vector3(0,2.92,1.05),I.GROUP_NAME.to_upper(),.0097)
    var goods:=J.new()
    for s:float in [-1.,1.]:
        var base:=site+Vector2(s*1.91,.9)
        var pos:=V.point(base)
        add_slab(base,Vector2(1.94,.94),pos.y+1.)
        goods.box(pos+Vector3.UP*.39,Vector3(1.94,.8,.94),"906037")
        for j:int in 4:
            goods.box(pos+Vector3(0,.17+j*.193,.47),Vector3(1.95,.058,.034),"C49252")
        for j:int in 2:
            var crate:=pos+Vector3((j-.5)*.96,.88,0.)
            goods.box(crate,Vector3(.91,.24,.89),"C28D55")
            for k:int in 9:
                var a:=crate+Vector3((k%3-1)*.266,.113,(floorf(k/3.)-1.)*.26)
                var b:=a+Vector3(.03*sin(k),.15+.049*cos(k),0)
                goods.cone(a,b,.156,.125,str(["CF4531","8DA13A","DF8B2F","829144"][j+int(s>0)*2]),7)
                goods.rod(b,b+Vector3(.06,.086,.01),.031,"45643B",5)
    mesh_for(goods,self).name="Help yourself"
    # A couple of tea tables leave a clear strip between the counter
    # and the bus. Their collision matches the height of the tabletops.
    var cafe:=J.new()
    for s:float in [-1.,1.]:
        var foot:=I.BREW+Vector2(2.34*s,1.5)
        var a:=V.point(foot)
        cafe.rod(a-Vector3.UP*.08,a+Vector3.UP*.82,.085,"293D3A")
        cafe.rod(a+Vector3.UP*.81,a+Vector3.UP*.91,.69,"985632",12)
        add_slab(foot,Vector2(1.16,1.16),a.y+.93)
        for j:float in [-1.,1.]:
            var b:=a+Vector3(.29*j,.91,0)
            cafe.rod(b,b+Vector3.UP*.021,.172,"E6DFCA")
            cafe.cone(b,b+Vector3.UP*.172,.079,.11,"FDF0D4")
            cafe.rod(b+Vector3.UP*.172,b+Vector3.UP*.18,.084,"B3743D")
            var stool:=a+Vector3(.97*j,0,0)
            cafe.rod(stool,stool+Vector3.UP*.49,.082,"373F38")
            cafe.rod(stool+Vector3.UP*.49,stool+Vector3.UP*.54,.29,"A97354")
    mesh_for(cafe,self).name="Tea for two"
    fingerpost(Vector2(-191,-348),["←  LIBRARY    /    MARKET","MOOR END   •   BUS 6  →"])
    fingerpost(Vector2(-222,-379),["←  CLOCK MILL","CHAPEL   /   LID SWAP  →"])

func fingerpost(p:Vector2,words:Array[String])->void:
    var m:=J.new()
    m.rod(Vector3.DOWN*.17,Vector3.UP*3.13,.093,"233D34")
    for y:float in [2.73,2.19]:m.box(Vector3(0,y,0),Vector3(4.24,.5,.16),"25483F")
    var post:=mesh_for(m,self,V.point(p))
    for i:int in words.size():
        var h:=2.73-.54*i
        for face:float in [-1.,1.]:
            var node:=Node3D.new()
            post.add_child(node)
            node.rotation.y=PI if face<0. else 0.
            var line:=words[i]
            if face<0.:line=line.replace("←","~").replace("→","←").replace("~","→")
            lettering(node,Vector3(0,h,.095),line,.0069)

func green()->void:
    # Leave the middle and the mill jump's run-out open for play.
    var m:=J.new()
    for i:int in 5:
        var centre:=I.ORCHARD+Vector2.from_angle(i*1.28)*7.35
        var a:=V.point(centre)
        if i in [0,3]:
            m.box(a+Vector3.UP*.52,Vector3(2.85,.16,.76),"9C653E")
            for s:float in [-1.,1.]:
                m.box(a+Vector3(.92*s,.28,0),Vector3(.16,.56,.6),"325045")
                m.beam(a+Vector3(.92*s,.28,-.19),a+Vector3(.92*s,1.31,-.4),.14,"325045")
            m.box(a+Vector3(0,1.07,-.32),Vector3(2.85,.33,.11),"865B32")
            add_slab(centre,Vector2(2.85,.83),a.y+.63)
        else:
            m.cone(a,a+Vector3(.24,2.1,0),.35,.22,"5A4433")
            add_slab(centre,Vector2(.58,.58),a.y+2.27)
            for j:int in 5:
                var u:=j*2.4
                var b:=a+Vector3(sin(u)*1.39,2.73+.31*j,cos(u)*1.31)
                m.cone(a+Vector3(.15,1.23,0),b,.201,.07,"5A4433")
                var hue:String=["657843","798138","889348","687A39","879F51"][j]
                m.cone(b-Vector3.UP*.52,b+Vector3.UP*.66,1.53,.89,hue,8)
                m.cone(b+Vector3.UP*.66,b+Vector3.UP*1.16,.89,.056,hue,8)
                for k:int in 6:
                    var pos:=b+Vector3(sin(k*1.7),-.54,cos(k*1.7))*1.14
                    m.rod(pos,pos+Vector3.UP*.15,.115,"BC5630",6)
    mesh_for(m,self).name="Orchard green"
