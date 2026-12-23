extends "res://time_walk.gd"
const Garden:=preload("res://sim/garden.gd")
var crops:=preload("res://render_3d/crops.gd").new()

func plants_open() -> void:
    if clock.waiting or clock.confirm:return
    if hud.crop_focus>=0 and hud.crop_focus<state.garden.sites.size():
        hud.selected=state.garden.kinds[hud.crop_focus]
    hud.menu="Plants"
    hud.log_open=false
    hud.hits.clear()
    hud.kit=false
    hud.readout=false
    hud.tip_left=0.
    dragging=""
    hud.specimen_view.show_plant(hud.selected)

func plant_key(key:Key) -> void:
    match key:
        KEY_K,KEY_ESCAPE:plant_command("shut")
        KEY_E,KEY_ENTER,KEY_KP_ENTER:
            if not hud.log_open:plant_command("carry")
        KEY_J:plant_command("pages" if hud.log_open else "journal")
        KEY_RIGHT:plant_command("next")
        KEY_LEFT:plant_command("prev")
        KEY_UP,KEY_DOWN:
            var step:=1 if key==KEY_DOWN else -1
            if hud.log_open:hud.entry=posmod(hud.entry+step,12)
            else:plant_command("crop_"+str(hud.ORDER[posmod(hud.ORDER.find(hud.selected)+step,33)]))

func plant_command(id:String) -> void:
    if id=="shut" or id=="carry":
        hud.menu=""
        hud.hits.clear()
        hud.specimen_view.show_plant(-1)
        if id=="carry":
            hud.clean=false
            if cam.overhead():
                if cam.kind!=Cam.Kind.PLAN:cam.change(Cam.Kind.PLAN,state)
                hud.brush=Garden.job(hud.selected,hud.start_stage)
                hud.packet=-1
                hud.layer=2
                hud.toast("Click surveyed ground to plant   ·   Right-drag to pan")
            else:
                if cam.kind==Cam.Kind.LENS:cam.change(Cam.Kind.WALK,state)
                choose(0)
                hud.packet=hud.selected
                hud.brush=0
                hud.toast(Garden.cards[hud.packet].title+"   ·   E to plant   ·   0 to stow")
        return
    if id=="stage" and state.mode!=Walk.Mode.FARM:hud.start_stage=(hud.start_stage+1)%6
    if id=="journal":hud.log_open=true
    if id=="challenge":
        hud.log_open=true
        hud.entry=5
        for k:int in 5:
            if Garden.cards[hud.selected].id in Garden.GROUPS[k]:
                hud.entry=k
                break
    if id in ["pages","browse"]:hud.log_open=false
    if id.begins_with("note_"):hud.entry=id.trim_prefix("note_").to_int()
    if id.begins_with("crop_"):
        hud.selected=id.trim_prefix("crop_").to_int()
        hud.log_open=false
    if id in ["next","prev"] and not hud.log_open:
        var page:=floori(hud.ORDER.find(hud.selected)/6.)
        hud.selected=hud.ORDER[posmod(page+(1 if id=="next" else -1),6)*6]
    hud.specimen_view.show_plant(-1 if hud.log_open else hud.selected)

func planting_place(p:Vector2,kind:int,planning:bool) -> bool:
    if not state.garden.allowed(kind,p) or not state.practicable(V.cell(p)):return false
    if planning:return state.mode!=Walk.Mode.FARM or state.survey[V.cell(p)]>0
    return grove.tool_clear(state.player,p,false)

func tend_by_hand() -> void:
    var g:=state.garden
    var i:=hud.crop_focus
    if i>=0:
        var name:=g.card(i).title
        var count:=g.harvest(i)
        if count>0:
            clock.remember(["pick",i])
            hud.toast("%s   ·   +%d in your basket   ·   K to browse"%[name,count])
            sound.play("bloom")
            hud.crop_focus=-1
            changed=true
        else:hud.toast(name+"   ·   "+g.status(i,state.water)+"   ·   K for details")
        return
    var p:=cam.aim
    var before:=g.journal
    if not hud.can_sow or not state.grow(hud.packet,p,hud.start_stage,true):
        hud.toast("Choose clear ground   ·   Leave space between stems")
        return
    clock.remember(["plant",hud.packet,p,hud.start_stage])
    sound.play("stake")
    changed=true
    hud.toast(Garden.cards[hud.packet].title+" planted   ·   G to inspect   ·   K for more")
    celebrate(before)

func celebrate(before:int) -> void:
    var added:=state.garden.journal & ~before
    for j:int in 5:
        if added&(1<<j):
            sound.play("bloom")
            hud.toast(Garden.NAMES[j]+"   ·   +1 trial hour   ·   K for the field journal")
            return
    if added&(1<<11):hud.toast("Nell finished planting   ·   K for the field journal")

func garden_view(p:Vector2,planning:bool,cut:bool) -> void:
    var g:=state.garden
    var planting:=planning and hud.brush>=6
    var kind:=Garden.species(hud.brush) if planting else hud.packet
    var walking:=cam.kind==Cam.Kind.WALK and cam.on_field() and hud.context=="" and state.held==0
    var lens:=cam.kind==Cam.Kind.LENS and cam.sample_hit
    var site:=V.position_of(V.cell(p)) if planting else p
    hud.crop_focus=-1
    if walking or lens or planning:
        hud.crop_focus=g.nearest(site,.69 if kind>=0 else .83)
        if walking and hud.crop_focus>=0:
            var stem:=g.sites[hud.crop_focus]
            var gap:=stem-state.player
            var edge:=stem-gap.normalized()*minf(gap.length(),.78)
            if not grove.tool_clear(state.player,edge,false):hud.crop_focus=-1
    hud.can_sow=(walking or planting) and kind>=0 and planting_place(site,kind,planning)
    var roots:=(planning and (planting or hud.layer==2)) or (walking and kind>=0) or (lens and hud.crop_focus>=0 and cam.optic<=1)
    crops.visible=not cut
    crops.tend(state)
    crops.roots(state,site,kind if walking or planting else -1,not hud.clean and not cut and roots,hud.can_sow,planning)
