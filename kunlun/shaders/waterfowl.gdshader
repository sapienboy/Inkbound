shader_type spatial;
render_mode unshaded,cull_disabled,blend_mix,depth_draw_never;
uniform sampler2D poses : source_color,filter_nearest,repeat_disable;
varying vec4 bird;
void vertex(){bird=INSTANCE_CUSTOM;}
void fragment(){
    vec4 ink=texture(poses,(UV+bird.xy)/vec2(6.,2.));
    if(ink.a<.5)discard;
    vec3 tone=mix(ink.rgb,vec3(.721,.842,.814),bird.w*.53);
    ALBEDO=tone*vec3(.984,1.011,.957);
    ALPHA=bird.z;
}
