shader_type spatial;
render_mode cull_disabled;
uniform float storm;
uniform sampler2D parcels: filter_nearest, repeat_disable;
uniform float aerial;
varying vec3 hue;
varying float tip;
void vertex(){
   vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
   tip=UV.y;
   if(textureLod(parcels,(p.xz+40.5)/81.,0.).b>.04){VERTEX.y-=1.6;}
   float gust=sin(p.x*.73+TIME*1.7+p.z*.34)*.63+sin(TIME*3.0+p.x*1.96+p.z*.74)*.37;
   VERTEX.x+=tip*(.04+(.06+.12*storm)*gust);
   VERTEX.z+=tip*.036*sin(p.z*2.0+TIME*2.);
   VERTEX.y-=tip*aerial*.25;
   hue=COLOR.rgb;
   NORMAL=vec3(0.,1.,0.);
}
void fragment(){
   if(!FRONT_FACING) NORMAL=-NORMAL;
   ALBEDO=hue*(.52+.68*tip)*(1.-.58*aerial);
   BACKLIGHT=hue*.52;
   ROUGHNESS=.95;
}
