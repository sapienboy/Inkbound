shader_type spatial;
render_mode cull_disabled,ambient_light_disabled,specular_disabled;
uniform sampler2D sheet : source_color,repeat_disable,filter_nearest;
uniform vec2 frame_size;
uniform float dusk;
uniform vec2 flare;
uniform float flash;
varying vec2 at;
varying vec2 fx;
varying vec3 wp;
void vertex(){
    at=(INSTANCE_CUSTOM.xy+UV)*frame_size;
    wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    fx=INSTANCE_CUSTOM.zw;
}
void fragment(){
    vec4 pix=texture(sheet,at);
    if(pix.a<.51)discard;
    vec3 c=pix.rgb;
    if(fx.y>2.5){
       float progress=fx.y-3.;
       if(fract(52.98*fract(dot(floor(FRAGCOORD.xy*.5),vec2(.06711,.005837))))>progress)discard;
       c=mix(vec3(.166,.078,.142),vec3(.855,.217,.156),c.g);
    }else if(fx.y>1.5){
        c=mix(c,vec3(.268,.748,.81),.45);
    }else if(fx.y>.5){
        c=mix(c,vec3(.671,.175,.115),.37);
        if(pix.r>.57)c=vec3(.972,.702,.351);
    }
    c*=mix(vec3(1.),vec3(.811,.912,1.032),dusk);
    c+=vec3(.39,.235,.107)*(1.-smoothstep(.166,8.8,distance(vec2(wp.x,-wp.z),flare)))*flash;
    c=mix(c,vec3(1.,.938,.757),fx.x*.878);
    EMISSION=c*vec3(.812,.857,.884);
    ALBEDO=c*vec3(.226,.164,.122);
}
void light(){ DIFFUSE_LIGHT+=vec3(1.)*ATTENUATION; }
