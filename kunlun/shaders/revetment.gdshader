shader_type spatial;
render_mode cull_disabled,ambient_light_disabled,specular_disabled;
#include "res://shaders/pigment.gdshaderinc"
void fragment(){
    vec2 cell=floor(vec2(P.x,-P.z)*vec2(20.,10.));
    vec2 location=cell/vec2(20.,10.);
    float row=UV2.y;
    float block=UV2.x;
    vec2 cut=UV;
    vec4 rock=grain(cell*vec2(.0069,.013));
    vec4 grain_map=grain(cell*.0374);
    float pits=(rock.r-.5)*.76+(grain_map.g-.5)*.21;
    vec3 light=normalize(vec3(-.624,.869,-.135));
    float sun=clamp(dot(normalize(N),light)*.427+.769,.371,1.19);
    vec3 stone=vec3(.357,.416,.409);
    vec3 cap=vec3(.663,.728,.722);
    if(district==1){stone=vec3(.179,.281,.257);cap=vec3(.421,.503,.391);}
    if(district==2){stone=vec3(.387,.288,.214);cap=vec3(.719,.513,.307);}
    if(district==3){stone=vec3(.238,.151,.131);cap=vec3(.604,.386,.223);}
    if(district==4){stone=vec3(.175,.237,.282);cap=vec3(.439,.522,.589);}
    if(district==5){stone=vec3(.251,.397,.534);cap=vec3(.649,.819,.881);}
    vec3 color=mix(stone,cap,.18+.333*block+floor(pits*8.)*.081);
    float joint=step(.938,abs(cut.x-.5)*2.+.09*pits);
    float chip=step(.639,grain_map.r+.32*rock.g);
    if(row<.5)color=stone*(.664+.144*block);
    else if(row<1.5)color=cap*(.946+.084*chip);
    else if(row<2.5){
        float crack=step(.971,1.-abs(cut.x-.15-.44*cut.y-.37*pits))*step(.647,block);
        color-=vec3(.134,.099,.067)*crack;
        if(district==0||district==5){
            float snow=step(.463,rock.r+.167*pits+.09*block);
            color=mix(color,vec3(.794,.893,.907),snow*.863);
        }
        if(district==2||district==4){
            float fillet=step(.841,cut.y)*step(cut.y,.928);
            color=mix(color,vec3(.741,.507,.239),fillet*.684);
        }
        if(district==3){
            float grain_line=step(.941,fract(cut.y*3.+.235*pits));
            color=mix(color,stone*.76,grain_line*.613);
            if(abs(cut.x-.23)<.041&&abs(cut.y-.23)<.07)color=vec3(.856,.657,.337);
        }
    }else if(row<3.5)color=stone*.697;
    else if(row<4.5)color=stone*(.896+pits*.397);
    else if(row<5.5){
        // The seal is visible where the tall painted landmark is washed
        // away. Use broken weathered lines, below combat warning value.
        vec2 q=(floor(cut*20.)+.5)*.05;
        float radius=length(q);
        float a=atan(q.y,q.x);
        vec2 tile=vec2(q.x*.591+floor(q.y*1.09)*.5,q.y*1.09);
        float seam=step(.463,max(abs(fract(tile.x)-.5),abs(fract(tile.y)-.5)));
        float arc=step(abs(radius-1.982),.041)+step(abs(radius-2.146),.034);
        float petals=abs(sin(a*(district==0?3.:district==2?5.:4.)));
        float motif=step(abs(radius-(.49+1.267*petals)),.041);
        if(district==4)motif=step(abs(max(abs(q.x),abs(q.y))-1.226),.057);
        if(district==5)motif=step(abs(length(q*vec2(.69,1.28))-.987),.045);
        vec3 metal=district==0||district==5?vec3(.622,.787,.832):vec3(.762,.538,.312);
        color=mix(stone,cap,.168+.181*pits);
        color*=1.-seam*.146;
        color=mix(color,metal,clamp(motif+arc,.0,1.)*(.266+.324*chip));
        joint=.0;
    }
    else if(row<6.5){color=vec3(.277,.178,.119)+.11*block;joint=.0;}
    else{color=vec3(.577,.397,.215)*(.974+.51*pits);joint=.0;}
    color*=1.-.456*joint;
    color*=sun*(.975+.11*pits);
    color=air(color,location,P.y,.921);
    color*=mix(vec3(1.),vec3(.657,.823,.946),dusk);
    EMISSION=color*.696;
    ALBEDO=color*.324;
}
