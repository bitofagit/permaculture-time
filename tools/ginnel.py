"""Blender -b -t 4 -P tools/ginnel.py. An original wall watcher and yard."""
from pathlib import Path
exec(Path(__file__).with_name("craft.py").read_text().split("def tree(")[0])
exec(Path(__file__).with_name('dale.py').read_text())
R.seed(5162)
# Open cart passage between the two stores. All supports sit within the
# original solid bays so there is clear headroom on the path.
for sign in [-1,1]:
    for i in range(11):
        box((3.23*sign,.088+i*.34,0),(.46,.329,.68),R.choice(CUT))
    for y in [2.93,3.42]:box((sign*2.67,y,.0),(1.25,.19,.4),'543729',sign*.69)
for z in [-.24,.24]:
    box((0,3.56,z),(6.6,.302,.212),'554734')
    for i in range(4):run_blocks(-3.21,3.21,3.791+i*.247,.247,z,False,.27)
    for i in range(9):
        box((i*.721-2.88,4.49,z*1.17),(.702,.139,.69),R.choice(FLAGS),yaw=0)
box((0,4.071,-.392),(1.48,.544,.19),'b3a586')
# Carved diamond and florets above the passage.
for dx in [-.41,0,.41]:
    for j in [-1,1]:box((dx,4.071,-.49),(.334,.091,.033),'685e4e',j*.79)
save("ginnel")

# An invented local grotesque. Deep sockets, pinched lids, lichen spots and
# paired fern curls, cut out of a proud through-stone beside the old path.
grey='928575'
cut='b29f83'
dark='403d34'
box((0,.659,0),(.837,.85,.247),color(grey,.81))
loft((0,.64,.085),[(-.398,.147,.149),(-.337,.266,.219),(-.125,.335,.24),
                    (.135,.35,.222),(.294,.298,.178),(.37,.18,.099)],grey,13,.054,.24)
for s in [-1,1]:
    oval((.322*s,.659,.212),(.083,.134,.069),grey,7,4)
    oval((.162*s,.704,.303),(.119,.077,.034),dark,10,4)
    oval((.16*s,.705,.33),(.063,.052,.048),cut,8,4)
    oval((.149*s,.704,.37),(.024,.029,.017),dark,7,4)
    bar((.018*s,.757,.339),(.291*s,.847,.268),.061,.044,cut,7)
    bar((.05*s,.369,.32),(.219*s,.414,.292),.038,.022,'70614f')
    bar((.035*s,.547,.315),(.236*s,.437,.294),.048,.027,cut)
    for k in range(3):
        bar((.19*s,.56+.018*k,.30),(.30*s,.48+.05*k,.216),.012,.006,'5e5443',5)
    for j in range(9):
        a=j*.61
        b=a+.61
        def spiral(t):
            return (.19*s+cos(t)*s*(.107-.015*t),.942+sin(t)*(.107-.015*t),.249-t*.003)
        bar(spiral(a),spiral(b),.023,.024,'766a53',6)
loft((0,.666,.328),[(-.12,.08,.073),(-.071,.086,.113),(.018,.049,.073),(.158,.057,.031)],cut,7)
oval((0,.431,.304),(.112,.043,.038),dark,11,3)
bar((-.079,.419,.339),(.095,.412,.335),.018,.016,'c0b180')
for i in range(29):
    p=(r(-.385,.362),r(.99,1.072),r(.145,.2))
    oval(p,(r(.008,.046),.014,.018),R.choice(['b7a349','93903c','6e7235']),5,2)
save("watcher")
