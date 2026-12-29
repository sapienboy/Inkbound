shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec3 body;
varying vec3 nrm;
uniform int species = 0;
varying vec3 dye;
void vertex(){
    body = VERTEX;
    nrm = normalize(MODEL_NORMAL_MATRIX * NORMAL);
    dye = COLOR.rgb;
}
vec3 ink(float y){
    if(y<.069)return vec3(.044,.066,.11);
    if(y<.14)return vec3(.087,.132,.177);
    if(y<.227)return vec3(.142,.207,.252);
    if(y<.32)return vec3(.216,.301,.338);
    if(y<.421)return vec3(.318,.424,.45);
    if(y<.546)return vec3(.445,.554,.56);
    if(y<.658)return vec3(.59,.688,.678);
    if(y<.77)return vec3(.722,.789,.757);
    if(y<.895)return vec3(.883,.887,.797);
    return vec3(1.,.981,.863);
}
void fragment(){
    vec3 normal = normalize(nrm);
    vec3 v = dye;
    float sun = dot(normal, normalize(vec3(-.63,.885,-.373)));
    float light = floor((sun+.19)*3.+.17)*.073;
    float front=abs(dot(normal,normalize(vec3(.0,.49,.871))));
    float tone=dot(v,vec3(.248,.65,.102));
    float paper=smoothstep(.619,.955,tone);
    float lum=tone*(.912+light*.92)+light*.312+.084*paper;
    float rim=smoothstep(.65,.945,1.-front)*smoothstep(.24,.66,sun);
    lum+=rim*.365;
    if(species!=0){lum*=.94;}
    vec3 col=ink(lum);
    if(v.r-v.g>.189&&v.g<.46){
        float s=lum+v.r*.42;
        col=s<.37?vec3(.241,.072,.113):s<.56?vec3(.507,.125,.146):s<.737?vec3(.808,.197,.146):vec3(1.,.389,.192);
    }else if(v.r-v.b>.139&&v.r>v.g&&v.g>v.b){
        col=lum<.22?vec3(.243,.157,.142):lum<.403?vec3(.434,.269,.181):lum<.588?vec3(.68,.43,.248):lum<.759?vec3(.873,.67,.364):vec3(1.,.856,.573);
    }else if(v.b-v.r>.178&&lum>.56){
        col=lum<.69?vec3(.46,.698,.719):vec3(.707,.913,.86);
    }
    ALBEDO=col;
}
