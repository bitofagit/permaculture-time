shader_type spatial;
render_mode cull_back;
uniform sampler2D field: filter_linear, repeat_disable;

uniform float lens;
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
  float till=texture(parcels,(floor(wp.xz+.5)+40.5)/81.).b;
  float furrow=.5+.5*sin(wp.x*(till>.7?42.:21.)+noise(wp.xz*6.));
  vec3 turned=mix(vec3(.106,.046,.02),vec3(.31,.17,.059),till);
  if(till>.05) col=turned*(.52+furrow*.41+rough*.63);
  col*=.67+.57*fleck;
  col*=1.-wetness*(.28+soil*.37);

    NORMAL=normalize(NORMAL+vec3(dFdx(fleck)*.32,dFdy(fleck)*.3,0.));
    ROUGHNESS=mix(.94,.27,wetness*soil);
    float stream=smoothstep(.11,.83,flow)*(.76+.22*sin(24.*p.x+12.*noise(p*vec2(1.,4.)+vec2(0.,TIME*2.))));
    col=mix(col,vec3(.077,.139,.135),stream*.61);
    float margin=min(40.-abs(p.x),40.-abs(p.y));
    float edge=smoothstep(0.,1.2,margin);
    float delta=abs(fract(land+.5)-.5)/max(fwidth(land),.001);
    float line=(1.-smoothstep(.60,1.48,delta))*lens*edge*surveyed*(layer==0?1.:.25);
    vec3 hyd=mix(vec3(.027,.083,.083),vec3(.06,.32,.36),clamp(wet*.22+flow*.63,0.,1.));
    if(layer==2)hyd=mix(vec3(.055,.08,.069),mix(vec3(.29,.117,.028),vec3(.006,.59,.49),edit.a),smoothstep(.55,.94,edit.r));
    if(layer==1)hyd=mix(vec3(.043,.10,.089),vec3(.016,.38,.54),flow);
    hyd=mix(vec3(.026,.045,.049),hyd,surveyed);
    col=mix(col,hyd*(.66+.47*fleck),.91*lens*edge);
    if(layer==3)col*=.42;
    EMISSION=(line*vec3(1.,.69,.197)+lens*vec3(.02,.38,.48)*flow*.45*surveyed);
  ALBEDO=col;
}
