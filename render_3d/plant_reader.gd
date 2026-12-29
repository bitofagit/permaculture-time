extends RefCounted
## Aim at the plant itself. Project the stem and crown into the sight
## instead of asking which soil square the ray would hit behind it.
const Steps:=preload("res://sim/footholds.gd")
const W:=preload("res://sim/walk.gd")
const G:=preload("res://sim/garden.gd")
const V:=G.V
const F:=G.Flora
const C:=preload("res://render_3d/crops.gd")
const Beds:=preload("res://render_3d/flower_beds.gd")
const Camera:=preload("res://render_3d/field_camera.gd")
var parts:Array[GeometryInstance3D]=[]
var glow:=StandardMaterial3D.new()
var weight:=INF
var chosen:Node3D
var key:=-1
var point:=Vector2.ZERO
var box:=Rect2()
var reveal:=0.
var species:=-1
var heading:=""
var observation:=""
var live:=""
var advice:=""
var timer:=0.
var recorded:=false

func _init()->void:
    glow.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    glow.cull_mode=BaseMaterial3D.CULL_DISABLED

func clear()->void:
    for mesh:GeometryInstance3D in parts:
        if is_instance_valid(mesh) and mesh.material_overlay==glow:mesh.material_overlay=null
    parts.clear()

func mark(node:Node)->void:
    if node is GeometryInstance3D:
        var draw:=node as GeometryInstance3D
        if not draw.material_overlay:
            draw.material_overlay=glow
            parts.append(draw)
    for child:Node in node.get_children():mark(child)

func consider(cam:Camera,p:Vector3,h:float,r:float,id:int,mesh:Node3D)->void:
    var middle:=p+Vector3.UP*(h*.5)
    var local:=cam.to_local(middle)
    var distance:=-local.z
    if distance<.27 or distance>minf(52.,13.+cam.mag*6.):return
    if absf(local.x)>r+distance*.018 or absf(local.y)>h*.56+distance*.018:return
    var screen:=cam.get_viewport().get_visible_rect().size
    var units:=screen.y/(2.*tan(deg_to_rad(cam.fov*.5))*distance)
    var a:=cam.unproject_position(p)
    var b:=cam.unproject_position(p+Vector3.UP*h)
    var gap:=screen*.5-Geometry2D.get_closest_point_to_segment(screen*.5,a,b)
    var radius:=clampf(units*r,14.,screen.y*.21)
    if gap.length()>radius+9.:return
    var score:=gap.length()/(radius+9.)+distance*.015
    if score>=weight:return
    # A hill or the house must hide the plants behind it.
    var count:=clampi(ceili(distance/.19),5,160)
    for i:int in range(1,count):
        var sample:=cam.position.lerp(middle,float(i)/count)
        var q:=Vector2(sample.x,sample.z)
        if V.height(q.x,q.y)>sample.y+.05 or V.inside(q) or V.shed(q):return
        var obstacle:=Steps.at(q,sample.y)
        if obstacle and Steps.height_at(q,obstacle)>sample.y:return
    key=id
    weight=score
    point=Vector2(p.x,p.z)
    chosen=mesh
    var size:=Vector2(radius*2.+20.,clampf(a.distance_to(b)+28.,46.,screen.y*.48))
    box=Rect2((a+b)*.5-size*.5,size)

func update(cam:Camera,w:W,c:C,beds:Beds,active:bool,dt:float)->void:
    var last:=key
    var prev:=chosen
    key=-1
    chosen=null
    weight=INF
    timer+=dt
    if active:
        var g:=w.garden
        for i:int in g.sites.size():
            var pos:=g.sites[i]
            var top:=g.card(i).height
            var mesh:Node3D
            var wide:=.54
            if i>0:
                if i>c.models.size():continue
                mesh=c.models[i-1]
                if not mesh or not mesh.visible:continue
                top=maxf(.13,mesh.scale.y)
                wide=clampf(top*.34,.14,g.card(i).radius+.24)
                consider(cam,mesh.position,top,wide,i,mesh)
            else:consider(cam,V.point(pos),minf(top,4.),wide,i,null)
        for i:int in beds.copies.size():
            var k:int=i+4 if i<F.WILD.size() else g.flora.rows[i-F.WILD.size()][1]
            if k<4:continue
            var mesh:=beds.copies[i]
            consider(cam,mesh.position,F.HEIGHT[k-4]*mesh.scale.y,.23,1000+i,mesh)
        consider(cam,V.point(V.MINT),.59,.29,3000,null)
        consider(cam,V.point(V.NETTLE),.92,.31,3001,null)
    if last!=key or prev!=chosen:
        recorded=false
        reveal=0.
        clear()
        if chosen:mark(chosen)
    if key<0:return
    reveal=move_toward(reveal,1.,dt*5.)
    glow.albedo_color=Color(.55,1.,.65,.24+.068*sin(timer*4.))
    if key>=1000 and key<3000:
        var i:=key-1000
        species=i+4 if i<F.WILD.size() else g_kind(w,i)
        heading=F.NAMES[species]
        live="Wild patch" if i<F.WILD.size() else "Garden plug"
        live+="   ·   "+("In flower" if F.flowers(species,w.minute) and chosen.scale.y>.79 else "In leaf")
        observation=F.LATIN[species-4]+"\nFlower window   ·   "+F.window(species)
        advice=F.NOTES[species]
    else:
        species=-1
        var g:=w.garden
        var card:=g.card(key) if key<1000 else G.cards[G.ids["water_mint" if key==3000 else "nettle"]]
        heading=card.title
        live=G.STRATA[card.band]+"   ·   "+("Perennial" if card.perennial else "Annual")
        observation="Standing patch   ·   Modelled habitat"
        advice=card.observe
        if key<1000:
            live=card.labels[g.stage(key)]+"   ·   "+str(g.progress(key))+"%    /    "+G.STRATA[card.band]
            observation=g.status(key,w.water,w.minute)
            var cell:=V.cell(point)
            if cam.optic==Camera.Optic.NITROGEN:observation=g.soil.reading(cell)
            if cam.optic==Camera.Optic.WATER:observation="Soil water    %.1f mm"%(w.water.absorbed[cell]*.001)
            match cam.optic:
                Camera.Optic.CLOSE:
                    observation="Model size   ·   %.2f m tall"%chosen.scale.y if chosen else "Established tree"
                Camera.Optic.SOIL:
                    observation=g.soil.limit_note(cell,card.id)
                    advice="Look for a change in the root zone after spreading compost. The nutrient scores are game estimates."
                Camera.Optic.CONTOURS:
                    observation="Ground level   %.2f m"%V.height(point.x,point.y)
                    advice="Follow the slope below this plant. Where would water collect after the next downpour?"
                Camera.Optic.WATER:
                    var condition:=g.condition(key,w.water)
                    if condition==G.DRY:advice="The roots are short of water. Compare a mulched patch with this one after a dry week."
                    if condition==G.WET:advice="Water is standing here. Compare an elevated bed on the same slope after rain."
                Camera.Optic.GUILD:
                    var mix:=g.profile(card,point,key,false)
                    observation=g.benefit(key)
                    if observation=="":observation="Root competition" if mix.crowded else "Room for roots"
                    advice=mix.verdict()
                    if mix.crowded and mix.partner!="":advice+=" Nearby roots   ·   "+mix.partner
                Camera.Optic.LIGHT:
                    var shade:=g.profile(card,point,key,false).shaded
                    observation=("Under a crown" if shade else w.water.patch.light(cell))+"   ·   "+w.water.patch.breeze(cell)
                    if shade and card.id in G.OPEN_SUN:advice="Try a second plant at the sunny edge. Compare the two growth stages on the same date."
                Camera.Optic.LIFE:
                    observation="Wildlife effect in game   %+d%%"%g.wildlife(key)
                    if g.flora.in_flower(point,w.minute):advice="A nearby plug is flowering. Watch for flower visitors while this crop blooms."
                    else:advice="No flowering plugs within 2.5 m. Check the Beds page for flowers that overlap this crop’s flowering season."
            if g.flora.bed(point)>=0:observation+="   ·   "+F.NAMES[g.flora.rows[g.flora.bed(point)][1]]

func g_kind(w:W,i:int)->int:return w.garden.flora.rows[i-F.WILD.size()][1]
