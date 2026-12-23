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
