shader_type spatial;
render_mode cull_disabled,unshaded,depth_draw_never;
varying vec2 step_data;
void vertex(){step_data=INSTANCE_CUSTOM.xy;}
float dash(vec2 point,float size){
    return 1.-smoothstep(size-.019,size+.026,length(point));
}
void fragment(){
    vec2 q=UV-.5;
    float u=step_data.x;
    float type=step_data.y;
    float fade=1.-smoothstep(.282,1.,u);
    float ink=.0;
    vec3 dye=vec3(.121,.273,.427);
    if(type<1.5){
        float boot=dash((q-vec2(.083,.0))*vec2(.641,1.),.113);
        float heel=dash((q+vec2(.16,.0))*vec2(1.,.896),.088);
        ink=max(boot,heel)*.614;
        if(type>.5){
            dye=vec3(.843,.977,1.);
            float scratch=step(.196,abs(q.y))*step(abs(q.y),.267)*step(abs(q.x+.09),.233);
            ink+=scratch*.771*(1.-u);
        }
    }else if(type<2.5){
        float angle=atan(q.y,q.x);
        float r=length(q);
        float edge=.452*pow(u,.724);
        float gap=.466+.534*smoothstep(-.486,.112,sin(angle*3.+u*1.284));
        float first=1.-smoothstep(.004,.022,abs(r-edge+.009*sin(angle*5.)));
        float second=1.-smoothstep(.002,.013,abs(r-edge*.687));
        float spray=step(.846,sin(angle*7.+u))*(1.-smoothstep(.009,.027,abs(r-.336*sin(u*3.142))));
        dye=vec3(.752,.973,.981);
        ink=(first*.774+second*.298+spray*.711)*gap;
    }else{
        float term=sin(u*3.14159265);
        q.x+=u*.157;
        float a=dash((q-vec2(.0,.192*u))*vec2(.416,1.),.055);
        float b=dash((q-vec2(-.067,-.261*u))*vec2(.418,.793),.047);
        ink=(a+b)*term;
        dye=type<3.5?vec3(.172,.395,.212):vec3(.853,.368,.124);
    }
    ALBEDO=dye;
    ALPHA=clamp(ink*fade,.0,1.);
}
