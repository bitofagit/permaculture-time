shader_type spatial;
uniform vec2 breeze;
uniform float gusts;
uniform float air_time;
uniform float rime;
uniform vec4 season; // autumn, winter, spring, settled snow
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
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float crown=smoothstep(1.2,6.,VERTEX.y);
    vec2 sway=breeze*crown*(.105+.073*sin(air_time*1.8-dot(world.xz,breeze)+world.y*.68));
    VERTEX.xz+=vec2(dot(normalize(MODEL_MATRIX[0].xyz).xz,sway),dot(normalize(MODEL_MATRIX[2].xyz).xz,sway));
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
    vec3 tree=COLOR.rgb;
    if(tree.g>tree.r){
        float shift=.5+.5*sin(world.x*1.4+world.y*.8+world.z*.65);
        vec3 ochre=mix(vec3(.51,.108,.025),vec3(.91,.49,.062),shift);
        tree=mix(tree,ochre,season.x*.88);
        tree=mix(tree,vec3(.16,.18,.125),season.y*.76);
        tree+=season.z*vec3(.037,.095,.016);
        tree=mix(tree,vec3(.78,.87,.95),min(.94,season.w*(.43+.52*shift)+rime*.12));
    }
    ALBEDO=tree;
    ROUGHNESS = 0.88;
}
