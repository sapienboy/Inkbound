shader_type spatial;
render_mode unshaded,cull_disabled;

uniform int part=0;
uniform mat3 forearm;
uniform vec3 elbow;
uniform vec3 flow;
varying vec3 brush;
varying vec3 nrm;
varying vec3 dye;

void vertex(){
    brush=VERTEX;
    vec3 n=NORMAL;
    if(part==1){
        float weight=smoothstep(.164,.516,brush.x);
        VERTEX=mix(VERTEX,elbow+forearm*(VERTEX-elbow),weight);
        n=mix(n,forearm*n,weight);
    }
    if(part==9){
        float loose=smoothstep(.11,.42,brush.y);
        VERTEX.x+=loose*(.041*sin(brush.y*19.+flow.x)+.026*flow.z);
        VERTEX.z+=loose*.037*sin(brush.y*12.+flow.x);
    }
    if(part>=2 && part<=4){
        // Lag grows towards a free end. The seam remains attached at all times.
        float u=max(0.,-brush.x);
        float weight=u*u/(u+.36);
        float phase=flow.x-4.37*u+flow.z;
        float gust=flow.y;
        if(part==2){
            VERTEX.y+=weight*(.118*sin(phase)+.042*sin(phase*2.0+.48));
            VERTEX.z+=weight*(.092*cos(phase)-flow.z*.13+.08*gust);
        }else if(part==3){
            VERTEX.y+=weight*(.069*sin(phase)-.024*cos(phase));
            VERTEX.z+=weight*(.061*cos(phase)+.035*gust);
        }else{
            VERTEX.y+=weight*(.049*sin(phase)-.023*cos(phase));
            VERTEX.z+=weight*.083*cos(phase);
        }
    }
    nrm=normalize(MODEL_NORMAL_MATRIX*n);
    dye=COLOR.rgb;
}
vec3 sumi(float k){
    if(k<.061)return vec3(.039,.066,.094);
    if(k<.122)return vec3(.071,.115,.166);
    if(k<.181)return vec3(.095,.164,.216);
    if(k<.246)return vec3(.151,.236,.281);
    if(k<.308)return vec3(.214,.298,.345);
    if(k<.397)return vec3(.279,.381,.425);
    if(k<.481)return vec3(.352,.469,.508);
    if(k<.563)return vec3(.457,.575,.596);
    if(k<.632)return vec3(.585,.676,.678);
    if(k<.716)return vec3(.687,.759,.743);
    if(k<.817)return vec3(.788,.836,.785);
    if(k<.923)return vec3(.89,.907,.823);
    return vec3(1.,.984,.884);
}
void fragment(){
    vec3 normal=normalize(nrm);
    float sun=dot(normal,normalize(vec3(-.63,.963,.378)));
    float front=abs(dot(normal,normalize(vec3(.0,.439,.878))));
    float rim=smoothstep(.72,.935,1.-front)*smoothstep(.18,.853,sun);
    vec3 v=dye;
    float tone=dot(v,vec3(.259,.627,.114));
    float light=floor((sun+.168)*3.69+.17)*.054;
    float stroke=.013*sin(brush.x*46.+brush.y*97.+brush.z*36.);
    float lum=tone*(.945+light)+light*.239+rim*.211+stroke;
    vec3 col=sumi(lum);
    bool flesh=(part==5||part==6||part==1)&&v.r-v.b>.148&&v.r>v.g&&v.g>v.b&&v.g>.353;
    if(flesh){
        float skin=lum;
        if(part==5)skin-=smoothstep(.078,.199,brush.y)*.245;
        col=skin<.229?vec3(.19,.11,.11):skin<.416?vec3(.412,.23,.185):skin<.53?vec3(.616,.335,.217):skin<.633?vec3(.761,.441,.298):skin<.75?vec3(.861,.581,.405):skin<.879?vec3(.966,.738,.531):vec3(1.,.84,.631);
    }else if(v.r-v.g>.192&&v.g<.405){
        float k=lum+v.r*.424;
        col=k<.308?vec3(.213,.061,.099):k<.41?vec3(.341,.061,.091):k<.507?vec3(.549,.089,.1):k<.639?vec3(.724,.126,.103):k<.761?vec3(.882,.204,.126):vec3(1.,.357,.155);
    }else if(v.r-v.b>.119&&v.r>v.g&&v.g>v.b){
        col=lum<.186?vec3(.194,.125,.112):lum<.297?vec3(.342,.204,.138):lum<.414?vec3(.49,.303,.149):lum<.528?vec3(.673,.432,.185):lum<.65?vec3(.823,.591,.28):lum<.783?vec3(.939,.739,.403):vec3(1.,.889,.593);
    }else if(v.g-v.r>.139&&v.g>v.b-.004){
        col=lum<.29?vec3(.104,.225,.262):lum<.497?vec3(.135,.416,.421):lum<.691?vec3(.198,.638,.551):vec3(.652,.923,.758);
    }else if(part==7){
        if(tone>.73)col=vec3(.984,1.,.907);
        else if(tone>.16)col=lum<.29?vec3(.19,.387,.436):lum<.42?vec3(.31,.57,.643):lum<.627?vec3(.533,.768,.802):vec3(.757,.945,.914);
        if(flow.y>.5 && brush.x>.24){
            float edge=abs(fract(flow.x-.183)-.114-.117*brush.x);
            col=mix(col,vec3(.968,1.,.955),.87*(1.-smoothstep(.003,.019,edge)));
        }
    }else if(part==8){
        // Leave the charcoal canopy subdued; a few woven ridges catch light.
        col=sumi(.838*tone+light*.33+stroke*.739+rim*.19);
    }
    ALBEDO=col;
}
