extends Node3D
## A visit is a self-contained set. Coordinates are in metres around the
## landing meadow. Nothing here owns or modifies a player's farm ledger.
const J:=preload("res://render_3d/joinery.gd")
const Models:=preload("res://render_3d/orchard.gd")
var vegetation:=preload("res://render_3d/inspection_crops.gd").new()
const Lesson:=preload("res://sim/field_lesson.gd")
const ReturnVisit:=preload("res://sim/field_return.gd")
var lesson:Lesson
var trial:ReturnVisit
var original:Array[String]=[]
var assignment:=0
var mirror:=1.
var sites:Array[Vector3]=[]
var resident:Node3D
var walls:Array[AABB]=[]
var rng:=RandomNumberGenerator.new()
var land:=J.new()
var detail:=J.new()
var stream:MeshInstance3D
var centre_bug:MeshInstance3D
var turf:MeshInstance3D
var water_level:=0.
var florals:Dictionary[String,ArrayMesh]={}
var obstruction:=false
var trails:Array[PackedVector2Array]=[]
var tree_dots:=PackedVector2Array()
var heads:Array[Node3D]=[]
var tails:Array[Node3D]=[]

func attach(parent:Node3D,m:Mesh,pos:Vector3=Vector3.ZERO)->MeshInstance3D:
    var obj:=MeshInstance3D.new()
    obj.mesh=m
    obj.position=pos
    parent.add_child(obj)
    return obj

func model(id:String,x:float,z:float,scale_factor:float=1.,angle:float=0.,height:float=0.)->Node3D:
    if id in ["apple","rowan","fir","fell_ash"] and absf(x)<14.6 and absf(z)<12.6:tree_dots.append(Vector2(x,z))
    var item:=Models.obj(id)
    add_child(item)
    item.position=Vector3(x,height,z)
    if id=="sheep":
        heads.append(item.find_child("Head",true,false) as Node3D)
        tails.append(item.find_child("Tail",true,false) as Node3D)
    item.rotation.y=angle
    item.scale=Vector3.ONE*scale_factor
    return item

func prop(id:String,x:float,z:float,amount:float=1.,theta:float=0.)->MeshInstance3D:
    if not florals.has(id):
        var src:=load("res://render_3d/works/"+id+".gd") as GDScript
        var builder:J=src.new()
        florals[id]=builder.bake()
    var plant:=attach(self,florals[id],Vector3(x,0,z))
    plant.rotation.y=theta
    plant.scale=Vector3.ONE*amount
    return plant

func block(x:float,z:float,w:float,d:float,h:float)->void:
    walls.append(AABB(Vector3(x-w*.5,0,z-d*.5),Vector3(w,h,d)))

func clear_line(start:Vector3,end:Vector3)->bool:
    for solid:AABB in walls:
        if solid.has_point(end):continue
        if solid.intersects_segment(start,end)!=null:return false
    return true

func free_at(p:Vector2)->bool:
    if absf(p.x)>14.45 or absf(p.y)>12.42:return false
    for solid:AABB in walls:
        if absf(p.x-solid.get_center().x)<solid.size.x*.5+.27 and absf(p.y-solid.get_center().z)<solid.size.z*.5+.27:return false
    return true

func walk_step(p:Vector2,step:Vector2)->Vector2:
    # Resolve axes separately so a glancing contact slides along the wall.
    var end:=p
    if free_at(p+Vector2(step.x,0)):end.x+=step.x
    if free_at(end+Vector2(0,step.y)):end.y+=step.y
    obstruction=(end-p).length_squared()<step.length_squared()*.5
    return end

func ellipse(b:J,p:Vector3,rx:float,rz:float,colour:String,n:int=18)->void:
    for k:int in n:
        var a:=Vector2.from_angle(k*TAU/n)
        var c:=Vector2.from_angle((k+1)*TAU/n)
        b.tri(p,p+Vector3(a.x*rx,0,a.y*rz),p+Vector3(c.x*rx,0,c.y*rz),colour)

func marker(p:Vector3,word:String)->void:
    detail.box(p+Vector3.UP*.37,Vector3(.066,.75,.067),"835636")
    detail.box(p+Vector3.UP*.72,Vector3(1.12,.309,.065),"674530")
    detail.box(p+Vector3(0,.72,.036),Vector3(1.045,.248,.018),"2D5448")
    var signboard:=Label3D.new()
    add_child(signboard)
    signboard.position=p+Vector3(0,.72,.05)
    signboard.font=preload("res://art/DMSans.ttf")
    signboard.text=word
    signboard.font_size=44
    signboard.pixel_size=.0037
    signboard.modulate=Color("FFF1BF")
    signboard.outline_size=0
    signboard.visibility_range_end=20.

func near_sample(x:float,z:float)->bool:
    for p:Vector3 in lesson.spots:
        if absf(p.x-x)<1.86 and absf(p.z-z)<1.26:return true
    return false

func field_ground(full:bool)->void:
    # Keep the playable floor level and the skyline layered. Vegetation is
    # painted in batches, so a flower is never an individual scene node.
    var colours:Array[String]=["739345","799748","728B3F","829C49","889D47"]
    match lesson.region:
        1:colours=["DBAD79","D6A16B","CF9862","D79A64","DEA977"]
        2:colours=["BD934D","B99C54","C8A465","CAAC6B","B69957"]
        3:colours=["588638","688D41","788F43","7C9742","6C8538"]
    # Share colour at every corner so the floor has soft, continuous
    # streaks across tile edges. Fluctuation belongs to the field, not to
    # its tessellation. Keep the same number of seeded draws for scenery.
    var tones:=PackedColorArray()
    for shade:String in colours:tones.append(Color(shade).srgb_to_linear())
    var tints:=PackedColorArray()
    for j:int in 33:
        for i:int in 37:
            var jitter:=rng.randf_range(-1.,1.) if i<36 and j<32 else 0.
            var score:=1.96+1.17*sin(i*.51+j*.28)+.45*sin(j*.79-i*.13)+jitter*.84
            tints.append(tones[clampi(roundi(score),0,4)])
    land.st.set_normal(Vector3.UP)
    for j:int in 32:
        for i:int in 36:
            var start:=j*37+i
            for corner:int in [0,1,37,1,38,37]:
                var ix:=start+corner
                land.st.set_color(tints[ix])
                land.st.add_vertex(Vector3(ix%37-18,0,floori(ix/37.)-16))
    if assignment<=1:home_paths()
    horizon(full)

func home_paths()->void:
    trails.append(PackedVector2Array([Vector2(0.,-12.5),Vector2(0.,12.5)]))
    trails.append(PackedVector2Array([Vector2(-12.,-4.),Vector2(12.,-4.)]))
    for j:int in 16:
        var z:=-15.+j*2.
        ellipse(land,Vector3(.19*sin(j),.009+j*.0003,z),1.12,1.91,"BD9B68")
    for j:int in 13:
        ellipse(land,Vector3(-12.+2.*j,.012+j*.0003,-4.+.37*sin(j)),1.84,1.13,"B69260")
    for i:int in 460:
        var p:=Vector3(rng.randf_range(-14.,14.),.02,rng.randf_range(-13.,13.))
        if absf(p.x)<1.3 or absf(p.z+4.)<1.2:
            ellipse(land,p,rng.randf_range(.035,.163),rng.randf_range(.04,.127),"D1AF79" if i%2 else "9B7E54",6)
func horizon(full:bool)->void:
    var far:=J.new()
    var edges:Array[Vector3]=[]
    for j:int in 27:
        var last:=edges
        edges=[]
        for i:int in 105:
            var a:=TAU*i/104.
            var r:=14.+j*5.8
            var p:=Vector3(r*sin(a),0,r*cos(a))
            p.y=-.18+smoothstep(0.,85.,r-14.)*(14.+10.*sin(5.*a+j*.23)+6.*sin(10.*a-j*.33)+3.*sin(i*.38+j))
            if lesson.region==2:p.y*=.26
            edges.append(p)
            if j and i:
                var color:="74944D" if j<6 else ("647F50" if j<14 else "556D62")
                if j>10 and j<18 and i%14<6:color="899E59"
                match lesson.region:
                    1:color="D39C68" if j<8 else ("B76D49" if j<13 else "A36C55")
                    2:color="BA9855" if j<9 else "80774D"
                    3:color="547E40" if j<7 else ("426B4A" if j<14 else "3C604A")
                far.tri(last[i-1],last[i],edges[i],color)
                far.tri(edges[i],edges[i-1],last[i-1],color)
    attach(self,far.bake()).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var weeds:=J.new()
    for i:int in (8000 if full else 3200):
        var x:=rng.randf_range(-17.,17.)
        var z:=rng.randf_range(-15.,15.)
        if absf(x)<1.35 or absf(z+4.)<1.5:continue
        if lesson.region==1 and (i%8!=0 or absf(x)<11.):continue
        if lesson.region==2 and i%2==0:continue
        if assignment>1 and near_sample(x,z):continue
        if not assignment and Vector2((x-7.22)/1.83,(z-3.41)/.93).length_squared()<1.:continue
        var edge:=absf(x)>11. or absf(z)>10.
        var len:=rng.randf_range(.09,.39) if edge else rng.randf_range(.04,.156)
        var p:=Vector3(x,.002,z)
        var side:=Vector3.RIGHT.rotated(Vector3.UP,rng.randf()*TAU)*.026
        for j:int in 3:
            var dir:=side.rotated(Vector3.UP,j*2.11)
            var shade:="B2C756" if j==0 else "65853B"
            if lesson.region in [1,2]:shade="E1C376" if j==0 else "A78948"
            weeds.tri(p+dir,p-dir,p+Vector3.UP*len+dir*2.,shade)
        if edge and i%5==0:
            var q:=p+Vector3.UP*len
            weeds.cone(q,q+Vector3.UP*.055,.067,.041,"F8EBD2" if i%3 else "FFC558",5)
    turf=attach(self,weeds.bake())
    turf.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    attach(self,land.bake())

func perimeter(full:bool)->void:
    for side:float in [-1.,1.]:
        for j:int in 7:prop("wall",side*15.,(j-3)*3.86,1.,PI*.5)
        for j:int in 8:prop("wall",(j-3.5)*3.9,13.*side,1.)
    for i:int in (59 if full else 32):
        var a:=TAU*i/(59. if full else 32.)
        var r:=rng.randf_range(21.,49.)
        model("fell_ash",sin(a)*r,cos(a)*r,rng.randf_range(.61,1.38),rng.randf()*TAU)
    for i:int in 11:
        var a:=TAU*i/11.
        var r:=rng.randf_range(17.2,21.)
        model("fir" if i%3 else "rowan",sin(a)*r,cos(a)*r,rng.randf_range(.82,1.4),a)
    for j:int in 6:model("sheep",rng.randf_range(-9.,11.),rng.randf_range(16.,21.),.95,rng.randf()*TAU)
    for i:int in 3:
        var x:=(i-1)*29.+6.
        model("croft",x,-35.-i*6.,.9,.11*i,1.1)

func crop(id:String,p:Vector3,size_m:float,yaw:float,damage:float=0.)->void:
    vegetation.plant(id,p,size_m,yaw,damage)

func bed(x:float,z:float,id:String,ailing:bool=false)->void:
    var middle:=Vector3(x,.084,z)
    var beans:=id=="broad_bean"
    detail.box(middle,Vector3(3.26,.134,1.68),"63412F" if ailing and not assignment else "85593B")
    for side:float in [-1.,1.]:
        detail.box(middle+Vector3(side*1.62,.04,0),Vector3(.092,.229,1.76),"99693C")
        detail.box(middle+Vector3(0,.04,side*.84),Vector3(3.29,.228,.085),"B98C57")
        if beans:
            for zside:float in [-1.,1.]:
                var p:=middle+Vector3(side*1.49,0,zside*.66)
                detail.rod(p,p+Vector3.UP*1.49,.026,"B39455")
                var stop:=p+Vector3(-side*2.98,.75,0)
                detail.rod(p+Vector3.UP*.75,stop,.006,"EFD4A2",4)
    for i:int in 40:
        var p:=middle+Vector3(rng.randf_range(-1.52,1.52),.068,rng.randf_range(-.72,.72))
        detail.cone(p,p+Vector3.UP*.034,.069,.031,"AC784D" if i%2 else "503826",5)
    var n:=6 if beans else 5
    for j:int in 2:
        for i:int in n:
            var pos:=middle+Vector3((i-(n-1)*.5)*(.495 if beans else .603),.07,(j-.5)*.79)
            var height:=rng.randf_range(.84,1.)*(1.09 if beans else .52)
            var sick:=ailing and i in [1,2,3,4]
            if sick and not assignment:height*=.85 if trial else .62
            crop(id,pos,height,rng.randf()*TAU,(.36 if trial else .86) if sick and not assignment else 0.)
            if sick and assignment and (not trial or i in [2,3]):
                # A visibly curled shoot with clustered black aphids.
                var crown:=pos+Vector3(0,height*.91,0)
                detail.rod(crown-Vector3.UP*.13,crown+Vector3.UP*.085,.016,"53742B")
                detail.cone(crown+Vector3.UP*.086,crown+Vector3(.11,.025,.065),.054,.021,"6C9A3C")
                for k:int in (5 if trial else 11):
                    var a:=crown+Vector3(.029*sin(k*2.4),.013*k-.071,.029*cos(k*2.4))
                    detail.cone(a,a+Vector3.UP*.021,.016,.009,"24242D",7)
    if ailing and not assignment and not trial:
        ellipse(detail,middle+Vector3(0,.078,0),1.13,.28,"827557")
        ellipse(detail,middle+Vector3(0,.08,0),.99,.227,"7E9891")
    block(x,z,3.26,1.68,1.08 if beans else .51)

func watering(p:Vector3)->void:
    # An open stone trough makes the contrast with the flooded gateway visible.
    detail.box(p+Vector3.UP*.22,Vector3(2.5,.4,1.16),"69695B")
    for s:float in [-1.,1.]:
        detail.box(p+Vector3(s*1.22,.47,0),Vector3(.15,.45,1.34),"928975")
        detail.box(p+Vector3(0,.47,s*.62),Vector3(2.48,.45,.141),"ABA089")
    model("butt",p.x,p.z-1.13,1.12)
    detail.rod(p+Vector3(0,1.07,-1.02),p+Vector3(0,1.07,-.25),.042,"AD763A")
    var water:=J.new()
    water.box(Vector3.ZERO,Vector3(2.34,.08,1.11),"3F9D9D")
    water.rod(Vector3(0,0,-.25),Vector3(0,.51,-.25),.028,"8CE1DA")
    for i:int in 12:
        var q:=Vector3(rng.randf_range(-1.,1.),.042,rng.randf_range(-.43,.43))
        water.box(q,Vector3(.14,.003,.021),"A4E3D8")
    water_level=.547
    stream=attach(self,water.bake(),p+Vector3.UP*water_level)
    block(p.x,p.z-.38,2.6,2.13,.67)
    for s:float in [-1.,1.]:crop("reed",p+Vector3(s*1.52,0,-.57),1.17,s)

func garden_gate(x:float,z:float)->void:
    for side:float in [-1.,1.]:
        var p:=Vector3(x+side*1.67,0,z)
        detail.box(p+Vector3.UP*.75,Vector3(.18,1.5,.18),"775036")
        detail.box(p+Vector3.UP*1.42,Vector3(.23,.09,.23),"C59865")
        prop("wall",p.x+side*2.,z,.91)
        block(p.x+side*1.86,z,4.,.9,1.25)
    for i:int in 4:detail.box(Vector3(x,.33+i*.24,z),Vector3(3.2,.112,.092),"B58148")
    detail.beam(Vector3(x-1.58,.23,z+.064),Vector3(x+1.55,1.1,z+.064),.111,"A3754C")
    block(x,z,3.3,.21,1.16)
    if assignment:
        for i:int in 6:crop("rosemary",Vector3(x+.49*(i-2.5),0,z+.75),1.05,rng.randf()*TAU)
        var bug:=J.new()
        bug.cone(Vector3.ZERO,Vector3.UP*.056,.068,.042,"DC3C1E")
        bug.rod(Vector3(0,.025,.047),Vector3(0,.036,.089),.033,"1D2520")
        for s:float in [-1.,1.]:
            for j:int in 3:bug.rod(Vector3(s*.033,.041,(j-1)*.027),Vector3(.031*s,.061,(j-1)*.027),.012,"231812")
        centre_bug=attach(self,bug.bake(),Vector3(x,.83,z+.83))
    else:
        var q:=Vector3(x,.024,z+1.05)
        ellipse(detail,q,1.79,.9,"7B593E")
        if not trial:ellipse(detail,q+Vector3(.13,.006,.03),.87,.59,"70918A")
        for j:int in 12:
            var p:=q+Vector3(rng.randf_range(-1.27,1.24),.012,rng.randf_range(-.58,.81))
            if trial:continue
            for side:int in [-1,1]:
                ellipse(detail,p+Vector3(side*.042,0,0),.037,.091,"49392D",7)
        for j:int in 8:
            var p:=q.lerp(Vector3(-2.9,.024,1.19),j/8.)
            ellipse(detail,p,.29,.096,"795034")

func first_gardens(index:int,full:bool)->void:
    mirror=1. if not index else -1.
    rng.seed=65890+index*541
    perimeter(full)
    var m:=mirror
    model("home" if not index else "croft",5.*m,-9.57,.88,PI)
    block(5.*m,-9.57,7.75,6.,6.8)
    model("shed",-9.*m,-9.8,1.,PI)
    block(-9.*m,-9.8,4.8,3.94,3.7)
    model("logstore",-5.4*m,-9.1,.84,PI)
    block(-5.4*m,-9.1,1.35,1.83,2.29)
    model("full_crate",1.22*m,-5.65)
    model("full_crate",2.07*m,-5.76,.9,.18)
    block(1.64*m,-5.7,1.6,.6,.5)
    for q:Vector2 in [Vector2(-11,8),Vector2(12,7),Vector2(-12,-4),Vector2(11,-8)]:
        model("apple" if q.y>0 else "rowan",q.x*m,q.y,1.13)
        block(q.x*m,q.y,.73,.73,4.75)
    # The target point is above a specimen, just outside its occlusion box.
    var a:=Vector3(7.22*m,0,2.36)
    garden_gate(a.x,a.z)
    var b:=Vector3(sites[1].x,0,sites[1].z)
    watering(b)
    var c:=Vector3(sites[2].x,0,sites[2].z)
    var d:=Vector3(-3.12*m,0,1.34)
    bed(c.x,c.z,"broad_bean")
    bed(d.x,d.z,"broad_bean",true)
    bed(-3.12*m,-1.84,"lettuce" if not index else "winter_cabbage")
    bed(-8.7*m,1.34,"winter_cabbage" if not index else "carrot")
    bed(-8.7*m,5.24,"carrot" if not index else "lettuce")
    if index:
        model("apple",-5.5,-1.9,1.12)
        block(-5.5,-1.9,.74,.74,3.7)
        for j:int in 6:crop("rosemary",Vector3(-2.5-.31*j,0,.55),1.3,j*.48)
    else:bed(9.5,-1.76,"carrot")
    marker(d+Vector3(-1.38*m,0,1.02),"B E A N S")
    marker(c+Vector3(1.36*m,0,1.01),"B E A N S")
    for j:int in 2:
        var x:=(-8.76 if not j else 9.06)*m
        for i:int in 7:crop("blackcurrant",Vector3(x+(i-3)*.88,0,10.84),1.03,i*.71)
    var flowers:Array[String]=["comfrey_b14","rosemary","dandelion","white_clover"]
    for j:int in (72 if full else 33):
        var x:=rng.randf_range(-13.6,13.6)
        var z:=rng.randf_range(-11.8,12.)
        if j%3==0:z=11.95
        else:x=(13.2+rng.randf_range(-.8,.8))*(1 if j%2 else -1)
        crop(flowers[j%4],Vector3(x,0,z),rng.randf_range(.47,1.05),rng.randf()*TAU)
    for j:int in 15:
        var p:=Vector3(6.64*m+.32*j,0,5.74+.55*sin(j*.47))
        crop("comfrey_b14" if j%3 else "rosemary",p,rng.randf_range(.42,1.05),j*.82)

func idle_site(t:float,p:Vector2)->void:
    # This flock has no simulation clock or pathfinding. In the pens the
    # livestock crop in place and sometimes raise their heads to listen.
    for i:int in heads.size():
        var phase:=t*(.95+.061*(i%5))+i*2.37
        var bite:=smoothstep(-.73,.22,sin(phase*.82))
        heads[i].rotation=Vector3(.06-bite*(1.47+.073*sin(phase*6.)),.28*sin(phase*1.18),.045*sin(phase*3.))
        tails[i].rotation.z=.55*sin(phase*8.)*smoothstep(.65,.91,sin(phase*1.51))
    if stream:stream.position.y=water_level+sin(t*2.74)*.008
    var offset:=p-Vector2(resident.position.x,resident.position.z)
    resident.rotation.y=atan2(offset.x,offset.y)
    resident.rotation.z=.047*sin(t*1.83)
    resident.position.y=1.075+.012*cos(t*3.)
    if centre_bug:
        centre_bug.position.x=sites[0].x+.26*sin(t*1.6)
        centre_bug.position.y=.83+.047*cos(t*3.2)
