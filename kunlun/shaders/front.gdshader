shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
uniform vec2 clear_at;
uniform float show_actor;
void fragment(){
    vec4 c=texture(TEXTURE,UV);
    // Preserve the centre of the silhouette. Outside the figure, keep the full brush width.
    float v=length((UV-clear_at)*vec2(1.,.354));
    float spare=1.-smoothstep(.017,.046,v);
    // Transparent SubViewports already contain premultiplied strokes.
    // Applying source alpha twice used to turn thin coloured cuts into grey haze.
    COLOR=c*(1.-show_actor*spare*.965);
}
