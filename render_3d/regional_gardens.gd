extends "res://render_3d/inspection_garden.gd"
## The archive holds specimens, never twelve simultaneous worlds. Build one
## yard from the selected lesson and batch its decorative details together.
var eyelids:MeshInstance3D
var streamers:Array[MeshInstance3D]=[]
var ends:Array[MeshInstance3D]=[]
var trickles:Array[MeshInstance3D]=[]
var tick_water:Array[MeshInstance3D]=[]
var owl_point:=Vector3.ZERO
const TUTOR:=4
const Landmark:=preload("res://render_3d/inspection_landmarks.gd")

func build_site(index:int,full:bool)->void:
    assignment=index
    lesson=Lesson.new(index)
    if trial:
        original.assign(lesson.notes)
        trial.apply(lesson)
    sites.assign(lesson.spots)
    rng.seed=5047+index*617
    field_ground(full)
    if index<2:first_gardens(index,full)
    else:
        if lesson.region==0:perimeter(full)
        else:surround(full)
        layout()
        for i:int in 4:specimen(i)
    Landmark.yard(detail,lesson.region,assignment)
    preload("res://render_3d/field_signs.gd").new().make(detail,lesson,trial!=null)
    if trial:apply_trial()
    vegetation.build(self,full)
    var p:=Vector3(lesson.perch.x,0,lesson.perch.y)
    owl_point=p+Vector3.UP*1.71
    detail.cone(p,p+Vector3.UP*1.04,.27,.23,"79523C")
    detail.box(p+Vector3.UP*1.02,Vector3(1.05,.095,.83),"AE7543")
    detail.box(p+Vector3.UP*.96,Vector3(.95,.046,.73),"EAC478")
    block(p.x,p.z,.82,.72,1.09)
    resident=prop("owl",p.x,p.z,1.13)
    resident.position.y=1.075
    # The brass crest belongs on the lectern, below the speaker's face
    # from any approach. The knitted cravat turns with Lint, not the desk.
    detail.box(p+Vector3.UP*.84,Vector3(.81,.25,.755),"174638")
    for s:float in [-1.,1.]:
        for sign_x:float in [-1.,1.]:
            detail.rod(p+Vector3(sign_x*.09,.84,s*.38),p+Vector3(sign_x*.09,.84,s*.395),.073,"FFCD6E",12)
            detail.rod(p+Vector3(sign_x*.09,.84,s*.395),p+Vector3(sign_x*.09,.84,s*.405),.045,"204C43",10)
    var scarf:=J.new()
    scarf.cone(Vector3(0,.545,.01),Vector3(.012,.706,.03),.173,.154,"AD784B",12)
    scarf.cone(Vector3(0,.581,.01),Vector3(.012,.63,.03),.183,.18,"17534B",12)
    for s:float in [-1.,1.]:
        scarf.cone(Vector3(.008,.603,.183),Vector3(.008+.097*s,.606,.173),.022,.049,"236754",6)
    scarf.rod(Vector3(.008,.605,.166),Vector3(.008,.605,.21),.027,"EBAC43")
    attach(resident,scarf.bake())
    var lids:=J.new()
    for s:float in [-1.,1.]:
        var eye_base:=Vector3(.005+s*.09,0,.236)
        lids.rod(eye_base,eye_base+Vector3.BACK*.017,.064,"B88653",10)
        lids.beam(eye_base+Vector3(-.052,0,.021),eye_base+Vector3(.052,0,.021),.009,"4B3328")
    eyelids=attach(resident,lids.bake(),Vector3(0,.765,0))
    eyelids.visible=false
    attach(self,detail.bake())
    idle_site(0.,Vector2(0,10))

func idle_site(t:float,p:Vector2)->void:
    super.idle_site(t,p)
    eyelids.visible=fposmod(t,4.28)<.105
    # The edge still moves strongly after the centre is sheltered. Give
    # every ribbon its own pivot, with a small lag between cloth and tip.
    for i:int in streamers.size():
        var weak:=trial!=null and i<3
        var phase:=t*(2.8 if weak else 8.6)+.6*i
        var gust:=.7+.3*cos(t*1.72)
        streamers[i].rotation.y=sin(phase)*gust*(.086 if weak else .26)
        streamers[i].rotation.z=(-.76 if weak else -.07)+.083*cos(phase)*gust
        ends[i].rotation.z=(-.58 if weak else -.05)+sin(phase-.81)*(.09 if weak else .36)
        ends[i].rotation.y=cos(phase-.62)*(.083 if weak else .37)
    for i:int in trickles.size():
        var travel:=fposmod(.69*t+.2*i,1.)
        trickles[i].position=Vector3(-3.7+.16*sin(i*4.),.218-.155*travel,-2.17-travel*1.42)
    for i:int in tick_water.size():
        tick_water[i].position.x=-11.+fposmod(t*1.55+i*.94,14.5 if trial else 7.6)

func species(id:String,x:float,z:float,h:float,solid:bool=false)->MeshInstance3D:
    if h>=2.4 and absf(x)<14.6 and absf(z)<12.6:tree_dots.append(Vector2(x,z))
    var plant:=prop("flora_"+id,x,z,1.,rng.randf()*TAU)
    var box:=plant.mesh.get_aabb()
    var k:=h/box.size.y
    plant.scale=Vector3.ONE*k
    plant.position.y=-box.position.y*k
    if id=="mallee" and h>=2.7:Landmark.crown(detail,Vector3(x,0,z),h)
    if solid:block(x,z,.52,.52,h*.79)
    return plant

func line_fence(a:Vector3,b:Vector3,h:float=1.07,screen:bool=false)->void:
    var n:=ceili(a.distance_to(b)/2.)
    for i:int in n+1:
        var p:=a.lerp(b,i/float(n))
        detail.rod(p,p+Vector3.UP*(h+.1),.076,"774932")
    for j:int in (7 if screen else 3):
        var y:=h*(j+1)/(7. if screen else 3.)
        detail.beam(a+Vector3.UP*y,b+Vector3.UP*y,.089 if screen else .058,"A97843")
    var c:=(a+b)*.5
    block(c.x,c.z,absf(a.x-b.x)+.15,absf(a.z-b.z)+.15,h)

func surround(full:bool)->void:
    var bio:=lesson.region
    var n:=(38 if full else 18) if bio!=3 else (78 if full else 42)
    for i:int in n:
        var a:=TAU*i/n
        var r:=rng.randf_range(18.,39.)
        var v:=Vector2(r*sin(a),r*cos(a))
        if bio==2 and ((v.y< -13. and absf(v.x)<13.) or (v.x< -13. and v.y< -10.) or (v.x>15. and absf(v.y+5)<3.)):continue
        if bio==3 and v.y< -13. and absf(v.x)<5.:continue
        if bio==1 and v.y< -12. and v.y> -19. and absf(v.x)<14.:continue
        var id:="date_palm" if bio==1 else ("mallee" if bio==2 else ("inga" if i%3 else "banana"))
        species(id,r*sin(a),r*cos(a),rng.randf_range(4.2,9.2) if bio!=2 else rng.randf_range(2.7,5.4))
    for s:float in [-1.,1.]:
        if bio==1:
            detail.box(Vector3(15*s,.44,0),Vector3(.54,.91,26.6),"BC7247")
            detail.box(Vector3(0,.44,13*s),Vector3(30.,.91,.56),"D49260")
            for j:int in 7:
                var p:=Vector3(15*s,.61,j*4.-12.)
                detail.box(p,Vector3(.78,1.25,.88),"A75F3A")
                detail.box(p+Vector3.UP*.64,Vector3(.84,.12,.95),"EFB77A")
        else:
            line_fence(Vector3(s*15,0,-13),Vector3(s*15,0,13))
            line_fence(Vector3(-15,0,s*13),Vector3(15,0,s*13))
        for i:int in 5:
            var z:=-9.+4.8*i
            if bio==1:species("date_palm",s*13.45,z,5.+i%2,true)
            elif bio==2:species("saltbush" if i%2 else "mallee",s*13.67,z,1.34 if i%2 else 3.7,true)
            else:
                species("banana" if i%2 else "inga",s*13.25,z,4.5+i*.63,true)
                species("bamboo",s*12.5,z-.97,3.5)
    if bio==1:
        for i:int in 4:
            var p:=Vector3(-11.+7*i,0,-15.8)
            var h:=3.5+i%3
            detail.box(p+Vector3.UP*h*.5,Vector3(5.7,h,4.),"B66543" if i%2 else "CA8252")
            detail.box(p+Vector3.UP*h,Vector3(5.85,.24,4.15),"F1B379")
            for side:float in [-1.,1.]:
                detail.box(p+Vector3(1.65*side,2.33,2.02),Vector3(.63,.95,.07),"35443A")
            detail.box(p+Vector3(0,1,2.04),Vector3(1.14,2.,.09),"27616A")
            for k:int in 6:detail.box(p+Vector3(k-.5*5,h+.23,1.86),Vector3(.57,.4,.5),"C6774A")
    elif bio==2:
        prop("windmill",-11,-16,2.8)
        for i:int in 8:
            var x:=1.+(i%4)*3.76+rng.randf_range(-.34,.34)
            var z:=(-19.88 if i<4 else -14.32)+rng.randf_range(-.29,.29)
            model("sheep",x,z,.88,TAU*rng.randf())
    else:
        for i:int in 12:
            if i in [4,5,6]:continue # Break in the grove overlooking the drying yard.
            species("inga" if i%2 else "banana",i*2.3-12.,-11.4,4.2+rng.randf()*3.,true)
            species("cassava",i*2.3-12.,-10.,1.7)

func path(a:Vector3,b:Vector3,w:float,tone:String)->void:
    trails.append(PackedVector2Array([Vector2(a.x,a.z),Vector2(b.x,b.z)]))
    var n:=ceili(a.distance_to(b)*1.4)
    for i:int in n+1:
        var c:=a.lerp(b,i/float(n))+Vector3.UP*(.016+i*.00023)
        ellipse(detail,c,w*rng.randf_range(.93,1.06),w,tone,12)

func layout()->void:
    var road:="BD9260"
    if lesson.region==1:road="EDC08B"
    elif lesson.region==3:road="A3613E"
    var centre:=Vector3(0,0,7)
    var p:=Vector3(lesson.perch.x,0,lesson.perch.y)
    match assignment:
        2:
            path(centre,Vector3(0,0,2),1.1,road)
            path(Vector3(-9,0,2),Vector3(9,0,2),1.,road)
            path(Vector3(-6,0,2),p,.82,road)
            model("shed",8,-8,1.,PI)
            block(8,-8,4.9,4.,4.)
            for i:int in 4:
                model("apple",-11.5,-8.+i*4.,.81)
                bed(-5.+3.48*i,-3.7,"winter_cabbage" if i%2 else "carrot")
        3:
            path(centre,Vector3(-10,0,0),.97,road)
            path(Vector3(-10,0,0),Vector3(8,0,0),.84,road)
            path(Vector3(8,0,0),p,.84,road)
            channel()
            for i:int in 5:
                var x:=-9.6+i*4.
                species("date_palm",x,-8.7,5.8,true)
                stand("alfalfa",Vector3(x,0,-6),.89)
        4:
            path(centre,p,1.13,road)
            for i:int in 12:
                var a:=i*TAU/12.
                if i in [0,6,8]:continue
                species("fig",10.9*sin(a),9.*cos(a),3.3,true)
            for side:float in [-1.,1.]:
                for i:int in 3:species("date_palm",side*(3.+3*i),-8.,5.6,true)
                stand("alfalfa",Vector3(side*5.,0,-4.),1.08)
        5:
            path(centre,Vector3(0,0,1.5),.88,road)
            path(Vector3(-8,0,1.5),Vector3(7,0,1.5),.77,road)
            for i:int in 4:
                var z:=-9.+i*3.
                for x:float in [-8.7,-3.5]:species("date_palm",x,z,6.1,true)
                species("pomegranate",9.,z,2.5,true)
            stand("barley",Vector3(5.6,0,-6.),1.2)
        6:
            path(centre,p,.91,road)
            for i:int in 45:
                var z:=-10.+i*.47
                var q:=Vector3(-8.5+.92*sin(z*.84),.031+i*.00021,z)
                ellipse(detail,q,1.6,.69,"D6C5A1")
                ellipse(detail,q+Vector3(.33,.0001,0),.5,.4,"EDE6CB")
            for i:int in 5:species("mallee",-2.+3.*i,-9.5,3.64,true)
        7:
            path(centre,Vector3(1,0,-6.2),1.,road)
            path(Vector3(1,0,-6.2),p,.86,road)
            for x:float in [-8.3,5.]:
                line_fence(Vector3(x,0,-10),Vector3(x,0,-4),1.8,true)
                line_fence(Vector3(x,0,.4),Vector3(x,0,3.7),1.8,true)
            line_fence(Vector3(5,0,-4),Vector3(5,0,.4),1.8,true)
            for j:int in 4:species("mallee",10.,j*3.-8,2.,true)
        8:
            path(centre,p,1.06,road)
            for s:float in [-1.,1.]:
                var x:=s*5.9
                line_fence(Vector3(x,0,-10),Vector3(x,0,-2))
                line_fence(Vector3(x,0,1.5),Vector3(x,0,3))
                line_fence(Vector3(x,0,1.5),Vector3(s*12,0,1.5))
            for i:int in 4:
                var x:=9.+1.6*sin(i*2.)
                if not trial:model("sheep",x,-6.-i,.87,i*1.52)
            for i:int in 9:species("alfalfa",-11.+i%3,-7.+floorf(i/3.),.84)
        9:
            path(centre,Vector3(-2,0,-4.),.9,road)
            path(Vector3(-2,0,-4),p,.85,road)
            for i:int in 8:
                var angle:=PI*(.06+i*.134)
                species("banana",-4.4+3.45*cos(angle),1.1-3.25*sin(angle),4.65,true)
            for j:int in 4:nursery_cacao(Vector3(9.,0.,-8.+j*2.2),false)
        10:
            path(Vector3(-6,0,-8),Vector3(-1,0,2),1.25,"B5643D")
            path(centre,p,.82,road)
            for i:int in 19:
                var a:=Vector3(-5.7,.06,-7).lerp(Vector3(-1,.06,1.9),i/19.)
                for s:float in [-1.,1.]:
                    var q:=a+Vector3(s*.47,.0002*i,0)
                    detail.rod(q,q+Vector3(.24,0,.47),.028 if trial else .059,"97513B" if trial else "673B2C")
            for j:int in 6:stand("cassava",Vector3(2.2+(j%3)*3.8,0,-8.7+floorf(j/3.)*12.),1.18)
        11:
            path(centre,p,1.,road)
            path(Vector3(-9,0,-1),Vector3(9,0,-1),.73,road)
            for s:float in [-1.,1.]:
                for i:int in 4:
                    species("inga",s*7.,-8.+i*4.2,5.75,true)
                    species("cacao",s*10.7,-7.+i*4.2,1.72,true)

func channel()->void:
    detail.box(Vector3(-3.6,.07,-2),Vector3(15.4,.15,1.06),"8C5438")
    detail.box(Vector3(-7.55,.176,-2),Vector3(7.55,.09,.89),"4AA6A7")
    for s:float in [-1.,1.]:
        for j:int in 24:
            if not trial and s<0 and j in [11,12]:continue
            detail.box(Vector3(-11.+j*.66,.15,-2.+s*.54),Vector3(.644,.3,.17),"C48455")
    if trial:
        detail.box(Vector3(-.1,.176,-2),Vector3(7.46,.09,.89),"4AA6A7")
        ellipse(detail,Vector3(-3.7,.037,-3.65),1.71,1.06,"A5754B")
        ellipse(detail,Vector3(3.6,.25,-2.),1.49,.91,"389EA3")
    else:
        ellipse(detail,Vector3(-3.7,.037,-3.65),1.71,1.06,"568E85")
        detail.box(Vector3(-3.7,.11,-2.91),Vector3(.81,.15,1.8),"51999B")
    var sparkle:=J.new()
    sparkle.box(Vector3.ZERO,Vector3(.32,.02,.067),"B5F3D6")
    if not trial:
        var foam:=J.new()
        foam.box(Vector3.ZERO,Vector3(.042,.02,.15),"CCF1DF")
        for j:int in 5:trickles.append(attach(self,foam.bake()))
    for j:int in (16 if trial else 8):tick_water.append(attach(self,sparkle.bake(),Vector3(0,.23,-2.+.26*sin(j*2.))))

func stand(id:String,p:Vector3,h:float)->void:
    ellipse(detail,p+Vector3.UP*.044,1.49,1.05,"8D5334")
    for j:int in 12:
        var q:=p+Vector3((j%4-1.5)*.6,0,(floorf(j/4.)-1)*.54)
        species(id,q.x,q.z,rng.randf_range(.81,1.1)*h)
    block(p.x,p.z,2.58,1.52,h*.86)

func specimen(i:int)->void:
    var pos:=sites[i]
    var p:=Vector3(pos.x,0,pos.z)
    var form:=lesson.forms[i]
    # Independent streams per sample keep unrelated specimens identical
    # even when a treatment adds plants or removes a whole dry bed.
    rng.seed=48237+assignment*47+i*5843
    if trial and form=="dryrun":return
    match form:
        "trough":watering(p)
        "wood","compost":
            for s:float in [-1.,1.]:
                for j:int in 4:
                    detail.box(p+Vector3(s*1.22,.12+.24*j,0),Vector3(.12,.215,1.55),"875338")
                    detail.box(p+Vector3(0,.12+.24*j,-.78),Vector3(2.51,.215,.11),"B98652")
            detail.cone(p,p+Vector3.UP*.79,1.11,.46,"8F653A" if form=="wood" else "51382B")
            for j:int in 100:
                var q:=p+Vector3(rng.randf_range(-.86,.86),0,rng.randf_range(-.6,.64))
                q.y=.87-(q-p).length()*.37+rng.randf_range(-.11,.07)
                if form=="wood" and (not trial or q.x<p.x):detail.rod(q-Vector3.RIGHT*.21,q+Vector3(.2,rng.randf_range(-.1,.1),.13),.029,"DEB670" if j%2 else "BD8741")
                else:detail.cone(q,q+Vector3.UP*.073,.1,.045,"573E2D" if j%4 else "8D6541")
            block(p.x,p.z,2.46,1.6,.99)
        "greens","bundles":
            detail.box(p+Vector3.UP*.22,Vector3(2.27,.37,1.25),"845237")
            for j:int in 5:
                var q:=p+Vector3(0,.49+j*.076,rng.randf_range(-.49,.49))
                detail.rod(q-Vector3.RIGHT*.86,q+Vector3.RIGHT*.86,.11,"87542B")
                for k:int in (9 if trial and form=="bundles" else 22):
                    var r:=q+Vector3(rng.randf_range(-.95,.95),.036,rng.randf_range(-.17,.17))
                    detail.cone(r,r+Vector3(.09,.13,.05),.105,.028,"5F8C37" if form=="greens" else "BD862F")
            block(p.x,p.z,2.26,1.3,.8)
        "inlet":
            if assignment!=3:
                detail.box(p+Vector3.UP*.227,Vector3(2.6,.42,1.7),"BA7A46")
                detail.box(p+Vector3.UP*.45,Vector3(2.45,.05,1.54),"379B9B")
                block(p.x,p.z,2.62,1.7,.48)
            detail.rod(p+Vector3(.64,0,-.35),p+Vector3(.64,1.04,-.35),.056,"67422B")
            for j:int in 7:detail.box(p+Vector3(.64,.24+j*.113,-.31),Vector3(.17,.04,.061),"FADD95")
        "breach":pass # The break is part of the continuous channel.
        "dryrun","bare","mulched","swept","litter","salt","barepen","silt","rill":
            var covered:=form in ["mulched","litter"]
            var salt:=form=="salt"
            var area:=.56 if form=="silt" and trial else 1.
            ellipse(detail,p+Vector3.UP*.052,1.72*area,1.07*area,"604331" if covered else ("D7C6A5" if salt else "AA6341"))
            for j:int in 100:
                var v:=Vector2.from_angle(rng.randf()*TAU)*sqrt(rng.randf())*area
                var q:=p+Vector3(v.x*1.62,.062+rng.randf()*.028,v.y)
                if covered:
                    var col:="E6B966" if form=="mulched" else ("89532A" if j%2 else "C88436")
                    detail.rod(q,q+Vector3(.16*sin(j*3.7),.022,.17*cos(j*.75)),.031 if form=="mulched" else .06,col,4)
                elif salt:detail.cone(q,q+Vector3.UP*.038,.118,.074,"F4E9C8",5)
                elif j%3==0:detail.cone(q,q+Vector3.UP*.042,.079,.037,"86412B",5)
            if form=="barepen":
                # Cropped tufts are short and sparse where traffic is high.
                for j:int in 28:
                    var tip:=p+Vector3(1.48*cos(j*4.3),.073,.9*sin(j*1.15))
                    for k:int in 5:
                        var end:=tip+Vector3(.07*cos(k),.098+.036*sin(j*k),.08*sin(k))
                        detail.cone(tip,end,.017,.002,"A4A03E",4)
            if form in ["bare","mulched","dryrun"]:
                for j:int in 12:
                    var q:=p+Vector3((j%4-1.5)*.58,.073,(floorf(j/4.)-1)*.51)
                    crop("lettuce",q,.37 if covered else .19,j*.75,.49 if not covered else 0.)
        "barley","thin","grass":stand("alfalfa" if form=="grass" else "barley",p,.68 if form!="barley" else 1.24)
        "bent","protected":
            for j:int in 3:
                var x:=p.x+j-1.
                var f:=species("mallee",x,p.z,1.61,true)
                if form=="bent":f.rotation=Vector3(0,0,-.35 if trial and j==1 else -.58)
        "streamer":
            detail.rod(p,p+Vector3.UP*2.1,.053,"795736")
            for j:int in 3:streamer(p+Vector3.UP*(.82+.62*j),.66 if trial else .93)
            block(p.x,p.z,.21,.21,1.94)
        "gauge":
            detail.rod(p,p+Vector3.UP*1.34,.13,"BBD0C9")
            detail.box(p+Vector3.UP*1.12,Vector3(.67,.47,.21),"1A5358")
            for j:int in 5:detail.box(p+Vector3((j-2)*.1,1.06+j*.023,.124),Vector3(.066,.085+.055*j,.055),"E0CF65" if j<3 else "FF7547")
            detail.rod(p+Vector3.UP*1.34,p+Vector3.UP*1.4,.18,"465762")
            block(p.x,p.z,.33,.33,1.34)
        "hay":
            prop("hay",p.x,p.z,.62)
            block(p.x,p.z,2.56,1.86,1.09)
        "cacao","scorched":
            nursery_cacao(p,form=="scorched")
        _:
            var h:=3.22
            if form=="date_palm":h=5.65
            if form in ["saltbush","cassava"]:h=1.49
            species(form,p.x,p.z,h,true)

# The grower has tried a change since the original visit. Apply the visible
# delta after the original scene has been laid out. Keep the planting and
# scanning points in place so players recognise their way around the plot.
func apply_trial()->void:
    rng.seed=87341+assignment*153
    var a:=sites[lesson.pair.x]
    var b:=sites[lesson.pair.y]
    a.y=0.
    b.y=0.
    match lesson.key:
        "hoof":
            path(a,a+Vector3(4.5,0,3.5),.52,"C09B6B")
            for j:int in 11:
                var p:=a+Vector3(j*.42,.04,j*.31)
                ellipse(detail,p,.24,.17,"D9B67A")
                ellipse(detail,p+Vector3(0,.001,.27),.21,.17,"BFA36D")
        "hunters":
            var larva:=J.new()
            for j:int in 8:
                var r:=.026+.015*sin(j*PI/8.)
                var node:=Vector3(j*.041-.16,.014*sin(j*.86),0)
                larva.rod(node,node+Vector3(.031,.006,0),r,"C85D23" if j in [2,5] else "333337")
                for s:float in [-1.,1.]:larva.rod(node,node+Vector3(.007,-.036,.047*s),.006,"181A23")
            attach(self,larva.bake(),b+Vector3(-.2,.75,-.03))
        "heap":
            detail.box(a+Vector3(0,.48,.02),Vector3(.041,1.,1.59),"AC8258")
            for j:int in 49:
                var p:=a+Vector3(rng.randf_range(.06,.83),rng.randf_range(.6,.89),rng.randf_range(-.61,.61))
                detail.cone(p,p+Vector3.UP*.076,.12,.09,"58412A" if j%6 else "788840")
        "turn":
            for i:int in 6:
                var p:=a+Vector3(i*.28-.69,.23,-.54)
                detail.box(p,Vector3(.268,.19,.24),"EDC88D")
        "mulch","return":
            var p:=a if lesson.key=="mulch" else b
            detail.box(p+Vector3.UP*.078,Vector3(.038,.19,2.),"D9B283")
            for j:int in 143:
                var q:=Vector2.from_angle(rng.randf_range(-PI*.5,PI*.5))*sqrt(rng.randf())
                var base:=p+Vector3(q.x*1.39,.101+rng.randf()*.031,q.y*.9)
                var delta:=Vector3(.15*cos(j),.025,.16*sin(j))
                if lesson.key=="mulch":detail.rod(base,base+delta,.022,"EDC17C" if j%2 else "D59748",4)
                else:detail.cone(base,base+delta,.072,.009,"975129" if j%2 else "CB8A3D",5)
        "layers":
            for i:int in 2:
                var p:=a if not i else b
                for j:int in (14 if not i else 5):
                    var q:=p+Vector3(rng.randf_range(-1.27,1.27),.12,rng.randf_range(-.67,.67))
                    var top:=q+Vector3(.08,rng.randf_range(1.03,1.34) if not i else .87,.07)
                    detail.rod(q,top,.015,"977339")
                    detail.cone(top,top+Vector3(.055,.19,0),.044,.02,"EEBB52")
        "salt":
            for j:int in 6:species("saltbush",a.x+.56*sin(j),a.z+j*.63-1.46,.63+.18*sin(j*1.2))
        "gust":
            line_fence(Vector3(a.x,0,-4.),Vector3(a.x,0,-1.),1.6,true)
            var end:=Vector3(a.x,1.55,-1.01)
            detail.rod(end-Vector3.UP*1.55,end+Vector3.UP*.18,.058,"845833")
            streamer(end,1.)
        "rest":
            for j:int in 57:
                var pt:=a+Vector3(rng.randf_range(-1.4,1.79),0,rng.randf_range(-1.3,1.31))
                for k:int in 5:
                    var offset:=Vector3(.126*cos(k*2.5),rng.randf_range(.18,.69),.126*sin(k*2.5))
                    detail.cone(pt,pt+offset,.037,.003,"86A23D" if j%3 else "6E913C",4)
            ellipse(detail,Vector3(6.19,.048,-.47),1.06,.85,"92653B")
        "nurse":
            species("banana",b.x-.91,b.z-.67,3.62,true)
            species("banana",b.x+.42,b.z-1.75,4.08,true)
        "rill":
            for j:int in 12:
                var p:=a.lerp(b,.48)+Vector3(.45,0,-.24)*(j-5.5)
                species("cassava",p.x,p.z,.75+.14*sin(j))
            for j:int in 22:
                var p:=a.lerp(b,j/22.)+Vector3(-1.84,.06,0)
                ellipse(detail,p,.45,.5,"C68557")
    for i:int in 2:
        var p:=a if not i else b
        # Two brass flags let visitors find the same samples. They never
        # count as evidence and are small enough to step around.
        var q:=p+Vector3(-.79 if not i else .79,0.,.55)
        var height:=clampf(sites[lesson.pair[i]].y+.41,.89,1.52)
        detail.rod(q,q+Vector3.UP*height,.029,"A6763C")
        detail.rod(q+Vector3.UP*height,q+Vector3.UP*(height+.07),.059,"F9C16E")
        var tip:=q+Vector3.UP*(height-.04)
        detail.tri(tip,tip+Vector3(0,-.27,0),tip+Vector3(.42,-.09,.08),"FFC456" if i==0 else "5DD1C0")

func streamer(p:Vector3,length:float)->void:
    var ribbon:=J.new()
    ribbon.box(Vector3(length*.5,0,0),Vector3(length,.157,.03),"DB4C21")
    var hinge:=attach(self,ribbon.bake(),p)
    var edge:=J.new()
    edge.box(Vector3(.168,0,0),Vector3(.34,.154,.03),"FE973F")
    edge.tri(Vector3(.338,.077,0),Vector3(.56,0,.012),Vector3(.338,-.077,0),"FFDC82")
    streamers.append(hinge)
    ends.append(attach(hinge,edge.bake(),Vector3.RIGHT*length))

func nursery_cacao(p:Vector3,exposed:bool)->void:
    # A young seedling has a slender leader and no pods. Bend the blade
    # along a midrib. On the return visit an old scorched edge can remain
    # while the next flush stands upright in its new patch of shade.
    var wilt:=exposed and trial==null
    var height:=1.21 if not trial else 1.32
    detail.cone(p,p+Vector3.UP*height,.023,.009,"795334")
    var phase:=sin(p.x*1.77+p.z)
    for j:int in (14 if trial else 12):
        var angle:=phase+j*2.398
        var dir:=Vector3(sin(angle),0,cos(angle))
        var side:=dir.cross(Vector3.UP)
        var dry:=exposed and (j<=1 if trial else j%3!=0)
        var young:=j>=12
        var length:=.29+.06*sin(j*1.72)
        if young:length*=.78
        var start:=p+Vector3.UP*(.31+j*.076)
        var joint:=start+dir*.069+Vector3.UP*(.043 if not wilt else .017)
        detail.rod(start,joint,.006,"749746",4)
        var tint:="9A9D39" if dry else ("8DA749" if young else "31733D")
        var last:=joint
        var edge:=Vector3.ZERO
        for k:int in range(1,8):
            var fraction:=k/7.
            var reach:=fraction*(.62 if wilt else 1.)
            var rise:=(.55 if young else .2)*fraction-(1.21 if wilt else .53)*fraction*fraction
            var mid:=joint+length*(dir*reach+Vector3.UP*rise)
            var wing:=(side*.075+Vector3.UP*.011)*sin(PI*fraction)*(.59 if wilt else 1.)
            for s:float in [1.,-1.]:
                var a:=last+edge*s
                var b:=mid+wing*s
                var paint:=tint if s>0. else ("AEAF53" if dry else ("A8B653" if young else "568645"))
                var from:=last+edge*s*.74 if dry else a
                var to:=mid+wing*s*.74 if dry else b
                detail.tri(last,from,to,paint)
                detail.tri(last,to,mid,paint)
                if dry:
                    detail.tri(a,b,to,"9A5229")
                    detail.tri(a,from,to,"88402A")
            detail.rod(last,mid,.0027,"B6BA55",3)
            edge=wing
            last=mid
    block(p.x,p.z,.43,.43,height*.8)
