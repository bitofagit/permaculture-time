extends Node3D
var climbing_rig:=preload("res://render_3d/climbing.gd").new()
const V:=preload("res://sim/valley.gd")
const Walk:=preload("res://sim/walk.gd")
const Cam:=preload("res://render_3d/field_camera.gd")
const Marks:=preload("res://render_3d/markers.gd")
const Weather:=preload("res://physics_juice/weather.gd")
const Rills:=preload("res://physics_juice/rills.gd")
const Wildlife:=preload("res://physics_juice/wildlife.gd")
const Land:=preload("res://render_3d/surface.gd")
const Grove:=preload("res://render_3d/orchard.gd")
const Walker:=preload("res://render_3d/walker.gd")
const Sound:=preload("res://audio/soundscape.gd")
const HUD:=preload("res://ui/hud.gd")
var state:=Walk.new()
var weather:=Weather.new()
var rills:=Rills.new()
var wildlife:=Wildlife.new()
var ranch:=preload("res://render_3d/ranch.gd").new()
var trimmer:=preload("res://render_3d/cutting.gd").new()
var yard_rig:=preload("res://render_3d/muck_yard.gd").new()
var stock:=preload("res://render_3d/smallholding.gd").new()
var land:=Land.new()
var kennel:=preload("res://render_3d/kennel.gd").new()
var rides:=preload("res://render_3d/rides.gd").new()
var estate:=preload("res://render_3d/estate_walk.gd").new()
var grove:=Grove.new()
var farmer:=Walker.new()
var mate:=Walker.new()
var cam:=Cam.new()
var marks:=Marks.new()
var hud:=HUD.new()
var sound:=Sound.new()
var cloud:=0.
var flow_time:=.0
var checking:=false
var closing:=false
var clock:=preload("res://sim/timeline.gd").new(state)
var survey:=preload("res://render_3d/survey.gd").new()
var equipment:=preload("res://render_3d/equipment.gd").new()
var dragging:="":
    set(value):
        dragging=value
        if value!="scrub":hud.fine_step=0.
var captured:=false
var test_move:=Vector2.ZERO
var changed:=true
var selecting:=false
var wake:=-1
var prev_kind:=0
var last_tile:=-1
var hold:=.0
var previous_tip:=Vector2.INF
var previous_mode:=Walk.Mode.FARM

func park_cart(announce:bool=true)->void:
    var c:=state.holding.barrow
    if not c.pushing or clock.testing:return
    c.pushing=false
    sound.play_take("barrow_set_down")
    yard_rig.reset()
    if announce:hud.toast("Barrow parked   ·   Your load stays in it")
    changed=true

func choose(t:int) -> void:
    if not clock.editable():return
    hud.packet=-1
    hud.no_dig=false
    if cam.kind==Cam.Kind.PLAN:
        if not state.learned(t):
            hud.toast("Practise with this tool three times first")
            return
        hud.brush=t
        hud.watch_cell=-1
        return
    if not state.can_use(t):
        hud.toast("Collect this tool from the shed first")
        return
    park_cart(t==0)
    trimmer.cutting.tool=trimmer.Cut.NONE
    trimmer.cutting.reset()
    dragging=""
    cam.free_pointer=false
    cam.end_glance()
    hud.kit=false
    state.held=t
    clock.remember(["kit",state.kit,t])
    sound.play("brass")

func near_shed() -> bool:
    return cam.kind==Cam.Kind.WALK and V.at_rack(state.player) and clock.editable() and cam.on_field()

func take(t:int) -> void:
    var book:=hud.book
    if not near_shed() or t<1 or t>=book.COUNT:return
    if t>book.BASE:
        choose(0)
        trimmer.cutting.tool=t-book.BASE
    else:
        state.kit|=1<<t
        choose(t)
    book.edge=trimmer.cutting.tool
    hud.menu=""
    hud.target=0
    equipment.rack.arrange(state)
    equipment.rack.hover(0)
    hud.toast(book.name_of(t)+" equipped")

func show_book() -> void:
    if not near_shed():return
    hud.book.edge=trimmer.cutting.tool
    hud.book.open(state,hud.target)
    hud.book_notice=""
    hud.kit=false
    hud.readout=false
    hud.tip_left=0.
    hud.menu="Catalogue"
    dragging=""
    equipment.rack.hover(0)

func book_action(id:String) -> void:
    if id=="shelf_close":
        hud.menu=""
        cam.free_pointer=false
        return
    if not near_shed():return
    if id.begins_with("edge_"):
        var k:=id.trim_prefix("edge_").to_int()
        if k>0 and k<trimmer.Cut.NAMES.size():take(hud.book.BASE+k)
        return
    var book:=hud.book
    hud.book_notice=""
    if id.begins_with("filter_"):
        book.category=id.trim_prefix("filter_").to_int()
        book.page=0
        book.selected=0
    elif id.begins_with("row_"):book.selected=id.trim_prefix("row_").to_int()
    elif id.begins_with("star_"):
        var id_tool:=id.trim_prefix("star_").to_int()
        book.selected=id_tool
        hud.book_notice=book.toggle(id_tool)
        if hud.book_notice=="":
            hud.book_notice=book.name_of(id_tool)+" removed from favourites"
            if book.pins.has(id_tool):
                hud.book_notice=book.name_of(id_tool)+" added to favourites"
                if book.out(state,id_tool):hud.book_notice+="   ·   Return it to hang it up"
        equipment.rack.arrange(state)
    elif id=="previous":book.page-=1
    elif id=="next":book.page+=1
    elif id=="take":take(book.selected)
    elif id=="return" and book.selected>book.BASE and book.out(state,book.selected):
        choose(0)
        book.edge=0
        equipment.rack.arrange(state)
        hud.book_notice=book.name_of(book.selected)+" returned"
    elif id=="return" and book.selected>0 and state.kit&(1<<book.selected):
        var t:=book.selected
        state.kit&=~(1<<t)
        if state.held==t:state.held=0
        clock.remember(["kit",state.kit,state.held])
        equipment.rack.arrange(state)
        hud.book_notice=Walk.TOOLS[t]+(" returned to its hook" if book.pins.has(t) else " returned to storage")
        sound.play("brass")
    book.refresh(state)

func handle_book_key(key:Key) -> void:
    var book:=hud.book
    match key:
        KEY_ESCAPE,KEY_I,KEY_J:book_action("shelf_close")
        KEY_E,KEY_ENTER,KEY_KP_ENTER:book_action("take")
        KEY_F:
            if book.selected>0:book_action("star_"+str(book.selected))
        KEY_UP,KEY_DOWN:
            var ids:=book.entries(state)
            if ids.is_empty():return
            var index:=posmod(ids.find(book.selected)+(1 if key==KEY_DOWN else -1),ids.size())
            book.selected=ids[index]
            book.page=floori(index/float(book.SIZE))
        KEY_LEFT:book_action("previous")
        KEY_RIGHT:book_action("next")
var boots_view:=preload("res://render_3d/first_person.gd").new()
