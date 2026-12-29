shader_type spatial;
render_mode cull_disabled,ambient_light_disabled,specular_disabled;
uniform sampler2D tiles : source_color,filter_nearest,repeat_disable;
uniform float dusk;
uniform vec2 eye;
varying vec4 tint;
varying vec2 loc;
void vertex(){
    tint=INSTANCE_CUSTOM;
    loc=MODEL_MATRIX[3].xz*vec2(1.,-1.);
}
void fragment(){
    vec2 page=(UV+vec2(tint.y,tint.x))/6.;
    vec4 color=texture(tiles,page);
    if(color.a<.5)discard;
    float mist=smoothstep(7.,25.,length(loc-eye));
    vec3 pigment=color.rgb*mix(vec3(.995,.985,.933),vec3(.625,.771,.934),dusk);
    pigment=mix(pigment,vec3(.467,.588,.641),mist*.561);
    ALPHA=tint.z;
    EMISSION=pigment*.691;
    ALBEDO=pigment*vec3(.309,.317,.322);
}
void light(){DIFFUSE_LIGHT+=vec3(1.)*ATTENUATION;}
