extends "res://render_3d/joinery.gd"
## A hoop of bent willow, woven sides, checked napkin and produce in a
## single vertex-painted surface. The prop origin sits in the carrier's hand.
var kind:=""

## Make an oval fruit out of small patches, like strips of peel. p is the centre. The
## three components of r set the width, height and depth from the centre.
func fruit(p:Vector3,r:Vector3,colour:String)->void:
    for j:int in 5:
        var a:=PI*j/5.
        var b:=PI*(j+1)/5.
        for i:int in 9:
            var u:=TAU*i/9.
            var v:=TAU*(i+1)/9.
            var x:=Vector3(cos(u),0,sin(u))
            var z:=Vector3(cos(v),0,sin(v))
            var first:=p+r*(x*sin(a)+Vector3.UP*cos(a))
            var second:=p+r*(z*sin(a)+Vector3.UP*cos(a))
            var third:=p+r*(z*sin(b)+Vector3.UP*cos(b))
            var fourth:=p+r*(x*sin(b)+Vector3.UP*cos(b))
            tri(first,second,third,colour)
            tri(first,third,fourth,colour)

func ring(y:float,r:float,width:float,colour:String)->void:
    for i:int in 22:
        var p:=TAU*i/22.
        var q:=TAU*(i+1)/22.
        rod(Vector3(cos(p)*r,y,sin(p)*r),Vector3(cos(q)*r,y,sin(q)*r),width,colour,5)

## Build one basket downwards from the hand. Negative y values put the base below the
## handle. The rings form the weave, the rods the upright canes and the little boxes
## the checked cloth.
func build()->void:
    cone(Vector3(0,-.475,0),Vector3(0,-.268,0),.156,.219,"995329",22)
    for i:int in 8:
        ring(-.462+i*.026,.16+i*.008,.013,str(["d59550","b36c38","d68b44"][i%3]))
    for i:int in 19:
        var radial:=Vector3(cos(i*TAU/19.),0,sin(i*TAU/19.))
        rod(radial*.172-Vector3.UP*.47,radial*.227-Vector3.UP*.27,.009,"e3ac64",5)
    ring(-.264,.221,.018,"f0b966")
    for i:int in 20:
        var a:=PI*i/20.
        var b:=PI*(i+1)/20.
        rod(Vector3(.216*cos(a),.27*sin(a)-.27,0),Vector3(.216*cos(b),.27*sin(b)-.27,0),.017,"ba713e" if i%2 else "d99b51",7)
    rod(Vector3(-.056,0,0),Vector3(.056,0,0),.026,"663623")
    for side:int in [-1,1]:
        for col:int in 5:
            for row:int in 4:
                var p:=Vector3((col-2)*.042,-.267-row*.042,side*(.235-.010*row))
                # Try replacing the red b33229 with a blue such as 375e8a. Adding the
                # row and column numbers and keeping the remainder after division by
                # two alternates the checks.
                box(p,Vector3(.043,.044,.014),"fff2d2" if (row+col)%2 else "b33229")
    if kind=="carrot" or kind=="daikon":
        for i:int in 4:
            var top:=Vector3(.068*(i-1.5),-.118-.022*(i%2),.072)
            cone(top-Vector3(.042,.169,.08),top,.009,.047,"e57623" if kind=="carrot" else "ede7bf")
            for j:int in 3:cone(top,top+Vector3((j-1)*.063,.087,.02),.024,.008,"73a242")
    elif kind in ["rosemary","wild_garlic","water_mint","lettuce","winter_cabbage","broad_bean","climbing_bean"]:
        for j:int in 16:
            var v:=Vector3(cos(j*2.4),0,sin(j*2.4))
            var start:=Vector3(v.x*.06,-.28,v.z*.06)
            var top:=start+Vector3(v.x*.126,.19+.053*sin(j*8.),v.z*.126)
            cone(start,top,.016,.004,"5e7a34")
            for s:int in 3:
                var p:=start.lerp(top,.25+.26*s)
                var thick:=.044 if kind in ["winter_cabbage","lettuce"] else .019
                fruit(p,Vector3(thick,.05,thick),str(["5c9c3c","99b940","b2ca61"][j%3]))
    elif kind=="squash":
        fruit(Vector3(0,-.21,0),Vector3(.174,.138,.174),"eb8d23")
        rod(Vector3(0,-.1,0),Vector3(.02,-.034,0),.017,"587237")
    else:
        var shade:="da4223" if kind in ["apple","tomato","alpine_strawberry"] else ("644475" if kind in ["blackcurrant","damson"] else ("97b746" if kind=="gooseberry" else "deaa4a"))
        for i:int in 7:
            var at:=Vector3(.132*cos(i*TAU/7.),-.228+(i%3)*.021,.132*sin(i*TAU/7.))
            fruit(at,Vector3(.072,.073,.071),shade if i%3 else ("f7952f" if kind=="apple" else shade))
            rod(at+Vector3.UP*.055,at+Vector3(.02,.097,0),.007,"573824",5)
            fruit(at+Vector3(.04,.083,0),Vector3(.037,.012,.024),"81ab45")
