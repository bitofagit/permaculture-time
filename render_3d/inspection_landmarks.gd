extends RefCounted
## Fixed landmarks behind the play boundary give each walk a distinct
## skyline. All the timber, tile and leaves here share the yard's static
## surface. No extra lights, bodies or scene nodes are needed.
const J:=preload("res://render_3d/joinery.gd")

static func yard(b:J,region:int,index:int)->void:
    match region:
        1:
            for i:int in 4:
                front(b,Vector3(-11.+7*i,0,-13.705),i,3.5+i%3)
            for s:float in [-1.,1.]:
                for j:int in 10:
                    var p:=Vector3((j-4.5)*3.,.91,13.*s)
                    b.box(p,Vector3(3.,.069,.6),"E6AC72")
                    for k:int in 4:
                        b.box(p+Vector3(k*.75-1.12,-.108,-.292*s),Vector3(.73,.119,.028),"386662" if (k+j)%2 else "EEE2B2")
        2:
            var x:=-3.8 if index!=7 else 6.5
            tank(b,Vector3(x,0,-17.))
            if index==8:tank(b,Vector3(-.35,0,-17.))
            shed(b,Vector3(-21,0,-15),false)
            for i:int in 14:
                var p:=Vector3(18.+3.3*(i%7),-.2,2.25*floorf(i/7.)-6.)
                b.rod(p,p+Vector3.BACK*1.46,.99,"CA9F51",12)
                b.rod(p+Vector3.BACK*1.46,p+Vector3.BACK*1.49,.82,"D7B362",12)
                b.rod(p+Vector3.BACK*1.49,p+Vector3.BACK*1.5,.47,"C29B55",12)
        3:
            shed(b,Vector3(0,0,-17.1),true)
            var c:=Vector3(0,0,-13.71)
            b.box(c+Vector3.UP*.94,Vector3(6.,.12,1.31),"B57B4C")
            for i:int in 6:
                var q:=c+Vector3(i-2.5,0,0)
                b.box(q+Vector3.UP,Vector3(.91,.048,1.17),"693627")
                for j:int in 6:
                    var a:=q+Vector3(.24*sin(j*2.004),1.049,j*.17-.45)
                    b.rod(a,a+Vector3.RIGHT*.13,.041,"975332")
            for side:float in [-1.,1.]:
                for j:int in 4:
                    b.box(c+Vector3(j*1.9-2.85,.47,.49*side),Vector3(.118,.93,.12),"70503A")

static func front(b:J,p:Vector3,id:int,h:float)->void:
    # Painted door surrounds and a short arcade of shaded windows.
    var tint:="21625F" if id%2 else "30537A"
    for s:float in [-1.,1.]:
        b.box(p+Vector3(.652*s,1.,0),Vector3(.15,2.1,.19),"E8AC6D")
        var q:=p+Vector3(1.65*s,2.33,.02)
        b.box(q+Vector3(0,-.47,0),Vector3(.95,.12,.19),"EBB984")
        b.box(q+Vector3(0,.54,0),Vector3(1.03,.091,.43),"724329")
        for j:int in 5:
            b.box(q+Vector3((j-2)*.122,0,0),Vector3(.038,.92,.08),"BC8451")
    var point:=p+Vector3(0,2,0)
    for j:int in 12:
        var a:=Vector2.from_angle(j*PI/12.)
        var d:=Vector2.from_angle((j+1)*PI/12.)
        var u:=Vector3(a.x,a.y,0)*.587
        var v:=Vector3(d.x,d.y,0)*.587
        b.tri(point,point+u,point+v,tint)
        b.beam(point+u*1.1,point+v*1.1,.131,"E8B374" if j%2 else "F0CC90")
    b.box(p+Vector3(0,1,.012),Vector3(1.136,2.,.04),tint)
    b.box(p+Vector3(0,1,.047),Vector3(.031,2.02,.037),"112E3E")
    b.box(p+Vector3(0,h-.48,0),Vector3(5.71,.16,.14),"6E3E2D")
    for j:int in 16:
        var x:=(j-7.5)*.349
        b.box(p+Vector3(x,h-.48,.07),Vector3(.16,.154,.06),tint if j%2 else "F3D9A3")
    for j:int in 3:
        var q:=p+Vector3(-1.86+.6*j,0,.42+.14*sin(j))
        var axis:=Vector3.UP*(.74-.24*sin(j*4.2+id))
        b.cone(q,q+axis*.67,.162,.284,"A65837",9)
        b.cone(q+axis*.67,q+axis*.9,.284,.129,"CC7645",9)
        b.cone(q+axis*.9,q+axis,.129,.164,"854633",9)
        b.rod(q+axis,q+axis*1.02,.127,"392B25",10)

static func tank(b:J,p:Vector3)->void:
    b.rod(p,p+Vector3.UP*3.08,1.59,"789492",22)
    for i:int in 22:
        var q:=p+Vector3.UP*(.115+i*.143)
        b.rod(q,q+Vector3.UP*.056,1.615,"AABDB0" if i%7 else "506A67",22)
    b.cone(p+Vector3.UP*3.08,p+Vector3.UP*3.61,1.68,.19,"768F91",22)
    b.rod(p+Vector3.UP*3.6,p+Vector3.UP*3.73,.213,"4C6563")
    var tap:=p+Vector3(.37,.49,1.69)
    b.rod(tap-Vector3.BACK*.6,tap,.082,"944631")
    b.rod(tap,tap-Vector3.UP*.53,.083,"944631")
    for side:float in [-1.,1.]:
        var a:=p+Vector3(.824+side*.205,0,1.32)
        b.rod(a,a+Vector3.UP*3.53,.025,"48585A")
        for i:int in 10:
            b.rod(a+Vector3(0,i*.315+.27,0),a+Vector3(-.205*side,i*.315+.27,0),.022,"48585A")

static func shed(b:J,p:Vector3,tropical:bool)->void:
    var roof:="B74929" if tropical else "C0B8A4"
    var siding:="FFE2AE" if tropical else "923D28"
    var trim:="287570" if tropical else "4F3830"
    b.box(p+Vector3.UP*1.69,Vector3(8.,3.5,4.6),siding)
    for s:float in [-1.,1.]:
        var q:=p+Vector3(4.37*s,3.57,0)
        var apex:=p+Vector3.UP*5.48
        b.prism(q,apex,Vector3.BACK*3.12,Vector3.UP*.119,roof)
        b.beam(q+Vector3.BACK*3.12,apex+Vector3.BACK*3.12,.17,"F0C583")
        b.tri(p+Vector3(0,3.39,2.3),q+Vector3.BACK*2.3,apex+Vector3.BACK*2.3,siding)
        b.box(p+Vector3(2.6*s,1.91,2.34),Vector3(1.61,1.52,.13),trim)
        b.box(p+Vector3(2.6*s,1.91,2.415),Vector3(1.36,1.3,.06),"332E28")
        b.box(p+Vector3(2.6*s,1.91,2.451),Vector3(.07,1.35,.064),"E4B96E")
        b.box(p+Vector3(3.78*s,1.77,2.98),Vector3(.139,3.6,.156),trim)
        for j:int in 17:
            var a:=Vector3(0,.09,j*.375-3.)
            b.rod(q+a,apex+a,.074,"CF6640" if tropical else "918D85",4)
    b.box(p+Vector3(0,1.37,2.34),Vector3(2.,2.83,.18),trim)
    b.box(p+Vector3(0,1.37,2.45),Vector3(1.68,2.75,.082),"452F24")
    b.box(p+Vector3(0,3.38,2.62),Vector3(8.32,.18,1.01),trim)

static func crown(b:J,base:Vector3,h:float)->void:
    # Add irregular sprays of narrow grey-green leaves to mature mallees.
    # Diagnostic saplings remain open so the lean of each stem is legible.
    for i:int in 7:
        var a:=i*2.4+base.x*.38
        var d:=Vector3(cos(a),0,sin(a))
        var joint:=base+h*(d*(.13+.08*sin(i*1.42))+Vector3.UP*(.76+.14*sin(i*3.8)))
        b.rod(base+Vector3.UP*(.41*h),joint,h*.012,"997D60",4)
        var tint:="5A704D" if i%2 else "798754"
        for j:int in 7:
            var v:=d.rotated(Vector3.UP,j*2.4)
            var q:=joint+h*(v*.105+Vector3.UP*(.08*cos(j*1.8)))
            var u:=joint+h*(v*.19-Vector3.UP*(.087+.065*sin(j)))
            var side:=v.cross(Vector3.UP)*h*.068
            b.tri(joint,q+side,q-side,tint)
            b.tri(u,q-side,q+side,tint if j%2 else "8A9859")
