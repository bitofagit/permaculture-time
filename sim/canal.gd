extends RefCounted
## Coordinates in parish metres. Survey stations run north with increasing Z.
## One level pound. The old valley floor stays open below Nine Arches.
const LEVEL:=20.
const PATH:=20.42
const FIRST:=-1510.
const LAST:=806.
const SOUTH:=-517.
const NORTH:=-355.
const QUAY:=Vector2(242,-581)
const MOSS:=Vector2(-1108,-340)
const LANE:=Vector2(-230,-543)
const GARDENS:=Vector2(-230,-500)
const NAMES:Array[String]=["Nine Arches","Wharf & boats","Curlew Moss","Windfall Lane","South plots","Moor End ridge","Back fields","Towpath"]
const SITES:Array[Vector2]=[Vector2(202,-440),QUAY,MOSS,LANE,GARDENS,Vector2(425,-111),Vector2(73,-448),Vector2(238.9,-536)]
const LOOK:Array[Vector2]=[Vector2(234,-426),Vector2(234,-571),Vector2(-1108,-370),Vector2(-240,-554),Vector2(-246,-505),Vector2(405,-92),Vector2(73,-511),Vector2(238.9,-375)]

static func centre(z:float)->float:
    if z< -648.:return 234.-287.*smoothstep(0.,483.,-648.-z)
    if z< -329.:return 234.
    if z< -129.:return 234.+300.*smoothstep(-329.,-129.,z)
    return 534.-172.*smoothstep(111.,497.,z)

static func slope(z:float)->float:return centre(z+.5)-centre(z-.5)
static func scale_x(z:float)->float:return sqrt(1.+slope(z)**2)
static func across(p:Vector2)->float:return (p.x-centre(p.y))/scale_x(p.y)
static func width(z:float)->float:
    return 3.25+2.9*smoothstep(-622.,-602.,z)*(1.-smoothstep(-557.,-535.,z))

static func span(z:float)->bool:return z>SOUTH and z<NORTH
static func deck(p:Vector2)->bool:
    var gap:=absf(p.x-234.)
    return p.y>=SOUTH-2. and p.y<=NORTH+2. and gap>3.49 and gap<6.04

static func blocked(p:Vector2,gap:float)->bool:
    if p.x< -67.:return false
    if span(p.y):
        # The end walls and approach ramps have no through passage.
        if (p.y<SOUTH+2. or p.y>NORTH-2.) and absf(p.x-234.)<6.35+gap:return true
        return false
    return absf(across(p))<width(p.y)+minf(gap,1.45)

static func grade(p:Vector2,h:float)->float:
    if p.x< -1000.:
        var d:=maxf(absf(p.x+1108.)-83.,absf(p.y+376.)-108.)
        if d<25.:return lerpf(8.,h,smoothstep(0.,25.,d))
    if p.x< -160. and p.x> -285. and p.y< -469.:
        var d:=maxf(absf(p.x+222.)-50.,absf(p.y+524.)-48.)
        if d<12.:return lerpf(-.6,h,smoothstep(0.,12.,d))
    if p.x>4. and p.x<216. and p.y< -463. and p.y> -595.:
        var weight:=smoothstep(4.,20.,p.x)*(1.-smoothstep(205.,216.,p.x))*smoothstep(-595.,-543.,p.y)*smoothstep(463.,503.,-p.y)
        h=lerpf(h,-1.92+4.8*smoothstep(-22.,163.,p.x)+.89*sin(.068*p.x+.054*p.y),weight)
    if p.x< -120. or p.x>620.:return h
    var dx:=absf(p.x-centre(p.y))
    if dx>139.:return h
    if span(p.y):
        # The earth falls away immediately behind the masonry abutments.
        var end_distance:=minf(p.y-SOUTH,NORTH-p.y)
        if dx>48.:return h
        var base:=minf(h,5.3)
        var shoulder:=lerpf(19.82,base,smoothstep(0.,9.,end_distance))
        return lerpf(shoulder,h,smoothstep(9.,24.,dx))
    var lateral:=dx/scale_x(p.y)
    var cut:=maxf(0.,lateral-11.)
    # Wharf terrace and access lane above the farm drive.
    if p.y> -630. and p.y< -528. and p.x>234.:
        cut=minf(cut,maxf(absf(p.y+577.)-27.,dx-23.))
    if cut>46.:return h
    return lerpf(19.82,h,smoothstep(0.,46.,cut))

static func reserved(p:Vector2)->bool:
    if absf(p.x+1108.)<82. and absf(p.y+376.)<106.:return true
    if p.x< -169. and p.x> -274. and p.y< -463. and p.y> -577.:return true
    if p.x>13. and p.x<292. and p.y> -551. and p.y< -425.:return true
    if p.x< -86. or p.x>576.:return false
    return absf(p.x-centre(p.y))<12.*scale_x(p.y) or (p.y< -544. and p.y> -610. and p.x>232. and p.x<260.)

static func on_bank(p:Vector2)->bool:
    if p.x< -72. or span(p.y):return false
    var d:=absf(across(p))-width(p.y)
    return d>=0. and d<=3.1 or (p.y> -597. and p.y< -557. and p.x>=240.15 and p.x<253.15)

# Returns 1 on the upper deck, -1 at the rail, 0 on ordinary ground.
# Riding and walking beneath the aqueduct both keep the road's real height.
static func passage(a:Vector2,b:Vector2,upper:bool)->int:
    if absf(a.x-234.)>8. or a.y<SOUTH-3. or a.y>NORTH+3.:return 0
    if not upper or not deck(a):return 0
    if not span(b.y):return 0
    return 1 if deck(b) else -1

static func deck_at(p:Vector2,feet:float)->bool:
    return deck(p) and (feet>PATH-1. or not span(p.y))
