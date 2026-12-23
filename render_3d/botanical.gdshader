shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
varying vec3 local;
void vertex(){
    local = VERTEX;
}
void fragment(){
    vec3 pigment=COLOR.rgb;
    // Fine variations stay fixed on the plant as the viewer turns it.
    float speckle=sin(local.x*492.+sin(local.z*417.))*sin(local.z*398.+local.y*630.);
    pigment*=1.+.036*speckle;
    if(UV.y>.025){
        float x=abs(UV.x*2.-1.);
        float t=(UV.y-.05)/.90;
        float feather=clamp(fwidth(x),.006,.10);
        float midrib=1.-smoothstep(.008,.024+feather,x);
        float curve=t*7.5-x*1.18+sin(3.*x)*.154;
        float dist=abs(fract(curve)-.5);
        float rib=(1.-smoothstep(.012,.032+feather,dist))*(1.-x*x);
        float fine=.042*sin(103.*curve)*(1.-smoothstep(.01,.06,feather));
        pigment*=.87+.18*t+.14*x+fine;
        pigment=mix(pigment,vec3(.54,.65,.25),.34*midrib*(1.-t*.68)+.13*rib);
        BACKLIGHT=pigment*.36;
        ROUGHNESS=.71;
    }else{
        // Retain the cream folds of petals in hard sunlight.
        pigment*=1.-.32*smoothstep(.54,.94,min(pigment.r,pigment.g));
        ROUGHNESS=.63;
    }
    ALBEDO=pigment;
    SPECULAR=.24;
}
