shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never;
void vertex() {
    VERTEX.x += VERTEX.y*VERTEX.y*0.22;
}
void fragment() {
    vec3 n = normalize(NORMAL);
    vec3 light = normalize(vec3(-.4,.68,.62));
    float lambert = dot(n,light)*.5+.5;
    float shine = pow(max(dot(n,normalize(light+VIEW)),0.),36.);
    float edge = pow(1.-max(dot(n,VIEW),0.),2.);
    vec3 gold = mix(vec3(.53,.14,.014),vec3(1.55,.94,.13),lambert);
    ALBEDO = gold + (shine*2.3+edge)*vec3(1.3,1.05,.81);
    ALPHA = 1.;
}
