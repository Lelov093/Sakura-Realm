shader_type spatial;
render_mode specular_disabled;

#include "wind.gdshaderinc"



#include "bough.gdshaderinc"




uniform sampler2D rind : repeat_enable, filter_linear_mipmap;
uniform bool cinema=false;
uniform bool fused = false;
uniform vec3 star_cast;
varying vec3 p;
varying vec3 n;

void vertex() {
	p = VERTEX;
	n = NORMAL;
	VERTEX += swing(p);
}

// Project bark along the lean of the tree without introducing seams at forks.
vec3 rind_at(vec3 q,vec3 w) {
	return texture(rind,q.zy).rgb*w.x+texture(rind,q.xz).rgb*w.y+texture(rind,q.xy).rgb*w.z;
}

uniform float dusk;
uniform float afternoon;
uniform float shore;
#include "projection.gdshaderinc"
// Long breaks in the cloud bank. Coordinates are constant down each
// sunlight ray. The canopy, rather than a screen mask, splits the light.
float spread(float x,float width){
    float u=x/width;
    return exp2(-u*u);
}
float openings(vec3 sample_point){
    vec2 foot=sample_point.xz-sun.xz*(sample_point.y/max(.08,sun.y));
    float a=foot.x-.093*foot.y;
    float b=foot.y;
    // Thin sky gaps in front of the upper boughs. Beneath them only
    // small, irregular openings continue to the grass line.
    float high=(.61*spread(a+2.6,1.78)+.43*spread(a-1.8,.46)+.24*spread(a-3.27,.71))*spread(b-57.,5.2);
    float mid=(.64*spread(a-8.5,2.87)+.37*spread(a-14.6,.83)+.28*spread(a-17.1,.36))*spread(b-49.,4.8);
    float west=(.071*spread(a+21.,3.1)+.043*spread(a+14.6,.81))*spread(b-24.,6.2);
    float gap=(.686*spread(a+5.2,1.26)+.371*spread(a+1.1,.47))*spread(b-19.,7.);
    float spring=(.82*spread(a-7.4,1.11)+.28*spread(a-9.,.41)+.48*spread(a-12.5,.79))*spread(b-13.,4.53);
    float east=(.48*spread(a-20.1,1.48)+.192*spread(a-26.6,2.35))*spread(b-22.,6.2);
    // Smaller slits passing between branches. Each has a soft envelope
    // transverse to the sun and a separate extinction length.
    float shaft=foot.x-.058*(b-50.);
    float crown=(1.14*spread(shaft-7.2,.89)+.66*spread(shaft-9.36,.284)
        +.41*spread(shaft-4.67,.36))*spread(b-50.,5.3);
    float shaft2=foot.x+.05*(b-36.);
    float fork=(1.52*spread(shaft2-12.3,.694)+.52*spread(shaft2-13.81,.241)
        +.44*spread(shaft2-16.14,.92))*spread(b-36.,4.53);
    float side=foot.x+.027*(b-16.1);
    float glade=(1.65*spread(side-10.08,.316)+.727*spread(side-10.77,.123)
        +.31*spread(side-8.8,.74))*spread(b-16.1,2.97);
    float drift=foot.x-.375*(b-25.);
    float low=(1.69*spread(drift-9.27,.62)+.77*spread(drift-10.61,.22)
        +.39*spread(drift-7.17,.38))*spread(b-25.,3.45);
    float left=foot.x-.155*(b-29.);
    float split=(1.06*spread(left+4.9,.895)+.92*spread(left+2.24,.33)
        +.31*spread(left+7.35,.41))*spread(b-29.,7.62);
    float lower=foot.x+.141*(b-16.);
    float gold=(1.873*spread(lower-11.93,.167)+.76*spread(lower-12.33,.078)
        +.51*spread(lower-11.42,.412))*spread(b-16.,2.4);
    float lintel=foot.x-.065*(b-12.);
    float shine=(1.34*spread(lintel-9.93,.392)+.48*spread(lintel-9.1,.122))*spread(b-12.,3.78);
    float field=foot.x-.417*(b-25.);
    float sunbeam=(1.74*spread(field-9.62,.38)+.716*spread(field-10.6,.133))*spread(b-25.,3.73);
    return .54*west+.41*gap+.41*spring+.86*east+.29*high+.23*mid+.715*crown+
        .83*fork+.52*glade+.51*low+split+gold+.75*shine+sunbeam;
}

uniform float breeze;
// Penumbra detail in the plane perpendicular to the directional light.
// Scale in metres so neighbouring trunk, roof and flowers share the pattern.
float light_seed(vec2 k){
    vec3 sample_point=fract(k.xyx*vec3(.1031,.11369,.13787));
    sample_point+=dot(sample_point,sample_point.yzx+19.19);
    return fract((sample_point.x+sample_point.y)*sample_point.z);
}
float soft_patch(vec2 uv){
    vec2 f=fract(uv);
    f=f*f*(3.-2.*f);
    vec2 k=floor(uv);
    return mix(mix(light_seed(k),light_seed(k+vec2(1.,0.)),f.x),
        mix(light_seed(k+vec2(0.,1.)),light_seed(k+1.),f.x),f.y);
}
vec2 leaf_lace(vec3 sun_coord){
    vec2 q=(sun_coord.xy-.5)*atlas_span;
    q+=.061*vec2(sin(breeze*1.47+q.y*.58),cos(breeze+q.x*.35));
    vec2 warp=vec2(soft_patch(q*.91),soft_patch(q*.76+3.1))-.5;
    vec2 st=q+.32*warp;
    float clump=soft_patch(st*.76+.712);
    float bough=soft_patch(st*3.57+.58);
    float fringe=soft_patch(st*8.4+.23*warp);
    float leaf=.39*clump+.43*bough+.18*fringe;
    return vec2(smoothstep(.394,.665,leaf),smoothstep(.608,.785,leaf));
}
float shaft_light(vec3 point){
    vec3 map=project_sun(point);
    float clear=visibility(map,1.92);
    float pool=leaf_lace(map).x;
    float glow=clamp(openings(point),0.,1.6);
    float facing=smoothstep(.12,.96,clear);
    return clamp((.074+.84*pool)*(.28+.64*glow+.19*facing)*sqrt(clear),0.,1.);
}

void fragment() {
	vec3 grain = texture(rind,UV).rgb;
	vec3 detail = texture(rind,UV*vec2(2.4,3.2)).rgb;
	vec3 facets=texture(rind,UV*vec2(8.8,11.4)).rgb;
	vec2 age = UV2;
	if(fused || UV2.y>.32){
		vec3 w=pow(abs(normalize(n)),vec3(4.));
		w/=dot(w,vec3(1.));
		vec3 q=p;
		q.x-=smoothstep(.2,13.,p.y)*9.7;
		q.xz+=.14*sin(q.y*.79+p.zx*.56)+.06*sin(p.xz*2.7+p.y);
		vec3 knot=rind_at(p*.085,w);
		q+=.13*(knot-.5);
		float projected=fused ? 1. : afternoon;
		grain=mix(grain,rind_at(q*vec3(.31,.135,.32),w),projected);
		detail=mix(detail,rind_at(q*vec3(.95,.45,1.1)+grain.g*.035,w),projected);
		facets=mix(facets,rind_at(q*vec3(3.8,2.1,3.8),w),projected);
		if(fused) age=vec2(.045+.39*knot.r+.51*UV.x,1.);
		// Lighter lip and darker valley track the sculpt, even as bark turns.
		if(fused) grain.r+=.28*(UV.x-.45);
		// Screen derivatives of physical height, projected into the tangent plane.
		float bump=.079*grain.r+.036*detail.r+.008*facets.r;
		vec3 dx=dFdx(VERTEX), dy=dFdy(VERTEX);
		vec3 a=cross(dy,NORMAL), b=cross(NORMAL,dx);
		float det=dot(dx,a);
		vec3 slope=dFdx(bump)*a+dFdy(bump)*b;
		NORMAL=normalize(NORMAL-sign(det)*slope*projected/max(.0000001,abs(det))*(1.-smoothstep(12.,52.,length(VERTEX))));
	}
	float streak = grain.r*.55 + detail.r*.30 + age.x*.46 + facets.r*.15;
	vec3 bark = mix(vec3(.023,.016,.040),vec3(.121,.057,.061),smoothstep(.36,.85,streak));
	bark = mix(bark,vec3(.26,.137,.103),smoothstep(.80,1.16,streak)*.75);
	float scar = smoothstep(.79,.92,grain.b)*smoothstep(.49,.74,grain.g);
	bark += vec3(.145,.103,.074)*scar;
	float moss =  .35*grain.g+.21*detail.g+.40*n.y+.235*(1.0-smoothstep(.85,4.,p.y));
	if(fused) moss=.65*UV.y+.28*facets.g+.27*detail.g+.09*n.y;
	vec3 green = mix(vec3(.038,.046,.017),vec3(.173,.223,.063), smoothstep(.26,.82,detail.g));
	bark = mix(bark,green,smoothstep(.72,.85,moss)*smoothstep(.22,.44,age.y));
	float lichen = smoothstep(.63,.81,facets.g)*smoothstep(.55,.76,detail.g);
	bark = mix(bark,vec3(.31,.27,.263), .36*lichen);
	float rim = pow(clamp(1.-dot(NORMAL,VIEW),0.,1.),1.88)*smoothstep(.02,.87,dot(n,sun));
	// Sunset glow grazes the weathered ridges even in the canopy's shadow.
	vec3 edge = mix(vec3(1.12,.415,.23),vec3(.62,.181,.17),night);
	EMISSION = edge*rim*smoothstep(.32,1.02,streak) + vec3(.009,.005,.016)*(1.-.43*night);
	float grazing=pow(clamp(1.-dot(NORMAL,VIEW),0.,1.),1.55);
	vec3 flash_dir=normalize(vec3(star_cast.x*1.42,.53,-.66));
	float ridges=smoothstep(.42,.87,streak)*smoothstep(-.05,.91,dot(n,flash_dir));
	EMISSION+=vec3(.071,.31,.51)*star_cast.y*ridges*(.09+grazing)*(fused ? .91 : .38);
	if(fused){
		float crevice=smoothstep(.14,.66,UV.x);
		bark*=.46+.82*crevice;
		float reflected=.035+.081*max(.0,n.y);
		EMISSION+=vec3(.98,.58,.63)*reflected*(.23+.49*crevice)*(.97-.67*night)*smoothstep(.18,.83,grain.g);
	}
	ALBEDO = bark*mix(.65,1.0,smoothstep(.021,.31,age.y));
	ALBEDO *= .69+.59*facets.g;
	if(cinema){
		float knots=smoothstep(.19,.8,grain.r+.37*(facets.b-.5));
		float upper=smoothstep(-.22,.65,n.y);
		ALBEDO*=mix(vec3(.66,.69,.8),vec3(1.19,1.12,.98),knots);
		EMISSION*=.75+.16*knots;
		EMISSION+=vec3(.046,.017,.014)*upper*(.24+.76*knots)*(1.-.82*night);
	}
	vec3 old_a=ALBEDO, old_e=EMISSION;
	// Warm grazing light only on sun-facing raised fibres.
	float facet=smoothstep(-.08,.78,dot(normalize(n),sun));
	float skyward=smoothstep(.13,.86,normalize(n).y);
	float open_sky=sin(p.x*.52+.49*p.z)*sin(p.y*.87+.34*p.x);
	float relief=smoothstep(.41,.89,streak+.19*UV.x);
	float glint=(.56+.44*sin(p.x*.82+p.y*.63+p.z*.86))*relief;
	// Thin branch junctions meet the heartwood at steep angles. Only long
	// ridges should catch strong grazing light, never the branch end caps.
	float stem=fused ? 1. : .26;
	float broken=.65+.35*smoothstep(.23,.87,grain.r+.27*(detail.r-.5));
	EMISSION*=vec3(.87,.9,1.22)*(.39+.61*stem);
	EMISSION+=vec3(1.42,.476,.157)*facet*(.14+.86*glint)*(.56+2.62*grazing)*(fused ? 1.52 : .26)*broken;
	EMISSION+=vec3(.014,.017,.043)*relief*(1.-facet);
	EMISSION+=vec3(.34,.117,.037)*(skyward+.58*facet)*relief*(.53+.42*open_sky)*stem;
	if(!fused){
		float join=smoothstep(.15,.62,age.y)*smoothstep(.25,.84,-normalize(n).x);
		EMISSION=mix(EMISSION,vec3(.034,.014,.027),join*.87);
		ALBEDO*=.78-.43*join;
	}
	// Diffuse warm patches reflected from the sunlit sprays onto the wood.
	float dappling=sin(p.x*.83-p.y*.49+p.z*.61)+sin(p.x*.47+p.y*.91-p.z*.76)+.58*open_sky;
	float aperture=smoothstep(-.32,1.66,dappling+.34*grain.g);
	float side=1.-smoothstep(2.,24.,p.x+.37*p.z);
	float leaf_light=smoothstep(-.64,.78,dot(normalize(n),sun));
	EMISSION+=vec3(.53,.148,.067)*aperture*side*(.12+.88*leaf_light)*(.41+.59*relief);
	EMISSION+=vec3(1.06,.365,.045)*facet*side*relief*stem*(.13+.87*grazing);
	EMISSION+=vec3(.036,.017,.043)*relief;
	ROUGHNESS = 1.;
    if(afternoon>.001){
        vec3 early_albedo=ALBEDO, early_emission=EMISSION;
        ALBEDO=old_a;
        EMISSION=old_e;
// Continuous wood colour across thick scaffold and fused heartwood.
    vec3 N=normalize(n);
    vec3 point=p+swing(p);
    vec3 m=project_sun(point+sun*.22);
    float clear=visibility(m,1.62);
    vec2 lace=leaf_lace(m);
    float patches=.21+.53*lace.x+.26*lace.y;
    float reach=smoothstep(-.27,.85,dot(N,sun));
    float top=smoothstep(-.26,.85,N.y);
    float closeup=1.-smoothstep(14.,61.,length(VERTEX));
    float trunk=fused ? 1. : smoothstep(.15,.62,age.y);
    float ridge=smoothstep(.26,.84,.58*grain.r+.25*facets.r+.17*detail.r);
    float well=smoothstep(.29,.72,detail.r+.21*(grain.r-.5));
    float fibre=mix(.78,1.14,well)*(.85+.26*ridge);
    float grain_light=.24+.76*ridge;
    float glint=(.22+.78*patches)*(.17+.83*clear)*(.48+.52*reach);
    float edge_light=pow(clamp(1.-abs(dot(NORMAL,VIEW)),0.,1.),2.);
    float rim_light=smoothstep(.01,.72,dot(N,sun))*(.18+.82*edge_light);
    float fold=smoothstep(.09,.86,streak);
    vec3 old_bark=mix(vec3(.037,.013,.023),vec3(.208,.082,.046),fold);
    ALBEDO=mix(ALBEDO,old_bark,.26*trunk)*fibre;
    EMISSION*=.255;
    vec3 sky_bounce=mix(vec3(.017,.011,.031),vec3(.066,.053,.104),top);
    vec3 pink_bounce=vec3(.089,.031,.048)*(.11+.76*fold)*(.43+.57*top);
    EMISSION+=(sky_bounce+pink_bounce)*fibre*(.48+.386*trunk);
    // Warm reflected light from gaps in the surrounding sprays. Use broad
    // clusters plus fine penumbra in sun space to break the highlight.
    vec2 uv=(m.xy-.5)*atlas_span;
    float opening=soft_patch(uv*.69+.32*soft_patch(uv*1.38));
    float flecks=smoothstep(.43,.85,.68*opening+.32*lace.x);
    float bevel=.18+.82*smoothstep(.25,.88,fold+.17*edge_light);
    float dabs=flecks*(.15+.85*bevel)*(.18+.82*top)*(.28+.72*trunk);
    EMISSION+=vec3(.79,.327,.108)*dabs*(.34+.66*ridge)*(.49+.51*clear);
    EMISSION+=vec3(.22,.09,.047)*bevel*edge_light*(.29+.71*patches);
    EMISSION+=vec3(.93,.43,.157)*glint*grain_light*(.28+.72*reach+.52*edge_light);
    EMISSION+=vec3(1.24,.55,.204)*rim_light*(.077+.82*clear)*(.26+.74*patches)*(.28+ridge)*(.62+.38*trunk);
    EMISSION*=mix(1.,.88+.17*well,closeup);
    ROUGHNESS=.94;

        ALBEDO=mix(early_albedo,ALBEDO,afternoon);
        EMISSION=mix(early_emission,EMISSION,afternoon);
    }
    EMISSION*=1.-.126*(1.-visibility(project_sun(p+sun*.26),1.62));
    EMISSION*=mix(vec3(1.),vec3(.14,.136,.31),dusk);
    ALBEDO*=mix(vec3(1.),vec3(.34,.25,.41),shore);
    EMISSION*=mix(vec3(1.),vec3(.202,.162,.317),shore);
    EMISSION+=vec3(.005,.007,.021)*dusk*shore;
    if(festival_weight>.001){
        float grain_high=smoothstep(.43,.89,streak);
        float edge_sky=smoothstep(-.20,.81,normalize(n).y);
        vec3 starlit=old_e+vec3(.017,.022,.048)*grain_high*(.31+edge_sky);
        starlit+=vec3(.047,.089,.141)*star_cast.y*ridges*(.32+.68*grain_high);
        EMISSION=mix(EMISSION,starlit,festival_weight);
        ALBEDO=mix(ALBEDO,old_a,festival_weight);
    }
}
