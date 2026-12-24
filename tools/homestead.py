"""Blender authoring script for Mossbeck's buildings, kit and herb specimens."""
from pathlib import Path
exec(Path(__file__).with_name("dale.py").read_text())
exec(Path(__file__).with_name("craft.py").read_text().split("def tree(")[0])
R.seed(3138)
oak='805033'; light='b57a4c'; dark='533b30'; iron='39494e'; brass='d69e4b'; sage='347b70'
def hut():
    for i in range(17):
        x=-2.08+i*.26
        box((x,1.18,-1.62),(.249,3.86,.14),color(oak,r(.74,1.27)))
    for s in [-1,1]:
        for k in range(13):
            box((s*2.17,1.1,-1.51+k*.25),(.16,3.72,.244),color(light,r(.68,1.07)))
        for z in [-1.52,1.55]:
            box((s*2.13,1.23,z),(.25,3.7,.24),dark)
            box((s*2.,2.45,z),(.20,1.1,.19),light,s*.62)
        for i in range(11):
            box((s*(.11+i*.22),3.64-i*.081,0),(.28,.175,3.96),color('44565b',r(.85,1.2)),-.353*s)
        box((s*1.17,3.24,1.99),(2.65,.19,.10),light,-.353*s)
    box((0,2.76,1.67),(4.72,.30,.26),dark)
    for i in range(14):
        box((0,.025,i*.245-1.6),(4.30,.12,.23),color('906143',r(.81,1.2)))
    box((0,-.34,0),(4.29,.57,3.17),'60584c')
    box((0,2.3,-1.5),(4.1,.14,.24),light)
    for x in [-1.6,-.8,0,.8,1.6]:
        box((x,1.37,-1.52),(.57,2.12,.23),dark)
        bar((x,1.69,-1.32),(x,1.69,-1.),.058,.058,brass)
    box((0,2.82,1.83),(1.49,.48,.14),sage)
    for s in [-1,1]:
        box((0,2.88,1.94),(.72,.058,.05),'f3cf88',s*.56)
        box((s*.34,2.67,1.94),(.22,.19,.06),'f3cf88',-s*.52)
    bar((2.42,2.86,-1.73),(2.42,2.86,1.7),.085,.085,iron)
    bar((2.42,2.86,1.10),(2.53,1.16,1.10),.076,.076,iron)
    byre_skin()
    save('shed')
hut()
def house():
    box((0,-.17,0),(8,.38,6),'838274')
    for i in range(24):
        box((0,.03,-2.86+i*.25),(7.65,.073,.234),color('a17149',r(.78,1.1)))
    for s in [-1,1]:
        box((s*3.9,1.95,0),(.24,4.5,6),'796d5d')
        z=s*2.93
        box((0,3.32,z),(8.,1.84,.27),'746958')
        face([(-4,4.2,z),(4,4.2,z),(0,6.6,z)],'746958',(0,3,0))
        for j in [-1,1]:
            for x,w in [(1.46,.78),(3.57,.89)]:
                box((x*j,1.,z),(w,2.86,.28),'746958')
            box((2.48*j,.28,z),(1.35,1.3,.28),'bea97d')
            box((2.48*j,.92,z),(1.55,.12,.59),dark)
            box((2.48*j,1.66,z),(.09,1.44,.12),dark)
            box((2.48*j,1.66,z),(1.4,.08,.12),dark)
            for n in range(24):
                x=r(1.15,3.84)
                y=r(.26,4.)
                if 1.67<x<3.29 and .78<y<2.51:continue
                box((j*x,y,z+.15*s),(.28,.14,.08),color('ac956d',r(.77,1.42)))
            box((1.07*j,1.16,z),(.16,2.5,.38),dark)
        if s<0:
            box((0,1.2,z),(2.13,2.65,.3),dark)
            box((0,1.65,z+.21),(1.5,1.2,.16),sage)
            for n in range(6):box((0,1.2+n*.17,z+.3),(1.15,.021,.05),'e6c695',.14*sin(n))
        else:
            # Door pinned back against the stone so arrivals can cross the
            # yard to the threshold from either side. Dark strap hinges.
            for j in range(11):
                box((1.2+j*.18,1.16,z+.37),(.174,2.31,.109),color('395d55',.88+.11*(j%3)))
            for y in [.28,1.95]:
                box((1.83,y,z+.438),(1.56,.092,.041),iron)
                for j in [1.21,1.75,2.43]:oval((j,y,z+.465),(.026,.026,.015),brass)
            box((2.86,1.11,z+.441),(.133,.292,.04),iron)
            oval((2.86,1.14,z+.511),(.09,.09,.085),brass)
            box((2.03,1.43,z+.45),(.58,.12,.05),brass)
            box((2.03,1.43,z+.48),(.51,.053,.027),dark)
            box((0,2.48,z+.23),(2.4,.21,.92),dark)
        for n in range(11):
            box((s*(.17+n*.4),6.70-n*.24,0),(.51,.18,7.04),R.choice(['53606a','4e555e','4d5a63']),-.54*s)
        box((s*2.13,5.44,z*1.19),(5.32,.19,.17),oak,-.54*s)
        box((0,2.88,s*1.24),(8,.27,.21),dark)
    box((0,3.27,0),(8,.12,5.8),oak)
    box((-2.7,6.15,-1.5),(.95,2.8,1.1),'99623f')
    box((-2.7,7.48,-1.5),(1.14,.25,1.29),'714a34')
    for s in [-1,1]:bar((-2.7,7.5,-1.5+s*.26),(-2.7,8,-1.5+s*.26),.2,.17,'bb734b')
    box((0,.077,0),(3.56,.018,2.36),'964438')
    for j in range(9):
        box((0,.092,-1.02+.25*j),(3.38,.009,.06 if j%2 else .033),'eab76e')
    box((-3.1,.8,-1.5),(1.36,.16,2.2),oak)
    for x in [-3.7,-2.55]:
        for z in [-2.48,-.54]:box((x,.44,z),(.09,.77,.09),dark)
    box((-3.1,.9,-1.4),(.8,.04,.9),'faedbd')
    for k in range(6):box((-3.35+.09*k,.93,-1.41),(.025,.012,.71),sage,.0,.2*sin(k))
    box((3.,.32,-1.51),(1.35,.58,2.24),dark)
    box((3.,.69,-1.51),(1.36,.24,2.25),'fbebcf')
    box((3.,.84,-1.24),(1.39,.13,1.69),sage)
    oval((3.,.86,-2.32),(.62,.18,.24),'f7e2bc')
    for k in range(3):
        box((3.66,1.21+k*.53,.29),(.42,.058,1.27),dark)
        for j in range(6):
            box((3.59,1.42+k*.53,-.22+j*.18),(.29,r(.23,.42),.154),R.choice([sage,brass,'a44439']))
    farmhouse_skin()
    save('home')
house()
loft((0,0,0),[(-.26,.39,.39),(.08,.42,.42),(.65,.49,.49),(1.12,.43,.43)],'91613b',18)
for y,w in [(.16,.45),(.78,.49),(1.13,.46)]:
    loft((0,0,0),[(y-.033,w,w),(y+.046,w,w)],iron,18)
bar((0,.35,.42),(0,.35,.62),.045,.043,brass)
bar((0,.35,.62),(0,.26,.62),.04,.04,brass)
# Fitted timber lid with two battens, clear of the inlet.
for i in range(-4,5):
    x=i*.092
    box((x,1.184,0),(.088,.036,2*(.425**2-x*x)**.5),color(light,1-.04*(i%3)))
for z in [-.20,.20]:box((0,1.209,z),(.68,.022,.048),iron)
save("butt")
for j in range(4):
    for i in range(12):
        a=pi*(i+.5*(j%2))/6
        box((.60*sin(a),.15+j*.22,.60*cos(a)),(.31,.21,.24),color('958b7c',r(.74,1.19)),0,a)
# A flat cap beam sits on the two posts. The rope hangs below it.
for x in [-.58,.58]:
    box((x,1.015,0),(.154,2.12,.166),oak)
    box((x,1.97,0),(.185,.12,.20),iron)
box((0,2.135,0),(1.76,.19,.24),light)
for x in [-.58,.58]:
    box((x,2.14,0),(.078,.194,.249),iron)
    for s in [-1,1]:bar((x,2.14,s*.12),(x,2.14,s*.137),.026,.022,brass)
bar((0,.24,0),(0,2.08,0),.018,.018,light)
loft((0,0,0),[(.45,.5,.5),(.46,.49,.49)],'226979',19)
save('well')
for i in range(1,6):
    if i<5:
        bar((0,.29,0),(0,1.5,0),.038,.031,light)
        bar((0,.24,0),(0,.49,0),.052,.046,iron)
        if i==1:
            loft((0,.008,0),[(0,.07,.044),(.094,.168,.06),(.36,.176,.041)],'597784',10)
            box((0,.35,0),(.41,.05,.084),iron)
            for s in [-1,1]:bar((0,1.4,0),(s*.127,1.63,0),.026,.026,iron)
            bar((-.13,1.63,0),(.13,1.63,0),.039,.039,'b04126')
        if i==2:
            box((0,.22,0),(.64,.067,.08),iron)
            for j in range(11):bar((-.296+j*.06,.22,0),(-.296+j*.06,.051,.06),.015,.009,'7f9299')
        if i==3:
            box((0,.18,.08),(.26,.06,.21),iron)
            box((0,.098,.18),(.27,.175,.03),'849b9f')
        if i==4:
            box((0,.44,0),(.47,.31,.42),'bd4d21')
            box((0,.33,0),(.66,.057,.52),iron)
            for x in [-.27,-.13,0,.13,.27]:
                bar((x-.02,.18,0),(x+.02,.18,0),.177,.177,iron)
            bar((-.32,1.5,0),(.32,1.5,0),.037,.037,iron)
    else:
        for j in range(4):
            for k in range(18):
                a=k*pi/9
                b=(k+1)*pi/9
                bar((.268*sin(a),.78+.268*cos(a),j*.048),(.268*sin(b),.78+.268*cos(b),j*.048),.028,.028,sage)
        bar((.1,1.,0),(.19,1.38,0),.043,.057,brass)
    save('kit'+str(i))
for nettle in [False,True]:
    for stem in range(7):
        base=V((r(-.27,.27),-.08,r(-.22,.22)))
        top=base+V((r(-.15,.15),r(.72,1.11) if nettle else r(.45,.68),r(-.22,.22)))
        bar(base,top,.009,.003,'638245' if nettle else '448250')
        for k in range(6):
            for sign in [-1,1]:
                theta=stem+k*pi*.5+sign*pi*.5
                axis=V((cos(theta),.36,sin(theta)))
                side=V((-axis.z,0,axis.x))
                centre=base.lerp(top,.34+.11*k)
                start=centre+axis*.026
                length=r(.132,.196)*(1.-.095*k)
                col=R.choice(['396637','436f2b','5d7f31']) if nettle else R.choice(['378268','479e74','58a358'])
                bar(centre,start,.003,.003,col)
                prev=start
                edges=[start,start]
                for t in range(1,13):
                    x=t/12
                    mid=start+length*(axis*x-V((0,x*x*(.63 if nettle else .29),0)))
                    w=sin(pi*x)**(.72 if nettle else .48)
                    w*=((.58-.4*x)*(.71 if t%2 else 1.12)) if nettle else .39
                    bar(prev,mid,.0015,.0009,'acc66b',4)
                    for j,sg in enumerate([-1,1]):
                        point=mid+length*(w*sg*side+V((0,.06*sin(x*3.14),0)))
                        poly=[prev,mid,point,edges[j]]
                        face(poly,col);face(poly[::-1],col)
                        if t in [3,6,9]:bar(prev,point,.0011,.0006,'96b760',4)
                        edges[j]=point
                    prev=mid
        if nettle:
            for j in range(3):
                p=top.lerp(base,.18)
                q=p+V((r(-.08,.08),-.143,r(-.08,.08)))
                bar(p,q,.003,.002,'83a648',4)
                for k in range(9):oval(q.lerp(p,k*.08),(.009,.011,.008),'aac251',4,3)
        else:
            for k in range(12):
                p=top+V((cos(k*1.9)*.02,.006*k,sin(k*1.9)*.02))
                oval(p,(.014,.012,.016),'cb9ed3',5,3)
    save("nettle" if nettle else "mint")

# Winter fuel stacked under a plank cover at the farmhouse gable.
R.seed(6917)
for side in [-1,1]:
    for z in [-.86,.86]:
        box((side*.63,1.18,z),(.14,2.78,.14),dark)
    box((side*.63,1.22,0),(.11,.12,1.89),oak)
    box((side*.63,2.32,0),(.11,.12,1.89),oak)
for j in range(11):
    for k in range(8):
        z=-.78+(j%2)*.045+k*.218
        y=.14+j*.213
        end=r(.51,.62)
        bar((-end,y,z),(end,y,z),.117,.116,R.choice([dark,oak,'754b37']),9)
        for s in [-1,1]:
            bar((s*end,y,z),(s*(end+.009),y,z),.096,.096,'dda668',9)
for k in range(8):
    box((0,2.51,-.91+.26*k),(1.51,.12,.251),color('67736e',r(.85,1.15)))
save("logstore")

# The climbing leader fills the centre of the open crown. Only the lower
# section stretches. The fork is modelled at human scale in metres relative
# to the climber's feet, with +Z towards the chest. See climbing.gd.
R.seed(9514)
bark='674533'
loft((0,0,0),[(.19,.235,.224),(1.4,.212,.206),(3.6,.174,.177),(5.,.149,.145)],bark,11,.05,.16)
for i in range(1,15):
    y=i*.33
    side=1 if i%2 else -1
    tip=(side*r(.205,.29),y+.03,r(.158,.211))
    bar((side*.064,y-.108,.025),tip,.094,.048,color(bark,r(.78,1.16)))
    if i%3==0:
        bar((0,y-.14,0),(-side*.65,y+.24,-.54),.116,.04,bark)
finish('Leader')
# Boot holds, two hand holds and a branching continuation behind the grip.
loft((0,0,0),[(-.25,.16,.156),(.58,.148,.143),(1.38,.123,.12),(1.58,.084,.086)],bark,10,.035,.13)
for sign,foot,hand in [(-1,.095,1.49),(1,.385,1.23)]:
    a=(sign*.19,foot,.18)
    bar((0,foot-.24,0),a,.12,.084,bark)
    bar(a,(sign*.52,foot+.085,.082),.084,.04,bark)
    knuckle=(sign*.14,hand,.094)
    bar((0,hand-.24,0),knuckle,.11,.066,bark)
    bar(knuckle,(sign*.43,hand+.32,-.19),.072,.025,bark)
bar((0,1.34,0),(.28,1.77,-.52),.12,.064,bark)
bar((.28,1.77,-.52),(.43,2.05,-.73),.063,.018,bark)
finish('Fork')
save('tree_perch')
