shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform sampler2D paper : source_color,filter_nearest,repeat_disable;
uniform float bustle;
uniform bool mist=false;
varying vec4 mark;
void vertex(){mark=INSTANCE_CUSTOM;}
void fragment(){
    vec2 cell=vec2(mod(mark.x,4.),floor(mark.x*.25));
    // Each small motif is drawn on a 64 px cell. Trim empty margins
    // before rasterization, especially for the thin streams of rain.
    vec2 pos=(UV-.5)*mark.w+.5;
    vec2 uv=mist?vec2(UV.x,(UV.y+mark.x)*.5):(pos+cell)/vec2(4.,3.);
    vec4 ink=texture(paper,uv);
    if(ink.a<.1)discard;
    float d=length((SCREEN_UV-vec2(.5,.47))*vec2(1.,.5625));
    float spare=mist?smoothstep(.168,.474,abs(SCREEN_UV.y-.5)):smoothstep(.058,.146,d);
    ALBEDO=mist?mix(ink.rgb*vec3(.961,1.002,1.114),vec3(.693,.784,.928),.49):ink.rgb*mark.z;
    ALPHA=ink.a*mark.y*spare*(1.-bustle*.47);
}
