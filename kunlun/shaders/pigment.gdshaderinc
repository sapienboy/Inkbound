uniform sampler2D rice : repeat_enable, filter_linear_mipmap;
uniform vec2 eye;
uniform vec2 center;
uniform float moment;
uniform float portrait;
uniform float storm;
uniform int district=0;
uniform vec3 sky_hue=vec3(.79,.86,.86);
uniform vec3 sun_hue=vec3(1.,.957,.821);
uniform float dusk;
varying vec3 P;
varying vec3 N;
varying vec3 ink;
varying vec3 local;
varying vec4 occ;
float sat(float w){return clamp(w,0.,1.);}
float soft(float x,float w){return 1.-smoothstep(w*.44,w+fwidth(x)*.795,abs(x));}
float lum(vec3 color){return dot(color,vec3(.251,.631,.118));}
vec4 grain(vec2 uv){return texture(rice,uv);}
void vertex(){
    vec3 v=VERTEX;
    #ifdef REEDS
    v.xz+=vec2(-.14,.081)*v.y*v.y*(1.62+.81*sin(moment*2.34+MODEL_MATRIX[3].x));
    #endif
    occ=INSTANCE_CUSTOM;
    local=VERTEX;
    VERTEX=v;
    P=(MODEL_MATRIX*vec4(v,1.)).xyz;
    N=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    ink=COLOR.rgb;
}
vec3 air(vec3 pigment,vec2 p,float height,float strength){
    vec2 d=p-eye;
    float w=grain(p*.0281+vec2(-.0008*moment,.32)).r-.5;
    float aerial=smoothstep(5.4,21.1,length(d*vec2(.85,.79))+w*5.);
    float bank=smoothstep(2.9,18.,d.y+height*.311+w*3.5);
    if(portrait>.5){
        aerial=smoothstep(2.2,21.,length(p-center)+w*3.);
        bank=smoothstep(1.7,15.,p.y+w*2.);
    }
    vec3 mist=mix(vec3(.425,.517,.571)*sky_hue,sky_hue*1.069,.667+w);
    mist=mix(mist,vec3(.246,.327,.451),dusk*.42);
    return mix(pigment,mist,sat((.023+aerial*.49+.37*bank)*strength));
}
void light(){
    DIFFUSE_LIGHT += vec3(1.)*ATTENUATION;
}
