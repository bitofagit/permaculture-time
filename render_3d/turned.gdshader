shader_type spatial;
render_mode cull_disabled;
varying vec2 site;
float grain(vec2 p){
    vec2 i=floor(p),a=fract(p);
    a=a*a*(3.-2.*a);
    vec4 k=vec4(dot(i,vec2(1.,157.)))+vec4(0.,1.,157.,158.);
    vec4 n=fract(k*.1031);
    n*=n+33.33;
    n=fract(n*(n+n));
    return mix(mix(n.x,n.y,a.x),mix(n.z,n.w,a.x),a.y);
}
void vertex(){site=VERTEX.xz;}
void fragment(){
    float a=grain(site*63.);
    float b=grain(site*367.);
    float c=grain(site*810.);
    float clod=.41*a+.33*b+.26*c;
    ALBEDO=COLOR.rgb*(.32+clod*1.23)+vec3(.069,.038,.012)*smoothstep(.77,.90,b);
    NORMAL=normalize(NORMAL+vec3(dFdx(clod),dFdy(clod),0.)*.91);
    ROUGHNESS=.93-.32*clod;
}
