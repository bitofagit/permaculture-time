shader_type spatial;
#include "res://render_3d/wind.gdshaderinc"
uniform vec2 breeze;
uniform float gusts;
uniform float air_time;
uniform float rime;
uniform vec4 season; // autumn, winter, spring, settled snow
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
instance uniform float exposure=0.;
instance uniform float damage=0.;
instance uniform vec4 crown_origin=vec4(0.);
instance uniform vec4 habit=vec4(0.,0.,0.,1.); // light gap, moisture stress, flexibility
varying vec3 local;
// Imagine moving the corners of a paper leaf before colouring it. This
// function runs on the graphics chip for each corner. Use the plant's
// position in the world so separate leaves feel the same gust.
void vertex(){
    vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    vec3 axes=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
    axes=max(axes,vec3(.0001));
    bool planted=crown_origin.w>.0001;
    float size=planted ? crown_origin.w : axes.y;
    vec3 root=planted ? crown_origin.xyz : MODEL_MATRIX[3].xyz;
    local=(world-root)/size;
    float h=clamp(local.y,0.,1.27);
    float wave=front(root.xz,breeze,air_time,gusts);
    // All submeshes share the same flex curve. Fine ripples start
    // partway up the blade, leaving petioles and pod joints attached.
    float tip=smoothstep(.07,.95,UV.y);
    float flick=sin(air_time*7.1+local.z*7.+local.x*8.+root.x);
    float bend=exposure*habit.w;
    // h is height above the root relative to plant size. Squaring it
    // gives a point halfway up only a quarter of the tip's sway.
    vec2 sway=h*h*(habit.xy+breeze*.139*wave*bend);
    sway+=vec2(-breeze.y,breeze.x)*bend*tip*.028*flick*gusts;
    float droop=tip*(.088*habit.z+.047*damage+.015*bend*gusts*flick);
    vec3 displacement=vec3(sway.x,-dot(sway,sway)*.43-droop,sway.y)*size;
    // Inverse of the orthogonal rotated/scaled pivot, including pieces
    // still unfolding at a much smaller scale than the parent.
    VERTEX+=(displacement*mat3(MODEL_MATRIX))/(axes*axes);
}
void fragment(){
    if(!FRONT_FACING) NORMAL=-NORMAL;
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
        float fine=.045*sin(103.*curve)*(1.-smoothstep(.005,.028,fwidth(curve)));
        pigment*=.87+.18*t+.14*x+fine;
        pigment=mix(pigment,vec3(.54,.65,.25),.34*midrib*(1.-t*.68)+.13*rib);
        pigment=mix(pigment,pigment*vec3(1.19,.94,.74),habit.z);
        BACKLIGHT=pigment*.46;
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
