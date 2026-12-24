"""Bake the plant book in Blender with the same vertex colours as the valley."""
import json, bmesh
from pathlib import Path
exec(Path(__file__).with_name('craft.py').read_text().split('def tree(')[0])
OUT=os.path.join(OUT,'crops')
os.makedirs(OUT,exist_ok=True)
UP=V((0,1,0))
# Book meshes share the valley palette but have smooth surfaces and a UV
# coordinate system along each individual leaf, independent of orientation.
finish_part=finish
uv_by_point={}
def finish(name,pivot=(0,0,0)):
    coords=[uv_by_point.get(tuple(p),(0.,0.)) for p in pts]
    finish_part(name,pivot)
    mesh=bpy.data.objects[name].data
    uv=mesh.uv_layers.new(name='Leaf')
    # glTF flips the V axis. Encode zero at a stem, .05 at a leaf heel,
    # .95 at its tip. The field shader uses this for veins and flutter.
    uv.data.foreach_set('uv',[c for loop in mesh.loops for c in (coords[loop.vertex_index][0],1.-coords[loop.vertex_index][1])])
    uv_by_point.clear()
    bm=bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=.000003)
    bm.normal_update()
    paint=bm.loops.layers.float_color.get('Color')
    for vert in bm.verts:
        corners=list(vert.link_loops)
        if not corners:continue
        avg=sum((loop[paint].copy() for loop in corners),V((0,0,0,0)))/len(corners)
        for loop in corners:loop[paint]=avg
    for edge in bm.edges:edge.smooth=edge.calc_face_angle(0.)<.96
    for polygon in bm.faces:polygon.smooth=True
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()

def axis(a):
    return V((cos(a),0,sin(a)))
# The long axis, folded blade and veins are geometry, visible from below as well.
def blade(p,a,length,width,lift=.42,hanging=.1,lobes=0):
    f=axis(a)
    side=axis(a+pi/2)
    tint=color(leaf,r(.76,1.24))
    curl=r(-.19,.19)
    twist=r(-.42,.42)
    broad=kind=='broad_bean'
    teeth=kind in ('nettle','water_mint','alpine_strawberry','bramble','lettuce','hazel','hawthorn')
    thin=width<.022 or kind in ('grass','reed','bracken','rosemary','heather','sweetcorn','willow')
    count=18 if teeth else (12 if not thin else 8)
    if kind in ('lettuce','winter_cabbage','yorkshire_rhubarb'):count=23
    last=None
    def point(t,j):
        arch=lift*t+(hanging+.055)*sin(t*pi)-.055*t*t*t
        q=p+length*(f*t+UP*arch+side*curl*t*t)
        shape=max(0,sin(t*pi))**(.56 if broad else .78)
        if kind in ('nettle','water_mint','sweetcorn','tomato','squash'):shape*=1.43-.95*t
        if kind in ('lettuce','daikon','winter_cabbage','yorkshire_rhubarb'):shape*=.29+1.22*t
        if kind in ('grass','reed'):shape=(1.-t)**.58
        if kind=='white_clover':shape=(.13+1.16*t)*max(0.,sin(pi*t))**.39
        if kind=='dandelion':shape*=.58+.39*cos(10.*pi*t+j*1.7)
        if kind=='wild_garlic':shape=sin(pi*t)**.6*(.9+.12*sin(t*6.))
        if kind=='sweetcorn':shape=.29*(1.-t)+sin(pi*t)**.54
        if teeth:shape*=1.+(.095 if kind=='water_mint' else .155)*cos(8*pi*t)*abs(j)
        elif lobes:shape*=1.+.25*cos(8*pi*t)*abs(j)
        if kind=='squash':shape*=1.+.20*sin(5*pi*t)
        w=width*(.013+shape)
        ripple=.05*sin(2*pi*t+j*1.9)
        if kind in ('lettuce','winter_cabbage','yorkshire_rhubarb'):ripple+=.145*sin(t*11*pi+j*2.)
        return q+w*(side*j+UP*(twist*(2*t-1)*j+(.27+ripple)*abs(j)-.47*j*j))
    for i in range(count+1):
        t=i/count
        across=(-1.,0.,1.) if thin else (-1.,-.49,-.055,.055,.49,1.)
        band=[point(t,j) for j in across]
        for v,x in zip(band,across):uv_by_point[tuple(v)]=(.5+x*.5,.05+.90*t)
        if last:
            for k in range(len(band)-1):
                shade=(.92,1.08)[k] if thin else (.89,1.,1.15,1.08,.95)[k]
                face([last[k],band[k],band[k+1],last[k+1]],color(tint,shade*(.74+.36*t)),band[k]-UP*width)
        last=band
    return point(1.,0.)

def pod(p,a,length,radius,shade):
    # A slightly flattened tapered pod with bulges between the sutures.
    side=axis(a+pi/2)
    f=axis(a)
    last=None
    for j in range(25):
        t=j/24.
        centre=p+length*(f*(.16*t+.15*sin(pi*t))-UP*t+side*(.035*sin(t*2*pi)))
        width=radius*(.055+max(0.,sin(pi*t))**.39)*(1.-.071*cos(t*10*pi))
        band=[centre+width*(f*cos(i*pi/5)+side*(.62*sin(i*pi/5))) for i in range(10)]
        if last:
            for i in range(10):
                face([last[i-1],last[i],band[i],band[i-1]],color(shade,.9+.24*cos(i*.63)-.08*t),centre)
            for i in (0,5):
                edge=side*radius*.045
                face([last[i]-edge,band[i]-edge,band[i]+edge,last[i]+edge],color(shade,1.38),centre)
        last=band
    bar(centre,centre+length*(f*.04-UP*.045),radius*.12,.00033,'604e30',5)

def bean_flower(p,a,size):
    # Raised standard, two freckled wings, and an ivory keel.
    f=axis(a)
    side=axis(a+pi/2)
    def at(x,y,z):return p+size*(side*x+UP*y+f*z)
    bar(at(0,0,-.32),p,size*.18,size*.28,'709348',6)
    for i in range(10):
        t=i*pi/5
        u=t+pi/5
        def rim(b):return at(.56*cos(b),.48+.62*sin(b),.26+.19*abs(cos(b))+.07*sin(b))
        face([at(0,.20,.04),rim(t),rim(u)],color('fffbed',r(.88,1.03)),p-f)
    for sign in (-1,1):
        wing=at(.29*sign,.024,.57)
        oval(wing,(size*.345,size*.25,size*.35),'fff9ea',8,4,.014,.035)
        spot=wing+size*(side*.185*sign+f*.15+UP*.12)
        oval(spot,(size*.147,size*.113,size*.156),'32233b',7,4,.009,.08)
    oval(at(0,-.16,.78),(size*.21,size*.18,size*.28),'eee7c7',7,4,.02,.04)

def broad_bean():
    global leaf
    heads=[]
    flowers=[]
    pods=[]
    # Two basal shoots and a main stem, branching from the same crown.
    for j,(angle,height,drift) in enumerate(((.3,1.,.035),(2.7,.84,.119),(5.13,.68,.108))):
        last=-UP*.018
        for n in range(1,12):
            t=n/11.
            q=axis(angle)*drift*t+axis(angle+1.28)*(.009*sin(9*t+j))+UP*(height*t*.949)
            heads.append((n,j,q,last))
            last=q
    for tier,(lo,hi) in enumerate(((1,3),(4,7),(8,11))):
        for n,j,q,last in heads:
            if not lo<=n<=hi or (j and tier==0):continue
            if j and n==4:
                # Connect basal branches that emerge after the first leaves.
                last=-UP*.016
            a=.64+pi*n+j*1.93+.21*n+r(-.18,.18)
            width=.0102-.00049*n
            bar(last,q,width+.00068,width,'82a064',4)
            if n<2:continue
            leaf=('4c7960','557f66','6a925e')[tier]
            span=r(.87,1.1)*(1. if n<10 else .72)*(1. if j==0 else .89)
            f=axis(a)
            tip=q+span*(f*.136+UP*(.024+.004*n))
            bar(q,tip,.0039,.0016,'91a967',6)
            for side in (-1,1):
                blade(q,a+side*1.17,.021,.010,.99,.025)
                for k in range(1 if n==2 or n==11 else 2):
                    base=q.lerp(tip,.4+.57*k+.025*side)
                    blade(base,a+side*(1.24-.56*k),(.079+.013*k)*span,.031*span,.22+r(-.25,.32),.042)
            if n in (5,6,7) and (j==0 or n!=6):
                pods.append((q,a+1.35))
            if n in (7,8,9,10):flowers.append((q,a-.99))
        finish(('Foliage','LeafMiddle','LeafTop')[tier])
    for q,a in flowers:
        tip=q+axis(a)*.043+UP*.019
        bar(q,tip,.0038,.0028,'77a055',6)
        for i in range(3):
            b=a+(i-1)*.96
            p=tip+axis(b)*.022+UP*(i*.014-.013)
            bar(tip,p,.0018,.0014,'85a453',5)
            bean_flower(p,b,.026)
    finish('DisplayFlowers')
    for i,(q,a) in enumerate(pods):
        root=q+axis(a)*.05-UP*.017
        bar(q,root,.0043,.0038,'5c8a43')
        pod(root,a,r(.145,.226),r(.014,.018),color('78a641',r(.86,1.17)))
        finish('DisplayPods'+(str(i) if i else ''),root)

def paired_herbs():
    spots=[]
    mint=kind=='water_mint'
    for j in range(4 if mint else 3):
        a=2.4*j
        top=1.-j*.094
        p=-UP*.031
        for n in range(1,10):
            t=n/9
            q=UP*(top*t*.935)+axis(a)*t*(.26 if mint else .17)+axis(a+1.21)*sin(6*t)*.019
            bar(p,q,.009-.0004*n,.008-.0004*n,'8c5945' if mint else '77934c',4)
            p=q
            if n<2:continue
            for sign in (0,pi):
                b=a+sign+n*pi*.5
                size=(1.12-.064*n)
                base=q+axis(b)*.037+UP*.013
                bar(q,base,.0037,.002,'76904a',4)
                blade(base,b,(.212 if mint else .241)*size,(.101 if mint else .081)*size,.05+.028*n,.065)
                if n in (6,7,8) and not mint:spots.append((base,b))
        if mint:spots.append((p,a))
    finish('Foliage')
    for p,a in spots:
        if mint:
            for k in range(46):
                h=k/46.
                petal=p+UP*(.123*h)+axis(2.4*k)*(.064*sin(h*pi)**.59)
                oval(petal,(.016,.018,.016),color('c192ce',r(.79,1.26)),5,3)
                if k%3==0:bar(petal,petal+UP*.031,.002,.001,'f9ddfa',4)
        else:
            last=p
            for n in range(1,10):
                t=n/9
                v=p+axis(a)*.093*t-UP*(.14*t*t)
                bar(last,v,.0019,.0012,'91a252',4)
                oval(v+axis(a+n*2.4)*.009,(.011,.014,.01),color('99ab59',r(.58,1.17)),5,3)
                last=v
    finish('Display')

def climbing_bean():
    bar(-UP*.025,UP*1.033,.008,.005,'93734a')
    p=axis(0)*.016
    outlets=[]
    for i in range(1,54):
        q=axis(i*.64)*.016+UP*(i*.018)
        bar(p,q,.0038,.0034,leaf,5)
        p=q
        if i%4!=1 or i<4:continue
        b=i*.64
        petiole=p+axis(b)*.078+UP*.024
        bar(p,petiole,.003,.002,leaf)
        for k in [-1,0,1]:blade(petiole,b+k*1.49,.076,.036,.32,.09)
        if i>16:outlets.append((p,b+.97))
    finish('Foliage')
    for p,b in outlets:
        root=p+axis(b)*.086+UP*.012
        bar(p,root,.0026,.002,leaf,5)
        bean_flower(root,b,.018)
    finish('DisplayFlowers')
    for i,(p,b) in enumerate(outlets):
        root=p+axis(b)*.086+UP*.012
        for j in (-1,1):pod(root,b+j,r(.083,.124),.0048,'76a035')
        finish('DisplayPods'+(str(i) if i else ''),root)

def flower(p,size,colour):
    for j in range(5):
        q=p+axis(j*1.2566)*size*.66
        oval(q,(size*.47,size*.26,size*.47),colour,5,3)
    oval(p+UP*.012,(size*.4,size*.31,size*.4),'fec44c',6,3)
def detail(p,t=.028):
    if kind=='dandelion':
        # Three tiers of narrow folded rays give a ragged outline.
        for j in range(49):
            a=2.39996*j
            f,s=axis(a),axis(a+pi*.5)
            h=j/49.
            q=p+t*(f*(1.-.65*h)+UP*(.23+h*.18))
            m=p.lerp(q,.52)-UP*.013
            for x,y in ((p,m),(m,q)):
                face((x-s*t*.052,y-s*t*.084,y+s*t*.084,x+s*t*.052),color('ffd340',r(.73,1.27)),p-UP*.06)
        oval(p+UP*t*.27,(t*.3,t*.23,t*.3),'f9ab24')
    elif kind=='wild_garlic':
        for n in range(12):
            f=axis(n*2.39996)
            q=p+f*t*r(.38,.9)+UP*t*r(.35,1.04)
            bar(p,q,.003,.002,'8c9e46',4)
            for j in range(6):
                a=j*pi/3.
                side=axis(a+pi/2)*.009
                end=q+axis(a)*.041+UP*.02
                face((q,q.lerp(end,.63)-side,end,q.lerp(end,.63)+side),'fffaec',q-UP*.11)
    elif kind=='white_clover':
        for j in range(26):
            f=axis(2.39996*j)
            y=j/13.-1.
            q=p+t*(f*(1.-y*y)**.5+UP*y)
            oval(q,(.031,.045,.031),'eac5b5' if y<-.39 else 'fff2e5',5,3)
    elif kind in ('hawthorn','alder'):
        for i in range(4):
            q=p+axis(2.4*i)*t*.75
            oval(q,(.005,.007,.005),accent if kind=='hawthorn' else '593729',6,4)
    elif kind in ('tomato','blackcurrant','gooseberry','damson','apple','bramble','squash','hazel'):
        if kind=='squash':
            for i in range(9):oval(p+axis(2*pi*i/9)*t*.49,(t*.57,t*.82,t*.57),accent,7,5,.023)
        elif kind=='tomato':
            for i in range(4):
                q=p+axis(2.4*i)*t*.66-UP*t*.52*i
                bar(p,q+UP*t*.36,.0018,.0014,leaf,5)
                shade=['b7371c','de4829','fb8133','b3bd59'][(i+int(p.y*4.))%4]
                oval(q,(t*.47,t*.45,t*.47),shade,12,8,.018,.045)
                for j in range(5):blade(q+UP*t*.41,j*2*pi/5,t*.38,t*.07,-.35,.078)
        else:oval(p,(t,t*.96,t),accent,11,7,.021,.04)
        bar(p,p+UP*t*1.28,t*.14,t*.07,'67432b')
    else:flower(p,t,accent)
def bush():
    for j in range(8):
        a=j*2.4
        p=UP*.06
        v=axis(a)
        q=v*r(.2,.45)+UP*r(.44,.9)
        bar(-UP*.04,q,.024,.009,"65442a")
        if kind=="rosemary" or kind=="heather":
            for ix in range(10):
                u=q*(.23+.078*ix)
                for s in range(4):
                    blade(u,ix*.73+s*pi/2,.071,.011,.82)
                if ix in (7,9):buds.append((u,.047))
        else:
            for ix in range(4):
                u=q*(.37+.205*ix)
                b=a+ix*2.08
                end=u+axis(b)*.13+UP*.07
                bar(u,end,.009,.006,leaf)
                for k in range(3):
                    blade(end,b+(k-1)*1.52,.16 if kind=="hazel" else .124,.075,.48,.04,1)
                if ix in (1,3):
                    v=end-UP*.054
                    bar(end,v,.006,.004,leaf)
                    buds.append((v,.042 if kind=="blackcurrant" else .058))
def woody():
    bark='624737'
    bar(-UP*.034,UP*.44,.038,.022,bark,11)
    willow=kind=='willow'
    for j in range(13):
        a=j*2.4
        p=UP*(.17+.022*j)
        tip=axis(a)*r(.14,.29)+UP*(.52+.03*j)
        elbow=p.lerp(tip,.59)+axis(a+.83)*.045
        bar(p,elbow,.018,.01,bark)
        bar(elbow,tip,.01,.005,'796044')
        for k in range(6):
            foot=elbow.lerp(tip,k*.18)
            b=a+k*2.26
            end=foot+axis(b)*r(.063,.14)+UP*r(.046,.123)
            bar(foot,end,.0044,.0021,'745134',5)
            last=end
            if willow:
                for n in range(9):
                    q=last+axis(b)*.008-UP*r(.021,.044)
                    bar(last,q,.0016,.0013,'829150',4)
                    blade(q,b+n*2.4,.028,.006,-1.49,.18)
                    last=q
            else:
                for n in range(7):
                    base=foot.lerp(end,.28+.12*n)
                    blade(base,b+n*2.4,r(.035,.072),.029,r(-.35,.84),.094)
                if k in (2,5):
                    q=end-UP*.037
                    bar(end,q,.0017,.0013,'705334',5)
                    buds.append((q,.019 if kind=='apple' else .012))

def maize():
    # Keep ears within their husks. Silk and tassels bend with the shoot.
    stem=-UP*.018
    for n in range(1,14):
        t=n/13.
        q=UP*(.895*t)+axis(.55)*(.015*sin(7*t))
        bar(stem,q,.011-.005*t,.011-.005*t,'749340',7)
        bar(q-UP*.006,q,.012-.005*t,.012-.005*t,'9fb553',7)
        stem=q
        if n<2:continue
        a=.35+n*pi+.08*n+r(-.23,.23)
        blade(q,a,r(.34,.46)*(1.18-.54*t),r(.018,.032),-.45+1.15*t,.185)
    finish('Foliage')
    for n in (5,8):
        a=n*pi+1.
        p=UP*(.895*n/13.)
        f=axis(a)
        q=p+f*.044+UP*.174
        bar(p,q,.031,.019,'a8b33a',9)
        for k in range(5):
            blade(p,a+k*1.257,.047,.022,3.32,.06)
        for k in range(12):
            v=q+axis(k*2.4)*r(.008,.021)
            bar(v,v+axis(k*2.4)*.016+UP*r(.014,.042),.002,.0006,'c27c34',4)
    for k in range(9):
        f=axis(k*2.4)
        end=stem+f*(.014+.007*k)+UP*(.12-k*.007)
        bar(stem,end,.002,.001,'b99754',4)
        for j in range(6):
            v=stem.lerp(end,.36+.10*j)
            bar(v,v+axis(k+j*2.4)*.007+UP*.009,.002,.001,'e4c47a',4)
    finish('Display')

def herb():
    stems=3 if kind not in ('sweetcorn','climbing_bean','tomato') else 1
    if shape=='vine' and kind!="bramble":bar(-UP*.035,UP*1.08,.014,.011,'94714b')
    for j in range(stems):
        top=1-j*.13
        f=axis(2.4*j)*(.18 if j else .018)
        p=-UP*.06
        for n in range(1,10):
            a=2.4*n+j
            q=(UP*top+f)*n/9
            if shape=='vine':q+=axis(n*1.7)*.042
            bar(p,q,.019,.016,leaf)
            p=q
            if n<2:continue
            if kind=="bracken":
                if n%2==0:
                    tip=q+axis(a)*.48+UP*.19
                    bar(q,tip,.009,.005,leaf)
                    for m in range(7):
                        for s in (-1,1):
                            blade(q.lerp(tip,m/7),a+.97*s,.18-.017*m,.032,.2,.03,1)
            elif kind=="sweetcorn":
                blade(p,n*pi+.28,.31,.029,.06+n*.05,.131)
            elif kind in ('tomato','potato'):
                length=.235*(1.-.44*(n/9)**4) if kind=='tomato' else .164
                tip=p+axis(a)*length+UP*(.056-.081*cos(a))
                bar(p,tip,.0048,.0024,leaf,5)
                for s in (-1,1):
                    for k in range(3):
                        extent=(.148-.024*k) if kind=='tomato' else .077
                        blade(p.lerp(tip,.29+.25*k),a+s*(1.39-.21*k),extent,.43*extent,r(-.35,.36),.135,1)
                blade(tip,a,.136,.059,-.22,.102,1)
            else:
                for s in range(2):blade(p,a+pi*s,r(.14,.24),.09,.38,.08,kind in ('nettle','bracken','potato','tomato'))
            if n>4 and n%2 and kind!="bracken":
                tip=q+axis(a)*.083
                bar(q,tip,.008,.006,leaf)
                buds.append((tip,.059 if kind=="tomato" else .045))
        if kind=='sweetcorn':buds.append((p,.05))
def low():
    if kind=="alpine_strawberry":
        for k in range(11):
            a=k*2.4
            p=axis(a)*r(.26,.84)+UP*r(.28,.61)
            bar(-UP*.028,p,.022,.015,leaf)
            for s in (-1,0,1):blade(p,a+s*1.9,.42,.19,.44,.12,1)
            if k%3==0:
                tip=p+axis(a)*.36+UP*.205
                bar(p,tip,.016,.012,leaf)
                q=tip+axis(a)*.142-UP*.12
                bar(tip,q,.012,.01,leaf)
                loft(q,[(-.265,.03,.03),(-.092,.145,.145),(-.01,.142,.142),(.02,.035,.035)],accent,9,.088)
                for i in range(5):blade(q,1.26*i,.16,.045,-.14,.03)
                for k2 in range(32):
                    h=r(.04,.89)
                    rad=.146 if h<.35 else .144-.113*(h-.35)/.65
                    pip=q-UP*.264*h+axis(2.4*k2)*rad
                    oval(pip,(.008,.012,.008),'efd377',4,2,.0)
            if k%4==1:
                flower(p+UP*.084,.117,"fff2d5")
        return
    if kind=="yorkshire_rhubarb":
        for j in range(12):
            a=j*2.4
            tip=axis(a)*r(.2,.63)+UP*r(.4,.85)
            bar(-UP*.045,tip,.05,.022,accent)
            blade(tip,a,.56,.38,-.24,.16,1)
        return
    if kind in ('winter_cabbage','lettuce'):
        heading=kind=='winter_cabbage'
        bar(-.06*UP,.44*UP,.08,.055,'99b459',6)
        # Golden-angle overlap. Each outer leaf cups the next. The short,
        # pale inner leaves close over the heart instead of a solid globe.
        for n in range(22):
            a=n*2.39996
            u=n/21.
            f,side=axis(a),axis(a+pi*.5)
            pigment=color(('3d7460' if heading else '4e913b') if n<8 else ('86af67' if heading else '87b942'),.81+u*.58)
            prev=None
            for i in range(23):
                t=i/22.
                spread=(.94-.61*u)*(.05+.95*sin(t*pi*(.53+.42*min(1.,u*1.65))))
                if not heading:spread=(1.-.64*u)*(.04+t*.86+.19*sin(t*pi))
                h=.042+.31*u+(.24+.76*min(1.,u*2.6)-.35*u)*t
                if heading:
                    # Break up the silhouette and let a few flared margins
                    # rise above the tightly overlapping leaves inside.
                    spread+=t*t*(.064+.077*sin(n*1.83))
                    h+=.096*t*t*cos(n*1.42)+.055*sin(t*pi*1.5+n)*t
                width=(.48-.22*u)*sin(t*pi*.98)**.55*(.46+.91*t)
                ring=[]
                for j in (-1.,-.75,-.44,-.10,0.,.10,.44,.75,1.):
                    rib=.04*sin(t*19.+u*2.+abs(j)*2.9)
                    frill=(.05 if heading else .123)*sin(t*47.+j*3.+a)*abs(j)**3
                    frill+=.09*sin(14.*t+j*4.+n)*abs(j)**2
                    wrap=(.28+.20*u)*j*j
                    p=f*(spread-width*(wrap-rib*abs(j)))+side*(j*width+.04*t*t*sin(a))+UP*(h+width*(.31*j*j+frill-.04*abs(j)))
                    ring.append(p)
                    uv_by_point[tuple(p)]=(.5+.5*j,.05+.9*t)
                if prev:
                    for k in range(8):
                        tone=color('d1dc8c',.81+.14*t) if k in (3,4) and t<.66 else color(pigment,(.63+.52*t)*(.9+.075*(k%3)))
                        face((prev[k],ring[k],ring[k+1],prev[k+1]),tone,ring[k]+f*.26-UP*.6)
                prev=ring
        return
    if kind=='daikon':
        loft((0,0,0),[(-.15,.05,.05),(.08,.136,.136),(.24,.09,.09)],'fcf4cd')
    for i in range(21):
        a=i*2.4
        if kind=='wild_garlic':
            blade(UP*.018,a,r(.33,.73),r(.072,.121),r(.57,1.12),.23)
        elif kind=='carrot':
            tip=axis(a)*r(.21,.61)+UP*r(.32,.87)
            bar(-UP*.044,tip,.012,.005,leaf)
            for j in range(4):
                for side in (-1,1):blade(tip*(.5+.12*j),a+1.24*side,.18-.022*j,.022,.72,.056,1)
        elif shape=='mat' or kind=='squash':
            q=axis(a)*r(.24,1.26)+UP*r(.22,.78)
            bar(-UP*.03,q,.022,.011,leaf)
            if kind=='squash':
                blade(q,a,.57,.46,.14,.22,1)
            else:
                for k in range(3):blade(q,a+2.094*k,.31,.16,.25)
            if kind=='squash' and i%6==0:
                point=axis(a)*.73+UP*.235
                bar(UP*.015,point,.018,.011,leaf,5)
                buds.append((point,.27))
            elif kind!='squash' and i%3==0:
                b=q+UP*.20
                bar(q,b,.009,.006,leaf,4)
                buds.append((b,.096))
        else:
            root=UP*(.22 if kind=='daikon' else .005)
            L=.68-i*.023
            scale=1.35 if kind=='daikon' else 1.0
            blade(root,a,L*scale,L*.51*scale,.27+i*.125,.09,kind in ('daikon','dandelion','lettuce'))
    if kind in ('dandelion','wild_garlic'):
        for k in range(4):
            point=axis(k*1.57)*.32+UP*r(.72,1.)
            bar(UP*.04,point,.016,.012,leaf)
            buds.append((point,.14))
for ix,row in enumerate(json.loads(Path(OUT,'../../data/plant_book.json').read_text())):
    R.seed(190+ix)
    kind,shape,leaf,accent=[row[k] for k in ('id','shape','leaf','accent')]
    buds=[]
    # The five woody nursery assemblies are authored by crowns.py. Never
    # replace them with a single summer mesh when rebuilding vegetables.
    if kind in ('apple','damson','alder','willow','hawthorn'):continue
    if kind=='sweetcorn':
        maize()
        save(kind)
        continue
    if kind in ('broad_bean','water_mint','nettle','climbing_bean'):
        if kind=='broad_bean':broad_bean()
        elif kind=='climbing_bean':climbing_bean()
        else:paired_herbs()
        save(kind)
        continue
    if shape=='tree':woody()
    elif shape=='shrub':bush()
    elif shape in ('rosette','mat') or kind=='squash':low()
    elif shape=='grass':
        for i in range(24):
            a=i*2.4
            p=axis(a)*r(.042,.21)
            blade(p,a,.14,.018,r(3.,7.))
            if i%5==0:buds.append((p+UP*.92,.025))
    else:herb()
    finish("Foliage")
    for p,sz in buds:
        if kind=='sweetcorn':
            if p.y<.99:oval(p,(.044,.105,.044),accent)
            else:
                for k in range(7):bar(p,p+axis(k)*.045+UP*.10,.005,.002,accent)
        elif shape=='grass':
            bar(p-UP*.93,p,.006,.005,leaf)
            oval(p,(.018,.082,.018),accent)
        else:detail(p,sz)
    if pts:finish("Display")
    save(kind)
