class_name FellWeather
extends Node3D
var sun:=DirectionalLight3D.new()
var moon:=DirectionalLight3D.new()
var dusk:=0.
var overcast:=0.
var sky_mat:=ShaderMaterial.new()
var environment:=Environment.new()
var drops:=GPUParticles3D.new()
var quality:=true
const Climate:=preload("res://sim/climate.gd")
var flakes:=GPUParticles3D.new()
var surfaces:Array[ShaderMaterial]=[]
var cover:=0.
var breeze:=Vector2.ZERO
var gust:=0.
var frost:=0.
var mist:=0.
var tints:=Vector4.ZERO
var snowing:=0.

func snowfall() -> void:
    var mat:=ShaderMaterial.new()
    mat.shader=preload("res://physics_juice/flakes.gdshader")
    flakes.process_material=mat
    var crystal:=QuadMesh.new()
    crystal.size=Vector2(.045,.045)
    var dust:=ShaderMaterial.new()
    dust.shader=preload("res://physics_juice/snowflake.gdshader")
    crystal.material=dust
    flakes.draw_pass_1=crystal
    flakes.lifetime=9.
    flakes.preprocess=5.
    flakes.amount=4700
    flakes.emitting=false
    flakes.visibility_aabb=AABB(Vector3(-39,-29,-39),Vector3(78,49,78))
    add_child(flakes)

func seasons(air:Climate.Air,snow:int,elapsed:float,dt:float,held:bool) -> void:
    # Change foliage even on a fast sweep. Hold the fast-changing weather
    # to avoid strobing, fading out any old snow when we pass into summer.
    if not held:
        cover=smoothstep(0.,10500.,float(snow))
        frost=1.-smoothstep(-2.,1.,air.temp)
        mist=air.mist
        snowing=1.-smoothstep(0.,1.5,air.temp)
        var blend:=1.-exp(-dt*2.6) if dt>0. else 1.
        breeze=breeze.lerp(air.wind/32.,blend)
        gust=lerpf(gust,air.gust/38.,blend)
    var snow_scale:=smoothstep(0.,.28,air.winter) if held else 1.
    tints=Vector4(air.autumn,air.winter,air.spring,cover*snow_scale)
    for material:ShaderMaterial in surfaces:
        if not material.shader:continue
        material.set_shader_parameter("breeze",breeze)
        material.set_shader_parameter("gusts",gust)
        material.set_shader_parameter("air_time",elapsed)
        material.set_shader_parameter("rime",frost*snow_scale)
        material.set_shader_parameter("growth",air.growth)
        material.set_shader_parameter("season",tints)
    (flakes.process_material as ShaderMaterial).set_shader_parameter("drift",breeze*2.4)
    (drops.process_material as ShaderMaterial).set_shader_parameter("drift",breeze*5.)
    sky_mat.set_shader_parameter("drift",breeze*snappedf(fmod(elapsed,7200.),.2)*.004)

func setup() -> void:
    add_child(sun)
    sun.rotation_degrees=Vector3(-36,-33,0)
    sun.light_color=Color("ffe5b6")
    sun.light_energy=1.26
    sun.shadow_enabled=true
    sun.directional_shadow_max_distance=85
    sun.shadow_bias=.045
    sun.shadow_normal_bias=1.5
    add_child(moon)
    moon.light_color=Color("94c6ff")
    moon.directional_shadow_max_distance=68
    moon.shadow_bias=.05
    moon.shadow_normal_bias=1.5
    moon.shadow_blur=1.6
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
    snowfall()
    build_mist()

## Change the cost of drawing the valley. A graphics option can turn down shadows and
## glow while the weather in sim/climate.gd keeps following the same rules.
func set_quality(high:bool) -> void:
    quality=high
    environment.ssao_enabled=high
    environment.glow_enabled=high
    get_viewport().msaa_3d=Viewport.MSAA_2X if high else Viewport.MSAA_DISABLED
    fit_scene()
    sun.directional_shadow_max_distance=85 if high else 48
    moon.directional_shadow_max_distance=68 if high else 38

# Retina full screen can otherwise quadruple the pixel count. Scale only
# the world, preserving native HUD, mouse coordinates and text. Restore the
# full viewport on an explicit Full or Ultra selection.
func fit_scene()->void:
    var factor:=1. if quality else .76
    if not quality and OS.has_feature("mac_lite"):
        var pixels:=get_window().size
        if pixels.x>0 and pixels.y>0:
            factor=clampf(sqrt(1024000./float(pixels.x*pixels.y)),.25,.76)
    get_viewport().scaling_3d_scale=factor

func sync(rain:float,cloud:float,focus:Vector3,aerial:float) -> void:
    var drift:=Vector3(breeze.x,0.,breeze.y)
    drops.global_position=focus+Vector3.UP*13.-drift*3.
    drops.amount_ratio=rain*(1.-snowing)*(1.-aerial)
    drops.emitting=drops.amount_ratio>.01
    flakes.global_position=focus+Vector3.UP*7.-drift*9.
    flakes.amount_ratio=sqrt(rain)*snowing*(1.-aerial)
    flakes.emitting=flakes.amount_ratio>.01
    sky_mat.set_shader_parameter("storm",snappedf(cloud,.05))
    overcast=cloud
    # Crisp winter air reveals the snowline between showers.
    var haze:=(.0035+cloud*.009)*(1.-.52*tints.y)
    environment.fog_density=(haze+mist*.031+snowing*rain*.012)*(1.-.91*aerial)

func daylight(direction:Vector3) -> void:
    var amount:=smoothstep(-.185,.16,direction.y)
    var warm:=smoothstep(.01,.48,direction.y)
    var blush:=(1.-smoothstep(.03,.35,absf(direction.y)))*(1.-overcast)
    dusk=1.-smoothstep(-.15,.055,direction.y)
    # A low southern arc keeps the full moon above the fell as seen from the gate.
    var lunar:=Vector3(-direction.x,-direction.y*.5,direction.y*.93).normalized()
    sky_mat.set_shader_parameter("daylight",amount)
    sky_mat.set_shader_parameter("direction",direction)
    sky_mat.set_shader_parameter("lunar",lunar)
    sun.look_at(sun.global_position-direction,Vector3.UP)
    sun.light_color=Color("ff9957").lerp(Color("ffeac5"),warm)
    sun.light_energy=lerpf(1.26,.42,overcast)*smoothstep(-.03,.18,direction.y)
    sun.visible=sun.light_energy>0.
    moon.look_at(moon.global_position-lunar,Vector3.UP)
    moon.light_energy=lerpf(.71,.23,overcast)*smoothstep(.0,.18,lunar.y)
    moon.visible=moon.light_energy>0.
    moon.shadow_enabled=moon.visible
    var sky_tint:=Color("d2e1f5").lerp(Color("b4cde4"),overcast)
    environment.ambient_light_color=Color("799de2").lerp(sky_tint,amount)
    environment.ambient_light_energy=lerpf(.56,.49,amount)
    var haze:=Color("b5d1dc").lerp(Color("a1b5bf"),overcast)
    environment.fog_light_color=Color("405986").lerp(haze,amount).lerp(Color("f5a877"),blush*.64)

# Light retains the cheap depth haze. Full and Ultra integrate sunlight
# through shadowed air. Keep the froxel grid small and let ordinary fog
# take over beyond the last shadow cascade.
var cinema:=false
var volume_mat:=ShaderMaterial.new()
var softness:=0.
var bank_clock:=0.
var volume_size:=-1
var previous_eye:=Vector3.INF

func build_mist()->void:
    if DisplayServer.get_name()=="headless" or RenderingServer.get_current_rendering_method()!="forward_plus":return
    volume_mat.shader=preload("res://physics_juice/ground_haze.gdshader")
    bank(Vector3(1,8.2,12.),Vector3(72.,13.,57.))
    bank(Vector3(-74.,.3,-135.),Vector3(156.,8.,216.))
    bank(Vector3(-98.,.1,-326.),Vector3(168.,8.,182.))
    environment.volumetric_fog_sky_affect=.05
    environment.volumetric_fog_gi_inject=0.
    environment.volumetric_fog_ambient_inject=.16
    environment.volumetric_fog_albedo=Color("f0f4ff")
    environment.volumetric_fog_detail_spread=1.68
    environment.volumetric_fog_anisotropy=.64
    moon.light_volumetric_fog_energy=.41
    environment.volumetric_fog_temporal_reprojection_enabled=true

func bank(point:Vector3,extent:Vector3)->void:
    var volume:=FogVolume.new()
    volume.material=volume_mat
    volume.size=extent
    volume.position=point
    add_child(volume)

func shafts(dir:Vector3,eye:Vector3,aerial:float,shelter:bool,scrub:bool,dt:float)->void:
    if not volume_mat.shader:return
    var target:=0 if not quality else (86 if cinema else 54)
    if volume_size!=target:
        volume_size=target
        if target:RenderingServer.environment_set_volumetric_fog_volume_size(target,80 if cinema else 48)
    var allowed:=target>0 and aerial<.82 and not shelter
    if environment.volumetric_fog_enabled!=allowed:environment.volumetric_fog_enabled=allowed
    if not allowed:
        previous_eye=Vector3.INF
        return
    var low_sun:=smoothstep(-.05,.095,dir.y)*(1.-smoothstep(.18,.56,dir.y))
    var beams:=low_sun*(1.-overcast*.81)
    var moist:=clampf(mist+.52*overcast,0.,1.)
    var light:=1.-smoothstep(.12,.82,aerial)
    var target_density:=(.00125+.0037*beams+.0052*moist)*light
    var skip:=scrub or not previous_eye.is_finite() or eye.distance_squared_to(previous_eye)>4.
    softness=target_density if skip else lerpf(softness,target_density,1.-exp(-dt*3.8))
    environment.volumetric_fog_density=softness
    environment.volumetric_fog_length=78. if cinema else 53.
    environment.volumetric_fog_temporal_reprojection_amount=.0 if skip else (.64 if eye.distance_squared_to(previous_eye)>.014 else .88)
    previous_eye=eye
    sun.light_volumetric_fog_energy=1.06+beams*2.34
    environment.fog_density*=.64
    bank_clock+=dt
    volume_mat.set_shader_parameter("water_air",(.00062+moist*.009+beams*.005)*light)
    volume_mat.set_shader_parameter("drift",breeze*fmod(bank_clock*.27,300.))
