# Shared objects used by the Mossbeck node. Follow any of the short names below back
# to its preload path. For example, V.cell() is defined in sim/valley.gd. A path
# beginning res:// starts in the folder containing project.godot.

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
# Walk is a script. Walk.new() makes one farm from it. The := tells Godot to work out
# the type from the value on the right. Start here to find the garden, water, jobs and
# stores.
var state:=Walk.new()
var weather:=Weather.new()
var rills:=Rills.new()
var wildlife:=Wildlife.new()
var ranch:=preload("res://render_3d/ranch.gd").new()
var trimmer:=preload("res://render_3d/cutting.gd").new()
var cabbage_lift:=preload("res://render_3d/cabbage_lift.gd").new()
var yard_rig:=preload("res://render_3d/muck_yard.gd").new()
var stock:=preload("res://render_3d/smallholding.gd").new()
var land:=Land.new()
var kennel:=preload("res://render_3d/kennel.gd").new()
var spray:=preload("res://physics_juice/soil_spray.gd").new()
const Spadeful:=preload("res://render_3d/spadeful.gd")
var spadeful:=Spadeful.new()
var field_cover:=preload("res://render_3d/field_cover.gd").new()
var contact:=preload("res://render_3d/earth_surface.gd").new()
var rides:=preload("res://render_3d/rides.gd").new()
var estate:=preload("res://render_3d/estate_walk.gd").new()
var grove:=Grove.new()
var farmer:=Walker.new()
# Nell and the player use the same kind of body, with separate poses. main.gd calls
# setup() on each one.
var mate:=Walker.new()
var extra_hand:=preload("res://render_3d/farmhand.gd").new()
var cam:=Cam.new()
var marks:=Marks.new()
var hud:=HUD.new()
var survey_map:=preload("res://ui/survey_map.gd").new()
var sound:=Sound.new()
var cloud:=0.
var flow_time:=.0
var checking:=false
var closing:=false
# The clock operates on the farm we made above. Creating another Walk here would give
# the timeline a different garden from the one on screen.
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
var last_play_usec:=0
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

## Select a tool for two different views. On foot the farmer can hold it. From above a
## practised tool becomes a brush for queuing jobs. Zero means empty hands.
func choose(t:int) -> void:
    if not clock.editable():return
    hud.packet=-1
    hud.bed_hand=-1
    hud.no_dig=false
    if cam.kind==Cam.Kind.PLAN:
        if not state.learned(t):
            if t==4:
                var hint:="On foot, equip 4 and hold click while walking" if state.can_use(t) else "Collect it from the shed, then work on foot"
                hud.toast("Rotavator   ·   %d/%d passes   ·   %s"%[state.experience[t],Walk.USES,hint])
            else:hud.toast("Practise with this tool three times first")
            return
        hud.brush=t
        hud.watch_cell=-1
        return
    if not state.can_use(t):
        hud.toast("Collect this tool from the shed first")
        return
    if state.holding.barrow.carried:
        if clock.testing:
            hud.toast("Return to the present to stow the cabbage")
            return
        if state.stow_cabbage():
            cabbage_lift.reset()
            changed=true
            hud.toast("Winter cabbage   ·   In the basket")
    park_cart(t==0)
    if trimmer.cutting.tool==trimmer.Cut.SAW and trimmer.cutting.progress>0.:sound.timber("cancel")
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
