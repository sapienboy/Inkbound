shader_type canvas_item;
render_mode unshaded;
vec4 stamp(sampler2D sheet,vec2 uv,vec2 offset){
    vec4 sum=vec4(0.);
    vec4 best=vec4(0.);
    float high=-.1;
    for (int i=-1;i<=1;i++){
        for (int k=-1;k<=1;k++){
            vec4 pix=texture(sheet,uv+offset*vec2(float(i),float(k)));
            sum+=pix;
        }
    }
    if(sum.a<1.5)return vec4(0.);
    vec3 mean=sum.rgb/sum.a;
    for (int i=-1;i<=1;i++){
        for (int k=-1;k<=1;k++){
           vec4 pix=texture(sheet,uv+offset*vec2(float(i),float(k)));
           float score=1.-length(pix.rgb-mean)+max(.0,pix.r-pix.g)*.33;
           if(score>high&&pix.a>.3){best=pix;high=score;}
        }
    }
    return best;
}
void fragment(){
    vec2 d=TEXTURE_PIXEL_SIZE*3.;
    vec4 base=stamp(TEXTURE,UV,TEXTURE_PIXEL_SIZE);
    vec4 u=stamp(TEXTURE,UV-vec2(.0,d.y),TEXTURE_PIXEL_SIZE);
    vec4 b=stamp(TEXTURE,UV+vec2(.0,d.y),TEXTURE_PIXEL_SIZE);
    vec4 l=stamp(TEXTURE,UV-vec2(d.x,.0),TEXTURE_PIXEL_SIZE);
    vec4 r=stamp(TEXTURE,UV+vec2(d.x,.0),TEXTURE_PIXEL_SIZE);
    if(base.a<.5){
        if(max(max(l.a,r.a),max(u.a,b.a))>.51)
            base=vec4(.044,.066,.11,1.);
        else base=vec4(0.);
    }else{
       float ave=(u.g+l.g+b.g+r.g)*.25;
       if(base.g>.36&&ave<.19&&base.r-base.b<.12&&max(max(abs(l.g-r.g),abs(u.g-b.g)),.01)<.138)
           base.rgb=vec3(.445,.554,.56);
       if(base.g>.73&&ave<.485&&min(l.a,u.a)<.23)base.rgb=vec3(1.,.981,.863);
       base.a=1.;
    }
    COLOR=base;
}
