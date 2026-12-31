shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform sampler2D pigment : filter_nearest, repeat_disable;
uniform bool soot = false;
uniform vec2 bridge;
uniform vec2 feet;
varying vec2 cell;
varying vec3 clock;
varying vec2 ground;

void vertex() {
    float id=round(INSTANCE_CUSTOM.x);
    cell=(UV+vec2(mod(id,3.),floor(id/3.)))/vec2(3.,4.);
    clock=INSTANCE_CUSTOM.yzw;
    // Local origin is the enemy's actual footprint. All shapes, including
    // the mirrored lateral lobes, face the final hit's horizontal velocity.
    VERTEX.xz=(UV*vec2(96.,56.)-vec2(21.,28.))/23.;
    vec3 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    ground=vec2(pos.x,-pos.z);
    vec2 near_deck=ground-bridge;
    if(abs(near_deck.x)<3.44 && abs(near_deck.y)<6.){
        VERTEX.y+=1.38*(1.-near_deck.y*near_deck.y/36.);
    }
}

void fragment() {
    vec3 paint=texture(pigment,cell).rgb;
    if(paint.r<.074)discard;
    float dt=clock.x-.32*paint.g;
    if(dt<0.)discard;
    float wet=1.-smoothstep(.06,.89,dt);
    float thin=1.-smoothstep(.36,.91,paint.r);
    float life=clock.y;
    float edge=paint.b*.18+thin*.22;
    if(life+edge>1.208)discard;
    // A dark red core and a few square glints. The stain loses saturation
    // before it loses shape. It never lights up like a hostile warning.
    vec3 shade=soot?vec3(.036,.082,.114):vec3(.194,.026,.049);
    vec3 light=soot?vec3(.134,.247,.263):vec3(.659,.066,.078);
    vec3 color=mix(shade,light,clamp(.14+thin*.17+wet*(.31+.27*paint.b),0.,1.));
    if(paint.b>.88) color=mix(color,soot?vec3(.436,.613,.62):vec3(.914,.213,.141),wet*.77);
    float soft=1.-smoothstep(.57,1.05,life+edge*.57);
    float ring=smoothstep(.47,1.46,length(ground-feet));
    ALBEDO=color;
    ALPHA=clock.z*soft*mix(.82,1.,wet)*mix(.36,1.,ring)*(.644+.353*paint.r);
}
