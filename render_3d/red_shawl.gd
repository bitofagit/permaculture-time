extends Node3D
## Gran's cottage. Every wall and worktop is also a climbable surface.
const V:=preload("res://sim/valley.gd")
const N:=preload("res://sim/neighbours.gd")
const J:=preload("res://render_3d/joinery.gd")
var roof:=MeshInstance3D.new()
var glow:=OmniLight3D.new()
var supper:=MeshInstance3D.new()

func build(slab:Callable)->void:
    var home:=N.AT[N.GRAN]
    position=V.point(home)
    var m:=J.new()
    var cap:=J.new()
    # The door faces the track north of the kitchen. Its wide opening
    # leaves room to bring the follow camera indoors.
    for j:int in 18:m.box(Vector3(j*.46-3.91,.016,0),Vector3(.45,.096,7.),"AA7E55" if j%3 else "976C4D")
    m.box(Vector3(0,1.26,-3.5),Vector3(8.5,3.7,.38),"D8C29A")
    slab.call(home+Vector2(0,-3.5),Vector2(8.5,.38),position.y+3.12)
    for s:float in [-1.,1.]:
        var x:=s*2.83
        m.box(Vector3(4.12*s,1.26,0),Vector3(.37,3.7,7.),"A08A70")
        m.box(Vector3(x,1.26,3.5),Vector3(2.94,3.7,.39),"A08A70")
        slab.call(home+Vector2(4.12*s,0),Vector2(.37,7.),position.y+3.12)
        slab.call(home+Vector2(x,3.5),Vector2(2.94,.39),position.y+3.12)
        for face:float in [-1.,1.]:
            var q:=Vector3(x,1.68,3.5+face*.22)
            m.box(q,Vector3(1.69,1.56,.077),"E8D5A1")
            for n:int in 6:
                m.box(q+Vector3((n%3-1)*.495,(floorf(n/3.)-.5)*.68,face*.06),Vector3(.44,.604,.07),"5E837A")
            for signum:float in [-1.,1.]:
                m.box(q+Vector3(.92*signum,.02,face*.1),Vector3(.33,1.78,.121),"9C4536")
        for n:int in 5:
            var a:=Vector3(s*(3.96-n*.065),.2+n*.596,3.732)
            m.box(a,Vector3(.48,.397,.136),"C0A78A")
        cap.prism(Vector3(0,5.31,0),Vector3(4.77*s,3.05,0),Vector3.BACK*4.18,Vector3.UP*.142,"3B4850")
        cap.tri(Vector3(4.28,3.,s*3.5),Vector3(-4.28,3.,s*3.5),Vector3(0,5.3,s*3.5),"9A8167")
        for n:int in 8:
            var edge:=Vector3(4.7*s,3.23,0).lerp(Vector3.UP*5.47,n*.125)
            cap.beam(edge-Vector3.BACK*4.18,edge+Vector3.BACK*4.18,.056,"57605E")
    cap.box(Vector3(2.7,4.3,-2.3),Vector3(.96,2.85,.91),"987454")
    cap.box(Vector3(2.7,5.77,-2.3),Vector3(1.17,.22,1.11),"D2C1A1")
    m.box(Vector3(0,2.91,3.5),Vector3(3.01,.4,.58),"5C4235")
    m.box(Vector3(1.34,1.34,2.29),Vector3(.16,2.68,2.47),"336057")
    slab.call(home+Vector2(1.34,2.29),Vector2(.17,2.47),position.y+2.68)
    # Range, kettle, painted dresser, jam jars, shawl and a woven mat.
    m.box(Vector3(2.61,.61,-2.52),Vector3(1.97,1.2,1.32),"30403C")
    slab.call(home+Vector2(2.61,-2.52),Vector2(1.97,1.32),position.y+1.23)
    m.rod(Vector3(2.85,1.,-2.61),Vector3(2.85,3.15,-2.61),.136,"333331")
    m.box(Vector3(2.61,.62,-1.84),Vector3(1.31,.51,.08),"B1582F")
    m.cone(Vector3(2.05,1.19,-2.31),Vector3(2.05,1.57,-2.31),.245,.154,"A86A38")
    m.box(Vector3(-2.35,1.18,-3.),Vector3(2.49,2.58,.56),"447066")
    slab.call(home+Vector2(-2.35,-3.),Vector2(2.49,.56),position.y+2.53)
    for n:int in 3:
        var q:=Vector3(-2.35,.66+n*.55,-2.58)
        m.box(q,Vector3(2.56,.074,.35),"D7B37F")
        for j:int in 7:
            var b:=q+Vector3((j-3)*.32,.062,0)
            m.rod(b,b+Vector3.UP*.29,.12,"843831" if (n+j)%3 else "CCA24D",9)
            m.rod(b+Vector3.UP*.29,b+Vector3.UP*.328,.131,"F3D7AC")
    for j:int in 15:m.box(Vector3(0,.08,j*.164-1.16),Vector3(2.89,.019,.163),"A74632" if j%4 else "DBAB73")
    m.rod(Vector3(-2.46,.05,.45),Vector3(-2.46,.84,.45),.109,"65412F")
    m.rod(Vector3(-2.46,.84,.45),Vector3(-2.46,.93,.45),1.04,"845639",16)
    slab.call(home+Vector2(-2.46,.45),Vector2(1.79,1.79),position.y+.93)
    for i:int in 3:
        var q:=Vector3(-2.46,.941,.45)+Vector3.BACK.rotated(Vector3.UP,TAU*i/3.)*.65
        m.rod(q,q+Vector3.UP*.035,.266,"EEE0B3",14)
        m.rod(q+Vector3.UP*.035,q+Vector3.UP*.043,.216,"618281",14)
    var meal:=J.new()
    meal.cone(Vector3.ZERO,Vector3.UP*.34,.24,.36,"422E2B",12)
    meal.rod(Vector3.UP*.34,Vector3.UP*.353,.319,"AE5432",12)
    supper.mesh=meal.bake()
    supper.position=Vector3(-2.46,.93,.45)
    add_child(supper)
    var house:=MeshInstance3D.new()
    house.mesh=m.bake()
    add_child(house)
    roof.mesh=cap.bake()
    add_child(roof)
    glow.position=Vector3(1.01,2.3,-.4)
    glow.light_color=Color("FFD09E")
    glow.omni_range=6.7
    glow.light_energy=1.45
    add_child(glow)

func update(p:Vector2,meals:int)->void:
    var delta:=(p-N.AT[N.GRAN]).abs()
    roof.visible=delta.x>4.2 or delta.y>4.
    glow.visible=delta.length()<16.
    supper.visible=meals>0
