shader_type canvas_item;
render_mode unshaded;
uniform bool closeup;
uniform float impact;
uniform float danger;
uniform float dusk;
uniform float calm;
uniform vec2 travel;
uniform vec3 fog_color;
uniform float moment;
uniform int district=0;
uniform float arrival=.0;
uniform float blur;
uniform float sample_scale=1.;
uniform sampler2D rice : repeat_enable,filter_linear;
void fragment(){
    vec2 uv=UV;
    vec2 p=uv-.5;
    float z=smoothstep(.186,.491,abs(p.y))*blur;
    float edge=smoothstep(.149,.677,length(p*vec2(1.,.965)));
    if(closeup){z=smoothstep(.194,.45,abs(p.y+.012))*blur;}
    vec3 rgb=texture(TEXTURE,uv).rgb;
    if(z>.008){
       // Access the built-in canvas texture directly. Passing TEXTURE as a
       // sampler argument is unsupported by the headless shader compiler.
       vec2 tap=TEXTURE_PIXEL_SIZE*(.922+z*4.67)*sample_scale;
       vec3 m=rgb*.188;
       m+=texture(TEXTURE,uv+tap*vec2(1.,0.)).rgb*.085;
       m+=texture(TEXTURE,uv+tap*vec2(-1.,0.)).rgb*.085;
       m+=texture(TEXTURE,uv+tap*vec2(0.,1.)).rgb*.085;
       m+=texture(TEXTURE,uv+tap*vec2(0.,-1.)).rgb*.085;
       m+=texture(TEXTURE,uv+tap*vec2(.657,.657)).rgb*.076;
       m+=texture(TEXTURE,uv+tap*vec2(.657,-.657)).rgb*.076;
       m+=texture(TEXTURE,uv+tap*vec2(-.657,.657)).rgb*.076;
       m+=texture(TEXTURE,uv+tap*vec2(-.657,-.657)).rgb*.076;
       m+=texture(TEXTURE,uv+tap*vec2(.353,.28)).rgb*.084;
       m+=texture(TEXTURE,uv-tap*vec2(.353,.28)).rgb*.084;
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
    // Selective luminous diffusion. Warm lanterns separate from cold stone.
    vec2 dx=TEXTURE_PIXEL_SIZE*(3.97*sample_scale);
    vec3 lamp=rgb*.292;
    lamp+=texture(TEXTURE,uv+dx).rgb*.177;
    lamp+=texture(TEXTURE,uv-dx).rgb*.177;
    lamp+=texture(TEXTURE,uv+vec2(dx.x,-dx.y)).rgb*.177;
    lamp+=texture(TEXTURE,uv+vec2(-dx.x,dx.y)).rgb*.177;
    out_rgb+=vec3(.112,.053,.016)*smoothstep(.28,.49,lamp.r-lamp.b);
    float top=.97-smoothstep(.03,.64,uv.y);
    if(!closeup && district>0){
        // The rays stay above the playing strip; motion is locked to combat time.
        float ex=p.x+.482*p.y-.034*moment;
        float shafts=texture(rice,vec2(ex*.183,.727)).r;
        float band=smoothstep(.419,.673,shafts)*.818;
        if(district==1 || district==2){
            vec3 c=district==1?vec3(.268,.246,.123):vec3(.354,.149,.048);
            out_rgb+=c*band*top*(.621+.379*vermilion);
        }else if(district==3){
            out_rgb+=vec3(.058,.114,.108)*top*(.52+band);
        }else if(district==4){
            out_rgb+=vec3(.074,.081,.143)*band*top;
        }else{
            float wave=.036*moment+.436*sin(p.x*4.713+moment*.376);
            float glow=texture(rice,vec2(uv.x*.759+.011*moment,uv.y*.036+wave*.083)).g;
            out_rgb+=vec3(.071,.174,.224)*top*smoothstep(.345,.779,glow);
            out_rgb+=vec3(.13,.059,.206)*top*band*.63;
        }
    }
    if(!closeup && abs(p.y)>.174){
        // Two banks at different heights. Their centres move in world space
        // with parallax. Keep the hero strip and the separate HUD untouched.
        vec2 back=uv*vec2(.434,1.497)+travel*vec2(.00436,-.0111);
        vec2 front=uv*vec2(.689,2.433)+travel*vec2(.0128,-.0236);
        float swell=texture(rice,back+vec2(.00221*moment,.19)).g;
        float wisp=texture(rice,front-vec2(.0039*moment,.0)).r;
        float horizon=smoothstep(.174,.486,-p.y);
        float close_bank=smoothstep(.263,.54,p.y);
        float volume=clamp(horizon*smoothstep(.271,.684,swell+.214*wisp)
                    +close_bank*smoothstep(.426,.728,wisp+.135*swell),.0,1.);
        float amount=district==2?.134:district==3?.241:district==4?.159:.202;
        vec3 fog=mix(fog_color,vec3(.322,.467,.59),dusk*.56);
        out_rgb=mix(out_rgb,fog,amount*volume*(1.-vermilion*.26));
    }
    if(arrival>.001){
        float edge_t=arrival*smoothstep(.021,.57,length(p));
        float amount=.234+.466*texture(rice,uv*.92+vec2(.0,arrival*.41)).r;
        out_rgb=mix(out_rgb,vec3(.793,.783,.714),amount*edge_t);
    }
    // Give the coloured edge of an attack some headroom on snow and ice.
    // Do not dim the HUD, enemy tells, or the full-contrast highlights.
    if(!closeup){
        float mid=smoothstep(.16,.51,y)*(1.-smoothstep(.68,.96,y));
        out_rgb*=1.-.094*mid*(1.-vermilion);
    }
    COLOR=vec4(out_rgb,1.);
}
