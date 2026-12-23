shader_type spatial;
render_mode cull_disabled;
uniform vec2 breeze;
uniform float gusts;
uniform float air_time;
void vertex(){
    // Measure below the same slack rope used in tools/market.py.
    float d = VERTEX.x / 6.91;
    float loose = smoothstep(.04,.41,2.67+.70*d*d-VERTEX.y);
    float flutter = .10*sin(3.1*VERTEX.x+air_time*5.9)*min(gusts,1.);
    vec2 shift = loose*(.19*breeze+vec2(flutter,.7*flutter));
    VERTEX.xz += shift;
    VERTEX.y += dot(shift,shift);
}
void fragment(){
    ALBEDO = COLOR.rgb;
    EMISSION = COLOR.rgb*.17;
    ROUGHNESS = .96;
}
