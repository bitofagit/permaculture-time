shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
void fragment(){
    float r=length(UV-vec2(.5))*2.;
    float near_camera=smoothstep(.38,2.25,-VERTEX.z);
    ALBEDO=vec3(.91,.97,1.);
    ALPHA=.91*near_camera*(1.-smoothstep(.22,1.,r));
}
void vertex(){
    MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
