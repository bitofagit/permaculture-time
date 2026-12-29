shader_type spatial;
render_mode cull_disabled;
// Body coordinates are in metres. A compression wave travels down each
// tube. A second, slower bend moves its ends, leaving the middle anchored.
uniform float elapsed;
varying float hue;
varying float belly;
void vertex(){
    float u=UV.x;
    float phase=INSTANCE_CUSTOM.r*6.2831853;
    float t=elapsed*(1.6+INSTANCE_CUSTOM.b*1.3)+phase;
    float pulse=6.2831853*u-t*1.64;
    float turn=sin(t*.47+phase)*.74+phase;
    float arch=8.4*u+turn;
    float bend=.0105*sin(arch)+.009*sin(t+u*4.)*(u*u+.07);
    float slope=.70*cos(arch)+.30*cos(t+u*4.)*u*u;
    float side=VERTEX.z;
    VERTEX.x+=.0029*sin(pulse)-side*slope;
    VERTEX.z=bend+side*(1.-.105*cos(pulse));
    VERTEX.y*=1.-.105*cos(pulse);
    NORMAL=normalize(vec3(NORMAL.x-NORMAL.z*slope,NORMAL.y,NORMAL.z));
    hue=INSTANCE_CUSTOM.g;
    belly=NORMAL.y;
}
void fragment(){
    float u=UV.x;
    float saddle=smoothstep(.655,.683,u)*(1.-smoothstep(.774,.798,u));
    float rib=.5+.5*cos(6.2831853*u*44.);
    vec3 rose=mix(vec3(.19,.038,.023),vec3(.51,.154,.101),hue);
    rose=mix(rose,vec3(.57,.25,.142),saddle*.84);
    rose*=.71+.29*pow(rib,.56)+.07*sin(u*19.);
    rose*=.57+.48*smoothstep(-.71,.28,belly);
    ALBEDO=rose;
    ROUGHNESS=.29+.10*rib;
    SPECULAR=.55;
}
