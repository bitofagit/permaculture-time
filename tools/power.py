"""Blender -b -t 4 -P tools/power.py. Local coordinates match homestead.py."""
from pathlib import Path
exec(Path(__file__).with_name("craft.py").read_text().split("def tree(")[0])
steel='546171'
ink='142f3b'
light='d9ded4'
brass='efb358'
teal='0d8d88'
# A shallow standoff above the east roof pitch, clear of the chimney.
for row in range(2):
    for col in range(4):
        at=V((.8+row*1.52,6.80-(.8+row*1.52)*.60,-2.29+1.5*col))
        box(at,(1.72,.086,1.44),light,-.54)
        box(at+V((.036,.065,0)),(1.64,.061,1.36),ink,-.54)
        for i in range(6):
            for j in range(5):
                a=(i-2.5)*.268
                q=at+V((a*cos(.54)+.057,-a*sin(.54)+.097,(j-2)*.269))
                box(q,(.253,.018,.25),R.choice(['234577','294877','32538a','204063']),-.54)
        for dz in (-.47,.47):
            box(at+V((.058,.103,dz)),(1.62,.022,.012),'97bddb',-.54)
save('solar')
# A timber workstation with a backlit screen and a portable battery case.
x=-3.03
z=-1.42
box((x,.963,z),(.88,.064,.61),steel)
box((x,1.,z-.038),(.80,.021,.39),ink)
for i in range(11):
    for j in range(5):
        box((x+(i-5)*.066,1.017,z-.168+.067*j),(.058,.021,.059),'889591')
box((x,1.004,z+.218),(.26,.02,.113),light)
box((x,1.253,z-.315),(.88,.58,.046),ink)
box((x,1.26,z-.286),(.807,.508,.012),teal)
for i in range(3):
    box((x-.245,1.39-i*.14,z-.273),(.096,.092,.012),brass if i==1 else light)
    box((x+.072,1.4-i*.14,z-.268),(.41-i*.072,.024,.011),light)
    box((x+.052,1.362-i*.14,z-.268),(.375-i*.072,.011,.011),ink)
box((-2.99,.323,.09),(.95,.62,.62),ink)
box((-2.99,.416,.09),(.97,.266,.638),teal)
box((-2.99,.657,.09),(.97,.07,.68),steel)
box((-2.99,.77,.09),(.48,.06,.084),ink)
for side in [-1,1]:box((-2.99+side*.22,.72,.09),(.06,.11,.084),steel)
for j in range(5):box((-3.16+j*.09,.409,.42),(.067,.113,.016),brass if j==4 else '92f275')
# A small parabolic terminal beside the laptop, aimed up through the window.
base=V((-3.19,.965,-.59))
bar(base,base+V((0,.376,0)),.035,.031,steel)
centre=base+V((0,.352,0))
normal=V((.61,.69,.36)).normalized()
u=normal.cross(V((0,1,0))).normalized()
v=normal.cross(u)
def rim(angle,radius):
    return centre+(u*cos(angle)+v*sin(angle))*radius+normal*radius*radius*1.52
for j in range(24):
    a=j*pi/12
    b=(j+1)*pi/12
    face([centre,rim(a,.132),rim(b,.132)],light,centre-normal)
    face([rim(a,.132),rim(a,.25),rim(b,.25),rim(b,.132)],light,centre-normal)
    face([centre,rim(b,.25),rim(a,.25)],steel,centre+normal)
bar(centre,centre+normal*.23,.013,.013,ink)
oval(centre+normal*.215,(.034,.034,.034),brass)
save('workstation')
# Purely fictional accessory for opt-in storm charging.
bar((3,5.,-1.8),(3,7.55,-1.8),.068,.022,'ba8452')
for height in [7.,7.35]:oval((3,height,-1.8),(.108,.108,.108),brass)
save('storm_wand')
