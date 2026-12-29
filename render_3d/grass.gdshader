shader_type spatial;
#include "res://render_3d/soil_contact.gdshaderinc"
#include "res://render_3d/wind.gdshaderinc"
uniform vec2 breeze;
uniform float gusts;
uniform float air_time;
uniform float rime;
uniform vec4 growth;
uniform vec4 season; // autumn, winter, spring, settled snow
render_mode cull_disabled;
uniform float farm_time;
uniform vec2 feet=vec2(-999.);
uniform vec2 spade_focus=vec2(-999.);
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
   float radius=mix(.78,1.44,smoothstep(.65,.77,pass_data.y))-.57*smoothstep(.89,.98,pass_data.y);
   float verge=pass_data.x*radius-.24;
   float cut=max(smoothstep(-.11,.045,verge),1.-smoothstep(.18,.48,distance(root.xz,preview_site)));
   if (UV.x>.5) {
       float bloom=smoothstep(.08,.9,growth.w);
       VERTEX*=bloom;
       tip*=bloom;
   } else {
       VERTEX.y*=1.-.38*season.y;
   }
   // Part only foreground grass when a spadeful is under the close lens.
   // Fully collapse each tuft so flower triangles cannot poke into the cut.
   if(spade_focus.x>-100.){
       float parted=1.-smoothstep(.92,1.17,distance(root.xz,spade_focus));
       VERTEX*=1.-parted;
       cut=max(cut,parted);
   }
   cut=max(cut,smoothstep(.012,.22,rut(root.xz)));
   VERTEX.y*=1.-cut;
   VERTEX.y-=cut*.16;
   tip*=1.-cut;
   float gust=front(root.xz,breeze,air_time,gusts);
   vec2 gap=root.xz-feet;
   float brush=1.-smoothstep(.08,.44,length(gap));
   vec2 push=breeze*(.14*gust)+gap*brush*.69;
   VERTEX.y*=1.-.65*brush;
   VERTEX.xz+=tip*vec2(dot(MODEL_MATRIX[0].xz,push),dot(MODEL_MATRIX[2].xz,push));
   VERTEX.y*=1.-.65*season.w;
   VERTEX.y-=tip*aerial*.25;
   hue=COLOR.rgb;
   hue=mix(hue,hue*vec3(1.45,.84,.80),season.x);
   hue=mix(hue,vec3(.25,.215,.117),season.y*.65);
   hue*=vec3(1.,1.+.21*season.z,1.);
   hue=mix(hue,vec3(.75,.84,.91),clamp(season.w*.93+rime*.24*tip,0.,1.));
   NORMAL=vec3(0.,1.,0.);
}
void fragment(){
   if(!FRONT_FACING) NORMAL=-NORMAL;
   ALBEDO=hue*(.52+.68*tip)*(1.-.58*aerial);
   BACKLIGHT=hue*.52;
   ROUGHNESS=.95;
}
