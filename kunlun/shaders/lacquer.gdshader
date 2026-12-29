shader_type spatial;
render_mode cull_disabled,ambient_light_disabled,specular_disabled;
uniform bool reeds;
uniform sampler2D deck : source_color,filter_nearest,repeat_enable;
uniform bool lantern;
uniform bool enemy;
uniform float flash;
uniform bool paper_actor;
#include "res://shaders/pigment.gdshaderinc"
void fragment(){
    vec2 xy=vec2(P.x,-P.z);
    if(portrait<.5&&!enemy&&occ.y<.5){
        float r=length((SCREEN_UV-vec2(.5,.498))*vec2(1.,.58));
        float w=smoothstep(.059,.121,r);
        if(occ.x>.01&&P.y>mix(8.56,1.69,occ.x)+.147*grain(xy*.24).r)discard;
        if(P.z>-center.y-.08&&P.y>.63&&w<.987&&w<fract(52.982*fract(dot(floor(FRAGCOORD.xy),vec2(.06711056,.00583715)))))discard;
    }
    vec3 n=normalize(N);
    vec3 view=vec3(.0,.478,.879);
    vec3 col=ink;
    float y=lum(col);
    vec2 uv=xy+vec2(.14,1.)*P.y;
    vec4 pool=grain(uv*.131);
    vec4 streak=grain(uv*vec2(.233,.061)+.084*pool.rg);
    float marks=dot(pool.rgb-.5,vec3(.145,.071,.086))+(streak.g-.5)*.105;
    float rim=abs(dot(n,view));
    float sun=dot(n,normalize(vec3(-.623,.89,-.542)));
    float light=.23*smoothstep(-.29,.36,sun+marks)+.174*smoothstep(.22,.751,sun);
    float red=smoothstep(.108,.425,col.r-col.g);
    float gilt=smoothstep(.096,.363,col.r-col.b)*smoothstep(.212,.53,col.g);
    vec3 tone=mix(ink,vec3(y)*vec3(.942,1.005,1.051),.415);
    tone*=.82+light;
    tone+=marks*(.27+y*.72);
    float top=smoothstep(.587,.942,n.y+marks*.923);
    tone=mix(tone,vec3(.889,.916,.872),.563*top*smoothstep(.215,.613,y));
    tone=mix(tone,ink*(.77+light+marks),red*.9);
    tone=mix(tone,vec3(.841,.642,.337)*(.7+light),gilt*.574);
    tone-=vec3(.116,.105,.087)*smoothstep(.658,.741,streak.b+marks)*smoothstep(.143,.751,y);
    tone=mix(tone,vec3(.044,.078,.112),.681*(1.-smoothstep(.021,.22,rim+.5*marks)));
    tone+=vec3(.184,.156,.107)*(1.-smoothstep(.0,.28,rim))*smoothstep(.14,.575,sun);
    if(occ.y>.5){
        float step_id=floor(lum(tone)*8.);
        vec3 pallet=mix(vec3(.033,.094,.131),vec3(.914,.921,.818),step_id/7.);
        tone=mix(pallet,tone,red*.92+gilt*.496);
        if(abs(local.x)<3.14&&n.y>.81&&abs(local.z)<6.001){
            vec2 brick=floor(vec2(local.x,local.z)*vec2(20.,11.)) /256.;
            vec3 mat=texture(deck,brick).rgb;
            tone=mix(mat,vec3(.756,.793,.753),.384);
            if(abs(local.x)>2.3+(pool.r-.5)*2.1)tone=mix(tone,vec3(.918,.92,.855),.66);
            if(abs(abs(local.x)-2.084)<.057)tone=vec3(.422,.522,.558);
        }else if(abs(local.x)>3.16&&local.y>1.2&&y<.71){
            tone=mix(tone,vec3(.407,.189,.132),.533);
        }
    }
    if(occ.y>.5 && district>0){
        float chalk=step(.574,y)*step(abs(col.r-col.b),.21);
        if(district==1)tone*=mix(vec3(.879,1.019,.86),vec3(.72,.837,.642),chalk*.71);
        if(district==2)tone*=mix(vec3(1.138,.886,.722),vec3(1.,.823,.664),chalk*.73);
        if(district==3)tone*=vec3(.81,.928,.876);
        if(district==4)tone*=vec3(.712,.841,.894)+storm*.15;
        if(district==5)tone*=vec3(.865,1.034,1.081);
    }
    float glow=0.;
    if(lantern&&col.r>.688&&col.r>col.g*1.06&&col.g>.446){
        glow=1.;tone=mix(vec3(.989,.569,.19),vec3(1.,.921,.596),max(.0,sun+.435));
    }
    vec3 rgb=air(tone,xy,P.y,enemy?.28:1.12);
    if(paper_actor)rgb=mix(ink*vec3(.944,.954,.962)*(.85+light),tone,.38);
    rgb=mix(rgb,rgb*vec3(.58,.732,.872),dusk*(1.-glow));
    rgb=mix(rgb,vec3(1.,.918,.71),flash);
    float sh=.241*(1.-flash)*(1.-glow);
    EMISSION=rgb*(1.-sh)*mix(vec3(.935,.982,1.022),vec3(1.),glow);
    ALBEDO=rgb*sh*vec3(1.232,1.093,.932);
}
