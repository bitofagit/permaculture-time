shader_type sky;
uniform float storm=0.;
uniform vec3 direction;
uniform float daylight;
float hash(vec2 p){return fract(sin(dot(mod(p,500.),vec2(41.71,35.37)))*12643.39);}
float n(vec2 p){
 vec2 a=floor(p),b=smoothstep(0.,1.,fract(p));
 return mix(mix(hash(a),hash(a+vec2(1,0)),b.x),mix(hash(a+vec2(0,1)),hash(a+1.),b.x),b.y);
}
float fbm(vec2 p){
 mat2 m=mat2(vec2(1.6,1.2),vec2(-1.2,1.6));
 return .50*n(p)+.25*n(m*p)+.145*n(m*m*p)+.08*n(m*m*m*p)+.035*n(m*m*m*m*p);
}
void sky(){
 vec3 d=EYEDIR;
 vec3 sun=direction;
 float y=max(.001,d.y);
 float k=pow(max(.0,dot(d,sun)),6.);
 vec3 base=mix(vec3(.68,.83,.92),vec3(.044,.29,.54),smoothstep(-.03,.31,y));
 vec2 p=d.xz*1.3/(y+.135);
 float f=fbm(p);
 float cl=smoothstep(.5,.70,f);
 vec3 cloud=mix(vec3(1.26,1.13,.87),vec3(.34,.47,.57),smoothstep(.47,.81,f));
 vec3 col=mix(base,cloud,cl);
 col+=vec3(1.,.74,.44)*(.4*k+1.34*pow(k,28.)+4.*smoothstep(.9991,.99965,dot(d,sun)));
 col=mix(col,mix(vec3(.33,.45,.52),vec3(.135,.188,.252),cl+.15*y),storm*.84);
 vec3 evening=mix(col,vec3(1.,.48,.16),.63*k);
 col=mix(evening,col,smoothstep(.02,.43,sun.y));
 COLOR=mix(vec3(.87,.805,.674)*(1.-.51*storm),col,smoothstep(.0,.145,d.y+.032));
 float star=step(.997,hash(floor(d.xz*342.)))*smoothstep(.1,.55,y);
 COLOR=mix(vec3(.009,.017,.047)+.57*star,COLOR,daylight);
}
