"""Redraw the textile colours, stone arcades and stall portrait for Fellbridge.
Run with Python 3. Shapes are baked into one texture at import, not per frame.
"""
from pathlib import Path
import random
from math import sin, cos, pi
rng=random.Random(311)
pick=rng.choice
r=rng.randint
out=['<svg xmlns="http://www.w3.org/2000/svg" width="1728" height="720" viewBox="0 0 1440 600">',
'''<defs><linearGradient id="sky" x2="0" y2="1">
<stop stop-color="#6ab5c3"/><stop offset="1" stop-color="#ffe4b2"/></linearGradient>
<linearGradient id="stone" x2="0" y2="1">
<stop stop-color="#f7dbaa"/><stop offset="1" stop-color="#c88b63"/></linearGradient></defs>
<rect width="1440" height="600" fill="url(#sky)"/>''']
def path(d,c):out.append(f'<path d="{d}" fill="#{c}"/>')
def rect(x,y,w,h,c,rad=0):out.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="#{c}" rx="{rad}"/>')
def dot(x,y,w,h,c):out.append(f'<ellipse cx="{x}" cy="{y}" rx="{w}" ry="{h}" fill="#{c}"/>')
def line(d,c,w):out.append(f'<path d="{d}" fill="none" stroke="#{c}" stroke-width="{w}" stroke-linecap="round"/>')
def group(x,y,s):out.append(f'<g transform="translate({x} {y}) scale({s})">')
def end():out.append('</g>')
flax='ffedc4'
teal='174959'
ink='262437'
red='bd4833'
dot(828,110,84,84,'fee8af')
for x,y,w in [(673,121,196),(1063,87,113),(273,62,230),(951,168,187)]:
    for i in range(9):
        dot(x+r(-w,w),y-r(0,8),r(32,89),r(6,26),flax)
for a,b in [(216,'87aca0'),(280,'537e78'),(324,'345867')]:
    path(f'M0 460 V{a} q203 -112 387 -18 t370 -8 t380 8 t328 -22 V470Z',b)
for i in range(19):
    x=i*88
    y=350+r(-28,32)
    rect(x,y,89,120,'dbab75')
    path(f'M{x-4} {y}l46 -35h36l20 35z','715f54')
    for k in range(3):rect(x+12+24*k,y+12,12,22,teal)
for x in [0,143,398,546,1003,1209,1413]:
    for i in range(21):dot(x+r(-72,72),344+r(-48,63),r(25,48),r(18,54),pick(['22605a','426946','839343']))
rect(0,427,1440,180,'d9a573')
path('M0 428H728L21 600H0ZM1020 428H1440V600Z','916e5e')
for i in range(163):
    x,y=r(0,1440),r(431,597)
    dot(x,y,r(9,31),r(1,4),pick(['ffcd91','b18060','eeba80']))
# Clock house across the square, behind the bunting.
group(873,150,.9)
rect(-47,0,94,311,'fce3af')
rect(21,0,29,312,'ca845c')
path('M-62 12L0 -109L62 12Z',teal)
path('M-12 12L0 -109L63 12Z','4c6b70')
dot(0,-102,6,6,'f3ab42')
dot(-11,65,32,32,teal)
dot(-11,65,26,26,flax)
line('M-11 46V65L2 71',teal,4)
for i in range(3):
    rect(-35+20*i,124,12,47,teal,5)
end()
def shop(x,y,s,accent,slate):
    group(x,y,s)
    rect(-95,-151,24,100,red)
    rect(-99,-150,33,12,slate)
    rect(-126,0,252,257,'efd599')
    rect(86,0,50,247,'cb8964')
    path('M-145 7L-90 -90H77L146 7Z',slate)
    for j in range(3):
        line(f'M{-109-13*j} {-65+27*j}h{206+28*j}','87534a',3)
    rect(-132,-3,274,13,'72443b')
    for k in [-83,-15,53]:
        rect(k-17,28,41,66,'ac7354')
        rect(k-13,31,33,60,teal)
        rect(k-12,32,29,26,'669096')
        rect(k+1,31,4,62,flax)
        rect(k-14,54,32,5,flax)
        rect(k-21,89,50,8,flax)
        rect(k-19,91,46,13,accent)
        for j in range(13):
            dot(k+r(-18,23),r(79,93),5,6,pick(['476140','668847','f58747','a43029']))
    rect(-125,108,258,134,accent)
    for k in [-100,-55,36,80]:
        rect(k,135,38,79,teal)
        path(f'M{k} 146v52l37 -54v-7z','548080')
    rect(-10,137,40,110,teal)
    dot(22,205,3,3,'ffd08a')
    for j in range(10):
        col=flax if j%2 else 'dd6744'
        xx=-141+28*j
        path(f'M{xx} 158l{14-j*2} -44h26l{-12+j*2} 44Z',col)
        dot(xx+14,156,14,11,col)
    end()
shop(1090,256,.75,red,'79443b')
shop(1332,165,1.23,teal,'415666')
shop(658,263,.74,'3b675c','775246')
shop(262,172,1.18,red,'69413a')
for x in [727,950,1030,1191]:
    group(x,r(407,425),.7)
    dot(0,65,23,5,'9c7156')
    rect(-9,7,7,56,ink)
    rect(6,7,7,56,ink)
    path('M-12 -6Q0 -16 13 -6L22 41H-21Z',pick([red,teal,'8d5548']))
    dot(0,-16,10,12,'b67452')
    dot(1,-24,12,6,ink)
    end()
for x,y in [(745,84),(758,68),(975,67)]:
    line(f'M{x} {y}q9 -4 14 6q5 -12 15 -11',teal,3)
line('M420 9Q900 345 1440 12','604039',3)
for i in range(23):
    a=(i+.45)/23
    x,y=round(420+960*a+60*a*a),round(9+672*a-669*a*a)
    d=round((.5-a)*21)
    path(f'M{x-14} {y-d}l28 {2*d}l-11 {38-d}z',pick(['edab35',red,'307b76',flax,'da6552']))
# The foreground striped canvas and a late-season garland.
rect(21,0,28,600,'683830')
rect(509,0,23,600,'834532')
rect(0,0,601,66,'884232')
for i in range(10):
    x=i*62-14
    c=flax if i%2==0 else '287a76'
    path(f'M{x} 114l-28 -126h63l28 126z',c)
    dot(x+31,113,31,27,c)
for x in [49,523]:
    for j in range(22):
        a=r(-34,34)
        dot(x+a,144+j*7,14,19,pick(['28594b','467348','819341']))
        if j%2:dot(x+a,151+j*7,7,8,'ef9632')
# Rowan, apron, scarf, earrings and curls.
group(322,332,1.03)
hair='302232'
curl='492939'
skin='ae573b'
light='d57b4c'
dot(-30,-34,143,140,hair)
for i in range(21):
    a=pi*i/10.5
    x,y=round(121*cos(a))-28,round(125*sin(a))-35
    dot(x,y,r(24,41),r(21,37),hair)
    if i>=11:dot(x,y-7,19,13,curl)
path('M-236 279Q-223 135 -169 116L-44 73L102 105Q171 113 195 275Z',flax)
for i in range(6):
    path(f'M-223 {156+i*25}q62 -12 118 16l-1 9q-61 -16 -118 -16Z',teal)
    path(f'M100 {142+i*25}l81 4l1 9l-85 -6z',teal)
path('M-183 289L-154 104L-113 92L-103 154L79 152L86 97L123 107L148 285Z','d48729')
path('M-148 183Q-55 161 117 183L131 280H-168Z','efaa33')
for x in [-131,99]:dot(x,164,11,11,'8c4d2e');dot(x,161,7,7,'ffdc83')
path('M-65 7H47V118Q0 193 -84 104Z',skin)
path('M-87 95Q-17 144 58 89L87 100Q32 167 -62 140L-80 206L-109 172L-84 125L-112 105Z',red)
path('M-106 -82Q-111 48 -56 76C6 115 89 70 89 -24Q77 -152 12 -132Z',light)
path('M-108 -72Q-107 54 -45 81Q-76 43 -63 -44L-11 -117Z',skin)
path('M-115 -90Q-56 -47 37 -109Q57 -86 91 -69Q85 -146 29 -159Z',hair)
dot(-90,0,26,31,light)
dot(-93,8,13,17,skin)
dot(-93,27,9,9,'ffcd69')
dot(-93,49,11,17,'ffc553')
for k in [-32,59]:
    dot(k,-14,9,13,ink)
    dot(k+2,-20,3,3,flax)
    line(f'M{k-17} -42q18 -14 35 0',hair,8)
    dot(k-4,14,19,9,'c15e3a')
    for i in range(3):dot(k-14+i*9,r(7,17),2,2,'8a3928')
path('M16 -13L30 15L9 18Z','9a452f')
path('M-24 34Q8 45 47 31Q20 84 -24 34Z','692c32')
path('M-18 36Q10 44 42 34Q25 54 -8 44Z',flax)
path('M-120 -59Q-79 -187 54 -134Q15 -188 -91 -149Q-135 -126 -120 -59Z','e7a537')
path('M-94 -135Q-155 -219 -179 -176Q-179 -128 -94 -135Q-152 -69 -175 -112Q-174 -141 -94 -135Z','f1ae32')
for i in range(9):dot(-107+i*14,-121-round(26*sin(i*.37)),4,4,flax)
end()
# Crates and a tumble of fruit frame the counter.
for x,y in [(20,546),(569,566),(1242,542),(1420,520)]:
    rect(x-120,y,251,120,'7e4130')
    for j in range(32):
        cx,cy=x+r(-107,104),y+r(-49,21)
        dot(cx,cy,21,23,pick([red,'ab3024','e26932','ffc252']))
        dot(cx-6,cy-9,6,4,'ffbc67')
        dot(cx+9,cy-21,11,5,'3f6945')
    rect(x-124,y+24,260,29,'b26737')
    rect(x-124,y+24,260,5,'f4bb6c')
out.append('</svg>')
Path(__file__).resolve().parents[1].joinpath('art/market_square.svg').write_text('\n'.join(out)+'\n')
