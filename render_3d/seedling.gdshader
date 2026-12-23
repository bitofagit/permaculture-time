shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never;
uniform float growth : hint_range(0.,1.) = 1.;
uniform bool bloom = false;
uniform bool blocked = false;
varying float height;

void vertex() {
    height=clamp(VERTEX.y,0.,1.);
    // Unfold lower leaves first. Upper shoots stay folded along the stem.
    float opening=smoothstep(.0,.68,growth-height*.25);
    float elongation=growth*(1.18-.18*growth);
    VERTEX.xz*=mix(.10,1.,opening);
    VERTEX.y*=elongation*(.75+.25*opening);
}
void fragment() {
    vec3 n = normalize(NORMAL);
    float rim = pow(1.-max(0.,dot(n,VIEW)),2.);
    float sun = .52+.48*dot(n,normalize(vec3(-.45,.84,.30)));
    float reveal = bloom ? smoothstep(.66,.85,growth) : smoothstep(-.02,.13,growth-height*.12);
    vec3 leaf = mix(vec3(.025,.35,.26),vec3(.44,1.,.63),sun);
    vec3 colour = mix(leaf,COLOR.rgb,.34);
    if (bloom) colour=mix(COLOR.rgb,vec3(1.25,.98,.55),.48);
    if (blocked) colour=vec3(1.,.23,.13);
    ALBEDO = colour+vec3(.44,.68,.64)*rim;
    ALPHA = reveal*(blocked ? .23 : (bloom ? .70 : .39+.24*rim));
}
