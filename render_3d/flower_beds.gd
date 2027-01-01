extends Node3D
## Plugs of one species share two meshes, leafy and flowering. The beds
## share one mesh each. The translucent copy follows the player's aim.
const F:=preload("res://sim/field_garden.gd")
const V:=F.V
const J:=preload("res://render_3d/joinery.gd")
const U:=Vector3.UP
const COLOUR:Array[String]=["fffce4","ffca26","ad467c","df6899","f4eee0","ffca12","ffc73a","8e99ef","9251b6","f4cd4e","d46d9b","f27eb4"]
var copies:Array[MeshInstance3D]=[]
var cache:Dictionary[int,ArrayMesh]={}
var ghost:=MeshInstance3D.new()
var glaze:=StandardMaterial3D.new()

func _ready()->void:
    glaze.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    glaze.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    glaze.cull_mode=BaseMaterial3D.CULL_DISABLED
    ghost.material_override=glaze
    ghost.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    ghost.hide()
    add_child(ghost)

static func radial(angle:float)->Vector3:return Vector3(cos(angle),0,sin(angle))

static func leaf(m:J,p:Vector3,v:Vector3,width:float,colour:String)->void:
    var side:=v.cross(U).normalized()*width
    var mid:=p+v*.46
    var vein:=mid+U*width*.46
    for edge:Vector3 in [mid+side,mid-side]:
        m.tri(p,edge,vein,colour)
        m.tri(vein,edge,p+v,colour)

static func flower(m:J,k:int,head:Vector3)->void:
    var col:=COLOUR[k]
    if k in [6,7,10]:
        var n:=13 if k==10 else 5
        for j:int in n:
            var side:=radial(j*.68 if k==10 else j*2.51)
            var origin:=head-U*j*(.048 if k==10 else .012)
            var neck:=origin+side*.047
            m.rod(origin,neck,.006,"5a7333",5)
            var end:=neck+side*.035-U*.075
            m.cone(neck,end,.016,.038,col,6)
            m.cone(end,end-U*.009,.039,.032,"573853" if k!=6 else "f39220",6)
    elif k in [2,3,8]:
        for j:int in 22:
            var d:=radial(j*2.399)
            var base:=head+U*(.026*j if k==8 else .004*j)
            var tip:=base+d*(.044 if k==8 else .077*sin((j+1)*PI/24.))+U*(.074 if k==2 else .038)
            m.cone(base,tip,.023,.011 if k==2 else .019,col,5)
    elif k in [4,9]:
        for j:int in 15:
            var point:=head+radial(j*2.4)*sqrt(float(j))*.034+U*(.077+.009*sin(float(j)))
            m.rod(head,point,.004,"718b38",4)
            m.cone(point,point+U*.022,.022,.028,col,5)
    else:
        var n:=16 if k==0 else (12 if k==11 else 5)
        for j:int in n:
            var v:=radial(j*TAU/n)*(.059 if k==1 else .084)+U*(.052 if k==1 else .013)
            leaf(m,head,v,.008 if k==11 else (.016 if k==0 else .036),col)
        m.cone(head,head+U*.024,.034,.025,"db8d17",8)

static func specimen(m:J,k:int,open:bool)->void:
    var h:=F.HEIGHT[k]
    for stem:int in (2 if k==10 else 5):
        var d:=radial(stem*2.4)
        var root:=d*.067-U*.02
        var head:=root+d*(.033+stem*.041)+U*(h*(1.-.088*stem))
        m.rod(root,head,.008 if h<1. else .015,"476638",5)
        for j:int in 5:
            var p:=root.lerp(head,.12+.111*j)
            var out:=radial(j*2.38+stem)
            if k in [6,10]:p=root+U*.062
            var length:=.13 if k!=10 else .26
            if k in [1,3,9]:
                for a:int in (6 if k==9 else 3):leaf(m,p,radial(a*TAU/(6. if k==9 else 3.)+j)*length+U*.045,.012 if k==9 else .044,"629344")
            else:
                leaf(m,p,out*length+U*.056,.048 if k in [6,8,10] else .019,"699447" if j%2 else "437333")
                if k==4:
                    for a:int in 6:leaf(m,p+out*a*.017,out.rotated(U,1.36 if a%2 else -1.36)*.037+U*.03,.009,"567238")
        if open:flower(m,k,head)

static func build_bed(m:J,k:int)->void:
    if k==0:
        m.box(U*.085,Vector3(2.62,.54,1.71),"66452e")
        for signum:float in [-1.,1.]:
            for tier:int in 3:
                var h:=.038+.15*tier
                var tone:="987346" if tier==1 else "b08754"
                m.box(Vector3(1.334*signum,h,0),Vector3(.079,.145,1.83),tone)
                m.box(Vector3(0,h,.88*signum),Vector3(2.69,.145,.084),tone)
            for x:float in [-1.29,0.,1.29]:
                m.box(Vector3(x,.18,signum*.952),Vector3(.1,.55,.096),"705034")
                m.rod(Vector3(x,.32,.98*signum),Vector3(x,.32,1.012*signum),.019,"364440")
        return
    if k==1:
        m.rod(-U*.08,U*.37,.529,"323432",28)
        for j:int in 28:
            var dir:=radial(TAU*j/28.)
            m.prism(dir*.525+U*.028,dir*.525+U*.344,dir.cross(U)*.041,dir*.029,"44463e")
        m.cone(U*.29,U*.462,.29,.372,"b8643b",18)
        m.rod(U*.433,U*.474,.339,"63412d",18)
        return
    # Triangulate a single continuous mound, then lay the stones or the
    # exposed ends of buried branches against its surface.
    for ring:int in 9:
        for j:int in 32:
            var patch:Array[Vector3]=[]
            for corner:Vector2 in [Vector2(0,0),Vector2(0,1),Vector2(1,1),Vector2(1,0)]:
                var dir:=radial((j+corner.x)*TAU/32.)
                var d:=Vector2(dir.x,dir.z)*((ring+corner.y)/9.)*(Vector2(1.45,1.45) if k==2 else Vector2(1.55,.94))
                patch.append(Vector3(d.x,F.profile(k,d),d.y))
            var tone:="704932" if (ring+j)%4 else "805635"
            m.tri(patch[0],patch[1],patch[2],tone)
            m.tri(patch[0],patch[2],patch[3],tone)
    if k==2:
        for j:int in 62:
            var a:=sqrt(j/62.)*TAU*2.15
            var d:=radial(a)*(.07+sqrt(j/62.)*1.35)
            var foot:=d+U*F.profile(k,Vector2(d.x,d.z))
            m.cone(foot-U*.177,foot+U*.102,.151,.124,"ae9a7b" if j%3 else "83715e",6)
    else:
        for j:int in 5:
            var p:=Vector3(0,.068,j*.32-.64)
            var span:=Vector3.RIGHT*(1.61-absf(p.z)*.57)
            m.rod(p-span,p+span,.162,"5e3728",8)
            for side:float in [-1.,1.]:m.rod(p+span*side,p+span*side*1.009,.129,"bf925e",8)

func asset(k:int,open:bool)->ArrayMesh:
    var id:=k+(16 if open and k>=4 else 0)
    if not cache.has(id):
        var m:=J.new()
        if k<4:build_bed(m,k)
        else:specimen(m,k-4,open)
        cache[id]=m.bake()
    return cache[id]

func preview(k:int,p:Vector2,y:float,ok:bool)->void:
    ghost.visible=k>=0
    if k<0:return
    ghost.mesh=asset(k,true)
    ghost.position=V.point(p,y+.036)
    glaze.albedo_color=Color(.46,1.,.64,.49) if ok else Color(1.,.32,.21,.52)

func sync(f:F,time:int)->void:
    var count:=F.WILD.size()+f.rows.size()
    while copies.size()>count:
        var old:MeshInstance3D=copies.pop_back()
        old.queue_free()
    for i:int in count:
        if i==copies.size():
            var mesh:=MeshInstance3D.new()
            copies.append(mesh)
            add_child(mesh)
        var item:=copies[i]
        var wild:=i<F.WILD.size()
        var row:Array=[] if wild else f.rows[i-F.WILD.size()]
        var k:int=i+4 if wild else row[1]
        var p:Vector2=F.WILD[i] if wild else row[0]
        var born:int=0 if wild else row[2]
        item.visible=wild or time>=born
        if not item.visible:continue
        var scale_y:=1. if wild else F.size_at(k,born,time)
        var open:=k>=4 and scale_y>.79 and F.flowers(k,time)
        var model:=asset(k,open)
        if item.mesh!=model:item.mesh=model
        item.position=V.point(p,f.lift(p,time) if k>=4 else 0.)
        item.scale=Vector3(1.,scale_y,1.) if k<4 else Vector3.ONE*scale_y
