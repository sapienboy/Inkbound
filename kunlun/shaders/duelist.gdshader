shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;

uniform sampler2D ink : filter_linear, repeat_disable;
uniform vec2 pixel;
uniform float dusk;
uniform vec2 flare;
uniform float heat;
uniform float struck;
uniform float crowd;
uniform bool portrait;
varying vec3 world_at;

void vertex(){
	world_at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	vec4 eye=VIEW_MATRIX*vec4(world_at,1.);
	// Offset only along the view ray. The boot's XY point and the
	// directional shadow pass both retain their physical positions.
	if(abs(VIEW_MATRIX[0].z)<.01)eye.z+=portrait?1.23:8.7;
	POSITION=PROJECTION_MATRIX*eye;
}

void fragment(){
	// 2x coverage from the live ink pass, sampled on a stable pixel grid.
	// Find the silhouette at this scale, not in low-resolution screen space.
	vec2 st=(floor(UV/pixel)+.5)*pixel;
	vec4 sample_at=texture(ink,st);
	vec2 dx=vec2(pixel.x,0.);
	vec2 dy=vec2(0.,pixel.y);
	float above=texture(ink,st-dy).a;
	float side_a=texture(ink,st-dx).a;
	float side_b=texture(ink,st+dx).a;
	float below=texture(ink,st+dy).a;
	float maximum=max(max(above,below),max(side_a,side_b));
	if(max(sample_at.a,maximum)<.246)discard;
	vec3 col=vec3(.043,.068,.109);
	if(sample_at.a>.246){
		col=min(vec3(1.),sample_at.rgb/max(.25,sample_at.a));
		float rim=max(1.-above,max(.706*(1.-min(side_a,side_b)),.481*(1.-below)));
		float reflection=rim*(1.-smoothstep(.081,.501,col.g));
		col=mix(col,mix(vec3(.91,.718,.414),vec3(.716,.917,.94),dusk),
			reflection*(.146+crowd*.536));
		if(col.g>.715&&min(side_a,above)<.17)col=mix(col,vec3(1.,.977,.864),.834);
	}
	col*=mix(vec3(1.),vec3(.811,.912,1.032),dusk);
	col+=vec3(.39,.235,.107)*(1.-smoothstep(.16,8.8,distance(vec2(world_at.x,-world_at.z),flare)))*heat;
	col=mix(col,vec3(1.,.627,.354),min(1.,struck)*(.27+.339*smoothstep(.11,.51,col.g)));
	EMISSION=col*vec3(.812,.857,.884);
	ALBEDO=col*vec3(.226,.164,.122);
}

void light(){DIFFUSE_LIGHT+=vec3(1.)*ATTENUATION;}
