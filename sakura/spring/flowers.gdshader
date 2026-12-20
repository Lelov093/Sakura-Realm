shader_type spatial;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
varying float cluster;
varying float sunward;
varying float exposure;
varying float shelter;
varying float crest;
varying float petal_seed;
uniform float warm;
uniform bool cinema=true;
varying float cloud_light;
render_mode cull_disabled, specular_disabled, diffuse_lambert_wrap;

// Packed petal disk: white throat, tonal relief, pollen, silhouette.
uniform sampler2D flower : filter_linear_mipmap_anisotropic, repeat_disable;
uniform float night;
uniform float clock;
uniform float gust;
uniform vec3 sun;
#include "projection.gdshaderinc"

uniform vec3 star_cast;
uniform vec3 sky_fill;
varying float sheen;
varying vec3 pigment;
varying vec3 upward;
varying float species;
varying float brightness;
varying float verge;
varying float dew;
varying float leaf;
varying float depth;
bool corolla(float kind){return kind>7.5||(kind>.5 && kind<1.5)||(kind>3.5 && kind<5.5);}

// Hermite interpolation in world units keeps the broad penumbra
// continuous even when the flower mesh changes detail level.
float knot(vec2 v){
    vec3 h=fract(v.xyx*vec3(.1031,.103,.0973));
    h+=dot(h,h.yzx+33.33);
    return fract((h.x+h.y)*h.z);
}
float shade_noise(vec2 v){
    vec2 k=floor(v);
    vec2 f=fract(v);
    f=f*f*(3.-2.*f);
    return mix(mix(knot(k),knot(k+vec2(1.,0.)),f.x),
        mix(knot(k+vec2(0.,1.)),knot(k+vec2(1.,1.)),f.x),f.y)-.5;
}


#include "wind.gdshaderinc"



uniform vec4 heads[19];
void vertex() {
    vec2 site = MODEL_MATRIX[3].xz;
    if(festival_weight>.001 && UV2.x!=2.){
        float bank=smoothstep(1.9,10.4,length(site-vec2(-21.,111.)));
        float tuft=.46+.13*INSTANCE_CUSTOM.g+.09*sin(.97*site.x+1.21*site.y);
        VERTEX.y*=mix(1.,mix(tuft,1.,bank),festival_weight);
    }
bool portrait=INSTANCE_CUSTOM.a>1.5 && INSTANCE_CUSTOM.a<2.5 && COLOR.a<.12;
    int stem=clamp(int(round(COLOR.a*255.))-1,0,18);
    vec4 head=portrait?heads[stem]:vec4(0.);
    vec2 root=site+head.xz;
    float seed=fract(sin(dot(root,vec2(13.72,5.35)))*1354.58);
    float mass=portrait?smoothstep(.12,.32,abs(head.w)):.28;
    float pendant=head.w<0.?1.:0.;
    float t=clock-(.045+.17*mass+.154*pendant+.124*seed);
    float pulse=passing_wind(root,t);
    float noise_phase=6.283185*seed;
    float eddy=sin(t*(1.64+.56*seed)+noise_phase+.33*sin(t*.93+root.x));
    float wind=sin(dot(root,vec2(.68,.24))-1.73*t+.39*sin(.71*t+.36*root.y));
    float flutter=sin(t*(2.51+.48*seed)-root.x*1.14+root.y*.85+noise_phase);
    float local_wave=.096*wind+.083*eddy+.042*flutter;
    float wake=sin((2.84+.39*seed)*t+noise_phase-.72)*passing_wind(root,t-.79);
    float strength=portrait?.79:.642;
    float drive=portrait?.974:.922;
    float sway=.154+strength*local_wave*(.93+pulse*.44)+drive*(pulse*.407+.062*wake);
    sway*=1.05-.16*mass;
    flutter=strength*(.29*flutter+.14*eddy+.12*wind+.069*wake);

    vec3 p = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float stripe=site.x+site.y*.43-32.*star_cast.x+3.*sin(site.y*.127)+1.8*sin(site.x*.31+site.y*.39);
    float ripple=sin(site.y*.77+site.x*.21-clock*.88)+.52*sin(site.x*1.67-site.y*.71);
    float glimmer=1.-smoothstep(.4,14.,abs(stripe));
    float reflected=1.-smoothstep(.0,26.,abs(stripe-8.+3.*ripple));
    float glint=smoothstep(.61,1.28,ripple)*smoothstep(.2,.94,wind);
    sheen=sky_fill.z*.23*glint+star_cast.y*(glimmer+.37*reflected)*(.35+.26*wind+.42*smoothstep(-.63,.84,ripple)+.68*glint);
    float d = distance(p,CAMERA_POSITION_WORLD);
    depth=d;
    // Atlas discs use the same radius at the LOD boundary. Close the seven
    // secondary blooms individually over a broad band before dropping them.
    if(UV2.x==1. && COLOR.a>.51 && COLOR.a<.76){
        float far_mix=smoothstep(39.,67.,d+3.*(seed-.5));
        float radius=mix(.723+.12*smoothstep(15.,29.,d),1.,far_mix);
        if(COLOR.a<.64)radius*=1.-smoothstep(36.,65.,d+4.*(COLOR.r-.5));
        UV=.5+(UV-.5)/max(.025,radius);
    }
    if(UV2.x==1. && COLOR.a>.81 && COLOR.a<.90 && INSTANCE_CUSTOM.a<1.5){
        UV=.5+(UV-.5)/max(.14,1.-.86*smoothstep(8.,15.,d+seed));
    }
    leaf=sin(site.x*.59+site.y*.18)+.6*sin(site.y*1.12-site.x*.38);
    float curve=sin(site.y*.82+site.x*.33+sin(site.x*.51))+.46*sin(site.x*1.27+site.y*1.07);
    float gap=smoothstep(.24,1.29,curve+.53*leaf);
    dew=smoothstep(.32,.67,INSTANCE_CUSTOM.g*COLOR.b)*gap;
    float bend = UV2.y*UV2.y;
    float road=site.x-(10.7+5.9*sin((site.y-6.)*.102)-7.*smoothstep(48.,96.,site.y)+2.*sin((site.y-6.)*.043));
    float bank=(1.-smoothstep(1.65,3.1,abs(road)))*smoothstep(10.,15.,site.y);
    float small=1.-smoothstep(.9,2.,distance(site,vec2(12.91,31.43)));
    if(INSTANCE_CUSTOM.a<1.5 && UV2.x!=2.){
        VERTEX.y*=(1.-.168*small-.47*bank)*(1.-.56*smoothstep(35.,55.,site.y)*(1.-smoothstep(2.2,5.8,abs(road))));
        vec3 shift=vec3(sign(road)*bank*.293,0.,0.);
        VERTEX+=transpose(mat3(MODEL_MATRIX))*shift;
    }
    vec3 offset = vec3(.13*sway,-.022*sway*sway,.043*flutter+.035*sway)*bend;
    offset.z+=(.018*wind_front.w*pulse-.021)*sway*bend;
    VERTEX+=transpose(mat3(MODEL_MATRIX))*offset;
    if(portrait && UV2.x>.5){
        vec3 rel=VERTEX-offset-head.xyz;
        float late=passing_wind(root,t-.11-.105*mass-.162*pendant);
        float response=.56*eddy+.44*wind;
        float lean=strength*.047*response+drive*(.076*late+.029*wake);
        lean+=pendant*(.067*sin(2.16*t+noise_phase)+.034*wake);
        float nod=strength*(.027*flutter+.017*eddy)+.034*late;
        mat2 rot=mat2(vec2(cos(lean),-sin(lean)),vec2(sin(lean),cos(lean)));
        mat2 tip=mat2(vec2(cos(nod),sin(nod)),vec2(-sin(nod),cos(nod)));
        vec3 turned=rel;
        turned.xy=rot*turned.xy;
        turned.yz=tip*turned.yz;
        NORMAL.xy=rot*NORMAL.xy;
        NORMAL.yz=tip*NORMAL.yz;
        VERTEX+=turned-rel;
        if(UV2.x>7.5 || UV2.x==2.){
            bool resting=UV2.x==2.;
            bool together=UV2.x>8.5 || resting;
            float phase=4.76*t+noise_phase+4.6*(together?.41:COLOR.r);
            float lip=resting?.574-.242*UV.y+.029*UV.x:UV.y;
            float ripple=sin(phase+.45*eddy)*(.0012+.00195*late);
            VERTEX.y+=lip*lip*ripple;
            vec3 radial=normalize(turned+vec3(.00001));
            NORMAL=normalize(NORMAL-radial*(2.*lip*ripple/max(.12,head.w))*NORMAL.y);
            if(resting){
                // Only lift one loose lip. Preserve the centre contact patch.
                float lift=smoothstep(.24,.96,UV.y)*late*(.78+.22*sin(4.3*t));
                VERTEX+=NORMAL*(.0068*lift);
                NORMAL=normalize(NORMAL+.059*lift*vec3(.82,.31,-.18));
            }
        }else if(UV2.x>5.5 && UV2.x<7.5){
            float weight=smoothstep(.03,.38,length(rel)/max(.01,head.w));
            VERTEX.x+=weight*(.00066+.00102*late)*sin(3.94*t+noise_phase);
        }
    }

    upward = normalize(mat3(MODEL_MATRIX)*NORMAL);
    if(cinema){
        float shade=sin(site.x*.132-site.y*.175)+.55*cos(.42*site.x+.077*site.y)+.26*sin(.71*site.y);
        cloud_light=.478+.497*smoothstep(-.72,1.14,shade+.31*curve)+.28*gap;
        cloud_light=mix(.91,cloud_light,.69);
    }
    species = UV2.x; // 0: foliage; 1: nemophila; 2: fallen cherry petal
    brightness = INSTANCE_CUSTOM.b;
    verge = INSTANCE_CUSTOM.a;
    // Shared rolling drifts at all three mesh resolutions.
    vec2 slope=site*vec2(.029,.051);
    vec3 broad=textureLod(grain,slope,1.3).rgb-.5;
    vec3 spots=textureLod(grain,site*.107+.063*broad.rg,1.6).rgb-.5;
    // Light reaches each flower at a different height. Project the canopy
    // onto its rest position; no sliding pattern when the camera moves.
    float height=p.y-MODEL_MATRIX[3].y;
    crest=smoothstep(.29,.785,height);
    vec2 q=p.xz+vec2(.96*sun.x,.26)*height;
    // Moving pockets of shade in the lee of the tree; no camera-relative light.
    q-=vec2(.128,.036)*pulse*(1.-smoothstep(18.,43.,length(site-vec2(6.,0.))));
    vec2 sweep=vec2(shade_noise(q*.094),shade_noise(.073*q+5.27));
    vec2 warped=q+4.5*sweep+.46*broad.gb;
    float bough=shade_noise(vec2(.099*warped.x+.054*warped.y,.187*warped.y-.079*warped.x)+1.27);
    float leaves=shade_noise(warped*.528+4.03);
    float sunlane=2.62*bough+1.37*sweep.y+.37*leaves;
    float arc=2.65*shade_noise(.152*warped+.38)+1.21*spots.b+.48*broad.g;
    cluster=smoothstep(.146,1.09,arc+.513*spots.g);
    exposure=smoothstep(-.69,.62,sunlane+.47*broad.b+.31*spots.g);
    float grove=1.-smoothstep(12.,39.,length(q-vec2(7.,.0)));
    float broken=textureLod(grain,q*.113+.074*spots.rg,1.2).r-.5;
    float gaps=leaves*1.47+spots.r*.36+broken*(.86+grove)+.56*sunlane;
    float pool=smoothstep(-.28,.59,gaps-.183*grove);
    float crown_light=smoothstep(.11,.57,broken+.26*leaves+.13*crest);
    shelter=clamp(.442*exposure+.312*pool+.262*crest+.173*crown_light-.081,.0,1.);
    if(verge>1.5 && verge<2.5)shelter=clamp(.42+.31*pool+.146*crest,.0,.94);
    // The low bank beneath the cherry branches is in half shade.
    float lee=1.-smoothstep(.27,1.32,length((q-vec2(11.4,25.76))/vec2(6.27,6.43)));
    if(verge<1.5 || verge>2.5) shelter*=1.-lee*(.417-.147*crown_light);
    petal_seed=COLOR.r;
    sunward=dot(COLOR.gb*2.-1.,vec2(-.818,.71));
    if(species>7.5)sunward=COLOR.g*2.-1.;
    if(corolla(species)){
        float seed=fract(INSTANCE_CUSTOM.g*4.73+COLOR.g*2.78);
        float blue_pool=smoothstep(-.93,.81,.41*arc+.88*broad.g+.69*spots.g+.37*sunlane);
        float white=smoothstep(.726,1.127,seed*.77+.296*cluster+.111*exposure+.091*spots.b);
        float plum=smoothstep(.62,1.45,-arc+spots.b*.85);
        float blush=smoothstep(.74,1.13,fract(COLOR.r*1.28+INSTANCE_CUSTOM.b*2.31)*.791+.44*plum+.13*gap+.06*cluster);
        vec3 base=mix(vec3(.042,.087,.486),vec3(.114,.287,.934),.28*COLOR.r+.72*blue_pool);
        base=mix(base,vec3(.178,.146,.753),.27*INSTANCE_CUSTOM.r);
        base=mix(base,vec3(.934,.209,.465),blush*.93);
        base=mix(base,vec3(.529,.625,.906),white);
        if(verge>4.5)base=mix(vec3(.061,.132,.603),vec3(.124,.366,.949),COLOR.r);
        else if(verge>3.5)base=mix(vec3(.481,.586,.915),vec3(.923,.831,.76),COLOR.r);
        else if(verge>2.5)base=mix(vec3(.71,.138,.341),vec3(.997,.35,.56),COLOR.r);
        else if(verge>1.5)base=mix(vec3(.068,.138,.627),vec3(.184,.346,1.034),COLOR.r);
        pigment=base*mix(1.,brightness,.56)*(1.+wind*.018);
        cloud_light=mix(.594,1.106,shelter)+.059*crown_light;
        if(species>7.5)cloud_light=.838+.22*shelter;
        dew=gap*pow(seed,16.);
    } else {
        pigment=COLOR.rgb*brightness;
    }
    // The outermost strips become a field of painted flecks on the soil.
    pigment *= mix(1.07,.93,smoothstep(40.,100.,d));
}

uniform float dusk;
void fragment() {
    vec3 albedo = pigment;
    vec3 n = normalize(upward);
    float facing = max(0.,dot(n,sun));
    if(species>7.5){
        float u=UV.x;
        float t=UV.y;
        float seed=petal_seed*5.32;
        vec2 coord=vec2(u*.293,t*.364)+vec2(seed,.69*seed);
        vec3 low=texture(grain,coord).rgb-.5;
        vec3 filigree=texture(grain,coord*vec2(4.3,1.61)+low.rg*.073).rgb-.5;
        // Fibres split towards the lip. The root is denser and the body
        // carries less light where the adjacent blades overlap.
        float bend=u+.018*sin(3.5*t+seed+u*6.)+.012*low.b+.005*filigree.r;
        float radial=bend*(1.+.073*t)+.016*sin(8.*u+seed)*t;
        float detail=1.-smoothstep(.011,.048,fwidth(radial));
        float veins=pow(.5+.5*cos(47.*radial+1.21*sin(9.*u+seed)),12.);
        float forks=pow(.5+.5*cos(127.*radial+2.83*sin(9.*u+2.7*t)+.59*filigree.b),7.);
        float thread=texture(grain,vec2(radial*4.1+filigree.g*.046,t*.144+seed)).b-.5;
        float cells=.65*filigree.b+.5*low.r+.9*thread;
        float trace=(veins+.65*forks)*smoothstep(.04,.45,t)*detail;
        float edge=smoothstep(.72,.994,t);
        float rim=smoothstep(.972,.999,t);
        float lap=smoothstep(.667,.986,abs(u))*smoothstep(.19,.63,t)*(1.-smoothstep(.744,.972,t));
        float side=smoothstep(.43,.981,abs(u))*(.24+.76*t);
        float center=1.-smoothstep(.01,.601-.064*abs(u),t+.038*cells+.044*trace);
        float core=1.-smoothstep(.01,.29,t);
        float front=smoothstep(-.23,.83,dot(sun,n));
        float back=smoothstep(-.24,.83,dot(-sun,n));
        float face=abs(dot(normalize(mat3(VIEW_MATRIX)*n),VIEW));
        float glancing=pow(1.-min(face,1.),1.57);
        float exposed=smoothstep(-.086,.796,sunward+.115*low.g+.071*filigree.r);
        float thin=smoothstep(.26,.99,t);
        float density=1.19-.69*thin-.224*edge+.49*lap+.076*trace-.151*cells;
        float clarity=exp(-max(.075,density)*(1.19+.43*glancing));
        float light=clamp(.79*exposed+.47*back+.136*glancing,.0,1.);
        float scatter=clarity*light*(.92+.39*cells+.153*trace);
        float coat=.974-.19*side-.123*lap+.053*low.b;
        vec3 blue=mix(vec3(.039,.112,.583),vec3(.107,.241,.986),.19+.52*petal_seed+.29*facing);
        vec3 base=mix(blue,vec3(.908,.802,.657),center);
        vec3 tissue=base*coat*(.784+.21*front+.181*back);
        tissue*=1.+(.266*cells-.286*trace+.245*thread)*smoothstep(.11,.68,t);
        albedo=tissue*(.521+.161*front);
        BACKLIGHT=tissue*clarity*.64;
        EMISSION=tissue*(.15+.13*back)+vec3(.018,.043,.151)*coat;
        EMISSION+=vec3(.381,.207,.078)*center+vec3(.501,.264,.077)*core;
        EMISSION+=vec3(.098,.162,.312)*clarity*(.98+.42*cells);
        EMISSION+=vec3(.116,.18,.304)*glancing*thin*(.51+.51*front);
        // Grazing rays carry warm light along folds, with a finer bright edge.
        EMISSION+=vec3(1.26,.526,.224)*scatter*(.121+.34*thin+.64*edge+.58*glancing);
        EMISSION+=vec3(1.74,.696,.23)*rim*light*(.76+.45*trace+.46*cells);
        EMISSION+=vec3(.186,.223,.343)*rim*(.32+.445*back);
        EMISSION+=vec3(.475,.207,.101)*back*glancing;
        EMISSION+=vec3(.351,.149,.044)*glancing*center*(.53+.54*trace);
        EMISSION+=vec3(.21,.108,.076)*trace*(.12+scatter);
        EMISSION*=1.-.18*lap;
        if(species>8.5){
            vec2 xy=vec2(u-.092,t-.574);
            float shade=length(vec2(.64*xy.x+.94*xy.y,.071*xy.x-.864*xy.y)/vec2(.233,.254));
            float contact=mix(.37,1.,smoothstep(.46,1.17,shade));
            albedo*=contact;
            EMISSION*=contact;
        }
    } else if(corolla(species)){
        vec2 disk=(UV-.5)*2.;
        float r=length(disk);
        float a=atan(disk.y,disk.x+.000001);
        float lobe=.5-.5*cos(a*5.);
        vec4 mask=texture(flower,UV,-.66);
        float border=.982-.207*pow(lobe,2.41)+.006*sin(17.*a+.63)+.003*sin(31.*a);
        if(species>3.5 ? r>border : (r>1.22 || mask.a<.41))discard;
        float near=1.-smoothstep(5.,21.,depth);
        float broad=smoothstep(13.,56.,depth);
        float feature=step(1.5,verge)*(1.-step(2.5,verge));
        float detail=1.-smoothstep(.008,.061,length(fwidth(UV)));
        float seed=petal_seed*3.863;
        vec3 view_n=normalize(mat3(VIEW_MATRIX)*n);
        float lit=smoothstep(-.42,.88,dot(n,sun));
        float back=clamp(dot(view_n,vec3(.64,-.72,.216)),0.,1.);
        // Noise is stretched in each lobe's tangent frame, never in screen space.
        float sector=floor(a*.7957747+.5);
        float da=a-sector*1.256637;
        vec2 flesh=vec2(r*sin(da),r*cos(da));
        vec2 root=vec2(seed+sector*.121,seed*.36);
        vec3 noise=texture(grain,root+flesh*.406).rgb-.5;
        vec2 qs=vec2(da*.58+flesh.x*.31+.054*noise.r+.021*noise.b, r*.227);
        vec3 fibers=texture(grain,root+qs*2.07).rgb-.5;
        vec3 veins=texture(grain,root+qs*4.75+fibers.rg*.046).rgb-.5;
        float fork=sin(84.*da+sin(23.*da+seed)*2.+3.3*r+1.48*noise.r+2.71*fibers.b+.9*sin(7.*r+16.*da));
        float tracery=pow(.5+.5*fork,7.)*smoothstep(.18,.42,r)*detail;
        float cell=(.43*fibers.b+.46*veins.r+.31*veins.b)*detail;
        float stripe=smoothstep(.086,.29,veins.b+.24*fibers.r);
        float luminous=clamp(.50+.38*noise.b+cell,0.,1.);
        float edge=border-r;
        float lip=1.-smoothstep(.0,.017,edge);
        float rim=1.-smoothstep(.002,.118,edge);
        float core=1.-smoothstep(.026,.403+.073*near+.054*feature-.051*near*(1.-feature)-.071*lobe,r+detail*(.052*fibers.r+.051*noise.r));
        float pistil=1.-smoothstep(.02,.36,r);
        float val=1.-.16*lobe-.16*pow(lobe,9.)*r;
        vec3 petal=mix(pigment,vec3(.862,.824,.812),core*(1.-.35*broad));
        petal+=vec3(.163,.127,.084)*pistil;
        float fold=clamp(.77+.27*view_n.y-.18*view_n.x+.14*lit+.144*noise.r,.49,1.12);
        petal*=mix(1.,fold,.59*near);
        petal*=mix(1.,val,.7+.27*near);
        petal*=1.+(.47*cell-.11*stripe+.196*noise.g-.14*tracery)*detail*smoothstep(.11,.48,r);
        if(species<1.5)petal=mix(petal,vec3(.929,.582,.199),mask.b*(1.-.48*broad));
        float shade=.83+.17*exposure;
        albedo=petal*(.686-.19*near+.1*lit)*shade;
        float clear=smoothstep(.14,.87,back+.16*noise.b);
        if(feature>.5)clear=smoothstep(.21,.89,sunward+.119*noise.g+.089*cell);
        float thin=smoothstep(.63,.985,r);
        vec3 glass=vec3(.035,.057,.197)*(.73+.27*lit);
        glass+=vec3(.161,.099,.058)*core+vec3(.231,.107,.019)*pistil;
        glass+=vec3(.048,.056,.109)*thin*(.62+.46*fold);
        float light=near*mix(.53,1.,feature);
        EMISSION=petal*(.185+.064*lit+.031*cluster);
        EMISSION+=glass*light*(1.+.41*cell-.111*stripe*detail-.116*tracery);
        // Warm transmitted light is confined to thin sun-facing tissue.
        float scatter=(.29*thin+.41*rim+lip)*clear*(.42+.85*luminous);
        EMISSION+=light*scatter*vec3(1.06,.38,.123)*detail;
        EMISSION+=light*vec3(.128,.143,.22)*(lip+.141*rim)*detail;
        EMISSION+=vec3(.56,.232,.087)*light*clear*(.06+.15*thin+.87*lip);
        EMISSION+=vec3(.091,.122,.238)*light*detail*smoothstep(.4,.97,r)*stripe;
        EMISSION+=vec3(.023,.013,.011)*light*tracery;
        EMISSION*=1.-.187*detail*pow(lobe,6.)*r;
        float blaze=pow(.5+.5*cos(41.*da+2.11*noise.b+4.84*fibers.r+3.4*r+veins.b*1.1),7.);
        EMISSION+=light*detail*vec3(.063,.073,.103)*blaze*(.35+.46*clear);
        if(verge>2.5)EMISSION+=petal*vec3(.095,.081,.089);
        if(feature>.1)EMISSION+=vec3(.174,.066,.021)*clear*detail*thin;
        EMISSION+=vec3(.012,.026,.064)*(.68+.63*exposure)*(1.-near);
        EMISSION+=vec3(.009,.014,.029)*cluster*(1.-near);
        EMISSION+=vec3(.023,.062,.243)*night*(.49+rim);
        BACKLIGHT=petal*mix(.061,.148,clear);
        if(species>4.5){
            vec2 loc=disk-vec2(.568,.02);
            float h=length(vec2(dot(loc,vec2(.367,.931))/.164,dot(loc,vec2(-.924,.381))/.293));
            float shade_mask=mix(.553,1.,smoothstep(.69,1.15,h));
            EMISSION*=shade_mask;
            albedo*=shade_mask;
        }
    } else if(species>6.5) {
        float l=clamp(.47+.53*dot(sun,n),0.,1.);
        albedo=vec3(.854,.628,.296)*(.55+.49*l);
        EMISSION=vec3(.34,.244,.126)+vec3(.42,.29,.104)*l;
    } else if(species>5.5) {
        float lit=smoothstep(-.94,.72,dot(n,sun));
        float spot=pow(max(.0,dot(normalize(vec3(-.55,.74,.423)),normalize(mat3(VIEW_MATRIX)*n))),12.);
        albedo=pigment*(.38+.61*lit);
        EMISSION=vec3(.462,.109,.004)+vec3(1.06,.587,.089)*lit+vec3(1.62,1.04,.68)*spot;
    } else if (species > 2.5) {
        albedo*=.76;
        EMISSION=pigment*vec3(.42,.29,.17)*(.94-.64*night);
        if(verge>1.5 && verge<2.5){
            float fold=pow(.5+.5*cos(29.*UV.x+UV.y*2.1),6.);
            float lip=smoothstep(.71,.997,UV.y);
            float edge=pow(abs(UV.x),4.);
            albedo*=1.-.25*edge-.13*fold;
            EMISSION+=vec3(.041,.064,.194)*(.69+.47*UV.y-.62*edge);
            float flank=smoothstep(-.24,.87,dot(n,vec3(-.79,.31,.46)));
            EMISSION+=vec3(.114,.107,.169)*flank*(.43+.81*fold)*UV.y;
            EMISSION*=1.-.23*edge-.12*fold;
            EMISSION+=vec3(.267,.144,.124)*lip*(.17+facing+.27*fold);
        }
    } else if (species > 1.5) {
        float cut = .214*exp(-UV.x*UV.x*61.)*smoothstep(.52,.89,UV.y);
        vec2 lip = vec2(UV.x/(.82+.23*UV.y),UV.y+cut);
        if(dot(lip,lip)>1.) discard;
        albedo *= vec3(1.,.83,.92)+vec3(.15,.28,.2)*abs(UV.x)+.135*UV.y;
        // Translucent rim and a central crease on the fallen petals.
        if(verge>.0){
            float tip=smoothstep(-.95,.78,UV.y);
            float fold=UV.x+.08*sin(2.9*UV.y);
            float ridge=exp(-abs(fold)*18.);
            float vein=pow(.5+.5*cos(28.*fold/(1.5+.49*UV.y)),6.);
            float curl=clamp(.44*tip+.19*abs(fold)+.31*pigment.g,.0,1.);
            vec3 silk=mix(vec3(.58,.094,.24),vec3(1.,.69,.75),curl)*brightness;
            silk*=.87+.14*fold+.21*smoothstep(.64,1.,length(lip))+.065*vein-.18*ridge;
            albedo=mix(albedo,silk,min(verge,1.));
        }
        EMISSION = albedo*mix(vec3(.22),vec3(.235,.15,.51),night);
        if(UV2.y>.4){
            vec3 blush=texture(grain,vec2(UV.x*.428,UV.y*.061)).rgb-.5;
            float curl=smoothstep(-.89,.73,UV.x+.11*blush.g+.21*UV.y);
            albedo=mix(vec3(.683,.059,.154),vec3(1.,.43,.57),curl)*(.97+.21*blush.r);
            float seam=pow(1.-min(1.,abs(UV.x+.033*sin(4.*UV.y))),18.);
            albedo*=.84+.13*UV.y-.161*seam;
            EMISSION=albedo*(.336+.36*curl)+vec3(.473,.165,.094)*smoothstep(.88,1.,length(lip));
            EMISSION+=vec3(.197,.093,.117)*curl*curl+.063*blush.r;
            EMISSION*=1.-.15*seam;
        }
        BACKLIGHT = albedo*.11;
    } else {
        albedo*=mix(vec3(.64,.72,.62),vec3(.21,.23,.57),night);
        EMISSION = albedo*vec3(.09,.115,.18);
        BACKLIGHT = albedo*.31;
    }
    if(corolla(species)&&species<5.5){
        float sep=smoothstep(.08,.916,shelter);

        float core=(1.-smoothstep(.025,.372,length(UV-.5)*2.));
        float light=clamp(.726+.374*sep+.094*crest,.0,1.2);
        EMISSION*=mix(vec3(.49,.61,.826),vec3(1.028,1.022,1.048),sep)*light;
        EMISSION+=vec3(.207,.106,.04)*core*sep*crest;
        float beam=pow(sep,3.)*smoothstep(.34,.95,crest);
        EMISSION+=beam*(vec3(.134,.089,.057)*core+vec3(.062,.044,.087)*albedo);
        EMISSION+=vec3(.009,.018,.061)*(1.-sep)*crest;
        EMISSION*=1.-.33*core*(1.-sep);
        albedo*=mix(vec3(.759,.864,1.07),vec3(1.12,1.07,.97),sep);
        albedo*=.89+.17*crest;
    }
    if(cinema){
        vec3 light_pool=mix(vec3(.68,.78,.98),vec3(1.12,1.058,.98),smoothstep(.45,1.2,cloud_light));
        albedo*=light_pool*cloud_light;
        EMISSION*=mix(.63+.37*cloud_light,cloud_light,.35);
        if(species<.5){
            EMISSION+=mix(mix(vec3(.01,.015,.055),vec3(.014,.024,.08),verge),vec3(.022,.066,.178),night)*(.65+.25*brightness);
        }
        if(corolla(species)){
            EMISSION+=vec3(.24,1.27,1.96)*sheen*albedo.b*.69*(1.-festival_weight);
            EMISSION+=albedo*vec3(.033,.071,.143)*cloud_light+vec3(.071,.062,.037)*dew;
        }
    }
    if(festival_weight>.001){
        vec3 night_base=EMISSION*mix(vec3(1.),vec3(.138,.17,.42),dusk);
// Re-use V4's moving glimmer & reflection, letting individual flower
// faces break the band. Do not turn the stems or the gaps into light.
    EMISSION*=vec3(.194,.243,.337);
    if(corolla(species)){
        float tip=smoothstep(.31,.91,crest);
        vec3 beam=normalize(vec3(1.63*star_cast.x,.85,-.28));
        float turn=smoothstep(.07,.87,abs(dot(n,beam)));
        float pocket=clamp(.52+.29*shelter+.19*exposure,.4,1.);
        float catchlight=(.49+.32*turn+.29*tip)*pocket;
        float blue=smoothstep(.04,.51,pigment.b-pigment.r);
        vec3 cold=mix(vec3(.98,.59,1.38),vec3(.215,1.14,2.016),blue);
        float shape=.45+.42*turn+.29*petal_seed;
        if(species<5.5){
            float throat=1.-smoothstep(.03,.39,length(UV-.5)*2.);
            float tissue=smoothstep(.04,.55,length(UV-.5)*2.);
            shape*=.38+.48*tissue+.36*throat;
            EMISSION+=vec3(.031,.046,.064)*throat*(.34+.66*turn);
        }
        EMISSION+=cold*sheen*(.16+.53*albedo.b)*catchlight*shape;
        float silver=smoothstep(.49,.93,turn*.47+.35*tip+.27*petal_seed);
        EMISSION+=vec3(.021,.045,.061)*silver*(.61+.56*sheen);
        EMISSION+=vec3(.027,.048,.164)*pigment*sky_fill.z*(.38+.76*turn)*pocket;
        EMISSION+=vec3(.06,.014,.036)*sky_fill.y*tip*albedo.r;
        EMISSION+=vec3(.006,.013,.051)*blue*tip*(.33+.67*cluster);
    }
        EMISSION=mix(night_base,EMISSION,festival_weight);
    }else{
        EMISSION*=mix(vec3(1.),vec3(.138,.17,.42),dusk);
    }
    NORMAL = normalize(mat3(VIEW_MATRIX)*n);
    ALBEDO = albedo*mix(vec3(1.),vec3(.43,.58,.92),star_cast.z);
    ROUGHNESS = .93;
    vec3 meadow_site=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz;
    float canopy_shade=1.-visibility(project_sun(meadow_site),2.);
    EMISSION*=vec3(1.)-vec3(.29,.21,.094)*canopy_shade;
    ALBEDO*=1.-.092*canopy_shade;
}
