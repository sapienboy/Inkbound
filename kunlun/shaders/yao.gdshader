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
varying vec4 torn;

void vertex(){
    ivec2 key = ivec2(INSTANCE_CUSTOM.xy) * ivec2(2,1);
    vec4 high_low = round(texelFetch(regions,key,0)*255.);
    vec4 region = round(texelFetch(regions,key+ivec2(1,0),0)*255.);
    vec2 corner = high_low.xz*256.+high_low.yw;
    // Dying figures borrow the unused tint range. Expand only their
    // quads, so the two brush edges can separate without clipping.
    vec2 texel=1./vec2(textureSize(sheet,0));
    vec2 pose=UV;
    if(INSTANCE_CUSTOM.w>=5.) {
        VERTEX.xy*=1.45;
        pose=(UV-.5)*1.45+.5;
    }
    at=(corner+pose*region.xy)*texel;
    torn=vec4(pose,region.xy*texel);
    vec2 shift = (region.zw+region.xy*.5-pivot)*vec2(1.,-1.);
    VERTEX.xy = (VERTEX.xy*region.xy+shift)/density;
    // The front feet can project below the pelvis. Bring the paper forward
    // along the camera ray without moving any pixel in screen space.
    VERTEX.z += max(0.,region.w+region.y-pivot.y-airborne-1.)*(1.8382/density);
    wp = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    fx = INSTANCE_CUSTOM.zw;
}

// Independent flecks without a screen-space halftone grid. The coarser
// coordinates elongate along the cut, then leave a few dry brush tips.
float fibres(vec2 p){
    vec3 a=fract(vec3(p.x,p.y,p.x)*vec3(.1197,.1131,.1031));
    a+=dot(a,a.yzx+19.19);
    return fract((a.x+a.y)*a.z);
}

void fragment(){
    vec2 paper=at;
    float cut=0.;
    float age=fx.y-5.;
    float recoil=fx.x;
    float rag=0.;
    if(age>=0.) {
        float hand=sign(fx.x);
        recoil=clamp(abs(fx.x)-1.,0.,1.);
        // The dark mass stays recognisable for the initial contact,
        // then parts along a tapered diagonal. Dither follows the ink
        // blocks, never screen coordinates or the camera's frame rate.
        vec2 rel=torn.xy-.5;
        float spread=smoothstep(.056,.968,age);
        float band=rel.y+rel.x*hand*.49;
        float bank=band>0.?-1.:1.;
        vec2 drift=vec2(hand*.166,-.144)*bank*spread;
        vec2 uv=torn.xy-drift;
        if(any(lessThan(uv,vec2(0.)))||any(greaterThanEqual(uv,vec2(1.))))discard;
        paper-=drift*torn.zw;
        vec2 nib=vec2(uv.x*hand,band);
        float thread=fibres(floor(nib*vec2(9.,23.)));
        float spray=fibres(floor(uv*vec2(53.,49.)));
        rag=.57*thread+.43*spray;
        cut=abs(band)-spread*.062+(rag-.5)*.047;
        float edge=.19+thread*.308+spray*.193+min(.293,cut*.69);
        if(cut<0. || age>edge)discard;
    }
    vec4 pix=texture(sheet,paper);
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
    if(age>=0.){
        float stain=smoothstep(.048,.51,age);
        vec3 ink=mix(vec3(.022,.053,.086),vec3(.071,.189,.191),pix.g);
        c=mix(c,ink,.92*stain);
        c=mix(c,vec3(.213,.191,.166),.454*smoothstep(.53,.84,age));
        float fiber=1.-smoothstep(.008,.054,cut);
        float rim=fiber*(1.-smoothstep(.22,.738,age));
        vec3 foil=mix(vec3(.924,.367,.078),vec3(1.,.921,.583),rag);
        c=mix(c,foil,rim*(.71+.29*recoil));
    }else if(fx.y>2.5){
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
    c=mix(c,vec3(1.,.938,.757),recoil*.878);
    EMISSION=c*vec3(.812,.857,.884);
    ALBEDO=c*vec3(.226,.164,.122);
}

void light(){ DIFFUSE_LIGHT+=vec3(1.)*ATTENUATION; }
