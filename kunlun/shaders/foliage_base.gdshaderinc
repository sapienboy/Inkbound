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
uniform bool flutter=false;
uniform bool turning=false;
uniform bool overhead=false;
uniform bool monument=false;
#ifdef WASH
uniform sampler2D fiber : repeat_enable,filter_linear_mipmap;
#endif
uniform int district=0;
uniform float wind;
uniform float storm;
uniform vec3 sky_hue=vec3(1.);
uniform vec3 sun_hue=vec3(1.);
varying vec4 shade;
varying vec3 w;
varying vec2 world_anchor;
void vertex(){
    w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float phase=dot(MODEL_MATRIX[3].xz,vec2(.719,.246));
    float high=clamp(1.-UV.y-.11,.0,1.);
    if(tree||flutter){
        float gust=sin(time_s*1.43+phase)+.34*sin(time_s*3.92+w.x*.32+phase);
        w.x+=gust*wind*high*high*(flutter?.276:.149);
    }
    float floor_y=monument && abs(VIEW_MATRIX[0].z)<.01?.694:.023;
    float adjust=max(0.,floor_y-w.y);
    w.y+=adjust;
    w.z+=adjust*pitch;
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(w,1.);
    world_anchor=MODEL_MATRIX[3].xz;
    shade=INSTANCE_CUSTOM;
}
float y(vec3 c){return dot(c,vec3(.25,.64,.11));}
void fragment(){
    vec2 uv=UV;
    vec2 sample_uv=uv;
    vec2 pixel=1./grid;
    if(turning){
        float frame=mod(floor(time_s*7.),16.);
        sample_uv=(uv+vec2(mod(frame,4.),floor(frame*.25)))*.25;
        pixel*=.25;
    }
    vec4 painted=texture(art,sample_uv);
    if(painted.a<.51)discard;
    vec2 loc=vec2(w.x,-w.z);
    vec2 foot=vec2(world_anchor.x,-world_anchor.y);
    vec2 rel=foot-care;
    #ifndef WASH
    // Only the north-facing gameplay camera changes to an ink wash. The
    // physical silhouette remains opaque in the oblique sun's shadow map.
    if(shade.x>.001 && abs(VIEW_MATRIX[0].z)<.01)discard;
    #endif
    vec3 color=painted.rgb;
    float red=smoothstep(.144,.407,color.r-color.g);
    float gold=smoothstep(.591,.83,painted.r)*smoothstep(.064,.34,color.r-color.b);
    float dx=y(texture(art,sample_uv+vec2(pixel.x,.0)).rgb)-y(texture(art,sample_uv-vec2(pixel.x,.0)).rgb);
    float dy=y(texture(art,sample_uv+vec2(.0,pixel.y)).rgb)-y(texture(art,sample_uv-vec2(.0,pixel.y)).rgb);
    vec3 relief=normalize(vec3(-1.77*dx,1.66*dy,1.));
    float rim=dot(relief,vec3(-.68,.66,.29));
    float edge=1.+rim*.089;
    color*=edge;
    float sunlight=shade.g;
    color*=mix(vec3(.779,.891,.987),vec3(1.064,1.022,.954),sunlight);
    if(district!=0){
        float pale=step(.629,y(painted.rgb))*step(abs(painted.r-painted.b),.194);
        if(district==1||district==2||district==3){
            color=mix(color,color*mix(vec3(.944,.972,.919),vec3(.742,.821,.734),pale),.763);
        }
        color*=mix(vec3(1.),sun_hue*1.073,.377);
    }
    color*=mix(vec3(1.),vec3(.68,.826,.984),evening);
    if(tree && district==4)color+=vec3(.041,.068,.084)*(.46+.644*max(.0,rim));
    color+=storm*vec3(.089,.123,.182)*(.431+.532*max(.0,rim));
    float haze=1.-(1.-.504*smoothstep(8.,19.6,rel.y))*(1.-.48*smoothstep(10.7,24.,length(rel)));
    color=mix(color,mix(sky_hue,vec3(.291,.388,.474),evening*.54),haze*.955);
    float firelight=strength*(1.-smoothstep(1.,8.52,distance(loc,fire)));
    color+=vec3(.464,.226,.064)*firelight*max(.0,.64+rim);
    float light=0.;
    if(hanging){
        light=max(red,gold);
        color=mix(color,painted.rgb*vec3(1.147,1.061,.89),light*.82);
    }
    #ifdef WASH
    // Coherent paper grain breaks the broad transition into pools of ink.
    // A true alpha layer leaves no threshold pattern over the combatants.
    vec2 ink_uv=uv*vec2(.617,.323);
    float pool=texture(fiber,ink_uv).r-.5;
    float wisps=texture(fiber,ink_uv*vec2(1.74,4.68)).g-.5;
    float fringe=.184*pool+.082*wisps;
    float phase=shade.x;
    float pigment=smoothstep(-.166,.263,phase-uv.y+fringe);
    if(overhead)pigment=smoothstep(.0,1.,phase+fringe*.713);
    pigment*=smoothstep(.001,.211,phase);
    if(monument)pigment*=1.-smoothstep(.681,.819,uv.y);
    float distance_to_player=length((SCREEN_UV-vec2(.5,.484))*vec2(1.,.61));
    float clear=1.-smoothstep(.046,.181,distance_to_player);
    pigment=max(pigment,.97*clear*smoothstep(.0,.241,phase));
    // Only the canopy vanishes near the hero. The lower post, trunk
    // and stone contact always show where the collision begins.
    if(!overhead){
        float retain=1.-smoothstep(.09,tree?1.32:monument?1.58:.83,w.y);
        pigment=min(pigment,1.-.94*retain);
    }
    vec3 haze_color=mix(sky_hue,vec3(.334,.428,.507),evening*.624);
    color=mix(color,haze_color,smoothstep(.04,.87,pigment)*.583);
    ALPHA=(1.-pigment)*(1.-.166*sin(3.14159265*pigment));
    #endif
    float shade_size=(.192+.08*step(.67,uv.y))*(1.-light);
    EMISSION=color*(1.-shade_size);
    ALBEDO=color*shade_size*vec3(1.148,1.053,.941);
}
void light(){DIFFUSE_LIGHT+=vec3(1.)*ATTENUATION;}
