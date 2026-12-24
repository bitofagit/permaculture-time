extends RefCounted
## Eight downwind samples per plant, rebuilt on changes to the stand.
## Store only the strongest screen in each direction. Closely spaced
## stems then give diminishing returns instead of forming an airtight wall.
## This is a bounded gameplay approximation, not a fluid simulation.
var loss:=PackedFloat32Array([0.,0.,0.,0.,0.,0.,0.,0.])
var opening:=Vector2.ZERO

func include(offset:Vector2,top:float,other:float,radius:float)->void:
    var distance:=offset.length()
    if distance<.001 or distance>other*3.+radius:return
    var away:=offset/distance
    # Close crowns part even when similar in height. Above the neighbour
    # there's clear air, so a tall plant cannot hide behind ground cover.
    var overlap:=1.-smoothstep(.2,1.1,distance/maxf(.08,radius))
    opening+=away*overlap*.13*smoothstep(.3,1.15,other/top)
    var strength:=.56*smoothstep(.65,1.65,other/top)*(1.-smoothstep(.12,1.,distance/(other*3.+radius)))
    if strength<.001:return
    var spread:=atan2(radius*.58+other*.21,distance)+.38
    for k:int in 8:
        var angle:=absf(angle_difference(away.angle(),k*TAU/8.))
        loss[k]=maxf(loss[k],strength*(1.-smoothstep(.1,spread,angle)))

func factor(direction:Vector2)->float:
    if direction.length_squared()<.00001:return 1.
    var sector:=fposmod(direction.angle()*8./TAU,8.)
    var k:=floori(sector)
    return 1.-lerpf(loss[k%8],loss[(k+1)%8],sector-k)
