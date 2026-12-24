shader_type spatial;
#include "res://render_3d/wind.gdshaderinc"
render_mode cull_disabled;

uniform vec2 breeze;
uniform float gusts;
uniform float air_time;
uniform float rime;
uniform vec4 season; // autumn, winter, spring, settled snow
uniform vec4 growth; // leaves, blossom, fruit, meadow
uniform vec3 boots;
uniform vec3 observer;
uniform float opening;
uniform bool orchard = false;
uniform bool nursery = false;
instance uniform float exposure=1.;
instance uniform float damage=0.;
varying float translucent;
varying vec3 timber;
varying float woody;
uniform bool harvested = false;
uniform bool trace_roots = false;
varying vec3 world;
varying vec3 shade;

void vertex() {
    // tools/crowns.py attaches each blade to a twig in the same space.
    // Keep UVs for the attachment, never infer it from vertex colour.
    int part=int(round(UV.x));
    timber=VERTEX;
    woody=part==0 ? 1. : 0.;
    translucent=(part==1 || part==2 || part==6) ? 1. : 0.;
    shade=COLOR.rgb;
    if(part==6){
        // Fir sprays keep their needles through leaf fall. Lighter new tips
        // in spring, with snow settling on the upper faces like the wood.
        float tip=smoothstep(.2,1.6,length(VERTEX.xz));
        shade*=mix(vec3(1.),vec3(.74,.84,.96),season.y);
        shade+=vec3(.044,.102,.018)*tip*season.z;
    }else if(part!=0){
        vec3 joint=vec3(UV2.x,UV.y,UV2.y);
        float phase=.5+.5*sin(dot(joint+MODEL_MATRIX[3].xyz,vec3(3.1,2.5,1.7)));
        float amount=growth.z;
        if(part<=2){
            // Stagger bud break and leaf fall between crowns and boughs.
            float onset=.53*phase;
            amount=smoothstep(onset,onset+.47,growth.x);
            vec3 ochre=mix(vec3(.50,.108,.025),vec3(.91,.49,.062),phase);
            if(part==2) ochre=mix(vec3(.54,.047,.012),vec3(.93,.32,.034),phase);
            // Keep the tonal variation of interior and sunlit sprays.
            float light=clamp(.25+1.78*shade.g,.39,1.23);
            shade=mix(shade,ochre*light,season.x*.86);
            shade+=season.z*vec3(.055,.125,.012);
        }else if(part==3){
            amount=growth.y;
        }else if(part==5){
            // Finish the apple display before the supporting leaves fall.
            amount=harvested ? 0. : amount*smoothstep(.91,1.,growth.x);
        }
        if(orchard && trace_roots) amount=0.;
        VERTEX=mix(joint,VERTEX,amount);
    }
    float upward=smoothstep(.13,.83,NORMAL.y);
    if(part==6) upward*=smoothstep(.36,.85,NORMAL.y);
    shade=mix(shade,vec3(.78,.87,.95),upward*(.83*season.w+.12*rime));
    // Root flares and handholds stay fixed. Wind along a stem is
    // continuous, including on the one-metre normalised nursery meshes.
    if (nursery) shade=mix(shade,vec3(.27,.117,.034),damage*.36*translucent);
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float crown=nursery ? .40*exposure*smoothstep(.06,1.,VERTEX.y) : smoothstep(1.2,6.,VERTEX.y);
    float wave=front(world.xz,breeze,air_time,gusts);
    float rustle=translucent*.014*sin(air_time*7.6+world.x*3.5+world.z*4.9);
    vec2 sway=breeze*crown*(.137*wave+rustle*gusts);
    VERTEX.xz+=vec2(dot(normalize(MODEL_MATRIX[0].xyz).xz,sway),dot(normalize(MODEL_MATRIX[2].xyz).xz,sway));
}

void fragment() {
    // Part the leaves along the climber's sightline.
    if (opening>0.) {
        vec3 a = boots + vec3(0.0, 0.98, 0.0);
        vec3 line = observer - a;
        float t = clamp(dot(world-a, line) / max(0.01, dot(line,line)), 0.0, 1.0);
        vec3 gap = world - (a + line*t);
        gap.y *= 0.70;
        if (length(gap) < opening * (1.05 + 0.45*t)) discard;
    }
    // Fine, vertical bark furrows fade into the trunk at a distance.
    vec3 wood=timber*(nursery ? 4. : 1.);
    float vein=sin(wood.x*51.+sin(wood.z*13.)+wood.y*1.7)+sin(wood.z*75.+sin(wood.y*6.)*.32);
    float depth=(1.-smoothstep(.009,.076,fwidth(wood.x)+fwidth(wood.z)))*woody;
    ALBEDO=shade*(1.+.14*vein*depth);
    BACKLIGHT=shade*translucent*.42;
    ROUGHNESS = 0.88;
}
