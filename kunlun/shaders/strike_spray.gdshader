shader_type canvas_item;
render_mode unshaded;
// Each instance is one actual contact or fire patch. The twelve tiny
// quads inside it share an origin but evaluate independent trajectories.
uniform float slope=.478;
varying vec2 paper;
varying vec4 paint;
varying vec3 data;
const vec3 WHITE=vec3(1.,.985,.893);
const vec3 INK=vec3(.065,.126,.171);
const vec3 GOLD=vec3(.976,.733,.331);
const vec3 HOT=vec3(1.,.349,.141);
const vec3 ICE=vec3(.548,.903,.957);

vec2 polar(float a){return vec2(cos(a),sin(a));}
float grain(float n){
    vec3 p=fract(vec3(n)*vec3(.1031,.11369,.13787));
    p+=dot(p,p.yzx+19.19);
    return fract((p.x+p.y)*p.z);
}
void vertex(){
    float j=floor(VERTEX.x*.25+.5);
    float count=round(COLOR.b*12.);
    float key=COLOR.g*113.+j;
    float scatter=grain(key)*2.-1.;
    float speed=.543+.644*grain(key+17.);
    float radius=INSTANCE_CUSTOM.y;
    float u=INSTANCE_CUSTOM.z;
    float a=INSTANCE_CUSTOM.w;
    float kind=round(INSTANCE_CUSTOM.x);
    vec2 axis=polar(a+scatter*1.136);
    vec2 p=vec2(0.);
    vec2 sz=vec2(0.);
    paint=vec4(mod(j,2.)>.5?GOLD:WHITE,COLOR.r);
    data=vec3(kind,u,scatter);
    if(j>=count){
        // Collapse unused slots. They produce no fragments.
        paint.a=0.;
    }else if(kind>5.5){
        float row=floor(j*.5);
        float phi=a+row*6.283185/max(1.,count*.5);
        float phase=fract(u*1.721+row*.263);
        float height=max(0.,sin(phase*3.141593));
        vec2 base=polar(phi)*vec2(1.,slope)*radius*(.396+.562*grain(row+COLOR.g*123.));
        float lean=sin(phi+phase*5.);
        if(mod(j,2.)<.5){
            float length_=(10.+height*12.)*height;
            axis=normalize(vec2(lean*5.,-11.-height*9.));
            p=base+axis*length_*.5;
            sz=vec2(length_*.5,1.31+height*3.1);
            data.z=lean;
            paint=vec4(HOT,paint.a*min(1.,height*3.1));
        }else{
            p=base+vec2(lean*(1.+phase*5.),-9.-phase*20.);
            axis=vec2(.22,-.976);
            sz=vec2(1.48,.684);
            paint=vec4(GOLD,paint.a*height*.921);
            data.x=0.;
        }
    }else{
        float distance_=1.-pow(max(0.,1.-u),2.718);
        vec2 dir=polar(a);
        vec2 side=vec2(dir.y,-dir.x);
        p=axis*(radius*distance_*speed);
        float fall=u*u*29.-sin(u*3.141593)*(6.+9.*speed);
        if(kind<.5 || kind>4.5){
            // The first glint catches up with the blow, then breaks apart.
            float flare=1.-smoothstep(.07,.66,u);
            p+=axis*(1.-u)*(3.+speed);
            p.y+=fall*.18;
            sz=vec2((1.-u)*(2.4+2.17*speed*flare),.76+flare*.32);
            if(kind>4.5)paint.rgb=HOT;
        }else if(kind<1.5){
            float w=(.93+1.806*grain(key-7.1))*(1.-u*.62);
            p+=vec2(0.,fall)+side*(scatter*11.73*distance_);
            float trail=(1.86+distance_*4.64)*(1.-smoothstep(.38,.921,u)*.733);
            p-=axis*trail;
            sz=vec2(trail+w,w);
            paint.rgb=INK;
        }else if(kind<3.5){
            p=(side*scatter-dir*.57)*radius*distance_*speed+vec2(0.,fall);
            if(kind<2.5){
                axis=polar(a+scatter*1.136+u*(1.677+j));
                sz=vec2(3.61+1.75*speed,2.638);
                paint.rgb=GOLD;
            }else{
                p+=dir*(1.-u)*3.805;
                axis=dir;
                sz=vec2((1.-u)*3.805,1.031);
                paint.rgb=vec3(1.,.912,.682);
            }
        }else{
            p+=vec2(0.,fall*.604);
            sz=vec2(5.5,2.349);
            paint.rgb=ICE;
        }
    }
    paper=UV*2.-1.;
    vec2 delta=paper*sz;
    VERTEX=p+axis*delta.x+vec2(-axis.y,axis.x)*delta.y;
    COLOR=vec4(1.);
}
void fragment(){
    float x=paper.x;
    float y=paper.y;
    float kind=data.x;
    vec4 ink=paint;
    if(kind>5.5){
        float v=x*.5+.5;
        float bend=sin(v*6.283185)*data.z*.294;
        float w=max(.005,(1.-v)*(.63+.635*sin(v*5.2+data.z)));
        float edge=abs(y-bend)/w;
        ink.rgb=mix(GOLD,HOT,smoothstep(.14,.802,edge+v*.37));
        ink.rgb=mix(ink.rgb,WHITE,(1.-smoothstep(.09,.42,edge+v*.61))*.916);
        ink.a*=1.-smoothstep(.82,1.,edge);
    }else{
        float shape=abs(y)+abs(x+.186)*(.84+.131*sign(-x));
        if(kind>.5 && kind<1.5){
            float bend=data.z*(1.-x*x)*.267;
            float drop=length(vec2((x-.492)*2.413,y+bend));
            shape=min(abs(y+bend)+abs(x-.318)*.73,drop);
            ink.rgb=mix(INK,vec3(.091,.252,.291),step(.38,data.z)*step(.2,x));
            ink.rgb=mix(ink.rgb,ICE,.57*step(length(vec2((x-.53)*3.,y+.29+bend)),.227));
        }else if((kind>1.5 && kind<2.5) || (kind>3.5 && kind<4.5)){
            ink.rgb=mix(ink.rgb,kind<2.5?INK:vec3(.08,.34,.4),step(.64,shape));
            ink.rgb=mix(ink.rgb,WHITE,step(shape,.242));
        }
        ink.a*=1.-smoothstep(.946,1.,shape);
    }
    COLOR=ink;
}
