shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float turn;
void vertex() {
    // Reconstruct the nozzle angle when this droplet left the head.
    // Older droplets trail behind the moving jet, then fall into the turf.
    float t = fract(turn * .92 + INSTANCE_CUSTOM.x);
    float spread = INSTANCE_CUSTOM.y - .5;
    float angle = (turn - t/.92) * 1.59 + INSTANCE_CUSTOM.w * TAU + spread * .19;
    float reach = (5.6 + 2.5 * INSTANCE_CUSTOM.z) * t;
    vec3 p = vec3(cos(angle)*reach, (6.2 + spread*2.5)*t*(1.-t), sin(angle)*reach);
    vec3 eye = (MODELVIEW_MATRIX * vec4(p,1.)).xyz;
    POSITION = PROJECTION_MATRIX * vec4(eye + VERTEX * (.61 + t), 1.);
}
void fragment() {
    ALBEDO = vec3(.59,.86,1.);
    ALPHA = .76 * (1. - smoothstep(.15,.5,length(UV-.5)));
}
