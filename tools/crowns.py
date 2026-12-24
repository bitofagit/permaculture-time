"""Bake the woodland and all five plantable trees with Blender in background mode.

    Blender -b -t 4 --python-exit-code 1 -P tools/crowns.py

All distances below are in tree heights. Mature field models are written in
metres. The nursery writes unit-height meshes so plant_form.gd can use the
same site and age scale as the rest of the seed catalogue. No mesh generation
is needed during a time seek.
"""
from pathlib import Path
exec(Path(__file__).with_name('craft.py').read_text().split('def tree(')[0])
UP=V((0,1,0))
GOLD=pi*(3.-m.sqrt(5.))
# Height, crown radius / height, clear trunk, trunk radius, bark and three
# leaf pigments. The different branching habits are in broadleaf() below.
profile={
 'apple':(5.9,.49,.23,.043,'715039','416528 739d2b 9bba43'),
 'damson':(4.1,.43,.26,.032,'4d3932','255534 51824a 89ac51'),
 'alder':(6.6,.36,.29,.031,'655342','215931 40753b 79a746'),
 'hawthorn':(4.4,.47,.15,.039,'645040','386527 689533 a4ba4f'),
 'willow':(6.1,.40,.31,.042,'6c5538','537c46 8fac4b b7c759'),
 'ash':(7.9,.42,.36,.034,'78634c','486531 729034 9eb846'),
 'rowan':(6.7,.34,.27,.026,'806855','365620 648336 96b347'),
 'poplar':(9.4,.18,.22,.029,'8e8064','435e27 74973b a7b546'),
 'fir':(7.65,.28,.21,.029,'684332','163e35 24664a 509458')
}

def radial(a):
    return V((cos(a),0,sin(a)))

def paint(name,scale):
    # A single draw surface uses the same seasonal attachment convention
    # for every species. Godot unpacks the UVs in canopy.gdshader.
    for v in pts:v*=scale
    data=[parts.get(i,(WOOD,V((0,0,0)))) for i in range(len(pts))]
    finish(name)
    mesh=bpy.data.objects[name].data
    for layer,coords in [('Part',[(k,1.-p.y*scale) for k,p in data]),
                         ('Joint',[(p.x*scale,1.-p.z*scale) for k,p in data])]:
        uv=mesh.uv_layers.new(name=layer)
        uv.data.foreach_set('uv',[v for loop in mesh.loops for v in coords[loop.vertex_index]])
    parts.clear()

def bough(points,widths,sides=5,shade=None):
    # Carry the previous radial frame along the centre line. Sharing the
    # rings at elbows avoids seams between a branch and its new extension.
    axis=(points[1]-points[0]).normalized()
    u=axis.cross(UP if abs(axis.y)<.90 else V((0,0,1))).normalized()
    pigment=color(shade or bark)
    strips=[r(.67,1.29) for _ in range(sides)]
    ring=None
    for i,(p,w) in enumerate(zip(points,widths)):
        axis=(points[min(i+1,len(points)-1)]-points[max(0,i-1)]).normalized()
        u=(u-axis*u.dot(axis)).normalized()
        v=axis.cross(u)
        prev=ring
        ring=[p+(u*cos(j*2*pi/sides)+v*sin(j*2*pi/sides))*w*r(.91,1.08) for j in range(sides)]
        if prev:
            for j in range(sides):
                face((prev[j-1],prev[j],ring[j],ring[j-1]),color(pigment,strips[j]*(.93+i*.036)))
    if sides>5:face(ring,pigment)

def leaf(p,aim,length,width,tone,tip=False):
    # An open spray of pointed, double-sided leaf blades. Rotate around
    # the midrib so the silhouettes still read from directly overhead.
    d=aim.normalized()
    across=d.cross(UP).normalized()
    across=(across+d.cross(across)*r(-1.15,1.15)).normalized()*width
    q=p+d*length
    mid=p.lerp(q,.47)
    a=mid+across
    b=mid-across
    first=len(pts)
    if tip:
        # Fold the larger foreground leaves along the central vein.
        a.y-=width*.35
        b.y-=width*.37
        face([p,q,a],tone,p-UP*.01)
        face([p,b,q],color(tone,.83),p-UP*.01)
    else:
        face([p,b,q,a],tone,p-UP*.01)
    tag(first,ROWAN if kind in ('rowan','damson') else LEAF,p)

def spray(p,d,size,light,count):
    base=R.choice(palette)
    a=m.atan2(d.z,d.x)
    end=p+d*size*.84+UP*size*r(.14,.62)
    bough([p,end],[size*.018,size*.005],3)
    for j in range(count):
        t=j/count
        basepoint=p.lerp(end,t)
        angle=a+j*GOLD
        direction=radial(angle)+UP*(r(-.62,.74)+.63*t)
        length=size*r(.53,.96)
        tone=color(base,light*r(.77,1.37)*(.83+.37*t))
        width=.31 if kind in ('alder','poplar','apple') else .245
        if kind in ('ash','rowan') and j%3==0:
            # Opposing leaflets on an ascending rachis.
            side=UP.cross(direction)
            reach=direction.normalized()*length
            for sign in [-1,1]:
                leaf(basepoint+reach*.16,direction+side*sign*1.52,length*.67,length*.138,tone)
            width=.17
        leaf(basepoint,direction,length,length*width,tone,j%4==1)

def tassel(p,a,length):
    # Thin willow switches fall below the branch instead of filling a ball.
    mid=p+radial(a)*length*.14-UP*length*.38
    end=p+radial(a+.28)*length*.19-UP*length
    bough([p,mid,end],[.0021,.0013,.00038],3,'827035')
    pigment=R.choice(palette)
    for k in range(20):
        t=k/20.
        foot=p.lerp(mid,t/.38) if t<.38 else mid.lerp(end,(t-.38)/.62)
        leaf(foot,radial(a+k*GOLD)*.55-UP,.061,.008,color(pigment,r(.75,1.34)))

def flowers(p):
    if kind not in ('apple','damson','rowan','hawthorn'):return
    for j in range(4):
        joint=p+radial(j*GOLD)*.013
        first=len(pts)
        for k in range(5):
            d=radial(k*1.257)
            side=d.cross(UP)
            petal=R.choice(['fff3eb','ffbbb0','ffdfdc'] if kind=='apple' else ['fff8dc','fffce5'])
            face([joint,joint+d*.009+side*.006,joint+d*.016+UP*.006,joint+d*.009-side*.006],petal)
        bud(joint+UP*.003,.004,'eeb638')
        tag(first,BLOSSOM,p)

def fruit(p):
    if kind not in ('apple','damson','rowan','hawthorn','alder'):return
    hue,n,w={'apple':('dc3c1b',1,.016),'damson':('643b7f',2,.010),
             'hawthorn':('cf3516',4,.007),'rowan':('f33911',8,.006),'alder':('563923',3,.007)}[kind]
    first=len(pts)
    q=p-UP*.026
    bough([p,q],[.0018,.001],3)
    for j in range(n):
        tip=q+radial(j*GOLD)*w*m.sqrt(j)*1.18-UP*r(0,w)
        if kind in ('rowan','hawthorn'):bud(tip,w,color(hue,r(.87,1.4)))
        else:oval(tip,(w,w*(1.38 if kind!='apple' else .97),w),color(hue,r(.83,1.38)),6,3)
    tag(first,APPLE if kind in ('apple','damson') else BERRY,p)

def trunk(stop,girth,lean):
    path=[-UP*.085,UP*.015,UP*.105,UP*stop*.49,UP*stop*.74,UP*stop]
    for i in range(2,len(path)):
        path[i]+=radial(i*2.6)*girth*r(.16,.68)+lean*path[i].y**2
    bough(path,[girth*f for f in (1.72,1.42,1.,.82,.54,.04)],12)
    for j in range(8):
        d=radial(j*GOLD)
        foot=d*girth*r(1.6,2.7)
        bough([UP*girth*r(1.4,3.),foot*.64+UP*.015,foot*1.38-UP*.039],
              [girth*.55,girth*.42,girth*.076],6)
    def point(h):
        for a,b in zip(path,path[1:]):
            if b.y>=h:return a.lerp(b,(h-a.y)/(b.y-a.y))
        return path[-1]
    return point

def broadleaf(stage,variant):
    # Reuse the architecture for one species but grow a new crown for each
    # site variant. The leader is never tied to this frame's weather or FPS.
    width=spread*[1.,.83,1.09,.95][variant]
    spire=kind in ('poplar','alder')
    stem_top=.97 if spire else (.79 if kind=='ash' else .72)
    if stage==1:
        bough([-UP*.024,UP*.4,UP*.86],[.025,.019,.009],6,'87a441')
        for j in range(6):
            h=.27+.113*j
            leaf(UP*h,radial(j*2.39)+UP*(j*.18-.16),.38-j*.025,.119-j*.009,color(palette[j%3],1.39),True)
        return
    if stage==2:
        points=[-UP*.03,UP*.32,UP*.62+radial(.2)*.029,UP*.97]
        bough(points,[.016,.012,.007,.002],7)
        for j in range(8):
            h=.28+.085*j
            p=points[1].lerp(points[2],(h-.32)/.30) if h<.62 else points[2].lerp(points[3],(h-.62)/.35)
            d=radial(j*GOLD)
            q=p+d*r(.08,.16)+UP*r(.1,.17)
            bough([p,q],[.006,.002],4)
            spray(q,d,.102,1.3,7)
        return
    young=stage==3
    girth=diameter*(.64 if young else 1.)
    lean=radial(variant*1.9)*(.02+.025*variant)
    stem=trunk(stem_top,girth,lean)
    limbs=(16 if spire else 13) if not young else 8
    if distant:limbs=9
    for j in range(limbs):
        t=(j+.15)/limbs
        a=j*GOLD+variant*.8+r(-.28,.28)
        d=radial(a)
        side=UP.cross(d)
        p=stem(clearance+(stem_top-clearance)*t*.975)
        # Side branches reach out, then rise. Pendulous species turn downward
        # at the tips. Smaller laterals near the apex close the silhouette.
        radius=width*r(.67,.94)*(1.-t**2.5)**.64
        if kind=='poplar':radius*=.72
        if young:radius*=.78
        top=.85+.075*t if spire else .68+.21*t
        rise=max(.025,top-p.y-.23*(1.-t)**2+r(-.07,.06))
        end=p+radius*d+UP*rise+lean*.49+side*r(-.064,.064)
        bend=.34 if kind in ('apple','hawthorn') else .58
        if kind=='willow':bend=.93
        knee=p+d*radius*.36+side*r(-.053,.056)+UP*rise*bend
        elbow=knee.lerp(end,.57)+UP*r(-.052,.053)
        thick=girth*r(.38,.61)*(1.-.68*t)
        bough([p,knee,elbow,end],[thick,thick*.76,thick*.46,.0038],7)
        levels=3 if young or distant else 6
        for k in range(levels):
            f=(k+.5)/levels
            start=knee.lerp(elbow,f*2.) if f<.5 else elbow.lerp(end,(f-.5)*2.)
            around=a+(-1 if k%2 else 1)*r(.45,1.65)
            axis=radial(around)
            reach=width*r(.22,.49)*(.81 if young else 1.)*(1.-.23*t)
            tip=start+axis*reach+UP*r(.05,.14)*(1.1-.62*t)
            join=start.lerp(tip,.53)+side*r(-.024,.024)+UP*r(-.036,.024)
            bough([start,join,tip],[thick*.41,.0043,.0013],4)
            count=2 if distant else (3 if young or kind=='willow' else 5)
            for twig in range(count):
                base=join.lerp(tip,twig/(count-1))
                bearing=around+twig*GOLD
                shoot=radial(bearing)
                reach=(.057 if kind=='poplar' else .098)*r(.6,1.11)
                crown=base+shoot*reach+UP*r(-.055,.066)
                bough([base,crown],[.0023,.0008],3)
                if kind=='willow' and twig>0:tassel(crown,bearing,r(.157,.402))
                else:
                    length=(.108 if distant else .083 if young else .067 if kind!='poplar' else .049)*r(.81,1.3)
                    spray(crown,shoot,length,.60+.72*crown.y,9 if distant else 12)
                if twig==count-1 and not young and not distant and k%2==0:
                    clusters.append(crown)
            if not distant:
                spray(join,d,.06,.91,7)

def evergreen(variant):
    stem=trunk(1.,diameter,radial(.4)*.023)
    for tier in range(14):
        t=tier/14
        size=(1.-t)**.69
        count=8-tier//4
        for j in range(count):
            d=radial(j*2*pi/count+tier*GOLD+r(-.18,.18))
            side=UP.cross(d)
            p=stem(clearance+t*(1.-clearance)+r(-.012,.012))
            length=spread*size*r(.77,1.09)*(1.-variant*.17)
            mid=p+d*length*.61-UP*length*.18
            end=p+d*length+UP*length*r(-.26,-.02)
            bough([p,mid,end],[.003+.006*size,.003,.0007],5)
            # A raised leader and an underside to each bough keep the
            # upper whorls legible without making solid conical tiers.
            first=len(pts)
            for sign in (-1,1):
                for j2 in range(5):
                    x=p.lerp(mid,j2*.2)
                    edge=x+side*sign*length*.28+d*length*.12
                    face([x,edge,end+UP*.008],color(palette[1],1.21),x-UP)
            tag(first,6,p)
            for k in range(10):
                u=k*.10
                start=p.lerp(mid,u/.61) if u<.61 else mid.lerp(end,(u-.61)/.39)
                for sign in [-1,1]:
                    aim=d*.82+side*sign*r(.63,1.25)
                    extent=length*(.36-.30*u)
                    tip=start+aim*extent-UP*(r(.15,.67)*extent)
                    front=tip-start
                    across=UP.cross(front).normalized()*extent*.49
                    c=color(R.choice(palette),(.8+.62*u)*(.68+t*.63))
                    first=len(pts)
                    for b in [-1,1]:
                        for j2 in range(4):
                            base=start.lerp(tip,.21*j2)
                            point=base+across*b*(1.-j2*.14)+front*.21-UP*.015*size
                            face([base,point,base+front*.34],c,base-UP*.1)
                    tag(first,6,start)

def build(name,variant=0,nursery=False,far=False):
    global kind,spread,clearance,diameter,bark,palette,clusters,distant
    kind=name
    distant=far
    height,spread,clearance,diameter,bark,shades=profile[name]
    palette=shades.split()
    seed=7301+list(profile).index(name)*723+variant*431
    for stage in ([1,2,3,4] if nursery else [4]):
        R.seed(seed+stage)
        clusters=[]
        if name=='fir':evergreen(variant)
        else:broadleaf(stage,variant)
        extent=max(p.y for p in pts)
        factor=(1. if nursery else height*(1.+variant*.021))/extent
        if nursery:
            paint(['','Shoot','Sapling','Young','Established'][stage],factor)
        # Mature trees retain the previous framework and fill in the ends
        # of the boughs. These shoots also make the fifth stage visible on
        # willow, which has no fruit display or harvest action.
        if nursery and clusters:
            for i,p in enumerate(clusters):
                d=radial(i*GOLD)
                if kind=='willow':tassel(p,i*GOLD,r(.28,.48))
                else:spray(p,d,.081,1.26,12)
            paint('CrownTips',factor)
        for p in clusters:
            flowers(p)
            fruit(p)
        if nursery and pts:paint('DisplayBearing',factor)
    target='crops/'+name if nursery else ('fell_ash' if far else name+('_'+str(variant) if variant else ''))
    if not nursery:paint('Tree',factor)
    save(target)

for kind_name,n in [('apple',1),('ash',4),('rowan',2),('poplar',2),('fir',2)]:
    for variant_index in range(n):build(kind_name,variant_index)
for kind_name in ['apple','damson','alder','willow','hawthorn']:
    build(kind_name,nursery=True)
build('ash',far=True)
