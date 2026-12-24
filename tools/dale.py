"""Stonework library, in metres. Execute from the homestead and market bakes.
A wall courses around the openings so there are no 'windows' pasted over stone.
The visual stone skin leaves the original collision and entry points in place.
"""
STONE=['8e8069','908772','a5977f','897e6a','a69b82','b1a38a','857d70','9e927c','797566']
CUT=['b8a98b','c0b196','b9ac97','a99984']
FLAGS=['505559','5f6463','525859','434b4d','696a62','646763','575b57']
def run_blocks(start,stop,y,h,side,turn=False,deep=.155,tones=STONE):
    # Vary the bond and the width of each course, avoiding tiny end slivers.
    u=start
    while stop-u>.04:
        length=r(.36,.94)
        if stop-u<length+.29:length=stop-u
        width=deep+r(-.024,.023)
        tone=color(R.choice(tones),r(.91,1.08))
        if y<.6:tone=color(tone,.73)
        if turn:box((side,y,u+length*.5),(width,h-.012,length-.014),tone)
        else:box((u+length*.5,y,side),(length-.014,h-.012,width),tone)
        u+=length

def slate_roof(width,depth,pitch,ridge):
    angle=m.atan(pitch)
    rows=m.ceil(width/.367)
    size=width/rows
    for sign in [-1,1]:
        for i in range(rows):
            x=(i+.5)*size
            z=-depth
            while z<depth-.001:
                length=r(.41,.83)
                if depth-z<length+.28:length=depth-z
                box((sign*x,ridge-x*pitch+r(-.012,.012),z+length*.5),
                    (size/cos(angle)+.034,.094,length-.009),R.choice(FLAGS),-angle*sign)
                z+=length
            for z in [-depth,depth]:
                box((sign*x,ridge+.033-x*pitch,z),(size/cos(angle),.171,.171),R.choice(STONE),-angle*sign)
        bar((sign*width,ridge-width*pitch-.13,-depth),(sign*width,ridge-width*pitch-.13,depth),.079,.079,'353d3c',8)
    for n in range(11):
        z=depth*((n+.5)*2/11-1)
        box((0,ridge+.013,z),(.247,.172,2*depth/11-.008),R.choice(FLAGS))

def dressed_corner(x,z,height):
    count=round((height+.52)/.325)
    for i in range(count):
        s=(height+.52)/count
        a,b=(.49,.31) if i%2 else (.31,.49)
        box((x,s*(.5+i)-.52,z),(a,s-.013,b),R.choice(CUT))

def farmhouse_skin():
    for sign in [-1,1]:
        for i in range(26):
            y=-.45+(i+.5)*.27
            if y<4.20:run_blocks(-2.99,2.99,y,.27,sign*4.02,True,.18)
            z=3.079*sign
            w=min(4.,(6.72-y)/.60)
            if w<.08:continue
            if y<2.49:
                for s in [-1,1]:
                    for a,b in ([(1.09,1.75),(3.21,4.)] if .86<y<2.48 else [(1.09,4.)]):
                        run_blocks(a,b,y,.27,z) if s>0 else run_blocks(-b,-a,y,.27,z)
            elif y>4. and y<5.14:
                run_blocks(-w,-.8,y,.27,z)
                run_blocks(.8,w,y,.27,z)
            else:run_blocks(-w,w,y,.27,z)
        for s in [-1,1]:
            dressed_corner(3.98*s,3.*sign,4.14)
            # Stone lintels, mullions, drip ledges and little rebated panes.
            x=s*2.48
            for y in [.94,2.456]:
                box((x,y,sign*3.129),(1.85,.184,.361),R.choice(CUT))
            for dx in [-.732,0,.732]:
                box((x+dx,1.68,sign*3.106),(.12,1.438,.176),R.choice(CUT))
            for xx in [-.47,-.22,.22,.47]:
                box((x+xx,1.68,sign*3.047),(.031,1.39,.04),'445347')
            for y in [1.33,1.69,2.02]:
                box((x,y,sign*3.065),(1.39,.032,.053),'384139')
            box((s*.979,1.21,sign*3.122),(.187,2.46,.31),'b7a288')
        box((0,2.61,sign*3.154),(2.45,.25,.37),'b5a286')
        box((0,4.605,sign*3.139),(1.55,1.13,.115),'324544')
        for x in [-.788,0,.788]:box((x,4.605,sign*3.228),(.137,1.13,.19),R.choice(CUT))
        for y in [4.07,5.14]:box((0,y,sign*3.224),(1.907,.15,.26),R.choice(CUT))
        for x in [-.394,.394]:box((x,4.605,sign*3.205),(.036,1.04,.032),'95a8a2')
        box((0,4.605,sign*3.207),(1.48,.041,.043),'928977')
        for j in range(9):
            box((-2.7,5.56+.218*j,-1.51+.527*sign),(.997,.207,.087),R.choice(STONE))
    slate_roof(4.45,3.54,.60,6.946)

def byre_skin():
    for s in [-1,1]:
        for i in range(12):
            y=-.52+i*.295
            run_blocks(-1.62,1.56,y,.295,s*2.246,True,.16)
            if s==1:run_blocks(-2.2,2.21,y,.295,-1.717)
        for z in [-1.64,1.54]:dressed_corner(s*2.151,z,2.79)
    slate_roof(2.43,1.99,.368,3.87)

def barn_skin():
    for i in range(20):
        y=-.55+.27*i
        width=min(2.915,(4.84-y)/.52)
        if y<3.28:
            for sign in [-1,1]:
                run_blocks(-2.27,2.27,y,.27,sign*2.90,True,.14)
                if sign>0:run_blocks(1.49,width,y,.27,-2.323)
                else:run_blocks(-width,-1.49,y,.27,-2.323)
        elif y<4.68:
            run_blocks(-width,width,y,.27,-2.354,False,.14)
        if y<4.68:run_blocks(-width,width,y,.27,2.335)
    for sign in [-1,1]:
        for z in [-2.264,2.264]:dressed_corner(sign*2.86,z,3.22)
        for j in range(5):
            box((sign*2.992,2.29,j*.81-1.62),(.039,.49,.117),'383731')
        for j in range(8):
            box((sign*(1.543+j*.178),1.615,-2.442),(.167,2.59,.052),color('3d614f',r(.69,1.05)))
        for y in [.494,2.813]:box((sign*2.18,y,-2.506),(1.303,.083,.044),'303d38')
    box((0,3.159,-2.385),(3.45,.29,.229),'b4a282')
    box((0,4.345,-2.412),(.226,.308,.103),'302d26')
    slate_roof(3.26,2.735,.52,4.993)
