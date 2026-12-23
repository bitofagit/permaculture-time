shader_type spatial;
render_mode cull_disabled;

uniform vec3 boots;
uniform vec3 observer;
uniform float opening;
uniform bool orchard = false;
uniform bool harvested = false;
uniform bool trace_roots = false;
varying vec3 world;

void vertex() {
    // Lift the low branches while keeping the trunk base and perch fixed.
    if (orchard) {
        VERTEX.y += 1.05*smoothstep(.16,1.48,VERTEX.y)*(1.-smoothstep(1.52,4.66,VERTEX.y));
    }
    world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    if (orchard) {
        bool fruit = COLOR.r > .37 && COLOR.r > COLOR.g*2.;
        if (fruit && harvested) discard;
        if (trace_roots && (COLOR.g > COLOR.r || fruit)) discard;
    }
    // Part the leaves along the climber's sightline.
    vec3 a = boots + vec3(0.0, 0.98, 0.0);
    vec3 line = observer - a;
    float t = clamp(dot(world-a, line) / max(0.01, dot(line,line)), 0.0, 1.0);
    vec3 gap = world - (a + line*t);
    gap.y *= 0.70;
    if (length(gap) < opening * (1.05 + 0.45*t)) discard;
    ALBEDO = COLOR.rgb;
    ROUGHNESS = 0.88;
}
