shader_type canvas_item;
render_mode unshaded;
uniform sampler2D picture : hint_screen_texture, repeat_disable, filter_linear;
uniform float amount;
uniform float spool;

// A sweeping tracking seam and displaced red/blue edges. Keep the
// central steering reference readable. The HUD draws above this pass.
void fragment(){
    vec2 p=SCREEN_UV-.5;
    float rim=smoothstep(.04,.52,dot(p,p)*1.5);
    float seam=fract(.95*SCREEN_UV.y-spool*2.);
    float sweep=1.-smoothstep(.0,.047,abs(seam-.44));
    float hiss=fract(sin(floor(FRAGCOORD.y*.36)*13.9+floor(spool*39.))*437.31);
    vec2 offset=amount*vec2((hiss-.5)*(.0017+.018*sweep)+.008*sweep,0.);
    vec2 uv=.5+p*(1.-.065*amount*rim)+offset;
    vec2 shift=amount*(vec2(.0011,0.)+.009*rim*p);
    vec3 rgb=vec3(texture(picture,uv+shift).r,texture(picture,uv).g,texture(picture,uv-shift).b);
    float luma=dot(rgb,vec3(.22,.68,.10));
    vec3 silver=mix(vec3(.025,.112,.18),vec3(1.,.967,.772),luma);
    rgb=mix(rgb,silver,.63*amount);
    rgb+=amount*(vec3(.04,.23,.25)*sweep+.022*cos(FRAGCOORD.y*2.35+spool*6.)+.034*(hiss-.5));
    COLOR=vec4(rgb*(1.-amount*.29*rim),1.);
}
