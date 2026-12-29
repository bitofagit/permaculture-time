/* The two ground shaders and the meadow use one moving 48 m window.
   The nearest-filtered age texture has one sample per eight metres.
   Neutral is exactly 128/255, even with no marks in view. */
uniform sampler2D tread_map: filter_linear, repeat_disable;
uniform sampler2D tread_age: filter_nearest, repeat_disable;
uniform vec2 tread_origin=vec2(9999.);
uniform float rain_film=0.;
float rut(vec2 where) {
    vec2 uv=(where-tread_origin)/48.;
    float rim=max(abs(uv.x-.5),abs(uv.y-.5));
    if(rim>=.499)return 0.;
    float off=(textureLod(tread_map,uv,0.).r-128./255.)*2.;
    return off*textureLod(tread_age,uv,0.).r*(1.-smoothstep(.381,.496,rim));
}
