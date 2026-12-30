shader_type canvas_item;
render_mode unshaded;

// Leave the upper body readable at a crossing. At the feet, where damage
// is resolved, the entire outline and countdown remain at full contrast.
uniform vec2 crown_px;
uniform vec2 feet_px;
void fragment() {
	vec2 line=feet_px-crown_px;
	float length_px=max(1.0,length(line));
	vec2 axis=line/length_px;
	vec2 uv=(SCREEN_UV/SCREEN_PIXEL_SIZE-crown_px)/length_px;
	float h=dot(uv,axis);
	float x=dot(uv,vec2(axis.y,-axis.x));
	float clearance=1.0-smoothstep(.19,.47,length(vec2(x,1.05*(h-.32))));
	COLOR.a*=1.0-.67*clearance;
}
