shader_type spatial;
#include "res://render_3d/soil_contact.gdshaderinc"
uniform vec2 breeze;
uniform float gusts;
uniform float air_time;
uniform float rime;
uniform vec4 season; // autumn, winter, spring, settled snow
render_mode cull_back;
uniform float farm_time;
uniform sampler2D field: filter_linear, repeat_disable;

uniform float lens;
uniform sampler2D tracks: filter_linear, repeat_disable;
uniform sampler2D parcels: filter_linear, repeat_disable;
uniform int layer;
uniform vec2 cut;

varying vec3 wp;
varying float land;
varying float clay;
varying vec2 grid;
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

  clay=COLOR.r;
  grid=(VERTEX.xz+40.5)/81.;
  VERTEX.y+=textureLod(parcels,grid,0.).g;

  VERTEX.y-=.061*rut(VERTEX.xz);
  land=VERTEX.y;
  wp=VERTEX;
}
void fragment(){
  vec2 p=wp.xz;
  vec4 layers=texture(field,grid);
  vec4 edit=texture(parcels,grid);
  float surveyed=smoothstep(.0,.28,edit.r);
  if(layer==3 && lens>.5 && max(abs(wp.x-cut.x),abs(wp.z-cut.y))<6.99)discard;
  float wet=layers.g;
  float sheet=layers.r;
  float flow=layers.b;
  float rough=noise(p*2.7);
  float broad=noise(p*.14+.7*rough);
  float grit=noise(p*24.);
  float fleck=noise(p*8.)*.28+grit*.22+rough*.50;
  float wetness=smoothstep(.025,.68,wet);
  float soil=smoothstep(.36,.95,clay+(fleck-.48)*.62);
  vec3 base=mix(vec3(.094,.198,.042),vec3(.37,.47,.087),broad);
  base=mix(base,vec3(.16,.244,.095),smoothstep(.50,.94,noise(p*.31)));
  vec3 dirt=mix(vec3(.24,.102,.048),vec3(.58,.334,.155),rough*.31+.65*broad);
  vec3 col=mix(base,dirt,soil);
  // Same centre as Valley.lane. Cart wheels polish two narrow tracks.
  // The lane and the cart share the same centre line. A tufted crown
  // survives between worn wheel tracks outside the stone loading yard.
  float bend=.13*sin(p.x*1.35)+.13*(rough-.5);
  float centre=28.62+.95*sin(max(abs(p.x)-9.,0.)*.19);
  if(p.x< -25.)centre=mix(30.,centre,smoothstep(-28.,-25.,p.x)+smoothstep(36.,40.,-p.x));
  float lane=abs(p.y-centre+bend);
  float path=1.-smoothstep(.97,1.67,lane+.47*(rough-.5)+.23*(grit-.5));
  float ruts=1.-smoothstep(.077,.29,abs(lane-.755)+.105*(fleck-.5));
  float crown=(1.-smoothstep(.12,.58,lane))*(.32+.65*smoothstep(6.,12.,abs(p.x)));
  vec3 gravel=mix(vec3(.143,.085,.045),vec3(.454,.303,.157),fleck);
  vec3 track=mix(gravel,base,crown*(.64+.35*rough));
  track=mix(track,vec3(.164,.096,.049)*(.58+.8*grit),ruts*(.58+.37*rough));
  col=mix(col,track,path);
  // Valley.paved in metres. Staggered sandstone with a worn border course.
  vec2 bay=abs(p-vec2(0.,30.4))-vec2(9.15,6.55);
  vec2 stoop=abs(p-vec2(-12.15,27.35))-vec2(4.65,3.25);
  vec2 walk=abs(p-vec2(-5.3,21.3))-vec2(2.12,3.94);
  float fold_edge=min(max(bay.x,bay.y),min(max(stoop.x,stoop.y),max(walk.x,walk.y)));
  float court=1.-smoothstep(-.12,.2,fold_edge+.21*(rough-.5));
  vec2 setts=p*vec2(1.7,2.9);
  setts.x+=step(.5,fract(setts.y*.5))*.49;
  vec2 edge_gap=abs(fract(setts)-.5);
  float joint=smoothstep(.416,.498,max(edge_gap.x,edge_gap.y));
  float block=noise(floor(setts)*2.7);
  vec3 flags=mix(vec3(.183,.15,.113),vec3(.41,.353,.253),block)*(.91+.14*grit-.31*joint);
  flags*=1.-.26*(1.-smoothstep(.06,.24,abs(fold_edge+.23)));
  col=mix(col,flags,court*(.86+.14*rough));
  path=max(path,court);
  // Distance to a moving implement, with a crumbling verge and curved ribs.
  vec2 pass_data=texture(tracks,grid).rg;
  float radius=mix(.78,1.44,smoothstep(.65,.77,pass_data.y))-.57*smoothstep(.89,.98,pass_data.y);
  float inset=pass_data.x*radius-.24;
  float ragged=inset+(rough-.5)*.17+(noise(p*9.)-.5)*.105+(grit-.5)*.064;
  float worked=smoothstep(-.105,.064,ragged)*smoothstep(.004,.048,pass_data.x);
  float ribs=inset*33.+(rough-.5)*1.9+(fleck-.5)*.86;
  float ridge=.5+.5*cos(ribs);
  float crumbs=noise(p*16.+rough*1.8);
  float relief=worked*(.32*ridge+.39*crumbs+.29*grit);
  vec3 turned=mix(vec3(.061,.020,.007),vec3(.297,.123,.042),.21+relief*.81);
  turned*=.73+.39*rough+.31*crumbs;
  vec3 fringe=vec3(.32,.193,.063)*(.54+.77*fleck);
  col=mix(col,fringe,worked*(1.-worked)*2.);
  // Composted surface with warm flecks, distinct from furrowed soil.
  float chips=smoothstep(.65,.84,noise(p*vec2(29.,11.)+rough*2.));
  vec3 mulch=mix(vec3(.054,.026,.013),vec3(.20,.107,.041),crumbs);
  mulch+=vec3(.29,.182,.058)*chips;
  col=mix(col,mix(turned,mulch,smoothstep(.89,.98,pass_data.y)),worked);
  // Bring the surrounding turned soil into focus as the player magnifies
  // the cut. Skip the extra detail outside a close inspection.
  if (worked>.01 && fwidth(p.x)+fwidth(p.y)<.003) {
      float dust=.45*noise(p*86.)+.34*noise(p*338.)+.21*noise(p*731.);
      col=mix(col,vec3(.165,.079,.039)*(.28+1.22*dust),.8*worked);
  }
  col*=.67+.57*fleck;
  col*=1.-wetness*(.28+soil*.37);

    float texture_height=fleck*.31+relief*.83;
    NORMAL=normalize(NORMAL+vec3(dFdx(texture_height),dFdy(texture_height),0.));
    ROUGHNESS=mix(.94,.27,wetness*soil);
    float stream=smoothstep(.11,.83,flow)*(.76+.22*sin(24.*p.x+12.*noise(p*vec2(1.,4.)+vec2(0.,farm_time*2.))));
    col=mix(col,vec3(.077,.139,.135),stream*.61);
    col*=mix(vec3(1.),vec3(1.33,.89,.74),season.x);
    col*=vec3(1.,1.+.17*season.z,1.);
    col=mix(col,vec3(.188,.16,.11)*(.75+fleck*.45),season.y*.42);
    float powder=clamp(season.w*(1.23-.44*rough)+rime*.24*fleck,0.,1.);
    vec3 blanket=mix(vec3(.59,.72,.85),vec3(.92,.96,1.),broad*.64+fleck*.36);
    col=mix(col,blanket,powder*(1.-path*.38)*(1.-worked*.55)*(1.-.6*stream));
    float margin=min(40.-abs(p.x),40.-abs(p.y));
    float edge=smoothstep(0.,1.2,margin);
    float delta=abs(fract(land+.5)-.5)/max(fwidth(land),.001);
    float line=(1.-smoothstep(.60,1.48,delta))*lens*edge*surveyed*(layer==0?1.:.25);
    vec3 hyd=mix(vec3(.027,.083,.083),vec3(.06,.32,.36),clamp(wet*.22+flow*.63,0.,1.));
    if(layer==2){
        // Warm tones show texture, turquoise shows root-zone water.
        vec3 substrate=mix(vec3(.59,.31,.078),vec3(.48,.092,.059),clay);
        // Keep clay legible even after a soaking. The broken turquoise
        // wash spreads through the texture as root storage increases.
        float damp=smoothstep(.05,.98,edit.a);
        float wash=smoothstep(.92-.58*damp,1.0-.58*damp,noise(p*1.8)+.2*(rough-.5));
        substrate=mix(substrate,vec3(.016,.59,.54),damp*(.17+.67*wash));
        substrate*=.87+.33*edit.b;
        hyd=mix(vec3(.055,.08,.069),substrate,smoothstep(.68,.97,edit.r));
    }
    if(layer==1)hyd=mix(vec3(.043,.10,.089),vec3(.016,.38,.54),flow);
    if(layer==0)hyd=mix(hyd,turned*.89,worked*.85);
    hyd=mix(vec3(.026,.045,.049),hyd,surveyed);
    col=mix(col,hyd*(.66+.47*fleck),.91*lens*edge);
    if(layer==3)col*=.42;
    EMISSION=(line*vec3(1.,.69,.197)+lens*vec3(.02,.38,.48)*flow*.45*surveyed);
  // Let the verge meet the outer pasture. Never draw over a survey,
  // cultivated soil or the water itself.
  float rim=smoothstep(36.5,40.,max(abs(p.x),abs(p.y)));
  vec3 pasture_edge=mix(base,track,path)*(.83+.34*noise(p*.029+vec2(.18,.7)));
  pasture_edge*=mix(vec3(1.),vec3(1.33,.89,.74),season.x)*vec3(1.,1.+.17*season.z,1.);
  pasture_edge=mix(pasture_edge,vec3(.188,.16,.11)*(.75+fleck*.45),season.y*.42);
  pasture_edge=mix(pasture_edge,blanket,powder*(1.-path*.38));
  col=mix(col,pasture_edge,rim*(1.-worked)*(1.-stream)*(1.-lens)*smoothstep(.0,.65,1.-soil+path));
  float track_depth=rut(p)*(1.-court)*(1.-lens);
  float tread=smoothstep(.043,.295,abs(track_depth)*(1.+(fleck-.5)*.49));
  float bottom=smoothstep(.13,.69,track_depth);
  vec3 earth=mix(vec3(.14,.063,.028),vec3(.34,.179,.084),fleck);
  earth*=1.-.46*wetness+.39*step(track_depth,0.);
  col=mix(col,earth,tread*.91);
  col=mix(col,vec3(.063,.042,.028)+.045*rough,bottom*wetness*.82);
  float gloss=bottom*wetness;
  ROUGHNESS=mix(ROUGHNESS,.16,gloss);
  SPECULAR=.35+.35*gloss;
  NORMAL=normalize(NORMAL-vec3(dFdx(track_depth),dFdy(track_depth),0.)*1.42);
  ALBEDO=col;
}
