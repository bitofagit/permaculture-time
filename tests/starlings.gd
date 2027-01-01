extends "res://tests/navigation.gd"
const Birds:=preload("res://render_3d/murmuration.gd")

func mean_of(f:Birds,side:int=-1)->Vector3:
    var mean:=Vector3.ZERO
    var n:=0
    for i:int in f.count:
        if side<0 or side==i%2:
            n+=1
            mean+=f.here[i]+f.speed[i]*(f.part-Birds.STEP)
    return mean/maxi(n,1)

func take(f:Birds,id:String,wide:bool=false)->void:
    if DisplayServer.get_name()=="headless":return
    var lens:=42. if wide else 24.
    var focus:=f.position+mean_of(f)
    if wide:focus.y-=9.
    await picture(id,focus,Vector3(-1108.,10.,-337.)-focus,lens)

func reel(f:Birds,folder:String)->void:
    game.hud.hide()
    game.boots_view.hide()
    game.farmer.hide()
    game.mate.hide()
    var eye:=game.cam
    eye.fov=33.
    eye.global_position=Vector3(-1108.,10.,-337.)
    var target:=f.position+mean_of(f)
    for frame:int in range(-5,301):
        if frame>0:f.sync(game.state,C.MOSS,1./30.)
        target=target.lerp(f.position+mean_of(f),.145)
        eye.look_at(target-Vector3.UP*1.5,Vector3.UP)
        await RenderingServer.frame_post_draw
        if frame>0 and root.get_texture().get_image().save_png(folder.path_join("%04d.png"%(frame-1)))!=OK:
            check(false,"write movie frame")
            return
    check(true,"ten seconds of continuous flight")

func run()->void:
    game=Game.new()
    root.add_child(game)
    game.set_process(false)
    game.set_process_unhandled_input(false)
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    game.start_files("user://qa/starlings-"+str(Time.get_ticks_usec()))
    game.front_open()
    game.command("quick")
    var w:=game.state
    var land:=game.estate
    var f:=land.starlings
    w.minute=740
    game.present(0.)
    check(land.beck_flock.visible and not f.visible,"small flock over home and river")
    visit(2)
    check(f.visible and f.count==312 and not land.beck_flock.visible,"daytime flock over the reserve")
    var sunset:=720+roundi(w.water.climate.daylight_hours(720)*30.)
    w.minute=sunset-14
    game.present(0.)
    check(f.visible and f.count==1152 and f.multimesh.visible_instance_count==1152,"full dusk flight")
    print("SUNSET ",sunset,"   FLOCK ",f.position,"   VIEW ",game.cam.position," ",game.cam.pitch)
    for i:int in 12:f.sync(w,C.MOSS,1./30.)
    var folder:=OS.get_environment("MOSSBECK_REEL")
    if folder!="" and DisplayServer.get_name()!="headless":
        await reel(f,folder)
        game.finish(int(failed))
        return
    await record_ui("arrival")
    await take(f,"evening",true)
    await take(f,"sweep")
    if DisplayServer.get_name()!="headless":
        f.sync(w,C.MOSS,Birds.STEP-f.part-.000001)
        var mark:=f.multimesh.get_instance_transform(3)
        f.sync(w,C.MOSS,.000002)
        var shift:=f.multimesh.get_instance_transform(3).origin.distance_to(mark.origin)
        check(shift<.0001,"continuous motion between flight steps")
    var initial:=f.pack()
    for i:int in 4:f.sync(w,C.MOSS,0.)
    check(initial==f.pack(),"pause freezes the wings and course")
    f.sync(w,Vector2.ZERO,.15)
    check(not f.visible and f.pack()==initial,"distant roost sleeps")
    f.sync(w,C.MOSS,0.)
    check(f.pack()==initial and f.visible,"same encounter on return")
    check(game.save_present("one"),"save during turn")
    var secs:=0
    var valid:=true
    var low:=INF
    var high:=-INF
    var smallest:=INF
    var largest:=0.
    var rapid:=0.
    var roll:=0.
    var max_y:=-INF
    var min_y:=INF
    var min_x:=INF
    var max_x:=-INF
    var max_align:=0.
    var first:Dictionary={}
    for j:int in 270:
        var t:=Time.get_ticks_usec()
        f.sync(w,C.MOSS,Birds.STEP)
        secs+=Time.get_ticks_usec()-t
        if j==0:first=f.pack()
        var left:=mean_of(f,0)
        var right:=mean_of(f,1)
        var avg:=(left+right)*.5
        var aligned:=Vector3.ZERO
        largest=maxf(largest,left.distance_to(right))
        smallest=minf(smallest,left.distance_to(right))
        max_y=maxf(max_y,avg.y)
        min_y=minf(min_y,avg.y)
        max_x=maxf(max_x,avg.x)
        min_x=minf(min_x,avg.x)
        for k:int in f.count:
            var p:=f.here[k]
            low=minf(low,p.y+f.position.y)
            high=maxf(high,p.y+f.position.y)
            var v:=f.speed[k]
            rapid=maxf(rapid,v.length())
            roll=maxf(roll,absf(f.roll[k]))
            aligned+=v.normalized()
            if not p.is_finite() or not v.is_finite() or p.length()>73.:valid=false
        max_align=maxf(max_align,aligned.length()/f.count)
        if j in [26,49,79,107,154,186]:await take(f,"fly"+str(j))
    print("FLIGHT y=",low,"...",high," peak=",rapid," split=",smallest,"...",largest," bank=",roll," align=",max_align," tick+draw usec=",secs/270.)
    check(valid and low>=17. and high<75.,"flight clears trees and hide")
    check(rapid<=19.01 and roll>.42,"speed limits and banking")
    check(largest>9. and smallest<1.8,"two streams part and rejoin")
    check(max_x-min_x>52. and max_y-min_y>10.,"sweeps and rising turns")
    check(max_align>.79,"neighbours share direction during sweep")
    game.files.scan()
    check(game.load_present("one"),"reload from disc")
    check(f.pack()==initial,"individual pose and flight clock restored")
    f.sync(w,C.MOSS,Birds.STEP)
    check(first==f.pack(),"next turn is repeatable after reload")
    w.minute=sunset+30
    game.present(0.)
    check(not f.visible and f.count==0,"birds settle for the night")
    w.minute=720
    land.recall_wildlife(w,{})
    check(f.visible and f.count==312 and f.time==0.,"existing save has a working roost")
    print("STARLINGS ",passed," failed=",failed)
    game.finish(int(failed))
