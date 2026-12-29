shader_type spatial;
render_mode cull_disabled,ambient_light_disabled,specular_disabled;
uniform vec2 altar;
uniform float bridge_y;
uniform vec2 flare;
uniform float flare_amount;
#include "res://shaders/pigment.gdshaderinc"
float ray(vec2 p,float n,float a){
    return abs(fract((atan(p.y,p.x)+a)*n/6.283185+.5)-.5)*6.283185*length(p)/n;
}
float sigil(vec2 p,float age){
    float r=length(p)+age*.034;
    float a=atan(p.y,p.x)/6.283185;
    float line=soft(r-4.72,.042)+soft(r-4.86,.015)+soft(r-6.34,.026)+soft(r-6.48,.061);
    float q=abs(fract(a*8.+.5)-.5);
    float trim=step(q,.29);
    float bit=mod(floor(a*8.+.5)+8.,8.);
    float broken=step(.027,q);
    line+=trim*soft(r-5.21,.069)*max(broken,step(.5,mod(bit,2.)));
    line+=trim*soft(r-5.54,.072)*max(broken,step(2.,mod(bit,4.)));
    line+=trim*soft(r-5.87,.071)*max(broken,step(4.,bit));
    line+=soft(r-4.031-.263*cos(a*50.2655),.021);
    line+=soft(r-4.358-.267*cos(a*50.2655),.014);
    line+=soft(r-6.224,.101)*soft(ray(p,64.,.0),.021);
    return sat(line);
}
void fragment(){
    vec2 p=vec2(P.x,-P.z);
    vec4 base=grain(p*.016);
    vec4 wash=grain(p*.044+base.rg*.041);
    vec2 shift=wash.rg-.5;
    vec4 stain=grain(p*.088+shift*.053);
    vec4 fiber=grain(p*vec2(.23,.469)+shift*.063);
    float age=(wash.b-.5)+.38*(stain.b-.5);
    float snow=.159*base.r+.365*wash.r+.324*stain.r+.152*fiber.b;
    vec2 disk=p-altar;
    float r=length(disk);
    float court=1.-smoothstep(7.77,8.54,r+.21*age);
    float path=1.-smoothstep(1.88,4.17,abs(p.x+.91+sin(p.y*.22)*.871+shift.x*1.073));
    float wear=smoothstep(.179,.668,snow+stain.r*.26);
    float paving=soft(abs(fract((r+age*.046)*.69+.08)-.5),.026);
    paving+=soft(ray(disk+shift*.047,8.+floor(r*.618)*8.,.249*floor(r*.69+.58)),.019);
    paving*=court*smoothstep(1.11,3.,r);
    float ground_wet=smoothstep(.461,.676,wash.g+stain.g*.18-.09);
    vec3 ground=mix(vec3(.916,.937,.901),vec3(.563,.66,.70),smoothstep(.174,.868,snow));
    ground-=wear*(court*.056+path*.067+.044*ground_wet)*vec3(.948,1.,.996);
    ground-=sat(paving)*wear*.121;
    float crack=soft(stain.g-.596,.009)*smoothstep(.432,.697,fiber.b);
    ground-=.045*crack*ground_wet;
    ground+=.051*step(.69,fiber.b)*wear;
    float glyph=sigil(disk,age)*smoothstep(.17,.621,snow);
    ground=mix(ground,vec3(.233,.288,.296),glyph*.62);
    ground=mix(ground,vec3(.816,.585,.285),glyph*smoothstep(.51,.698,stain.r)*.89);
    float river=abs(p.y-bridge_y+1.487*sin(p.x*.099)+shift.x*1.11);
    float bank=1.-smoothstep(3.12,4.53,river+.41*age);
    float ice=(1.-smoothstep(3.,3.64,river+.272*age))*(1.-court);
    vec3 lake=mix(vec3(.174,.333,.389),vec3(.477,.663,.691),.64*base.g+.39*wash.r);
    lake+=vec3(.26,.237,.197)*soft(stain.r-.509,.009)*ground_wet;
    lake+=vec3(.166,.209,.198)*smoothstep(.651,.855,fiber.b+shift.x*.281);
    lake+=vec3(.251,.243,.187)*smoothstep(2.14,3.4,river);
    ground-=bank*.174*(1.-court);
    ground=mix(ground,lake,ice);
    ground-=smoothstep(.612,.739,wash.r)*smoothstep(.475,.65,stain.b)*.064;
    float cloud=grain(vec2((p.x+p.y*.82)*.042-moment*.0019,p.y*.0153)).r;
    ground=mix(ground,ground*vec3(.804,.9,.951),smoothstep(.354,.649,cloud)*.747);
    ground=mix(ground,ground*vec3(1.086,1.028,.922),season);
    ground=mix(ground,ground*vec3(.572,.719,.844),dusk);
    vec3 base_col=air(ground,p,.0,.687);
    float burst=flare_amount*(1.-smoothstep(.13,9.6,length(p-flare)));
    EMISSION=base_col*vec3(.661,.725,.789)+vec3(.427,.28,.082)*burst;
    ALBEDO=base_col*vec3(.366,.28,.211);
}
