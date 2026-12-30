shader_type spatial;
render_mode cull_disabled,ambient_light_disabled,specular_disabled;
uniform sampler2D bed : source_color,filter_nearest,repeat_enable;
uniform sampler2D road : source_color,filter_nearest,repeat_enable;
uniform sampler2D ice : source_color,filter_nearest,repeat_enable;
uniform sampler2D crystal : source_color,filter_nearest,repeat_enable;
uniform vec2 altar;
uniform float bridge_y;
uniform float border_limit;
uniform float half_map;
uniform sampler2D watershed : filter_nearest,repeat_disable;
uniform vec2 flare;
uniform float flare_amount;
#include "res://shaders/pigment.gdshaderinc"

float stroke(float p,float v){return 1.-step(v,abs(p));}
float roundel(float r,float a){
    float q=abs(fract(a*8.+.5)-.5);
    float bit=mod(floor(a*8.+.5)+8.,8.);
    float bars=1.-step(.281,q);
    float gap=step(.033,q);
    float line=stroke(r-5.21,.073)*max(gap,step(.5,mod(bit,2.)));
    line+=stroke(r-5.54,.074)*max(gap,step(2.,mod(bit,4.)));
    line+=stroke(r-5.87,.074)*max(gap,step(4.,bit));
    line=line*bars+stroke(r-4.76,.055)+stroke(r-4.913,.026)+stroke(r-6.325,.043)+stroke(r-6.48,.071);
    return line+stroke(r-(4.414+.234*cos(a*50.2655)),.036);
}
float petals(float r,float a){
    float s=abs(cos(a*25.1327));
    float inner=pow(max(.0,s),.588);
    float outer=pow(max(.0,1.-s),.617);
    return stroke((r-3.147)-inner*2.,.047)+stroke(r-(3.289+2.421*outer),.071)+stroke(r-6.11,.061);
}
float lattice(vec2 p, float m){
    vec2 q=abs(p);
    float o=max(max(q.x,q.y),dot(q,vec2(.7071)));
    float d=max(max(q.x,q.y),abs(q.x-q.y)*.876);
    return stroke(o-5.94,.065)+stroke(o-6.232,.136)+stroke(o-6.54,.059)
           +stroke(d-4.4,.067)*step(.47,fract(min(q.x,q.y)*.69+m));
}
float flake(float a,float r){
    float s=abs(fract(a*6.)-.5);
    return stroke(r-6.28,.079)*step(.196,s)+stroke(r-6.05,.052)+stroke(r-4.45+7.*s,.051)+stroke(r-7.073+6.01*s,.05);
}
vec3 current(vec2 p,vec2 tile,vec4 blot,vec4 micro,float bank){
    vec2 flow=vec2(p.x*.032+moment*.016,p.y*.181);
    float a=grain(flow).r;
    float ripple=step(.66,a+micro.b*.21-.058);
    vec2 uv=tile*vec2(.731,1.21);
    uv.x+=ripple*.018;
    vec3 lake=texture(ice,uv).rgb*vec3(.916,1.056,1.11);
    lake=mix(lake,vec3(.123,.316,.397),.295+.146*step(.43,blot.r));
    lake=mix(lake,vec3(.584,.798,.808),.461*step(2.871,bank)+ripple*.204);
    lake+=vec3(.265,.227,.143)*step(.695,a)*step(.68,micro.r);
    return lake;
}
void fragment(){
    // Each pigment cluster is fixed in world space. The lit surface receives
    // true shadows, while the silhouette and paths align with walk() and cast().
    vec2 loc=vec2(P.x,-P.z);
    vec2 p=(floor(loc*vec2(20.,10.))+.5)/vec2(20.,10.);
    vec2 rough=(floor(p*vec2(4.,3.))+.5)/vec2(4.,3.);
    vec4 blot=grain(rough*.046+vec2(.071,.783));
    vec4 summit=grain(rough*.015);
    vec4 micro=grain(p*.139);
    float cloud=grain(p*.025+vec2(.0021*moment,.38)).r;
    float pattern=.473*blot.r+.277*summit.r+.25*micro.r;
    vec2 tile=p*vec2(20.,10.)/256.;
    vec3 pigment=texture(bed,tile).rgb;
    vec3 stone=texture(road,tile).rgb;
    vec2 plaza=p-altar;
    float r=length(plaza);
    float age=(blot.g-.5)+.471*(micro.b-.5);
    vec3 relief=texture(watershed,(p+vec2(half_map))/(2.*half_map)).rgb;
    float lane=(relief.g-.5)*8.;
    float depth=(relief.r-.5)*10.;
    float orchard=smoothstep(.501,.84,relief.b);
    float court=1.-smoothstep(.19,.494,relief.b);
    float track=clamp(.25+.75*smoothstep(-.89,.67,lane+.37*age),.0,1.);
    track*=smoothstep(-1.5,-.13,lane+.14*age);
    float step_edge=1.-smoothstep(.03,.42,abs(lane+.14*age));
    float thinned=.287+.713*step(.456,pattern);
    float bare=max(court*.683,track*.763)*thinned;
    float sky=smoothstep(.31,.739,cloud+.052*age);
    float a=atan(plaza.y,plaza.x)/6.283185;
    float bank=3.73-depth;
    if(portrait>.5){
        court=1.-smoothstep(7.39,8.18,r+1.18*age);
        float trail_x=abs(p.x+.89+.81*sin(.19*p.y)+.741*(blot.r-.51));
        track=1.-smoothstep(1.392,3.16,trail_x+.861*age);
        bare=max(court*.609,track*.659)*thinned;
        depth=-6.;
        bank=10.;
        orchard=.0;
        step_edge=.0;
    }
    vec3 pale=vec3(.889,.923,.901);
    vec3 col=vec3(.5);
    vec3 acid=mix(vec3(.249,.332,.388),vec3(.763,.57,.297),step(.529,blot.g));
    float carving=.0;
    float light=0.;
    if(district==0){
        col=mix(mix(pigment,pale,.42),stone,bare);
        col*=1.-.052*step(.53,pattern)-.071*step(.62,pattern);
        col+=step(pattern,.415)*vec3(.042,.038,.026);
        carving=roundel(r,a);
        col*=mix(vec3(.863,.924,.976),vec3(1.078,1.034,.956),sky);
    }else if(district==1){
        // Rutted paths and broken stepping stones beneath dappled bamboo.
        float path=max(track,court*.43);
        vec3 grass=mix(pigment,vec3(.558,.685,.577),.55);
        grass*=mix(vec3(.726,.826,.903),vec3(1.144,1.137,1.009),smoothstep(.304,.659,blot.g+.054*age));
        vec3 worn=stone*vec3(1.167,1.136,.987);
        float slabs=step(.039,abs(fract(p.y*.91+.069*age)-.5))*step(.441,pattern);
        vec3 earth=mix(worn,vec3(.811,.782,.612),.817-.687*slabs);
        col=mix(grass,earth,path*(.674+.24*step(.442,pattern)));
        float reed=abs(fract((p.x-p.y*.42)*.076+.034*cloud+moment*.00081)-.5);
        float sun=sky*.486+smoothstep(.515,.674,blot.r+.136*micro.b)*.383+step(.407,reed)*.231;
        col*=mix(vec3(.868,.954,1.),vec3(1.19,1.092,.98),sun);
        acid=mix(vec3(.211,.411,.321),vec3(.787,.732,.435),step(.546,blot.g));
        carving=petals(r,a)*step(.458,pattern);
    }else if(district==2){
        // Long afternoon shadows, terraced scree and a winding ochre trail.
        float earthway=max(court,track);
        vec3 rust=mix(pigment,vec3(.914,.747,.537),.56);
        float ridge=step(.491,summit.g)*step(.115,abs(fract((rough.y+.27*rough.x)*.296)-.5));
        vec3 scree=mix(stone,vec3(.964,.819,.641),.589)*(1.-.063*ridge);
        col=mix(rust,scree,earthway*(.51+.416*step(.531,pattern)));
        col*=mix(vec3(.809,.765,.816),vec3(1.116,1.085,.954),sky);
        col+=vec3(.097,.062,.012)*step(.652,blot.r+.031*age);
        acid=mix(vec3(.534,.281,.199),vec3(.961,.753,.348),step(.548,micro.g));
        carving=lattice(plaza,.0)*step(.421,pattern);
    }else if(district==3){
        // The old ferry lies below broad causeways. Dry reed islands
        // carry the willows. Open water is confined to the watershed.
        vec3 meadow=mix(pigment,vec3(.652,.712,.549),.59);
        meadow*=mix(vec3(.806,.909,.923),vec3(1.082,1.069,.994),sky);
        vec3 causeway=mix(stone,vec3(.849,.793,.607),.641);
        col=mix(meadow,causeway,max(track,court)*(.714+.221*step(.50,pattern)));
        carving=petals(r,a);
        acid=mix(vec3(.138,.433,.44),vec3(.953,.807,.553),step(.506,blot.g));
    }else if(district==4){
        // Wet ritual stone. A bright strip slides through each puddle
        // separately from the slate seams and the static lamp reflections.
        float glaze=grain(vec2(p.x*.039+moment*.003,p.y*.154)).r;
        float wet=step(.525,pattern-.05*age);
        vec3 slate=mix(pigment,vec3(.467,.536,.611),.416);
        col=mix(slate,slate*vec3(.716,.863,.9),wet);
        col+=vec3(.131,.154,.183)*wet*step(.517,glaze);
        col+=vec3(.071,.059,.04)*max(court,track);
        col+=vec3(.39,.31,.191)*wet*step(.72,glaze+.134*micro.b);
        carving=lattice(plaza,.0)+roundel(r*.654,a)*.748;
        acid=mix(vec3(.121,.223,.292),vec3(.839,.673,.451),step(.411,blot.g));
        light=storm*(.32+wet*.581);
    }else{
        // Veins of glacial blue peeking through the windswept snow.
        float snowpack=smoothstep(.422,.581,pattern+.077*age);
        vec3 frost=mix(pigment,vec3(.503,.677,.783),.254);
        frost+=vec3(.076,.194,.164)*step(.693,micro.g)*step(.563,cloud);
        vec3 crust=mix(vec3(.854,.887,.929),stone,.187);
        col=mix(frost,crust,snowpack*.864);
        col*=mix(vec3(.784,.874,.912),vec3(.95,1.036,1.074),sky);
        col+=vec3(.083,.057,.124)*step(.578,blot.b+.14*cloud);
        carving=flake(a,r);
        acid=mix(vec3(.276,.366,.58),vec3(.739,.967,.984),step(.465,blot.g));
    }
    // The six maps share gate and bridge foundations but have independent
    // paths, forest margins, catchments and channel widths. A wet ford over
    // an inked road shows flat stones under ankle-deep water.
    if(portrait<.5){
        float floor_detail=step(.37,blot.g)*step(.296,micro.b);
        float dapple=smoothstep(.42,.63,blot.r+.16*(micro.g-.5));
        float woodland=orchard*(1.-max(court,track))*(.61+.39*dapple);
        if(district==0){
            col=mix(col,col*vec3(.769,.867,.961),woodland);
            col+=vec3(.132,.127,.103)*step_edge*floor_detail;
        }else if(district==1){
            float canopy=grain(p*.117+vec2(.0018*moment,.0)).r;
            float shade=smoothstep(.39,.75,canopy+.23*(summit.r-.45));
            col=mix(col,col*mix(vec3(.873,.968,.919),vec3(.516,.739,.733),shade),woodland);
            col+=vec3(.121,.143,.082)*step_edge*floor_detail;
        }else if(district==2){
            float shelf=abs(fract((rough.y+rough.x*.44+summit.r*9.)*.194)-.5);
            col=mix(col,col*vec3(1.032,.771,.64),woodland);
            col-=vec3(.187,.114,.071)*step_edge*(1.-floor_detail);
            col-=vec3(.132,.092,.071)*(1.-smoothstep(.024,.081,shelf))*(1.-max(track,court));
        }else if(district==3){
            col=mix(col,col*vec3(.709,.839,.788),woodland);
            col+=vec3(.122,.126,.086)*step_edge*floor_detail;
        }else if(district==4){
            float inlay=stroke(lane-.237,.115)+stroke(lane+.196,.074);
            float moat=stroke(relief.b-.39,.021)+stroke(relief.b-.277,.019);
            col=mix(col,col*vec3(.761,.863,.894),woodland);
            col=mix(col,vec3(.891,.64,.292),sat(inlay*.734+moat)*(.44+.49*floor_detail));
            col+=vec3(.077,.083,.092)*track;
        }else{
            col=mix(col,col*vec3(.821,.897,1.091),woodland);
            col=mix(col,stone*vec3(1.136,1.173,1.21),track*(.366+.414*floor_detail));
            col+=vec3(.153,.221,.277)*step_edge*floor_detail;
        }
    }
    if(bank<4.81){
        float shallow=1.-smoothstep(.87,2.82,depth);
        float surf=stroke(depth-.083+.196*age,.102)+stroke(depth-.476+.167*age,.058);
        float wet_edge=smoothstep(-1.08,.0,depth+.28*age);
        vec3 lake=current(p,tile,blot,micro,bank);
        vec3 bed_col=stone;
        if(district==0){
            bed_col=vec3(.753,.871,.896);
        }else if(district==1){
            lake*=vec3(.693,1.13,.961);
            bed_col=vec3(.576,.736,.539);
        }else if(district==2){
            lake*=vec3(1.421,.99,.714);
            bed_col=vec3(.882,.608,.368);
        }else if(district==3){
            lake=mix(lake,pigment,.324);
            lake*=vec3(.912,1.168,1.064);
            bed_col=vec3(.627,.795,.657);
        }else if(district==4){
            lake*=vec3(.724,.878,.991);
            bed_col=vec3(.553,.587,.613);
            surf+=stroke(depth+.52,.106);
        }else{
            lake=mix(lake,pigment,.229);
            lake*=vec3(.769,1.062,1.129);
            bed_col=vec3(.673,.862,1.);
            surf+=stroke(depth-.813+.23*age,.081);
        }
        if(district==0 || district==5){
            // Solid ice in the two winter passes. The wind skims a stationary
            // hairline fracture pattern. No moving water ripples under ice.
            vec3 veins=texture(crystal,tile*vec2(.794,1.12)).rgb;
            float glitter=step(.687,blot.r+.206*micro.g);
            float band=dot(p,vec2(.763,.539))+.913*blot.g;
            float frost=step(.74,fract(band*.286))*step(.591,summit.r+.28*micro.r);
            vec3 crystal_color=district==0?vec3(.181,.491,.667):vec3(.219,.572,.755);
            lake=mix(crystal_color,veins,.467+.177*step(.53,summit.g));
            lake+=vec3(.116,.183,.221)*glitter+vec3(.088,.093,.056)*frost;
            surf+=stroke(depth-.321+.27*age,.082);
        }
        vec3 shore=mix(col*.772,bed_col,step(.451,pattern)*.734);
        float flecks=step(.528,blot.r)*step(.55,micro.g);
        lake=mix(lake,bed_col,shallow*(.263+.157*flecks));
        lake+=sun_hue*sat(surf)*(.183+.241*flecks);
        if(track>.037 && depth>.0 && district>0 && district<5){
            vec2 block=vec2(p.x*.739+floor(p.y*.878)*.5,p.y*.878);
            vec2 side=abs(fract(block)-.5);
            float step_slab=1.-smoothstep(.35,.453,max(side.x,side.y)+.046*age);
            lake=mix(lake,mix(stone,bed_col,.391),step_slab*track*shallow*(.53+.42*step(.32,pattern)));
        }
        col=mix(col,shore,wet_edge);
        col=mix(col,lake,smoothstep(-.042,.14,depth+.11*age));
    }
    if(abs(p.x+.94)<3.76&&abs(p.y-bridge_y)<5.95)col*=.788;
    if(portrait<.5)carving*=smoothstep(-.5,.49,court)*(1.-smoothstep(-.316,.221,depth));
    col=mix(col,acid,sat(carving)*(.194+.337*step(.421,pattern)));
    col*=mix(vec3(1.),vec3(.573,.768,.894),dusk);
    // A snow-cracked eave and the misty drop beyond the playable rim.
    // The narrow brass joint follows the same line as player confinement.
    float border=max(abs(loc.x),abs(loc.y))-border_limit;
    if(portrait<.5 && border> -1.55){
        float across=abs(loc.x)>abs(loc.y)?p.y:p.x;
        float ledge=smoothstep(-.96,-.61,border+.23*age);
        float seam=abs(fract(across*.648+.211)-.5);
        float joint=smoothstep(.43,.469,seam);
        vec3 granite=mix(vec3(.184,.253,.267),stone,.474+.218*blot.g);
        granite*=1.-.246*joint;
        col=mix(col,granite,ledge);
        col=mix(col,vec3(.914,.726,.397),.721*stroke(border+.12,.062)*(1.-joint));
        float abyss=smoothstep(.0,.23,border);
        vec3 ledge_color=mix(vec3(.056,.104,.131),sky_hue,.214+.157*summit.g);
        ledge_color+=vec3(.183,.178,.149)*sky*smoothstep(.5,7.,border);
        col=mix(col,ledge_color,abyss);
    }
    col=air(col,p,0.,.514);
    float flash=flare_amount*(1.-smoothstep(.138,8.71,distance(p,flare)));
    EMISSION=col*vec3(.659,.721,.823)+vec3(.49,.32,.102)*flash+vec3(.148,.194,.254)*light;
    ALBEDO=col*vec3(.359,.284,.176);
}
