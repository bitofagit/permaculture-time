"""Original valley wildlife meshes. Animals face local -Z.
Blender -b -t 4 --python-exit-code 1 -P tools/fauna.py
Keep the wing, head and leg pivots explicit for the walking and feeding poses.
"""
from pathlib import Path
exec(Path(__file__).with_name("craft.py").read_text().split("def tree(")[0])
black='302b25'
def bird(name,coat,belly,span):
    wader=name in ('curlew','lapwing')
    raptor=name=='kestrel'
    height=.40 if wader else .25
    oval((0,height,0),(.16,.154,.291),coat,10,7)
    oval((0,height-.047,-.084),(.146,.125,.218),belly,10,6)
    for s in [-1,1]:
        bar((s*.059,height-.043,.01),(s*.056,.02,.047),.016,.011,'916141',6)
        bar((s*.056,.02,.054),(s*.056,.019,-.045),.012,.008,'88603a',5)
    for j in range(7):
        x=(j-3)*.027
        bar((x,height,.17),(x*1.6,height+.026,.50 if raptor else .42),.039,.025,coat,5)
    finish("Body")
    pivot=V((0,height+.056,-.16))
    y=height+(.15 if wader else .116)
    oval((0,y,-.242),(.127,.136,.134),coat if name!='lapwing' else black,10,6)
    oval((0,y-.042,-.30),(.104,.095,.094),belly,9,6)
    for side in [-1,1]:
        oval((side*.106,y+.013,-.305),(.029,.028,.027),black,8,5)
        oval((side*.127,y+.024,-.314),(.007,.009,.009),'ffffff',6,3)
    beak=V((0,y-.01,-.354))
    if name=='curlew':
        for j in range(6):
            tip=beak+V((0,-j*.012,-.064))
            bar(beak,tip,.022-j*.002,.02-j*.002,black,6)
            beak=tip
    else:
        bar(beak,(0,y-.037,-.481),.047,.005,'be8c33' if raptor else black)
    if name=='lapwing':
        for j in range(3):bar((0,y+.1,-.216),(.013*j,y+.223-.037*j,.041),.023,.003,black)
    finish("Head",pivot)
    for i in range(2):
        s=i*2-1
        wing=V((s*.105,height+.066,-.114))
        # Folded wing against the body. Kestrel primaries splay in flight.
        if raptor:
            for j in range(8):
                a=wing+V((s*.21,.004,.034*j))
                b=a+V((s*(span-.022*j),-.023,.018*j))
                bar(wing,a,.056,.066,coat,6)
                bar(a,b,.061,.021,'654534' if j<6 else black,5)
        else:oval((s*.122,height+.011,.058),(.072,.129,.267),coat,9,5)
        finish("Wing"+str(i),wing)
    save(name)
bird("robin","78563d","d76120",.3)
bird("lapwing","26564c","f4f2df",.7)
bird("curlew","977751","d9c298",.8)
bird("kestrel","a0552c","e0b77a",.58)
for name,coat in [('hare','9b774f'),('roe','995631'),('fox','c86026')]:
    hare=name=='hare'
    deer=name=='roe'
    h=.87 if deer else (.24 if hare else .43)
    length=.47 if deer else (.236 if hare else .405)
    oval((0,h,0),(.21 if deer else .15,.231 if deer else .151,length),coat,12,8)
    if name=='fox':
        bar((0,h,.28),(0,.19,.86),.074,.13,coat,9)
        bar((0,.19,.86),(0,.225,1.12),.13,.042,'fff4d8',8)
    else:oval((0,h,length*.89),(.089,.104,.084),'eee4d7')
    finish("Body")
    for i in range(4):
        s=-1 if i%2 else 1
        z=length*(.62 if i>1 else -.62)
        hip=V((s*(.12 if deer else .088),h,z))
        knee=V((hip.x,h*.46,z+(.077 if i>1 else -.039)))
        foot=V((hip.x,.038,z))
        bar(hip,knee,.079 if i<2 else .103,.035,coat)
        bar(knee,foot,.036,.024,black if name=='fox' else coat)
        oval(foot-V((0,0,.035)),(.037,.032,.084),black,7,4)
        finish("Leg"+str(i),hip)
    pivot=V((0,h,-length*.65))
    head=pivot+V((0,.47 if deer else .158,-.201 if deer else -.123))
    bar(pivot,head,.143,.087,coat)
    oval(head,(.138,.147,.15),coat,10,6)
    nose=head+V((0,-.066,-.157 if hare else -.24))
    bar(head,nose,.141,.059,coat,8)
    oval(nose,(.049,.039,.034),black,7,4)
    for side in [-1,1]:
        oval(head+V((.106*side,.02,-.087)),(.032,.034,.036),black,7,5)
        ear=head+V((.078*side,.095,.012))
        high=ear+V((.044*side,.286 if hare else .149,.072))
        bar(ear,high,.05,.016,coat,8)
        bar(ear-V((0,0,.038)),high-V((0,0,.019)),.031,.009,'563833',6)
    finish("Head",pivot)
    save(name)
