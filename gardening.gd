extends "res://time_walk.gd"
const Garden:=preload("res://sim/garden.gd")
const Goods:=preload("res://sim/trade.gd")
var picking:=preload("res://render_3d/picking.gd").new()
var crops:=preload("res://render_3d/crops.gd").new()

func plants_open() -> void:
    if clock.waiting or clock.confirm:return
    if hud.crop_focus>=0 and hud.crop_focus<state.garden.sites.size():
        hud.selected=state.garden.kinds[hud.crop_focus]
    hud.forest_open=false
    hud.menu="Plants"
    hud.log_open=false
    hud.hits.clear()
    hud.kit=false
    hud.readout=false
    hud.tip_left=0.
    dragging=""
    hud.specimen_view.show_plant(hud.selected)

func plant_key(key:Key) -> void:
    if hud.forest_open:
        match key:
            KEY_ESCAPE,KEY_K:plant_command("pages")
            KEY_LEFT,KEY_RIGHT:plant_command("mix_prev" if key==KEY_LEFT else "mix_next")
        return
    if hud.study:
        match key:
            KEY_K,KEY_ESCAPE:plant_command("book_back")
            KEY_SPACE:plant_command("spin")
            KEY_RIGHT,KEY_UP:plant_command("age"+str(mini(5,hud.study_age+1)))
            KEY_LEFT,KEY_DOWN:plant_command("age"+str(maxi(1,hud.study_age-1)))
            KEY_PLUS,KEY_EQUAL,KEY_KP_ADD:plant_command("closer")
            KEY_MINUS,KEY_KP_SUBTRACT:plant_command("further")
        return
    match key:
        KEY_K,KEY_ESCAPE:plant_command("shut")
        KEY_E,KEY_ENTER,KEY_KP_ENTER:
            if not hud.log_open:plant_command("carry")
        KEY_6:
            if not hud.log_open:plant_command("carry_mulch")
        KEY_J:plant_command("pages" if hud.log_open else "journal")
        KEY_RIGHT:plant_command("next")
        KEY_LEFT:plant_command("prev")
        KEY_UP,KEY_DOWN:
            var step:=1 if key==KEY_DOWN else -1
            if hud.log_open:hud.entry=posmod(hud.entry+step,12)
            else:plant_command("crop_"+str(hud.ORDER[posmod(hud.ORDER.find(hud.selected)+step,33)]))

func plant_command(id:String) -> void:
    if id=="favourite":
        hud.favourite(hud.selected)
        hud.hits.clear()
        return
    if id=="forest" or id.begins_with("mix_"):
        hud.log_open=false
        hud.forest_open=true
        if id=="mix_next":hud.design=posmod(hud.design+1,hud.DESIGNS.size())
        elif id=="mix_prev":hud.design=posmod(hud.design-1,hud.DESIGNS.size())
        elif id.begins_with("mix_pick"):
            var layer:=clampi(id.trim_prefix("mix_pick").to_int(),0,2)
            var code:String=hud.DESIGNS[hud.design][layer+1]
            hud.selected=Garden.ids[code]
            hud.forest_open=false
            hud.specimen_view.show_plant(hud.selected)
        hud.hits.clear()
        return
    if id in ["pages","journal","shut"]:hud.forest_open=false
    if id=="study" or hud.study:
        hud.study_command(id)
        return
    if id in ["shut","carry","carry_mulch"]:
        hud.menu=""
        hud.hits.clear()
        hud.specimen_view.show_plant(-1)
        if id!="shut":
            hud.clean=false
            if state.mode==Walk.Mode.FARM and hud.start_stage==Goods.POT_STAGE:
                hud.start_stage=0
            if cam.overhead():
                if cam.kind!=Cam.Kind.PLAN:cam.change(Cam.Kind.PLAN,state)
                hud.brush=Garden.job(hud.selected,hud.start_stage)
                hud.watch_cell=-1
                hud.packet=-1
                hud.layer=2
                hud.toast("Click nearby or surveyed soil   ·   Hold Z here or X for ideal growth")
            else:
                if cam.kind==Cam.Kind.LENS:cam.change(Cam.Kind.WALK,state)
                park_cart(false)
                if state.held:choose(0)
                cam.free_pointer=false
                hud.kit=false
                if state.mode==Walk.Mode.FARM and hud.packet!=hud.selected:hud.start_stage=0
                trimmer.cutting.tool=0
                hud.packet=hud.selected
                hud.brush=0
                hud.toast(Garden.cards[hud.packet].title+"   ·   Hold Z here or X for ideal growth   ·   Click or E to plant")
            hud.no_dig=id=="carry_mulch"
            if hud.no_dig:hud.toast("No-dig   ·   Cardboard and compost around a planting hole")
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

func blocked(p:Vector2,kind:int,planning:bool) -> String:
    if not clock.editable():return "Pause or wait for the timeline"
    var stage:=Garden.initial_stage(hud.brush) if planning else hud.start_stage
    if state.is_pot(kind,stage) and state.pots_free()==0:return "Pots planted or reserved   ·   K for seed"
    if state.garden.sites.size()>=Garden.LIMIT:return "Garden full   ·   Harvest an annual first"
    if not state.garden.has_space(kind,p):return "Already planted   ·   Leave room for roots"
    var id:=V.cell(p)
    var centre:=V.position_of(id)
    if V.paved(centre):return "Flagstones   ·   Find soil beyond the yard"
    if centre.y>26. and absf(centre.y-V.lane(centre.x))<1.55:return "Cart track   ·   Keep the lane clear"
    if state.garden.soil.ivy.has(id):return "Ivy here   ·   Choose another patch"
    if not state.garden.allowed(kind,p) or not state.practicable(id):return "Find clear, open ground"
    if hud.needs_compost(id) and state.compost_left()==0:return "Compost used up   ·   Switch to direct planting"
    if not planning:
        return "" if grove.tool_clear(state.player,p,false) else "Move closer to clear soil"
    if state.reserved(id):return "Seed queued here   ·   Play to watch Nell"
    if not state.known_plot(id,hud.brush):
        return "Try closer to home or survey with G before T" if clock.testing else "Use G to survey this spot first"
    if state.orders.size()>=120:return "Queue full   ·   Let Nell catch up"
    return ""

func seed_selected() -> bool:
    return hud.packet>=0 if cam.kind==Cam.Kind.WALK else cam.kind==Cam.Kind.PLAN and hud.brush>=6 and hud.brush!=Garden.SPREAD

func growing_crop() -> bool:
    if hud.clean or hud.crop_focus<=0 or state.garden.stage(hud.crop_focus)==5:return false
    if cam.overhead():
        if not seed_selected() or not hud.site_valid:return false
        if not state.known_plot(V.cell(state.garden.sites[hud.crop_focus]),hud.brush):return false
    elif cam.kind!=Cam.Kind.WALK or state.held!=0:return false
    var selected:=Garden.species(hud.brush) if cam.overhead() else hud.packet
    return selected<0 or state.garden.kinds[hud.crop_focus]==selected

func preview_hold(key:Key) -> void:
    var planted:=growing_crop()
    if not planted:
        if not hud.site_valid or hud.ghost_kind<0 or not crops.preview.visible:
            hud.toast("Point at a clear patch of ground to preview growth")
            return
        if not hud.can_sow:
            hud.toast(hud.seed_hint)
            return
    dragging=""
    hud.growing=true
    hud.examining=planted
    hud.preview_key=key
    var kind:=hud.ghost_kind
    if planted:
        var g:=state.garden
        var i:=hud.crop_focus
        var site:=g.sites[i]
        kind=g.kinds[i]
        hud.gem=V.point(site,state.water.offset(site)+.1)
        hud.prospect=hud.Prospect.new(state.water,V.cell(site),g.card(i),state.minute,0,g,i)
    else:
        var stage:=Garden.initial_stage(hud.brush) if cam.overhead() else hud.start_stage
        var raised:=Goods.pot_age() if state.is_pot(kind,stage) else 0
        hud.prospect=hud.Prospect.new(state.water,V.cell(hud.aim_point),Garden.cards[kind],state.minute,stage,state.garden,-1,raised,hud.aim_point,hud.no_dig)
    var height:=Garden.cards[kind].height
    hud.inset=planted or cam.overhead() or height>1.38 or height<.52 or not cam.first
    if hud.inset:hud.specimen_view.show_plant(kind)
    hud.growth_time=0.
    hud.tip_left=0.
    growth_frame(0.)

func end_growth() -> void:
    if not hud.growing:return
    hud.growing=false
    hud.preview_key=KEY_NONE
    hud.other_key=KEY_NONE
    hud.prospect=null
    if hud.inset:hud.specimen_view.show_plant(-1)
    hud.inset=false
    if not hud.examining:crops.preview.grow(1.)
    hud.examining=false

func growth_frame(dt:float) -> void:
    hud.growth_time+=dt
    var estimate:=hud.prospect
    var phase:=clampf(estimate.phase_start+(hud.growth_time-.45)/1.12,estimate.phase_start,5.)
    hud.seed_stage=floori(phase) if hud.examining else roundi(phase)
    var ideal:=hud.preview_key==KEY_X
    var vigour:=1. if ideal else estimate.size_at(phase)
    if not ideal and estimate.at_risk(ceili(phase)):
        phase=minf(phase,estimate.last_viable)
    var lean:=.0 if ideal else estimate.lean
    if not hud.examining:crops.preview.grow(phase/5.,vigour,lean)
    if hud.inset:hud.specimen_view.grow(phase/5.,vigour,lean)
    if not ideal and not hud.examining and hud.ghost_kind==Garden.ids["climbing_bean"]:
        crops.preview.coil_at(state.garden,hud.aim_point,phase,vigour)

func tend_by_hand() -> void:
    if not V.Reach.plot(state.player):return
    var g:=state.garden
    var i:=hud.crop_focus
    if i>=0 and hud.packet<0:
        # Annuals disappear and indices shift as soon as harvest succeeds.
        var card:=g.card(i)
        var site:=g.sites[i]
        var name:=Goods.produce(g.kinds[i])
        var count:=g.harvest(i)
        if count>0:
            picking.begin(site,card.id,card.is_tree)
            clock.remember(["pick",i])
            hud.toast("%s   ·   +%d in your basket   ·   K to browse"%[name,count])
            if card.id in ["broad_bean","climbing_bean"]:hud.toast("+%d harvested   ·   Roots left to release up to 10 N over time"%count)
            sound.play("bloom")
            hud.crop_focus=-1
            changed=true
        else:hud.toast(name+"   ·   "+g.status(i,state.water,state.minute)+"   ·   K for details")
        return
    if hud.packet<0 or not clock.editable():return
    var p:=hud.aim_point
    var before:=g.journal
    if not hud.can_sow or blocked(p,hud.packet,false)!="" or not state.grow(hud.packet,p,hud.start_stage,true,hud.no_dig):
        hud.toast(hud.seed_hint if hud.seed_hint!="" else "Leave room for the next seed")
        return
    clock.remember(["plant",hud.packet,p,hud.start_stage,hud.no_dig])
    var pot:=state.is_pot(hud.packet,hud.start_stage)
    if state.mode==Walk.Mode.FARM and (not pot or state.pots_free()==0):hud.start_stage=0
    sound.play("stake")
    changed=true
    hud.toast(Garden.cards[hud.packet].title+" planted   ·   T to watch it grow")
    if pot:
        if state.pots_free()>0:hud.toast("Mabel’s cabbage planted   ·   %d pots left"%state.pots_free())
        else:
            hud.packet=-1
            hud.toast("Last pot planted   ·   T to watch them grow   ·   F2 for Christmas")
    celebrate(before)

func celebrate(before:int) -> void:
    var added:=state.garden.journal & ~before
    for j:int in 5:
        if added&(1<<j):
            sound.play("bloom")
            var reward:="   ·   +1 trial hour   ·   K for the field journal"
            if j==2:reward="   ·   +1 trial hour   ·   Lens 4 shows what’s working"
            hud.toast(Garden.NAMES[j]+reward)
            return
    if added&(1<<11):hud.toast("Nell finished planting   ·   K for the field journal")

func garden_view(p:Vector2,planning:bool,cut:bool) -> void:
    var g:=state.garden
    var planting:=planning and hud.brush>=6 and hud.brush!=Garden.SPREAD
    var kind:=Garden.species(hud.brush) if planting else hud.packet
    var walking:=cam.kind==Cam.Kind.WALK and V.Reach.plot(state.player) and cam.on_field() and hud.context=="" and state.held==0
    var lens:=cam.kind==Cam.Kind.LENS and cam.sample_hit
    var site:=V.position_of(V.cell(p)) if planting else p
    hud.crop_focus=-1
    if walking or lens or planning:
        if kind<0 or not g.has_space(kind,site):
            hud.crop_focus=g.nearest(site,.69 if kind>=0 else .83)
        if walking and kind<0:
            # Let a player stand close to a crop. Use the centre ray for
            # precise work, then a narrow forward strip for upright trees.
            var player:=state.player
            var front:=cam.forward()
            var point:=cam.pick(get_viewport().get_visible_rect().size*.5,state)
            if point.is_finite() and point.distance_to(player)<3.78 and (point-player).dot(front)>.03:
                var exact:=g.nearest(point,.64)
                if exact>=0:hud.crop_focus=exact
            if hud.crop_focus<0:
                var best:=3.6
                for n:int in g.sites.size():
                    var offset:=g.sites[n]-player
                    var ahead:=offset.dot(front)
                    if ahead<=.03 or ahead>best or absf(offset.cross(front))>.45:continue
                    best=ahead
                    hud.crop_focus=n
        if walking and hud.crop_focus>=0:
            var stem:=g.sites[hud.crop_focus]
            var gap:=stem-state.player
            var edge:=stem-gap.normalized()*minf(gap.length(),.78)
            if not grove.tool_clear(state.player,edge,false):hud.crop_focus=-1
    hud.ghost_kind=kind if (walking or planting) and hud.site_valid and not cut else -1
    hud.seed_hint="Point at nearby soil" if not planning else "Point at open soil   ·   0 to pan"
    if hud.ghost_kind>=0:hud.seed_hint=blocked(site,kind,planning)
    hud.can_sow=hud.ghost_kind>=0 and hud.seed_hint==""
    if hud.ghost_kind>=0 and (hud.crop_focus>=0 or (planting and state.reserved(V.cell(site)))):hud.ghost_kind=-1
    if kind>=0 and growing_crop():hud.seed_hint="Already planted   ·   Z   From now   ·   X   Ideal"
    var show:=hud.ghost_kind>=0 and not hud.clean
    grove.meadow_mat.set_shader_parameter("preview_site",site if show else Vector2(-999.,-999.))
    crops.preview.visible=show
    if show:
        var root:=V.point(site,state.water.offset(site)-.008)
        if crops.preview.kind!=kind:crops.preview.select(kind,crops.model(kind))
        crops.preview.place(root,cam.position.distance_to(root),hud.can_sow)
        if kind==Garden.ids["climbing_bean"]:crops.preview.coil_at(g,site,5.,1.)
        hud.gem=crops.preview.seed.global_position
        hud.seed_stage=5
    var roots:=(planning and (planting or hud.layer==2)) or (walking and kind>=0) or (lens and (cam.optic==Cam.Optic.GUILD or (hud.crop_focus>=0 and cam.optic<=1)))
    crops.visible=not cut
    crops.tend(state)
    crops.roots(state,site,hud.ghost_kind,not hud.clean and not cut and roots,hud.can_sow,planning)
