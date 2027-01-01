extends Node3D
## One resident is attached to one piece of ground. These fields travel with
## the animal whenever its drawing rig is needed in another part of the map.
const Notes:=preload("res://sim/field_notes.gd")
const Grove:=preload("res://render_3d/orchard.gd")
const Trail:=preload("res://sim/trails.gd")
const SIZE:Array[float]=[.43,.67,.75,.81,.98,1.,1.]
const SPACE:Array[float]=[1.85,4.,5.8,0.,5.2,7.2,6.7]
const RUN:Array[float]=[4.8,6.3,6.1,0.,7.1,6.7,5.5]
var species:=0
var identity:=-1
var nest:=Vector2.ZERO
var place:=Vector2.ZERO
var time:=0.
var escape:=0.
var vector:=Vector2.ZERO
var behaviour:=""
var rig:Node3D
var head:Node3D
var limbs:Array[Node3D]=[]
var alarm:=0.
var watch:=0.
var height:=0.
var stride:=0.
var speed:=0.
var look:=0.
var last:=Vector2.ZERO
var heading:=0.
var bank:=0.
var remainder:=0.
var loud:=0.
var returning:=false
var count:=0
var shy:=1.
const STEP:=1./60.

func setup(index:int,start:Vector2,phase:float)->void:
    species=index
    rig=Grove.obj(Notes.MODELS[index])
    add_child(rig)
    rig.scale=Vector3.ONE*SIZE[index]
    head=rig.find_child("Head",true,false) as Node3D
    for i:int in (2 if index<4 else 4):
        var part:=("Wing" if index<4 else "Leg")+str(i)
        limbs.append(rig.find_child(part,true,false) as Node3D)
    occupy(roundi(phase/1.792),start,phase)

func occupy(id:int,start:Vector2,phase:float)->void:
    identity=id
    nest=start
    place=nest
    time=phase
    shy=.86+.047*posmod(id*11,7)
    escape=0.
    alarm=0.
    watch=0.
    height=0.
    stride=0.
    speed=0.
    look=0.
    last=place
    heading=fposmod(phase*2.11,TAU)
    rotation.y=heading
    bank=0.
    remainder=0.
    returning=false
    vector=Vector2.ZERO
    count=0
    behaviour="Watching"
    if species==3:
        place=hover_site()
        height=6.8+1.51*cos(time*.68)
        behaviour="Gliding"
    visible=true
    pose()

func hover_site()->Vector2:
    var glide:=smoothstep(-.18,.57,sin(time*.43))
    return nest+Vector2(cos(time*.23),sin(time*.23))*lerpf(7.,2.,glide)

func bolt(walker:Vector2)->void:
    count+=1
    escape=1.18+.14*(identity%4)
    alarm=5.3+float(identity%6)
    var away:=(place-walker).normalized()
    if away.is_zero_approx():away=Vector2.from_angle(heading)
    var side:=.36 if (count+identity)%2 else -.36
    var home:=(nest-place).limit_length(4.)*.115
    vector=(away.rotated(side)+home).normalized()
    if place.distance_to(nest)>11. and vector.dot(place-nest)>0.:
        vector=((nest-place).normalized().rotated(1.04*signf(side)))
    last=walker
    returning=true

func tick(walker:Vector2,sitting:bool)->void:
    time+=STEP
    var prior:=place
    var gap:=place.distance_to(walker)
    var dread:=SPACE[species]*shy*(.34 if sitting else 1.+loud*.89)
    var close:=gap<dread
    var cautious:=gap<dread*1.68
    var toward:=nest
    var pace:=1.3
    var lower:=0.
    var above:=0.
    var t:=time
    if species==3:
        place=hover_site()
        height=6.8+1.51*cos(time*.68)
        behaviour="Hovering" if sin(t*.43)>.43 else "Gliding"
        lower=-.33
    else:
        if close and escape<=0. and (alarm<=0. or gap<dread*.66 or last.distance_to(walker)>1.7):
            bolt(walker)
        if escape>0.:
            var phase:=escape/(1.18+.14*(identity%4))
            escape=maxf(0.,escape-STEP)
            var dash:=RUN[species]*(.49+.51*sin(PI*phase))
            var bend:=vector.rotated(.26*sin(t*4.7) if species==4 else .07*sin(t*3.))
            place+=bend*STEP*dash
            behaviour="Flushing" if species<3 else "Bounding away"
            if species<3:above=sin(PI*phase)*(1.52 if species==0 else 2.1)
            elif species==4:above=.19*absf(sin(stride*2.51))
            else:above=.048*absf(sin(stride*2.13))
        elif alarm>0. or (cautious and not sitting):
            alarm=maxf(0.,alarm-STEP)
            if cautious:last=walker
            watch=1.
            lower=.16
            behaviour="Listening" if species>=4 else "Watching"
            var face:=last-place
            if face.length_squared()>.01:heading=rotate_toward(heading,atan2(-face.x,-face.y),STEP*2.3)
        else:
            watch=maxf(0.,watch-STEP*2.)
            if returning and place.distance_to(nest)>1.55:
                behaviour="Returning"
                pace=1.17 if species!=4 else 1.7
                if species<3:above=clampf((place.distance_to(nest)-1.55)*.7,0.,.57)
            else:
                returning=false
                match species:
                    0:
                        var beat:=fposmod(t,2.7)
                        toward=nest+Vector2.from_angle(floorf(t/2.7)*2.4)*.56
                        pace=3.6
                        above=.116*sin(PI*clampf(beat/.38,0.,1.))
                        lower=-.83*smoothstep(.48,.89,sin(t*5.))
                        behaviour="Hopping" if beat<.38 else "Watching"
                    1,2:
                        toward=nest+Vector2(1.53*cos(t*.31),.71*sin(t*.5))
                        lower=-.97*smoothstep(.03,.73,sin(t*2.6))
                        behaviour="Probing" if lower<-.2 else "Walking"
                    4:
                        var hop:=smoothstep(.02,.22,sin(t*.97))
                        toward=nest+Vector2(sin(t*.41),cos(t*.36))*2.1
                        pace=hop*2.
                        above=hop*.156*absf(sin(stride*2.51))
                        behaviour="Bounding" if hop>.1 else "Crouching"
                    5:
                        toward=nest+Vector2(cos(t*.18),sin(t*.26))*2.8
                        lower=-1.13*smoothstep(-.64,.3,cos(t*.95))
                        behaviour="Browsing" if lower<-.1 else "Listening"
                    6:
                        toward=nest+Vector2(8.*cos(t*.25),2.*sin(t*.75))
                        pace=2.23
                        behaviour="Patrolling"
            place=place.move_toward(toward,STEP*pace)
        if species>=4:
            var x:=Trail.channel(place.y)
            if absf(place.x-x)<2.8 or (place.x>18. and absf(place.y-Trail.arm_z(place.x))<2.65):
                place=prior
                if escape>0.:vector=vector.rotated(1.31)
        place=nest+(place-nest).limit_length(18.)
        height=move_toward(height,above,STEP*6.2)
    var step:=place-prior
    stride+=step.length()
    speed=move_toward(speed,step.length()/STEP,STEP*18.)
    if step.length_squared()>.0000001:
        heading=rotate_toward(heading,atan2(-step.x,-step.y),STEP*8.)
    look=move_toward(look,lower,STEP*3.6)
    bank=move_toward(bank,1. if height>.065 and species<3 else 0.,STEP*5.)

func pose()->void:
    rotation.y=heading
    head.rotation.x=look+.055*sin(time*3.2)
    head.rotation.y=.29*sin(time*2.39)
    if species<4:
        var flap:=.18+smoothstep(-.18,.57,sin(time*.43))*.65*sin(time*24.) if species==3 else bank*(.92+.7*sin(time*35.))
        for i:int in 2:limbs[i].rotation.z=(1. if i else -1.)*flap
    else:
        for i:int in 4:
            var pair:=floorf(i/2.) if species==4 else float((i%2)^floori(i/2.))
            limbs[i].rotation.x=clampf(speed,0.,1.)*.42*sin(stride*(4.85 if species==4 else 3.6)+pair*PI)

func advance(dt:float,walker:Vector2,sitting:bool)->float:
    remainder+=clampf(dt,0.,.25)
    var ticks:=floori(remainder/STEP+.000001)
    remainder-=ticks*STEP
    for n:int in ticks:tick(walker,sitting)
    pose()
    return height

func pack()->PackedFloat64Array:
    return PackedFloat64Array([place.x,place.y,time,escape,vector.x,vector.y,alarm,watch,height,
        stride,speed,look,last.x,last.y,heading,bank,remainder,int(returning),count])

func recall(data:PackedFloat64Array)->void:
    if data.size()!=19:return
    for val:float in data:
        if not is_finite(val) or absf(val)>1.e8:return
    var q:=Vector2(data[0],data[1])
    if q.distance_to(nest)>18.01 or data[3]<0. or data[3]>1.61 or absf(data[16])>STEP or absf(data[8])>12.:return
    place=q
    time=data[2]
    escape=data[3]
    vector=Vector2(data[4],data[5]).limit_length(1.001)
    alarm=data[6]
    watch=data[7]
    height=data[8]
    stride=data[9]
    speed=data[10]
    look=data[11]
    last=Vector2(data[12],data[13])
    heading=data[14]
    bank=data[15]
    remainder=data[16]
    returning=data[17]>0.
    count=int(data[18])
    if escape>0.:behaviour="Flushing" if species<3 else "Bounding away"
    elif alarm>0.:behaviour="Listening" if species>=4 else "Watching"
    elif returning:behaviour="Returning"
    pose()
