shader_type spatial;
uniform vec2 breeze;
uniform float gusts;
uniform float air_time;
uniform float rime;
uniform vec4 season; // autumn, winter, spring, settled snow
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
instance uniform float exposure=0.;
instance uniform float damage=0.;
varying vec3 local;
void vertex(){
    local=VERTEX;
    // Shared wave fronts move downwind. Deflection rises with distance
    // from the anchored stem. Leaf tips flutter faster than the stem.
    vec2 centre=MODEL_MATRIX[3].xz;
    float phase=air_time*2.37-dot(centre,breeze)*1.15;
    float h=clamp(VERTEX.y,0.,1.3);
    float bend=h*h*(.107+.051*sin(phase)+.032*cos(phase*1.73+centre.x));
    float tip=UV.y*h*.022*gusts*sin(air_time*7.1+phase+VERTEX.z*5.);
    vec2 sway=exposure*(breeze*bend+vec2(breeze.y,-breeze.x)*tip);
    VERTEX.xz+=vec2(dot(normalize(MODEL_MATRIX[0].xyz).xz,sway),dot(normalize(MODEL_MATRIX[2].xyz).xz,sway));
    VERTEX.y-=dot(sway,sway)*.48;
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
    pigment=mix(pigment,vec3(.27,.117,.034),damage*.49);
    float ice=step(.01,exposure)*clamp(.33*rime+.68*season.w,0.,.86);
    ALBEDO=mix(pigment,vec3(.72,.82,.91),ice*smoothstep(.04,.82,local.y));
    SPECULAR=.24;
}
