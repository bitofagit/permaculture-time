shader_type spatial;
render_mode cull_back;
uniform float farm_time;
uniform float beck_pressure = 0.0;
uniform sampler2D field: filter_linear, repeat_disable;
uniform float lens;
uniform sampler2D parcels: filter_linear, repeat_disable;
uniform int layer;
uniform vec2 cut;
uniform float storm;
varying vec3 wp;
varying vec2 grid;
varying vec2 gradient;
float hash(vec2 p){
  vec3 q=fract(vec3(p.xyx)*vec3(.1031,.11369,.13787));
  q+=dot(q,q.yzx+19.19);
  return fract((q.x+q.y)*q.z);
}
float noise(vec2 p){
  vec2 a=floor(p),b=fract(p); b=b*b*(3.-2.*b);
  return mix(mix(hash(a),hash(a+vec2(1,0)),b.x),mix(hash(a+vec2(0,1)),hash(a+vec2(1)),b.x),b.y);
}
// A vertex is a corner of a triangle. Lift these corners to the water level.
// surface.gd writes one measurement per square metre. The extra half cell
// aims at the centre of each pixel in that little map of the garden.
void vertex(){
  grid=(VERTEX.xz+40.5)/81.;
  VERTEX.y+=textureLod(parcels,grid,0.).g;
  float water=textureLod(field,grid,0.).r*1.6;
  gradient=NORMAL.xz;
  VERTEX.y+=max(.014,water)+.005*sin(farm_time*3.+VERTEX.z*4.+VERTEX.x);
  wp=VERTEX;
}
void fragment(){
  vec4 layers=texture(field,grid);
  vec4 edit=texture(parcels,grid);
  float surveyed=smoothstep(.0,.28,edit.r);
  if(layer==3 && lens>.5 && max(abs(wp.x-cut.x),abs(wp.z-cut.y))<6.99)discard;
  if(lens>.52 && (surveyed<.15 || layer>1))discard;
  // Each pixel reads the map sent by surface.gd. Red holds depth scaled
  // so 1.0 means 1.6 metres. Blue tells us how much is moving. Fading the
  // current in deeper pools helps the eye tell a stream from a pond.
  float sheet=layers.r*1.6;
  float flow=layers.b;
  vec2 p=wp.xz;
  float grains=noise(p*3.);
  float film=smoothstep(.003,.022,sheet*(.6+grains));
  float depth=smoothstep(.030,.145,sheet);
  float pool=smoothstep(.025,.105,sheet);
  float run=smoothstep(.07,.71,flow)*(1.-pool);
  if(film<.02 && flow<.14){discard;}
  float t=farm_time*.79;
  vec2 downhill=gradient/(length(gradient)+.02);
  // Overlap two offset passes so that the texture moves locally downslope.
  float current=0.;
  for(int k=0;k<2;k++){
    float phase=fract(t*.88+.5*float(k));
    vec2 adv=p*2.3-downhill*phase*2.9;
    current+=(1.-abs(phase*2.-1.))*noise(adv+vec2(float(k))*13.);
  }
  float rip=noise(p*vec2(3.,15.)+vec2(t,t*3.))+.42*noise(p*vec2(5.,20.)-vec2(t,2.*t));
  vec2 cell=p*1.85;
  float seed=hash(floor(cell));
  float age=fract(farm_time*1.4+seed*7.);
  // Each raindrop leaves a widening ring that fades with age. This only
  // paints the surface. sim/rain_field.gd accounts for the actual rain.
  float ring=abs(length(fract(cell)-.5)-.45*age);
  float ripple=(1.-smoothstep(.003,.033,ring))*(1.-age)*storm*step(.44,seed);
  float fresnel=pow(1.-max(0.,dot(VIEW,NORMAL)),2.);
  float white=smoothstep(.65,.89,current)*run;
  float shore=smoothstep(.018,.028,sheet)*(1.-smoothstep(.030,.055,sheet));
  float glimmer=smoothstep(.89,1.1,rip)*pool;
  float rings=sin(sheet*28.+farm_time*.4)*.5+.5;
  float glint=smoothstep(1.09,1.29,rip);
  NORMAL=normalize(NORMAL+vec3(.13*(rip-.76),.12*(current-.5),0.));
  ROUGHNESS=mix(.28,.18,depth);
  vec3 colour=mix(vec3(.092,.206,.186),vec3(.016,.119,.135),depth);
  colour=mix(colour,vec3(.42,.69,.67),.39*fresnel);
  colour=mix(colour,vec3(.004,.081,.145),pool);
  colour=mix(colour,vec3(.18,.48,.49),run*.89);
  colour=mix(colour,vec3(.29,.23,.064),beck_pressure*(1.0-smoothstep(-15.0,0.0,wp.z))*.66);
  ALBEDO=colour;
  EMISSION=vec3(.78,.92,1.)*(.89*white+.15*glint+.39*ripple+.018+.036*fresnel+.21*glimmer+.26*shore)+vec3(.01,.1,.15)*pool*rings
    +mix(vec3(.035,.69,.76),vec3(.004,.05,.24),pool)*lens*(.57*depth+.24*film+.66*run);
  ALPHA=clamp(.08+.34*film+.56*depth+.22*fresnel+.37*flow+.46*white+.3*ripple,.08,.95);
}
