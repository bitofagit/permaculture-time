shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float flock_seconds=0.;
varying vec3 feather;

void vertex(){
    // Angle-dependent gloss rolls through a bank. The underside stays in shade.
    float back=MODELVIEW_MATRIX[1].z;
    float shine=smoothstep(-.35,.85,back);
    vec3 ink=mix(vec3(.015,.009,.023),vec3(.005,.036,.034),shine);
    feather=mix(ink*(.54+.46*shine),vec3(.63,.34,.045),UV.x);
    if(UV.y>.5){
        // Instance channels are phase, cadence, bank intensity and flight effort.
        float phase=INSTANCE_CUSTOM.r*TAU;
        float cadence=INSTANCE_CUSTOM.g;
        float bank=INSTANCE_CUSTOM.b;
        float beat=phase+flock_seconds*TAU*(7.4+1.9*cadence);
        float pulse=sin(phase*3.+flock_seconds*(3.7+1.5*cadence));
        float drive=clamp(INSTANCE_CUSTOM.a+.16*bank,0.,1.);
        float power=drive*mix(smoothstep(-.96,-.26,pulse),1.,drive*drive);
        // The wrist leads and the longer primaries trail it on the recovery stroke.
        float arm=.10+power*(.05+.82*sin(beat));
        float hand=.02+power*(.09+1.06*sin(beat-.79));
        float reach=abs(VERTEX.x)-.019;
        vec2 span=min(reach,.12)*vec2(cos(arm),sin(arm));
        float outer=max(0.,reach-.12);
        span+=outer*vec2(cos(hand),sin(hand));
        VERTEX.x=sign(VERTEX.x)*(.019+span.x);
        VERTEX.y+=span.y;
        VERTEX.z+=outer*.28*power*(.5+.5*cos(beat));
    }
}

void fragment(){
    ALBEDO=feather;
}
