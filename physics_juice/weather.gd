class_name FellWeather
extends Node3D
var sun:=DirectionalLight3D.new()
var sky_mat:=ShaderMaterial.new()
var environment:=Environment.new()
var drops:=GPUParticles3D.new()
var quality:=true

func setup() -> void:
    add_child(sun)
    sun.rotation_degrees=Vector3(-36,-33,0)
    sun.light_color=Color("ffe5b6")
    sun.light_energy=1.26
    sun.shadow_enabled=true
    sun.directional_shadow_max_distance=85
    sun.shadow_bias=.045
    sun.shadow_normal_bias=1.5
    var world:=WorldEnvironment.new()
    add_child(world)
    world.environment=environment
    sky_mat.shader=preload("res://render_3d/sky.gdshader")
    var sky:=Sky.new()
    sky.sky_material=sky_mat
    sky.radiance_size=Sky.RADIANCE_SIZE_64
    sky.process_mode=Sky.PROCESS_MODE_INCREMENTAL
    environment.sky=sky
    environment.background_mode=Environment.BG_SKY
    environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color=Color("d2e1f5")
    environment.ambient_light_energy=.46
    environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC
    environment.tonemap_white=3.8
    environment.tonemap_exposure=1.0
    environment.fog_enabled=true
    environment.fog_light_color=Color("b5d1dc")
    environment.fog_density=.0035
    environment.fog_sky_affect=.08
    environment.fog_sun_scatter=.04
    environment.ssao_enabled=true
    environment.ssao_radius=1.0
    environment.ssao_intensity=1.45
    environment.glow_enabled=true
    environment.glow_intensity=.46
    environment.glow_hdr_threshold=1.68
    environment.adjustment_enabled=true
    environment.adjustment_contrast=1.08
    environment.adjustment_saturation=1.16
    var mat:=ShaderMaterial.new()
    mat.shader=preload("res://physics_juice/shower.gdshader")
    var lines:=QuadMesh.new()
    lines.size=Vector2(.024,.52)
    var streak:=StandardMaterial3D.new()
    streak.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
    streak.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    streak.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
    streak.albedo_color=Color(.79,.91,1.,.57)
    lines.material=streak
    drops.process_material=mat
    drops.draw_pass_1=lines
    drops.lifetime=1.15
    drops.amount=5800
    drops.emitting=false
    drops.visibility_aabb=AABB(Vector3(-34,-36,-34),Vector3(68,47,68))
    add_child(drops)

func set_quality(high:bool) -> void:
    quality=high
    environment.ssao_enabled=high
    environment.glow_enabled=high
    get_viewport().msaa_3d=Viewport.MSAA_2X if high else Viewport.MSAA_DISABLED
    get_viewport().scaling_3d_scale=1. if high else .76
    sun.directional_shadow_max_distance=85 if high else 48

func sync(rain:float,cloud:float,focus:Vector3,aerial:float) -> void:
    drops.global_position=focus+Vector3(-1.5,13,-3)
    drops.amount_ratio=rain*(1.-aerial)
    drops.emitting=rain>.02 and aerial<.97
    sky_mat.set_shader_parameter("storm",snappedf(cloud,.05))
    sun.light_energy=lerpf(1.26,.42,cloud)
    environment.fog_light_color=Color("b5d1dc").lerp(Color("a1b5bf"),cloud)
    environment.fog_density=(.0035+cloud*.009)*(1.-.91*aerial)
    environment.ambient_light_color=Color("d2e1f5").lerp(Color("b4cde4"),cloud)

func daylight(direction:Vector3) -> void:
    var amount:=smoothstep(-.14,.13,direction.y)
    var warm:=smoothstep(.04,.56,direction.y)
    sky_mat.set_shader_parameter("daylight",amount)
    sky_mat.set_shader_parameter("direction",direction)
    sun.look_at(sun.global_position-direction,Vector3.UP)
    sun.light_color=Color("ff994e").lerp(Color("ffe8bf"),warm)
    sun.light_energy*=smoothstep(-.05,.22,direction.y)
    environment.ambient_light_energy=lerpf(.19,.49,amount)
    environment.ambient_light_color=Color("738fcb").lerp(environment.ambient_light_color,amount)
    environment.fog_light_color=Color("172446").lerp(environment.fog_light_color,amount)
