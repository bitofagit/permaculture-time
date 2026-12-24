extends "res://render_3d/joinery.gd"
## Cabbages share one mesh from farm to packing table. Wrapping each
## leaf around a smaller core gives the outer edges a ragged silhouette.
const BLADES:Array[String]=["366647","588351","71a153","9abc62","c7d681"]
const RIBS:Array[String]=["87a868","acd079","cadd89","deeb9d","edf2b1"]
func leaf_point(i:int,u:float,v:float)->Vector3:
    var a:=2.4*i+v*(1.14-.23*u)
    var rad:=(.149-.0038*i)*(1.-.13*absf(v))*(.52+.51*sin(u*PI))
    rad+=.012*sin(v*10.+i)*u
    var height:=-.105+(.153+.011*i)*u-.049*absf(v)*u
    return Vector3(sin(a)*rad,height,cos(a)*rad)

func build()->void:
    cone(Vector3.DOWN*.121,Vector3.UP*.051,.046,.099,"87b469",12)
    cone(Vector3.UP*.051,Vector3.UP*.107,.099,.051,"cddf8b",12)
    for i:int in 10:
        var layer:=i>>1
        for s:int in 5:
            var h:=s*.2
            for j:int in 6:
                var u:=(j-3)/3.
                var a:=leaf_point(i,h,u)
                var b:=leaf_point(i,h+.2,u)
                var c:=leaf_point(i,h+.2,u+1./3.)
                var d:=leaf_point(i,h,u+1./3.)
                tri(a,b,c,BLADES[layer])
                tri(a,c,d,BLADES[layer])
                if s==4:rod(b,c,.0019,RIBS[layer],4)
                if j==3:rod(a,b,.0048-.003*h,RIBS[layer],5)

static func seat(i:int)->Vector3:
    if i>=4:return Vector3(0,.87,-.242+.29*(i-4))
    return Vector3(-.152+.304*(i%2),.647,-.245+.303*(i>>1))
