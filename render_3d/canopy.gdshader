shader_type spatial;
render_mode cull_disabled;

uniform vec3 boots;
uniform vec3 observer;
uniform float opening;
varying vec3 world;

void vertex() {
    world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    // Only part the leaves along the sightline of the active climber.
    vec3 a = boots + vec3(0.0, 0.98, 0.0);
    vec3 line = observer - a;
    float t = clamp(dot(world-a, line) / max(0.01, dot(line,line)), 0.0, 1.0);
    vec3 gap = world - (a + line*t);
    gap.y *= 0.70;
    if (length(gap) < opening * (1.05 + 0.45*t)) discard;
    ALBEDO = COLOR.rgb;
    ROUGHNESS = 0.88;
}
