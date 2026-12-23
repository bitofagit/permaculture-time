shader_type spatial;
render_mode cull_disabled;
uniform float farm_time;
uniform vec2 preview_site = vec2(-999.);
uniform float storm;
uniform sampler2D tracks: filter_linear, repeat_disable;
uniform float aerial;
varying vec3 hue;
varying float tip;
void vertex(){
   vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
   tip=UV.y;
   // Sample near the blade root so the moving tip cannot cut its own stem.
   vec2 blade=VERTEX.xz/(1.+.39*tip);
   vec3 root=(MODEL_MATRIX*vec4(blade.x,0.,blade.y,1.)).xyz;
   vec2 pass_data=textureLod(tracks,(root.xz+40.5)/81.,0.).rg;
   float radius=mix(.78,1.44,smoothstep(.65,.77,pass_data.y));
   float verge=pass_data.x*radius-.24;
   float cut=max(smoothstep(-.11,.045,verge),1.-smoothstep(.18,.48,distance(root.xz,preview_site)));
   VERTEX.y*=1.-cut;
   VERTEX.y-=cut*.16;
   tip*=1.-cut;
   float gust=sin(p.x*.73+farm_time*1.7+p.z*.34)*.63+sin(farm_time*3.0+p.x*1.96+p.z*.74)*.37;
   VERTEX.x+=tip*(.04+(.06+.12*storm)*gust);
   VERTEX.z+=tip*.036*sin(p.z*2.0+farm_time*2.);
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
