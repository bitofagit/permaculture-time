extends "res://ui/graphite.gd"
## Ink studies for Lint's comparison pages. Lay out each in a 300 × 135
## rectangle and cache the lines after the first visit. The pictures are
## diagrams. No progress, weather or random state is read while drawing.
const WATER:=Color("2E6B79")
const SKY:=Color("83B5B3")
const RUST:=Color("A44525")
const STRAW:=Color("D1A24D")
const GREEN:=Color("819454")
const BARK:=Color("835531")

func arrow(p:Vector2,q:Vector2,colour:Color)->void:
    var dir:=(q-p).normalized()
    line(p,q,2.,colour)
    for side:float in [-1.,1.]:
        line(q,q-dir*11.+dir.orthogonal()*4.*side,2.3,colour)

func soil(y:float)->void:
    for i:int in 42:
        var p:=Vector2(12+i*6.5,y+.91*sin(.64*i))
        line(p,p+Vector2(7,.24*cos(i)),2.35,FAWN)
        line(p+Vector2(2,4),p+Vector2(-6,13.+5.*sin(i*3.)),1.,FAWN)
        if i%3==1:line(p+Vector2(4,17),p+Vector2(8,17),1.31,BARK)

func seedling(x:float,y:float,h:float)->void:
    var base:=Vector2(x,y)
    var tip:=base+Vector2(.12*h,-h)
    curve([base,base+Vector2(-.12,-.28)*h,tip+Vector2(-.04,.25)*h,tip],2.3,MOSS)
    for j:int in 4:
        var s:=1. if j%2 else -1.
        var p:=base.lerp(tip,.33+.172*j)
        var q:=p+Vector2(.19*s,-.086)*h
        oval(q,Vector2(.217,.073)*h,-.48*s,1.72,MOSS,GREEN if j<2 else Color("B6B95E"))
        line(p,q+Vector2(.14*s,-.064)*h,1.,MOSS)

func leaves(x:float,y:float)->void:
    for i:int in 7:
        var p:=Vector2(x+(i-3)*14,y-4.-3.1*sin(i*2.31))
        oval(p,Vector2(17,4.6),sin(i*1.74)*.29,1.3,BARK,STRAW if i%2 else Color("BC7546"))
        line(p-Vector2(14,0),p+Vector2(15,0),1.02,BARK)

func straw(x:float,y:float,n:int)->void:
    for j:int in n:
        var v:=j/float(n)
        var pos:=Vector2(x+sin(j*2.28)*45*(1.-v*.67),y-v*n*1.14)
        var side:=Vector2(20,0).rotated(.58*sin(j*1.4))
        line(pos-side,pos+side,4.5,STRAW)
        line(pos-side+Vector2.DOWN*2,pos+side+Vector2.DOWN*2,1.15,FAWN)

func study_plot(key:String)->void:
    match key:
        "hoof":
            soil(100)
            oval(Vector2(114,95),Vector2(88,9),-.04,1.7,WATER,SKY)
            for j:int in 4:
                for s:float in [-1.,1.]:
                    var p:=Vector2(48+j*39+s*5,28+j*14)
                    oval(p,Vector2(4,10),s*.24,1.8,LEAD,FAWN)
            seedling(236,98,76)
            arrow(Vector2(206,31),Vector2(201,77),WATER)
            for j:int in 3:line(Vector2(68+j*27,113),Vector2(112+j*27,113),2.,BARK)
        "salt":
            soil(83)
            seedling(49,83,64)
            seedling(230,83,29)
            line(Vector2(142,9),Vector2(142,123),7.,LEAD)
            line(Vector2(142,13),Vector2(142,121),3.,SKY)
            for j:int in 5:line(Vector2(146,27+j*10),Vector2(152,27+j*10),1.8,LEAD)
            for i:int in 3:
                var y:=111.+6*i
                curve([Vector2(15,y),Vector2(80,y-8),Vector2(178,y+5),Vector2(283,y-5)],1.8,WATER)
            for k:int in 16:
                var p:=Vector2(173+k*6.3,78.-3.*sin(k))
                oval(p,Vector2(4,3),k*.18,1.1,BARK,PARCHMENT)
        "hunters":
            oval(Vector2(143,79),Vector2(119,35),-.22,2.6,MOSS,Color("BDC988"))
            line(Vector2(17,107),Vector2(254,54),2.1,MOSS)
            for j:int in 7:
                var p:=Vector2(83+j*24,92.-j*5.4)
                line(p,p+Vector2(6,-24),1.38,MOSS)
                line(p,p+Vector2(17,18),1.25,MOSS)
            for i:int in 7:
                var a:=Vector2(93+17*i,83.-4*i+9*sin(i*2.8))
                oval(a,Vector2(5.3,4.2),-.49,1.3,LEAD,LEAD)
                for j:int in 3:line(a+Vector2(j*3-5,-6),a+Vector2(j*3-2,6),1.2,LEAD)
            oval(Vector2(219,42),Vector2(15,11),-.61,1.81,LEAD,RUST)
            oval(Vector2(207,52),Vector2(6,5),-.54,1.57,LEAD,LEAD)
            line(Vector2(208,51),Vector2(231,33),1.6,LEAD)
            for j:int in 4:oval(Vector2(214+4*j,38+7*(j%2)),Vector2(2,2),0,1.,LEAD,LEAD)
        "gust":
            soil(105)
            for i:int in 3:
                var p:=Vector2(24,25+i*29)
                arrow(p,p+Vector2(65+7*sin(i),0),WATER)
                arrow(p+Vector2(116,0),p+Vector2(144+6*sin(i),0),WATER)
            for j:int in 6:line(Vector2(110,14+16*j),Vector2(128,19+16*j),6.,FAWN)
            seedling(220,104,70)
        "heap":
            soil(104)
            straw(78,98,61)
            leaves(219,98)
            for j:int in 45:
                var q:=Vector2(221+cos(j*1.91)*45*(1.-j/62.),85.-j*.93)
                oval(q,Vector2(9.,4.),sin(j*2.),1.12,LEAD,BARK if j%2 else GREEN)
            for j:int in 3:line(Vector2(215+j*11,15),Vector2(208+j*11,31),2.62,WATER)
        "mulch":
            soil(90)
            seedling(152,90,78)
            straw(74,87,16)
            straw(226,88,16)
            for i:int in 5:
                var p:=Vector2(151,90)
                var q:=Vector2(100+i*26,124.-7*sin(i))
                curve([p,p+Vector2(5,19),q+Vector2(4,-17),q],1.74,BARK)
        "turn":
            for s:float in [-1.,1.]:
                var y:=51.+17*s
                line(Vector2(12,y),Vector2(121,y),3.,BARK)
                line(Vector2(161,y),Vector2(255,y),3.,BARK)
            line(Vector2(117,34),Vector2(167,34),3.,BARK)
            oval(Vector2(252,50),Vector2(32,24),0.,2.,BARK,Color("CEAB7A"))
            arrow(Vector2(19,50),Vector2(107,50),WATER)
            curve([Vector2(109,50),Vector2(149,53),Vector2(139,84),Vector2(139,99)],9.,SKY)
            oval(Vector2(138,109),Vector2(40,11),-.1,2.,WATER,SKY)
            arrow(Vector2(140,71),Vector2(140,102),WATER)
        "rill":
            for j:int in 4:
                var o:=Vector2(6,12+j*7)
                curve([o,o+Vector2(74,11),o+Vector2(155,86),o+Vector2(262,83)],1.8,BARK)
            arrow(Vector2(46,9),Vector2(159,57),WATER)
            arrow(Vector2(163,58),Vector2(220,80),WATER)
            for i:int in 31:
                var p:=Vector2(247+31*sin(i),91.+i*.82)
                oval(p,Vector2(5,2),cos(i*1.43)*.16,1.1,FAWN,STRAW)
        "layers","nurse":
            soil(108)
            for j:int in 2:
                var x:=79.+j*69.
                line(Vector2(x-3,106),Vector2(x+6,32),8.,BARK)
                for i:int in 7:
                    var p:=Vector2(x+6,30)
                    var d:=Vector2.from_angle(i*.95)*36
                    oval(p+d*.73,Vector2(29,7),d.angle(),1.72,MOSS,GREEN if i%2 else Color("B4B950"))
            if key=="nurse":seedling(111,108,42)
            else:
                for j:int in 8:
                    var q:=Vector2(203+j*9,108)
                    var p:=q+Vector2(7,-42.+8*cos(j*2.4))
                    line(q,p,1.88,FAWN)
                    oval(p,Vector2(3.4,10),.25,1.6,FAWN,STRAW)
            oval(Vector2(250,22),Vector2(13,13),0.,1.8,FAWN,STRAW)
            for j:int in 3:line(Vector2(224+j*14,31),Vector2(211+j*13,49),2.,STRAW)
        "rest":
            soil(107)
            for i:int in 43:
                var p:=Vector2(14+i*6.3,107)
                var d:=Vector2(12*sin(i*2.3),-(61. if i>21 else 14.)*(1.+.3*cos(i*1.83)))
                curve([p,p+d*.64,p+d*.88,p+d],2.9,GREEN if i%3 else MOSS)
            for i:int in 2:line(Vector2(131+i*20,22),Vector2(131+i*20,109),4.9,BARK)
            for j:int in 4:line(Vector2(131,31+j*18),Vector2(150,31+j*18),3.25,FAWN)
        "return":
            soil(92)
            seedling(192,92,73)
            leaves(196,87)
            for i:int in 5:
                var p:=Vector2(42,20+12*i)
                line(p,p+Vector2(69,2*sin(i)),6.3,BARK)
            for j:int in 2:line(Vector2(57+34*j,11),Vector2(59+34*j,80),3.,STRAW)
            arrow(Vector2(119,48),Vector2(154,71),MOSS)
            for i:int in 16:
                oval(Vector2(151+i*7,112+6*sin(i)),Vector2(4,3),sin(i),1.1,BARK,BARK)

func diagram(c:CanvasItem,key:String,origin:Vector2)->void:
    if not sheets.has(key):
        marks=[]
        study_plot(key)
        sheets[key]=marks
    study(c,key,origin,1.28)
