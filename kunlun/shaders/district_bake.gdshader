// Used by tests/district_bake.gd only. The palette is independent of the
// character renderer so timber and weathered bronze never read as hit flashes.
shader_type spatial;
render_mode unshaded,cull_disabled;
varying vec3 body;
varying vec3 nrm;
varying vec3 dye;
void vertex(){
    body=VERTEX;
    nrm=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    dye=COLOR.rgb;
}
float salt(vec3 p){
    p=fract(p*vec3(.114,.183,.149));
    p+=dot(p,p.zyx+28.76);
    return fract((p.x+p.y)*p.z);
}
void fragment(){
    vec3 n=normalize(nrm);
    vec3 eye=vec3(0.,.478,.87836);
    n*=dot(eye,n)<0.?-1.:1.;
    float key=dot(n,normalize(vec3(-.679,.872,.224)));
    float rim=1.-abs(dot(n,eye));
    float fine=salt(floor(body*16.))-.5;
    float rough=salt(floor(body*vec3(4.,6.,3.)))-.5;
    float grain=fine*.031+rough*.038;
    float luma=dot(dye,vec3(.237,.634,.129));
    float light=.776+.287*key+rim*.067;
    float value=clamp(luma*light+.047*key+grain,.0,.993);
    vec3 col;
    if(dye.r>dye.g*1.07 && dye.g>dye.b*1.145){
        bool cinnabar=dye.r>dye.g*2.42;
        bool painted=dye.r>dye.g*1.556;
        if(cinnabar){
            float v=value+dye.r*.062;
            col=v<.141?vec3(.205,.083,.096):v<.236?vec3(.338,.118,.115):
                v<.328?vec3(.493,.151,.115):v<.402?vec3(.66,.196,.127):
                v<.475?vec3(.776,.245,.141):vec3(.901,.40,.176);
        }else if(painted){
            // Heartwood, worn lacquer and the underside of a curved eave.
            float v=value+.03*(salt(floor(body*vec3(2.,16.,3.)))-.5);
            col=v<.134?vec3(.111,.081,.10):v<.187?vec3(.179,.116,.103):
                v<.246?vec3(.287,.154,.117):v<.301?vec3(.366,.209,.135):
                v<.377?vec3(.476,.269,.151):v<.456?vec3(.613,.367,.198):
                v<.539?vec3(.719,.492,.279):vec3(.881,.655,.352);
        }else{
            float v=value+.141*smoothstep(.71,.951,key);
            if(dye.r/dye.g<1.19){
                v=value+.042;
                col=v<.326?vec3(.372,.257,.15):v<.454?vec3(.55,.393,.234):
                    v<.568?vec3(.676,.527,.302):v<.672?vec3(.792,.65,.412):
                    v<.786?vec3(.867,.759,.535):v<.853?vec3(.929,.84,.661):
                    vec3(.977,.903,.756);
            }else{
                col=v<.154?vec3(.143,.123,.105):v<.27?vec3(.272,.177,.126):
                    v<.366?vec3(.403,.262,.146):v<.496?vec3(.573,.369,.179):
                    v<.609?vec3(.694,.487,.236):v<.721?vec3(.815,.612,.276):
                    v<.832?vec3(.936,.752,.393):vec3(1.,.898,.589);
            }
        }
    }else{
        float v=value;
        col=v<.084?vec3(.051,.096,.135):v<.153?vec3(.093,.158,.196):
            v<.228?vec3(.141,.226,.258):v<.319?vec3(.216,.304,.338):
            v<.397?vec3(.306,.384,.396):v<.495?vec3(.385,.482,.491):
            v<.587?vec3(.47,.563,.565):v<.698?vec3(.582,.679,.667):
            v<.803?vec3(.713,.779,.753):v<.898?vec3(.881,.882,.793):
            vec3(.976,.959,.852);
        if(dye.b-dye.r>.16){
            col*=vec3(.84,1.051,1.165);
            col+=vec3(.057,.123,.108)*smoothstep(.617,.876,rim)*max(.0,key);
        }else if(dye.g-dye.r>.093&&dye.b<dye.g){
            col*=vec3(.805,1.092,.944);
        }
    }
    // A very thin reflected edge on upper facets, no general-purpose glow.
    col+=vec3(.126,.121,.083)*step(.861,rim)*step(.442,key);
    ALBEDO=col;
}
