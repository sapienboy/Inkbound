shader_type canvas_item;
render_mode unshaded;
uniform bool closeup;
uniform float impact;
uniform float danger;
uniform float dusk;
uniform float calm;
uniform float moment;
uniform float grade;
uniform float blur;
uniform sampler2D rice : repeat_enable,filter_linear;
vec3 diffuse(sampler2D im,vec2 p,vec2 dx,vec3 center){
    vec3 color=center*.188;
    color+=texture(im,p+dx*vec2(1.,0.)).rgb*.085;
    color+=texture(im,p+dx*vec2(-1.,0.)).rgb*.085;
    color+=texture(im,p+dx*vec2(0.,1.)).rgb*.085;
    color+=texture(im,p+dx*vec2(0.,-1.)).rgb*.085;
    color+=texture(im,p+dx*vec2(.657,.657)).rgb*.076;
    color+=texture(im,p+dx*vec2(.657,-.657)).rgb*.076;
    color+=texture(im,p+dx*vec2(-.657,.657)).rgb*.076;
    color+=texture(im,p+dx*vec2(-.657,-.657)).rgb*.076;
    color+=texture(im,p+dx*vec2(.353,.28)).rgb*.084;
    color+=texture(im,p-dx*vec2(.353,.28)).rgb*.084;
    return color;
}
void fragment(){
    vec2 uv=UV;
    vec2 p=uv-.5;
    float z=smoothstep(.186,.491,abs(p.y))*blur;
    float edge=smoothstep(.149,.677,length(p*vec2(1.,.965)));
    if(closeup){z=smoothstep(.194,.45,abs(p.y+.012))*blur;}
    vec3 rgb=texture(TEXTURE,uv).rgb;
    if(z>.008){
       vec3 m=diffuse(TEXTURE,uv,TEXTURE_PIXEL_SIZE*(.922+z*5.476),rgb);
       rgb=mix(rgb,m,z*.97);
    }
    float y=dot(rgb,vec3(.211,.68,.109));
    float vermilion=smoothstep(.105,.408,rgb.r-rgb.g);
    vec3 cool=mix(vec3(.042,.068,.11),vec3(1.,.98,.871),smoothstep(.045,.931,y));
    cool=mix(cool,rgb,.716+vermilion*.284);
    vec3 out_rgb=mix(rgb,cool,.432);
    out_rgb*=1.-edge*vec3(.267,.197,.145);
    out_rgb+=vec3(.091,.069,.026)*smoothstep(.53,.98,y)*(1.-smoothstep(.04,.862,uv.x));
    out_rgb=mix(out_rgb,vec3(.78,.156,.078),danger*edge*edge*.677);
    out_rgb*=1.-impact*.234*(1.-vermilion);
    out_rgb+=vec3(.038,.031,.024)*(texture(rice,uv*vec2(1.53,.91)).a-.51);
    vec3 lamp=diffuse(TEXTURE,uv,TEXTURE_PIXEL_SIZE*3.77,rgb);
    out_rgb+=vec3(.12,.051,.009)*smoothstep(.28,.49,lamp.r-lamp.b);
    COLOR=vec4(out_rgb,1.);
}
