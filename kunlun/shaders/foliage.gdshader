shader_type spatial;
render_mode cull_disabled,ambient_light_disabled,specular_disabled;
uniform sampler2D art : source_color,filter_nearest,repeat_disable;
uniform vec2 grid;
uniform vec2 care;
uniform float evening;
uniform vec2 fire;
uniform float strength;
uniform float pitch;
uniform float time_s;
uniform bool hanging;
uniform bool portrait_mode;
uniform bool tree;
varying vec4 shade;
varying vec3 w;
varying vec2 world_anchor;
void vertex(){
    w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float adjust=max(0.,.023-w.y);
    w.y+=adjust;
    w.z+=adjust*pitch;
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(w,1.);
    world_anchor=MODEL_MATRIX[3].xz;
    shade=INSTANCE_CUSTOM;
}
float y(vec3 c){return dot(c,vec3(.25,.64,.11));}
void fragment(){
    vec2 uv=UV;
    vec4 painted=texture(art,uv);
    if(painted.a<.51)discard;
    vec2 loc=vec2(w.x,-w.z);
    vec2 foot=vec2(world_anchor.x,-world_anchor.y);
    vec2 rel=foot-care;
    float contact=length((SCREEN_UV-vec2(.5,.486))*vec2(1.,.61));
    if(shade.x>.001&&uv.y<shade.x){
        float soft=(shade.x-uv.y)*77.;
        if(fract(dot(floor(uv*grid),vec2(.613,.377)))<soft)discard;
    }
    if(!portrait_mode&&foot.y<care.y+.08 && contact<.125&&uv.y<.861){
        float cut=smoothstep(.051,.125,contact);
        if(cut<fract(52.982*fract(dot(floor(uv*grid),vec2(.06711056,.00583715)))))discard;
    }
    vec3 color=painted.rgb;
    float red=smoothstep(.144,.407,color.r-color.g);
    float gold=smoothstep(.591,.83,painted.r)*smoothstep(.064,.34,color.r-color.b);
    vec2 pixel=1./grid;
    float dx=y(texture(art,uv+vec2(pixel.x,.0)).rgb)-y(texture(art,uv-vec2(pixel.x,.0)).rgb);
    float dy=y(texture(art,uv+vec2(.0,pixel.y)).rgb)-y(texture(art,uv-vec2(.0,pixel.y)).rgb);
    vec3 relief=normalize(vec3(-1.77*dx,1.66*dy,1.));
    float rim=dot(relief,vec3(-.68,.66,.29));
    float edge=1.+rim*.089;
    color*=edge;
    float sunlight=shade.g;
    color*=mix(vec3(.779,.891,.987),vec3(1.064,1.022,.954),sunlight);
    color*=mix(vec3(1.),vec3(.646,.769,.888),evening);
    float haze=1.-(1.-.504*smoothstep(8.,19.6,rel.y))*(1.-.48*smoothstep(10.7,24.,length(rel)));
    color=mix(color,mix(vec3(.701,.803,.824),vec3(.291,.388,.474),evening*.76),haze);
    float firelight=strength*(1.-smoothstep(1.,8.52,distance(loc,fire)));
    color+=vec3(.464,.226,.064)*firelight*max(.0,.64+rim);
    float light=0.;
    if(hanging){
        light=max(red,gold);
        color=mix(color,painted.rgb*vec3(1.147,1.061,.89),light*.82);
    }
    float shade_size=(.192+.08*step(.67,uv.y))*(1.-light);
    EMISSION=color*(1.-shade_size);
    ALBEDO=color*shade_size*vec3(1.148,1.053,.941);
}
void light(){DIFFUSE_LIGHT+=vec3(1.)*ATTENUATION;}
