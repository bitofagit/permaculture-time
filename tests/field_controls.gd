extends "res://tests/controller.gd"
## Test the real navigation graph. Walk its four D-pad edges from each
## reachable button to find the path. Then press those actual directions
## on the synthetic Pro Controller, without calling the menu commands.
const Visit:=preload("res://render_3d/inspector.gd")
const DIR:Array[Vector2]=[Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]
const KEY:Array[JoyButton]=[JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]
const OKAY:=JOY_BUTTON_B
const BACK:=JOY_BUTTON_A

func navigation()->Dictionary:
    var h:=game.hud
    var start:=h.clicked(game.pad_cursor)
    if start=="":return {}
    var queue:Array[String]=[start]
    var routes:Dictionary={start:[]}
    var index:=0
    while index<queue.size():
        var id:=queue[index]
        index+=1
        for dir:int in 4:
            game.pad_focus(id)
            game.pad_neighbour(DIR[dir])
            var next:=h.clicked(game.pad_cursor)
            if next.is_empty() or routes.has(next):continue
            routes[next]=routes[id]+[dir]
            queue.append(next)
    game.pad_focus(start)
    return routes

func choose(id:String)->void:
    var h:=game.hud
    if not h.hits.has(id):
        check(false,"missing "+id+" on "+str(h.hits.keys()))
        return
    var routes:=navigation()
    var missed:Array[String]=[]
    for s:String in h.hits:
        if not routes.has(s):missed.append(s)
    check(missed.is_empty(),"access from "+h.clicked(game.pad_cursor)+" to "+id+"  "+str(missed))
    if not routes.has(id):game.pad_focus(id)
    else:
        for dir:int in routes[id]:tap(KEY[dir])
    check(h.clicked(game.pad_cursor)==id,"D-pad reaches "+id)
    tap(OKAY)
    await see()

func click(id:String)->void:
    var h:=game.hud
    check(h.hits.has(id),"click target "+id)
    if not h.hits.has(id):return
    var e:=InputEventMouseButton.new()
    e.button_index=MOUSE_BUTTON_LEFT
    e.position=h.hits[id].get_center()
    e.pressed=true
    e.set_meta("pad_test",true)
    root.push_input(e,true)
    e.pressed=false
    root.push_input(e,true)
    await see()

func key(k:Key,down:bool)->void:
    var e:=InputEventKey.new()
    e.keycode=k
    e.physical_keycode=k
    e.pressed=down
    e.set_meta("pad_test",true)
    root.push_input(e,true)

func look(v:Visit,n:int)->void:
    var aim:=v.owl_point if n==4 else v.sites[n]
    v.feet=Vector2(aim.x,aim.z+2.67)
    v.pitch=atan2(aim.y-1.61,2.67)
    v.yaw=0.
    await see()
    check(v.free_at(v.feet) and (v.contact if n==4 else v.focus==n),"close to "+str(n))

func run()->void:
    game=Game.new()
    root.add_child(game)
    root.add_child(TestInput.new())
    game.captured=false
    game.skip_exit_save=true
    game.away=false
    var folder:=ProjectSettings.globalize_path("user://field-pads-"+str(Time.get_ticks_usec()))
    game.start_files(folder)
    game.front_open()
    var before:=game.state.snapshot()
    var h:=game.hud
    var b:=h.bindings
    b.load_profile(folder.path_join("bindings.cfg"))
    b.connect_pad("8BitDo Pro 3")
    h.pad_name=b.device_name
    await see()
    game.away=false
    axis(JOY_AXIS_RIGHT_X,.24)
    axis(JOY_AXIS_RIGHT_X,0.)
    await see()
    await choose("modes")
    await choose("pick8")
    await choose("case_atlas")
    await choose("case_region1")
    await choose("case_pick3")
    await choose("case_level")
    await choose("case_pace")
    await see("pad_school")
    await choose("case_fly")
    var v:=h.visit
    if not v:game.finish(2);return
    check(v.independent and v.assignment==3 and v.relaxed,"independent untimed visit")
    await see()
    v.elapsed=7.59
    for i:int in 16:await process_frame
    tap(JOY_BUTTON_DPAD_DOWN)
    await see("pad_map")
    check(v.screen==v.CHART,"down shows map")
    await choose("case_entries")
    await choose("case_pin0")
    check(v.screen==v.FIELD and v.hint==0,"field and bearing")
    for i:int in 3:
        await look(v,i)
        push(OKAY,true)
        for t:int in 43:await process_frame
        push(OKAY,false)
        check(v.done(i),"observed with pad "+str(i))
    tap(JOY_BUTTON_BACK)
    await see()
    check(v.screen==v.NOTES,"Select opens notes")
    tap(BACK)
    await see()
    check(v.screen==v.FIELD,"printed B backs out")
    await look(v,4)
    tap(OKAY)
    await see()
    check(v.screen==v.EVIDENCE,"printed A speaks")
    await choose("case_offer0")
    await choose("case_offer2")
    await see("pad_proof")
    await choose("case_present")
    await choose("case_revise")
    await choose("case_offer1")
    await choose("case_present")
    await choose("case_reason0")
    tap(BACK)
    await see()
    check(v.screen==v.CAUSE,"controller can reconsider")
    await choose("case_reason0")
    await choose("case_fix2")
    check(v.solved() and h.course.independent.has("turn"),"independent seal via D-pad")
    await choose("case_link")
    await see("pad_link")
    check(h.linking and v.solved(),"compare without losing visit")
    tap(BACK)
    await see()
    await choose("case_trial")
    v=h.visit
    if not v:game.finish(2);return
    v.elapsed=7.59
    for i:int in 16:await process_frame
    key(KEY_B,true)
    key(KEY_B,false)
    await see()
    check(v.screen==v.CHART and not h.pad_active,"keyboard takes over")
    await click("case_entries")
    await click("case_resume")
    for i:int in [1,2]:
        await look(v,i)
        key(KEY_E,true)
        for t:int in 43:await process_frame
        key(KEY_E,false)
        check(v.done(i),"observed with keyboard "+str(i))
    await look(v,4)
    key(KEY_E,true)
    key(KEY_E,false)
    await see()
    await click("case_reason2")
    check(v.solved() and h.course.returns.has("turn"),"follow-up solved with keys and clicks")
    await click("case_atlas")
    await click("case_review")
    await click("case_compare")
    check(h.reviewing and h.after_review,"revisit was filed")
    tap(BACK)
    await see()
    check(not h.reviewing and h.front=="course","pad takes back control")
    await choose("case_review")
    await choose("case_compare")
    await choose("case_review")
    await choose("front_back")
    check(h.front=="modes" and game.vista.current and game.state.snapshot()==before,"farm and vista restored")
    if FileAccess.file_exists(h.course.path):DirAccess.remove_absolute(h.course.path)
    DirAccess.remove_absolute(folder)
    print(checks," field input checks, failed=",failed)
    game.finish(2 if failed else 0)
