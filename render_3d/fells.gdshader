shader_type spatial;
render_mode cull_disabled;
uniform vec4 season; // autumn, winter, spring, settled snow on the farm
uniform float rime;
uniform vec4 growth;
varying vec3 point;
varying float slope;

uniform vec4 recovery;
float hash(vec2 p){
  vec3 q=fract(vec3(p.xyx)*vec3(.1031,.11369,.13787));
  q+=dot(q,q.yzx+19.19);
  return fract((q.x+q.y)*q.z);
}
float noise(vec2 p){
  vec2 a=floor(p),b=fract(p); b=b*b*(3.-2.*b);
  return mix(mix(hash(a),hash(a+vec2(1,0)),b.x),mix(hash(a+vec2(0,1)),hash(a+vec2(1)),b.x),b.y);
}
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
    vec2 p=point.xz;
    float x=p.x;
    float z=p.y;
    float rough=noise(p*2.7);
    float broad=noise(p*.14+.7*rough);
    float grit=noise(p*24.);
    float fleck=noise(p*8.)*.28+grit*.22+rough*.50;
    vec3 base=mix(vec3(.094,.198,.042),vec3(.37,.47,.087),broad);
    base=mix(base,vec3(.16,.244,.095),smoothstep(.50,.94,noise(p*.31)));
    float variation=noise(p*.029+vec2(.18,.7));
    vec3 tint=mix(base, COLOR.rgb*(.84+.32*rough),.54*smoothstep(40.,66.,reach));
    tint*=.83+.34*variation;
    // A broken gritstone scarp rather than green turf on steep banks.
    tint=mix(tint,vec3(.16,.128,.093)*(.65+fleck),1.-smoothstep(.45,.76,slope+.14*rough));
    float d=5000.;
    if(x< -39. && x> -106.)d=abs(z-mix(28.26,28.,smoothstep(40.,50.,-x))-3.*sin(max(-x-73.,0.)*.12));
    if(x>39.)d=min(d,abs(z-28.62-.95*sin((x-9.)*.19)-10.*smoothstep(41.,98.,x))+.21*max(x-89.,0.));
    if(z>12. && z<28.)d=min(d,abs(x+106.+3.*(1.-smoothstep(12.,22.,z))));
    d=min(d,length((p-vec2(-109.,12.))*vec2(.61,1.))-.25);
    if(z> -254. && z<29.)d=min(d,abs(x-mix(-81.,-45.,smoothstep(-70.,-27.,z))));
    if(z<=-39. && z>=-87.)d=min(d,abs(x-mix(-5.,-15.1,smoothstep(-65.,-40.,z))));
    if(x> -82. && x<74.)d=min(d,abs(z+64.)+.2*max(x-64.,0.));
    if(z< -248. && x< -81. && x> -163.)d=min(d,abs(z+254.));
    if(z< -253. && z>=-275.)d=min(d,abs(x+161.));
    if(z< -274. && x< -160. && x>=-196.)d=min(d,abs(z+275.-(x+161.)*19./35.));
    if(z< -64. && z>=-84.)d=min(d,abs(x-60.));
    if(x< -1. && x> -162.)d=min(d,abs(z+159.));
    // Three different scales of variation break up the ploughed edge.
    // Keep the centre of each parcel free for the actual six-peg course.
    vec2 q=p+vec2(81.,159.);
    if(abs(q.x)<82. && abs(q.y)<90.){
        vec2 a=abs(q)-vec2(40.,43.);
        float crop=q.y<0.?(q.x<0.?recovery.x:recovery.y):(q.x<0.?recovery.z:recovery.w);
        float rumple=sin(.137*z+.068*x)+.69*cos(.173*x+.113*z)+.89*(broad-.5)+.4*rough;
        vec2 corner=abs(a)-vec2(29.,33.);
        float lip=length(max(corner,vec2(0.)))+min(max(corner.x,corner.y),0.)-5.7+rumple;
        float fill=1.-smoothstep(-1.,.85,lip);
        float across=q.x<0.?x+.57*sin(z*.084):z+.44*sin(.108*x);
        if(q.y>0.)across=.94*x+.21*z+.61*sin(.072*z);
        float furrow=sin(3.59*across+.17*rough)*exp(-2.*fwidth(across));
        float clods=.79+.28*fleck+.24*(variation-.5)+.145*furrow;
        vec3 loam=vec3(.292,.133,.065)*clods;
        vec3 herbs=mix(vec3(.117,.22,.047),vec3(.31,.39,.08),broad);
        if(q.x>0.)herbs*=vec3(.78,1.,1.13);
        float regrowth=smoothstep(.06,1.,crop+.46*(variation-.5)+.14*(rough-.5));
        tint=mix(tint,mix(loam,herbs,regrowth),fill);
    }
    // Footpaths continue over the dale and up to the village square.
    vec2 fell=p+vec2(304.,350.);
    // A packhorse route out of town towards the reserve crossing.
    if(fell.x>18. && fell.x<108.){
        float path_z=56.*smoothstep(18.,108.,fell.x)+6.*sin((fell.x-18.)*.0698);
        path_z-=6.5*smoothstep(88.,99.,fell.x)*(1.-smoothstep(101.,108.,fell.x));
        d=min(d,abs(fell.y-path_z)+.32);
    }
    float trail=-smoothstep(-28.,36.,-fell.y)*31.+2.7*sin(fell.y*.104);
    d=min(d,abs(fell.x-trail)+.43);
    d=min(d,max(0.,length(fell-vec2(108.,56.))-8.6));
    d+=.13*sin(x*1.35)+.13*(rough-.5);
  float path=1.-smoothstep(.97,1.67,d+.47*(rough-.5)+.23*(grit-.5));
  float ruts=1.-smoothstep(.077,.29,abs(d-.755)+.105*(fleck-.5));
  float crown=(1.-smoothstep(.12,.58,d))*(.32+.65*smoothstep(6.,12.,abs(p.x)));
  vec3 gravel=mix(vec3(.143,.085,.045),vec3(.454,.303,.157),fleck);
  vec3 track=mix(gravel,base,crown*(.64+.35*rough));
  track=mix(track,vec3(.164,.096,.049)*(.58+.8*grit),ruts*(.58+.37*rough));
  tint=mix(tint,track,path);

    tint*=mix(vec3(1.),vec3(1.33,.89,.74),season.x);
    tint*=vec3(1.,1.+.17*season.z,1.);
    tint=mix(tint,vec3(.188,.16,.11)*(.75+fleck*.45),season.y*.42);
    snow=max(winter,clamp(season.w*(1.23-.44*rough)+rime*.24*fleck,0.,1.));
    snow*=mix(.23,1.,smoothstep(.59,.91,slope+.18*crag+.055*drift))*(1.-path*.38);
    vec3 powder=mix(vec3(.59,.72,.85),vec3(.92,.96,1.),broad*.64+fleck*.36);
    ALBEDO=mix(tint,powder,snow);
    ROUGHNESS=1.;
}
