extends Node3D
## One shared mesh for a broken ring of foam. The spray rises and
## falls along short arcs, then the same drops can play the next splash.
const J:=preload("res://render_3d/joinery.gd")
const R:=preload("res://sim/reach.gd")
var phase:=0.
var crest:Array[MeshInstance3D]=[]

func build()->void:
    var mesh:=J.new()
    for i:int in 28:
        var a:=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/28.)
        var b:=Vector3.RIGHT.rotated(Vector3.UP,(i+.8)*TAU/28.)
        mesh.tri(a,b,a*(.89+.05*sin(17.*i)),"b9efe4")
        mesh.tri(a*.95,b,b*.92,"e6faf4")
        if i%3!=0:
            var up:=a*(.74+.1*cos(6.*i))+Vector3.UP*(.17+.29*absf(cos(7.*i)))
            mesh.cone(up,up+Vector3.UP*.032,.026,.017,"b9e5dd",4)
    for i:int in 3:
        var ring:=MeshInstance3D.new()
        ring.mesh=mesh.bake()
        ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(ring)
        crest.append(ring)

func show_at(p:Vector2,splash:float,speed:float,dt:float,skip:bool)->void:
    var line:=R.waterline(p)
    visible=is_finite(line) and not skip
    if not visible:return
    position=Vector3(p.x,line+.027,p.y)
    var force:=smoothstep(.1,7.,absf(speed))
    phase=fposmod(phase+dt*(.79+force),1.)
    for i:int in crest.size():
        var t:=fposmod(phase+i/3.,1.)
        var radius:=.42+(.5+force*.38)*t
        var rise:=(.08+force*.83)*sin(t*PI)
        if splash>0.:
            radius=.67+(1.-splash)*(1.+i*.37)
            rise=splash*(1.-splash)*(6.2+i*1.55)
        crest[i].rotation.y=i*2.37
        crest[i].scale=Vector3(radius,maxf(.01,rise),radius)
        crest[i].position.y=.014*i-.08*smoothstep(.74,1.,t)
