shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform float mirror_weight=1.;
uniform bool cinema = false;
uniform sampler2D reflection_map:filter_linear,repeat_disable;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
uniform sampler2D heights:filter_linear,repeat_disable;
uniform float clock;
uniform vec3 sun;
uniform vec3 reflection_color;
uniform float night;
uniform float warm;
uniform bool hero;
uniform bool economy;
uniform float gust;
uniform float evening;
uniform float shore_view;
uniform float age;
uniform float turn;
uniform float height;
uniform vec2 centre;
uniform vec2 impact;
uniform float size_factor;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 p=wp.xz;
	vec3 eye=normalize(CAMERA_POSITION_WORLD-wp);
	float dist=length(CAMERA_POSITION_WORLD-wp);
	vec2 screen=vec2(SCREEN_UV.x,1.-SCREEN_UV.y);
	float t=clock*.057;
	vec3 a=texture(grain,p*vec2(.036,.07)+vec2(t*.33,-t)).rgb-.5;
	vec3 b=texture(grain,p*vec2(.13,.27)+a.bg*.052+vec2(-t*.5,t*.76)).rgb-.5;
	vec2 w=a.rg*.57+b.gr*.37;
	float attenuation=1.-smoothstep(.42,2.6,length(fwidth(p))*14.);
	float stripes=attenuation*sin(14.*p.y+2.*p.x+12.*a.b+clock*2.3);
	w*=.85+.23*gust;
	w.y+=.073*stripes*(1.-smoothstep(16.,96.,dist));
	float fresnel=pow(1.-abs(eye.y),4.);
	vec2 bend=w*vec2(.004,.0145)*(1.86-.88*smoothstep(10.,67.,dist));
	if(cinema){
		// Long, shallow ripples with a shorter capillary wave crossing them.
		float fine=sin(p.y*33.7+p.x*3.16+clock*2.8+12.*b.g+4.*a.b);
		bend*=vec2(.89,.67);
		bend.y+=fine*.00027*(1.-smoothstep(7.,38.,dist));
	}
	// A thin radial wave packet bends the actual reflected view. Rotate the
	// surface gradient into the camera frame so it holds during a strafe.
	float pixel=min(.03,length(fwidth(p)));
	float slope=0.;
	vec2 radial=vec2(0.);
	if(hero && age>0. && age<1.73 && distance(p,impact)<.86){
    vec2 delta=p-mix(impact,vec2(13.031,-163.18),.51*smoothstep(.0,.16,age));
    float radius=length(delta);
    float time=max(0.,age);
    radial=delta/max(.0003,radius);
    float wavefront=.018+.57*time/(1.+.42*time);
    float phase=radius-wavefront+.0038*sin(21.*delta.x+1.1*clock)*sin(31.*delta.y-.6*clock);
    float width=.006+.009*time+pixel*.42;
    float wave=phase/width;
    float trail=(phase+.058+.026*time)/(width*1.25);
    float envelope=smoothstep(0.,.085,age)*exp(-1.88*time)*(1.-smoothstep(1.08,1.72,time));
    slope=(wave*exp(-.58*wave*wave)+.49*trail*exp(-.63*trail*trail)*smoothstep(.08,.24,time))*envelope;

	}
	float near_mix=smoothstep(.055,.394,abs(eye.y));
	float close=(1.-smoothstep(2.9,6.3,dist))*near_mix;
	float foreshore=1.-smoothstep(.022,.142,abs(eye.y));
	vec2 axis=(mat3(VIEW_MATRIX)*vec3(radial.x,0.,radial.y)).xy;
	vec2 uv_m=screen+bend*mix(mix(vec2(.59,.43),vec2(.87,.63),near_mix),vec2(1.14,1.29),close);
	uv_m+=slope*axis*vec2(.019,-.069);
	uv_m=clamp(uv_m,vec2(.001),vec2(.999));
	vec3 reflected=texture(reflection_map,uv_m).rgb;
	if(!economy && mirror_weight>.01){
		vec2 spread=vec2(0.,.00040+.00043*near_mix);
		reflected=.64*reflected+.18*(texture(reflection_map,uv_m+spread).rgb+texture(reflection_map,uv_m-spread).rgb);
	}
	float value=dot(reflected,vec3(.2126,.7152,.0722));
	vec3 mirror=max(vec3(.0),mix(vec3(value),reflected,1.045+.068*close)-mix(.011,.001,night));
	mirror*=mix(vec3(.939,.966,1.04),vec3(.691,.706,.936),near_mix);
	mirror=mix(reflection_color*(.84+.11*a.r+.07*b.g),mirror,mirror_weight);
	// The hour palette of the film, interpolated without exposure cuts.
	vec3 shallow=mix(vec3(.047,.214,.513),vec3(.129,.056,.18),warm);
	vec3 deep_water=mix(vec3(.018,.244,.546),vec3(.019,.142,.321),warm);
	shallow=mix(shallow,vec3(.011,.029,.092),night);
	deep_water=mix(deep_water,vec3(.006,.023,.122),night);
	vec3 water=mix(shallow,deep_water,near_mix)*(.974+.21*a.g+.13*b.g);
	water=mix(water,vec3(.147,.067,.207),evening*close*.76);
	float reflectivity=.704+.146*fresnel-.14*near_mix+.058*night;
	vec3 col=mix(water,mirror,reflectivity);
	col*=mix(vec3(1.),vec3(.9,.878,.99),shore_view*(1.-night));
	col+=vec3(.011,.023,.049)*night*near_mix;
	vec2 sight=normalize(-eye.xz+vec2(.00001));
	float lane=pow(max(.0,dot(sight,normalize(sun.xz+vec2(.0001)))),51.);
	float sunset_path=pow(max(.0,dot(sight,normalize(vec2(-.51,.94)))),51.);
	lane=mix(lane*smoothstep(.105,.28,sun.y),sunset_path,evening);
	float line=b.g+.171*stripes+.084*sin(49.*p.y+2.3*p.x+9.*b.r+clock*2.5)*attenuation;
	float glints=smoothstep(.363,.561,line)*smoothstep(.018,.21,a.g+.088*stripes);
	vec3 tint=mix(mix(vec3(.55,.86,1.23),vec3(2.38,1.086,.295),warm),vec3(.174,.406,.848),night);
	float sheen=lane*(.7+.3*sin(3.*p.x+2.*a.b))*(1.-.87*foreshore);
	float lightpath=smoothstep(.02,.34,-eye.x+.13*a.b)*evening;
	col+=tint*mix(sheen,lightpath,close)*(.048+glints*1.37+.13*max(0.,line));
	col+=vec3(.74,.65,.84)*glints*.25*near_mix*(1.-.84*night);
	float depth=max(.0,-7.5-texture(heights,(p+209.)/418.).r);
	float shoal=1.-smoothstep(.04,1.61,depth);
	vec3 edge_mix=mix(vec3(.04,.31,.33),shallow*.72,.46+.54*max(warm,night));
	col=mix(col,edge_mix,shoal*(.46-.25*fresnel));
	float caustic=pow(max(.0,1.-abs(b.r+a.g+.24*w.y)*5.),4.);
	col+=tint*shoal*(.082*caustic+.038*max(.0,stripes))*attenuation;
	if(hero && distance(p,centre)<1.){
		float face=dot(radial,vec2(-.79,.615));
		float flash=slope*(.31+.56*face+.28*stripes+.11*sin(37.*p.x+1.42*clock));
		col*=1.-.68*max(-flash,0.);
		col+=mix(vec3(1.38,.78,.473),vec3(.24,.43,1.),night)*max(.0,flash);
		col+=vec3(.12,.204,.4)*max(.0,-slope)*(.6-.39*face);
    // A dimple under the cupped blade, oriented in its local coordinates.
    vec2 local=p-centre;
    vec2 uv=vec2(dot(local,vec2(cos(turn),-sin(turn))),-dot(local,vec2(sin(turn),cos(turn))))/(.163*max(.002,size_factor));
    uv.x*=1.-.54*uv.y;
    float d=length(uv*vec2(3.12,2.));
    float footprint=1.-smoothstep(.50,1.18,d);
    float contact=size_factor*smoothstep(-.003,.128,age);
    float catch_light=exp(-abs(d-1.025)*31.)*smoothstep(-.2,.49,uv.x+uv.y);
    col*=1.-footprint*(.46*contact+.162*size_factor*exp(-height*9.));
    col+=vec3(1.43,.92,.504)*catch_light*contact*.32;

	}
	ALBEDO=col;
}
