shader_type spatial;
#include "res://render_3d/soil_contact.gdshaderinc"
render_mode cull_disabled;
uniform vec4 season; // autumn, winter, spring, settled snow on the farm
uniform float rime;
uniform vec4 growth;
varying vec3 point;
varying float slope;

uniform sampler2D drives : filter_linear, repeat_disable;
uniform sampler2D street_plan : filter_linear, repeat_disable;
uniform sampler2D moor_road : filter_linear, repeat_disable;
uniform float dry_links = 0.;
uniform sampler2D links : filter_linear, repeat_disable;
uniform vec4 recovery;
uniform sampler2D nursing : filter_linear, repeat_disable;
uniform sampler2D wheat : filter_linear, repeat_disable;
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
    VERTEX.y-=.046*rut(VERTEX.xz);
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
    if(x>39.)d=min(d,abs(z-28.62-.95*sin((x-9.)*.19)-10.*smoothstep(41.,98.,x))+.28*max(x-124.,0.));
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
    // Street plan and field ledger are in metres in the same coordinates
    // as the drystone walls. Town setts replace the outer farmland.
    if(z< -252. && z> -514. && x<332. && x> -279.){
        if(x> -138. && x< -42. && z> -470. && z< -350.){
            vec2 uv=(p-vec2(-138.,-470.))/vec2(96.,120.);
            vec3 states=texture(wheat,uv).rgb;
            tint=mix(vec3(.31,.172,.069),vec3(.73,.437,.081),states.r);
            tint=mix(tint,vec3(.135,.31,.049),states.g);
            tint*=.79+.38*fleck+.083*sin(x*5.);
            tint=mix(tint,vec3(.146,.064,.029)*(.86+.28*fleck),states.b);
        }
        float way=400.;
        if(z> -330.)way=min(way,abs(x+81.));
        if(x< -26. && x> -155.)way=min(way,min(abs(z+310.),abs(z+489.)));
        if(z< -314. && z> -490.)way=min(way,min(abs(x+154.),abs(x+28.)));
        if(z> -341. && z< -254.)way=min(way,abs(x+96.));
        if(x< -25. && x> -178.)way=min(way,abs(z+330.));
        if(z< -366. && z> -454. && x> -184. && x<308.)
            way=min(way,texture(drives,(p-vec2(-184.,-454.))/vec2(492.,88.)).r*6.);
        d=min(d,way*.67);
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
    // Off the old reserve walk, one branch goes to Gran and the
    // narrower one continues to the young birches.
    if(x< -301. && x> -336.)d=min(d,abs(z+323.)+.22);
    if(z< -322. && z> -351.)d=min(d,abs(x+335.)+.44);
    if(z< -322. && z> -327.)d=min(d,abs(x+324.)+.16);
    if(x>23. && x<285. && z> -437. && z< -416.){
        float drive=min(abs(x-36.),min(abs(x-73.),abs(x-112.)));
        drive=min(drive,min(abs(x-152.),abs(x-188.)));
        if(z< -417.)d=min(d,drive*.91);
        if(z> -431.)d=min(d,abs(x-270.)*.91);
    }
    d+=.13*sin(x*1.35)+.13*(rough-.5);
  float path=1.-smoothstep(.97,1.67,d+.47*(rough-.5)+.23*(grit-.5));
  float ruts=1.-smoothstep(.077,.29,abs(d-.755)+.105*(fleck-.5));
  float crown=(1.-smoothstep(.12,.58,d))*(.32+.65*smoothstep(6.,12.,abs(p.x)));
  vec3 gravel=mix(vec3(.143,.085,.045),vec3(.454,.303,.157),fleck);
  vec3 track=mix(gravel,base,crown*(.64+.35*rough));
  track=mix(track,vec3(.164,.096,.049)*(.58+.8*grit),ruts*(.58+.37*rough));
  // One texel per outfield parcel. Feather a cut into the existing
  // furrows before applying the winter, mud and path passes.
  if(x> -166. && x<102. && z> -502. && z<70.){
    vec2 sample_pos=(p-vec2(-166.,-502.)+vec2(fleck-.5,rough-.5)*.36)/vec2(268.,572.);
    vec2 care=texture(nursing,sample_pos).rg;
    tint=mix(tint,vec3(.077,.038,.012)*(.7+fleck),smoothstep(.06,.65,care.r)*.84);
    tint=mix(tint,vec3(.093,.29,.049)*(.57+.87*fleck),smoothstep(.08,.67,care.g)*.89);
  }
  tint=mix(tint,track,path);
  // Keep alleys and the old market square walkable right to the door.
  // Dark narrow setts for cart traffic, larger flags for the pavements.
  if(z< -296. && z> -446. && x< -168. && x> -275.){
      // The signed distance to each kerb comes from sim/streets.gd.
      float street=6.*texture(street_plan,(p-vec2(-280.,-450.))/vec2(120.,160.)).r;
      float edge=street;
      // The chapel, school, clock mill and terraces each face a court.
      edge=min(edge,max(abs(x+220.)-39.,abs(z+352.)-9.));
      edge=min(edge,max(abs(x+218.)-40.,abs(z+374.)-5.));
      edge=min(edge,max(abs(x+198.)-14.,abs(z+390.)-7.));
      edge=min(edge,max(abs(x+246.)-14.,abs(z+405.)-3.));
      edge=min(edge,max(abs(x+220.)-36.,abs(z+429.)-3.));
      edge=min(edge,max(abs(x+197.)-6.,abs(z+416.)-4.));
      edge=min(edge,max(abs(x+244.)-9.,abs(z+385.)-3.));
      float way=1.-smoothstep(3.0,3.14,street);
      float flags=1.-smoothstep(4.66,5.05,edge+.18*rough);
      vec2 stones=p*mix(vec2(.92,1.52),vec2(2.12,3.72),way);
      stones.x+=.5*mod(floor(stones.y),2.);
      float joint=smoothstep(.012,.085,min(fract(stones.x),fract(stones.y)));
      float lip=1.-smoothstep(.07,.13,abs(street-3.19));
      vec3 paving=mix(vec3(.304,.251,.192),vec3(.155,.141,.122),way);
      paving*=.43+.23*joint+.13*rough+.32*hash(floor(stones))+.22*fleck;
      tint=mix(tint,paving+vec3(.12,.096,.065)*lip,flags);
      path=max(path,flags);
  }
  // Moor End shares the fell surface, including snow, rain and tread.
  if(x>96. && x<470. && z> -152. && z<64.){
      vec3 cut=texture(links,(p-vec2(64.,-168.)+.44*vec2(rough-.5,fleck-.5))/vec2(416.,256.)).rgb;
      // Moor End waters the short turf. Tall grass outside the sprinklers
      // turns tawny with the local rain deficit. Feather the estate edge.
      float edge_dist=min(min(x-102.,470.-x),min(z+152.,64.-z));
      vec3 straw=vec3(.46,.303,.098)*(.53+.5*fleck+.32*rough);
      tint=mix(tint,straw,dry_links*.92*smoothstep(0.,13.,edge_dist));
      float stripe=smoothstep(-.15,.15,sin(.65*x+.35*z));
      vec3 grass=mix(vec3(.065,.224,.059),vec3(.114,.304,.081),stripe);
      tint=mix(tint,grass*(.73+.43*fleck+.18*broad),cut.r);
      tint=mix(tint,vec3(.207,.41,.109)*(.81+.32*rough),cut.g);
      tint=mix(tint,vec3(.68,.49,.245)*(.65+.65*fleck),cut.b);
  }

    // A continuous rolled lane across both countryside meshes. The
    // gravel shoulder frays away into grass, without a separate decal.
    if(z<43. && z> -365. && x> -184. && x<208.){
        vec3 road=texture(moor_road,(p-vec2(-288.,-464.)+.18*vec2(fleck,rough))/512.).rgb;
        vec3 chip=vec3(.129,.128,.117)*(.7+.57*fleck);
        vec3 verge=mix(vec3(.29,.207,.127),chip,smoothstep(.34,.69,road.r));
        tint=mix(tint,verge,road.r);
        tint=mix(tint,vec3(.35,.28,.156)*(.66+fleck*.72),road.g*.86);
        tint=mix(tint,vec3(.21,.18,.15)*(.66+fleck*.61),road.b);
        path=max(path,max(road.r,road.b));
    }
    tint*=mix(vec3(1.),vec3(1.33,.89,.74),season.x);
    tint*=vec3(1.,1.+.17*season.z,1.);
    tint=mix(tint,vec3(.188,.16,.11)*(.75+fleck*.45),season.y*.42);
    snow=max(winter,clamp(season.w*(1.23-.44*rough)+rime*.24*fleck,0.,1.));
    snow*=mix(.23,1.,smoothstep(.59,.91,slope+.18*crag+.055*drift))*(1.-path*.38);
    vec3 powder=mix(vec3(.59,.72,.85),vec3(.92,.96,1.),broad*.64+fleck*.36);
    float track_depth=rut(p);
    float tread=smoothstep(.043,.295,abs(track_depth)*(1.+(fleck-.5)*.49));
    float bottom=smoothstep(.13,.69,track_depth);
    vec3 clay=mix(vec3(.117,.057,.021),vec3(.34,.173,.072),fleck);
    clay*=1.-.51*rain_film+.36*step(track_depth,0.);
    tint*=1.-.22*rain_film;
    ALBEDO=mix(mix(tint,powder,snow),clay,tread*.94);
    NORMAL=normalize(NORMAL-vec3(dFdx(track_depth),dFdy(track_depth),0.)*1.42);
    ROUGHNESS=mix(.96,.16,bottom*rain_film);
    SPECULAR=.33+.42*bottom*rain_film;
}
