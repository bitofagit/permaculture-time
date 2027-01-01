extends RefCounted
## The boat origin sits on the waterline. +X points towards the bow.
## The wharf origin sits on the coping with +Z inland.
const J:=preload("res://render_3d/joinery.gd")
const UP:=Vector3.UP
const INK:="202D36"
const IRON:="394750"
const BRASS:="DBAC51"
const WHITE:="F9E7BE"
const OAK:="98603B"
const WOOD:="66422F"
const NAMES:Array[String]=["WREN","MEADOWSWEET","GOLDEN PIPPIN"]
const PAINT:Array[String]=["134E49","214870","823836"]
const PANEL:Array[String]=["A72F29","7C2937","225A49"]
const ROOF:Array[String]=["DFCFA4","B76248","D9BC80"]

class Narrowboat:
    extends Node3D
    var hull:=Node3D.new()
    var wake:=MeshInstance3D.new()
    var spray:StandardMaterial3D
    var helm:=Node3D.new()
    var skipper:=Node3D.new()
    var style:=0

static func mesh(parent:Node3D,m:J,limit:=0.)->MeshInstance3D:
    var item:=MeshInstance3D.new()
    item.mesh=m.bake()
    item.visibility_range_end=limit
    parent.add_child(item)
    return item

static func letters(parent:Node3D,words:String,p:Vector3,angle:float,scale_px:float,limit:float)->void:
    var label:=Label3D.new()
    label.text=words
    label.font=preload("res://art/DMSans.ttf")
    label.font_size=42
    label.position=p
    label.rotation.y=angle
    label.pixel_size=scale_px
    label.modulate=Color(WHITE)
    label.outline_size=2
    label.visibility_range_end=limit
    parent.add_child(label)

# The gunwales sweep up toward the stem. Narrower lower stations give the
# stern and the bow a raked cutwater instead of a square floating platform.
static func sides(m:J,colour:String)->void:
    var stations:Array[Vector3]=[Vector3(-7.51,.71,.18),Vector3(-7.28,.69,.7),
        Vector3(-6.65,.63,1.01),Vector3(-5.3,.58,1.045),Vector3(4.95,.58,1.045),
        Vector3(6.28,.67,.93),Vector3(7.07,.79,.59),Vector3(7.55,.91,.085)]
    for sign_z:float in [-1.,1.]:
        var last_top:=Vector3.ZERO
        var last_foot:=Vector3.ZERO
        for i:int in stations.size():
            var p:=stations[i]
            var a:=Vector3(p.x,p.y,p.z*sign_z)
            var b:=Vector3(p.x*.982,-.34,p.z*.89*sign_z)
            if i>0:
                var back:=Vector3(last_top.x,last_top.y,0)
                var centre:=Vector3(a.x,a.y,0)
                if sign_z>0.:
                    m.tri(back,centre,a,IRON)
                    m.tri(back,a,last_top,IRON)
                    m.tri(last_foot,last_top,b,INK)
                    m.tri(last_top,a,b,INK)
                else:
                    m.tri(back,a,centre,IRON)
                    m.tri(back,last_top,a,IRON)
                    m.tri(last_foot,b,last_top,INK)
                    m.tri(last_top,b,a,INK)
                m.beam(last_top,a,.058,colour)
                m.beam(last_top.lerp(last_foot,.095),a.lerp(b,.095),.044,WHITE)
                m.beam(last_top.lerp(last_foot,.39),a.lerp(b,.39),.053,IRON)
            last_top=a
            last_foot=b
    m.box(Vector3(-7.47,.36,0),Vector3(.095,.69,.36),INK)
    m.box(Vector3(7.5,.44,0),Vector3(.13,.92,.17),INK)
    for side:float in [-1.,1.]:
        var x:=7.55*side
        var h:=.64 if side>0. else .48
        m.rod(Vector3(x-.19*side,h+.04,0),Vector3(x+.19*side,h-.03,0),.17,"423733")
        for k:int in 3:
            var offset:=x+side*(-.13+.10*k)
            m.rod(Vector3(offset,h+.019,0),Vector3(offset+side*.024,h+.012,0),.176,"796454")
        for s:float in [-1.,1.]:
            m.rod(Vector3(x,h,0),Vector3(6.98*side,h+.16,.48*s),.021,WOOD)
            var p:=Vector3(6.27*side,.68,.68*s)
            m.rod(p,p+UP*.15,.042,INK)
            m.rod(p+UP*.13,p+UP*.16,.068,BRASS)
    # The forward well has seats, a hatch, a coil of rope and a stem light.
    for s:float in [-1.,1.]:
        m.box(Vector3(5.5,.8,s*.83),Vector3(1.76,.39,.092),colour)
        m.box(Vector3(5.48,.98,s*.77),Vector3(1.71,.06,.23),OAK)
    m.box(Vector3(6.32,.77,0),Vector3(.77,.19,1.53),colour)
    m.box(Vector3(6.32,.88,0),Vector3(.8,.079,1.54),OAK)
    for k:int in 3:
        m.rod(Vector3(6.32,.928+.032*k,.28),Vector3(6.32,.957+.032*k,.28),.19-.024*k,"D8BE88",10)
    m.rod(Vector3(7.15,.79,0),Vector3(7.15,1.11,0),.037,INK)
    m.rod(Vector3(7.07,1.1,0),Vector3(7.22,1.1,0),.099,BRASS)
    m.rod(Vector3(7.21,1.1,0),Vector3(7.24,1.1,0),.075,WHITE)

static func flowers(m:J,p:Vector3,shade:String)->void:
    m.cone(p,p+UP*.18,.1,.148,"A95534")
    m.rod(p+UP*.155,p+UP*.192,.162,"D78655")
    for i:int in 6:
        var v:=Vector3(cos(i*2.4),0,sin(i*2.4))
        var tip:=p+UP*(.293+.038*(i%3))+v*.137
        m.cone(p+UP*.17,tip,.058,.028,"4E7739",4)
        m.rod(tip,tip+UP*.055,.062,shade if i%3!=0 else "FFDA73",5)

static func cabin(n:Narrowboat,m:J)->void:
    var c:=PAINT[n.style]
    var accent:=PANEL[n.style]
    var top:=ROOF[n.style]
    m.box(Vector3(-.12,1.26,0),Vector3(9.98,1.37,1.76),c)
    m.box(Vector3(-.12,1.96,0),Vector3(10.19,.096,1.91),top)
    m.box(Vector3(-.12,2.018,0),Vector3(10.16,.057,1.35),top)
    for z:float in [-1.,1.]:
        var out:=Vector3.BACK*z
        m.box(Vector3(-.12,.685,z*.9),Vector3(10.,.128,.06),accent)
        for y:float in [.78,1.78]:
            m.box(Vector3(-.12,y,z*.888),Vector3(9.9,.031,.028),BRASS)
        m.box(Vector3(-.12,1.88,z*.897),Vector3(10.04,.078,.053),accent)
        m.box(Vector3(-.12,2.042,z*.83),Vector3(10.18,.08,.077),c)
        # One signboard, two brass deadlights and four sash windows.
        var sign_at:=Vector3(-3.75,1.3,z*.89)
        m.box(sign_at,Vector3(2.44,.846,.024),BRASS)
        m.box(sign_at+out*.016,Vector3(2.38,.783,.029),accent)
        letters(n.hull,NAMES[n.style],sign_at+out*.038,0. if z>0. else PI,.0047,54.)
        for k:int in 2:
            var p:=Vector3(-1.96+k*1.01,1.33,z*.88)
            m.rod(p,p+out*.071,.278,BRASS,12)
            m.rod(p+out*.07,p+out*.082,.212,"243D47",12)
            m.rod(p+out*.081+UP*.028,p+out*.084+UP*.028,.165,"638697",10)
            var rose:=sign_at+out*.04+UP*(.239 if k==0 else -.239)
            m.rod(rose,rose+out*.012,.067,BRASS,6)
            for s:float in [-1.,1.]:
                m.beam(rose+Vector3(s*.081,0,0),rose+Vector3(s*.46,0,0),.023,WHITE)
        for j:int in 4:
            var p:=Vector3(.05+1.205*j,1.355,z*.89)
            m.box(p,Vector3(.944,.661,.04),WHITE)
            m.box(p+out*.024,Vector3(.85,.568,.043),"294654")
            m.box(p+out*.046+UP*.072,Vector3(.826,.382,.02),"678B9B")
            m.box(p+out*.066+UP*.114,Vector3(.856,.03,.026),BRASS)
            m.box(p+out*.069,Vector3(.032,.569,.025),WHITE)
        for x:float in [-4.49,-.31,4.29]:
            var p:=Vector3(x,.66,z*.999)
            m.rod(p,p-UP*.21,.019,WOOD)
            m.cone(p-UP*.177,p-UP*.531,.077,.079,INK)
        # Three-panel doors at the ends of the accommodation.
        var end:=Vector3(-.12+z*5.,1.27,0)
        m.box(end,Vector3(.052,1.31,.898),WHITE)
        m.box(end+Vector3.RIGHT*z*.036,Vector3(.048,1.26,.82),accent)
        for side:float in [-1.,1.]:
            var mid:=end+Vector3(.074*z,.263,.195*side)
            m.box(mid,Vector3(.034,.515,.316),"435E66")
            m.box(mid-UP*.685,Vector3(.035,.458,.299),c)
    var chimney:=Vector3(-3.96,2.04,.38)
    m.rod(chimney,chimney+UP*.435,.088,INK)
    m.rod(chimney+UP*.32,chimney+UP*.367,.099,BRASS)
    m.cone(chimney+UP*.422,chimney+UP*.47,.143,.086,IRON)
    for i:int in 4:
        var base:=Vector3(-2.45+i*1.93,2.045,.08)
        m.rod(base,base+UP*.098,.084,IRON)
        m.cone(base+UP*.098,base+UP*.158,.157,.065,BRASS)
    for j:int in 3:
        flowers(m,Vector3(3.71+j*.37,2.047,-.45),"E74E4D" if n.style!=1 else "AD79DC")
    m.box(Vector3(-1.35,2.111,-.46),Vector3(2.42,.128,.252),OAK)
    for j:int in 6:
        m.cone(Vector3(-2.33+j*.386,2.16,-.46),Vector3(-2.33+j*.386,2.34,-.46),.111,.035,"567842",5)

static func steering(n:Narrowboat)->void:
    var bar:=J.new()
    n.helm.position=Vector3(-7.12,.67,0)
    bar.rod(Vector3.ZERO,Vector3(.1,.68,0),.042,INK)
    bar.rod(Vector3(.1,.68,0),Vector3(1.16,.68,0),.028,BRASS)
    bar.rod(Vector3(.91,.68,0),Vector3(1.21,.68,0),.039,OAK)
    n.hull.add_child(n.helm)
    mesh(n.helm,bar)
    n.hull.add_child(n.skipper)
    if n.style==2:return
    var person:=J.new()
    var coat:="B68B2F" if n.style==0 else "385364"
    var skin:="BF8968" if n.style==0 else "81513D"
    n.skipper.position=Vector3(-6.19,.657,-.385)
    for side:float in [-1.,1.]:
        var foot:=Vector3(side*.12,.06,side*.105)
        person.box(foot+Vector3.RIGHT*.074,Vector3(.25,.128,.121),INK)
        person.rod(foot,Vector3(0,.82,side*.095),.087,"394455")
        var hand:=Vector3(.157,.76,.366) if side>0. else Vector3(.18,.908,-.232)
        var elbow:=Vector3(-.028,1.021,.239*side)
        person.beam(Vector3(0,1.28,.172*side),elbow,.146,coat)
        person.beam(elbow,hand,.119,coat)
        person.rod(hand,hand+Vector3.RIGHT*.115,.057,skin)
    person.cone(Vector3(0,.76,0),Vector3(0,1.339,0),.244,.211,coat)
    person.rod(Vector3(0,1.292,0),Vector3(0,1.394,0),.184,PANEL[n.style])
    person.cone(Vector3(.027,1.375,0),Vector3(.027,1.625,0),.111,.141,skin)
    person.box(Vector3(.151,1.49,0),Vector3(.068,.061,.061),skin)
    person.rod(Vector3(.041,1.604,0),Vector3(.041,1.639,0),.195,INK)
    person.cone(Vector3(.021,1.636,0),Vector3(.021,1.73,0),.144,.102,IRON)
    mesh(n.skipper,person,108.)

static func foam(n:Narrowboat)->void:
    var m:=J.new()
    for s:float in [-1.,1.]:
        for i:int in 12:
            var t:=float(i)/12.
            var p:=Vector3(-6.74-6.9*t,.029,(.932+.953*t)*s)
            var end:=p+Vector3(-.33-.18*cos(i*1.58),0,.059*s)
            m.tri(p,end,end+Vector3(.15,0,.096*s), "BBE7D9")
            var q:=Vector3(7.42-4.38*t,.028,(.37+.92*sqrt(t))*s)
            m.tri(q,q+Vector3(-.335,0,.095*s),q+Vector3(-.113,0,.128*s),"D6EBDF")
    n.wake.mesh=m.bake()
    var mat:=n.wake.mesh.surface_get_material(0) as StandardMaterial3D
    mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    n.spray=mat
    n.wake.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    n.wake.visibility_range_end=81.
    n.add_child(n.wake)

static func boat(style:int)->Node3D:
    var n:=Narrowboat.new()
    n.style=posmod(style,3)
    n.name=NAMES[n.style].capitalize()
    n.add_child(n.hull)
    var hull:=J.new()
    sides(hull,PAINT[n.style])
    cabin(n,hull)
    mesh(n.hull,hull)
    steering(n)
    foam(n)
    sync(n,0.,0.)
    return n

static func sync(node:Node3D,elapsed:float,speed:float)->void:
    var n:=node as Narrowboat
    if n==null:return
    var phase:=elapsed+n.style*2.57
    var power:=smoothstep(.035,1.18,absf(speed))
    n.hull.position.y=.017*sin(phase*1.21)
    n.hull.rotation.x=.011*cos(phase*1.48)
    n.hull.rotation.z=.0024*sin(phase*.93)
    n.helm.rotation.y=.107*sin(phase*.67)*power
    n.skipper.rotation.y=n.helm.rotation.y*.72
    n.wake.visible=power>.01
    n.spray.albedo_color.a=.54*power
    n.wake.position.x=-.138*sin(phase*4.)

# Two-storey brick transhipment shed with a slate ridge, inset sash
# windows and strap hinges. The loading doors face the towpath.
static func storehouse(n:Node3D,m:J)->void:
    var brick:="99543C"
    var sandstone:="CFAB79"
    var blue:="254D57"
    var roof:="444B56"
    m.box(Vector3(-7,2.94,7.5),Vector3(12,6.12,8),brick)
    m.box(Vector3(-7,.18,7.5),Vector3(12.12,.41,8.12),"706151")
    m.box(Vector3(-7,3.27,7.5),Vector3(12.13,.166,8.13),sandstone)
    for x:float in [-13.,-1.]:
        m.tri(Vector3(x,6.,3.5),Vector3(x,6.,11.5),Vector3(x,8.47,7.5),brick)
        var facing:=1. if x> -7. else -1.
        var p:=Vector3(x,6.71,7.5)
        m.rod(p,p+Vector3.RIGHT*.09*facing,.51,sandstone,12)
        m.rod(p,p+Vector3.RIGHT*.12*facing,.413,INK,12)
        m.box(p+Vector3.RIGHT*.136*facing,Vector3(.048,.81,.058),WHITE)
        m.box(p+Vector3.RIGHT*.136*facing,Vector3(.05,.058,.81),WHITE)
        for z:float in [3.5,11.5]:
            for i:int in 13:
                m.box(Vector3(x,.254+i*.455,z),Vector3(.36 if i%2==0 else .52,.395,.388),sandstone)
    for face:float in [-1.,1.]:
        var front:=Vector3(0,0,face)
        var z:=7.5+4.*face
        var ridge:=Vector3(-7,8.47,7.5)
        var eaves:=Vector3(-7,5.849,7.5+face*4.38)
        m.prism(ridge,eaves,Vector3.RIGHT*6.38,UP*(-.099*face),roof)
        m.box(eaves,Vector3(12.85,.222,.184),IRON)
        for k:int in 8:
            m.box(ridge.lerp(eaves,(k+.5)/8.)+UP*.1,Vector3(12.73,.041,.051),"5B6470")
        for x:float in [-11.37,-9.39,-4.61,-2.63]:
            for h:float in [1.86,4.71]:
                var q:=Vector3(x,h,z)
                m.box(q+front*.036,Vector3(1.21,1.72,.118),sandstone)
                m.box(q+front*.104,Vector3(1.03,1.51,.044),INK)
                m.box(q+front*.125,Vector3(.943,1.407,.036),"537583")
                m.box(q+front*.162,Vector3(.058,1.412,.04),WHITE)
                for height:float in [-.245,.245]:
                    m.box(q+front*.162+UP*height,Vector3(.965,.044,.04),WHITE)
                m.box(q+front*.07-UP*.86,Vector3(1.379,.114,.292),sandstone)
        var gate:=Vector3(-7,1.513,z)
        m.box(gate,Vector3(3.58,3.068,.3),WOOD)
        for j:int in 12:
            m.box(gate+Vector3(-1.513+j*.275,0,.174*face),Vector3(.261,2.94,.093),blue)
        for side:float in [-1.,1.]:
            var low:=gate+front*.242+Vector3(side*1.55,-1.201,0)
            m.beam(low,gate+front*.242+Vector3(.12*side,1.18,0),.088,"46757B")
            for h:float in [-1.18,1.18]:
                m.box(gate+front*.26+Vector3(side*.839,h,0),Vector3(1.585,.105,.128),IRON)
        var sign_at:=Vector3(-7,4.67,z)+front*.14
        m.box(sign_at,Vector3(3.28,1.372,.254),sandstone)
        m.box(sign_at+front*.088,Vector3(3.124,1.228,.153),blue)
        letters(n,"MOSSBECK\nWHARF",sign_at+front*.177,0. if face>0. else PI,.009,75.)
    m.box(Vector3(-7,8.537,7.5),Vector3(12.84,.192,.242),IRON)
    m.box(Vector3(-11.33,8.09,8.49),Vector3(.94,2.683,.717),brick)
    m.box(Vector3(-11.33,9.421,8.49),Vector3(1.12,.179,.845),sandstone)
    for x:float in [-11.55,-11.13]:
        m.cone(Vector3(x,9.487,8.49),Vector3(x,9.99,8.49),.163,.144,"B56D49")

static func crane(m:J)->void:
    var origin:=Vector3(5,0,4)
    var head:=origin+Vector3(-1.4,5.46,-5.3)
    var top:=origin+UP*5.48
    var foot:=origin+UP*1.44
    m.rod(origin,origin+UP*.432,.739,"706456",12)
    m.cone(origin+UP*.4,top,.324,.185,IRON)
    m.beam(foot,head,.412,OAK)
    m.beam(foot+UP*2.,foot.lerp(head,.62),.206,WOOD)
    m.beam(top,head,.138,IRON)
    for i:int in 3:
        var p:=origin+UP*(.58+i*1.47)
        m.rod(p,p+UP*.207,.363-i*.042,INK)
    var winch:=origin+Vector3(0,1.62,.418)
    m.rod(winch-Vector3.RIGHT*.514,winch+Vector3.RIGHT*.514,.239,WOOD)
    for s:float in [-1.,1.]:
        var ax:=winch+Vector3.RIGHT*s*.5
        m.rod(ax,ax+Vector3.RIGHT*s*.071,.38,IRON,10)
        m.rod(head,head+Vector3.RIGHT*s*.282,.328,INK,10)
        m.rod(head,head+Vector3.RIGHT*s*.358,.1,BRASS)
        m.rod(ax+Vector3.UP*.272,top+Vector3.RIGHT*s*.175,.027,INK)
    m.rod(top+UP*.23,head+UP*.256,.027,INK)
    var hook:=head-UP*1.334
    m.rod(head,hook,.035,INK)
    m.rod(hook,hook-UP*.307,.123,BRASS)
    m.beam(hook-UP*.29,hook+Vector3(.127,-.502,0),.065,INK)
    m.beam(hook+Vector3(.127,-.502,0),hook+Vector3(.232,-.328,0),.065,INK)

static func wharf()->Node3D:
    var n:=Node3D.new()
    n.name="Mossbeck Wharf"
    var m:=J.new()
    storehouse(n,m)
    crane(m)
    for i:int in 10:
        var p:=Vector3(-18.+i*4.,0,.279)
        m.rod(p,p+UP*.405,.134,IRON)
        m.rod(p+UP*.353,p+UP*.455,.192,INK)
        m.rod(p+UP*.271,p+UP*.319,.139,WHITE)
    for k:int in 5:
        var foot:=Vector3(10.36+k*1.242,0,6.3)
        for j:int in (1+k%3):
            var p:=foot+UP*(.49+.993*j)
            m.box(p,Vector3(1.139,.973,1.31),OAK)
            for s:float in [-1.,1.]:
                m.box(p+UP*s*.406,Vector3(1.21,.119,1.38),WOOD)
                m.beam(p+Vector3(-.478,-.415,s*.667),p+Vector3(.478,.415,s*.667),.08,"D39D5F")
        var barrel:=foot+Vector3(.07,0,-1.592)
        m.cone(barrel,barrel+UP*.52,.346,.41,WOOD,10)
        m.cone(barrel+UP*.52,barrel+UP*1.047,.41,.346,OAK,10)
        for h:float in [.107,.465,.868]:
            m.rod(barrel+UP*h,barrel+UP*(h+.079),.438-.12*absf(.47-h),IRON,10)
    for x:float in [-12.1,-2.,11.,13.,15.]:
        flowers(m,Vector3(x,0.,3.01),"EC7460")
    mesh(n,m)
    return n
