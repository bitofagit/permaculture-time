extends RefCounted
## Attach to the actual buildings so a cutaway hides their lights too.
var lamps:Array[OmniLight3D]=[]
var iron:=StandardMaterial3D.new()
var glass:=StandardMaterial3D.new()
var windows:=StandardMaterial3D.new()
var level:=-1.

func setup(gate:Node3D,house:Node3D,shed:Node3D) -> void:
    iron.albedo_color=Color("584539")
    iron.metallic=.55
    iron.roughness=.42
    glass.albedo_color=Color("efbd78")
    glass.emission_enabled=true
    glass.emission=Color("ffb45a")
    windows.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    windows.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    windows.emission_enabled=true
    windows.emission=Color("ffb14f")
    for side:int in [-1,1]:
        lantern(gate,Vector3(1.91*side,1.34,.33))
        lantern(shed,Vector3(2.13*side,2.27,1.82))
        for z:int in [-1,1]:
            var pane:=QuadMesh.new()
            pane.size=Vector2(1.29,1.39)
            var window:=piece(house,Vector3(2.48*side,1.68,z*2.91),pane,windows)
            if z<0:window.rotation.y=PI
            spill(house,Vector3(2.48*side,1.53,z*3.54))
    lantern(house,Vector3(-1.07,2.,3.26))
    sync(0.)

func piece(root:Node3D,at:Vector3,shape:PrimitiveMesh,finish:Material) -> MeshInstance3D:
    var mesh:=MeshInstance3D.new()
    mesh.mesh=shape
    mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    mesh.material_override=finish
    mesh.position=at
    root.add_child(mesh)
    return mesh

func lantern(root:Node3D,at:Vector3) -> void:
    var hook:=BoxMesh.new()
    hook.size=Vector3(.039,.043,.25)
    piece(root,at+Vector3(0,.271,-.094),hook,iron)
    var stem:=BoxMesh.new()
    stem.size=Vector3(.036,.13,.036)
    piece(root,at+Vector3(0,.218,0),stem,iron)
    for i:int in 3:
        var shade:=CylinderMesh.new()
        shade.radial_segments=8
        shade.height=[.22,.103,.054][i]
        shade.top_radius=[.086,.037,.125][i]
        shade.bottom_radius=[.093,.143,.074][i]
        var lift:float=[0.,.157,-.13][i]
        piece(root,at+Vector3.UP*lift,shade,glass if i==0 else iron)
    var band:=BoxMesh.new()
    band.size=Vector3(.014,.23,.014)
    for x:int in [-1,1]:
        for z:int in [-1,1]:piece(root,at+Vector3(.067*x,0.,.067*z),band,iron)
    spill(root,at+Vector3(0,-.08,.24))

func spill(root:Node3D,at:Vector3) -> void:
    var lamp:=OmniLight3D.new()
    lamp.light_color=Color("ffac53")
    lamp.omni_range=4.65
    lamp.omni_attenuation=1.18
    lamp.position=at
    root.add_child(lamp)
    lamps.append(lamp)

func sync(amount:float) -> void:
    if amount==level:return
    level=amount
    glass.emission_energy_multiplier=4.8*amount
    windows.albedo_color=Color(1.,.66,.31,.87*amount)
    windows.emission_energy_multiplier=1.5*amount
    for lamp:OmniLight3D in lamps:
        lamp.visible=amount>.001
        lamp.light_energy=2.25*amount
