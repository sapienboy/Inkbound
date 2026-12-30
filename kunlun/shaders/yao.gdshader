shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;

// Two RGBA8 data texels describe each tightly packed pose. Fetch with the
// small integer sector/row from MultiMesh, also exact with half-float attributes.
uniform sampler2D sheet : source_color, repeat_disable, filter_nearest;
uniform sampler2D regions : repeat_disable, filter_nearest;
uniform vec2 pivot;
uniform bool veil = false;
uniform vec3 player;
uniform float airborne=0.;
uniform float density=20.;
uniform float fury=0.;
uniform float dusk;
uniform vec2 flare;
uniform float flash;
varying vec2 at;
varying vec2 fx;
varying vec3 wp;

void vertex(){
    ivec2 key = ivec2(INSTANCE_CUSTOM.xy) * ivec2(2,1);
    vec4 high_low = round(texelFetch(regions,key,0)*255.);
    vec4 region = round(texelFetch(regions,key+ivec2(1,0),0)*255.);
    vec2 corner = high_low.xz*256.+high_low.yw;
    at = (corner+UV*region.xy)/vec2(textureSize(sheet,0));
    vec2 shift = (region.zw+region.xy*.5-pivot)*vec2(1.,-1.);
    VERTEX.xy = (VERTEX.xy*region.xy+shift)/density;
    // The front feet can project below the pelvis. Bring the paper forward
    // along the camera ray without moving any pixel in screen space.
    VERTEX.z += max(0.,region.w+region.y-pivot.y-airborne-1.)*(1.8382/density);
    wp = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    fx = INSTANCE_CUSTOM.zw;
}

void fragment(){
    vec4 pix=texture(sheet,at);
    if(pix.a<.51) discard;
    if(veil){
        // Only the monster's paper yields near the player's silhouette.
        // Ground hazards and HUD are separate passes with no opacity change.
        vec3 delta=wp-player;
        vec2 distance_xy=vec2(delta.x,(-.478*delta.z+.878*delta.y)*.74);
        float cover=1.-smoothstep(.64,1.31,length(distance_xy));
        float dither=fract(52.98*fract(dot(floor(FRAGCOORD.xy*.5),vec2(.06711,.005837))));
        if(cover*.81>dither)discard;
    }
    vec3 c=pix.rgb;
    if(fx.y>2.5){
        float d=fract(52.98*fract(dot(floor(FRAGCOORD.xy*.5),vec2(.06711,.005837))));
        if(d>fx.y-3.) discard;
        c=mix(vec3(.174,.034,.06),vec3(1.,.676,.247),c.g);
    }else if(fx.y>1.5) c=mix(c,vec3(.268,.748,.81),.45);
    else if(fx.y>.5){
        c=mix(c,vec3(.76,.19,.088),.18);
        if(pix.r>.64 && pix.g<.45) c=vec3(1.,.577,.221);
    }
    if(fury>.0 && pix.r-pix.b>.204)c+=vec3(.53,.19,.031)*fury;
    c*=mix(vec3(1.),vec3(.811,.912,1.032),dusk);
    c+=vec3(.39,.235,.107)*(1.-smoothstep(.166,8.8,distance(vec2(wp.x,-wp.z),flare)))*flash;
    c=mix(c,vec3(1.,.938,.757),fx.x*.878);
    EMISSION=c*vec3(.812,.857,.884);
    ALBEDO=c*vec3(.226,.164,.122);
}

void light(){ DIFFUSE_LIGHT+=vec3(1.)*ATTENUATION; }
