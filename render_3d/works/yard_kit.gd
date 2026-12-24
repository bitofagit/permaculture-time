extends "res://render_3d/joinery.gd"
## Local origin at ground below the tub, axle ahead (-Z), handles behind.
## These meshes are baked once. Animation only poses the articulated parts.
const GREEN:="246252"
const JADE:="397d67"
const RIM:="c99d56"
const ASH:="bd8145"
const IRON:="414c4b"
const STEEL:="97a6a1"
const AXLE:=Vector3(0,.267,-.572)
const HAND:=Vector3(.264,.855,.764)

# Leather palms, stitched cuffs and curled fingers close around the
# handle at the same point the sleeve is reaching for.
func glove(side:int)->ArrayMesh:
    var left:=float(side)
    rod(Vector3(0.,-.005,.065),Vector3(0.,.012,-.024),.061,"8d512a",10)
    rod(Vector3(0.,-.005,.08),Vector3(0.,-.005,.045),.068,"60432e",10)
    rod(Vector3(0.,-.005,.065),Vector3(0.,-.005,.053),.069,RIM,10)
    for j:int in 4:
        var x:=left*(-.04+.027*j)
        rod(Vector3(x,.038,-.008),Vector3(x,.043,-.052),.019,"ae6b36")
        rod(Vector3(x,.043,-.052),Vector3(x,-.006,-.063),.018,"975a33")
    rod(Vector3(-.036*left,.001,.014),Vector3(-.069*left,.017,-.032),.022,"c58144")
    return bake()

func tray()->ArrayMesh:
    var top:=[Vector3(-.373,.84,-.541),Vector3(.373,.84,-.541),Vector3(.36,.793,.325),Vector3(-.36,.793,.325)]
    var foot:=[Vector3(-.267,.483,-.293),Vector3(.267,.483,-.293),Vector3(.265,.483,.17),Vector3(-.265,.483,.17)]
    box(Vector3(0,.48,-.062),Vector3(.534,.046,.47),"1e5146")
    for n:int in 4:
        var a:Vector3=foot[n]
        var b:Vector3=foot[(n+1)%4]
        var c:Vector3=top[(n+1)%4]
        var d:Vector3=top[n]
        tri(a,b,c,GREEN)
        tri(c,d,a,GREEN)
        beam(d,c,.037,JADE)
        rod(d+Vector3.UP*.014,c+Vector3.UP*.014,.01,RIM)
        beam(a,d,.035,IRON)
        for j:int in 3:
            var t:=.21+.29*j
            var x:=a.lerp(b,t)
            var y:=d.lerp(c,t)
            beam(x.lerp(y,.13),x.lerp(y,.91),.024,JADE)
            box(y.lerp(x,.15),Vector3.ONE*.035,RIM)
    for side:int in [-1,1]:
        var start:=Vector3(.134*side,.256,-.655)
        var grip:=Vector3(HAND.x*side,HAND.y,HAND.z)
        beam(start,grip,.069,ASH)
        var axis:=(grip-start).normalized()
        rod(grip-.16*axis,grip+.077*axis,.042,"633c2b",10)
        for k:int in [-1,1]:
            var p:=grip+axis*(.058 if k==1 else -.154)
            rod(p,p+.016*axis,.043,RIM)
        var leg:=Vector3(.215*side,.035,.25)
        beam(leg,Vector3(.205*side,.50,.15),.043,IRON)
        beam(leg,Vector3(.18*side,.46,-.10),.037,IRON)
        box(leg,Vector3(.075,.046,.141),IRON)
        beam(Vector3(.27*side,.775,-.54),start,.038,JADE)
    rod(AXLE-Vector3.RIGHT*.175,AXLE+Vector3.RIGHT*.175,.034,IRON)
    return bake()

func wheel()->ArrayMesh:
    for j:int in 24:
        var a:=j*TAU/24.
        var b:=(j+1)*TAU/24.
        var u:=Vector3(0,cos(a),sin(a))
        var v:=Vector3(0,cos(b),sin(b))
        rod(u*.227,v*.227,.043,"282c2b",8)
        rod(u*.19,v*.19,.018,RIM,6)
        if j%2==0:rod(Vector3.ZERO,u*.19,.014,JADE,6)
    rod(-Vector3.RIGHT*.094,Vector3.RIGHT*.094,.071,GREEN,12)
    rod(-Vector3.RIGHT*.109,Vector3.RIGHT*.109,.044,RIM,12)
    return bake()

func fork()->ArrayMesh:
    # Shaft is +Y. Forged tines curve away towards -Z at the tips.
    rod(Vector3(0,-.45,0),Vector3(0,.55,0),.023,ASH,10)
    for j:int in 4:
        var x:=(j-1.5)*.084
        var a:=Vector3(x,-.465,0)
        var b:=Vector3(x*1.07,-.62,-.01)
        var c:=Vector3(x*1.04,-.752,-.045)
        rod(a,b,.014,IRON)
        rod(b,c,.011,STEEL)
        cone(c,Vector3(x,-.826,-.085),.011,.001,"d9ddcc")
    rod(Vector3(-.14,-.461,0),Vector3(.14,-.461,0),.024,IRON)
    cone(Vector3(0,-.46,0),Vector3(0,-.30,0),.037,.027,IRON)
    for j:int in [-1,1]:
        rod(Vector3(0,.486,0),Vector3(.086*j,.606,0),.021,GREEN)
    rod(Vector3(-.096,.61,0),Vector3(.096,.61,0),.026,"915128")
    for y:float in [-.305,.465]:
        rod(Vector3(0,y,0),Vector3(0,y+.028,0),.028,RIM)
    return bake()

# Rough-edged layers and a speckled crown replace a uniform scaling cube.
# Maturity removes identifiable stems and leaves and darkens the material.
func compost(phase:int)->ArrayMesh:
    var rng:=RandomNumberGenerator.new()
    rng.seed=270413
    var soils:Array[String]=["492d20","694129","543225","734836","482e25","382921","291f1a"]
    var bits:Array[String]=["c28c42","e4b955","ad7c36","ecd183","8a9e42","acba56"]
    var corners:=18
    var prev:=PackedVector3Array()
    for row:int in 6:
        var layer:=PackedVector3Array()
        var height:float=[0.,.26,.58,.82,.954,1.][row]
        var radius:float=[.99,.988,.958,.817,.52,.123][row]
        for j:int in corners:
            var a:=TAU*j/corners
            var x:=cos(a)
            var z:=sin(a)
            var q:=radius*rng.randf_range(.924,1.03)
            layer.append(Vector3(signf(x)*pow(absf(x),.69)*q,height+rng.randf_range(-.034,.034),signf(z)*pow(absf(z),.69)*q))
        for j:int in corners:
            var k:=(j+1)%corners
            var earth:=soils[clampi(rng.randi_range(0,2)+phase,0,6)]
            if row>0:
                var c:=bits[rng.randi_range(0,5)] if rng.randf()<.48-phase*.13 else earth
                tri(prev[j],prev[k],layer[k],c)
                tri(prev[j],layer[k],layer[j],earth)
            if row==5:tri(layer[j],layer[k],Vector3.UP,earth)
        prev=layer
    # Longer fibres are lost first, then small leaf fragments.
    for strand:int in maxi(0,36-12*phase):
        var a:=rng.randf()*TAU
        var v:=Vector3(cos(a),0.,sin(a))
        var r:=rng.randf_range(.11,.86)
        var base:=v*r+Vector3.UP*(1.04-.29*pow(r,3))
        var axis:=Vector3(-v.z,.23,v.x)
        beam(base-.19*axis,base+axis*rng.randf_range(.16,.36),.023,bits[strand%4])
        if strand%4==0:
            var tip:=base+.275*v+Vector3.UP*.097
            var vein:=base.lerp(tip,.54)+Vector3.UP*.057
            tri(base,vein-.129*axis,tip,"93ad47")
            tri(tip,vein+.129*axis,base,"6b9a38")
    for j:int in 110:
        var angle:=j*2.4
        var r:=sqrt(rng.randf())*.91
        var centre:=Vector3(cos(angle)*r,1.015-.35*pow(r,3),sin(angle)*r)
        var turn:=rng.randf()*TAU
        var v:=Vector3(cos(turn),rng.randf_range(-.12,.37),sin(turn))
        if rng.randf()<.82-phase*.21:
            var tip:=centre+v*rng.randf_range(.10,.28)
            tri(centre-v*.12,centre+Vector3(-v.z,.02,v.x)*.06,tip,bits[j%6])
            tri(centre-v*.12,centre-Vector3(-v.z,.02,v.x)*.029,tip,bits[(j+1)%6])
        else:
            var end:=centre+v*.08
            tri(centre-v*.065,centre+Vector3(-v.z,.062,v.x)*.068,end,soils[j%6])
            tri(centre-v*.065,centre-Vector3(-v.z,-.042,v.x)*.057,end,soils[(j+3)%6])
    return bake()
