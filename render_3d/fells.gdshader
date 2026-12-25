shader_type spatial;
render_mode cull_disabled;
uniform vec4 season; // autumn, winter, spring, settled snow on the farm
uniform float rime;
uniform vec4 growth;
varying vec3 point;
varying float slope;

void vertex(){
    point=VERTEX;
    slope=abs(NORMAL.y);
}

void fragment(){
    // Meet the field at its actual snow cover. Away from it, let a ragged
    // winter snowline follow elevation, with darker outcrops on steep faces.
    float reach=max(abs(point.x),abs(point.z));
    float drift=sin(point.x*.19+point.z*.12)*2.7+cos(point.z*.48-point.x*.26)*1.5;
    drift+=sin(point.x*1.25+point.z*.63)*.64;
    float line=mix(53.,10.,season.y)-rime*2.;
    float crag=sin(point.x*.46+point.z*.62+drift*.9)*cos(point.z*.91+point.y*2.85);
    float cap=smoothstep(line-5.,line+4.,point.y+drift+crag*2.8);
    float winter=cap*smoothstep(.015,.48,season.y)*smoothstep(43.,72.,reach);
    float snow=max(season.w,winter);
    vec3 tint=COLOR.rgb;
    if(UV.x>.5){
        // Snow collects on the upper tiers of evergreen boughs.
        snow*=smoothstep(.25,.76,UV.y+drift*.045+crag*.082)*.90;
        tint*=1.+.15*season.z;
    }else{
        // Twin gravel ruts continue the hill shader without painting a
        // rectangular grid into the verges. Keep the bends in Reach.track.
        float x=point.x;
        float z=point.z;
        float d=(x<0. && x> -111.)?abs(z-28.):999.;
        if(z> -73. && z<29.) d=min(d,abs(x-mix(-81.,-45.,smoothstep(-70.,-27.,z))));
        if(z<=-39. && z>=-87.)d=min(d,abs(x-mix(-5.,-15.1,smoothstep(-65.,-40.,z))));
        if(x> -86. && x<74.)d=min(d,abs(z+64.));
        if(z< -248. && x< -81. && x> -163.)d=min(d,abs(z+254.));
        if(z< -253. && z>=-275.)d=min(d,abs(x+161.));
        if(z< -274. && x< -160.)d=min(d,abs(z+275.-(x+161.)*19./35.));
        if(z< -64. && z>=-84.)d=min(d,abs(x-60.));
        float dust=fract(sin(dot(floor(point.xz*11.),vec2(17.19,38.41)))*43758.54);
        float rut=1.-smoothstep(.1,.34,abs(d-.79)+dust*.09);
        vec3 dirt=mix(vec3(.42,.268,.132),vec3(.177,.096,.046),rut*.72);
        dirt*=.81+.23*dust+.12*crag;
        tint=mix(tint,dirt,(1.-smoothstep(1.42,2.11,d+.18*crag+.17*dust))*(.88+.12*rut));
        tint*=mix(vec3(1.),vec3(1.41,.83,.72),season.x);
        tint*=vec3(1.,1.+.16*season.z,1.);
        tint=mix(tint,vec3(.18,.145,.102),.54*season.y);
        snow*=mix(.23,1.,smoothstep(.59,.91,slope+.18*crag+.055*drift));
        tint*=1.+.09*crag;
    }
    vec3 powder=mix(vec3(.59,.71,.83),vec3(.88,.93,.98),clamp(.51+drift*.09,0.,1.));
    ALBEDO=mix(tint,powder,snow);
    if(UV.x<.5) ALBEDO*=1.-UV.y*(.16+.39*growth.x);
    ROUGHNESS=1.;
}
