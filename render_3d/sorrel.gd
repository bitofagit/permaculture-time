extends Node3D
## Sorrel faces local -Z. A moving saddle carries the seated clothes and
## stirrups together. Ground contact is solved separately for each hoof.
const J:=preload("res://render_3d/clothes.gd")
const F:=J.F
const V:=preload("res://sim/valley.gd")
const Walker:=preload("res://render_3d/walker.gd")
const BAY:="A65830"
const DARK:="44271D"
const LEATHER:="553225"
const BRASS:="D6AA64"
const HIP:=Vector3(0,1.625,.06)
var body:=Node3D.new()
var neck:MeshInstance3D
var tail:MeshInstance3D
var upper:Array[MeshInstance3D]=[]
var lower:Array[MeshInstance3D]=[]
var hooves:Array[MeshInstance3D]=[]
var trousers:=MeshInstance3D.new()
var boots:Array[MeshInstance3D]=[MeshInstance3D.new(),MeshInstance3D.new()]
var reins:Array[MeshInstance3D]=[]
var cycle:=0.
var breath:=0.
var fold:=0.
var posting:=0.
var gait:=0.

func piece(host:Node3D,m:J,p:=Vector3.ZERO)->MeshInstance3D:
    var obj:=MeshInstance3D.new()
    obj.mesh=m.bake()
    host.add_child(obj)
    obj.position=p
    return obj

func build()->void:
    add_child(body)
    var cob:=J.new()
    cob.oval(Vector3(0,1.116,0),Vector3(.356,.352,.84),BAY,18)
    cob.oval(Vector3(0,1.126,.534),Vector3(.363,.402,.425),"9C4F2B",16)
    cob.oval(Vector3(0,1.136,-.538),Vector3(.34,.417,.425),BAY,16)
    # The cloth wraps over the horse. The cantle sits behind the rider.
    cob.oval(Vector3(0,1.372,.01),Vector3(.398,.125,.515),"23463D",16)
    cob.oval(Vector3(0,1.47,.02),Vector3(.354,.096,.385),LEATHER,16)
    cob.oval(Vector3(0,1.525,.32),Vector3(.303,.115,.085),DARK)
    cob.oval(Vector3(0,1.53,-.259),Vector3(.235,.088,.08),"704127")
    for s:float in [-1.,1.]:
        cob.oval(Vector3(s*.34,1.274,.035),Vector3(.052,.203,.415),"35645A")
        cob.oval(Vector3(s*.364,1.283,.019),Vector3(.04,.175,.335),"6D3B22")
        cob.rod(Vector3(s*.372,1.38,.152),Vector3(s*.334,.91,.163),.04,DARK)
        cob.rod(Vector3(s*.389,1.41,-.04),Vector3(s*.459,1.13,-.119),.022,LEATHER)
        var base:=Vector3(.504*s,.908,-.113)
        cob.rod(base-Vector3.RIGHT*.132,base+Vector3.RIGHT*.132,.021,BRASS)
        for side:float in [-1.,1.]:
            cob.rod(base+Vector3.RIGHT*.129*side,base+Vector3.UP*.199,.013,BRASS)
    piece(body,cob)
    var face:=J.new()
    var poll:=Vector3(0,.624,-.318)
    var nose:=poll+Vector3(0,-.27,-.393)
    face.cone(Vector3(0,-.043,.013),poll,.272,.152,BAY,14)
    face.oval(poll,Vector3(.199,.199,.247),BAY,16)
    face.cone(poll,nose,.172,.125,BAY,14)
    face.oval(nose,Vector3(.148,.123,.159),"573933",14)
    face.cone(poll+Vector3(0,.077,-.198),nose+Vector3(0,.063,-.097),.053,.027,"F6DAAE",8)
    for j:int in 11:
        var root:=Vector3(0,.026,.212).lerp(poll+Vector3(0,.079,.113),j*.1)
        face.cone(root,root+Vector3(-.147,.02,-.12),.095,.045,DARK,7)
    for s:float in [-1.,1.]:
        var ear:=poll+Vector3(s*.106,.107,.007)
        face.cone(ear,ear+Vector3(.043*s,.206,-.046),.071,.012,BAY,7)
        var eye:=poll+Vector3(s*.168,.028,-.124)
        face.oval(eye,Vector3(.035,.04,.05),"241C1C")
        face.oval(eye+Vector3(.027*s,.014,-.014),Vector3.ONE*.012,"FFCE8E",7)
        face.oval(nose+Vector3(s*.108,.033,-.084),Vector3(.027,.036,.044),"2C2222")
        var bit:=nose+Vector3(s*.148,0,.049)
        face.rod(poll+Vector3(s*.186,.1,.048),bit,.02,LEATHER)
        face.oval(bit,Vector3.ONE*.034,BRASS)
        var strap:=J.new()
        strap.rod(Vector3.ZERO,Vector3.UP,.013,LEATHER)
        reins.append(piece(body,strap))
    face.rod(nose,nose+Vector3(0,.047,.07),.153,LEATHER,14)
    neck=piece(body,face,Vector3(0,1.329,-.634))
    var hair:=J.new()
    for j:int in 7:
        var tip:=Vector3((j-3)*.032,-.76+.041*cos(j),.306+.063*sin(j))
        hair.cone(Vector3.ZERO,tip*.51,.055,.076,DARK)
        hair.cone(tip*.51,tip,.077,.022,"39241D")
    tail=piece(body,hair,Vector3(0,1.367,.836))
    for i:int in 4:
        var thigh:=J.new()
        thigh.cone(Vector3.ZERO,Vector3.UP,.152 if i<2 else .179,.071,BAY,10)
        var shin:=J.new()
        shin.oval(Vector3.ZERO,Vector3.ONE*.079,BAY)
        shin.cone(Vector3.ZERO,Vector3.UP*.59,.07,.054,"673322")
        shin.cone(Vector3.UP*.59,Vector3.UP,.054,.062,"E9CFAC" if i in [1,2] else DARK)
        var hoof:=J.new()
        hoof.cone(Vector3(0,-.092,-.032),Vector3.UP*.015,.098,.066,"302528",9)
        upper.append(piece(self,thigh))
        lower.append(piece(self,shin))
        hooves.append(piece(self,hoof))
    body.add_child(trousers)
    for shoe:MeshInstance3D in boots:trousers.add_child(shoe)
    trousers.hide()
    stride(0.,false,0.)

# Clothes are built at mount time using the same colour and footwear
# choices as the wardrobe. A walking leg is rigid so it cannot straddle.
func fit(look:PackedInt32Array)->void:
    var cloth:=J.new()
    cloth.look=look
    var colour:=cloth.dye(F.PANTS)
    var shoe:=F.footwear(look)
    var short:=F.legs(look) in [F.Bottom.SHORTS,F.Bottom.POCKET_SHORTS]
    var boot_top:float=J.BOOT_HEIGHT[shoe]
    for s:float in [-1.,1.]:
        var hip:=Vector3(s*.125,.695,.104)
        var knee:=Vector3(s*.481,.413,-.253)
        var ankle:=Vector3(s*.503,.078,-.026)
        var calf:=cloth.dye(F.SKIN) if short else colour
        var thigh:=hip.lerp(knee,.49)+Vector3(.058*s,.046,0)
        cloth.cone(hip,thigh,.14,.131,colour,13)
        cloth.oval(thigh,Vector3(.132,.135,.127),colour)
        cloth.cone(thigh,knee,.131,.099,colour,13)
        cloth.oval(knee,Vector3(.104,.115,.101),colour)
        cloth.cone(knee,ankle,.09,.069,calf,12)
        # Boots are sewn around x=0 at the walking hip. Move each boot
        # into its own stirrup instead of changing the live wardrobe rig.
        var boot:=J.new()
        boot.look=look
        boot.footwear(shoe,boot_top,s)
        # The shoe is already indexed. Appending it to unindexed
        # triangles would cause the renderer to skip both trouser legs.
        var foot:=boots[0 if s<0. else 1]
        foot.mesh=boot.bake()
        foot.position=Vector3(s*.504,.665,-.025)
    trousers.mesh=cloth.bake()
    trousers.position.y=.93
    trousers.show()

# A unit segment grows along its local Y. Use the same two endpoints
# for adjacent bones so their joint can flex without opening a gap.
static func span(part:Node3D,a:Vector3,b:Vector3)->void:
    var delta:=b-a
    var rot:=Basis(Quaternion(Vector3.UP,delta.normalized()))
    part.transform=Transform3D(rot.scaled_local(Vector3(1.,delta.length(),1.)),a)

func stride(speed:float,air:bool,dt:float,turn:float=0.,depth:float=0.)->void:
    var swim:=smoothstep(.75,1.24,depth) if not air else 0.
    var active:=maxf(absf(turn),swim)
    breath+=dt
    gait=move_toward(gait,maxf(active,smoothstep(0.,1.8,absf(speed))),dt*6.)
    fold=move_toward(fold,1. if air else 0.,dt*7.8)
    var gallop:=smoothstep(4.,8.,absf(speed))
    var hz:=minf(2.18,.91+.12*absf(speed))
    cycle=fposmod(cycle+dt*hz*(signf(speed) if active<.05 else 1.),1.)
    var beat:=TAU*cycle
    posting=(.5-.5*cos(beat*2.))*.046*gait*(1.-gallop)+.045*fold
    body.position.y=.01*sin(breath*2.18)+gait*lerpf(.033*cos(2.*beat),.064*sin(beat),gallop)*(1.-fold)
    body.rotation.x=gait*gallop*.056*cos(beat)*(1.-fold)
    neck.rotation.x=.062*sin(breath*1.62)+.085*gait*sin(beat-.57)-fold*.18
    neck.rotation.y=.115*sin(breath*.87)*(1.-gait)
    neck.rotation.y-=turn*.26
    neck.rotation.x+=swim*.21
    body.position.y+=swim*.04*sin(beat)
    tail.rotation.x=-.75*gallop-.24*fold-.83*swim
    tail.rotation.z=.16*sin(breath*2.3)+.08*sin(beat)
    if not trousers.visible:rest_reins()
    for i:int in 4:
        var front:=i<2
        var x:=.225*(-1. if i%2==0 else 1.)
        var z:=-.569 if front else .563
        var root:=body.transform*Vector3(x,1.081,z)
        # Diagonal pairs at a trot. At a gallop hind feet push off
        # together, then the forefeet reach out and take the weight.
        var offset:float=[0.,.5,.5,0.][i]
        var lead:float=[.14,0.,.64,.52][i]
        var t:=fposmod(cycle+lerp_angle(offset*TAU,lead*TAU,gallop)/TAU,1.)
        var support:=lerpf(.57,.22,gallop)
        var u:=clampf((t-support)/(1.-support),0.,1.)
        var reach:=minf(.62,.5*absf(speed)*support/hz)
        var walk:=lerpf(-reach,reach,t/support) if t<support else lerpf(reach,-reach,smoothstep(0.,1.,u))
        var lift:=sin(PI*u)*(.154+.228*gallop)*gait
        var end:=Vector3(x,.092+lift,z+walk)
        if not air and is_inside_tree():
            var world:=global_transform*end
            end.y+=clampf((V.height(world.x,world.z)-world.y)+end.y,-.24,.24)
        end.x+=turn*.156*sin(t*TAU)*(-1. if front else 1.)
        var paddle:=Vector3(x,.38+.153*sin(t*TAU),z+.26*cos(t*TAU))
        end=end.lerp(paddle,swim)
        end=end.lerp(Vector3(x,.561 if front else .391,z+(.315 if front else .476)),fold)
        var knee:=root.lerp(end,.51)
        knee.z+=(-1. if front else 1.)*(.054+lift*.44+fold*.26)
        span(upper[i],root,knee)
        span(lower[i],knee,end)
        hooves[i].position=end
        hooves[i].rotation.x= -.6*fold-.55*lift

func rest_reins()->void:
    for i:int in 2:
        var s:=-1. if i==0 else 1.
        span(reins[i],Vector3(s*.207,1.536,-.204),neck.transform*Vector3(.148*s,.354,-.662))

func seat(f:Walker)->void:
    for leg:Node3D in f.legs:leg.hide()
    f.transform=get_parent_node_3d().transform*body.transform
    var angle:=-.073-.145*gait-.32*fold
    f.rig.rotation.x=angle
    f.rig.position=HIP+Vector3.UP*posting-f.rig.basis*Vector3.UP*.665
    # The reins end at the gloves even when the torso leans for a jump.
    # Work in saddle space. The small palm offset matches clothes.gd.
    for i:int in 2:
        var arm:=f.arms[i]
        arm.rotation=Vector3(1.14+angle*.36,0,0)
        var side:=-1. if i==0 else 1.
        var glove:=f.rig.transform*arm.transform*Vector3(.06*side,-.407,-.12)
        span(reins[i],glove,neck.transform*Vector3(.148*side,.354,-.662))
    f.show()
