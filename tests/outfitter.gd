extends "res://tests/field_controls.gd"
## Give this test an empty temporary directory, never a saved farm.
const People:=preload("res://sim/farmers.gd")
const Tailor:=preload("res://render_3d/tailor.gd")
const Garden:=preload("res://sim/garden.gd")
const Prospect:=preload("res://sim/prospect.gd")

func shelter()->void:
    var w:=game.state
    var g:=Garden.new()
    var p:=Vector2(12.,17.)
    var downwind:=w.air().wind.normalized()
    var bean:=Garden.ids["broad_bean"]
    var maize:=Garden.ids["sweetcorn"]
    check(g.plant(maize,p-.78*downwind,5) and g.plant(bean,p,2),"place corn and bean")
    var a:=g.shelters[2].factor(downwind)
    check(a<.88 and a>=.44,"bounded lee")
    check(g.shelters[2].factor(-downwind)==1. and g.shelters[1].factor(-downwind)==1.,"reverse wind and clear top")
    var cell:=Garden.V.cell(p)
    var z:=Prospect.new(w.water,cell,g.card(2),w.minute,2,g,2,0,p)
    check(z.location.contains("Wind −"),"shelter in site preview")
    var before:=g.pack().duplicate(true)
    check(g.harvest(1)>0 and g.shelters[1].factor(downwind)==1.,"remove screen")
    var after:=Prospect.new(w.water,cell,g.card(1),w.minute,2,g,1,0,p)
    check(z.best==after.best and z.lean<after.lean,"X unchanged and Z sheltered")
    g.restore(before)
    check(g.shelters[2].factor(downwind)==a,"derived cache survives rewind")
    g.ages[1]=0
    g.refresh()
    check(g.shelters[2].factor(downwind)==1.,"unsprouted seed casts no wind shadow")
    g.ages[1]=g.card(1).span()
    g.refresh()
    w.water.absorbed[Garden.V.cell(g.sites[1])]=0
    g.advance_today(w.water,w.minute,45)
    check(g.strain[1]==45,"mature corn still wilts")
    var sample:=Garden.Shelter.new()
    sample.include(Vector2(.24,0),.25,1.,.8)
    check(sample.opening.x>.0 and sample.opening.y==0.,"lean toward light")

func run()->void:
    var folder:=OS.get_environment("OUTFIT_TEST")
    if folder.is_empty() or FileAccess.file_exists(folder.path_join("farmers.json")):
        quit(2)
        return
    game=Game.new()
    root.add_child(game)
    root.add_child(TestInput.new())
    game.captured=false
    game.skip_exit_save=true
    game.away=false
    game.start_files(folder)
    game.front_open()
    # The only visible value is the selected sample. Verify all original
    # saved indices still resolve to the same paint, with no text fallback.
    var legacy:Array[String]=["cc8a5f","f9d5ba","ecb18e","de9e71","b87449","945332","73422c","583128","3d241c"]
    var example:=PackedInt32Array(People.START)
    for i:int in legacy.size():
        example[People.SKIN]=i
        check(People.caption(example,People.SKIN)=="" and People.dye(example,People.SKIN)==legacy[i],"unlabelled swatch "+str(i))
    var before:=game.state.snapshot()
    var h:=game.hud
    h.bindings.load_profile(folder.path_join("bindings.cfg"))
    h.bindings.connect_pad("8BitDo Pro 3")
    h.pad_name=h.bindings.device_name
    await see()
    game.away=false
    axis(JOY_AXIS_RIGHT_X,.24)
    axis(JOY_AXIS_RIGHT_X,0.)
    await see()
    for id:String in ["farmers","far_slot1","fit_name","fit_clear","letter0","letter3","letter0","fit_done","fit_tab2","more14","fit_undo","fit_redo","fit_save"]:
        await choose(id)
    check(h.farmers.names[1]=="Ada" and h.farmers.active==1,"named new profile")
    check(h.farmers.looks[1][People.COAT]==1,"undo and redo dye")
    check(h.farmers.looks[0][People.COAT]==0,"original independent")
    check(game.boots_view.coat.mesh==h.outfit.Coat and (game.lane.driver.head as MeshInstance3D).mesh==h.outfit.Head,"outfit on hands and cart")
    var read:=People.new()
    read.setup(folder)
    check(read.active==1 and read.looks==h.farmers.looks and read.names==h.farmers.names,"read from disk")
    for id:String in ["modes","farmers","fit_copy","fit_tab1","more6","fit_save"]:
        await choose(id)
    check(h.front=="modes" and h.farmers.active==2 and h.farmers.looks[2][People.STYLE]==1,"copy from other modes")
    await choose("farmers")
    await choose("fit_tab3")
    await choose("more22")
    await choose("less23")
    check(h.outfit_draft[People.METAL]==1 and People.around_neck(h.outfit_draft),"edit goggles and hang round neck")
    await choose("fit_presets")
    await choose("wear_1")
    check(h.outfit_draft[People.HAT]==6 and h.outfit_draft[People.SHOE]==People.Foot.SANDALS and h.outfit_draft[People.METAL]==1,"hot weather outfit preserves optics")
    await choose("list_13")
    await choose("rail_0")
    await choose("wear_2")
    var draft:=h.outfit_draft.duplicate()
    check(not h.hits.has("more16") and not h.hits.has("list_26"),"leg controls lock for dungarees")
    game.command("more16")
    await see()
    check(h.outfit_draft==draft,"no hidden dye change")
    await choose("more14")
    check(People.dye(h.outfit_draft,People.COAT)==People.dye(h.outfit_draft,People.PANTS),"bib matches legs")
    await choose("list_13")
    await choose("wear_13")
    check(h.hits.has("more16") and h.outfit_draft[People.PANTS]==draft[People.PANTS] and People.legs(h.outfit_draft)==People.Bottom.COTTON,"separates return with previous colour")
    await choose("fit_tab4")
    var neck:=h.outfit_draft[People.SCARF]
    var cuff:=h.outfit_draft[People.CUFF]
    await choose("more25")
    check(h.outfit_draft[People.CUFF]!=cuff and h.outfit_draft[People.SCARF]==neck,"cuff dye independent of scarf")
    await choose("fit_tab5")
    await choose("list_29")
    await choose("wear_6")
    check(h.hits.has("more"+str(People.LACES)) and h.portrait.shoes and h.portrait.close,"trainers have laces and a close up")
    await choose("fit_tab2")
    await choose("list_13")
    await choose("wear_5")
    await choose("fit_tab5")
    check(not h.hits.has("list_29") and not h.hits.has("more17"),"waders include boots")
    await choose("fit_undo")
    check(h.hits.has("list_29") and People.footwear(h.outfit_draft)==People.Foot.TRAINERS,"undo waders restores footwear")
    await choose("fit_remove")
    await choose("fit_confirm")
    check(h.farmers.names[2]=="" and h.farmers.active==0,"delete active profile")
    await choose("far_slot1")
    await choose("fit_save")
    await choose("pick8")
    await choose("enter_mode")
    if h.visit:
        check((h.visit.pilot.head as MeshInstance3D).mesh==h.outfit.Head and h.visit.boots_view.coat.mesh==h.outfit.Coat,"Inspector uses active farmer")
        game.inspector_action("leave")
    else:check(false,"enter Inspector")
    check(before==game.state.snapshot(),"fitting did not change farm")
    game.front_open()
    game.command("quick")
    game.away=false
    game.cam.first=true
    game.cam.pitch=-1.45
    await see()
    check(game.boots_view.visible and not game.farmer.visible,"first person has body")
    game.action(KEY_ESCAPE)
    await see()
    await choose("farmers")
    await choose("fit_shuffle")
    tap(BACK)
    await see()
    await choose("fit_confirm")
    check(h.menu=="Walk" and h.farmers.active==1 and h.farmers.looks[1]==read.looks[1],"discard from pause")
    await visit_wardrobe()
    wardrobe_cases()
    for i:int in People.CHOICES[People.CUT].size():
        var pattern:=PackedInt32Array(People.START)
        for k:int in pattern.size():pattern[k]=i%People.CHOICES[k].size()
        var kit:=Tailor.sew(pattern)
        check(kit.size()==7 and kit.Head.get_aabb().size.y>.35,"bake variant "+str(i))
    for hat:int in People.CHOICES[People.HAT].size():
        for carry:int in 3:
            var pattern:=PackedInt32Array(People.START)
            pattern[People.HAT]=hat
            pattern[People.CARRY]=carry
            var kit:=Tailor.sew(pattern)
            Tailor.wear(game.farmer.rig,kit)
            Tailor.wear(game.boots_view,kit)
            var on_neck:=carry==2 or (carry==0 and (hat in [1,3] or hat>=6))
            var parent:="Coat" if on_neck else "Head"
            for rig:Node3D in [game.farmer.rig,game.boots_view]:
                var glasses:=rig.find_child("FieldGoggles",true,false) as Tailor.Mount
                check(glasses!=null and glasses.visible and glasses.mesh==kit.FieldGoggles and glasses.get_parent().name==parent,"fit "+parent)
                glasses.raise_to_eyes(1.)
                check(not glasses.visible,"hand off to optics")
                glasses.raise_to_eyes(0.)
                check(glasses.visible and glasses.position.is_equal_approx(glasses.rest),"return to mount")
    shelter()
    print("OUTFITTER ",checks," checks, failed=",failed)
    game.finish(int(failed))

func wardrobe_cases()->void:
    var original:=PackedInt32Array(People.START)
    original[People.EYES]=2
    original[People.SKIN]=5
    original[People.METAL]=4
    original[People.BUILD]=3
    for i:int in People.OUTFITS.size():
        var sample:=People.outfit(original,i)
        var good:=true
        for k:int in sample.size():
            if sample[k]<0 or sample[k]>=People.CHOICES[k].size():good=false
        check(good and sample[People.EYES]==2 and sample[People.SKIN]==5 and sample[People.METAL]==4 and sample[People.BUILD]==3,"recipe "+str(i))
        check(Tailor.sew(sample).size()==7,"complete outfit "+str(i))
    for groups:Array in [People.GARMENT_RAILS,People.OUTFIT_RAILS]:
        var seen:Array[int]=[]
        for rail:Array in groups:
            for item:int in rail:seen.append(item)
        seen.sort()
        check(seen==range(People.CHOICES[People.CUT].size() if groups==People.GARMENT_RAILS else People.OUTFITS.size()),"every style is reachable once")
    var shape:=original.duplicate()
    for cut:int in People.CHOICES[People.CUT].size():
        shape[People.CUT]=cut
        var joined:=cut in [2,4,5,18,28,33,35,36,37,38,39,42,47]
        check((People.locked(shape,People.LOWER)!="")==joined and (People.locked(shape,People.PANTS)!="")==joined,"linked leg style and dye "+str(cut))
        if joined:
            check(People.dye(shape,People.PANTS)==People.dye(shape,People.COAT),"joined leg material")
    shape[People.CUT]=People.Garment.BIB
    var initial:=Tailor.sew(shape)
    shape[People.SCARF]=8
    var scarf:=Tailor.sew(shape)
    shape[People.CUFF]=5
    var changed:=Tailor.sew(shape)
    var sleeves:PackedColorArray=initial.Arm0.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
    var scarf_colours:PackedColorArray=scarf.Arm0.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
    var cuff_colours:PackedColorArray=changed.Arm0.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
    check(sleeves==scarf_colours,"scarf leaves actual sleeve untouched")
    check(sleeves!=cuff_colours,"cuff dye changes wrist mesh")
    shape[People.CUT]=People.Garment.TEE
    shape[People.LOWER]=People.Bottom.SHORTS
    for shoe:int in People.CHOICES[People.SHOE].size():
        shape[People.SHOE]=shoe
        var leg:=Tailor.sew(shape).Leg0 as Mesh
        check(absf(leg.get_aabb().position.y+.665)<.012,"sole meets ground "+str(shoe))

func visit_wardrobe()->void:
    var h:=game.hud
    var w:=game.state
    var c:=game.cam
    game.action(KEY_ESCAPE)
    game.clock.paused=true
    var rug:=h.V.BARN+Vector2(.82,.4)
    game.travel(rug)
    c.yaw=PI*.5
    c.pitch=-.1
    await see()
    check(h.context=="house" and not h.at_wardrobe(),"look away to keep house controls")
    game.action(KEY_J)
    check(h.menu=="Laptop","laptop still available")
    game.action(KEY_J)
    c.yaw=-PI*.5
    await see()
    check(h.at_wardrobe() and game.grove.find_child("Wardrobe",true,false)!=null,"face the fitted wardrobe")
    var prior:=h.farmers.looks[h.farmers.active].duplicate()
    var studied:=w.home_read
    var minute:=w.minute
    game.action(KEY_E)
    await see()
    check(h.menu=="Farmers" and h.closet_tab==2 and h.outfit_draft==prior,"keyboard opens current clothing")
    game.command("more14")
    game.action(KEY_ESCAPE)
    game.command("fit_confirm")
    await see()
    check(h.menu=="" and h.farmers.looks[h.farmers.active]==prior,"discard in house")
    tap(JOY_BUTTON_DPAD_DOWN)  # On foot B stows. Down interacts.
    await see()
    check(h.menu=="Farmers" and h.farmer_return=="","Nintendo interact opens in room")
    await choose("fit_presets")
    tap(JOY_BUTTON_RIGHT_SHOULDER)
    await see()
    check(h.hits.has("wear_18")==false and h.hits.has("wear_19"),"shoulder reaches business looks")
    await choose("rail_3")
    await choose("wear_16")
    check(h.outfit_draft[People.CUT]==People.Garment.SARI and not h.hits.has("list_26"),"draped hem takes the place of trousers")
    await choose("fit_undo")
    await choose("fit_presets")
    await choose("wear_0")
    await choose("fit_save")
    check(h.menu=="" and h.farmers.looks[h.farmers.active]==People.outfit(prior,0),"dress and return on controller")
    check(w.player==rug and c.first and is_equal_approx(c.yaw,-PI*.5) and w.minute==minute and w.home_read==studied,"stay on rug without studying or spending time")
    check(game.boots_view.coat.mesh==h.outfit.Coat,"wardrobe refreshes first person")
    var read:=People.new()
    read.setup(h.farmers.file.get_base_dir())
    check(read.looks[read.active]==People.outfit(prior,0),"house outfit survives reload")
    c.yaw=PI*.5
    await see()
    game.action(KEY_E)
    check(h.menu=="Water" and w.home_read,"turn back to use atlas")
    game.command("close")
