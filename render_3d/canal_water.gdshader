shader_type spatial;
render_mode cull_disabled;
uniform float seconds=0.;
varying vec2 world;
void vertex(){
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
    float band=sin(world.y*4.6+world.x*1.7+seconds*1.23+sin(world.x*3.3-seconds));
    float crosswind=sin(world.x*4.35-world.y*.93+1.31*seconds+band*.52);
    float glint=pow(max(0.,band*crosswind),6.);
    float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
    ALBEDO=mix(vec3(.035,.153,.151),vec3(.15,.335,.36),.22+.24*crosswind+.51*rim)+vec3(.13,.165,.15)*glint;
    ROUGHNESS=.24+.1*band;
    SPECULAR=.72;
    NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(.042*band,0.,.058*crosswind));
}
