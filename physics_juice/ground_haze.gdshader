shader_type fog;
// Thin banks of wet air break the uniform veil below the canopy. World
// coordinates keep the banks attached to the valley as the player moves.
uniform float water_air=0.;
uniform vec2 drift=vec2(0.);
void fog(){
    vec2 q=WORLD_POSITION.xz+drift;
    vec3 edge=abs(UVW*2.-1.);
    float roll=.62+.18*sin(q.x*.134+q.y*.28)+.14*cos(q.y*.19-q.x*.07)+.06*sin(q.x*.73);
    float rim=max(edge.x,edge.z);
    float bank=(1.-smoothstep(.51,1.,rim))*(1.-smoothstep(.08,.96,edge.y));
    DENSITY=water_air*bank*roll;
    ALBEDO=vec3(.89,.945,1.);
}
