shader_type spatial;
uniform vec4 season;
uniform float rime;
// Roof heights are local to each building. Sheltered furniture stays dry.
instance uniform float shelter_below=-10.;
varying float exposed;
varying vec3 world;

void vertex(){
    vec3 normal=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    exposed=smoothstep(.36,.84,normal.y)*step(shelter_below,VERTEX.y);
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}

void fragment(){
    float fleck=sin(world.x*4.+world.z*6.)*sin(world.z*8.-world.x*3.);
    float powder=smoothstep(.02,.97,season.w*(1.14+fleck*.35));
    float amount=exposed*min(.96,powder+.14*rime);
    ALBEDO=mix(COLOR.rgb,vec3(.81,.88,.95)+.048*fleck,amount);
    ROUGHNESS=.94;
}
