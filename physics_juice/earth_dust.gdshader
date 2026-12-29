shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
void vertex(){
    float radius=length(MODEL_MATRIX[0].xyz);
    MODELVIEW_MATRIX=mat4(vec4(radius,0.,0.,0.),vec4(0.,radius,0.,0.),vec4(0.,0.,radius,0.),VIEW_MATRIX*MODEL_MATRIX[3]);
}
void fragment(){
    vec2 uv=UV*2.-1.;
    float a=dot(uv,uv)+.084*sin(uv.x*14.)*sin(uv.y*11.);
    ALBEDO=COLOR.rgb;
    ALPHA=COLOR.a*(1.-smoothstep(.04,1.,a));
}
