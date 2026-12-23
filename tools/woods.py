"""Run Blender -b -t 4 -P tools/woods.py to bake a fir and a distant ash."""
from pathlib import Path
exec(Path(__file__).with_name("craft.py").read_text().split("def tree(")[0])
NEEDLES=6
UP=V((0,1,0))

def spray(start,tip,width,shade):
    # Flattened sprays with drooping flanks and a lifted terminal shoot.
    axis=tip-start
    side=UP.cross(axis).normalized()*width
    mid=start+axis*.51
    keel=mid+UP*(width*.72)
    low=mid-UP*(width*.47)
    ring=[start,mid-side-UP*width*.21,tip,mid+side-UP*width*.36]
    for i in range(4):
        face([keel,ring[i-1],ring[i]],color(shade,r(.86,1.21)),mid)
        face([low,ring[i-1],ring[i]],color(shade,r(.51,.79)),mid)

def fir():
    R.seed(6749)
    bark='644435'
    loft((0,0,0),[(-.62,.39,.36),(.21,.28,.28),(1.7,.20,.20),
                  (4.,.122,.122),(6.5,.046,.046),(7.18,.012,.012)],bark,10,.035,.21)
    for i in range(7):
        d=V((cos(i*2.4),0,sin(i*2.4)))
        bar(UP*.38,d*.84-UP*.19,.17,.038,bark,5)
    for level in range(12):
        h=1.79+level*.45
        size=(1.-level/12.)**.74
        n=9-level//3
        for k in range(n):
            a=2*pi*k/n+level*2.4+r(-.13,.13)
            d=V((cos(a),0,sin(a)))
            side=UP.cross(d)
            p=UP*(h+r(-.095,.095))
            length=(.18+size*1.98)*r(.79,1.13)
            q=p+d*length*.61+UP*(.16-.49*size)
            end=q+d*length*.39+UP*r(.06,.20)
            bar(p,q,.015+.042*size,.021,bark,5)
            bar(q,end,.024,.006,bark,4)
            shade=color(R.choice(['195043','20594a','265c47','196251','226553']),
                        .82+.047*level)
            first=len(pts)
            spray(p,end,.35*length,shade)
            for j in range(5):
                t=.04+.152*j
                joint=p.lerp(q,t/.61) if t<.61 else q.lerp(end,(t-.61)/.39)
                for sign in (-1,1):
                    reach=(.43-.31*t)*length
                    tip=joint+(d*.77+side*sign*r(.47,.98))*reach
                    tip.y+=r(-.27,.03)*size+.065
                    spray(joint,tip,.235*reach,color(shade,r(.94,1.51)))
            spray(q,end+d*.12+UP*.088,.119*length,color(shade,1.55))
            tag(first,NEEDLES,p)
    save_tree('fir')

def fell_ash():
    # One shared, lightweight silhouette for the copses beyond the walls.
    R.seed(4342)
    bark='563d31'
    bar(-UP*.68,UP*3.8,.38,.155,bark,5)
    for i in range(8):
        a=i*2.4
        d=V((cos(a),0,sin(a)))
        p=UP*(2.08+i*.22)
        q=p+d*r(.47,1.03)+UP*r(.68,1.14)
        end=q+d*(1.-i*.112)+UP*r(.71,1.53)
        bar(p,q,.171,.106,bark,4)
        bar(q,end,.11,.062,bark,4)
        for sign in [-1,1]:
            tip=end+d*.46+UP.cross(d)*sign*r(.36,.83)+UP*r(.62,1.44)
            bar(end,tip,.077,.021,bark,3)
        first=len(pts)
        s=r(1.39,1.86)
        oval(end,(s,s*.86,s),R.choice(['5b8239','678843','859631','679238']),6,3,.21,.24)
        tag(first,LEAF,end)
    save_tree('fell_ash')

fir()
fell_ash()
