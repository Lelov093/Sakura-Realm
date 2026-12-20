shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform vec3 sun;

#include "aperture.gdshaderinc"


varying vec3 site;
varying vec3 local;
varying vec3 n;

#include "wind.gdshaderinc"



#include "pendulum.gdshaderinc"



void vertex(){
    site=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    vec3 rel=VERTEX-vec3(14.28,.08,4.18);
    mat3 inv=mat3(vec3(.9945,0.,.1048),vec3(0.,1.,0.),vec3(-.1048,0.,.9945));
    local=inv*rel/.821;
    n=inv*NORMAL;
    VERTEX=hanging(VERTEX,UV.x,breeze);
    site=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
uniform float dusk;
uniform vec3 star_cast;
void fragment(){
    vec3 c=COLOR.rgb;
    vec3 N=normalize(n);
    vec3 absn=abs(N);
    vec3 p=local;
    vec2 uv=absn.x>absn.z?p.zy:p.xy;
    if(absn.y>.74)uv=p.xz;
    vec3 v=normalize(mat3(INV_VIEW_MATRIX)*VIEW);
    vec3 eye=vec3(.9945*v.x-.1048*v.z,v.y,.1048*v.x+.9945*v.z);
    vec3 keydir=normalize(vec3(.9945*sun.x-.1048*sun.z,sun.y,.1048*sun.x+.9945*sun.z));
    vec3 hl=normalize(eye+keydir);
    float rim=pow(1.-clamp(abs(dot(eye,N)),.0,1.),3.);
    float key=clamp(dot(N,keydir),0.,1.);
    float sky=max(0.,N.y);
    // All surfaces receive the same projected patches from the boughs above.
    vec3 projected=project_sun(site);
    vec2 lace=leaf_lace(projected);
    vec2 st=site.xz+vec2(.41,.72)*site.y;
    float window_light=visibility(projected,2.56);
    float rare=smoothstep(.44,.79,soft_patch(st*.599+.027*sin(breeze+st.y)));
    float pin=soft_patch(6.*st+.047*sin(st.x*2.96+breeze));
    vec2 shade=mat2(vec2(.812,.583),vec2(-.583,.812))*st;
    vec2 wind=vec2(.036*sin(breeze+.87*st.x),.039*cos(.54*st.y+breeze));
    vec3 grain_shadow=texture(grain,.139*shade+wind*.1).rgb-.5;
    vec2 offset=shade+wind+vec2(.053,.017)*passing_wind(site.xz,breeze-.43)+.153*grain_shadow.bg;
    float island=soft_patch(offset*1.97+3.7);
    float small=soft_patch(offset*5.12+island*.22);
    float strands=soft_patch(offset*9.341+.22*grain_shadow.gb);
    float broken_light=solar*(.26+.74*window_light);
    float pen=clamp(.142*rare+.137*lace.x+.089*window_light+.191*pin+.206*island+.23*small+.117*strands+.24*grain_shadow.r,.0,1.);
    float pool=smoothstep(.336,.717,pen)*.793;
    float sunspot=broken_light*smoothstep(.546,.871,pen+.107*lace.y);
    float under=smoothstep(2.28,3.31,p.y)*(1.-smoothstep(3.39,3.84,p.y));
    vec3 g=texture(grain,uv*.66).rgb-.5;
    vec3 speck=texture(grain,uv*6.87).rgb-.5;
    float lit=clamp(.23+.63*key+.17*sky+.22*rim,0.,1.);
    float mat=UV2.x;
    vec3 fill=vec3(0.);
    float lamp=exp(-1.95*length(p-vec3(-.21,2.714,2.721)))+exp(-1.95*length(p-vec3(1.912,2.714,2.721)));
    float window=exp(-1.96*max(.0,length(p-vec3(-1.35,2.094,1.924))-.69));
    float warm=lamp+.41*window;
    float shine=clamp(dot(N,hl),0.,1.);
    ROUGHNESS=.7;
    METALLIC=0.;
    if(mat<.5){
        // Lacquer over lengthwise cypress grain. Vary the flow at knots.
        vec2 q=UV2.y>.5?uv.yx:uv;
        float warp=texture(grain,q*vec2(.32,1.86)).r-.5;
        q.y+=.024*warp+.006*g.g+.009*sin(q.x*3.1);
        float ridges=texture(grain,q*vec2(.42,9.2)).r-.5;
        float hair=sin(q.y*315.+ridges*4.2)*(1.-smoothstep(.004,.022,fwidth(q.y)));
        float oils=.21*warp+.201*ridges+.178*g.b+.053*hair+.064*speck.r;
        c*=vec3(.91,1.04,.86)*(.898+oils);
        c*=1.-.44*under;
        ROUGHNESS=clamp(.459+.16*warp+.09*ridges,.34,.61);
        fill=c*(vec3(.26,.19,.224)*(.4+.61*lit)+vec3(.43,.183,.061)*warm);
        fill+=vec3(.014,.007,.018)+vec3(.165,.068,.031)*warm;
        fill+=(.24+.59*lit)*(1.-.8*under)*pool*(c*vec3(1.28,.81,.56)+vec3(.051,.011,.004));
        fill+=vec3(.49,.218,.081)*(pow(shine,20.)*.33+.52*sunspot*lit*lit);
        fill+=vec3(.073,.038,.033)*rim;
    }else if(mat<1.5){
        // Sky on glazed blue tiles; reduce highlights in the overlapping courses.
        float streak=texture(grain,vec2(p.x*4.1,p.z*1.23)+g.gb*.082).r-.5;
        float line=fract(abs(p.z)*14./3.09);
        float joint=mix(.67,1.,smoothstep(.01,.18,line));
        c*=vec3(.886,.923,1.042)*(.96+.21*streak+.18*speck.g)*joint;
        ROUGHNESS=clamp(.342+.119*g.g+.09*streak,.23,.51);
        float glaze=pow(shine,19.);
        fill=vec3(.037,.056,.118)*(.21+.57*sky+.6*rim)*joint;
        fill+=vec3(.247,.289,.372)*(.39+.67*pool)*glaze;
        fill+=vec3(1.08,.49,.207)*(.097*pool+.268*sunspot)*lit*lit*joint;
        fill+=vec3(.08,.052,.05)*warm;
        fill+=vec3(.011,.016,.036)*smoothstep(-.1,.4,N.z);
    }else if(mat<2.5){
        float gleam=pow(shine,24.)+.42*pow(shine,6.);
        METALLIC=.69;
        ROUGHNESS=clamp(.272+.094*speck.b+.09*g.g,.19,.43);
        c*=vec3(1.,.91,.64)*(.98+.14*g.r);
        fill=vec3(.302,.107,.028)*(.49+.54*pool+.73*key+.46*warm+.52*rim);
        fill+=vec3(1.45,.813,.31)*(gleam+.29*sky+.14*sunspot);
        fill*=1.-.53*under;
        c*=1.-.31*under;
    }else if(mat<3.5){
        float touched=clamp(.46+.54*pool+.27*warm-.62*under,.23,1.);
        c*=.86+.16*speck.g+.08*g.r;
        fill=vec3(.507,.264,.136)*touched+vec3(.152,.061,.016)*warm;
    }else if(mat<4.5){
        fill=c*(.43+.39*pool+.34*warm)+vec3(.107,.014,.041);
    }else{
        c*=.88+.24*speck.r+.33*g.g;
        ROUGHNESS=.88;
        fill=vec3(.037,.032,.069)+vec3(.452,.266,.178)*pool*(.22+.78*sky);
    }
    // Broad pools of sunlight above the roof, fewer mottled highlights under the eaves.
    float reveal=broken_light*smoothstep(.407,.773,pen+.116*g.r+.157*grain_shadow.g);
    float door=1.-smoothstep(.67,.932,abs(p.x-.85));
    float inset=door*(1.-smoothstep(2.08,2.39,p.z))*smoothstep(.67,.984,p.y);
    float jamb=1.-smoothstep(.112,.315,min(abs(p.x+.13),abs(p.x-1.83)));
    float eaves=smoothstep(1.8,3.14,p.y)*(1.-smoothstep(3.37,3.61,p.y));
    float post_shadow=.38*jamb*(1.-smoothstep(1.93,2.08,p.z));
    if(mat<.5){
        vec2 lengthwise=UV2.y>.5?uv.yx:uv;
        float vein=texture(grain,lengthwise*vec2(.143,5.3)+g.gb*.022).r-.5;
        float fleck=texture(grain,lengthwise*vec2(.671,19.71)+vec2(.032,vein*.12)).g-.5;
        float grainlight=.74+.29*vein+.257*fleck+.104*speck.g;
        float worn=smoothstep(.119,.261,vein+.45*fleck)*(.23+key*.34+sky*.39);
        float joint=mix(.68,1.,smoothstep(.015,.122,abs(p.y-1.477)));
        c=mix(c*vec3(.869,.97,1.11),vec3(.394,.114,.049),worn*.46);
        c*=grainlight*(1.-.25*inset-.14*eaves)*joint;
        fill*=.704+.13*vein+.104*fleck;
        fill*=vec3(.837,1.063,1.052)*(1.-.23*eaves-.24*inset-post_shadow);
        fill+=vec3(.048,.012,.019)*inset+vec3(.056,.017,.014)*warm;
        fill+=vec3(.518,.203,.069)*worn*(.21+.39*sunspot);
        fill+=vec3(.326,.146,.056)*reveal*pow(lit,1.82)*(1.-eaves);
        fill+=vec3(.027,.013,.027)*rim;
        ROUGHNESS=clamp(.495+vein*.166+.081*fleck-.12*worn,.24,.65);
    }else if(mat<1.5){
        float tile=smoothstep(3.42,3.93,p.y);
        float crest=pow(max(.0,dot(N,keydir)),6.);
        float strip=texture(grain,p.xz*vec2(1.72,.51)+.033*speck.rg).b-.5;
        float glaze=pow(shine,29.)*(.32+.7*sunspot);
        float ledge=1.-smoothstep(.007,.08,abs(p.y-5.987));
        float groove=smoothstep(.12,.9,abs(N.x));
        fill*=vec3(.68,.675,.657)*(.88+.22*strip);
        c*=vec3(.759,.767,.827)*(.92+.36*strip);
        fill+=vec3(.071,.087,.136)*(crest*.59+.56*groove+ledge*.6);
        fill+=vec3(.143,.158,.237)*glaze;
        fill+=vec3(1.09,.48,.157)*reveal*tile*(.067+.204*crest+.091*rim);
        ROUGHNESS=clamp(.412+.155*g.g+.105*strip,.28,.56);
    }else if(mat<2.5){
        float highlight=pow(shine,56.)+.53*pow(shine,11.);
        float bounce=pow(max(0.,dot(N,normalize(vec3(.46,-.37,.85)))),5.);
        float patina=smoothstep(-.062,.238,g.g+.38*speck.b);
        fill=fill*(.409+.182*key+.081*speck.g)+vec3(.267,.114,.034)*bounce;
        fill*=mix(vec3(1.,.976,.91),vec3(.71,.807,.93),patina);
        fill+=vec3(.89,.528,.228)*highlight;
        c*=vec3(.884,.684,.579)*(1.-.219*patina);
        ROUGHNESS=.317+.181*patina;
    }else if(mat<3.5){
        float moon=1.-smoothstep(.953,1.11,length(p.xy-vec2(-1.35,2.094)));
        fill*=1.-.41*eaves-post_shadow-.165*moon;
        c*=1.-.226*eaves-post_shadow-.16*moon;
    }else if(mat>4.5){
        float stepLight=smoothstep(.056,.294,pool+.124*g.r)*sky;
        float chips=texture(grain,uv*2.143+.036*g.rg).r-.5;
        c*=.857+.46*chips;
        fill+=vec3(.347,.153,.079)*stepLight;
    }
    // Soft, colored bounce from the paper window and the garden.
    float lightwell=exp(-1.53*length(p-vec3(-1.35,2.094,2.041)));
    if(mat<.5){
        vec3 stain=mix(vec3(.193,.063,.042),vec3(.376,.127,.072),lit);
        float age=.136+.079*g.r+.038*speck.b;
        c=mix(c,stain*(.35+.82*c.r),age);
        float shade_luma=dot(fill,vec3(.39,.52,.09));
        fill=mix(fill,vec3(1.29,.938,.785)*shade_luma,.164);
        fill+=vec3(.11,.043,.018)*lightwell+vec3(.019,.008,.006)*(.36+.51*key);
        float recessed=max(inset,.539*eaves);
        fill*=vec3(1.069,.894,.891)*(1.-.327*recessed);
        c*=vec3(1.06,.903,.835)*(1.-.203*recessed);
        fill+=vec3(.042,.006,.014)*inset;
        fill+=vec3(.124,.052,.013)*pow(pool,3.)*(1.-recessed)*(.23+.77*lit);
    }else if(mat<1.5){
        fill=mix(fill,vec3(.044,.052,.093),.086);
        fill+=vec3(.027,.014,.013)*(sky+.17*rim);
        ROUGHNESS=min(.62,ROUGHNESS+.047);
    }else if(mat>2.5 && mat<3.5){
        fill+=vec3(.256,.081,.015)*lightwell;
        fill*=mix(vec3(.78,.759,.775),vec3(1.,.964,.955),1.-smoothstep(2.91,3.72,p.y));
    }
    float trim=1.-.7*eaves-.19*inset;
    float flecks=broken_light*smoothstep(.561,.773,.37*pen+.375*strands+.255*small+.102*grain_shadow.b);
    float pale=clamp((.48*lace.y+.61*sunspot)*(.28+.72*lit)*trim,.0,1.);
    if(mat<1.5 || mat>4.5){
        c*=mix(vec3(.74,.815,.966),vec3(1.18,1.061,.951),pool);
        fill*=mix(.913,1.042,pool);
        fill+=vec3(.153,.086,.034)*pale;
        fill+=vec3(.695,.328,.126)*flecks*trim*(.157+.67*lit+.19*sky);
        fill*=1.-.14*max(.0,1.-p.y/.915);
    }

    if(mat<.5){
        float portico=(1.-smoothstep(-2.25,-.58,p.x))*(1.-smoothstep(1.37,2.68,p.y));
        float shoulder=smoothstep(.062,.385,dot(fill,vec3(.49,.39,.12)));
        fill*=1.-portico*(.118+.429*shoulder);
        c*=1.-portico*(.105+.152*shoulder);
        ROUGHNESS=mix(ROUGHNESS,max(ROUGHNESS,.59),portico);
    }
    ALBEDO=c;
    EMISSION=fill;
    EMISSION*=mix(vec3(1.),vec3(.24,.24,.49),dusk);
    if(festival_weight>.001){
    vec3 prior=EMISSION;
    // Direct lighting still reaches the eaves. Replace the strong daylight
    // highlights with weak sky reflections and warm spill from the paper.
    float paper=step(2.5,mat)*(1.-step(3.5,mat));
    float night_tile=step(.5,mat)*(1.-step(1.5,mat));
    float glow=warm+.31*lightwell;
    vec3 dim_wood=fill*vec3(.146,.189,.35);
    dim_wood+=vec3(.49,.141,.028)*glow*(.42+.58*lit);
    dim_wood+=vec3(.044,.135,.233)*star_cast.y*night_tile*(.10+.52*sky+.29*rim);
    dim_wood+=vec3(.014,.022,.065)*night_tile*(.21+sky);
    dim_wood+=vec3(.041,.006,.007)*(1.-step(.5,mat))*lit*(1.-under);
    EMISSION=mix(dim_wood,fill*vec3(1.2,.88,.61),paper);

    EMISSION=mix(prior,EMISSION,festival_weight);
    }
}
