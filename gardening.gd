# Follow one seed. The plant book lets us choose a kind of plant. hud.packet holds
# that choice (-1 means empty hands). garden_view() previews the site. tend_by_hand()
# handles an actual attempt to sow or pick.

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
    hud.bed_book=false
    hud.bed_hand=-1
    hud.log_open=false
    hud.hits.clear()
    hud.kit=false
    hud.readout=false
    hud.tip_left=0.
    dragging=""
    hud.specimen_view.show_plant(hud.selected)

func plant_key(key:Key) -> void:
    if key==KEY_B and not hud.study:
        plant_command("nursery")
        return
    if hud.bed_book:
        match key:
            KEY_ESCAPE,KEY_K:plant_command("pages")
            KEY_LEFT,KEY_RIGHT:hud.bed_choice=posmod(hud.bed_choice+(-1 if key==KEY_LEFT else 1),16)
            KEY_UP,KEY_DOWN:hud.bed_choice=posmod(hud.bed_choice+(-4 if key==KEY_UP else 4),16)
            KEY_ENTER,KEY_E,KEY_SPACE:plant_command("nursery_take")
        return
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
    if id.begins_with("nursery"):
        if id=="nursery_take":
            if clock.testing or cam.overhead() or state.holding.barrow.pushing:return
            plant_command("shut")
            cam.change(Cam.Kind.WALK,state)
            choose(0)
            hud.clean=false
            hud.bed_hand=hud.bed_choice
            hud.packet=-1
            hud.kit=false
            trimmer.cutting.tool=0
            return
        hud.bed_book=true
        hud.log_open=false
        hud.forest_open=false
        hud.hits.clear()
        hud.specimen_view.show_plant(-1)
        if id.begins_with("nursery_"):hud.bed_choice=clampi(id.trim_prefix("nursery_").to_int(),0,15)
        return
    if hud.bed_book:
        hud.bed_book=false
        hud.specimen_view.show_plant(hud.selected)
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
                if state.held or state.holding.barrow.carried:choose(0)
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

## Return a reason the player can read, or an empty string if this check passes. Check
## the same ground again when planting because conditions can change while the preview
## is open.
func blocked(p:Vector2,kind:int,planning:bool) -> String:
    if not clock.editable():return "Pause or wait for the timeline"
    var stage:=Garden.initial_stage(hud.brush) if planning else hud.start_stage
    if state.is_pot(kind,stage) and state.pots_free()==0:return "Pots planted or reserved   ·   K for seed"
    if state.garden.sites.size()>=Garden.LIMIT:return "Garden full   ·   Harvest an annual first"
    var reason:=state.garden.flora.conflict(p,Garden.cards[kind].is_tree)
    if reason!="":return reason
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

## The two previews answer different questions. Z considers this site. X asks how well
## the plant might do in ideal conditions. Neither should age a real plant.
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

## A crop under the reticle can be harvested with empty hands. With a packet selected,
## try to grow a new plant at the aimed spot instead.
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
            if card.id in ["broad_bean","climbing_bean"]:hud.toast("Roots left in the soil   ·   Watch nitrogen return through the goggles")
            sound.play("bloom")
            hud.crop_focus=-1
            changed=true
        else:hud.toast(name+"   ·   "+g.status(i,state.water,state.minute)+"   ·   K for details")
        return
    if hud.packet<0 or not clock.editable():return
    var p:=hud.aim_point
    var before:=g.journal
    # Godot stops at the first true part of this 'or'. state.grow() changes the farm,
    # so it belongs last, after the two checks that can say no.
    if not hud.can_sow or blocked(p,hud.packet,false)!="" or not state.grow(hud.packet,p,hud.start_stage,true,hud.no_dig):
        hud.toast(hud.seed_hint if hud.seed_hint!="" else "Leave room for the next seed")
        return
    # This line only runs after success. sim/events.gd reads these values in order to
    # repeat the planting if we rewind and play again.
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
            var reward:="   ·   More time to experiment   ·   K for the journal"
            if j==2:reward="   ·   Lens 4 shows what’s working"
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
        var root:=V.point(site,state.water.offset(site)+g.flora.lift(site,state.minute)-.008)
        if crops.preview.kind!=kind:crops.preview.select(kind,crops.model(kind))
        crops.preview.place(root,cam.position.distance_to(root),hud.can_sow)
        if kind==Garden.ids["climbing_bean"]:crops.preview.coil_at(g,site,5.,1.)
        hud.gem=crops.preview.seed.global_position
        hud.seed_stage=5
    var roots:=(planning and (planting or hud.layer==2)) or (walking and kind>=0) or (lens and (cam.optic==Cam.Optic.GUILD or (hud.crop_focus>=0 and cam.optic<=1)))
    crops.visible=not cut
    crops.tend(state,clock.sprouts)
    crops.roots(state,site,hud.ghost_kind,not hud.clean and not cut and roots,hud.can_sow,planning)

var bedding:=preload("res://render_3d/flower_beds.gd").new()

func analyse_plant()->void:
    var clue:=Walk.Lots.aim(state.player,-cam.global_basis.z)
    if clue>=0 and not clock.testing:
        if not state.lots.known(clue):
            state.lots.mark(clue)
            sound.play("bloom")
            changed=true
        hud.toast(Walk.Lots.INSCRIPTIONS[clue-Walk.Lots.BOOK]+"    /    "+state.lots.lead())
        return
    if cam.animal_kind>=0 and cam.sample_hit and not clock.testing:
        hud.scan_down=true
        if hud.scan_tick(hud.WAIT):
            sound.play("bloom")
            changed=true
        hud.scan_down=false
        return
    var read:=hud.reader
    if read.key<0:
        hud.toast("Aim at a plant until the green corners appear")
        return
    read.recorded=true
    if read.species>=4:state.garden.flora.found|=1<<(read.species-4)
    # Keep existing soil observations. Each lens has its own notebook
    # slot, so a water reading never displaces a nitrogen reading.
    var slot:=cam.optic*V.COUNT+V.cell(read.point)
    if not state.holding.scans.has(slot) and state.holding.scans.size()<512:
        state.holding.scans[slot]=(Walk.stamp(state.minute)+"   /   "+read.heading+"   ·   "+read.live+"   ·   "+read.observation).left(300)
        hud.announce_scan(slot,read.heading)
    elif state.holding.scans.has(slot) and str(state.holding.scans[slot]).contains("   /   "+read.heading+"   ·   "):
        hud.announce_scan(slot,read.heading)
    elif state.holding.scans.size()>=512:hud.toast("Lens notebook full   ·   512 entries")
    changed=true
    sound.play("bloom")

func nursery_problem(p:Vector2,k:int)->String:
    if maxf(absf(p.x),absf(p.y))>35.5:return "Choose soil inside the garden"
    if p.distance_to(state.player)<(1.76 if k<4 and k!=1 else .72):return "Aim a little further away"
    var f:=state.garden.flora
    if not grove.tool_clear(state.player,p,false):return "Move closer on this side of the wall"
    var note:=f.space(p,k)
    if note!="":return note
    var radius:=f.RADIUS[k] if k<4 else .19
    for i:int in 13:
        var q:=p+Vector2.RIGHT.rotated(i*TAU/12.)*(radius if i else 0.)
        if not state.practicable(V.cell(q)) or V.Banks.rise(q)>.0 or not grove.clear_position(q) or grove.Steps.at(q):
            return "Find clear soil away from paths and walls"
        if k<4 and absf(V.point(q).y-V.point(p).y)>.42:return "Look for a flatter patch"
    if state.garden.nearest(p,radius+.16)>=0:return "Leave the existing plant room"
    for q:Vector2 in f.WILD:
        if p.distance_to(q)<radius+.16:return "Leave room for the wildflowers"
    return ""

func update_bed_preview()->void:
    var k:=hud.bed_hand
    if k<0 or hud.menu!="" or cam.kind!=Cam.Kind.WALK or clock.testing:
        bedding.ghost.hide()
        return
    var spot:=cam.pick(get_viewport().get_visible_rect().size*.5,state)
    var dir:=cam.forward()
    var p:=state.player+dir*2.65
    if spot.is_finite() and (spot-state.player).dot(dir)>.05:p=state.player+(spot-state.player).limit_length(3.8)
    var f:=state.garden.flora
    if k>=4:
        for row:Array in f.rows:
            var at:Vector2=row[0]
            if row[1]==1 and p.distance_to(at)<.72:p=at
    hud.bed_centre=p
    hud.bed_problem=nursery_problem(p,k)
    bedding.preview(k,p,f.lift(p,state.minute),hud.bed_problem=="")

func place_nursery()->void:
    if clock.testing or cam.kind!=Cam.Kind.WALK or hud.bed_hand<0:return
    update_bed_preview()
    if hud.bed_problem!="":return
    state.garden.flora.rows.append([hud.bed_centre,hud.bed_hand,state.minute])
    hud.toast(hud.Flowers.NAMES[hud.bed_hand]+"   ·   "+("K   Choose a crop or flower" if hud.bed_hand<4 else "Watch for flowers in season"))
    hud.bed_hand=-1
    bedding.ghost.hide()
    changed=true
    sound.play("bloom")
