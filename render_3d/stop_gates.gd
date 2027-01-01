extends RefCounted
## A lift bridge held open for navigation. The pivot, backstays and gate
## posts occupy the coping. Both towpaths pass beneath the balance frame.
const J:=preload("res://render_3d/joinery.gd")
const UP:=Vector3.UP
const X:=Vector3.RIGHT
const TIMBER:="875233"
const DARK:="50372A"
const IRON:="26343C"
const WHITE:="EADFC6"
const RED:="A34635"
const BRASS:="C6A057"

static func chain(m:J,a:Vector3,b:Vector3)->void:
    var d:=b-a
    var steps:=maxi(3,ceili(d.length()/.125))
    m.rod(a,b,.016,IRON,5)
    for j:int in steps:
        var p:=a+d*(float(j)/steps)
        var q:=p+d/steps
        var side:=X*.028 if j%2==0 else d.normalized().cross(X)*.027
        m.rod(p+side,q+side,.012,IRON,4)
        m.rod(p-side,q-side,.012,IRON,4)

static func bridge(m:J)->void:
    var hinge:=Vector3(0,.61,3.315)
    var along:=Vector3(0,.988,-.154).normalized()
    var normal:=Vector3(0,.154,.988).normalized()
    var end:=hinge+along*6.6
    # Slatted deck on three longitudinal bearers with diagonal bracing.
    for j:int in 33:
        var p:=hinge+along*(.096+j*.2)
        m.prism(p-X*1.36,p+X*1.36,along*.096,-normal*.058,TIMBER if j%3 else "A36E42")
    for x:float in [-1.114,0.,1.114]:
        var p:=hinge+X*x-normal*.14
        m.beam(p,p+along*6.61,.175,DARK)
    for i:int in 3:
        var p:=hinge+along*(i*2.2)-normal*.25
        var rail:=X*(1.14 if i%2==0 else -1.14)
        m.beam(p-rail,p+rail+along*2.2,.104,IRON)
    m.rod(hinge-X*1.89,hinge+X*1.89,.103,IRON)
    m.beam(end-X*1.35,end+X*1.35,.13,WHITE)
    var pivot:=Vector3(0,5.78,3.374)
    var tip:=Vector3(0,8.43,2.095)
    var heel:=Vector3(0,3.815,4.321)
    for s:float in [-1.,1.]:
        var dx:=X*s*1.62
        var foot:=Vector3(0,.391,3.375)+dx
        m.box(foot+UP*.113,Vector3(.68,.27,.385),IRON)
        m.beam(foot,pivot+dx,.277,WHITE)
        m.beam(foot+X*s*1.76,pivot+dx-UP*.68,.182,WHITE)
        m.box(foot+X*s*1.76+UP*.097,Vector3(.46,.224,.336),IRON)
        for y:float in [.33,1.63,4.86]:
            m.box(foot+UP*y,Vector3(.312,.194,.313),IRON)
        m.beam(heel+dx,tip+dx,.246,WHITE)
        m.beam(heel+dx-UP*.52,tip+dx-UP*.52,.138,TIMBER)
        for i:int in 5:
            var q:=heel.lerp(tip,i*.25)+dx
            m.beam(q,q-UP*.51,.122,IRON)
        m.rod(pivot+dx-X*.269,pivot+dx+X*.269,.196,IRON)
        m.rod(pivot+dx+X*s*.271,pivot+dx+X*s*.328,.102,BRASS)
        chain(m,tip+dx,end+X*s*1.27)
        var seat:=Vector3(1.185*s,.42,-3.342)
        m.box(seat+UP*.085,Vector3(.418,.174,.363),IRON)
        m.box(seat+UP*.185,Vector3(.276,.067,.243),DARK)
    m.beam(pivot-X*1.75,pivot+X*1.75,.255,WHITE)
    m.beam(tip-X*1.69,tip+X*1.69,.18,WHITE)
    for i:int in 4:
        m.box(heel-UP*(i*.194),Vector3(3.54,.181,.511),IRON if i%2==0 else RED)
    for s:float in [-1.,1.]:
        m.box(heel+X*s*1.16-UP*.288,Vector3(.14,.914,.568),WHITE)
    # A hand winch and retaining chain secure the bridge in its open position.
    var hub:=Vector3(1.64,1.534,3.357)
    m.rod(hub,hub+X*.519,.15,DARK)
    m.rod(hub+X*.45,hub+X*.519,.238,IRON)
    m.beam(hub+X*.51,hub+X*.51+UP*.298,.065,IRON)
    m.rod(hub+X*.51+UP*.298,hub+X*.746+UP*.298,.04,BRASS)
    var pulley:=pivot+X*1.958
    m.rod(pulley-X*.185,pulley+X*.037,.111,IRON)
    chain(m,hub+X*.333,pulley)
    chain(m,pulley,heel+X*1.682-UP*.392)

static func stop_gate(m:J,s:float)->void:
    # Both leaves lie parallel to the bank. Only the heel post, headstock
    # and paddle gear stand above the oak planking at normal water level.
    var wall:=Vector3(0,0,s)
    var heel:=Vector3(9.28,0,3.111*s)
    var end:=heel+X*3.863
    for j:int in 20:
        var p:=heel+X*(.101+j*.192)
        m.box(p+UP*.043,Vector3(.188,1.108,.119),TIMBER if j%3 else DARK)
    for y:float in [-.15,.511]:
        m.beam(heel+UP*y-wall*.084,end+UP*y-wall*.084,.145,DARK)
    m.beam(heel-wall*.159-UP*.22,end-wall*.159+UP*.473,.11,IRON)
    for p:Vector3 in [heel,end]:
        m.box(p+UP*.12,Vector3(.209,1.541,.224),DARK)
        m.box(p+UP*.845,Vector3(.234,.102,.253),IRON)
    var lever:=heel+UP*.774
    m.beam(lever-X*2.215,lever+X*2.77,.202,IRON)
    m.beam(lever-X*2.27,lever-X*1.33,.217,WHITE)
    m.box(lever+UP*.015,Vector3(.323,.241,.286),RED)
    m.rod(heel-UP*.2,heel+UP*.993,.088,IRON)
    m.rod(heel+UP*.977,heel+UP*1.026,.122,BRASS)
    var paddle:=heel+X*2.078
    m.box(paddle+UP*.182-wall*.172,Vector3(.629,.588,.105),IRON)
    m.box(paddle+UP*.193-wall*.234,Vector3(.488,.478,.044),RED)
    m.rod(paddle+UP*.293-wall*.178,paddle+UP*1.59-wall*.178,.034,IRON)
    var spindle:=paddle+UP*1.299-wall*.127
    m.box(spindle,Vector3(.303,.426,.181),IRON)
    m.rod(spindle-wall*.189,spindle+wall*.119,.115,BRASS)
    m.beam(spindle-wall*.178,spindle-wall*.178+X*.224,.045,IRON)
    m.rod(spindle-wall*.178+X*.224,spindle-wall*.295+X*.224,.036,WHITE)
    chain(m,end+UP*.756,end+UP*.511+X*.548+wall*.254)
    m.box(end+UP*.505+X*.549+wall*.263,Vector3(.146,.185,.132),IRON)

static func build()->Node3D:
    var n:=Node3D.new()
    n.name="Lift bridge and stop gates"
    var m:=J.new()
    bridge(m)
    for s:float in [-1.,1.]:stop_gate(m,s)
    var board:=Vector3(5.22,1.86,-6.232)
    for x:float in [-1.15,1.15]:
        m.box(board+X*x-UP*.637,Vector3(.114,1.78,.121),DARK)
    m.box(board,Vector3(3.31,.994,.104),BRASS)
    m.box(board,Vector3(3.223,.923,.119),"224743")
    var sign_text:=Label3D.new()
    sign_text.text="MOSSBECK   •   LIFT BRIDGE\nThe weights lift the deck for boats.\nStop gates isolate the canal for repairs."
    sign_text.font=preload("res://art/DMSans.ttf")
    sign_text.font_size=38
    sign_text.pixel_size=.0041
    sign_text.outline_size=2
    sign_text.position=board+Vector3.BACK*.068
    sign_text.modulate=Color(WHITE)
    sign_text.visibility_range_end=23.
    n.add_child(sign_text)
    var item:=MeshInstance3D.new()
    item.mesh=m.bake()
    n.add_child(item)
    return n
