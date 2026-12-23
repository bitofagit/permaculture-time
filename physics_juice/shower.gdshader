shader_type particles;
uniform vec2 drift;
float seed(vec2 p) {
    vec3 q=fract(vec3(p.xyx)*vec3(.1031,.11369,.13787));
    q+=dot(q,q.yzx+19.19);
    return fract((q.x+q.y)*q.z);
}
void start(){
    vec2 index=vec2(float(NUMBER),float(INDEX));
    vec3 q=vec3(seed(index),seed(index+17.23),seed(index-7.21))-.5;
    TRANSFORM=EMISSION_TRANSFORM;
    TRANSFORM[3].xyz+=q*vec3(38.,6.,38.);
    VELOCITY=vec3(drift.x+q.x,-21.+6.*q.y,drift.y+q.z);
    COLOR=vec4(1.);
}
void process(){
    VELOCITY.y-=8.*DELTA;
}
