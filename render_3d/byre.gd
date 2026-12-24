extends "res://render_3d/joinery.gd"
## Mesh coordinates are relative to the centre of a proposed field.
## The very same builder draws the sky preview and the finished shelter.
const P:=preload("res://sim/pasture.gd")
const V:=preload("res://sim/valley.gd")
const WOOD:="a06943"
const DARK:="603c29"
const TRIM:="efc889"
const SLATE:="415460"
var origin:=Vector2.ZERO
var angle:=0.

func surface(q:Vector2,lift:float=0.)->Vector3:
    var p:=origin+q.rotated(-angle)
    return Vector3(q.x,V.height(p.x,p.y)-V.height(origin.x,origin.y)+lift,q.y)

# Use the highest sampled corner for a level footing. A triangulated
# skirt blends the sill into the sampled hillside over three edge rings.
# This is a local visual earthwork, never a free source of simulated water.
func footing(p:Vector2,half:Vector2)->Vector3:
    var corner:=surface(p)
    var outline:=PackedVector2Array()
    for side:int in 4:
        for i:int in 8:
            var q:=Vector2(-1.+i*.25,-1.).rotated(side*PI*.5)*half
            outline.append(q)
            corner.y=maxf(corner.y,surface(p+q).y)
    corner.y+=.08
    box(corner+Vector3.DOWN*.12,Vector3(2.*half.x,.24,2.*half.y),"8c8170")
    var last:=PackedVector3Array()
    for ring:int in 4:
        var row:=PackedVector3Array()
        for j:int in outline.size()+1:
            var u:=ring/3.
            var q:=outline[j%outline.size()]
            q+=q.normalized()*u*(.76+.07*sin(j*PI*.5))
            var edge:=surface(p+q,.018-u*u*.055)
            edge.y=lerpf(corner.y-.058,edge.y,smoothstep(0.,1.,u))
            row.append(edge)
            if not ring or not j:continue
            var tone:String=["89765d","996742","917048","88804b"][ring]
            tri(last[j-1],last[j],edge,tone)
            tri(last[j-1],edge,row[j-1],tone)
        last=row
    return corner

func boundary(r:float,fence:int,stage:int)->void:
    var height:=P.HEIGHTS[fence]
    for side:int in 4:
        var prior:=Vector3.ZERO
        for i:int in 9:
            var q:=Vector2(lerpf(-r,r,i/8.),-r).rotated(PI*.5*side)
            var foot:=surface(q,-.07)
            if not (side==2 and i==4):
                beam(foot,foot+Vector3.UP*(height+.18),.095,WOOD)
                box(foot+Vector3.UP*(height+.18),Vector3(.124,.049,.124),TRIM)
            if i and stage>0 and not (side==2 and i in [4,5]):
                var rails:int=[2,4,5][fence]
                for n:int in rails:
                    var up:=Vector3.UP*(height-.42*n+.043)
                    beam(foot+up,prior+up,.066 if fence==0 else .035,TRIM if n==0 else WOOD)
                if fence>0:
                    for n:int in 3:
                        var start:=prior.lerp(foot,(n+1)*.25)
                        rod(start,start+Vector3.UP*height,.009,SLATE,4)
            prior=foot
    if stage==3 and fence==2:
        for i:int in range(-6,7):
            var x:=r*i/6.
            for j:int in 2:
                var q:=Vector2(x,r).rotated(j*PI*.5)
                var end:=Vector2(x,-r).rotated(j*PI*.5)
                rod(surface(q,height),surface(end,height),.012,"87989b",4)

func shelter(row:PackedInt64Array,stage:int)->ArrayMesh:
    var k:=row[P.KIND]
    var r:=P.span(k)
    origin=P.site(row)
    angle=P.axis(row[P.TURN])
    var centre:=P.pivot(k)
    var base:=footing(centre,P.extent(k))
    if k!=P.BEE:boundary(r,row[P.FENCE],stage)
    if stage==0:
        if row[P.TIMBER]>0:
            var butt:=surface(centre+Vector2(0,.93))
            cone(butt,butt+Vector3.UP*.86,.22,.16,DARK)
            rod(butt+Vector3.UP*.85,butt+Vector3.UP*.89,.155,TRIM)
            for i:int in 6:
                var chip:=butt+Vector3(.33*sin(i*4.),.56+.18*sin(i),.16*cos(i))
                box(chip,Vector3(.079,.029,.043),TRIM)
        for i:int in 5:
            box(base+Vector3(-.21,.05+i*.06,.17),Vector3(1.21,.053,.205),TRIM if i%2 else WOOD)
        return bake()
    if k==P.BEE:
        for s:float in [-1.,1.]:
            var at:=base+Vector3(s*.425,.06,0)
            for i:int in (3 if stage==3 else stage):
                box(at+Vector3.UP*(.165+i*.29),Vector3(.658,.277,.73),"e2a332" if i%2 else "f8df9e")
                box(at+Vector3(0,.178+i*.29,.369),Vector3(.23,.046,.035),DARK)
            box(at+Vector3(0,.032,.297),Vector3(.72,.06,.51),WOOD)
        if stage==3:
            box(base+Vector3.UP*1.03,Vector3(1.81,.12,1.14),SLATE)
            fittings(base+Vector3.UP*1.1,row[P.ROOF],.71)
        return bake()
    var tall:=2.04 if P.large(k) else (1.23 if P.bird(k) or k==P.RABBIT else 1.67)
    var high:=base+Vector3.UP*tall
    var paint:String=["ad573d","398170","a77a4d","85473a","617951"][k%5]
    for s:float in [-1.,1.]:
        for z:float in [-.81,.81]:
            var p:=base+Vector3(1.23*s,0,z)
            beam(p,p+Vector3.UP*tall,.125,DARK)
        beam(high+Vector3(-1.28,0,s*.81),high+Vector3(1.28,0,s*.81),.11,TRIM)
        beam(high+Vector3(s*1.23,0,-.85),high+Vector3(s*1.23,0,.85),.115,WOOD)
        if stage>=2:
            for i:int in 8:
                var mid:=base+Vector3(s*1.214,tall*.5,-.686+.195*i)
                box(mid,Vector3(.108,tall-.04,.189),paint)
            box(base+Vector3(s*.934,tall*.5,.805),Vector3(.56,tall-.09,.076),paint)
            beam(high+Vector3(.69*s,0,.85),base+Vector3(.69*s,0,.85),.074,TRIM)
    if stage==1:return bake()
    box(base+Vector3(0,tall*.5,-.8),Vector3(2.39,tall,.096),paint)
    for z:float in [-.88,.88]:
        tri(high+Vector3(-1.32,0,z),high+Vector3(1.32,0,z),high+Vector3(0,.45,z),paint)
    if stage==2:return bake()
    for s:float in [-1.,1.]:
        var start:=high+Vector3(0,.476,0)
        var end:=high+Vector3(s*1.453,-.019,0)
        prism(start,end,Vector3.UP*.057,Vector3.BACK*1.071,SLATE)
        for z:float in [-1.07,1.07]:beam(start+Vector3.BACK*z,end+Vector3.BACK*z,.083,TRIM)
    fittings(high+Vector3.UP*.527,row[P.ROOF],1.)
    var trough:=surface(Vector2(r-.88,.45))
    box(trough+Vector3.UP*.197,Vector3(.63,.451,1.13),DARK)
    box(trough+Vector3.UP*.426,Vector3(.568,.014,1.01),"62a3ab" if row[P.WATER] else "97704c")
    if k in [P.DUCK,P.GOOSE,P.BUFFALO]:
        var pond:=surface(Vector2(-1.,.7))
        rod(pond-Vector3.UP*.12,pond+Vector3.UP*.117,.74,"659eaa",18)
    elif k==P.GOAT:
        box(surface(Vector2(-1.,0.),.182),Vector3(.84,.45,.713),"968672")
    elif P.bird(k):
        beam(base+Vector3(0,.113,.89),surface(centre+Vector2(0,1.74)),.212,WOOD)
        beam(base+Vector3(-.57,.53,.71),base+Vector3(.57,.53,.71),.077,TRIM)
    return bake()

func fittings(top:Vector3,roof:int,scale_factor:float)->void:
    if roof&P.SOLAR:
        for side:float in [-1.,1.]:
            for n:int in 4:
                var at:=top+Vector3(.04*side,.035,-.61+n*.41)*scale_factor
                var end:=at+Vector3(1.18*side,-.39 if scale_factor==1. else 0.,0)*scale_factor
                prism(at,end,Vector3.UP*.029,Vector3.BACK*.195*scale_factor,"235386")
                beam(at,end,.025,"98b5cf")
                for i:int in 4:
                    var p:=at.lerp(end,i*.25)+Vector3.UP*.034
                    beam(p-Vector3.BACK*.18*scale_factor,p+Vector3.BACK*.18*scale_factor,.014,"7eafca")
    if roof&P.GUTTER:
        var start:=top+Vector3(-1.41,-.58 if scale_factor==1. else .0,0)*scale_factor
        rod(start+Vector3.BACK*scale_factor,start-Vector3.BACK*scale_factor,.064,"9aa99d")
        var base:=surface(Vector2(start.x,start.z+.42))
        base.z=start.z+.42
        rod(start+Vector3.BACK*.42,base+Vector3.UP*.55,.043,SLATE)
        rod(base,base+Vector3.UP*.71,.249,"337e7c",12)
        rod(base+Vector3.UP*.69,base+Vector3.UP*.77,.26,SLATE,12)
