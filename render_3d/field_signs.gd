extends RefCounted
## Visible without a lens. All traces share the existing garden mesh and
## a private seed so that adding a hoofprint cannot move the comparison.
const J:=preload("res://render_3d/joinery.gd")
const Lesson:=preload("res://sim/field_lesson.gd")
var art:J
var rng:=RandomNumberGenerator.new()

func spot(p:Vector3,width:float,length:float,colour:String,angle:float=0.)->void:
    var edge:=Vector3.ZERO
    for i:int in 11:
        var a:=TAU*i/10.
        var end:=p+Vector3(width*cos(a),0,length*sin(a)).rotated(Vector3.UP,angle)
        if i:art.tri(p,edge,end,colour)
        edge=end

func fallen(p:Vector3,span:float,angle:float,colour:String)->void:
    var dir:=Vector3(cos(angle),.08,sin(angle))*span
    var tip:=p+dir
    var middle:=p+dir*.47+Vector3.UP*span*.065
    var wing:=dir.cross(Vector3.UP)*.223
    for side:float in [-1.,1.]:
        var edge:=middle+side*wing-Vector3.UP*span*.042
        art.tri(p,edge,middle,colour)
        art.tri(middle,edge,tip,colour)
    art.rod(p-dir*.18,tip,.005,"C89548",4)

func fissures(p:Vector3)->void:
    for i:int in 17:
        var start:=p+Vector3(rng.randf_range(-1.,1.),0,rng.randf_range(-.57,.57))
        var a:=i*2.4
        for j:int in 4:
            a+=rng.randf_range(-.88,.88)
            var next:=start+Vector3(cos(a)*.157,.00025,sin(a)*.118)
            art.cone(start,next,.019-j*.004,.015-j*.004,"623A29",4)
            if j==1:art.cone(next,next+Vector3(.07,0,-.1),.014,.002,"643826",4)
            start=next

func make(mesh:J,card:Lesson,returning:bool)->void:
    art=mesh
    rng.seed=38634+card.region
    var sites:=card.spots
    match card.key:
        "hoof":
            if returning:return
            # Split prints link the gate to a low rut at the bed edge.
            for i:int in 24:
                var f:=i/24.
                var z:=3.6-.79*f+sin(f*6.)*.17+.082*(1 if i%2 else -1)
                var q:=Vector3(7.14-10.35*f,.054+.001*f,z)
                spot(q,.28,.153,"7C5338",.11)
                for s:float in [-1.,1.]:
                    spot(q+Vector3(0,.004,s*.048),.092,.034,"402D26",s*.2)
                if i in [4,9,15,21]:spot(q+Vector3(.09,.005,.11),.224,.091,"87A4A0")
        "hunters":
            for i:int in (3 if returning else 9):
                var q:=Vector3(1.97+i*.26,.162,1.71+.239*cos(i*3.46))
                fallen(q,.24,i*2.46,"9EA342")
        "heap":
            for i:int in 18:
                var p:=Vector3(2.+rng.randf_range(-.62,.62),.064,-7.7-i*.2)
                fallen(p,.34,.67*sin(i)-1.57,"81A146" if i%2 else "466B34")
            for side:float in [-1.,1.]:
                art.rod(Vector3(2.+side*.68,.037,-8.),Vector3(2.+side*.68,.038,-11.65),.029,"6E5235",5)
        "turn","mulch":
            var p:=sites[2] if card.key=="turn" else sites[1]
            p.y=.077
            if card.key=="turn":
                # A low crescent of clay stones leaves the channel mouth open.
                for j:int in 21:
                    var a:=(j-10)*.26
                    var t:=p+Vector3(1.7*cos(a),-.058,1.06*sin(a))
                    art.cone(t,t+Vector3(.02,.224,.032),.204,.178,"DC9260" if j%3 else "B96843",7)
                if returning:return
            if not returning:fissures(p)
            for j:int in 21:
                var a:=j*TAU/21.
                if returning and cos(a)>0.:continue
                fallen(p+Vector3(cos(a)*1.3,.006,sin(a)*.8),.16,a,"D9A146" if j%2 else "915131")
        "layers":
            # Sparse yellowing stalks at the dim inner strip, with a few
            # bent heads against the dark palms behind them.
            for j:int in 24:
                var q:=Vector3(-7.23+rng.randf()*2.48,.058,-5.28+rng.randf()*.3)
                var top:=q+Vector3(.16+.07*sin(j),rng.randf_range(.49,.78),0)
                art.rod(q,top,.011,"C1AD53",4)
                art.cone(top,top+Vector3(.088,.05,0),.033,.012,"D6B963",6)
        "salt":
            for j:int in 24:
                var z:=-4.+j*.49
                var q:=Vector3(-8.4+sin(z*.84)*.79+rng.randf_range(-.7,.7),.058,z)
                for k:int in 3:
                    var end:=q+Vector3(.095*sin(k*4.),.14+rng.randf()*.16,.11*cos(k*4.))
                    art.cone(q,end,.024,.005,"967344" if k else "C49551",5)
        "gust":
            for j:int in (10 if returning else 39):
                var q:=Vector3(-4.3+rng.randf()*5.,.075,.71+rng.randf()*2.25)
                fallen(q,rng.randf_range(.19,.38),rng.randf_range(-.61,.61),"A28338" if j%2 else "748046")
        "rest":
            if returning:return
            for j:int in 18:
                var q:=Vector3(6.52+rng.randf()*3.,.071,-1.42-rng.randf()*3.)
                for s:float in [-1.,1.]:spot(q+Vector3(.052*s,0,0),.043,.101,"67422E",s*.19)
        "nurse":
            if not returning:
                for j:int in 8:
                    var q:=Vector3(5.4+.41*sin(j*2.),.062,-4.+.38*cos(j*2.23))
                    fallen(q,.33,j*1.75,"A9622C" if j%2 else "A1873F")
        "rill":
            # Ripples widen where the flow slows. Less fresh sediment
            # remains on the return visit, but it has not vanished.
            var radius:=.56 if returning else 1.
            for j:int in 6:
                var p:=Vector3(-1.5+.14*j,.101+j*.002,1.33+.24*j)
                for k:int in 10:
                    var a:=(k-5)*.22
                    var b:=a+.22
                    var width:=(.44+.16*j)*radius
                    var q:=p+Vector3(sin(a),0,.55*cos(a))*width
                    var r:=p+Vector3(sin(b),0,.55*cos(b))*width
                    art.rod(q,r,.037*radius,"D87942" if j%2 else "E9924C",5)
        "return":
            var start:=Vector3(-4.46,.069,-3.2)
            for j:int in 8:
                if returning and j>=4:continue
                var q:=start+Vector3((j-3.5)*.244,0,-.63)
                art.rod(q,q+Vector3(-.32,0,1.27),.014,"865032",4)
            for k:int in 21:
                var q:=start.lerp(Vector3(-8.6,.065,3.4),rng.randf())
                fallen(q+Vector3(rng.randf_range(-.32,.32),0,0),.21,2.1+rng.randf()*.55,"BF862A" if k%3 else "92532F")
