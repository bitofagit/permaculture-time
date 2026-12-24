extends Node3D
## Procedural animation is in local metres. Separate perception, locomotion
## and joint pose, so inspecting the journal can freeze all three together.
const Notes:=preload("res://sim/field_notes.gd")
const Grove:=preload("res://render_3d/orchard.gd")
const SIZE:Array[float]=[.43,.67,.75,.81,.98,1.,1.]
var species:=0
var nest:=Vector2.ZERO
var place:=Vector2.ZERO
var time:=0.
var escape:=0.
var vector:=Vector2.ZERO
var behaviour:=""
var rig:Node3D
var head:Node3D
var limbs:Array[Node3D]=[]

func setup(index:int,start:Vector2,phase:float)->void:
    species=index
    nest=start
    place=start
    time=phase
    rig=Grove.obj(Notes.MODELS[index])
    add_child(rig)
    rig.scale=Vector3.ONE*SIZE[index]
    head=rig.find_child("Head",true,false) as Node3D
    for i:int in (2 if index<4 else 4):
        var part:=("Wing" if index<4 else "Leg")+str(i)
        limbs.append(rig.find_child(part,true,false) as Node3D)

func advance(dt:float,walker:Vector2,sitting:bool)->float:
    time+=dt
    var prior:=place
    var gap:=place.distance_to(walker)
    var radius:float=[2.3,5.,7.,0.,6.,9.,8.][species]
    if gap<radius and escape<=0. and not sitting:
        escape=1.38
        vector=(place-walker+Vector2(.001,.001)).normalized()
    var lift:=0.
    var t:=time
    var toward:=nest
    var speed:=1.3
    var look:=0.
    if species==3:
        # Alternate a short glide and a hover above one patch.
        var hover:=smoothstep(-.18,.57,sin(t*.43))
        place=nest+Vector2(cos(t*.23),sin(t*.23))*lerpf(7.,2.,hover)
        lift=6.8+1.51*cos(t*.68)
        behaviour="Hovering" if hover>.7 else "Gliding"
        for i:int in 2:limbs[i].rotation.z=(1. if i else -1.)*(.18+hover*.65*sin(t*24.))
        look=-.33
    elif escape>0.:
        escape=maxf(0.,escape-dt)
        place+=vector*dt*(4.1 if species<3 else 5.4)
        behaviour="Moving away"
        lift=sin(PI*escape/1.38)*.72 if species<3 else .099*absf(sin(t*14.))
    else:
        match species:
            0:
                var beat:=fposmod(t,2.7)
                toward=nest+.56*Vector2(cos(floorf(t/2.7)*2.4),sin(floorf(t/2.7)*2.4))
                speed=3.6
                lift=.116*sin(PI*clampf(beat/.38,0.,1.))
                look=-.83*smoothstep(.48,.89,sin(t*5.))
                behaviour="Hopping" if beat<.38 else "Watching"
            1,2:
                toward=nest+Vector2(1.53*cos(t*.31),.71*sin(t*.5))
                look=-.97*smoothstep(.03,.73,sin(t*2.6))
                behaviour="Probing" if look<-.2 else "Walking"
            4:
                var hop:=smoothstep(.02,.22,sin(t*.97))
                toward=nest+Vector2(sin(t*.41),cos(t*.36))*2.1
                speed=hop*2.
                lift=hop*.156*absf(sin(t*7.))
                behaviour="Bounding" if hop>.1 else "Crouching"
            5:
                toward=nest+Vector2(cos(t*.18),sin(t*.26))*2.8
                look=-1.13*smoothstep(-.64,.3,cos(t*.95)) if gap>12. else .18
                behaviour="Browsing" if look<-.1 else "Listening"
            6:
                toward=nest+Vector2(8.*cos(t*.25),2.*sin(t*.75))
                speed=2.23
                behaviour="Patrolling"
        if species!=3:place=place.move_toward(toward,dt*speed)
    # The boundary turns a fleeing animal back into habitat.
    place=place.clamp(nest-Vector2.ONE*14.,nest+Vector2.ONE*14.)
    var step:=place-prior
    if step.length_squared()>.0000001:
        rotation.y=lerp_angle(rotation.y,atan2(-step.x,-step.y),minf(1.,dt*8.))
    head.rotation.x=look+.055*sin(t*3.2)
    head.rotation.y=.29*sin(t*2.39)
    if species>=4:
        var stride:=clampf(step.length()/maxf(dt,.001),0.,1.)
        for i:int in 4:
            var pair:=floorf(i/2.) if species==4 else float((i%2)^floori(i/2.))
            limbs[i].rotation.x=stride*.38*sin(t*(13. if escape>0. else 7.)+pair*PI)
    return lift
