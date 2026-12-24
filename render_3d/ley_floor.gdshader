shader_type spatial;
render_mode cull_disabled;
varying vec2 pasture;
uniform vec3 sward = vec3(.84,.67,.95);
uniform float snow = 0.0;
uniform float opening = 0.0;
uniform vec3 mud;
float hash21(vec2 p) {
    vec3 a = fract(p.xyx*vec3(.1031,.1030,.0973));
    a += dot(a,a.yzx+33.33);
    return fract((a.x+a.y)*a.z);
}
float fleck(vec2 p) {
    vec2 i=floor(p),u=fract(p);
    u=u*u*(3.0-2.0*u);
    return mix(mix(hash21(i),hash21(i+vec2(1.,0.)),u.x),mix(hash21(i+vec2(0.,1.)),hash21(i+1.),u.x),u.y);
}
void vertex(){
    pasture=VERTEX.xz;
}
void fragment(){
    vec2 p=pasture;
    float grain=fleck(p*15.);
    float mottled=fleck(p*.46)+.44*fleck(p*2.9)+.19*grain;
    float field=1.-smoothstep(-4.15,-3.65,p.y);
    float x=clamp(round(p.x/7.7),-1.,1.);
    int k=int(x+1.);
    float height=mix(.77,sward[k],field);
    float wet=mud[k]*field;
    float track=distance(p,vec2(x*7.7,-3.85)*1.);
    float rub=min(track*.78,length(vec2((p.x-opening)*.62,p.y-.65)));
    float dirt=1.-smoothstep(.38,1.43,rub+.72*(mottled-.76));
    vec3 sage=mix(vec3(.175,.215,.060),vec3(.337,.392,.087),smoothstep(.26,1.42,mottled));
    vec3 green=mix(vec3(.046,.13,.043),vec3(.193,.316,.068),smoothstep(.24,1.3,mottled));
    vec3 meadow=mix(sage,green,smoothstep(.52,1.,height+.075*sin(p.x*.8+p.y*.61)));
    meadow=mix(vec3(.345,.228,.12),meadow,smoothstep(-.1,.56,height));
    meadow=mix(meadow,vec3(.09,.173,.105),wet*.43);
    float shade=smoothstep(9.3,14.5,abs(p.x)) + smoothstep(7.,11.,abs(p.y));
    meadow=mix(meadow,vec3(.74,.77,.70),snow*smoothstep(.3,1.26,mottled));
    vec3 soil=mix(meadow,vec3(.33,.201,.098),dirt*.9);
    ALBEDO=soil*(.91+.21*grain)*(1.-.31*min(1.,shade));
    ROUGHNESS=.96;
}
