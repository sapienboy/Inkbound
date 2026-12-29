shader_type spatial;
render_mode cull_disabled,ambient_light_disabled,specular_disabled;
uniform sampler2D sheet : source_color,repeat_disable,filter_nearest;
uniform vec2 frame_size;
uniform sampler2D regions : repeat_disable,filter_nearest;
uniform vec2 anchor_px;
uniform float density=0.;
uniform float hero_priority=-1.;
uniform float dusk;
uniform vec2 flare;
uniform float flash;
varying vec2 at;
varying vec2 fx;
varying vec3 wp;
// Packed little-endian coordinates keep a full 16-bit range even when the
// renderer uses half-precision instance attributes. The old grid remains
// available to the Blender proofing tool.
vec2 uv_pair(ivec2 p){
    vec4 b=round(texelFetch(regions,p,0)*255.);
    return b.xz+b.yw*256.;
}
void vertex(){
    float ground=0.;
    if(density>.0){
        ivec2 slot=ivec2(INSTANCE_CUSTOM.xy)*ivec2(3,1);
        vec2 corner=uv_pair(slot);
        vec2 extent=uv_pair(slot+ivec2(1,0));
        vec2 origin=uv_pair(slot+ivec2(2,0))-anchor_px;
        at=(corner+UV*extent)/vec2(textureSize(sheet,0));
        VERTEX.xy=(origin+UV*extent)*vec2(1.,-1.)/density;
        ground=max(0.,origin.y+extent.y-1.)/density;
    }else{
        at=(INSTANCE_CUSTOM.xy+UV)*frame_size;
    }
    wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    fx=INSTANCE_CUSTOM.zw;
    // Reserve depth only for the live hero in the north-facing play camera.
    // The orthographic x/y projection and the sun’s shadow pass are unchanged.
    vec4 eye=VIEW_MATRIX*vec4(wp,1.);
    if(hero_priority>=0. && fx.y<2.5 && abs(VIEW_MATRIX[0].z)<.01){eye.z+=8.7;}
    // The title camera is pitched lower. Advance the portrait only along
    // its viewing ray to keep the near boot clear of the ground plane.
    else if(hero_priority<0. && abs(VIEW_MATRIX[0].z)<.01){
        eye.z+=ground*2.21*length(MODEL_MATRIX[1].xyz);
    }
    POSITION=PROJECTION_MATRIX*eye;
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
    if(hero_priority>.01&&fx.y<2.5){
        // A single reflected pixel along dark hair and cloth,
        // restricted to the existing silhouette. No halo on the ground.
        vec2 texel=1./vec2(textureSize(sheet,0));
        float top=texture(sheet,at-vec2(0.,texel.y)).a;
        float side=min(texture(sheet,at-vec2(texel.x,.0)).a,
                       texture(sheet,at+vec2(texel.x,.0)).a);
        float bottom=texture(sheet,at+vec2(.0,texel.y)).a;
        float edge=max(1.-top,max(.741*(1.-side),.514*(1.-bottom)));
        vec3 reflected=mix(vec3(.881,.703,.397),vec3(.679,.87,.919),dusk);
        c=mix(c,reflected,edge*hero_priority*.686*(1.-smoothstep(.11,.54,pix.g)));
        c+=vec3(.083,.132,.132)*hero_priority*(1.-smoothstep(.083,.284,pix.g));
    }
    c+=vec3(.39,.235,.107)*(1.-smoothstep(.166,8.8,distance(vec2(wp.x,-wp.z),flare)))*flash;
    // Retain the inked outline at impact, especially when a whole row of
    // dark enemies recoils in front of a snow bank.
    float surface=.419+.581*smoothstep(.043,.546,pix.g);
    float shock=min(1.,fx.x)*surface;
    vec3 struck=hero_priority<0.?vec3(1.,.935,.738):vec3(1.,.627,.354);
    c=mix(c,struck,shock*(hero_priority<0.?.738:.562));
    EMISSION=c*vec3(.812,.857,.884);
    ALBEDO=c*vec3(.226,.164,.122);
}
void light(){ DIFFUSE_LIGHT+=vec3(1.)*ATTENUATION; }
