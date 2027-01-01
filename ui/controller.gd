extends "res://ui/gestures.gd"
## One interaction path for the mouse and a virtual pointer. No global
## synthetic events, focus changes, cursor warps or extra simulation ticks.
## Physical axes are normalised before sensitivity. The dead zone is radial
## so a diagonal move has the same maximum speed as a straight one.
const DEAD:=.19
var pad_id:=-1
var pad_axes:=PackedFloat32Array([0.,0.,0.,0.,0.,0.])
var pad_move:=Vector2.ZERO
var pad_turn:=false
var pad_down:=false
# A tap opens the journal. Holding Select keeps the original secondary
# control. Negative means released or already handled, including focus loss.
const SELECT_HOLD:=.38
var select_elapsed:=-1.
var pad_work:=false
var pad_preview:=KEY_NONE
var last_panel:=""
var pad_cursor:=Vector2.ZERO
var pad_selection:=""
const Bindings:=preload("res://ui/bindings.gd")
var held_codes:Dictionary[int,int]={}
var sprint_grace:=0.
var top_button:=JOY_BUTTON_Y
var side_button:=JOY_BUTTON_X

func setup_pad()->void:
    Input.joy_connection_changed.connect(pad_connected)
    for device:int in Input.get_connected_joypads():
        pad_connected(device,true)
        break

func pad_connected(device:int,connected:bool)->void:
    if connected:
        if pad_id>=0 and device!=pad_id:return
        pad_id=device
        hud.pad_name=Input.get_joy_name(device)
        hud.bindings.connect_pad(hud.pad_name)
        hud.pad_last=""
        print("Gamepad connected  ",hud.pad_name,"  mapped ",Input.is_joy_known(device),"  layout ",hud.bindings.family)
    elif device==pad_id:
        pad_reset()
        hud.pad_name=""
        hud.pad_last=""
        hud.bindings.connect_pad("")
        pad_id=-1
        for other:int in Input.get_connected_joypads():
            if other!=device:
                pad_connected(other,true)
                break

func pad_release()->void:
    end_mix_drag()
    if rides:rides.pad_brake=false
    if hud.drive:hud.drive.help=false
    if hud.visit:hud.visit.stop_scan()
    hud.scan_down=false
    pending_wheel=-1
    centre_stick=false
    hud.dial=-1
    select_elapsed=-1.
    if pad_preview!=KEY_NONE:
        end_growth()
        pad_preview=KEY_NONE
    if pad_work or pad_down:
        dragging=""
        hud.slider=-1
        previous_tip=Vector2.INF
        paint_from=Vector2.INF
    pad_work=false
    pad_down=false
    pad_turn=false
    cam.pad_sprint=false
    sprint_grace=0.
    pad_move=Vector2.ZERO

func pad_reset()->void:
    if glass_held:shoulder_glass(false)
    glass_locked=false
    glass_at=-1000
    glass_closed=-1000
    pad_release()
    held_codes.clear()
    if hud.bindings.pending>=0:hud.bindings.cancel()
    pad_axes.fill(0.)
    hud.pad_active=false
    hud.pad_pointer=false
    pad_selection=""
    last_panel=""

## Read the stick as one two-dimensional direction. Ignore small movement around its
## resting position so a little hardware drift cannot move the farmer.
static func stick(x:float,y:float)->Vector2:
    var v:=Vector2(x,y)
    if v.length()<=DEAD:return Vector2.ZERO
    var length:=clampf((v.length()-DEAD)/(1.-DEAD),0.,1.)
    return v.normalized()*length

func pad_menu()->bool:
    if hud.menu in ["District","Riding","Chase"]:return false
    if hud.visit:return not hud.surveying()
    if hud.menu=="Valley":return hud.ramble.journal
    return hud.menu!="" or clock.confirm or cam.free_pointer or cam.hud_hold

func panel_key()->String:
    if hud.menu=="Sharing":return "sharing/"+str(state.common.mode)
    if hud.menu=="Estate" and hud.estate_tab==8:return "thimble/"+str(hud.speaker)+"/"+str(state.lots.turns==3)+"/"+str(state.lots.pact)
    if hud.menu=="Estate":return "estate/"+str(hud.estate_tab)+"/"+str(hud.station)
    if hud.menu=="Holding" and hud.sky_site:return "sky_build"
    if hud.menu=="Holding":return "yard/"+str(hud.yard_tab)+"/"+str(hud.stock_kind)+"/"+str(state.holding.fields.pens.size())
    if hud.menu=="Farmers":return "farmers/"+str(hud.closet_tab)+"/"+hud.fitting_dialog+"/"+str(hud.rail)
    if hud.linking:return "paired gardens"
    if hud.visit:return "case/"+str(hud.visit.screen)+"/"+str(hud.visit.diagram)
    if hud.menu=="Bindings":return "bindings"+str(hud.bindings.tab)+"/"+str(hud.bindings.page)
    if hud.menu=="Almanac":return "leaf"+str(hud.leaf)
    if hud.menu=="Valley":return "bestiary" if hud.ramble.journal else "valley"
    if clock.confirm:return "confirm"
    if hud.menu=="Start" and hud.front=="legacy":
        var g:=hud.inheritance
        return "legacy/"+str(g.editing)+str(g.watch)+str(g.completed)+g.ask+str(g.chapter)
    if hud.menu=="Start" and hud.front=="course":return "course/"+str(hud.reviewing)
    if hud.menu=="Start":return "start/"+hud.front+"/"+hud.career.page+"/"+str(hud.drill.stage)
    if hud.menu!="":return hud.menu+str(hud.forest_open)+str(hud.study)+str(hud.file_action)+str(hud.place)
    return "pointer" if cam.free_pointer else ("plot" if cam.overhead() else "farm")

func pad_focus(id:String)->void:
    if not hud.hits.has(id):return
    pad_selection=id
    if hud.menu=="Sound" and id.begins_with("mix_"):
        var row:=hud.MIX_ROWS.find(id.trim_prefix("mix_"))
        if row>=0:hud.mix_index=row
    pad_cursor=hud.hits[id].get_center()
    hud.pointer=pad_cursor

func pad_page()->void:
    var key:=panel_key()
    hud.pad_pointer=pad_menu() or (cam.overhead() and hud.menu not in ["Valley","District","Riding","Chase"])
    if last_panel==key:return
    if hud.pad_pointer and hud.hits.is_empty():return # wait for first draw
    last_panel=key
    pad_cursor=hud.size*.5
    pad_selection=""
    if not hud.pad_pointer:return
    hud.pointer=pad_cursor
    if not pad_menu():return
    if hud.menu=="Sharing":
        pad_focus(str(["natural","hand","off"][state.common.mode]) if state.trade.rules.neighbours() else "close")
        return
    if hud.menu=="Estate":
        if hud.estate_tab==8:
            if hud.hits.has("estate_lot_key"):pad_focus("estate_lot_key")
            elif hud.hits.has("estate_lot_box"):pad_focus("estate_lot_box")
            else:pad_focus("estate_lot_exit")
            return
        pad_focus("estate_call_12" if hud.estate_tab==7 else "estate_ride_0" if hud.estate_tab==6 else "estate_pin0" if hud.estate_tab==5 else "estate_tab"+str(hud.estate_tab))
        return
    if hud.sky_site:
        pad_focus("pen_right")
        return
    if hud.menu=="Holding" and hud.yard_tab==7:
        pad_focus("farm_replay")
        return
    if hud.menu=="Holding" and hud.yard_tab==6:
        pad_focus("pen_kind"+str(hud.stock_kind))
        return
    if hud.menu=="Farmers":
        if hud.fitting_dialog in ["outfits","options"]:pad_focus(hud.browse_focus())
        elif hud.fitting_dialog=="name":pad_focus("letter0")
        elif hud.fitting_dialog!="":pad_focus("fit_cancel")
        else:pad_focus("fit_tab"+str(hud.closet_tab))
        return
    if hud.menu=="Sound":
        pad_focus("mix_music")
        return
    if hud.menu=="Bindings":
        for id:String in hud.hits:
            if id.begins_with("bind_main"):
                pad_focus(id)
                break
        return
    if hud.menu=="Almanac":
        pad_focus("page_next" if hud.manual else "leaf"+str(hud.leaf))
        return
    if hud.linking:
        pad_focus("case_partner")
        return
    if hud.visit and hud.visit.diagram:
        pad_focus("case_experiment" if hud.hits.has("case_experiment") else "case_diagram")
        return
    if hud.visit and hud.visit.screen==hud.visit.EVIDENCE:
        for i:int in 4:
            var item:="case_offer"+str(i)
            if hud.hits.has(item):
                pad_focus(item)
                return
    if hud.menu=="Start" and hud.front=="course" and hud.reviewing:
        pad_focus("case_compare" if hud.hits.has("case_compare") else "case_review")
        return
    if hud.menu=="Start" and hud.front=="legacy":
        for target:String in ["plot_no","plot_lane1","plot_next" if not hud.inheritance.editing else "plot_play","plot_plot"+str(hud.inheritance.selected)]:
            if hud.hits.has(target):
                pad_focus(target)
                return
    if hud.menu=="Start" and hud.front=="confirm":
        pad_focus("front_back")
        return
    if hud.menu=="Plants" and hud.forest_open:
        pad_focus("mix_pick0")
        return
    # Give destructive confirmation dialogs a safe default on entry.
    for id:String in ["case_resume","case_report","case_revise","case_fly","case_trial","case_start","case_lead","case_rethink","no","cancel","stay","continue_farm","stories","story","story_next","quick","enter_mode","custom_start","walk_more","carry","leaf0","close","front_back"]:
        if hud.hits.has(id) and not (id=="front_back" and hud.hits.size()>1):
            pad_focus(id)
            return
    for id:String in hud.hits:
        if id not in ["front_yes","yes","quit","title","front_back","delete","link0","link1","link2"]:
            pad_focus(id)
            return
    pad_focus("front_back")

func pad_neighbour(dir:Vector2)->void:
    var best:=INF
    var next:=""
    for id:String in hud.hits:
        var r:=hud.hits[id]
        var v:=r.get_center()-pad_cursor
        var along:=v.dot(dir)
        if along<3.:continue
        var across:=absf(v.dot(dir.orthogonal()))
        var score:=along+1.4*across+.32*across*across/along
        if score<best:
            best=score
            next=id
    if next!="":pad_focus(next)

func pad_click(down:bool)->void:
    var e:=InputEventMouseButton.new()
    e.button_index=MOUSE_BUTTON_LEFT
    e.pressed=down
    e.position=pad_cursor
    e.shift_pressed=pad_turn
    if hud.menu=="Valley":rambler_input(e)
    else:super._unhandled_input(e)
    pad_down=down and hud.pad_pointer

func pad_motion(v:Vector2,dt:float)->void:
    if v.is_zero_approx():return
    pad_selection=""
    var old:=pad_cursor
    var fine:=pad_turn or dragging=="scrub" and hud.fine_step>0.
    var speed:=205. if fine else 835.
    pad_cursor=(old+v*v.length()*speed*dt).clamp(Vector2.ONE*5.,hud.size-Vector2.ONE*5.)
    var e:=InputEventMouseMotion.new()
    e.position=pad_cursor
    e.relative=pad_cursor-old
    e.shift_pressed=pad_turn
    if pad_down:e.button_mask=MOUSE_BUTTON_MASK_LEFT
    if hud.menu=="Valley":rambler_input(e)
    else:super._unhandled_input(e)

func pad_frame(dt:float)->void:
    pad_move=Vector2.ZERO
    if hud.bindings.pending>=0:
        hud.bindings.timeout-=dt
        if hud.bindings.timeout<=0.:hud.bindings.cancel()
        return
    if not hud.pad_active or away or closing or checking:return
    if hud.table:
        pad_move=stick(pad_axes[0],pad_axes[1])
        return
    if select_elapsed>=0.:
        select_elapsed+=dt
        if hud.menu!="" or clock.confirm or hud.growing:select_elapsed=-1.
        elif select_elapsed>=SELECT_HOLD:
            pad_release()
            action(KEY_O if cam.overhead() else KEY_TAB)
    if not pad_menu() and hud.menu!="Valley" and pad_work and (cam.kind!=Cam.Kind.WALK or not (state.held or trimmer.cutting.tool)):pad_release()
    pad_page()
    var left:=stick(pad_axes[0],pad_axes[1])
    var right:=stick(pad_axes[2],pad_axes[3])
    hud.pad_left=left
    hud.pad_right=right
    if hud.menu in ["Riding","Chase"]:
        pad_move=left
        var pedals:=trigger_pressure(Bindings.LT)-trigger_pressure(Bindings.RT)
        if absf(pedals)>.12:pad_move.y=pedals
        if right.length()>.01:rides.turn(right*right.length()*dt*754.*cam.look_gain)
        return
    if hud.menu=="District":
        pad_move=left
        hud.trip.turn(right*right.length()*dt*754.*cam.look_gain)
        return
    if wheel_frame(dt,right):return
    # Accept a stick click just before the first movement sample. Once
    # running, a return to the radial dead zone stops sprint immediately.
    if cam.pad_sprint:
        sprint_grace=0. if not left.is_zero_approx() else maxf(0.,sprint_grace-dt)
        var interrupted:=hud.ramble.seated if hud.menu=="Valley" else cam.overhead() or cam.climbing
        if pad_menu() or interrupted or hud.growing or (left.is_zero_approx() and sprint_grace==0.):
            cam.pad_sprint=false
    var z:=maxf(0.,trigger_pressure(Bindings.LT)-.14)-maxf(0.,trigger_pressure(Bindings.RT)-.14)
    if pad_menu():
        if hud.menu=="Plants" and hud.study:
            hud.specimen_view.turn(right*dt*530.)
            if z:hud.specimen_view.zoom_to(hud.specimen_view.magnification*pow(1.19,-z*dt*7.))
            right=Vector2.ZERO
        pad_motion((left+right*.56).limit_length(),dt)
        return
    if hud.growing:return
    pad_move=left
    var delta:=right*right.length()*dt*754.
    if hud.surveying():
        hud.visit.turn(delta*cam.look_gain)
        hud.visit.zoom(-z*dt*8.*hud.GAINS[hud.zoom_gain])
        return
    if hud.menu=="Valley":
        var trail:=hud.ramble
        var gain:=.0038*cam.look_gain*(trail.zoom/69. if trail.binoculars else 1.)
        trail.yaw-=delta.x*gain
        trail.pitch=clampf(trail.pitch-delta.y*gain,-1.41,1.46)
        trail.zoom=clampf(trail.zoom+z*dt*29.,6.,35.)
        return
    if cam.overhead():
        if pad_turn and not pad_down:cam.drag(delta*.6,false,true)
        else:pad_motion(right,dt)
    elif not right.is_zero_approx():cam.drag(delta,false,false)
    if (cam.overhead() or cam.kind==Cam.Kind.LENS) and z:
        cam.zoom(z*dt*8.*hud.GAINS[hud.zoom_gain])

func pad_trigger(axis_id:int,down:bool)->void:
    if hud.menu in ["Riding","Chase"]:return
    if hud.visit:return # Triggers adjust the inspector optics continuously.
    if not down:
        if pad_work and axis_id==(4 if trimmer.cutting.vertical else 5):
            dragging=""
            previous_tip=Vector2.INF
            pad_work=false
            if trimmer.cutting.tool==trimmer.Cut.SAW:
                trim_frame(0.)
                trimmer.cutting.vertical=false
        if pad_preview==(KEY_Z if axis_id==4 else KEY_X):
            end_growth()
            pad_preview=KEY_NONE
        return
    if pending_wheel>=0 or pad_menu() or hud.menu=="Valley" or cam.kind!=Cam.Kind.WALK or hud.growing:return
    if axis_id in [4,5] and trimmer.cutting.tool==trimmer.Cut.SAW:
        saw_begin(axis_id==4)
        pad_work=true
        return
    if axis_id==5 and trimmer.cutting.tool:
        dragging="trim"
        pad_work=true
        trim_frame(0.)
        return
    if axis_id==5 and barrow_use():return
    if seed_selected() or (not state.held and growing_crop()):
        pad_preview=KEY_Z if axis_id==4 else KEY_X
        preview_hold(pad_preview)
    elif axis_id==5 and state.held:
        dragging="work"
        pad_work=true
        previous_tip=Vector2.INF
        work()

func start_sprint()->void:
    cam.pad_sprint=true
    sprint_grace=.25 if stick(pad_axes[0],pad_axes[1]).is_zero_approx() else 0.

# Walking and riding share the physical shoulder. Once the goggles
# close, swallow the other half of that tap before accepting a new one.
var glass_held:=false
var glass_locked:=false
var glass_at:=-1000
var glass_closed:=-1000

func shoulder_glass(down:bool)->void:
    var now:=Time.get_ticks_msec()
    if not down:
        if glass_held and not glass_locked and cam.kind==Cam.Kind.LENS:
            command("lens")
        glass_held=false
        return
    if now-glass_closed<320:return
    if cam.kind==Cam.Kind.LENS:
        command("lens")
        glass_closed=now
        glass_at=-1000
        glass_locked=false
        glass_held=false
        return
    glass_held=true
    glass_locked=now-glass_at<=360
    glass_at=now
    command("lens")
    if glass_locked:hud.toast("Goggles stay on   ·   Tap the shoulder to lower")

func pad_button(button:int,down:bool,tapped:bool=false)->void:
    if button==JOY_BUTTON_DPAD_LEFT and down and hud.menu=="" and rides.grace>0. and state.trailer.lost and not clock.testing:
        action(KEY_Z)
        return
    if button==JOY_BUTTON_B and down:
        var consumed:=pending_wheel>=0 or pad_preview!=KEY_NONE
        pad_release()
        if not consumed:step_back()
        return
    if hud.menu in ["Riding","Chase"]:
        if hud.menu=="Riding" and down and rides.id==Walk.Ings.QUAD and not rides.cup.running:
            if rides.cargo:
                match button:
                    JOY_BUTTON_A,JOY_BUTTON_DPAD_UP:action(KEY_W)
                    JOY_BUTTON_X,JOY_BUTTON_DPAD_DOWN:action(KEY_S)
                    JOY_BUTTON_DPAD_LEFT:action(KEY_A)
                    JOY_BUTTON_DPAD_RIGHT:action(KEY_D)
                    JOY_BUTTON_START:action(KEY_Q)
                return
            if button==JOY_BUTTON_DPAD_DOWN:action(KEY_F);return
            if button==JOY_BUTTON_DPAD_UP:action(KEY_C);return
            if button==JOY_BUTTON_DPAD_LEFT:action(KEY_Z);return
        if hud.menu=="Riding" and button==JOY_BUTTON_LEFT_SHOULDER:
            rides.pad_brake=down and rides.id==Walk.Ings.QUAD
            return
        if down:
            match button:
                JOY_BUTTON_A:action(KEY_SPACE)
                JOY_BUTTON_X:action(KEY_V)
                JOY_BUTTON_Y:action(KEY_R)
                JOY_BUTTON_RIGHT_SHOULDER:action(KEY_G)
                JOY_BUTTON_START:action(KEY_Q)
        return
    if hud.menu=="District":
        if down:
            match button:
                JOY_BUTTON_A:district_key(KEY_E)
                JOY_BUTTON_X:district_key(KEY_V)
                JOY_BUTTON_Y:district_key(KEY_R)
                JOY_BUTTON_START:district_key(KEY_F10)
        return
    if hud.table:
        if hud.drive and button==JOY_BUTTON_A:
            drive_key(KEY_SPACE,down)
            return
        if down:
            match button:
                JOY_BUTTON_A:table_key(KEY_SPACE)
                JOY_BUTTON_B,JOY_BUTTON_START:table_key(KEY_ESCAPE)
                JOY_BUTTON_DPAD_LEFT:table_key(KEY_LEFT)
                JOY_BUTTON_DPAD_RIGHT:table_key(KEY_RIGHT)
                JOY_BUTTON_Y:table_key(KEY_P)
                JOY_BUTTON_DPAD_DOWN:table_key(KEY_C)
        return
    if hud.surveying():
        var v:=hud.visit
        if button in [JOY_BUTTON_A,JOY_BUTTON_RIGHT_STICK]:
            v.interact(down)
            if not down:pad_down=false
        elif down:
            if button in [JOY_BUTTON_B,JOY_BUTTON_START,JOY_BUTTON_BACK]:inspector_action("notes")
            elif button==JOY_BUTTON_LEFT_STICK:start_sprint()
            elif button==side_button:v.toggle()
            elif button==JOY_BUTTON_DPAD_DOWN:inspector_action("map")
            elif button in [top_button,JOY_BUTTON_DPAD_UP]:inspector_action("report")
            elif button in [JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_DPAD_LEFT]:v.cycle(-1)
            elif button in [JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_DPAD_RIGHT]:v.cycle(1)
        return
    if hud.visit and down and button==JOY_BUTTON_BACK:
        if hud.visit.screen in [hud.visit.NOTES,hud.visit.CHART]:inspector_action("resume")
        return
    if button==JOY_BUTTON_LEFT_SHOULDER and not down and glass_held:
        shoulder_glass(false)
        return
    if hud.menu=="" and not clock.testing and not cam.overhead() and not hud.visit and not hud.growing and not pad_menu():
        if button==JOY_BUTTON_LEFT_SHOULDER:
            shoulder_glass(down)
            return
        if cam.kind==Cam.Kind.LENS:
            if button in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]:
                if down:cycle_lens(1 if button==JOY_BUTTON_DPAD_RIGHT else -1)
                return
            if button==side_button and glass_held:
                if down:
                    glass_held=false
                    glass_locked=false
                    command("plan")
                return
            if button==JOY_BUTTON_A and (hud.reader.key>=0 or not cam.climbing):
                if down:analyse_plant()
                return
        if hud.bed_hand>=0 and button==JOY_BUTTON_A:
            if down:place_nursery()
            return
    if not tapped and pending_wheel>=0:
        if button==pending_wheel and not down:release_wheel()
        elif down and button in [JOY_BUTTON_B,JOY_BUTTON_START]:pad_release()
        return
    if not tapped and down and button in WHEELS and hud.menu=="" and not pad_menu() and not clock.confirm and not hud.growing and dragging=="":
        pad_release()
        pending_wheel=button
        wheel_time=0.
        return
    var ok:=JOY_BUTTON_A
    var back:=JOY_BUTTON_B
    if button==JOY_BUTTON_RIGHT_STICK:
        if not down:hud.scan_down=false
        if cam.kind==Cam.Kind.LENS and hud.menu=="" and not pad_menu():
            hud.scan_down=down
            return
    if not down:
        if button==JOY_BUTTON_BACK and select_elapsed>=0.:
            pad_release()
            if hud.menu=="" and not clock.confirm and not hud.growing:action(KEY_F1)
        # Finish the virtual click even if it opened another menu.
        if button in [ok,back] and pad_down:
            if hud.pad_pointer:pad_click(false)
            pad_down=false
        if button==JOY_BUTTON_RIGHT_STICK:
            pad_turn=false
            if dragging=="scrub":scrub_precision(false)
        return
    if hud.growing:
        if button==back:pad_release()
        return
    if button==JOY_BUTTON_BACK:
        if clock.confirm:return
        match hud.menu:
            "Almanac":action(KEY_F1)
            "Valley":
                hud.ramble.town=false
                hud.ramble.journal=not hud.ramble.journal
                hud.hits.clear()
            "Plants":
                if not hud.study and not hud.forest_open:action(KEY_J)
            "":
                if cam.free_pointer:action(KEY_TAB)
                elif not cam.hud_hold:select_elapsed=0.
        return
    select_elapsed=-1.
    pad_page()
    var direction:=Vector2.ZERO
    match button:
        JOY_BUTTON_DPAD_UP:direction=Vector2.UP
        JOY_BUTTON_DPAD_DOWN:direction=Vector2.DOWN
        JOY_BUTTON_DPAD_LEFT:direction=Vector2.LEFT
        JOY_BUTTON_DPAD_RIGHT:direction=Vector2.RIGHT
    if pad_menu():
        if hud.menu=="Estate" and state.story.active and button in [JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER]:
            action(KEY_LEFT if button==JOY_BUTTON_LEFT_SHOULDER else KEY_RIGHT)
        elif hud.sky_site and button in [JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER]:
            command("pen_left" if button==JOY_BUTTON_LEFT_SHOULDER else "pen_right")
        elif hud.menu=="Farmers" and hud.browsing_rails() and button in [JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER]:
            command("rail_"+str(hud.rail+(-1 if button==JOY_BUTTON_LEFT_SHOULDER else 1)))
        elif hud.menu=="Farmers" and hud.fitting_dialog=="" and button in [JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER]:
            command("fit_prev" if button==JOY_BUTTON_LEFT_SHOULDER else "fit_next")
        elif button==JOY_BUTTON_RIGHT_STICK:
            pad_turn=true
        elif button==back or button==JOY_BUTTON_START:
            if hud.menu=="Valley":
                hud.ramble.journal=false
                hud.ramble.town=false
            elif cam.free_pointer and hud.menu=="" and not clock.confirm:action(KEY_TAB)
            else:action(KEY_ESCAPE)
        elif button==ok:
            if hud.menu=="Sound" and pad_selection.begins_with("mix_") and pad_selection!="mix_defaults":
                toggle_channel(hud.mix_index)
            elif hud.menu=="Start" and hud.front=="home" and hud.hits.is_empty():action(KEY_ENTER)
            elif hud.clicked(pad_cursor)!="":pad_click(true)
        elif direction!=Vector2.ZERO:
            var hit:=hud.clicked(pad_cursor)
            if hud.menu=="Sound" and direction.x and hit.begins_with("mix_") and hit!="mix_defaults":
                mix_key(KEY_RIGHT if direction.x>0 else KEY_LEFT)
            elif direction.x and hit.begins_with("slider"):
                var index:=hit.trim_prefix("slider").to_int()
                hud.draft.values[index]=clampi(hud.draft.values[index]+int(direction.x),0,5)
            else:pad_neighbour(direction)
        elif button in [JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER] and hud.menu in ["Plants","Almanac","Village","Sharing"]:
            action(KEY_LEFT if button==JOY_BUTTON_LEFT_SHOULDER else KEY_RIGHT)
        elif hud.menu=="Plants" and button==top_button:action(KEY_ENTER)
        return
    if hud.menu=="Valley":
        if button==ok:hud.ramble.interact()
        elif button==JOY_BUTTON_DPAD_RIGHT:hud.ramble.equip((hud.ramble.kit+1)%4)
        elif button==JOY_BUTTON_LEFT_STICK and not hud.ramble.seated:start_sprint()
        elif button==side_button and not hud.ramble.seated:hud.ramble.binoculars=not hud.ramble.binoculars
        elif button in [JOY_BUTTON_START,top_button,JOY_BUTTON_DPAD_UP]:hud.ramble.journal=true
        return
    if button==JOY_BUTTON_START:
        pad_release()
        action(KEY_ESCAPE)
    elif button==JOY_BUTTON_LEFT_SHOULDER:action(KEY_P)
    elif button==JOY_BUTTON_RIGHT_SHOULDER:action(KEY_T)
    elif button==top_button:action(KEY_K)
    elif button==side_button:action(KEY_B if cam.overhead() else KEY_G)
    elif button==ok:
        if cam.overhead():pad_click(true)
        elif local_target()>=0 or (estate.current>=0 and V.Reach.indoors(state.player)):action(KEY_E)
        else:action(KEY_SPACE)
    elif button==JOY_BUTTON_LEFT_STICK:
        if cam.overhead():action(KEY_O)
        else:start_sprint()
    elif button==JOY_BUTTON_RIGHT_STICK:
        if cam.overhead():
            pad_turn=true
            if dragging=="scrub":scrub_precision(true)
        else:action(KEY_V)
    elif direction==Vector2.UP:action(KEY_F1)
    elif direction==Vector2.DOWN:
        if cam.overhead():choose(0)
        else:action(KEY_E)
    elif direction==Vector2.LEFT:action(KEY_I)
    elif direction==Vector2.RIGHT:
        if cam.kind==Cam.Kind.LENS:action(KEY_X)
        elif hud.context=="house" and not cam.overhead():action(KEY_J)
        elif clock.testing:action(KEY_U)
        else:action(KEY_F)

func pad_scope()->int:
    if hud.visit:return Bindings.MAP
    return Bindings.MAP if pad_menu() or cam.overhead() or hud.menu in ["Valley","District","Riding","Chase"] else Bindings.WALK

func trigger_pressure(slot:int)->float:
    var value:=0.
    for code:int in hud.bindings.slots[pad_scope()][slot]:
        if code==Bindings.LT or code==Bindings.RT:value=maxf(value,pad_axes[4+code-Bindings.LT])
        elif code>=0 and held_codes.get(code,-1)==slot:return 1.
    return value

## Translate a physical controller button into the action for the current context. A
## menu and a walk may legitimately use the same button differently.
func dispatch_code(code:int,down:bool)->void:
    # Remember the context on press. Releasing a button that opened a
    # menu must finish the old gesture, even across a layout change.
    var slot:int
    if down:
        if held_codes.has(code):return
        slot=hud.bindings.resolve(pad_scope(),code)
        if slot<0:return
        var duplicate:=slot in held_codes.values()
        held_codes[code]=slot
        if duplicate:return
    else:
        if not held_codes.has(code):return
        slot=held_codes[code]
        held_codes.erase(code)
        if slot in held_codes.values():return
    if slot in [Bindings.LT,Bindings.RT]:pad_trigger(4+slot-Bindings.LT,down)
    else:pad_button(slot,down)

func listen_for_binding(event:InputEvent)->void:
    var b:=hud.bindings
    if event is InputEventKey:
        var k:=event as InputEventKey
        if k.pressed and not k.echo:
            if k.keycode==KEY_ESCAPE:b.cancel()
            elif b.tab==Bindings.KEYBOARD:b.assign(k.keycode)
    elif event is InputEventMouseButton:
        if (event as InputEventMouseButton).pressed:b.cancel()
    elif event is InputEventJoypadButton or event is InputEventJoypadMotion:
        if pad_id>=0 and event.device!=pad_id:return
        var code:=-1
        if event is InputEventJoypadButton:
            var key:=event as InputEventJoypadButton
            if key.pressed:code=key.button_index
        else:
            var axis_event:=event as InputEventJoypadMotion
            var a:=axis_event.axis
            if a<0 or a>=pad_axes.size():return
            if a>=4 and axis_event.axis_value>.45 and pad_axes[a]<=.45:code=Bindings.LT+a-4
            pad_axes[a]=axis_event.axis_value
        if code>=0:
            if b.tab!=Bindings.KEYBOARD:
                hud.pad_last=b.label(code)
                b.assign(code)
            elif b.resolve(Bindings.MAP,code)==JOY_BUTTON_B:b.cancel()
    hud.queue_redraw()

# The button that opened the cutaway is usually released during it.
# Forget that press so the very next confirm still works after the shot.
func end_visit()->void:
    super.end_visit()
    held_codes.clear()
    pad_axes.fill(0.)
    pad_release()
    last_panel=""

## Start here when tracing input from a device. Give the binding editor first chance
## to capture a new control. super calls the inherited implementation in
## ui/gestures.gd for events that still need it.
func _unhandled_input(event:InputEvent)->void:
    if closing or away:return
    if courtship:
        if event is InputEventKey:
            var key:=event as InputEventKey
            if key.pressed and not key.echo and (key.keycode==KEY_ESCAPE or hud.bindings.resolve(Bindings.KEYBOARD,key.keycode)==KEY_Q):end_visit()
        elif event is InputEventJoypadButton:
            var pad:=event as InputEventJoypadButton
            if pad.pressed and hud.bindings.resolve(Bindings.MAP,pad.button_index)==JOY_BUTTON_B:end_visit()
        return
    if hud.menu=="Farmers" and hud.fitting_dialog=="name" and event is InputEventKey:
        hud.name_key(event as InputEventKey)
        return
    if hud.bindings.pending>=0:
        listen_for_binding(event)
        return
    if event is InputEventKey:
        var original:=event as InputEventKey
        var code:=original.keycode
        var slot:=hud.bindings.resolve(Bindings.KEYBOARD,code)
        if slot<0 and hud.bindings.farm_shortcuts.has(code) and original.get_modifiers_mask()==0:
            slot=hud.bindings.farm_shortcuts[code]
        if slot<0 and Bindings.KEYS.has(code) and code!=KEY_SHIFT:return
        if slot>=0 and code!=slot:
            # Change a copy of the event so other listeners still see the original
            # physical key. The rest of this game's input code can use familiar
            # logical keys.
            var mapped:=original.duplicate() as InputEventKey
            mapped.keycode=slot as Key
            mapped.physical_keycode=slot as Key
            event=mapped
    # Use the translated logical shortcut even while riding. Map clicks
    # must not plant seeds, change the lens or work the handbrake.
    if survey_map.visible:
        survey_map.consume(event)
        if survey_map.closed:close_survey_map()
        return
    if event is InputEventKey and (event as InputEventKey).keycode==KEY_M and can_map():
        var toggle:=event as InputEventKey
        if toggle.pressed and not toggle.echo:
            hud.pad_active=false
            open_survey_map()
        return
    if event is InputEventJoypadButton or event is InputEventJoypadMotion:
        if checking:return
        if pad_id>=0 and event.device!=pad_id:
            if not event is InputEventJoypadButton or not (event as InputEventJoypadButton).pressed:return
            if event.device not in Input.get_connected_joypads():return
            pad_reset()
            pad_id=-1
            pad_connected(event.device,true)
        var axis_id:=-1
        var edge:=false
        var push:=false
        if event is InputEventJoypadMotion:
            var a:=event as InputEventJoypadMotion
            axis_id=a.axis
            if axis_id<0 or axis_id>=pad_axes.size():return
            var previous:=pad_axes[axis_id]
            pad_axes[axis_id]=a.axis_value
            if axis_id>=4:
                push=a.axis_value>.45
                edge=(previous>.45)!=push
                if not hud.pad_active and a.axis_value<.24:return
            elif not hud.pad_active and absf(a.axis_value)<=DEAD:return
        elif not hud.pad_active and not (event as InputEventJoypadButton).pressed:return
        if not hud.pad_active:
            if dragging!="":release_pointer()
            hud.pad_active=true
            last_panel=""
        if edge:
            var trigger:=Bindings.LT+axis_id-4
            if push:hud.pad_last=hud.bindings.label(trigger)
            dispatch_code(trigger,push)
        if event is InputEventJoypadButton:
            var b:=event as InputEventJoypadButton
            if b.pressed:hud.pad_last=hud.bindings.label(b.button_index)
            dispatch_code(b.button_index,b.pressed)
        if hud.bindings.pending>=0:
            # Consume the opening press, including its release. Never let
            # it become the binding or leave a virtual click held.
            held_codes.clear()
            pad_release()
        sync_pointer()
        hud.queue_redraw()
        return
    if hud.pad_active:
        if event is InputEventMouseMotion:
            var m:=event as InputEventMouseMotion
            if m.relative.is_zero_approx() and m.screen_relative.is_zero_approx():return
        elif event is InputEventKey and not (event as InputEventKey).pressed:
            super._unhandled_input(event)
            return
        elif not (event is InputEventKey or event is InputEventMouseButton or event is InputEventPanGesture or event is InputEventMagnifyGesture):return
        pad_reset()
    super._unhandled_input(event)

# D-pad taps retain the old shortcuts. Delay dispatch until release so a
# long press never opens a second menu. Resolve only the logical button,
# letting swapped D-pads, paddles and layout overrides use the same paths.
const WHEELS:=[JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_DOWN]
var pending_wheel:=-1
var wheel_time:=0.
var centre_stick:=false

func wheel_frame(dt:float,right:Vector2)->bool:
    if centre_stick:
        if right.length()<.22:centre_stick=false
        return true
    if pending_wheel<0:return false
    wheel_time+=dt
    if hud.menu!="" or clock.confirm or hud.growing:
        pending_wheel=-1
        hud.dial=-1
        return false
    if wheel_time<.27:return true
    if hud.dial<0:hud.set_dial(WHEELS.find(pending_wheel))
    var count:=hud.slices.size()
    if right.length()<.30:hud.sector=-1
    elif right.length()>.46:hud.sector=posmod(roundi((right.angle()+PI*.5)*count/TAU),count)
    return true

## The held direction chooses a wheel. Letting go commits the highlighted choice. Keep
## a neutral stick as a way to back out.
func release_wheel()->void:
    var key:=pending_wheel
    pending_wheel=-1
    var choice:=hud.sector
    var kind:=hud.dial
    hud.dial=-1
    if hud.menu!="" or clock.confirm:return
    if kind<0:
        pad_button(key,true,true)
        return
    centre_stick=choice>=0
    if choice<0:return
    match kind:
        0:
            if cam.overhead() and clock.testing:
                hud.toast("Hop off before putting on goggles")
                return
            if cam.kind!=Cam.Kind.LENS:command("lens")
            select_lens(Cam.DIAL[choice])
        1:
            if cam.kind==Cam.Kind.LENS:command("lens")
            choose(choice)
        2:
            if choice>=hud.favourites.size():plants_open()
            else:
                hud.selected=hud.favourites[choice]
                hud.start_stage=0
                hud.study=false
                plant_command("carry")
        3:
            var commands:Array[Key]=[KEY_F9,KEY_P,KEY_F1,KEY_T,KEY_F4,KEY_F3,KEY_B,KEY_6]
            action(commands[choice])
    hud.hits.clear()

# The sheet floats above the current activity. The journal, camera mode,
# vehicle and time pin remain exactly where they were when M was pressed.
func can_map(from_button:bool=false)->bool:
    # Inspector plays inside the title flow with welcome still set.
    if hud.visit:return hud.surveying()
    if clock.confirm or hud.growing or hud.table or hud.dial>=0 or courtship or hud.welcome:return false
    if hud.menu in hud.PAGES:
        # The audio settings tab retains its keyboard mute shortcut.
        return from_button or hud.menu!="Settings"
    return hud.menu in ["","Riding","Chase","Valley","District","Estate"]

func action(key:Key)->void:
    if key==KEY_BACKSLASH and not survey_map.visible and hud.crew_visible():
        command("crew_toggle")
        return
    if survey_map.visible:
        survey_map.press_key(key)
        if survey_map.closed:close_survey_map()
        return
    if key==KEY_M and can_map():
        open_survey_map()
        return
    super.action(key)

func command(id:String)->void:
    if id in ["crew_toggle","crew_people","crew_rota"] and hud.crew_visible():
        dragging=""
        if id=="crew_toggle":
            hud.crew_open=not hud.crew_open
            hud.hits.clear()
            hud.queue_redraw()
        elif hud.crew_open:yard_open(5 if id=="crew_rota" else 0)
        return
    if id=="survey_map":
        if can_map(true) and not survey_map.visible:open_survey_map()
        return
    super.command(id)

func open_survey_map()->void:
    var p:=state.player
    var facing:=cam.forward()
    var mode:="Walking"
    var who:="Player"
    var id:="Mossbeck"
    if hud.visit:
        hud.visit.stop_scan()
        p=hud.visit.feet
        facing=Vector2.UP.rotated(-hud.visit.yaw)
        mode="Inspector"
        id="case/"+str(hud.visit.assignment)
    elif hud.menu=="Valley" and hud.ramble:
        p=hud.ramble.pos+V.Reach.ORIGIN
        facing=Vector2.UP.rotated(-hud.ramble.yaw)
        mode="Valley"
    elif hud.menu=="District" and hud.trip:
        p=hud.trip.point+V.Reach.FIELDS
        facing=Vector2.UP.rotated(-hud.trip.yaw)
        mode="Fields"
    elif hud.menu=="Chase" and kennel.track:
        p=kennel.track.at_lane(kennel.track.metres,kennel.track.side)
        facing=kennel.view_dir
        mode="Rat run"
        who="Pip"
    elif hud.menu=="Riding":
        if rides.bus.riding:
            p=rides.bus.route.at(rides.bus.along)
            mode="Bus"
        elif rides.id>=0:mode=Walk.Ings.NAMES[rides.id]
        else:mode="On the links"
        var gaze:=-rides.eye.global_basis.z
        facing=Vector2(gaze.x,gaze.z).normalized()
    elif clock.testing:mode="Time preview"
    elif cam.overhead():mode="Overhead"
    elif cam.kind==Cam.Kind.LENS:mode="Goggles"
    hud.scan_down=false
    dragging=""
    cam.hud_hold=false
    if glass_held:
        glass_held=false
        glass_locked=true
    pad_release()
    held_codes.clear()
    pad_axes.fill(0.)
    pad_move=Vector2.ZERO
    survey_map.capture(state,estate,grove,hud.visit)
    survey_map.start(p,facing,mode,id,who,hud.pad_active)
    last_play_usec=0
    release_pointer()
    sync_pointer()

func close_survey_map()->void:
    survey_map.cancel_drag()
    survey_map.hide()
    last_play_usec=0
    hud.pad_active=survey_map.pad_active
    hud.pointer=Vector2(-300,-300)
    last_panel=""
    hud.queue_redraw()
    sync_pointer()
