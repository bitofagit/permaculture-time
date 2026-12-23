"""Bake the plant book in Blender with the same vertex colours as the valley."""
import json
from pathlib import Path
exec(Path(__file__).with_name('craft.py').read_text().split('def tree(')[0])
OUT=os.path.join(OUT,'crops')
os.makedirs(OUT,exist_ok=True)
UP=V((0,1,0))
def axis(a):
    return V((cos(a),0,sin(a)))
def blade(p,a,length,width,lift=.42,hanging=.1,lobes=0):
    f=axis(a)
    side=axis(a+pi/2)
    tint=color(leaf,r(.81,1.24))
    last=None
    for i in range(9):
        t=i/8
        q=p+length*(f*t+UP*(lift*t+(hanging+.08)*sin(t*pi)))
        w=width*(.041+sin(t*pi)**.77)*(1-.36*(i%2) if lobes else 1)
        band=[q+w*(side*j-UP*(.02+.28*abs(j))) for j in [-1,0,1]]
        if last:
            for j in (0,1):
                face([last[j],band[j],band[j+1],last[j+1]],color(tint,(.98,1.18)[j]),q-UP*width)
                face([last[j+1],band[j+1],band[j],last[j]],color(tint,.81),q+UP*width)
        last=band
    return q
def flower(p,size,colour):
    for j in range(5):
        q=p+axis(j*1.2566)*size*.66
        oval(q,(size*.47,size*.26,size*.47),colour,5,3)
    oval(p+UP*.012,(size*.4,size*.31,size*.4),'fec44c',6,3)
def detail(p,t=.028):
    if kind in ('tomato','blackcurrant','gooseberry','damson','apple','bramble','squash','hazel'):
        oval(p,(t,t*.96,t),accent,8,6)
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
    bark='654532'
    h=.48
    bar(-UP*.05,UP*h,.052,.03,bark)
    for j in range(9):
        a=2.4*j
        p=UP*(h*r(.44,.9))
        q=axis(a)*r(.11,.29)+UP*r(.51,.86)
        bar(p,q,.022,.007,bark)
        radius=r(.13,.19)
        oval(q,(radius,radius*.95,radius),color(leaf,r(.77,1.3)),8,5,.20,.13)
        for k in range(3):
            v=axis(a+r(-1.5,1.5))
            point=q+v*radius*.91
            blade(point,a,.067,.033)
            buds.append((point,.037))
            if kind=='willow':
                bar(point,point-UP*.32,.008,.005,leaf)
                for n in range(5):blade(point-UP*.061*n,a+n,.039,.012,-1.75)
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
            elif kind=="water_mint":
                for s in (0,pi):blade(p,a+s,.152,.081,.32)
            elif kind=="sweetcorn":
                blade(p,a,.39,.046,.28,.2)
            elif kind=='broad_bean':
                end=p+axis(a)*.19+UP*.067
                bar(p,end,.012,.008,leaf)
                for s in [-1,1]:
                    blade(end,a+s,.124,.058)
                    blade((end+p)/2,a+s*1.5,.092,.048)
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
    if kind=="winter_cabbage":
        oval(UP*.49,(.52,.49,.52),"a5c976",11,7,.13)
        for j in range(18):blade(UP*.11,2.4*j,.66,.36,r(.32,1.),-.12)
        return
    if kind=='daikon':
        loft((0,0,0),[(-.15,.05,.05),(.08,.136,.136),(.24,.09,.09)],'fcf4cd')
    for i in range(21):
        a=i*2.4
        if kind=='carrot':
            tip=axis(a)*r(.21,.61)+UP*r(.32,.87)
            bar(-UP*.044,tip,.012,.005,leaf)
            for j in range(4):
                for side in (-1,1):blade(tip*(.5+.12*j),a+1.24*side,.18-.022*j,.022,.72,.056,1)
        elif shape=='mat' or kind=='squash':
            q=axis(a)*r(.24,1.26)+UP*r(.22,.78)
            bar(-UP*.03,q,.022,.011,leaf)
            for k in range(3):blade(q,a+2.094*k,.31,.16,.25)
            if i%2==0:buds.append((q+UP*.04,.146 if kind=='squash' else .088))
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
        if kind=='broad_bean':
            flower(p,.055,'fff8dd')
            bar(p,p-UP*.142,.024,.014,'91bf45')
        elif kind=='sweetcorn':
            if p.y<.99:oval(p,(.044,.105,.044),accent)
            else:
                for k in range(7):bar(p,p+axis(k)*.045+UP*.10,.005,.002,accent)
        elif shape=='grass':
            bar(p-UP*.93,p,.006,.005,leaf)
            oval(p,(.018,.082,.018),accent)
        else:detail(p,sz)
    if pts:finish("Display")
    save(kind)
