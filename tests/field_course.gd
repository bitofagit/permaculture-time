extends "res://tests/controls.gd"
const Visit:=preload("res://render_3d/inspector.gd")
const Course:=preload("res://sim/field_course.gd")
var v:Visit
var routes:Dictionary[Vector2i,Vector2i]={}

# Explore a half-metre grid connected to the landing spot. Reconstruct
# and walk a route for every target. Seeing an object from a test camera
# is not enough if the paths between fences have become impassable.
func footpaths()->void:
    routes.clear()
    var begin:=Vector2i((v.feet*2.).round())
    var queue:Array[Vector2i]=[begin]
    routes[begin]=begin
    var j:=0
    while j<queue.size():
        var here:=queue[j]
        j+=1
        for d:Vector2i in [Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]:
            var dest:=here+d
            if routes.has(dest) or not v.free_at(Vector2(dest)*.5):continue
            routes[dest]=here
            queue.append(dest)

func find_place(i:int)->bool:
    var target:=v.sites[i] if i!=v.TUTOR else v.owl_point
    var best:=99.
    var finish:=Vector2i.ZERO
    for tile:Vector2i in routes:
        var p:=Vector2(tile)*.5
        var d:=p.distance_to(Vector2(target.x,target.z))
        if d<1.51 or d>3.:continue
        var cost:=absf(d-2.36)
        if cost>=best or not v.clear_line(Vector3(p.x,1.61,p.y),target):continue
        best=cost
        finish=tile
    if best>=99.:return false
    var path:Array[Vector2i]=[finish]
    while routes[finish]!=finish:
        finish=routes[finish]
        path.push_front(finish)
    var current:=Vector2(path[0])*.5
    for node:Vector2i in path:
        var point:=Vector2(node)*.5
        current=v.walk_step(current,point-current)
        if not current.is_equal_approx(point):return false
    v.feet=current
    v.speed=Vector2.ZERO
    var diff:=target-Vector3(current.x,1.61,current.y)
    v.pitch=atan2(diff.y,Vector2(diff.x,diff.z).length())
    v.yaw=atan2(-diff.x,-diff.z)
    v.tick(.04,Vector2.ZERO,false)
    return v.contact if i==v.TUTOR else v.focus==i

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.captured=true
    game.skip_exit_save=true
    game.away=false
    game.front_open()
    var h:=game.hud
    var c:=h.course
    var folder:=ProjectSettings.globalize_path("user://qa/course-"+str(Time.get_ticks_usec()))
    c.setup(folder)
    game.command("modes")
    game.command("pick8")
    game.command("case_atlas")
    game.command("case_pace")
    var snapshot:=game.state.snapshot()
    game.command("case_trial")
    check(not h.visit,"return requires a solved lesson")
    var layouts:Array[String]=[]
    for n:int in c.cards.size():
        var label:=c.cards[n].place+"  "
        game.command("case_region"+str(floori(n/3.)))
        game.command("case_pick"+str(n))
        check(h.front=="course" and c.selected==n,label+"select lesson")
        h.high=n%2==1
        game.command("case_fly")
        v=h.visit
        var card:=v.lesson
        check(v.assignment==n and v.airborne and v.found==0 and card.pair.x!=card.pair.y,label+"clean start")
        var shape:=str(v.sites)
        check(shape not in layouts and v.sites.size()==4,label+"different plan")
        layouts.append(shape)
        var safe:=true
        for x:int in range(-10,11):
            for z:int in range(8,23):
                if not v.free_at(Vector2(clampf(x*.5,-4.53,4.53),clampf(z*.5,4.34,10.83))):safe=false
        check(safe,label+"landing rectangle clear")
        for tick:int in 246:v.tick(1./30.,Vector2.ZERO,false)
        footpaths()
        check(find_place(v.TUTOR),label+"reach the tutor")
        v.interact(true)
        check(v.screen==v.COACH,label+"an early visit earns a hint")
        game.command("case_lead")
        check(v.screen==v.FIELD and v.hint==card.pair.x,label+"bearing for missing evidence")
        for i:int in 4:
            v.select(v.required(i))
            check(find_place(i),label+"reachable sightline "+v.name_of(i))
            v.interact(true)
            for t:int in 42:v.tick(1./30.,Vector2.ZERO,false)
            check(v.done(i),label+"observe "+v.name_of(i))
        check(v.total()==4 and v.strong(),label+"complete observations")
        v.select(1)
        check(find_place(v.TUTOR),label+"return to Lint")
        var pose:=v.eye.transform
        v.interact(true)
        game.command("case_reason"+str((card.diagnosis+1)%3))
        game.command("case_fix"+str(card.remedy))
        check(v.screen==v.VERDICT and not v.solved() and not c.grades.has(card.key),label+"wrong cause")
        game.command("case_rethink")
        game.command("case_reason"+str(card.diagnosis))
        game.command("case_fix"+str((card.remedy+2)%3))
        check(not v.solved() and not c.grades.has(card.key),label+"wrong solution")
        game.command("case_rethink")
        game.command("case_reason"+str(card.diagnosis))
        game.command("case_fix"+str(card.remedy))
        check(v.solved() and c.grades.has(card.key) and c.grades[card.key]==4,label+"earned lesson")
        game.command("case_link")
        var partner:=c.partner()
        var peer:=c.cards[partner]
        check(h.linking and peer.region!=card.region and peer.theme()==card.theme() and not peer.thread().is_empty(),label+"related garden")
        game.front_return()
        check(not h.linking and v.screen==v.VERDICT and v.solved(),label+"keep conversation")
        game.command("case_casual")
        check(v.eye.transform.is_equal_approx(pose),label+"return to eye level")
        game.command("case_atlas")
        var restored:=Course.new()
        restored.setup(folder)
        check(restored.grades.size()==n+1 and restored.selected==posmod(n+1,12),label+"persistent progress")
        game.command("case_pick"+str(n))
        game.command("case_review")
        check(h.reviewing and c.cards[c.selected].test!="",label+"review follow-up")
        game.command("case_trial")
        v=h.visit
        check(v.trial!=null and v.relaxed and v.assignment==n and v.total()==0,label+"untimed return")
        check(v.sites==card.spots and v.original==card.notes and v.lesson.notes!=card.notes,label+"same plots and preserved baseline")
        for tick:int in 246:v.tick(1./30.,Vector2.ZERO,false)
        footpaths()
        for i:int in 4:
            if not v.active(i):
                game.command("case_pin"+str(i))
                check(v.hint!=i and not v.cues[i],label+"no stale markers")
                continue
            v.select(v.required(i))
            check(find_place(i),label+"trial location "+v.name_of(i))
            v.interact(true)
            for tick:int in 42:v.tick(1./30.,Vector2.ZERO,false)
            check(v.done(i) and v.clue(i)!=v.original[i],label+"new reading")
        check(v.target_count()==2 and v.strong() and v.total()==2,label+"two comparisons")
        check(find_place(v.TUTOR),label+"reach tutor again")
        v.interact(true)
        game.command("case_reason"+str((v.lesson.diagnosis+1)%3))
        check(v.screen==v.VERDICT and not v.solved() and not c.returns.has(card.key),label+"reject overclaim")
        game.command("case_rethink")
        game.command("case_reason"+str(v.lesson.diagnosis))
        check(v.solved() and c.returns.has(card.key) and c.grades[card.key]==4,label+"follow-up credited separately")
        game.command("case_atlas")
        var checked:=Course.new()
        checked.setup(folder)
        check(checked.returns.size()==n+1 and checked.grades.size()==n+1,label+"two marks survive reload")
        await process_frame
    game.command("case_level")
    for n:int in 12:
        game.command("case_pick"+str(n))
        game.command("case_review")
        game.command("case_link")
        var related:=c.partner()
        game.command("case_partner")
        check(c.selected==related and c.partner()==n and not h.linking and not h.reviewing,"visit partner from notes")
        game.command("case_pick"+str(n))
        game.command("case_review")
        game.command("case_compare")
        check(h.reviewing and h.after_review,"return notes available")
        game.command("front_back")
        check(h.front=="course" and not h.reviewing and not h.after_review,"back to letter")
        game.command("case_fly")
        v=h.visit
        var card:=v.lesson
        var name:=card.place+" interview "
        for tick:int in 246:v.tick(1./30.,Vector2.ZERO,false)
        check(v.independent,name+"independent exercise")
        footpaths()
        for i:int in 4:
            check(find_place(i),name+"scan "+str(i))
            v.interact(true)
            for tick:int in 42:v.tick(1./30.,Vector2.ZERO,false)
        check(find_place(v.TUTOR),name+"meet tutor")
        var pose:=v.eye.transform
        v.interact(true)
        check(v.screen==v.EVIDENCE,name+"offer evidence")
        # Every unordered pair must have one well-defined response. Five
        # weaker pairs get a question, and exactly one opens the interview.
        for i:int in 4:
            for j:int in range(i+1,4):
                game.command("case_offer"+str(i))
                game.command("case_present")
                check(v.screen==v.EVIDENCE and v.proof.size()==1,name+"incomplete offer")
                game.command("case_offer"+str(j))
                for k:int in 4:
                    if k!=i and k!=j:game.command("case_offer"+str(k))
                check(v.proof==[i,j],name+"offer stops at two")
                game.command("case_present")
                if card.pair.x in [i,j] and card.pair.y in [i,j]:
                    check(v.screen==v.CAUSE,name+"valid pair")
                    game.front_return()
                else:
                    check(v.screen==v.QUERY and v.challenge in [i,j] and card.question_for(v.challenge)!="",name+"specific objection")
                    var weak:=v.challenge
                    game.command("case_revise")
                    check(v.screen==v.EVIDENCE and weak not in v.proof and v.proof.size()==1,name+"swap one clue")
                for selected:int in v.proof.duplicate():game.command("case_offer"+str(selected))
                check(v.proof.is_empty() and not v.solved(),name+"no premature award")
        game.command("case_offer"+str(card.pair.y))
        game.command("case_offer"+str(card.pair.x))
        game.command("case_present")
        game.command("case_reason"+str(card.diagnosis))
        game.command("case_fix"+str(card.remedy))
        check(v.solved() and c.independent.has(card.key),name+"seal")
        game.command("case_resume")
        check(v.eye.transform.is_equal_approx(pose),name+"exact camera restore")
        game.command("case_trial")
        v=h.visit
        check(v.trial!=null and not v.independent,name+"return keeps its own question")
        game.command("case_atlas")
        await process_frame
    var awards:=Course.new()
    awards.setup(folder)
    check(awards.independent.size()==12 and awards.returns.size()==12,"all marks survive restart")
    c.record_visit(0,2)
    check(c.grades.size()==12 and c.grades["hoof"]==4,"retain best mark on replay")
    check(snapshot==game.state.snapshot(),"course never touches the farm")
    var bad:=ConfigFile.new()
    bad.set_value("course","version",10)
    bad.save(c.path)
    var other:=Course.new()
    other.setup(folder)
    other.record_visit(0,4)
    var existing:=ConfigFile.new()
    existing.load(c.path)
    check(not other.warning.is_empty() and str(existing.get_value("course","version"))=="10","preserve future course formats")
    DirAccess.remove_absolute(c.path)
    DirAccess.remove_absolute(folder)
    print(passed," field course checks passed")
    game.finish(2 if failed else 0)
