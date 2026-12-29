shader_type spatial;
render_mode cull_disabled;

uniform float stress : hint_range(0,1);
varying vec2 p;
varying float shallow;

void vertex(){
    p=VERTEX.xz;
    shallow=COLOR.r;
}
void fragment(){
    // The main channel flows south. The lower arm turns east to Low Beck.
    vec2 reach=p.x < 0. && p.y < -250. ? p.yx : p;
    float time=TIME*1.23;
    float wave=sin(5.*reach.y+time+2.2*sin(reach.x*2.2-time*.42));
    float broken=cos(11.*reach.y+time*1.34+sin(reach.x*4.41+reach.y));
    vec3 gravel=mix(vec3(.033,.239,.275),vec3(.134,.183,.064),stress);
    gravel=mix(gravel,vec3(.17,.433,.397),.86*shallow);
    float glint=smoothstep(1.64,1.98,wave+broken)*(.42+.27*cos(reach.y*1.7));
    ALBEDO=gravel*(1.+wave*.07+broken*.053)+vec3(.4,.57,.49)*glint;
    ROUGHNESS=.47;
    SPECULAR=.15;
}
