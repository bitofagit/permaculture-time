shader_type spatial;
render_mode cull_back;
uniform sampler2D field: filter_linear, repeat_disable;
uniform float lens;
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
void vertex(){
  grid=(VERTEX.xz+40.5)/81.;
  float water=textureLod(field,grid,0.).r*1.6;
  gradient=NORMAL.xz;
  VERTEX.y+=max(.014,water)+.005*sin(TIME*3.+VERTEX.z*4.+VERTEX.x);
  wp=VERTEX;
}
void fragment(){
  vec4 layers=texture(field,grid);
  float sheet=layers.r*1.6;
  float flow=layers.b;
  vec2 p=wp.xz;
  float grains=noise(p*3.);
  float film=smoothstep(.003,.022,sheet*(.6+grains));
  float depth=smoothstep(.014,.24,sheet);
  if(film<.02 && flow<.14){discard;}
  float t=TIME*.79;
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
  float age=fract(TIME*1.4+seed*7.);
  float ring=abs(length(fract(cell)-.5)-.45*age);
  float ripple=(1.-smoothstep(.003,.033,ring))*(1.-age)*storm*step(.44,seed);
  float fresnel=pow(1.-max(0.,dot(VIEW,NORMAL)),2.);
  float white=smoothstep(.71,.94,current)*flow*(1.-depth);
  float glint=smoothstep(1.09,1.29,rip);
  NORMAL=normalize(NORMAL+vec3(.13*(rip-.76),.12*(current-.5),0.));
  ROUGHNESS=mix(.28,.18,depth);
  vec3 colour=mix(vec3(.092,.206,.186),vec3(.016,.119,.135),depth);
  colour=mix(colour,vec3(.42,.69,.67),.39*fresnel);
  ALBEDO=colour;
  EMISSION=vec3(.78,.92,1.)*(.53*white+.29*glint+.32*ripple+.034+.072*fresnel)
    +vec3(.002,.51,.72)*lens*(depth*.76+.21*film+.2*flow);
  ALPHA=clamp(.08+.34*film+.42*depth+.22*fresnel+.37*flow+.46*white+.3*ripple,.08,.95);
}
