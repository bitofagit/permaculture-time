extends "res://tests/field_controls.gd"
## This test uses an isolated in-engine audio bus. No microphone or
## computer audio capture is needed to verify that MIDI produces samples.
func run()->void:
    game=Game.new()
    root.add_child(game)
    root.add_child(TestInput.new())
    game.skip_exit_save=true
    game.away=false
    var h:=game.hud
    game.start_files(OS.get_user_data_dir().path_join("test-farms/parlour-"+str(Time.get_ticks_usec())))
    game.front_open()
    var player:=game.sound.parlour
    check(player.available and player.files.size()==157 and player.octaves.size()==5,"157 scores and 5 piano samples")
    h.bindings.connect_pad("8BitDo Pro 3")
    h.pad_name=h.bindings.device_name
    if DisplayServer.get_name()!="headless":
        for i:int in 70:
            if i>16 and root.has_focus() and not game.away:break
            await process_frame
    await see("title")
    var before:=player.current
    await click("next_piece")
    for i:int in 20:player.tick(.05,.45)
    check(player.current!=before,"Next changes title tune")
    game.command("quick")
    game.command("menu")
    await see("pause")
    before=player.current
    await click("next_piece")
    for i:int in 20:player.tick(.05,.45)
    check(player.current!=before and h.menu!="","Next keeps game paused")
    game.set_process(false)
    var duration:=0.
    var last:=-1
    player.bag.clear()
    for pass_no:int in 2:
        var heard:Dictionary={}
        for i:int in player.files.size():
            var old:=last
            var ok:=player.advance_piece()
            last=player.current
            check(ok and last!=old and not heard.has(last) and player.times[-1]>20.,"Deal "+str(pass_no)+"  "+player.files[last])
            heard[last]=true
            if pass_no==0:duration+=player.times[-1]
        check(heard.size()==157,"Every score played once")
    print("SCORE SECONDS ",duration)
    check(absf(duration-25708.453)<.1,"Full programme")
    player.silence()
    before=player.current
    player.tick(3.,.4)
    check(before==player.current,"Birds between pieces")
    player.tick(1.1,.4)
    check(player.current!=before and player.playing,"Automatic advance")
    if DisplayServer.get_name()!="headless":
        var n:=AudioServer.bus_count
        AudioServer.add_bus()
        AudioServer.set_bus_name(n,"Piano test")
        var meter:=AudioEffectCapture.new()
        meter.buffer_length=1.
        AudioServer.add_bus_effect(n,meter)
        for v:AudioStreamPlayer in player.voices:v.bus="Piano test"
        var peak:=0.
        player.elapsed=player.times[0]
        for frame:int in 60:
            player.tick(.033,.8)
            await process_frame
            var available:=meter.get_frames_available()
            if available>0:
                for sample:Vector2 in meter.get_buffer(available):peak=maxf(peak,sample.abs().x)
        print("PIANO PEAK ",peak)
        check(peak>.001 and peak<.96,"Live piano audible and below clipping")
        player.silence()
        for v:AudioStreamPlayer in player.voices:v.bus="Master"
        AudioServer.remove_bus(n)
    print("PARLOUR ",checks," failed=",failed)
    game.finish(int(failed))
