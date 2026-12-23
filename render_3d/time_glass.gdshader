shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
uniform bool future = false;

void fragment() {
    vec2 r = SCREEN_UV * 2.0 - 1.0;
    float edge = smoothstep(0.26,1.45,dot(r,r));
    float strength = future ? 1.0 : 0.26;
    // A soft prismatic double image, vanishing towards the planting point.
    float wave = sin(r.y * 17.0 + TIME * 1.6 + r.x * 3.0);
    vec2 offset = vec2(wave,cos(r.x*11.0-TIME*1.2))*0.0014*edge*strength;
    vec2 uv = SCREEN_UV + offset;
    vec2 separation = (0.0007 + edge * 0.005) * strength * r;
    vec3 base = texture(scene,uv).rgb;
    vec3 echo = texture(scene,uv+separation).rgb;
    vec3 split = vec3(echo.r,base.g,texture(scene,uv-separation).b);
    vec3 col = mix(base,split,0.52);
    float grey = dot(col,vec3(.22,.68,.10));
    vec3 mist = mix(vec3(.06,.13,.22),vec3(.78,1.0,.97),grey);
    col = mix(col,mist,(.34+.25*edge)*strength);
    col += max(vec3(0.),echo-base)*vec3(.12,.42,.45)*strength;
    col += edge * mix(vec3(.035,.15,.14),vec3(.16,.10,.24),r.x*.5+.5) * strength;
    COLOR=vec4(col,1.);
}
