extends RefCounted
## The same anatomical groups drive the farm, the turntable and the aiming ghost.
const G:=preload("res://sim/garden.gd")
const BEAN_HEIGHT:Array[float]=[0.,.21,.51,.84,.96,1.]
const HEIGHT:Array[float]=[0.,.085,.32,.65,.90,1.]
const WOOD:Array[float]=[0.,.021,.18,.52,1.,1.]

static func scale_at(card:G.Card,phase:float) -> float:
    var curve:=BEAN_HEIGHT if card.id=="broad_bean" else (WOOD if card.labels==G.TREE else HEIGHT)
    var i:=mini(floori(phase),4)
    return maxf(.001,lerpf(curve[i],curve[i+1],phase-i))

## Choose which pieces of the model are visible at a growth stage. The prefixes below
## come from the names of parts in the imported tree. Check these when replacing a
## model.
static func parts(plant:Node3D,phase:float) -> void:
    if plant.has_meta("crown"):
        # Only one woody framework casts shadows. The reproductive spray
        # shares branch positions with the established frame. Harvest removes
        # the crop, without cutting the tree back to a juvenile shape.
        var step:=clampi(floori(phase),1,5)
        if plant.get_meta("crown")==step:return
        plant.set_meta("crown",step)
        var frame:String=["Shoot","Sapling","Young","Established","Established"][step-1]
        for n:Node in plant.get_children():
            var m:=n as MeshInstance3D
            if not m:continue
            m.visible=str(m.name).begins_with(frame) or (step==5 and (str(m.name).begins_with("Display") or str(m.name).begins_with("CrownTips")))
        return
    for child:Node in plant.get_children():
        var piece:=child as Node3D
        if not piece:continue
        var label:=str(piece.name)
        if label.begins_with("Leaf"):
            var middle:=label.begins_with("LeafMiddle")
            var bud:=.259 if middle else .604
            var opening:=smoothstep(1.48,2.04,phase) if middle else smoothstep(2.36,2.98,phase)
            piece.visible=opening>.02
            piece.scale.y=maxf(.01,opening)
            piece.position.y=bud*(1.-opening)
        elif label.begins_with("DisplayPods"):
            piece.visible=phase>=4.
            piece.scale=Vector3.ONE*lerpf(.36,1.,smoothstep(4.,5.,phase))
        elif label.begins_with("Display"):
            piece.visible=phase>=(3. if label.begins_with("DisplayFlowers") else 4.)
