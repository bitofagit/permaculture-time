extends "res://render_3d/joinery.gd"
## A fitted press at the foot of the bed. All the cabinet work, clothes and
## hardware share one mesh. Local +Z faces the rug. The same mesh is used
## for the editable Workshop snapshot and the live farmhouse.
const V:=preload("res://sim/valley.gd")
const OAK:="955d38"
const EDGE:="583424"
const HONEY:="c48546"
const GOLD:="ffce62"
const SAGE:="37685d"

func cabinet()->MeshInstance3D:
    var prop:=MeshInstance3D.new()
    prop.name="Wardrobe"
    prop.mesh=bake()
    var local:=V.WARDROBE-V.BARN
    prop.position=Vector3(local.x,0.,local.y)
    prop.rotation.y=-PI*.5
    return prop

func build()->void:
    # Enclose the original shallow shelves along this wall. The hanging
    # clothes and folded wool sit in the open half of the cabinet.
    box(Vector3(0,1.4,-.285),Vector3(1.28,2.45,.045),"392826")
    for side:int in [-1,1]:
        box(Vector3(side*.63,1.39,-.306),Vector3(.083,2.58,.626),EDGE)
        box(Vector3(side*.625,1.39,.025),Vector3(.092,2.48,.072),OAK)
        box(Vector3(side*.625,1.46,.068),Vector3(.022,2.26,.017),HONEY)
        for z:float in [-.51,-.05]:
            box(Vector3(side*.56,.153,z),Vector3(.15,.18,.16),EDGE)
    box(Vector3(0,.235,-.26),Vector3(1.37,.13,.67),OAK)
    box(Vector3(0,1.48,-.11),Vector3(.058,2.31,.302),OAK)
    for i:int in 3:
        box(Vector3(0,2.59+i*.061,-.26),Vector3(1.35+i*.04,.068,.667+i*.045),str([OAK,HONEY,EDGE][i]))
    for y:float in [.54,1.03,2.11]:
        box(Vector3(.309,y,-.1),Vector3(.565,.06,.294),HONEY)
    # A deep drawer below both bays and a framed, painted door.
    box(Vector3(0,.413,-.095),Vector3(1.161,.218,.27),EDGE)
    box(Vector3(0,.415,.046),Vector3(1.125,.176,.052),OAK)
    for x:float in [-.326,.326]:knob(x,.42,.076)
    box(Vector3(-.305,1.55,-.007),Vector3(.56,2.005,.095),OAK)
    for y:float in [1.035,2.02]:
        box(Vector3(-.305,y,.046),Vector3(.477,.89,.036),HONEY)
        box(Vector3(-.305,y,.069),Vector3(.438,.845,.032),SAGE)
        for side:int in [-1,1]:
            box(Vector3(-.305+side*.196,y,.086),Vector3(.012,.798,.01),"76a58a")
        box(Vector3(-.56,y,.083),Vector3(.094,.036,.021),EDGE)
    knob(-.071,1.442,.086)
    # Brass coat hanger inlaid on the top panel.
    var motif:Array[Vector2]=[Vector2(-.057,.12),Vector2(-.035,.163),Vector2(.02,.169),
        Vector2(.053,.135),Vector2(.047,.092),Vector2(0,.049),Vector2(0,.013),
        Vector2(-.164,-.086),Vector2(-.16,-.114),Vector2(.16,-.114),Vector2(.164,-.086),Vector2(0,.013)]
    for j:int in range(1,motif.size()):
        var a:=motif[j-1]
        var b:=motif[j]
        beam(Vector3(a.x-.305,a.y+1.94,.107),Vector3(b.x-.305,b.y+1.94,.107),.021,GOLD)
    # Folded blankets, a yellow work coat, blue shirt and garden boots.
    for i:int in 3:
        var x:=.309+.012*cos(i*3.)
        box(Vector3(x,2.19+i*.102,-.105),Vector3(.463,.099,.295),str(["b24237","f9e3ba","477c86"][i]))
        box(Vector3(x-.135,2.19+i*.102,.046),Vector3(.03,.098,.012),"fbd598")
    rod(Vector3(.024,2.007,-.107),Vector3(.59,2.007,-.107),.017,GOLD)
    for i:int in 4:
        var x:=.124+i*.125
        var bottom:=1.15+.045*(i%3)
        var cloth:String=["36608a","f2dfbb","b64431","f5ad26"][i]
        rod(Vector3(x,2.01,-.107),Vector3(x,1.905,-.107),.01,GOLD)
        beam(Vector3(x,1.921,-.107),Vector3(x,1.825,.031),.041,OAK)
        box(Vector3(x,(1.853+bottom)*.5,-.101),Vector3(.098,1.853-bottom,.233),cloth)
        beam(Vector3(x,1.826,.023),Vector3(x+.018,bottom+.076,.049),.079,cloth)
        box(Vector3(x+.016,bottom+.11,.062),Vector3(.087,.025,.08),EDGE)
    for x:float in [.195,.42]:
        rod(Vector3(x,.636,-.133),Vector3(x,.945,-.133),.089,SAGE,10)
        rod(Vector3(x,.913,-.133),Vector3(x,.955,-.133),.096,HONEY,10)
        box(Vector3(x,.642,-.051),Vector3(.184,.112,.314),SAGE)
        box(Vector3(x,.587,-.051),Vector3(.191,.035,.329),EDGE)

func knob(x:float,y:float,z:float)->void:
    var p:=Vector3(x,y,z)
    rod(p,p+Vector3.BACK*.039,.027,EDGE)
    rod(p+Vector3.BACK*.033,p+Vector3.BACK*.063,.037,GOLD,10)
