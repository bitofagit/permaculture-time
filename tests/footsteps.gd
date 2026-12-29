extends "res://tests/field_controls.gd"
## Exercise the two real settings pages and a disposable local recording folder.

func visible_button() -> void:
    var boxes:=game.hud.hits
    var rect:Rect2=boxes.get("step_mix",Rect2())
    check(rect.has_area() and game.hud.get_rect().encloses(rect),"footstep control on screen")
    for key:String in boxes:
        if key!="step_mix" and boxes[key].intersects(rect):
            check(false,"footstep control overlaps "+key)

func run() -> void:
    game=Game.new()
    root.add_child(game)
    root.add_child(TestInput.new())
    game.skip_exit_save=true
    game.captured=true
    game.away=false
    var folder:=ProjectSettings.globalize_path("user://test-steps-"+str(Time.get_ticks_usec()))
    check(DirAccess.make_dir_recursive_absolute(folder)==OK,"isolated step preferences")
    game.start_files(folder)
    var path:=folder.path_join("sound.cfg")
    var old:=ConfigFile.new()
    old.set_value("sound","muted",false)
    check(old.save(path)==OK,"legacy preference")
    var s:=game.sound
    var h:=game.hud
    var boot:=s.players["boot"]
    s.restore_mute(path)
    check(boot.volume_db== -28. and s.step_level==0,"old profile gets soft boots")
    game.front_open()
    h.bindings.connect_pad("8BitDo Pro 3")
    h.pad_name=h.bindings.device_name
    game.command("settings")
    await see("step_title")
    visible_button()
    await click("step_mix")
    check(s.step_level==1 and h.step_level==1 and boot.volume_db== -36.,"title click makes steps faint")
    check(h.rain_level==0 and not s.muted,"rain and master untouched")
    s.mute()
    s.restore_mute(path)
    check(s.muted and s.step_level==1,"master and footsteps persist independently")
    s.mute()
    game.command("front_back")
    game.command("quick")
    game.command("menu")
    game.command("page6")
    await see("step_pause")
    visible_button()
    axis(JOY_AXIS_RIGHT_X,.28)
    axis(JOY_AXIS_RIGHT_X,0.)
    await see()
    game.pad_focus("rain_mix")
    await choose("step_mix")
    check(h.menu=="Settings" and s.step_level==2 and h.step_level==2,"controller switches steps off")
    s.next_step=0.
    s.footsteps(.2,3.42)
    check(s.next_step==0. and not boot.playing,"no step when off")
    s.restore_mute(path)
    check(not s.muted and s.step_level==2,"off survives reload")
    game.command("step_mix")
    check(s.step_level==0 and boot.volume_db== -28.,"return to soft")
    s.sync(.25,0.,0.,3.42,1,true,false,0.)
    s.sync(.25,0.,1.,3.42,1,false,false,0.)
    s.footsteps(.25,0.)
    check(s.next_step==0.,"silent in menus, overhead and at rest")
    s.effects_folder=folder
    s.load_steps()
    s.footsteps(.1,3.)
    check(s.next_step>0. and boot.stream==s.original_boot,"built-in fallback")
    # Use the bundled sound to test discovery, gaps and rotation without
    # needing anyone's personal microphone recordings in the repository.
    var sample:=FileAccess.get_file_as_bytes("res://audio/boot.wav")
    for file:String in ["boot_step_01.wav","boot_step_04.wav"]:
        var out:=FileAccess.open(folder.path_join(file),FileAccess.WRITE)
        out.store_buffer(sample)
        out.close()
    s.load_steps()
    check(s.boot_takes.size()==2,"two user recordings with a gap")
    if s.boot_takes.size()==2:
        for index:int in [0,1,0]:
            s.footsteps(.45,3.42)
            check(boot.stream==s.boot_takes[index] and boot.pitch_scale==1. and boot.volume_db== -28.,"take "+str(index)+" keeps pitch and trim")
    for file:String in ["boot_step_01.wav","boot_step_04.wav","sound.cfg"]:
        DirAccess.remove_absolute(folder.path_join(file))
    s.load_steps()
    check(boot.stream==s.original_boot,"fallback after removing takes")
    DirAccess.remove_absolute(folder)
    print("FOOTSTEPS ",checks," failed=",failed)
    game.finish(2 if failed else 0)
