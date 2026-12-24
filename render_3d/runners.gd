extends "res://render_3d/joinery.gd"
## Short deterministic stem paths in root space. Sampled only when a
## growth band or support changes. No per-leaf nodes and no physics.
const V:=preload("res://sim/valley.gd")
const Z:=preload("res://sim/root_zone.gd")
const LEAF:="509344"
const STEM:="679047"

func blade(start:Vector3,axis:Vector3,crosswise:Vector3,colour:String,lobes:bool=false)->void:
    var tip:=start+axis
    var spine:=start+axis*.42+(crosswise.cross(axis)).normalized()*.009
    var last:=start
    for side:float in [-1.,1.]:
        last=start
        for j:int in 6:
            var length:float=[.04,.12,.34,.49,.58,1.][j]
            var width:float=([.84,.47,1.1,.56,.65,0.] if lobes else [.49,.85,1.,.9,.79,0.])[j]
            var next:=start+axis*length+crosswise*width*side
            tri(last,next,spine,colour if (j+int(side))%3 else Color(colour).lightened(.09).to_html(false))
            last=next
    beam(start,tip,.0033,"afc76a")

func flower(p:Vector3,r:float,colour:String)->void:
    for j:int in 5:
        var a:=Vector3.RIGHT.rotated(Vector3.UP,j*TAU/5.)
        var edge:=p+a*r+Vector3.UP*r*.57
        tri(p,edge+Vector3.UP.cross(a)*r*.52,edge-Vector3.UP.cross(a)*r*.52,colour)
    rod(p,p+Vector3.UP*r*.42,r*.24,"ffd053",5)

func bean(p:Vector2,progress:float,reach:float,up:Vector3)->ArrayMesh:
    var last:=Vector3.ZERO
    var start:=p.x*1.37+p.y*3.2
    var side:=Vector3.RIGHT.rotated(Vector3.UP,start)
    var backed:=up.is_finite()
    var count:=maxi(3,roundi(38.*reach/2.2))
    for j:int in range(1,count+1):
        var f:=j/float(count)
        var angle:=start+reach*f*14.
        var out:=Vector3.RIGHT.rotated(Vector3.UP,angle)
        var q:=out*.035
        if backed:
            var d:=Vector2(up.x,up.z).length()
            var bridge:=smoothstep(0.,maxf(.26,d*.81),reach*f)
            q+=Vector3(up.x,0,up.z)*bridge
            q.y=minf(up.y*.93,reach)*f+.066*sin(PI*f)
        else:
            var offset:=side*reach*f*.62+out*.047
            var at:=p+Vector2(offset.x,offset.z)
            q+=offset
            q.y=V.height(at.x,at.y)-V.height(p.x,p.y)+.094+.13*f+.062*sin(f*PI*3.)
        rod(last,q,.009 if j<count-1 else .006,STEM,5)
        last=q
        if j%3!=1:continue
        var size:=minf(1.,.22+.62*reach)*(.8+.2*sin(j*2.97+start))
        var joint:=q+out*.114*size+Vector3.UP*.072
        rod(q,joint,.005,STEM,4)
        for m:int in range(-1,2):
            var d:=out.rotated(Vector3.UP,m*1.21)
            blade(joint,(d*.168+Vector3.UP*.043)*size,Vector3.UP.cross(d)*.075*size,"328443" if m else "5aa33d")
        if progress>=3. and j>3:
            flower(joint,.043,"e45636")
            if progress>=4. and j%2:
                var tail:=joint+Vector3.DOWN*(.095+.096*(progress-4.))+out*.052
                cone(joint,tail,.014,.008,"9cbd45",6)
    return bake()

func trail(p:Vector2,amount:float,direction:float,ivy:bool,fruit:bool)->ArrayMesh:
    var wall:=Z.wall(p) if ivy else Vector2.INF
    var size:=.15 if ivy else .28
    var root:=V.point(p)
    for n:int in (5 if ivy else 3):
        var last:=Vector3.ZERO
        var bearing:=direction+TAU*n/(5. if ivy else 3.)
        var total:=amount*(2.25 if ivy else 1.78)*(.88+.12*cos(n*1.8))
        var count:=maxi(2,ceili(total/.125))
        for j:int in range(1,count+1):
            var d:=j*total/count
            var angle:=bearing+sin(d*3.+n)*.29
            var tip:=p+Vector2.from_angle(angle)*d
            var y:=.047
            var climbing:=false
            if wall.is_finite() and n<4:
                var line:=int(wall.x)
                var x:=p.x+(.3*n-.44)*d+.064*sin(6.*d+n)
                var z:=Z.Stone.WALLS[line]+(0. if not line else 2.8*sin(.16*x))
                var gap:=maxf(.01,absf(z-p.y)-.29)
                climbing=d>=gap and Z.Stone.wall_at(line,x)
                tip=Vector2(x,lerpf(p.y,z+wall.y*.29,minf(1.,d/gap)))
                if climbing:
                    y+=minf(1.04,d-gap)
                    tip.y-=clampf(d-gap-1.04,0.,.54)*wall.y
            var q:=V.point(tip,y)-root
            rod(last,q,.012 if ivy else .018,"79563c" if ivy else STEM,5)
            last=q
            var s:=-1. if j%2 else 1.
            var a:=Vector3(cos(angle),0,sin(angle)).rotated(Vector3.UP,s*1.2)
            var r:=size*clampf(.18+amount,.32,1.)*(.85+.13*sin(j*1.63+n))
            var joint:=q+(a*.47+Vector3.UP*.86)*r
            var direction3:=(a+Vector3.UP*.24)*r
            var across:=Vector3.UP.cross(a)*r*.74
            if climbing:
                joint=q+Vector3(.05*s,.018,.055*wall.y)
                direction3=Vector3(s*.83,-.72,0)*r
                across=Vector3(.72,.83,.08)*r*.69
            rod(q,joint,.006 if ivy else .012,STEM,4)
            blade(joint,direction3,across,("256044" if j%3 else "61904e") if ivy else LEAF,true)
            if not ivy and j==4 and fruit:flower(joint,.086,"ffac29")
    return bake()
