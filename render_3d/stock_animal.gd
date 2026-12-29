extends Node3D
## Body, articulated neck, tail, wings and simple alternating footfall.
## Species templates are shared by the pair in each field.
const P:=preload("res://sim/pasture.gd")
const J:=preload("res://render_3d/joinery.gd")
const COATS:Array[String]=["eadbbd","157e94","f1aa2b","b85c37","f4ebd4","975439","948979","e99985","ac5031","efefe0","eee8d8","513f36","af8760","e2d5bd","cf9864","e7d6c3","4b4740","57382d","cf9753","72808d","58626a"]
const DARK:="372c26"
var k:int
var neck:MeshInstance3D
var tail:MeshInstance3D
var legs:Array[MeshInstance3D]=[]
var wings:Array[MeshInstance3D]=[]
var phase:=0.
var initialized:=false
var heading:=0.

func part(builder:J,at:Vector3)->MeshInstance3D:
    var m:=MeshInstance3D.new()
    m.mesh=builder.bake()
    m.position=at
    add_child(m)
    return m

func make(kind:int,index:int)->void:
    k=kind
    phase=index*2.64
    var bird:=P.bird(k)
    var bee:=k==P.BEE
    var coat:=COATS[k]
    var size:=1.23 if P.large(k) else .88
    if bird:size=.58 if k==P.QUAIL else (.77 if k in [P.HEN,P.PIGEON,P.GUINEA] else 1.)
    if bee:size=.48
    if k==P.RABBIT:size=.49
    if k==P.CATTLE:
        coat=str(["8e4934","3b3833","b46740","29272a","625046","3B2D25"][index%6])
        size=1.42+.05*sin(index*2.)
    if k==P.SHEEP:
        var fleece:Array[String]=["f9ebd2","ece6d6","eedebe","f7edd7","e5dfcd","f5e8cf"]
        coat=fleece[index%6]
    if index==1:size*=.87
    if k==P.PEAFOWL and index==1:coat="8e785c"
    scale=Vector3.ONE*size
    var chest:=J.new()
    var face:=J.new()
    var brush:=J.new()
    var level:=.31 if bird else (.523 if k==P.PIG else .714)
    if bee:
        for n:int in 5:
            chest.rod(Vector3(0,0,-.16+n*.062),Vector3(0,0,-.096+n*.062),.085 if n else .063,coat if n%2 else DARK,9)
        part(chest,Vector3.ZERO)
    elif bird:
        chest.cone(Vector3(0,.03,-.238),Vector3(0,0,.113),.079,.179,coat,12)
        chest.cone(Vector3(0,0,.113),Vector3(0,0,.22),.179,.092,coat,12)
        part(chest,Vector3.UP*level)
        var tall:=.364 if k in [P.GOOSE,P.PEAFOWL] else .218
        var crown:=Vector3(0,tall,.077)
        face.cone(Vector3.ZERO,crown,.085,.054,coat,10)
        face.rod(crown-Vector3.UP*.065,crown+Vector3.UP*.065,.083,coat,12)
        face.cone(crown+Vector3.BACK*.072,crown+Vector3.BACK*(.215 if k in [P.GOOSE,P.DUCK] else .163),.047,.012,"efa632")
        if k in [P.HEN,P.TURKEY,P.GUINEA]:
            face.box(crown+Vector3(0,.077,.01),Vector3(.052,.069,.121),"c53f28")
            face.rod(crown+Vector3.BACK*.077,crown+Vector3(0,-.116,.061),.029,"ce4427")
        if k==P.PEAFOWL:
            for s:int in range(-1,2):face.rod(crown,crown+Vector3(.055*s,.155,0),.011,"116f81")
        for s:float in [-1.,1.]:
            var eye:=crown+Vector3(.077*s,.017,.031)
            face.rod(eye,eye+Vector3.RIGHT*s*.013,.016,DARK)
        neck=part(face,Vector3(0,level+.035,.105))
        if k in [P.TURKEY,P.PEAFOWL] and not index:
            var length:=.839 if k==P.PEAFOWL else .457
            for j:int in 15:
                var a:=-1.178+j*.168
                var v:=Vector3(sin(a),cos(a),-.25)
                var tip:=v*length
                brush.cone(Vector3.ZERO,tip,.025,.078,"1b7765" if k==P.PEAFOWL else "855c49")
                brush.rod(tip,tip+v*.062,.048,"cba244")
                brush.rod(tip+v*.062,tip+v*.096,.028,"1a4887")
        else:brush.cone(Vector3.ZERO,Vector3(0,.139,-.238),.091,.029,coat)
        tail=part(brush,Vector3(0,level+.04,-.165))
    else:
        var long_neck:=k in [P.LLAMA,P.CAMEL,P.ALPACA,P.HORSE,P.DONKEY]
        var horns:=k in [P.GOAT,P.CATTLE,P.BUFFALO,P.YAK]
        var width:=.279 if k in [P.SHEEP,P.YAK,P.CATTLE,P.BUFFALO] else .224
        chest.rod(Vector3(0,0,-.385),Vector3(0,0,.327),width,coat,12)
        chest.cone(Vector3(0,0,.327),Vector3(0,.012,.441),width,.139,coat)
        if k==P.SHEEP:
            # Overlapping rounded locks break up the straight body cylinder.
            for j:int in 5:
                for s:int in 7:
                    var angle:=(s-3)*.59+.08*sin(j*3.3)
                    var norm:=Vector3(sin(angle),cos(angle),0.)
                    var p:=norm*.228+Vector3(0,0,j*.161-.342)
                    var rad:=.101+.019*cos(j+s*5.)
                    chest.cone(p-norm*.074,p+norm*.043,rad*.72,rad,coat,7)
                    chest.cone(p+norm*.043,p+norm*.116,rad,.049,coat,7)
            if index==0:
                chest.rod(Vector3(0,.338,.17),Vector3(0,.349,.17),.081,"b36a3e")
        elif k in [P.ALPACA,P.YAK]:
            for i:int in 4:chest.rod(Vector3(0,0,-.38+i*.193),Vector3(0,0,-.215+i*.193),width+.035,coat,9)
        if k==P.CAMEL:chest.cone(Vector3.UP*.12,Vector3.UP*.427,.232,.068,coat,12)
        if k==P.CATTLE:
            chest.cone(Vector3(0,0,-.467),Vector3(0,0,-.26),.19,.288,coat,11)
            chest.cone(Vector3(0,-.085,-.24),Vector3(0,-.04,.21),.253,.277,coat,12)
            chest.cone(Vector3(0,-.14,.14),Vector3(0,-.09,.319),.195,.228,"e0c9a9",11)
            for s:float in [-1.,1.]:
                # A roan splash follows the ribs on either flank.
                for n:int in 4:
                    var z:=-.29+n*.153+.043*cos(index*6.+n)
                    var spot:=Vector3(s*.250,.038+.083*cos(n*4.1+index*1.73+s),z)
                    var radius:=.10+.05*sin(n+index*2.1+s)
                    chest.cone(spot-Vector3.RIGHT*.083*s,spot+Vector3.RIGHT*.042*s,radius*1.38,radius,"E8DCC5",8)
        part(chest,Vector3.UP*level)
        var top:=Vector3(0,.566 if long_neck else (.03 if k==P.PIG else .214),.197)
        var muzzle:=Vector3(0,-.071,.183 if long_neck else .155)
        face.cone(Vector3(0,0,-.046),top,.196,.105,coat,11)
        var mask:="4e4036" if k==P.SHEEP and index%3!=2 else coat
        face.cone(top-Vector3.BACK*.071,top+muzzle,.145,.098,mask,12)
        if k==P.SHEEP:face.cone(top+Vector3.UP*.104,top+Vector3(.0,.189,-.043),.139,.072,coat,9)
        face.rod(top+muzzle,top+muzzle+Vector3.BACK*.04,.087,"bb6563" if k==P.PIG else DARK,10)
        for s:float in [-1.,1.]:
            var ear:=top+Vector3(s*.086,.059,0)
            var length:=.344 if k==P.RABBIT else (.219 if k in [P.DONKEY,P.LLAMA] else .11)
            if k==P.SHEEP:
                var tip:=ear+Vector3(s*.194,.042,-.088)
                face.cone(ear,tip,.074,.032,mask)
                face.rod(tip,tip+Vector3.UP*.035,.03,"dfb451",6)
            else:face.cone(ear,ear+Vector3(s*.084,length,-.046),.048,.016,coat)
            var eye:=top+Vector3(.109*s,.019,.061)
            face.rod(eye,eye+Vector3.RIGHT*s*.026,.026,DARK)
            if horns:
                var tip:=ear+Vector3(.089*s,.214,-.176) if k==P.GOAT else ear+Vector3(.211*s,.084,-.04)
                face.cone(ear,tip,.054,.008,"f1dba8")
        if k==P.CATTLE:
            face.cone(top+Vector3(0,.02,.03),top+Vector3(0,-.04,.155),.119,.074,"F2E3C7",9)
            face.rod(top+Vector3(0,-.09,.139),top+Vector3(0,-.09,.236),.091,"C58A75",12)
            for s:float in [-1.,1.]:
                var nose:=top+Vector3(s*.044,-.078,.236)
                face.rod(nose,nose+Vector3.BACK*.013,.018,DARK,7)
                var lobe:=top+Vector3(s*.216,.065,-.055)
                face.cone(top+Vector3(s*.096,.064,-.048),lobe,.061,.042,coat,8)
                face.box(lobe+Vector3(0,-.044,.029),Vector3(.047,.068,.015),"E5A72D")
            brush.cone(Vector3(0,-.362,-.084),Vector3(0,-.62,-.142),.019,.031,coat,7)
            brush.cone(Vector3(0,-.55,-.127),Vector3(0,-.709,-.166),.063,.011,DARK,8)
        if k==P.GOAT:face.cone(top+muzzle*.62,top+Vector3(0,-.217,.071),.062,.012,DARK)
        if k in [P.HORSE,P.DONKEY]:face.beam(Vector3(0,.052,-.116),top+Vector3(0,.035,-.117),.106,DARK)
        neck=part(face,Vector3(0,level+.042,.287))
        brush.cone(Vector3.ZERO,Vector3(0,-.143 if k in [P.RABBIT,P.GOAT,P.SHEEP] else -.402,-.096),.044,.063,DARK if long_neck else coat)
        tail=part(brush,Vector3(0,level+.136,-.37))
    if bird or bee:
        for s:float in [-1.,1.]:
            var wing:=J.new()
            wing.cone(Vector3.ZERO,Vector3(.212*s,0,-.119) if bee else Vector3(.062*s,-.081,-.212),.078,.033,"e2eeed" if bee else Color(coat).darkened(.25).to_html(false))
            wings.append(part(wing,Vector3(.041*s,.046,0) if bee else Vector3(.139*s,.072+level,.082)))
    if bee:return
    var foot:=J.new()
    var reach:=level*.907
    var toe:=Vector3.DOWN*(reach-.024)
    foot.cone(Vector3.ZERO,toe,.024 if bird else .062,.019 if bird else .039,"e49c3e" if bird else coat)
    foot.box(toe+Vector3.BACK*.025,Vector3(.057 if bird else .095,.048,.113),"df9639" if bird else DARK)
    for j:int in (2 if bird else 4):
        legs.append(part(foot,Vector3((-1. if j%2 else 1.)*(.063 if bird else .136),reach,0. if bird else (.257 if j<2 else -.264))))

func animate(goal:Vector3,dt:float,dip:bool,resting:bool,flight:bool)->void:
    phase+=dt
    if not initialized or position.distance_squared_to(goal)>144.:
        position=goal
        initialized=true
    var change:=goal-position
    var walking:=change.length()>.09
    var speed:=1.95 if flight else .83
    if walking:
        heading=lerp_angle(heading,atan2(change.x,change.z),minf(1.,dt*6.))
        position=position.move_toward(goal,dt*speed)
    rotation.y=heading
    if neck:
        var bend:=.89 if dip else (.23 if resting else .0)
        neck.rotation.x=lerpf(neck.rotation.x,bend+.12*sin(phase*(7. if P.bird(k) else 3.)),minf(1.,dt*4.))
        neck.rotation.y=sin(phase*1.8)*.25
        if k==P.CATTLE:
            # Fold at the shoulder and lower the poll together. The
            # muzzle actually reaches the grass for a mouthful.
            var drop:=smoothstep(.3,.84,neck.rotation.x)
            neck.position.y=.756-.331*drop
            neck.position.z=.287+.168*drop
            neck.rotation.x+=drop*.022*sin(phase*5.)
        tail.rotation.z=.22*sin(phase*3.)
        if k==P.PEAFOWL:tail.rotation.x=-1.26+.606*(1.+sin(.73*phase))
        for j:int in legs.size():
            legs[j].rotation.x=(1. if j in [0,3] else -1.)*sin(phase*8.)*(.56 if walking and not flight else .04)
    for j:int in wings.size():
        wings[j].rotation.z=(-1. if j else 1.)*(sin(phase*(25. if k==P.BEE else 11.))*(.86 if flight else .046))
