shader_type particles;
uniform vec2 drift;
float hash(float n){return fract(sin(n*45.378)*43758.543);}
void start(){
    float i=float(NUMBER);
    vec3 r=vec3(hash(i),hash(i+83.),hash(i+273.));
    TRANSFORM=EMISSION_TRANSFORM;
    TRANSFORM[3].xyz+=(r-.5)*vec3(32.,7.,32.);
    VELOCITY.y=-1.18-r.y*.88;
    CUSTOM.x=r.x*6.283;
    CUSTOM.y=.8+r.z*.4;
    COLOR=vec4(1.);
}
void process(){
    CUSTOM.x+=DELTA*2.1;
    VELOCITY.xz=drift*CUSTOM.y+.43*vec2(sin(CUSTOM.x),cos(1.5*CUSTOM.x));
}
