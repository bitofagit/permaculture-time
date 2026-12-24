"""Original small-batch meshes, run with Blender -b -t 4 -P tools/craft.py."""
import bpy, os, random as R, math as m
from mathutils import Vector as V
from math import sin,cos,pi
OUT=os.path.abspath(os.path.join(os.path.dirname(__file__),'../art'))
R.seed(1446)
bpy.ops.wm.read_factory_settings(use_empty=True)
r=R.uniform
def color(x,f=1.0):
    if isinstance(x,str): x=tuple(((int(x[k:k+2],16)/255+.055)/1.055)**2.4 for k in (0,2,4))
    return tuple(min(1,max(0,c*f)) for c in x[:3])
def clear():
    global pts,faces,colors
    pts=[];faces=[];colors=[]
clear()
def face(points,shade,center=None):
    points=list(map(V,points))
    if center is not None and (points[1]-points[0]).cross(points[2]-points[0]).dot(points[0]-V(center))<0:
        points.reverse()
    i=len(pts); pts.extend(points)
    faces.append(tuple(range(i,i+len(points))))
    colors.append(color(shade))
def loft(p,rings,shade,n=9,rough=0,change=0.08,ang=0):
    p=V(p); prev=None
    for y,w,d in rings:
        ring=[]
        for j in range(n):
            a=2*pi*j/n+ang
            f=1+r(-rough,rough)
            ring.append(p+V((w*f*cos(a),y+rough*r(-w,w)*.5,d*f*sin(a))))
        if prev:
            for j in range(n):
                f=1+r(-change,change)
                face([prev[j-1],ring[j-1],ring[j],prev[j]],color(shade,f))
        else: face(ring,shade)
        prev=ring
    face(ring[::-1],shade)
def oval(p,s,c,n=8,k=5,rough=.04,change=.08):
    w,h,d=s
    loft(p,[(h*sin(t),w*cos(t),d*cos(t)) for t in [-1.48+2.96*i/k for i in range(k+1)]],c,n,rough,change)
def cheek_paint(cx,cy,rx,ry,shade):
    """Cut an oval of colour into the actual face, with no raised decal.

    Call immediately after the head oval. Work in its front projection and
    interpolate the third coordinate on each existing triangle. The skin
    and paint share edges, depth and lighting even in a side view.
    """
    from mathutils.geometry import tessellate_polygon
    original=[([pts[i] for i in poly],tone) for poly,tone in zip(faces,colors)]
    clear()
    def emit(ring,tone):
        if len(ring)<3:return
        # Tiny slivers at a clipping plane are not visible at game scale.
        for j in range(1,len(ring)-1):
            tri=[ring[0],ring[j],ring[j+1]]
            if (tri[1]-tri[0]).cross(tri[2]-tri[0]).length_squared>1e-19:
                face(tri,tone)
    for poly,tone in original:
        side=1 if sum(q.x for q in poly)>0 else -1
        x=side*cx
        if (max(q.z for q in poly)>-.025 or min(q.x for q in poly)>x+rx
                or max(q.x for q in poly)<x-rx or min(q.y for q in poly)>cy+ry
                or max(q.y for q in poly)<cy-ry):
            face(poly,tone)
            continue
        for triangle in tessellate_polygon([poly]):
            rest=[poly[i] for i in triangle]
            for j in range(18):
                if len(rest)<3:break
                angle=j*pi/9
                normal=V((cos(angle)/rx,sin(angle)/ry,0))
                limit=normal.dot(V((x,cy,0)))+1
                inside,outside=[],[]
                for k,q in enumerate(rest):
                    last=rest[k-1]
                    u=normal.dot(last)-limit
                    v=normal.dot(q)-limit
                    if (u>0)!=(v>0):
                        cut=last.lerp(q,u/(u-v))
                        inside.append(cut)
                        outside.append(cut)
                    (outside if v>0 else inside).append(q)
                emit(outside,tone)
                rest=inside
            emit(rest,shade)

def preserve_palette_sequence():
    # The former cheek oval consumed two draws per ring point plus one
    # per side panel. Preserve all subsequent hair, clothing and set seeds.
    for _ in range(2*8*6+8*5):R.random()

def bar(a,b,w,d,c,n=7):
    a=V(a);b=V(b);axis=(b-a).normalized()
    u=axis.cross(V((0,1,0)) if abs(axis.y)<.95 else V((0,0,1))).normalized()
    v=axis.cross(u)
    ring=[u*cos(i*2*pi/n)+v*sin(i*2*pi/n) for i in range(n)]
    for i in range(n):
        j=i-1
        face([a+w*ring[j],a+w*ring[i],b+d*ring[i],b+d*ring[j]],color(c,r(.81,1.13)))
    face([a+w*q for q in ring[::-1]],c);face([b+d*q for q in ring],c)
def box(p,s,c,rot=0,yaw=0):
    w,h,d=[a/2 for a in s]
    def turn(x,y,z):
        a=x*cos(rot)-y*sin(rot);b=y*cos(rot)+x*sin(rot)
        return V(p)+V((a*cos(yaw)+z*sin(yaw),b,z*cos(yaw)-a*sin(yaw)))
    sides=[[turn(i*w,j*h,k*d) for i,k in [(-1,-1),(1,-1),(1,1),(-1,1)]] for j in [-1,1]]
    face(sides[0],c,p);face(sides[1],c,p)
    for j in range(4):face([sides[0][j-1],sides[0][j],sides[1][j],sides[1][j-1]],c,p)
def finish(name,pivot=(0,0,0)):
    mesh=bpy.data.meshes.new(name)
    positions=[a-V(pivot) for a in pts]
    mesh.from_pydata([(a.x,-a.z,a.y) for a in positions],[],faces)
    mesh.update()
    vc=mesh.color_attributes.new('Color','FLOAT_COLOR','CORNER')
    vc.data.foreach_set('color',[x for idx,p in enumerate(mesh.polygons) for j in p.loop_indices for x in (*colors[idx],1)])
    obj=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(obj)
    obj.location=(pivot[0],-pivot[2],pivot[1])
    mat=bpy.data.materials.get('Paint') or bpy.data.materials.new('Paint')
    mat.use_nodes=True
    if not mat.node_tree.nodes.get('Vertex Color'):
        v=mat.node_tree.nodes.new('ShaderNodeVertexColor')
        v.layer_name='Color'
        mat.node_tree.links.new(v.outputs[0],mat.node_tree.nodes.get("Principled BSDF").inputs['Base Color'])
    mesh.materials.append(mat)
    clear()
def save(name):
    if pts:finish(name)
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT,name+'.glb'),export_format='GLB',export_vertex_color='ACTIVE',export_yup=True)
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete()
# Tree part in UV.x, attachment point (UV2.x, UV.y, UV2.y) in Godot.
# Keep each cluster attached to the same branch as the leaves open and fall.
WOOD,LEAF,ROWAN,BLOSSOM,BERRY,APPLE=range(6)
parts={}
def tag(first,kind,joint):
    for i in range(first,len(pts)):
        parts[i]=(kind,joint)
def save_tree(name):
    finish(name)
    mesh=bpy.data.objects[name].data
    data=[parts.get(i,(WOOD,(0.,0.,0.))) for i in range(len(mesh.vertices))]
    for layer,coords in [('Part',[(k,1.-p[1]) for k,p in data]),
                         ('Joint',[(p[0],1.-p[2]) for k,p in data])]:
        uv=mesh.uv_layers.new(name=layer)
        uv.data.foreach_set('uv',[v for loop in mesh.loops for v in coords[loop.vertex_index]])
    parts.clear()
    save(name)
def bud(p,size,c):
    # Eight faces per bud, with no hidden end caps.
    ring=[p+V((size*cos(k*pi/2),0,size*sin(k*pi/2))) for k in range(4)]
    for i in range(4):
        for sign in (-1,1):
            face([ring[i-1],ring[i],p+V((0,sign*size,0))],c,p)
def twigs(clusters,bark,name):
    # Independent stream keeps the rest of the asset batch reproducible.
    state=R.getstate()
    for mid,scale in clusters:
        for j in range(3):
            a=j*2.094+r(-.7,.7)
            side=V((cos(a),0,sin(a)))
            up=V((0,1,0))
            fork=mid+(side*.44+up*r(-.13,.41))*scale
            tip=mid+(side*r(.77,1.03)+up*r(.26,.69))*scale
            bar(mid,fork,.026,.017,bark,4)
            bar(fork,tip,.018,.006,bark,4)
            bar(fork,fork+(side*.16+up*r(.25,.55))*scale,.014,.004,bark,4)
            if name not in ('rowan','apple'):continue
            # Light, five-petalled clusters on the outer tips.
            first=len(pts)
            for k in range(5):
                b=k*2*pi/5.
                pos=tip+side.cross(up)*(.087*cos(b))+(up-side*.38)*(.087*sin(b))
                shade=R.choice(['fff7ec','efadbc','ffe5e8']) if name=='apple' else 'fff2cb'
                bud(pos,.097,shade)
            bud(tip,.068,'ffb82a')
            tag(first,BLOSSOM,tip)
            if name=='rowan':
                first=len(pts)
                for k in range(6):
                    b=k*pi/3.
                    pos=tip+V((.077*cos(b),r(-.13,-.04),.077*sin(b)))
                    bud(pos,.071,R.choice(['db3010','fa4714','c21b0a']))
                tag(first,BERRY,tip)
    R.setstate(state)
def tree(name,fruit=False):
    clusters=[]
    bark='674533' if fruit else '513F35'
    leafy=['5f822e','8ca53d','608b37','91b13b','aac54c'] if name!='rowan' else ['507336','758f35','59773d','699944','8cb140']
    for j in range(7):
        a=j*2*pi/7
        bar((0,.48,0),(.8*cos(a),-.1,.8*sin(a)),.25,.05,bark)
    bar((0,-.24,0),(-.16,1.2,.16),.35,.27,bark,10)
    bar((-.16,1.2,.16),(.16,2.35,0),.28,.18,bark)
    for j in range(12):
        a=j*2.4
        p=V((-.13,1.04,.12)) if j<5 else V((.12,2.15,0))
        d=V((cos(a),0,sin(a)))
        q=p+d*r(.64,1.25)+V((0,r(.55,1.15),0))
        bar(p,q,.135,.1,bark)
        end=q+d*r(.6,1.23)+V((0,r(.5,1.3),0))
        bar(q,end,.11,.028,bark)
        if j==11: end=V((0,4.7,0));bar(q,end,.12,.04,bark)
        for k in range(4):
            mid=end+V((r(-.85,.85),r(-.45,.84),r(-.88,.88)))
            bar(q,mid,.052,.014,bark,5)
            scale=r(.74,1.23)
            col=color(R.choice(leafy),.72+.09*(mid.y-2))
            clusters.append((mid,scale))
            first=len(pts)
            oval(mid,(scale,scale*.82,scale),col,8,5,.20,.27)
            for _ in range(4 if fruit else 1):
                n=V((r(-1,1),r(-.6,.99),r(-1,1))).normalized()
                x=mid+n*scale*.9
                oval(x,(.41,.34,.46),color(col,r(.87,1.36)),6,3,.2,.35)
            if fruit:
                for _ in range(32):
                    n=V((r(-1,1),r(-.81,1),r(-1,1))).normalized()
                    x=mid+n*scale
                    u=n.cross(V((0,1,0)))*.142
                    v=n*.23+V((0,.11,0))
                    leaf=[x-u,x+v,x+u,x-v]
                    t=R.choice(leafy)
                    face(leaf,t);face(leaf[::-1],t)
            tag(first,ROWAN if name=='rowan' else LEAF,mid)
            if fruit:
                for _ in range(3):
                    first=len(pts)
                    n=V((r(-1,1),r(-.91,-.21),r(-1,1))).normalized()
                    apple=mid+n*scale*.97
                    oval(apple,(.099,.095,.101),R.choice(['d73816','e84918','ff7127']),6,3)
                    bar(apple,apple+V((.024,.15,0)),.012,.01,bark,4)
                    tag(first,APPLE,apple)
    twigs(clusters,bark,name)
    save_tree(name)
tree('apple',True)
tree('ash')
tree('rowan')
spires=[]
for i in range(7):
    a=i*2.4
    bar((0,0,0),(.6*cos(a),3.8,.6*sin(a)),.14,.06,'64463a')
    mid=V((.54*cos(a),3.8+r(-.9,.9),.54*sin(a)))
    spires.append((V((.6*cos(a),3.8,.6*sin(a))),mid))
    first=len(pts)
    oval(mid,(.84,2,.84),R.choice(['497347','506f36','639039','85a54a']),7,5,.19,.33)
    tag(first,LEAF,mid)
state=R.getstate()
for start,mid in spires:
    top=mid+V((0,1.85,0))
    bar(start,top,.061,.01,'64463a',5)
    for i in range(9):
        p=start.lerp(top,i/10.)
        bar(p,p+V((.48*cos(i*2.4),.63,.48*sin(i*2.4))),.026,.005,'64463a',4)
R.setstate(state)
save_tree('poplar')
def walker(helper):
    wax='b6462b' if helper else 'f5ac21'
    cloth='263e44';skin='9b5a39' if helper else 'cc8a5f';leather='693c22'
    loft((0,0,0),[(.60,.276,.225),(.69,.273,.214),(1.01,.225,.17),(1.18,.254,.183),(1.26,.175,.146)],wax,14)
    oval((0,1.21,.12),(.257,.127,.181),color(wax,.82))
    oval((0,1.27,0),(.187,.088,.185),'16645e' if not helper else 'd99943')
    for s in [-1,1]:
        bar((.18*s,1.22,.05),(.187*s,.8,.17),.034,.035,leather)
    box((0,1.016,.207),(.37,.352,.19),leather)
    box((0,1.112,.298),(.38,.16,.064),'ad6234')
    box((0,.99,.322),(.08,.116,.036),'573225')
    box((0,1.01,.344),(.061,.045,.021),'efba55')
    bar((-.198,1.21,.257),(.198,1.21,.257),.059,.059,'73a595')
    for s in [-1,1]:
        bar((s*.112,1.21,.257),(s*.14,1.21,.257),.065,.065,leather)
        for k in range(3): oval((0,.80+k*.144,-.193),(.018,.018,.018),'ad6533',6,3)
    finish("Coat")
    oval((0,1.50,0),(.217,.242,.203),skin,12,6)
    cheek_paint(.119,1.441,.029,.022,'ae5947' if helper else 'c36b52')
    oval((0,1.53,.064),(.237,.23,.202),'49342b')
    for s in [-1,1]:
        oval((s*.22,1.487,0),(.042,.06,.048),skin)
        oval((s*.087,1.49,-.184),(.022,.035,.021),'252222')
        oval((s*.09,1.50,-.202),(.007,.008,.005),'ffedd4',5,3)
        preserve_palette_sequence()
    oval((0,1.448,-.203),(.043,.04,.047),skin)
    bar((-.035,1.39,-.177),(.035,1.39,-.177),.008,.008,leather,5)
    if helper:
        oval((0,1.704,0),(.24,.192,.249),'244f55',14,6)
        oval((0,1.87,0),(.07,.08,.069),'d49f40')
        loft((0,1.61,0),[(-.03,.252,.257),(.055,.253,.264)],'3e7471',16)
    else:
        loft((0,1.60,0),[(-.03,.334,.335),(0,.33,.33),(.04,.237,.241),(.16,.21,.21),(.19,.16,.16)],'ce7a19',22)
        loft((0,1.68,0),[(-.044,.246,.248),(.037,.23,.23)],leather,22)
        for s in [-1,1]:
            p=V((s*.092,1.674,-.208))
            bar(p,p+V((0,0,-.054)),.093,.092,'f6c356',14)
            bar(p,p+V((0,0,-.062)),.069,.073,'265451',14)
            oval(p+V((-.012,.018,-.065)),(.016,.018,.003),'f6ffce')
        for i in range(7):
            oval((.18*cos(i*pi/6),1.47,.08+.138*sin(i*pi/6)),(.073,.121,.07),'543627')
    finish("Head",(0,1.29,0))
    for i,s in enumerate([-1,1]):
        x=s*.119
        bar((x,.69,0),(x,.27,.024),.111,.082,cloth)
        bar((x,.34,.024),(x,.12,0),.10,.09,'304639')
        oval((x,.095,-.062),(.104,.102,.166),'354938')
        box((x,.047,-.05),(.198,.077,.286),'332d23')
        finish("Leg"+str(i),(x,.665,0))
        x=s*.241
        bar((x,1.13,0),(x*1.3,.842,-.04),.1,.084,wax)
        oval((x,1.136,0),(.10,.122,.107),wax)
        bar((x*1.30,.855,-.04),(x*1.26,.77,-.119),.081,.075,cloth)
        oval((x*1.25,.739,-.12),(.074,.10,.075),leather)
        finish("Arm"+str(i),(x,1.146,0))
    save('helper' if helper else 'farmer')
walker(False);walker(True)
def cottage():
    box((0,1.47,0),(8,5.5,5.9),'c0ad84')
    for s in [-1,1]:
        z=2.99*s
        face([(-4,4.2,z),(4,4.2,z),(0,6.6,z)],'c9b386',(0,3,0))
        for i in range(78):
            x,y=r(-3.9,3.9),r(.2,4.14)
            box((x,y,z*.99),(r(.2,.68),r(.1,.22),.08),R.choice(['a29478','cec098','9e8c70']))
        for x in [-2.61,0,2.61]:
            for y in [1.25,3.26]:
                if x==0 and y<2:continue
                box((x,y,z),(1.25,1.41,.18),'625344')
                box((x,y,z+.108*s),(.95,1.13,.13),'ffc36a')
                box((x,y,z+.18*s),(.077,1.2,.08),'674e37')
                box((x,y,z+.18*s),(1,.07,.08),'674e37')
                box((x,y-.72,z),(1.46,.16,.56),'948368')
        box((0,1.09,z),(1.48,2.4,.31),'61462e')
        box((0,1.019,z+.139*s),(1.23,2.14,.24),'336465')
        box((0,2.37,z+.182*s),(1.88,.19,.9),'6b4d39')
        box((s*2.15,5.349,0),(5.20,.32,6.93),'394752',-.54*s)
        for k in range(11):
            box((s*(.17+k*.4),6.70-k*.24,0),(.47,.12,7.04),R.choice(['53606a','4e555e','4d5a63']),-.54*s)
        box((s*2.13,5.44,z*1.18),(5.32,.18,.145),'694a30',-.54*s)
    box((-2.7,6.15,-1.5),(.95,2.8,1.1),'99623f')
    box((-2.7,7.48,-1.5),(1.14,.25,1.29),'714a34')
    for s in [-1,1]:bar((-2.7,7.5,-1.5+s*.26),(-2.7,8,-1.5+s*.26),.2,.17,'bb734b')
    save('croft')
cottage()
def gate():
    for j in [-1,1]:
        x=j*1.91
        loft((x,0,0),[(-.54,.253,.25),(1.64,.253,.25),(1.762,.18,.18)],'795335',4,.03,.21,pi/4)
        for y in [.31,1.21]:box((x,y,0),(.386,.11,.39),'3b4540')
        # Keep the hinged gatepost, open the shed side into the fold.
        for k in range(2 if j>0 else 0):
            for y in [.51,.95,1.35]:
                box((x+j*(1.25+k*2.5),y-.09*k,0),(2.53,.145,.12),'a47646',-.04*j)
            box((x+j*(2.5+k*2.5),.44-.09*k,0),(.222,2.24,.242),'815b3c')
        for k in range(4):
            box((x+.1*j,1.15-k*.24,.19),(.016,.156,.013),'a57643')
    for i in range(5):
        box((-1.555,.26+.246*i,-1.71),(.14,.147,3.41),'986637')
    for z in [-.17,-3.25]:
        box((-1.55,.79,z),(.18,1.48,.194),'7f5634')
    bar((-1.46,.22,-.09),(-1.46,1.34,-3.24),.09,.093,'a87244',4)
    save('gate')
gate()
def sheep():
    # Articulated in Godot. Coordinates are relative to the ground between the hooves.
    R.seed(475)
    oval((0,.65,0),(.391,.4,.585),'f2e3bf',12,7,.086)
    for j in range(9):
        a=j*2*pi/9
        oval((.255*cos(a),.73,.421*sin(a)),(.174,.245,.191),'f9efd3',7,5,.084)
    oval((0,.908,.03),(.286,.172,.428),'fff6df',10,5,.09)
    finish('Fleece')
    bar((0,.685,-.30),(0,.831,-.558),.171,.186,'d8c496')
    oval((0,.79,-.594),(.194,.221,.23),'4a403c')
    oval((0,.73,-.718),(.144,.132,.169),'574846')
    oval((0,.715,-.849),(.103,.065,.05),'312b2b')
    for s in [-1,1]:
        oval((s*.254,.865,-.509),(.134,.057,.086),'463b36')
        oval((s*.269,.872,-.549),(.09,.038,.059),'c47c68')
        oval((s*.144,.834,-.732),(.039,.048,.038),'201e22')
        oval((s*.148,.85,-.762),(.012,.014,.011),'fffbe8',6,4)
        oval((s*.092,.947,-.609),(.124,.098,.158),'fcf0d1',7,5,.09)
    oval((0,.98,-.569),(.175,.109,.168),'fff5d6')
    finish('Head',(0,.64,-.284))
    for k,(x,z) in enumerate([(-.192,-.302),(.192,-.302),(-.192,.302),(.192,.302)]):
        bar((x,.052,z),(x,.554,z),.046,.078,'524742')
        oval((x,.365,z),(.098,.149,.103),'e6d6b8')
        oval((x,.055,z-.019),(.063,.06,.084),'302c2a')
        finish('Hoof'+str(k),(x,.47,z))
    oval((0,.635,.56),(.087,.132,.093),'f5e6c7')
    finish('Tail',(0,.727,.515))
    save('sheep')
sheep()
