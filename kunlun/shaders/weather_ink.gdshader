shader_type canvas_item;
render_mode unshaded;
// One immutable set of seeds. Only camera, chapter and the paused battle
// clock change. The quads are local to a particle, not a full-screen pass.
uniform vec4 motion; // x and y parallax, seconds, crosswind
uniform vec2 air; // perspective slope, lightning
uniform int district;
uniform int amount;
varying vec2 loc;
varying vec4 tint;
varying vec4 detail;
varying float shape;

const vec3 IVORY=vec3(1.,.973,.871);
const vec3 ICE=vec3(.557,.890,.933);
const vec3 RAIN=vec3(.722,.851,.937);
const vec3 PALE=vec3(.867,.996,1.);

vec2 repeat_field(vec2 v){
    return round(mod(v,vec2(698.,408.))-vec2(29.,21.));
}

vec3 leaf(int k){
    if(district==1){
        if(k==0)return vec3(.133,.341,.318);
        if(k==1)return vec3(.29,.478,.341);
        if(k==2)return vec3(.38,.514,.467);
        return vec3(.749,.827,.58);
    }
    if(district==2){
        if(k==0)return vec3(.933,.682,.369);
        if(k==1)return vec3(.725,.384,.243);
        if(k==2)return vec3(.835,.525,.282);
        return vec3(.914,.753,.459);
    }
    if(k==0)return vec3(.816,.506,.459);
    if(k==1)return vec3(.937,.89,.729);
    if(k==2)return vec3(.996,.765,.51);
    return vec3(.89,.745,.757);
}

void vertex(){
    int i=INSTANCE_ID;
    float n=float(i);
    float time=motion.z;
    vec2 st=INSTANCE_CUSTOM.xy;
    vec4 f=vec4(INSTANCE_CUSTOM.zw,COLOR.rg);
    vec2 p=st;
    vec2 extent=vec2(5.);
    vec2 axis=vec2(1.,0.);
    shape=0.;
    detail=vec4(0.);
    tint=vec4(IVORY,1.);
    if(i>=amount){
        int j=i-amount;
        if(district==4){
            float u=fract(f.z*3.+time*1.76);
            p=repeat_field(st+motion.xy+vec2(floor(time*1.76+f.z*3.)*79.,float(j)*79.05));
            shape=6.;
            extent=vec2(9.,5.);
            tint=vec4(RAIN,.756*(1.-u));
            detail.x=1.272+6.28*u;
        }else if(district==5){
            p=repeat_field(st+motion.xy*.941+vec2(-.1,4.)*time);
            shape=7.;
            extent=vec2(7.);
            tint=vec4(ICE,.776*max(0.,sin(time*1.8+f.z*6.28319)));
            detail.x=2.47+2.18*f.x;
        }else{
            p=repeat_field(st+motion.xy*.841+vec2(-4.,5.)*time);
            shape=8.;
            tint=vec4(leaf(3),.613*f.y);
        }
    }else if(district==0 || district==5){
        bool winter=district==5;
        float wind=time*(winter?31.02:12.11)+motion.w*7.123;
        float depth=.473+.79*f.x;
        p=repeat_field(st+(motion.xy+vec2(-wind+sin(n+time*.82)*8.64,time*(9.+23.*f.x)))*depth);
        float h=1.+floor(f.x*1.293);
        if(winter && f.x>.413){
            axis=vec2(.7071,-.7071);
            p+=vec2(h,-h);
            shape=1.;
            detail=vec4(h*1.414,.56,f.z>.876?.714:.0,.0);
            tint=vec4(PALE,.525+.144*f.z);
        }else{
            p+=vec2(h*.5);
            tint=vec4(winter?vec3(.757,.882,.953):IVORY,.48+.369*f.y);
            detail=vec4(h*.5,h*.5,f.x>.945?.327:.0,.0);
        }
        if(detail.z<.01)extent=detail.xy+vec2(.16);
    }else if(district==4){
        float depth=.516+f.x*.715;
        p=repeat_field(st+(motion.xy+vec2(-69.*time+motion.w*8.,time*(152.+146.*f.y)))*depth);
        vec2 dir=round(vec2(-.294-.073*motion.w,1.)*(3.+depth*8.));
        p+=dir*.5;
        axis=normalize(dir);
        shape=2.;
        tint=vec4(RAIN,.217+.258*f.w+.216*air.y);
        detail=vec4(.5*length(dir),.505,0.,0.);
        extent=detail.xy+vec2(.18);
    }else{
        bool bamboo=district==1;
        bool pond=district==3;
        float depth=.367+f.z*.782;
        float slip=time*(.946+.727*f.y)+6.28319*f.z;
        float vx=bamboo?36.91:(pond?18.17:-27.39);
        vec2 travel=vec2(vx*time+24.*cos(slip)+motion.w*12.,time*(9.25+14.*f.y)+6.*sin(slip));
        p=repeat_field(st+(motion.xy+travel)*depth);
        if(pond && (i%2)==1){
            shape=3.;
            extent=vec2(6.+f.x*5.);
            tint=vec4(1.,.91,.663,max(0.,sin(slip)));
            detail.x=extent.x;
        }else{
            float s=1.243+3.437*f.z;
            float twist=cos(slip*2.047);
            shape=bamboo?4.:5.;
            axis=normalize(vec2(1.,bamboo?.083+sin(slip)*.547:sin(slip*.886)));
            tint=vec4(leaf(i%4),.553+.324*depth);
            detail=vec4(bamboo?1.336*s:s,bamboo?.63+f.x:s*(.435+abs(twist))*.56,twist,(i%3)==0?1.:.0);
            extent=detail.xy+vec2(.43,.83);
        }
    }
    loc=(UV*2.-1.)*extent;
    VERTEX=p+axis*loc.x+vec2(-axis.y,axis.x)*loc.y;
    COLOR=vec4(1.);
}

float feather(float r){return pow(max(0.,1.-r),2.55);}
void fragment(){
    vec2 a=abs(loc);
    vec4 ink=tint;
    if(shape<2.5){
        float mask=1.-step(detail.x,a.x)-step(detail.y,a.y);
        ink.a*=max(0.,mask);
        if(detail.z>.0 && mask<.5){
            ink=vec4(ICE,detail.z*feather(length(loc)*.21));
        }
    }else if(shape<3.5){
        ink.a*=max(.86*step(max(a.x,a.y),.8),.5*feather(length(loc)/detail.x));
    }else if(shape<5.5){
        float x=loc.x/detail.x;
        float mid=shape<4.5?.171:.258;
        float width=max(0.,min((x+1.)/(1.+mid),(1.-x)/(1.-mid)));
        float fold=loc.y-.22*detail.z*(1.-x*x);
        ink.a*=1.-smoothstep(-.09,.09,abs(fold)-width*detail.y);
        if(detail.w>.5 && abs(fold)<.264 && x<.52)ink.rgb=mix(ink.rgb,IVORY,.57);
    }else if(shape<6.5){
        float rim=abs(length(loc/vec2(1.,air.x))-detail.x);
        ink.a*=1.-smoothstep(.28,.72,rim);
        if(detail.x<3.35 && loc.y<.0 && loc.y> -4. && abs(loc.x-.5*loc.y)<.44)ink=vec4(IVORY,.66);
    }else if(shape<7.5){
        vec2 q=a/vec2(detail.x,detail.x*.612);
        float glint=1.-smoothstep(.8,1.,min(q.x+q.y*4.2,q.y+q.x*4.2));
        ink.a*=max(glint,feather(length(loc)*.145));
        ink.rgb=mix(ICE,IVORY,glint);
    }else{
        ink.a*=feather(length(loc)*.2);
    }
    COLOR=ink;
}
