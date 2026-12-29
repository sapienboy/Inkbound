shader_type spatial;
render_mode unshaded,depth_draw_never,cull_disabled;
varying vec4 kind;
void vertex(){kind=INSTANCE_CUSTOM;}
void fragment(){
 vec2 p=UV*2.-1.;
 float r=dot(p,p);
 if(r>1.)discard;
 float edge=1.-smoothstep(.0,1.,r);
 ALBEDO=kind.rgb;
 ALPHA=kind.a*edge*edge;
}
