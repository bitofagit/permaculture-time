extends RefCounted
## Survey coordinates use the same metres as the drystone wall centre lines.
## Both approaches climb to one intact coping. Pick either direction in play.
## A gap in a ruined wall is simpler and belongs in intakes.gd instead.
class Bank:
    var at:Vector2
    var along:Vector2
    var normal:Vector2
    var timber:bool
    var run:float
    var width:float
    func _init(a:Vector2,b:Vector2,deck:bool,t:float)->void:
        at=a.lerp(b,t)
        along=(b-a).normalized()
        normal=along.orthogonal()
        timber=deck
        run=4.25 if timber else 5.65
        width=1.63 if timber else 3.72

    func local_height(across:float,side:float)->float:
        var d:=absf(across)
        var s:=absf(side)
        if d>=run or s>=width:return 0.
        if timber:return 1.29*(1.-d/run)
        # A soft toe and uneven outer shoulders. The worn double track
        # stays broad enough to take a trailer without a perfect line.
        var spread:=smoothstep(1.22,width,s)
        var shoulder:=spread*.13*sin(side*2.41+at.x*.52+across)
        return 1.245*(1.-smoothstep(.22,run,d))*(1.-spread)*(1.+shoulder)

    func height(p:Vector2)->float:
        return local_height((p-at).dot(normal),(p-at).dot(along))

static var sites:Array[Bank]=[]
static var cells:Dictionary={}

static func place(x:float,y:float,bx:float,by:float,wood:=false,t:=.5)->void:
    var bank:=Bank.new(Vector2(x,y),Vector2(bx,by),wood,t)
    sites.append(bank)
    # The diagonal of either patch is under eight metres. Only read the
    # short list for this bucket when sampling the tyre or a boot.
    var base:=Vector2i((bank.at/16.).floor())
    for dz:int in range(-1,2):
        for dx:int in range(-1,2):
            var key:=base+Vector2i(dx,dz)
            if not cells.has(key):cells[key]=[]
            var list:Array=cells[key]
            list.append(bank)

static func _static_init()->void:
    # Follow the wavy line in Footholds.wall_at around the home orchard.
    for mark:Vector3 in [Vector3(27,23,1),Vector3(-29,23,0),Vector3(25,8,0),Vector3(-31,8,1),Vector3(-21,-20,0),Vector3(23,-20,1),Vector3(-17,-32,1),Vector3(21,-32,0)]:
        var z:=mark.y
        var slope:=0.
        if mark.y!=23.:
            z+=sin(mark.x*.16)*2.8
            slope=.448*cos(mark.x*.16)
        place(mark.x-1.,z-slope,mark.x+1.,z+slope,mark.z>0.)
    # Longhouse, hay closes and the drove lane.
    place(-123,-12,-130,-32,true,.62)
    place(-127,38,-131,22)
    place(-123,-12,-104,-14,true)
    place(-84,-10,-78,1,false,.28)
    place(-50,-21,-69,-24,false,.48)
    place(-130,-32,-122,-48)
    place(-69,-24,-78,1,true)
    place(-87,-33,-103,-30)
    place(-87,61,-113,65)
    place(-54,49,-73,53,false,.39)
    place(-12,65,-27,77)
    # The western meadows and the valley below the tractor.
    place(-167,-122,-164,-85)
    place(-164,-155,-167,-122,true)
    place(-164,-163,-167,-190)
    place(-167,-190,-165,-225,true)
    place(-122,-69,-93,-70)
    place(-68,-69,-50,-71,true,.69)
    place(-76,-247,-55,-249)
    place(-55,-249,-25,-247,true)
    place(-57,-58,-31,-55)
    place(-31,-55,-13,-59,true,.49)
    # East of the farm. An escape route from both sides of a close.
    place(57,24,81,28,true)
    place(58,9,84,7)
    place(53,-19,73,-24,true)
    place(86,-10,84,7)
    place(55,-32,51,-45,true)
    place(36,-53,19,-54)
    place(27,-85,24,-73,true)
    place(58,73,74,65,true)
    place(43,42,60,41)
    place(60,41,84,48)
    place(109,19,102,1,true)
    # Low fields and the far side of the beck.
    place(-157,-305,-117,-295)
    place(-110,-344,-88,-344,true,.69)
    place(-71,-344,-56,-344)
    place(-12,-402,-12,-466,true,.31)
    place(-148,-499,-89,-503)
    place(-165,-353,-166,-418,true)
    place(49,-405,86,-394)
    place(96,-460,161,-472,true)
    place(255,-457,288,-459)
    place(34,-140,26,-129,true)
    place(23,-170,37,-182)
    place(-203,-315,-215,-310,true)

static func near(p:Vector2)->Bank:
    var key:=Vector2i((p/16.).floor())
    if not cells.has(key):return null
    for bank:Bank in cells[key]:
        if p.distance_squared_to(bank.at)<49. and bank.height(p)>0.:return bank
    return null

static func rise(p:Vector2)->float:
    var bank:=near(p)
    return bank.height(p) if bank else 0.
