extends "res://village.gd"
## A farm file contains a playable present. The live timeline, menus and
## animations are temporary and never become part of that present.
const Files:=preload("res://sim/farm_files.gd")
const INTERVAL:=300.
var files:=Files.new()
var until_save:=INTERVAL
var skip_exit_save:=false
var fresh_load:=false

func start_files(root:String) -> void:
    files.setup(root,state,view_state(),posture())
    hud.files=files
    if not files.rows.is_empty():farm_menu(true)

func farm_menu(startup:bool=false) -> void:
    if files.folder.is_empty() or clock.testing or hud.resting:return
    dragging=""
    hud.hits.clear()
    hud.menu="Farms"
    hud.welcome=startup
    hud.file_notice=""
    hud.file_action=""
    if not startup:files.scan()

## Bundle the farm, pose, camera and clock settings into one save. The farm snapshot
## alone cannot tell us which way the player was looking.
func record(snapshot:PackedByteArray,actor:PackedByteArray,view:Dictionary,rate:int,part:float,paused:bool) -> Dictionary:
    return {"wildlife":estate.remember_wildlife(),"flight":wildlife.pack_wings(),"world":snapshot,"actor":actor,"view":view,"rate":rate,"part":part,"paused":paused}

func prior_present() -> Dictionary:
    # Even if a seek is halfway through a year, this is always the actual
    # pre-T farm with its original time fraction, speed, posture and camera.
    return record(clock.original,clock.poses[0],pin_view,clock.was_rate,clock.was_remainder,clock.was_paused)

## Pick the version of the farm that belongs on disk. During a T experiment a resume
## save keeps the original present until the player confirms a new one.
func save_present(key:String) -> bool:
    if files.folder.is_empty() or hud.welcome:return false
    var data:Dictionary
    if clock.testing:
        if key!="resume":return false
        data=prior_present()
    else:
        data=record(state.snapshot(),posture(),view_state(),0 if hud.resting else clock.rate,clock.fraction(),clock.paused)
    var items:Dictionary={}
    items[key]=data
    var saved:=files.write(key,items)
    if saved:until_save=INTERVAL
    return saved

## Write the before and after states together. A false result tells the caller to keep
## the experiment open so the player can try again.
func approve_hop() -> bool:
    if not clock.testing or not clock.confirm or clock.waiting:return false
    if files.folder.is_empty() or clock.at_pin():return true
    # FarmTime.leave(true) keeps the selected state, restores the pin's
    # camera and pause setting and starts at 1x. Stage exactly that result
    # before calling leave, so a failed write cannot destroy the timeline.
    var next_view:=pin_view.duplicate()
    next_view.visits=clock.preview_count
    next_view.plain=false
    next_view.follow=false
    var chosen:=record(state.snapshot(),clock.poses[0],next_view,0,clock.fraction(),clock.was_paused)
    if not files.write("hop",{"before":prior_present(),"after":chosen}):
        hud.hop_error=files.message
        return false
    until_save=INTERVAL
    return true

func autosave(dt:float) -> void:
    if rides.reversing:return
    if files.folder.is_empty() or clock.testing or hud.resting or hud.welcome:return
    until_save-=dt
    if until_save>0.:return
    until_save=INTERVAL
    if not save_present("resume"):hud.toast(files.message)

func safe_to_finish() -> bool:
    if files.folder.is_empty() or hud.welcome or skip_exit_save:return true
    if save_present("resume"):return true
    # Handle the window close button too. The user can retry, keep playing,
    # or explicitly quit without replacing the last working autosave.
    end_growth()
    if hud.menu!="Exit failed":
        hud.return_menu=hud.menu
        hud.return_confirm=clock.confirm
    clock.confirm=false
    hud.menu="Exit failed"
    hud.hits.clear()
    return false

## Open a saved present and put the controls, camera and visible farm back together.
## Look in sim/farm_files.gd for how a slot is found and checked.
func load_present(key:String) -> bool:
    if clock.testing or hud.resting:return false
    var data:=files.open_record(key)
    if data.is_empty():
        files.scan()
        hud.file_notice="This save changed or couldn’t be read. Choose another copy."
        return false
    var raw:PackedByteArray=data.world
    var actor:PackedByteArray=data.actor
    rides.erase_tape()
    hud.bed_hand=-1
    state.restore(raw)
    estate.recall_wildlife(state,data.get("wildlife",{}))
    wildlife.restore_wings(data.get("flight",null))
    sound.month_seen=-1
    sound.announced=-1
    hud.turn_left=0.
    hud.goal_pin=-1
    hud.scan_down=false
    hud.sparkle=0.
    hud.offset=0
    hud.filter_id=-1
    var view:Dictionary=data.view
    clock.rate=data.rate
    clock.remainder=data.part
    clock.paused=data.paused
    clock.preview_count=view.visits
    clock.fast=0
    clock.reverse=false
    clock.show_target=false
    clock.changed+=1
    var kind:int=view.kind
    cam.change(kind,state)
    place_actor(actor)
    var world:Dictionary=bytes_to_var(raw)
    var moved_yard:bool=world.get("fold",0)<2
    var old_gate:=not world.has("fold") and state.player.y>19. and state.player.x< -2. and absf(state.player.y-V.GATE)<1.
    var old_shed:=V.shed(state.player-Vector2(0,3)) or state.player.distance_to(V.BUTT+Vector2(0,3))<.7
    var on_top:=V.Reach.Vale.Canal.deck_at(state.player,cam.feet.floor_y(state,state.player)+cam.feet.up)
    var restored:=state.player if on_top or cam.feet.support==cam.feet.Steps.OUTSIDE else estate.safe_return(state.player)
    var moved_wall:=restored!=state.player
    if moved_wall:state.player=restored
    if moved_wall or old_gate or (moved_yard and (world.walk.player!=state.player or old_shed)):
        cam.feet=Cam.Travel.new()
        cam.climbing=false
        cam.clamber=0.
        state.pace=Vector2.ZERO
    for field:String in ["first","yaw","pitch","mag","optic","focus","angle","altitude","distance"]:
        cam.set(field,view[field])
    cam.lift=1. if cam.overhead() else 0.
    cam.lens=1. if cam.kind==Cam.Kind.LENS else 0.
    cam.movement=Vector2.ZERO
    cam.free_pointer=false
    cam.hud_hold=false
    cam.end_glance()
    cam.make_current()
    farmer.rotation.y=view.facing
    previous_mode=view.previous
    hud.no_dig=view.get("no_dig",false)
    hud.packet=view.packet
    hud.start_stage=view.stage
    hud.layer=view.layer
    hud.brush=view.brush
    hud.watch_cell=-1
    hud.find_cart=false
    trimmer.cutting.tool=0
    trimmer.cutting.reset()
    yard_rig.reset()
    hud.plain=view.plain
    hud.following=view.follow
    hud.clean=false
    hud.kit=false
    hud.readout=false
    hud.welcome=false
    hud.menu=""
    hud.hits.clear()
    hud.tip_left=0.
    hud.crop_focus=-1
    hud.hop_error=""
    pin_view.clear()
    dragging=""
    selecting=false
    previous_tip=Vector2.INF
    hold=0.
    equipment.swing=0.
    picking.hide()
    survey.last=-1.
    survey.covered=false
    grove.last_tree_day=-1
    grove.last_season=-1.
    flow_time=-1.
    changed=true
    fresh_load=true
    until_save=INTERVAL
    hud.toast("Farm loaded   ·   "+clock.stamp()+"   ·   "+("Paused" if clock.paused else "%d×"%clock.speed()))
    return true

func farm_command(id:String) -> void:
    hud.hits.clear()
    if id=="cancel_file":
        hud.file_action=""
        return
    if id=="resume_now" and not hud.welcome:
        hud.menu=""
        return
    if id=="back_file":
        hud.menu="Start" if hud.welcome else "Walk"
        hud.front="home"
        return
    if id=="continue_farm":id="load_"+files.latest
    if id=="file_ok":
        id=hud.file_action
        hud.file_action=""
    elif id=="new_farm" or (id.begins_with("load_") and not hud.welcome) or (id.begins_with("write_") and files.rows.has(id.trim_prefix("write_"))):
        hud.file_action=id
        return
    if id=="new_farm":
        estate.recall_wildlife(state,{})
        wildlife.reset_wings()
        cam.make_current()
        fresh_load=true
        hud.menu=""
        hud.welcome=false
        return
    if id.begins_with("load_"):
        load_present(id.trim_prefix("load_"))
    elif id.begins_with("write_"):
        var key:=id.trim_prefix("write_")
        if key not in ["one","two","three"] or hud.welcome:return
        if save_present(key):
            hud.file_notice="Saved   ·   "+Files.TITLES[Files.KEYS.find(key)]+"   ·   "+clock.stamp()
            sound.play("leaf")
        else:hud.file_notice=files.message
        files.scan()
