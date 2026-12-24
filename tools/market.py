"""Blender -b --factory-startup -P tools/market.py. Metres, +Y up.
Build only these GLBs. Reuse the farm palette and vertex paint helpers.
The wagon origin is its wheel axle, with travel towards local +X.
"""
from pathlib import Path
exec(Path(__file__).with_name("dale.py").read_text())
exec(Path(__file__).with_name("craft.py").read_text().split("# Tree part")[0])
oak,light,ink,brass,cream='75482e','c8874d','33282c','eda43f','ffe1a3'
red,green='a33e2e','226461'

def wheel(p,radius,spokes=True):
    x,y,z=p
    def at(t):return x+radius*cos(t),y+radius*sin(t),z
    for i in range(20):
        a,b=at(pi*i/10),at(pi*(i+1)/10)
        bar(a,b,.051,.051,ink,5)
        if i%2==0 and spokes:
            bar(p,a,.028,.018,light,5)
    if spokes:bar((x,y,z-.12),(x,y,z+.12),.102,.102,brass)

def crate(x,y,z,fill=False):
    for i in [-1,1]:
        for j in [-1,1]:box((x+i*.35,y+.19,z+j*.24),(.052,.39,.05),oak)
        for k in range(3):
            box((x+i*.38,y+.065+.118*k,z),(.04,.101,.54),light)
            box((x,y+.065+.118*k,z+i*.28),(.79,.101,.04),light if k%2 else 'e2aa60')
    if fill:
        for i in range(-2,3):
            for j in range(-1,2):
                oval((x+i*.137,y+r(.315,.392),z+j*.138),(.085,.083,.085),R.choice(['b93822','f0a439','9fb94a']),6,4)
crate(0,0,0,True)
save('full_crate')

def neighbour(kit):
    skin='8e5238' if kit else 'eea977'
    hair='301d21' if kit else 'd7c8ac'
    coat='2f6582' if kit else 'af3827'
    accent='ffb03b' if kit else '2c7669'
    for side in [-1,1]:
        x=.123*side
        bar((x,.16,0),(x,.88,0),.086,.122,'354343')
        bar((x,.06,0),(x,.37,0),.098,.117,oak)
        oval((x,.091,-.048),(.116,.095,.186),ink)
    loft((0,0,0),[(.71,.27,.21),(.86,.28,.20),(1.15,.24,.155),(1.32,.284,.17),(1.4,.132,.116)],coat,12)
    if not kit:
        loft((0,0,0),[(.38,.347,.271),(.78,.292,.224),(1.07,.255,.19)],accent,13)
        box((0,.777,-.228),(.29,.166,.03),green)
        for i in [-.088,0,.088]:
            bar((i,.84,-.251),(i*1.32,1,-.26),.012,.016,'699449')
            oval((i*1.32,.99,-.26),(.044,.04,.04),brass)
    else:
        loft((0,0,0),[(.863,.289,.209),(.95,.277,.204)],oak,14)
        box((0,.901,-.211),(.085,.069,.016),brass)
    for i in range(3):oval((0,1.082+i*.081,-.169),(.022,.022,.022),cream)
    bar((0,1.3,0),(0,1.6,0),.099,.099,skin)
    loft((0,0,0),[(1.29,.172,.18),(1.36,.191,.195),(1.414,.143,.135)],accent,12)
    box((-.12,1.21,-.181),(.096,.25,.044),accent,-.38)
    finish('Coat')
    for i,side in enumerate([-1,1]):
        shoulder=(side*.246,1.289,0)
        elbow=(side*.32,1.045,-.015)
        hand=(side*.32,.85,-.094)
        oval(shoulder,(.094,.095,.103),coat)
        bar(shoulder,elbow,.096,.091,coat)
        bar(elbow,hand,.091,.069,coat)
        bar(hand,(side*.32,.91,-.07),.077,.086,accent)
        oval((side*.32,.792,-.126),(.068,.088,.071),skin)
        finish('Sleeve'+str(i),shoulder)
    oval((0,1.585,0),(.192,.211,.183),skin,14,9,.01)
    cheek_paint(.106,1.545,.026,.020,'a75542' if kit else 'e18b70')
    oval((0,1.639,.051),(.207,.192,.166),hair,12)
    for side in [-1,1]:
        x=.079*side
        oval((side*.18,1.568,0),(.038,.059,.034),skin)
        oval((x,1.595,-.166),(.019,.025,.014),ink)
        oval((x-.005,1.603,-.181),(.006,.006,.005),cream,5)
        bar((x*.62,1.65,-.172),(x*1.43,1.656,-.146),.012,.011,hair)
        preserve_palette_sequence()
        if not kit:
            oval((side*.115,1.735,-.087),(.11,.085,.107),hair)
            oval((side*.184,1.62,-.046),(.053,.102,.062),hair)
    oval((0,1.553,-.186),(.032,.037,.038),skin)
    for side in [-1,1]:bar((0,1.482,-.169),(side*.049,1.499,-.162),.008,.007,ink)
    if kit:
        oval((0,1.766,0),(.219,.105,.21),green,14)
        oval((0,1.71,-.128),(.196,.021,.158),green,12)
        oval((0,1.872,0),(.035,.022,.035),brass)
    else:
        oval((0,1.809,.096),(.126,.118,.116),hair)
        loft((0,0,0),[(1.72,.217,.206),(1.781,.188,.186)],accent,14)
    finish('Face',(0,1.4,0))
    save('kit_smith' if kit else 'mabel')
neighbour(False)
neighbour(True)

# Open loading bay, shiplap, roof seams, sliding doors and spare wheels.
def store(garage):
    paint='474d43' if garage else '64604e'
    trim='9b8b73'
    w=2.84
    box((0,-.62,0),(5.74,1.62,4.64),'766863')
    box((0,.22,0),(5.78,.14,4.66),oak)
    box((0,1.76,2.23),(5.68,3,.16),oak)
    for i in [-1,1]:
        for j in range(16):
            box((i*w,.39+j*.19,0),(.135,.18,4.5),color(paint,r(.75,1.23)))
            box((i*2.14,.39+j*.19,-2.26),(1.39,.18,.137),color(paint,r(.74,1.26)))
        for j in [-1,1]:
            box((i*w,1.76,j*2.27),(.215,3.15,.21),trim)
        box((i*1.42,1.76,-2.31),(.135,3.15,.15),trim)
        box((i*2.182,1.613,-2.393),(1.30,2.61,.095),color(paint,.66))
        for yy in [.437,1.6,2.82]:
            box((i*2.182,yy,-2.45),(1.32,.095,.05),trim)
        for yy in [1.035,2.204]:
            box((i*2.182,yy,-2.46),(1.69,.099,.061),trim,.714*i)
        for x in [1.57,2.79]:box((i*x,1.613,-2.452),(.092,2.53,.06),trim)
        for z in [-2.31,2.31]:
            box((0,3.205,z*i),(5.86,.196,.16),trim)
            if i==1:face([(-w,3.26,z),(w,3.26,z),(0,4.79,z)],paint,(0,2,0))
        a=-i*.48
        box((i*1.601,3.963,0),(3.67,.167,5.47),'31464c',a)
        for j in range(-8,9):
            box((i*1.613,4.063,j*.329),(3.63,.052,.061),'516267',a)
        box((i*1.603,3.951,-2.757),(3.677,.185,.126),trim,a)
        for y in ([0,.41,.82] if garage else []):
            crate(i*.87,.29+y,.12)
        if garage:wheel((i*.847,.783,-1.76),.48)
    box((0,4.839,0),(.21,.166,5.58),ink)
    box((0,3.741,-2.35),(2.46,.63,.09),trim)
    box((0,3.741,-2.419),(2.379,.544,.062),green)
    if not garage:
        # Nine open bins. Front faces -Z. Slot centres and shelf heights
        # match render_3d/stock_rack.gd. A dark backing separates the tiers.
        for i in range(17):
            box(((i-8)*.151,1.58,-1.32),(.146,2.49,.065),color('493323',r(.74,1.16)))
        for x in [-1.242,-.414,.414,1.242]:
            box((x,1.55,-1.68),(.085,2.55,.66),oak)
            box((x,1.55,-2.025),(.064,2.57,.045),light)
        for y in [.445,1.205,1.965,2.725]:
            box((0,y,-1.7),(2.64,.1,.8),light)
            box((0,y,-2.104),(2.66,.065,.04),oak)
            for x in [-1.242,-.414,.414,1.242]:
                oval((x,y,-2.134),(.019,.019,.012),brass)
            if y>2.7:continue
            for x in [-.828,0,.828]:
                box((x,y+.144,-2.01),(.74,.197,.082),'99633c')
                box((x,y+.245,-2.01),(.76,.025,.102),'d39a64')
                box((x,y+.14,-2.056),(.58,.145,.026),brass)
                box((x,y+.14,-2.073),(.55,.12,.012),green)
        box((0,2.82,-1.7),(2.74,.088,.86),oak)
    barn_skin()
    save('cart_house' if garage else 'produce_barn')
store(True)
store(False)
box((0,1.13,0),(.134,2.56,.152),oak)
box((0,1.95,0),(1.89,.42,.14),cream)
box((0,1.95,-.079),(1.821,.36,.04),green)
for i in [-1,1]:box((1.032,1.95+i*.09,0),(.34,.157,.12),cream,-i*.6)
oval((0,2.405,0),(.108,.119,.109),brass)
save('fingerpost')

# Two-wheeled spring cart. Keep both wheel pivots centred on the axle.
for i,side in enumerate([-1,1]):
    p=(0,.56,.776*side)
    wheel(p,.51)
    finish('Spokes'+str(i),p)
bar((0,.56,-.87),(0,.56,.87),.06,.06,oak)
for j in range(-3,4):box((0,.696,j*.187),(1.89,.122,.182),light)
for side in [-1,1]:
    z=side*.64
    for j in range(3):
        box((0,.805+.15*j,z),(1.95,.138,.075),red if j!=2 else light)
        box((side*.92,.805+.15*j,0),(.097,.138,1.28),red)
    for x in [-.91,0,.91]:box((x,.945,z*1.065),(.077,.49,.063),ink)
    bar((.12,.59,z*.79),(2.908,1.05,z*.79),.055,.034,oak)
    bar((.81,1.31,side*.38),(3.32,1.685,side*.168),.014,.014,ink)
box((.667,1.157,0),(.432,.075,1.387),light)
for z in [-.47,.47]:box((.666,.977,z),(.191,.44,.069),oak)
finish('Wagon')

# Chestnut cob with four white socks, a blaze, and a brass collar.
bay,chestnut,black='9f4e28','b46336','351f20'
oval((2.222,1.209,0),(.836,.444,.387),bay,14,9,.012)
oval((1.743,1.255,0),(.474,.474,.404),bay,13,8,.01)
oval((2.71,1.254,0),(.39,.481,.35),chestnut,12,8,.012)
bar((2.59,1.32,0),(3.076,2.027,0),.346,.185,bay,12)
for j in range(10):
    t=j/10.
    oval((2.438+.536*t,1.62+.548*t,.023),(.119,.168,.14),black)
bar((2.77,1.552,0),(2.819,1.627,0),.337,.338,ink,14)
bar((2.797,1.593,0),(2.817,1.623,0),.346,.343,brass,14)
for side in [-1,1]:
    oval((2.798,1.06,side*.368),(.167,.15,.048),ink)
    oval((2.797,1.066,side*.402),(.098,.098,.038),brass)
    bar((2.807,1.04,side*.393),(2.765,1.531,side*.33),.046,.067,oak)
finish('Cob',(2.17,1.18,0))
oval((3.115,2.03,0),(.246,.256,.202),bay,11,7)
bar((3.17,2.065,0),(3.492,1.685,0),.206,.122,chestnut,10)
oval((3.471,1.715,0),(.161,.134,.145),'543433')
for side in [-1,1]:
    bar((3.032,2.152,side*.098),(3.014,2.432,side*.152),.092,.012,bay)
    oval((3.219,2.042,side*.175),(.046,.05,.025),black)
    oval((3.237,2.06,side*.196),(.012,.012,.009),cream)
    oval((3.545,1.721,side*.11),(.033,.031,.027),black)
    bar((3.034,2.252,side*.136),(3.13,1.878,side*.198),.021,.021,ink)
    bar((3.13,1.878,side*.198),(3.361,1.782,side*.151),.022,.022,ink)
    oval((3.355,1.783,side*.16),(.044,.047,.028),brass)
bar((3.338,2.158,0),(3.594,1.805,0),.057,.023,cream)
bar((3.343,1.845,0),(3.388,1.796,0),.161,.157,ink,10)
finish('Nose',(2.986,1.997,0))
bar((1.392,1.43,0),(1.161,.736,0),.095,.141,black)
bar((1.161,.746,0),(1.032,.382,0),.143,.053,black)
finish('Tail',(1.392,1.43,0))
for i in range(4):
    x=1.71 if i<2 else 2.712
    z=.201 if i%2 else -.201
    knee=x-.118 if i<2 else x+.039
    hip=(x,1.234,z)
    mid=(knee,.565,z)
    oval((x,1.078,z),(.233,.401,.18),bay,9,6)
    bar(hip,mid,.167,.079,bay)
    oval(mid,(.094,.111,.085),bay)
    finish('Haunch'+str(i),hip)
    bar(mid,(x,.277,z),.07,.057,bay)
    bar((x,.29,z),(x+.032,.105,z),.068,.079,cream)
    loft((x+.046,0,z),[(.001,.12,.096),(.13,.086,.081)],ink)
    finish('Sock'+str(i),mid)
save('cob_cart')

# The animation reuses one basket and three small exhibits across harvests.
loft((0,0,0),[(0,.202,.124),(.227,.307,.213)],light,14)
for y in range(5):
    t=y/4.
    loft((0,.046*y,0),[(0,.216+t*.102,.138+t*.083),(.019,.226+t*.102,.15+t*.085)],oak,14)
for j in range(14):
    def handle(t):return 0,.199+.281*sin(t),.217*cos(t)
    bar(handle(pi*j/14),handle(pi*(j+1)/14),.019,.019,oak,5)
save('hamper')
oval((0,0,0),(.144,.131,.144),'a7c860',11,7)
for j in range(7):
    a=j*2*pi/7
    oval((.113*cos(a),-.032,.113*sin(a)),(.079,.121,.078),R.choice(['55783d','629455','76a646']))
    bar((.132*cos(a),-.157,.132*sin(a)),(.205*cos(a),.043,.205*sin(a)),.014,.005,'c8d888')
save('head_leaf')
oval((0,0,0),(.111,.101,.107),'bd3722',10,7)
bar((0,.046,0),(.014,.154,0),.012,.009,oak)
oval((.058,.131,0),(.061,.016,.036),'557e32')
save('pippin')
loft((0,0,0),[(-.211,.017,.013),(.069,.079,.082),(.121,.061,.056)],'ed8329')
for x in [-1,0,1]:oval((x*.057,.193,0),(.034,.113,.062),'70943c')
save('taproot')

# The supper garland is fastened to the two outer posts of the farm gate.
# Cloth is a separate mesh so only the tips flex in the wind shader.
for side in [-1,1]:
    bar((6.91*side,1.23,0),(6.91*side,3.51,0),.061,.04,oak)
    oval((6.91*side,3.49,0),(.091,.093,.091),brass)
def rope(x):return (x,2.67+.70*(x/6.91)**2,0)
for i in range(25):
    x=-6.91+13.82*i/25
    bar(rope(x),rope(x+13.82/25),.014,.014,oak,5)
finish('Cord')
for i in range(25):
    x=(i-12)*13.82/25
    a,b=rope(x-.213),rope(x+.213)
    face([a,b,(x+.035,a[1]-.454,.01)],['ee5635','ffd35e','159497','f9dca4','ad3951'][i%5])
finish('Pennants')
save('bunting')
