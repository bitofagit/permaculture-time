extends Node3D
## One short, interruptible flourish. Never award stock from an animation
## callback. A player may already have opened the clock or picked again.
const V:=preload("res://sim/valley.gd")
const Grove:=preload("res://render_3d/orchard.gd")
const Walker:=preload("res://render_3d/walker.gd")
const Cam:=preload("res://render_3d/field_camera.gd")
var hamper:=Grove.obj("hamper")
var samples:Array[Node3D]=[]
var origin:=Vector3.ZERO
var elapsed:=0.
var type:=0

func _ready() -> void:
    add_child(hamper)
    for asset:String in ["pippin","taproot","head_leaf"]:
        for i:int in 3:
            var item:=Grove.obj(asset)
            add_child(item)
            samples.append(item)
    hide()

func begin(site:Vector2,id:String,tree:bool) -> void:
    type=1 if id in ["carrot","daikon","potato"] else (0 if tree or id in ["tomato","alpine_strawberry","gooseberry","blackcurrant","bramble"] else 2)
    origin=V.point(site,2.14 if tree else .27)
    elapsed=0.
    show()

func update_pick(dt:float,farmer:Walker,cam:Cam) -> void:
    if not visible:return
    elapsed+=dt
    if elapsed>1.44 or cam.kind!=Cam.Kind.WALK or not cam.on_field():
        hide()
        return
    var gather:=sin(PI*minf(1.,elapsed/1.18))
    var reach:=smoothstep(.04,.38,elapsed)*(1.-smoothstep(.61,1.16,elapsed))
    farmer.rotation.y=lerp_angle(farmer.rotation.y,cam.yaw,1.-exp(-dt*12.))
    farmer.rig.position.y-=.153*gather
    farmer.rig.rotation.x=-.24*reach
    farmer.head.rotation.x+=.28*gather
    for arm:Node3D in farmer.arms:arm.rotation.x+=1.45*reach
    var hand:=farmer.position+farmer.basis*Vector3(.41,1.02-.12*gather,-.63)
    if cam.hidden:hand=cam.global_transform*Vector3(.29,-.39,-1.12)
    var size:=.01+.99*smoothstep(0.,.18,elapsed)*(1.-smoothstep(1.12,1.44,elapsed))
    hamper.scale=Vector3.ONE*size
    hamper.position=hand
    hamper.rotation=Vector3(-.09,cam.yaw,.09*sin(10.*elapsed))
    for i:int in samples.size():
        var item:=samples[i]
        var j:=i%3
        # The head is one cabbage even though its yield is counted in portions.
        item.visible=i>=type*3 and i<type*3+3 and elapsed>.102*j and (type!=2 or j==1)
        if not item.visible:continue
        var t:=clampf((elapsed-.1*j)/.87,0.,1.)
        var end:=hand+farmer.basis*Vector3(.125*(j-1),.211,.06*(j%2))
        var arc:=4.*t*(1.-t)
        item.position=origin.lerp(end,t)+Vector3.UP*arc*(1.53-.145*j)
        item.position+=farmer.basis.x*arc*(.36+.18*j)
        item.rotation=Vector3(t*TAU,1.52*j,arc*2.)
        item.scale=Vector3.ONE*size*(.71+(.92 if type==2 else .63)*arc)
