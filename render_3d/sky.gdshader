shader_type sky;

uniform vec2 drift;
uniform float storm=0.;
uniform vec3 direction;
uniform vec3 lunar;
uniform float daylight;

float hash(vec2 p){
    vec3 a=fract(p.xyx*vec3(.1031,.1030,.0973));
    a+=dot(a,a.yzx+33.33);
    return fract((a.x+a.y)*a.z);
}

float n(vec2 p){
    vec2 a=floor(p),b=smoothstep(0.,1.,fract(p));
    return mix(mix(hash(a),hash(a+vec2(1,0)),b.x),mix(hash(a+vec2(0,1)),hash(a+1.),b.x),b.y);
}

float fbm(vec2 p){
    mat2 m=mat2(vec2(1.6,1.2),vec2(-1.2,1.6));
    return .50*n(p)+.25*n(m*p)+.145*n(m*m*p)+.08*n(m*m*m*p)+.035*n(m*m*m*m*p);
}

// Offset each star inside its cell. Brighter stars have a blue or honey halo.
vec3 stars(vec2 p,float density,float radius){
    vec2 cell=floor(p);
    float seed=hash(cell);
    vec2 offset=vec2(hash(cell+13.7),hash(cell+83.4));
    vec2 q=fract(p)-.5-(offset-.5)*.65;
    float r2=dot(q,q)/(radius*radius);
    float intensity=smoothstep(1.-density,1.,seed);
    vec3 tint=mix(vec3(.56,.77,1.),vec3(1.,.81,.58),offset.y);
    return tint*intensity*(exp(-r2*2.)*(.38+1.9*intensity)+.075*exp(-r2*.21));
}

vec3 moon_face(vec3 d,float r){
    vec3 east=normalize(cross(lunar,vec3(0.,1.,0.)));
    vec2 uv=vec2(dot(d,east),dot(d,cross(east,lunar)))/.047;
    float relief=fbm(uv*3.6+vec2(35.,19.));
    float mare=smoothstep(.45,.62,relief+.07*uv.y);
    float fleck=n(uv*24.);
    float rim=smoothstep(.81,1.,r);
    return mix(vec3(2.55,2.42,1.97),vec3(.68,.82,.94),mare)*(.84+.28*fleck)+.65*rim;
}

void sky(){
    vec3 d=EYEDIR;
    float y=max(d.y,0.);
    float sun_dot=max(0.,dot(d,direction));
    float sunset=1.-smoothstep(.015,.39,abs(direction.y));
    float facing=pow(sun_dot,5.);
    float twilight=sunset*smoothstep(-.24,.015,direction.y);
    float horizon=1.-smoothstep(-.04,.42,y);

    vec3 blue=mix(vec3(.025,.185,.42),vec3(.14,.47,.75),1.-smoothstep(.25,.94,y));
    vec3 day=mix(blue,vec3(.96,.94,.74),horizon);
    vec3 evening=mix(vec3(.042,.081,.24),vec3(.65,.235,.28),horizon);
    evening=mix(evening,vec3(1.46,.46,.13),horizon*(.37+.63*facing));
    day=mix(day,evening,sunset);
    vec3 night=mix(vec3(.006,.011,.043),vec3(.028,.068,.176),1.-smoothstep(.08,.75,y));
    night=mix(night,vec3(.118,.186,.31),horizon*horizon);
    vec3 col=mix(night,day,daylight);

    // One continuous projection across the upper hemisphere, including the zenith.
    float r=length(d-lunar)/.047;
    float shine=smoothstep(-.055,.11,lunar.y);
    if (daylight<1. && y>.0){
        vec2 p=d.xz/(1.+y);
        p=mat2(vec2(-direction.y/.86,direction.x),vec2(-direction.x,-direction.y/.86))*p;
        float haze=fbm(p*8.+63.);
        float band=abs(p.x+.47*p.y+.18+.19*(haze-.5));
        float dust=exp(-band*band*39.)*smoothstep(.27,.73,haze);
        vec3 points=stars(p*77.,.19,.063)+stars(p*34.+134.,.10,.045);
        points+=dust*(vec3(.048,.047,.09)+stars(p*147.,.18,.065));
        col+=points*(1.-daylight)*smoothstep(.055,.28,y)*smoothstep(1.,2.5,r);
    }
    col+=shine*vec3(.47,.72,1.)*(.28*exp(-r*.36)+.72*exp(-abs(r-1.)*2.1));
    if (r<1.06 && shine>0.){
        col=mix(col,moon_face(d,r),shine*(1.-smoothstep(.97,1.03,r)));
    }
    vec3 rays=mix(vec3(1.,.75,.44),vec3(1.,.31,.078),sunset);
    col+=rays*(.36*facing+1.13*pow(sun_dot,68.))*daylight;

    vec2 p=d.xz*1.43/(y+.128)-drift+vec2(.63,-.32)*direction.x;
    float f=fbm(p+vec2(3.2,5.6));
    float edge=smoothstep(.47,.685,f+storm*.20);
    float silver=1.-smoothstep(.54,.78,f);
    vec3 cloud=mix(vec3(.39,.52,.65),vec3(1.38,1.34,1.16),silver);
    cloud=mix(cloud,mix(vec3(.24,.126,.205),vec3(1.6,.57,.22),silver),sunset);
    vec3 nocturne=mix(vec3(.024,.042,.102),vec3(.13,.214,.365),silver);
    nocturne+=vec3(.29,.39,.61)*exp(-r*.31);
    cloud=mix(nocturne,cloud,daylight);
    float gap=mix(.50,.90,daylight)*(1.-.89*shine*exp(-r*.39));
    col=mix(col,cloud,edge*gap*smoothstep(.01,.17,y));
    col+=twilight*vec3(1.2,.27,.058)*facing*horizon;
    col+=vec3(5.,3.6,1.86)*smoothstep(.99905,.99932,sun_dot)*smoothstep(-.08,.035,direction.y);
    vec3 grey=mix(vec3(.045,.067,.13),vec3(.33,.43,.55),daylight);
    col=mix(col,grey*(1.14-.56*edge),storm*.91);
    vec3 mist=mix(vec3(.088,.146,.236),mix(vec3(.92,.834,.66),vec3(.74,.28,.18),sunset),daylight);
    COLOR=mix(mist*(1.-.52*storm),col,smoothstep(-.04,.102,d.y));
}
