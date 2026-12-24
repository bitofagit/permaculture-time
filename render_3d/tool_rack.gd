class_name ShedRack
extends Node3D
const V:=preload("res://sim/valley.gd")
const W:=preload("res://sim/walk.gd")
const Cam:=preload("res://render_3d/field_camera.gd")
const Book:=preload("res://sim/tool_list.gd")
const Grove:=preload("res://render_3d/orchard.gd")
const Blade:=preload("res://render_3d/cutting.gd")
const BOARD:=-1
const INK:=Color("143d38")
const BRASS:=Color("f6bf5c")
const IVORY:=Color("fff2cf")
const LOOK_RANGE:=3.7
var book:=Book.new()
var board:=Node3D.new()
var models:Array[Node3D]=[]
var cards:Array[Label3D]=[]
var overlay:=StandardMaterial3D.new()
var selected:=0
var face:=FontVariation.new()
var marker:MeshInstance3D
var last_pins:=PackedInt32Array()
var last_kit:=-1

func slab(parent:Node3D,at:Vector3,dim:Vector3,colour:Color) -> MeshInstance3D:
    var item:=MeshInstance3D.new()
    var cube:=BoxMesh.new()
    cube.size=dim
    var mat:=StandardMaterial3D.new()
    mat.albedo_color=colour
    mat.roughness=.73
    cube.material=mat
    item.mesh=cube
    parent.add_child(item)
    item.position=at
    return item

func sign_text(parent:Node3D,at:Vector3,title:String,height:float,colour:Color) -> Label3D:
    var label:=Label3D.new()
    label.text=title
    label.font=face
    label.font_size=58
    label.pixel_size=height/58.
    label.outline_size=0
    label.modulate=colour
    label.double_sided=false
    parent.add_child(label)
    label.position=at
    return label

func _ready() -> void:
    position=V.point(V.SHED)
    face.base_font=preload("res://art/DMSans.ttf")
    face.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):720.}
    overlay.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    overlay.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    overlay.albedo_color=Color(1.,.75,.17,.36)
    for t:int in range(1,W.TOOLS.size()):
        var model:=Grove.obj("kit"+str(t))
        add_child(model)
        models.append(model)
    # Reuse the carried mesh. Turn the shaft upright and fit its bounding
    # box between the adjacent hooks, including the blade of the scythe.
    for k:int in range(1,Book.Cut.NAMES.size()):
        var holder:=Node3D.new()
        var item:=MeshInstance3D.new()
        item.mesh=Blade.blade(k)
        holder.add_child(item)
        add_child(holder)
        item.rotation.x=-PI*.5
        if k in [Book.Cut.SCYTHE,Book.Cut.TRIM]:item.rotation.x=-1.11
        if k==Book.Cut.SCYTHE:item.rotation.y=-.69
        var box:=item.transform*item.get_aabb()
        var fit:=minf(1.56/box.size.y,.69/box.size.x)
        item.scale=Vector3.ONE*minf(fit,1.28)
        item.position=Vector3(0,.88,0)-box.get_center()*item.scale
        models.append(holder)
    for i:int in Book.SIZE:
        var x:=(i-2)*.8
        slab(self,Vector3(x,2.076,-1.35),Vector3(.726,.202,.085),INK)
        cards.append(sign_text(self,Vector3(x,2.076,-1.301),"",.106,IVORY))
    slab(self,Vector3(.0,2.38,-1.287),Vector3(1.56,.28,.09),INK)
    sign_text(self,Vector3(0.,2.38,-1.234),"TOOL LIST   >",.145,BRASS)
    add_child(board)
    board.position=Vector3(1.985,1.57,.39)
    board.rotation.y=-PI*.5
    marker=slab(board,Vector3.ZERO,Vector3(1.44,1.66,.080),Color("6a4126"))
    slab(board,Vector3(0,0,.046),Vector3(1.34,1.56,.029),INK)
    for side:float in [-1.,1.]:
        for y:float in [-.77,.77]:
            slab(board,Vector3(.65*side,y,.07),Vector3(.037,.037,.024),BRASS)
    sign_text(board,Vector3(0,.60,.068),"TOOL LIST",.171,IVORY)
    slab(board,Vector3(0,.456,.07),Vector3(1.10,.016,.007),BRASS)
    for i:int in Book.SIZE:
        var y:=.34-i*.181
        sign_text(board,Vector3(-.49,y,.07),str(i+1),.10,BRASS)
        cards.append(sign_text(board,Vector3(.032,y,.07),"",.112,IVORY))
    slab(board,Vector3(0,-.494,.070),Vector3(1.10,.012,.007),BRASS)
    sign_text(board,Vector3(0,-.626,.070),"E    OPEN CATALOGUE",.084,BRASS)

func arrange(w:W) -> void:
    var occupied:=w.kit|(book.edge<<16)
    if last_pins==book.pins and last_kit==occupied:return
    last_pins=book.pins.duplicate()
    last_kit=occupied
    for n:Node3D in models:n.visible=false
    for i:int in Book.SIZE:
        var t:=book.pins[i]
        var out:=book.out(w,t)
        var label:=book.name_of(t) if t else "Empty"
        cards[i].text=label
        cards[i+Book.SIZE].text=label
        var colour:=BRASS if out else (IVORY if t else Color("99b4aa"))
        cards[i].modulate=colour
        cards[i+Book.SIZE].modulate=colour
        if t==0 or out:continue
        var model:=models[t-1]
        model.position=Vector3((i-2)*.8,.24,-.95)
        model.visible=true

func hit(ray:Vector3,dir:Vector3,centre:Vector3,span:Vector3) -> float:
    var p:Variant=AABB(centre-span*.5,span).intersects_ray(ray,dir)
    if p==null:return INF
    var point:Vector3=p
    return point.distance_to(ray)

func under_sight(cam:Cam,w:W) -> int:
    if not V.at_rack(w.player):return 0
    var eye:=to_local(cam.global_position)
    var dir:=-cam.global_basis.z
    if eye.y>2.66 or absf(eye.x)>2.1 or eye.z>3.:return 0
    var best:=INF
    var result:=0
    if dir.x>.04:
        var board_hit:=hit(eye,dir,board.position,Vector3(.16,1.66,1.44))
        if board_hit<=LOOK_RANGE:
            best=board_hit
            result=BOARD
    if dir.z>-.02:return result
    for i:int in models.size():
        var model:=models[i]
        if not model.visible:continue
        var local:=eye-model.position
        # Give narrow shafts some tolerance without picking the spaces between tools.
        var shaft:=hit(local,dir,Vector3(0,.89,0),Vector3(.234,1.42,.25))
        var widths:Array[float]=[.48,.71,.39,.73,.68]
        var tip:=hit(local,dir,Vector3(0,.275,0),Vector3(widths[i] if i<widths.size() else .52,.58,.53))
        if i>=Book.BASE:
            var item:=model.get_child(0) as MeshInstance3D
            var bounds:=(item.transform*item.get_aabb()).grow(.07)
            shaft=hit(local,dir,bounds.get_center(),bounds.size)
            tip=INF
        if i==4:
            shaft=hit(local,dir,Vector3(0,.85,.09),Vector3(.66,.82,.36))
            tip=INF
        if i==3 or i==0:
            shaft=minf(shaft,hit(local,dir,Vector3(0,1.47,0),Vector3(.72 if i==3 else .36,.24,.20)))
        var d:=minf(shaft,tip)
        if d<best and d<=LOOK_RANGE:
            result=i+1
            best=d
    return result

func hover(t:int) -> void:
    if t==selected:return
    selected=t
    marker.material_overlay=overlay if t==BOARD else null
    for i:int in models.size():
        for item:Node in models[i].find_children("*","MeshInstance3D",true,false):
            (item as MeshInstance3D).material_overlay=overlay if i+1==t else null
