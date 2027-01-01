extends "res://ui/ink.gd"
## A north-up sheet. In the valley +Z points north and -X points east.
## Only these projections know screen coordinates. Everything else uses
## the same (X, Z) metres as the walking code, even at high zoom.
const V:=preload("res://sim/valley.gd")
const R:=V.Reach
const I:=R.Vale
const W:=preload("res://sim/walk.gd")
const L:=W.Lots
const Visit:=preload("res://render_3d/inspector.gd")
const Estate:=preload("res://render_3d/estate_walk.gd")
const Grove:=preload("res://render_3d/orchard.gd")
const RELIEF:=preload("res://art/parish_relief.png")
const PAPER:=Color("F5E7C5")
const PRINT:=Color("243F39")
const LAKE:=Color("508C94")
const RED:=Color("B74227")
const ROAD:=Color("F4E1B5")
const ROOF:=Color("A26345")
const GRASS:=Color("91AA69")
const GARDEN:=Rect2(-14.45,-12.42,28.9,24.84)
var region:=Rect2(R.MIN,R.MAX-R.MIN)
var frame:=Rect2()
var focus:=Vector2.ZERO
var metres:=4. # pixels per metre
var here:=Vector2.ZERO
var facing:=Vector2.UP
var pin:=Vector2.INF
var world_id:=""
var case_name:=""
var board:=Control.new()
var chart:=Control.new()
var roofs:Array[Rect2]=[]
var walls:=PackedVector2Array()
var gates:=PackedVector2Array()
var trees:=PackedVector2Array()
var plants:=PackedVector2Array()
var vehicles:=PackedVector2Array()
var targets:=PackedVector2Array()
var tags:Array[String]=[]
var min_zoom:=PackedFloat32Array()
var routes:Array[PackedVector2Array]=[]
var water:Array[PackedVector2Array]=[]
var navigation:=PackedVector2Array()
var widths:=PackedFloat32Array()
var places:Array[Rect2]=[]
var hand:=Vector2.INF
var reticle:=false

func _ready()->void:
    super._ready()
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    board.mouse_filter=Control.MOUSE_FILTER_IGNORE
    board.clip_contents=true
    add_child(board)
    chart.mouse_filter=Control.MOUSE_FILTER_IGNORE
    board.add_child(chart)
    chart.draw.connect(draw_sheet)
    make_routes()
    hide()

func local(p:Vector2)->Vector2:return frame.size*.5+(focus-p)*metres
func project(p:Vector2)->Vector2:return frame.position+local(p)
func unproject(pixel:Vector2)->Vector2:return focus-(pixel-frame.get_center())/metres
func constrain(p:Vector2)->Vector2:return p.clamp(region.position,region.end)
func inside(p:Vector2)->bool:return p==constrain(p)
func box(r:Rect2)->Rect2:return Rect2(local(r.end),r.size*metres)
func road(points:PackedVector2Array,width:=3.)->void:
    routes.append(points)
    widths.append(width)

# The cart tracks, river bends and road service are already mathematical
# paths. Keep a single copy of each centre line rather than scanning
# thousands of land cells as the pointer moves.
func make_routes()->void:
    var main:=PackedVector2Array()
    for z:int in range(-262,-39):main.append(Vector2(R.bank_x(z),z))
    water.append(main)
    var beck:=PackedVector2Array([main[-1]])
    for z:int in range(-40,41):beck.append(Vector2(V.channel(z),z))
    water.append(beck)
    var branch:=PackedVector2Array()
    for x:int in range(13,311,2):branch.append(R.ORIGIN+Vector2(x,R.T.arm_z(x)))
    water.append(branch)
    var low:=PackedVector2Array()
    for z:int in range(-int(R.T.LIMIT),int(R.T.LIMIT)+1,2):
        low.append(R.ORIGIN+Vector2(R.T.channel(z),z))
        var at:=z+R.ORIGIN.y
        navigation.append(Vector2(I.Canal.centre(at),at))
    road(PackedVector2Array([Vector2(-230,-448),Vector2(-230,-465),Vector2(-227,-469),Vector2(-230,-477),Vector2(-230,-569)]),3.9)
    for z:float in [-500.,-519.,-543.,-567.]:road(PackedVector2Array([Vector2(-268,z),Vector2(-176,z)]),2.8 if z!=-543. else 5.8)
    for i:int in 6:
        var x:=W.Parish.AT[i].x
        road(PackedVector2Array([Vector2(x,-432),Vector2(x,-490 if i==5 else -543)]),2.4)
    road(PackedVector2Array([Vector2(-1108,-370),Vector2(-1108,-337),Vector2(-1175,-337),Vector2(-1175,-362),Vector2(-1162,-362),Vector2(-1162,-445),Vector2(-1052,-445),Vector2(-1052,-337),Vector2(-1108,-337)]),2.5)
    water.append(low)
    for e:Vector4 in I.Streets.RUNS:road(PackedVector2Array([Vector2(e.x,e.y),Vector2(e.z,e.w)]),6.2)
    var bus:=I.Road.new()
    var lane:=PackedVector2Array()
    for i:int in range(0,ceili(bus.length),2):lane.append(bus.at(i))
    road(lane,6.2)
    var drive:=PackedVector2Array()
    for x:int in range(-28,287,2):drive.append(Vector2(x,I.Streets.north(x)))
    for x:int in range(286,-29,-2):drive.append(Vector2(x,I.Streets.south(x)))
    road(drive,4.)
    road(PackedVector2Array([Vector2(-176,-426),Vector2(-152,-426)]),4.)
    road(PackedVector2Array([Vector2(-230,-426),L.CENTRE]),3.8)
    var track:=PackedVector2Array([Vector2(-161,-275),Vector2(-161,-254)])
    for z:int in range(-254,29):track.append(Vector2(R.track(z),z))
    road(track,4.2)
    var top:=PackedVector2Array([Vector2(-111,28)])
    for x:int in range(-41,128):top.append(Vector2(x,V.lane(x) if x<40 else R.east_lane(x)))
    road(top,3.8)
    var tow:=PackedVector2Array()
    for z:int in range(-87,26):tow.append(Vector2(R.towpath(z) if z< -40 else V.path(z),z))
    road(tow,2.4)
    road(PackedVector2Array([Vector2(-163,-159),Vector2(-3,-159)]),3.6)
    road(PackedVector2Array([Vector2(-86,-64),Vector2(74,-64)]),3.2)
    road(PackedVector2Array([Vector2(-106,9),Vector2(-106,28)]),3.)
    road(PackedVector2Array([Vector2(60,-86),Vector2(60,-64)]),2.5)
    var approach:=PackedVector2Array()
    for x:int in range(12,111):approach.append(R.ORIGIN+Vector2(x,R.T.market_path(x)))
    road(approach,3.)

func landmark(p:Vector2,label:String,threshold:=0.)->void:
    targets.append(p)
    tags.append(label)
    min_zoom.append(threshold)

func building(p:Vector2,dimensions:Vector2)->void:roofs.append(Rect2(p-dimensions*.5,dimensions))

func capture(w:W,land:Estate,orchard:Grove,visit:Visit)->void:
    targets.clear()
    tags.clear()
    min_zoom.clear()
    roofs.clear()
    trees.clear()
    plants.clear()
    walls.clear()
    gates.clear()
    vehicles.clear()
    case_name=""
    region=Rect2(R.MIN,R.MAX-R.MIN)
    if visit:
        case_name="Inspector %02d · %s"%[visit.assignment+1,visit.lesson.place]
        region=GARDEN
        for wall:AABB in visit.walls:
            roofs.append(Rect2(wall.position.x,wall.position.z,wall.size.x,wall.size.z))
        for i:int in visit.sites.size():
            var q:=visit.sites[i]
            landmark(Vector2(q.x,q.z),"Site "+str(i+1))
        landmark(visit.lesson.perch,"Owl")
        trees=visit.tree_dots.duplicate()
        return
    # Copy geometry once when the sheet opens. Render no live 3D cameras
    # and never give the map write access to the farm or a forecast.
    walls=land.intakes.survey_lines.duplicate()
    gates=PackedVector2Array(land.intakes.gates)
    vehicles=w.ings.parks.duplicate()
    for r:Rect2 in land.precinct.spans:roofs.append(r)
    for r:Rect2 in land.obstacles:roofs.append(r)
    for p:Vector2 in orchard.trees:trees.append(p)
    plants=w.garden.sites.duplicate()
    for pen:PackedInt64Array in w.holding.fields.pens:
        var radius:=W.Pasture.span(pen[W.Pasture.KIND])
        building(W.Pasture.site(pen),Vector2.ONE*(radius*2.+1.))
    building(V.BARN,Vector2(7.86,5.92))
    building(V.SHED,Vector2(5.04,3.74))
    for p:Vector2 in [V.STORE,V.GARAGE]:building(p,Vector2(6.32,5.24))
    landmark(R.HOUSE,"Longhouse",2.)
    landmark(V.SPAWN,"Mossbeck Farm")
    landmark(R.FIELDS,"Four Fields")
    landmark(I.CENTRE,"Lower Ings")
    landmark(I.GROUP,"Mossbeck")
    landmark(I.Road.CLUB,"Moor End")
    landmark(R.ORIGIN,"Low Beck")
    landmark(I.Canal.MOSS,"Curlew Moss")
    landmark(Vector2(234,-436),"Nine Arches")
    landmark(I.Canal.QUAY,"Mossbeck Wharf",.35)
    landmark(Vector2(234,-644),"Lift bridge",.8)
    landmark(I.Canal.LANE,"Windfall Lane",.4)
    landmark(I.Canal.GARDENS,"South plots",1.25)
    landmark(Vector2(119,-491),"Back fields",.56)
    landmark(Vector2(534,46),"Mossbeck Canal",.33)
    landmark(Vector2(-1108,-370),"Bird hide",1.9)
    landmark(Vector2(423,-110),"Moor End ridge",.7)
    landmark(L.CENTRE,"Thimble End",1.35)
    landmark(R.BYRE,"Byre",1.6)
    landmark(R.BRIDGE,"Packhorse Bridge",1.3)
    landmark(R.MILL,"Mill",2.)
    landmark(R.RUIN,"Ruin",1.7)
    landmark(I.CHAPEL,"Old Chapel",3.)
    landmark(I.LIBRARY,"Library",9.)
    landmark(V.BARN,"Farmhouse",5.)
    landmark(V.STORE,"Barn",7.)
    landmark(V.SHED,"Tool shed",9.)
    landmark(V.GARAGE,"Garage",9.)
    landmark(V.WELL,"Well",15.)
    for j:int in W.Parish.AT.size():
        if j!=W.Parish.HOME:landmark(W.Parish.AT[j],W.Parish.PLACES[j],2.25 if j<6 else 5.)
    for j:int in I.PATCHES.size():landmark(I.PATCHES[j],I.PLACES[j],7.)
    for j:int in I.Links.ORDER.size():landmark(I.Links.GREENS[I.Links.ORDER[j]],"Green "+str(j+1),3.5)
    for j:int in R.T.SITES.size():landmark(R.ORIGIN+R.T.SITES[j],R.T.PLACES[j],1.2)
    for j:int in vehicles.size():landmark(vehicles[j],I.NAMES[j],6.)
    for j:int in L.SITE.size():landmark(L.point(j),L.NAMES[j],17.)

func area(p:Vector2)->String:
    if case_name!="":return case_name
    var distance:=24.*24.
    var label:=""
    for i:int in targets.size():
        var d:=p.distance_squared_to(targets[i])
        if d<distance:
            distance=d
            label=tags[i]
    if label!="":return label
    if absf(I.Canal.across(p))<6.4:return "Mossbeck Canal"
    if p.distance_to(I.Canal.MOSS)<96.:return "Curlew Moss"
    if I.owns(p):return "Mossbeck Farm"
    if I.town(p):return "Mossbeck"
    if I.Links.on_grass(p):return "Moor End"
    return "Low Beck valley"

func visible_area()->Rect2:return Rect2(focus-frame.size*.5/metres,frame.size/metres)

func ribbon(line:PackedVector2Array,width:float,c:Color)->void:
    var n:=maxf(1.,width*metres)
    var view:=visible_area().grow(8.+width)
    var run:=PackedVector2Array()
    for i:int in line.size():
        var p:=line[i]
        if view.has_point(p) or (i>0 and view.intersects(Rect2(line[i-1],p-line[i-1]).abs().grow(.01))):
            if run.is_empty() and i>0:run.append(local(line[i-1]))
            run.append(local(p))
        elif run.size()>0:
            if run.size()>1:chart.draw_polyline(run,c,n,true)
            run.clear()
    if run.size()>1:chart.draw_polyline(run,c,n,true)

func terrain()->void:
    var view:=visible_area()
    if case_name!="":
        chart.draw_rect(box(region),Color("D5CC97"))
        return
    chart.draw_texture_rect(RELIEF,box(region),false)
    for r:Rect2 in I.DEED:chart.draw_rect(box(r),Color("6A903E35"))
    for dx:int in 2:
        for dz:int in 2:
            var field:=Rect2(R.FIELDS+Vector2(-76+80*dx,-83+86*dz),Vector2(72,80))
            chart.draw_rect(box(field),Color("D6AC62BB") if dx==dz else Color("81A061BD"))
    chart.draw_rect(box(Rect2(I.ORIGIN,Vector2(I.COLS,I.ROWS)*4.)),Color("E1B45FB8"))
    for i:int in I.Links.GREENS.size():
        var g:=I.Links.GREENS[i]
        var tee:=I.Links.TEES[i]
        chart.draw_line(local(g),local(tee),GRASS,12.*metres,true)
        chart.draw_circle(local(g),6.*metres,Color("74A15D"))
    for sand:Vector2 in I.Links.SAND:chart.draw_circle(local(sand),4.*metres,Color("ECE0AE"))
    for i:int in 6:
        var x:=W.Parish.AT[i].x
        chart.draw_rect(box(Rect2(x-15,-490 if i==5 else -543,30,30 if i==5 else 77)),Color("739552" if i in [0,1,3] else "BB9568"))
    for side:float in [-1.,1.]:
        for x:float in Estate.Quarter.PLOTS:
            chart.draw_rect(box(Rect2(x-3.8,-506.4+side*8.8,7.6,12.8)),Color("678B49" if side<0 else "76974D"))
    for pond:Vector4 in [Vector4(-1108,-408,43,27),Vector4(-1146,-337,21,17)]:
        var shore:=PackedVector2Array()
        for j:int in 42:
            shore.append(local(Vector2(pond.x,pond.y)+Vector2.from_angle(j*TAU/42.)*Vector2(pond.z,pond.w)))
        chart.draw_colored_polygon(shore,LAKE)
    for j:int in water.size():
        var width:float=[5.7,1.6,5.2,4.9][j]
        ribbon(water[j],width,LAKE)
    for pass_no:int in 2:
        for i:int in routes.size():
            var width:=widths[i]
            ribbon(routes[i],width+(1.35/metres if pass_no==0 else 0.),Color("886F50") if pass_no==0 else ROAD)
    ribbon(navigation,12.7,Color("B09971"))
    ribbon(navigation,6.5,Color("2E7882"))
    chart.draw_rect(box(Rect2(227.85,-602,12.3,45)),Color("2E7882"))
    for s:float in [-5.6,5.6]:
        chart.draw_line(local(Vector2(234.+s,-517)),local(Vector2(234.+s,-355)),Color("614839"),maxf(1.,metres*.69),true)
    for j:int in range(0,walls.size(),2):
        if view.intersects(Rect2(walls[j],walls[j+1]-walls[j]).abs().grow(.01)):
            chart.draw_line(local(walls[j]),local(walls[j+1]),Color("59543E"),maxf(1.35,.43*metres),true)
    if metres>2.:
        for point:Vector2 in gates:
            if view.has_point(point):chart.draw_circle(local(point),3.,Color("FFF3B6"),true,-1.,true)
        for crossing:V.Banks.Bank in V.Banks.sites:
            if not view.has_point(crossing.at):continue
            var off:=crossing.normal*crossing.run
            chart.draw_line(local(crossing.at-off),local(crossing.at+off),Color("C48444"),maxf(2.,metres*.86),true)
    if view.intersects(Rect2(L.CENTRE-Vector2(18,15),Vector2(36,30))):
        for s:float in [-1.,1.]:
            for j:int in 3:
                for k:int in 2:
                    var center:=L.CENTRE+Vector2(s*(5.59+k*7.68),8.-7.*j)
                    chart.draw_rect(box(Rect2(center-Vector2(2.85,2.35),Vector2(5.7,4.7))),Color("4C7E51") if s<0 else Color("886338"))

func symbols()->void:
    var view:=visible_area().grow(3.)
    for r:Rect2 in roofs:
        if not r.intersects(view):continue
        var rect:=box(r)
        var thin:=minf(r.size.x,r.size.y)<.65
        if thin and metres<1.6:continue
        if not thin:chart.draw_rect(Rect2(rect.position+Vector2(1.4,1.6),rect.size),Color("413A3255"))
        chart.draw_rect(rect,Color("665541") if thin else ROOF)
        if not thin and metres>1.3:chart.draw_rect(rect,Color("623D2E"),false,1.25)
    for q:Vector2 in trees:
        if not view.has_point(q):continue
        var r:=maxf(1.75,1.34*metres)
        chart.draw_circle(local(q),r,Color("376744"),true,-1.,true)
        if metres>3.:
            chart.draw_circle(local(q)-Vector2.ONE*r*.16,r*.71,Color("628955"),true,-1.,true)
            chart.draw_circle(local(q),maxf(1.1,.125*metres),Color("3C593D"))
    if metres>=5.:
        for p:Vector2 in plants:
            if view.has_point(p):chart.draw_circle(local(p),maxf(1.8,.26*metres),Color("255B39"))
        for p:Vector2 in vehicles:
            if view.has_point(p):chart.draw_circle(local(p),5.,Color("235B69"),true,-1.,true)

func grid(step:float)->void:
    var bounds:=visible_area()
    for axis_id:int in 2:
        var value:=ceilf(bounds.position[axis_id]/step)*step
        while value<=bounds.end[axis_id]:
            var p:=local(Vector2.ONE*value)
            var axis:="X" if axis_id==0 else "Z"
            var a:=Vector2(p.x,0) if axis_id==0 else Vector2(0,p.y)
            var b:=Vector2(p.x,frame.size.y) if axis_id==0 else Vector2(frame.size.x,p.y)
            chart.draw_line(a,b,Color("3B493B58"),1.,true)
            if p[axis_id]>68. and p[axis_id]<frame.size[axis_id]-40.:
                var loc:=a+Vector2(4,18 if axis_id==0 else -5)
                chart.draw_string(bold,loc,axis+" "+("%.0f"%value),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("2A463D"))
            value+=step

func labels()->void:
    places.clear()
    for p:Vector2 in [here,pin]:
        if p.is_finite():places.append(Rect2(local(p)-Vector2(13,34),Vector2(26,48)))
    var safe:=Rect2(Vector2(8,24),frame.size-Vector2(16,54))
    for i:int in targets.size():
        if metres<min_zoom[i]:continue
        var pt:=local(targets[i])
        if not safe.has_point(pt):continue
        var title:=tags[i]
        var length:=bold.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+14.
        for side:Vector2 in [Vector2(11,-12),Vector2(-length-11,-12),Vector2(-length*.5,18),Vector2(-length*.5,-50)]:
            var rect:=Rect2((pt+side).round(),Vector2(length,24))
            if not safe.encloses(rect):continue
            var blocked:=false
            for other:Rect2 in places:
                if rect.grow(4).intersects(other):
                    blocked=true
                    break
            if blocked:continue
            places.append(rect)
            chart.draw_line(pt,rect.get_center(),PRINT,1.5,true)
            chart.draw_circle(pt,3.3,PRINT,true,-1.,true)
            chart.draw_rect(rect,Color("FAEBCDEA"))
            chart.draw_string(bold,rect.position+Vector2(7,18),title,HORIZONTAL_ALIGNMENT_LEFT,-1,16,PRINT)
            break

func draw_sheet()->void:
    if not visible:return
    var r:=Rect2(Vector2.ZERO,frame.size)
    chart.draw_rect(r,Color("AEAA8C"))
    terrain()
    symbols()
    var step:=1000.
    for n:float in [2.,5.,10.,20.,50.,100.,200.,500.]:
        if n*metres>=96.:
            step=n
            break
    grid(step)
    labels()
    var person:=local(here)
    var ray:=-facing.normalized()
    var pos:=person.clamp(Vector2.ONE*15.,frame.size-Vector2.ONE*15.)
    if not r.has_point(person):ray=pos.direction_to(person)
    chart.draw_circle(pos,13.,PAPER,true,-1.,true)
    chart.draw_circle(pos,11.,Color("155A54"),true,-1.,true)
    chart.draw_colored_polygon(PackedVector2Array([pos+ray*10.,pos-ray*6.+ray.orthogonal()*6.,pos-ray*3.,pos-ray*6.-ray.orthogonal()*6.]),Color.WHITE)
    if pin.is_finite():
        var tip:=local(pin)
        var top:=tip+Vector2.UP*23.
        chart.draw_line(tip,top,PRINT,4.,true)
        chart.draw_circle(tip,4.,PAPER,false,1.8,true)
        chart.draw_circle(top,10.,PAPER,true,-1.,true)
        chart.draw_circle(top,8.2,RED,true,-1.,true)
        chart.draw_circle(top+Vector2(-2,-2),2.4,PAPER,true,-1.,true)
    var cursor:=frame.size*.5 if reticle else hand-frame.position
    if r.has_point(cursor):
        for d:Vector2 in [Vector2.RIGHT,Vector2.DOWN]:
            chart.draw_line(cursor-d*11.,cursor+d*11.,PAPER,3.,true)
            chart.draw_line(cursor-d*11.,cursor+d*11.,PRINT,1.,true)
    var compass:=Vector2(frame.size.x-44.,49.)
    chart.draw_circle(compass,30.,PRINT,true,-1.,true)
    chart.draw_arc(compass,27.,0.,TAU,48,BRASS,1.3,true)
    chart.draw_string(bold,compass+Vector2(-5,-6),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,14,PAPER)
    chart.draw_colored_polygon(PackedVector2Array([compass+Vector2(0,-4),compass+Vector2(8,16),compass+Vector2(0,11),compass+Vector2(-8,16)]),BRASS)
    var scale_at:=Vector2(20,frame.size.y-23.)
    chart.draw_rect(Rect2(scale_at-Vector2(9,27),Vector2(step*metres+18,39)),Color("F7EACDDA"))
    chart.draw_string(bold,scale_at-Vector2(0,7),"%.0f m"%step,HORIZONTAL_ALIGNMENT_LEFT,-1,14,PRINT)
    chart.draw_line(scale_at,scale_at+Vector2.RIGHT*step*metres,PRINT,3.)
    for offset:float in [0.,.5,1.]:
        var point:=scale_at+Vector2.RIGHT*step*metres*offset
        chart.draw_line(point+Vector2.UP*4.,point+Vector2.DOWN*3.,PRINT,2.)
