// kind: 0 descending, 1 long wind lane, 2 ground-lifted, 3 floating, 4 near field, 5 broad drift, 6 footfall, 7 rain from a low bough.
instance uniform int kind = 0;
instance uniform vec4 span = vec4(1.,0.,0.,0.);
instance uniform vec2 curl = vec2(0.);
uniform vec4 weather; // time in seconds, integrated wind, night, gust
uniform vec3 sun;
uniform float fall_clock;
uniform vec3 star_cast;
uniform bool cinema_water=false;
uniform sampler2D heights : filter_linear, repeat_disable;
varying vec3 tint;
#ifdef CONTACT
varying float contact;
#endif
#ifdef SILK
varying float wet;
varying float pigment;
#endif

vec2 roll(vec2 a,float angle) {
	float c = cos(angle), s = sin(angle);
	return vec2(c*a.x-s*a.y,s*a.x+c*a.y);
}
float floor_y(vec2 p) {
	return textureLod(heights,(p+209.)/418.,0.).r;
}
float fade_cycle(float u) {
	return smoothstep(0.,.075,u)*(1.-smoothstep(.88,1.,u));
}

void vertex() {
	float t = weather.x;
	float wind = weather.y;
	float g = weather.w;
	float night = weather.z;
	vec3 base = MODEL_MATRIX[3].xyz;
	vec3 p = base;
	vec4 seed = INSTANCE_CUSTOM;
	float phase = TAU*seed.y;
	float spin = .60*t*(1.6+seed.z*2.1)+phase;
	// A brief lift at the top of some strokes breaks the steady descent.
	float drift = .5+.5*sin(.86*t+phase+sin(.33*t+seed.x*TAU));
	float hold = drift*drift*(.24+.57*seed.x);
	float wave = sin(spin*.67);
	float air = sin(spin);
	float flutter = cos(spin*1.26+seed.x*TAU);
	float q = seed.y*seed.y;
	float size = .047+.066*q;
	float projection = .00175;
	float density = 1.-smoothstep(.285+.64*g,.46+.64*g,seed.w);
	float alignment = sin(phase+t*.33);
	float angle = .7+1.9*wave;
	float tilt = spin*.58;
	float emission = .94;
	if (kind==0) {
		// Thin translucent flakes lose height as they repeatedly feather and stall.
		float u = fract(seed.x+fall_clock*(.022+.013*seed.z));
		float draft = wind*.37+phase+base.x*.069;
		p.y = mix(base.y,-2.5,u)+.16*air+.41*sin(draft)+hold;
		p.x += u*(7.+7.*seed.y)+.78*wave+.22*air+sin(draft*.61)*1.47;
		p.z += 1.6*sin(draft*.85)+.61*flutter+u*3.7;
		float h = max(-7.48,floor_y(p.xz));
		density = mix(.65,1.,g)*(.32+.68*density)*smoothstep(.0,.074,u)*smoothstep(.0,.36,p.y-h)*(1.-smoothstep(.95,1.,u));
		emission = .78+.21*air;
		projection = .00138;
	} else if (kind==1) {
		// Particles are advected along the path itself. Cross-currents split
		// each lane into unequal filaments; there is no moving textured ribbon.
		float speed = 2.97+2.15*seed.z;
		float u = fract(seed.x+wind*speed/span.x);
		float arch = sin(u*PI);
		float bend = sin(u*TAU+curl.y+.15*wind);
		float w = p.x*.065+u*span.x*.117-wind*.19+curl.y;
		float eddy = sin(w);
		float surge = cos(w*.56+1.2);
		float lane = floor(seed.z*3.0)-1.;
		float eddies = sin(.71*w+.19*wind+lane*2.52);
		p += u*span.xyz;
		p.y += arch*(.85*g*sin(w*1.23+lane+wind*.23)+span.w+1.15*bend+1.17*eddies)+1.15*eddy+.19*wave+.085*air;
		p.z += curl.x*arch+2.45*surge+.46*flutter+1.25*lane;
		p.x += .31*wave+.08*flutter;
		// Alternating bright lines where the moving sheet folds.
		alignment = clamp((span.y+span.w*PI*cos(u*PI))/span.x+.15*cos(w)+.07*cos(.71*w+.19*wind+lane*2.52),-.88,.88);
		angle = -1.57+alignment+wave*.27+flutter*.24;
		tilt = spin*.44;
		density *= fade_cycle(u)*(.58+.42*smoothstep(-.53,.77,sin(.33*w+lane*1.3+.17*wind)));
		emission = .83+.36*surge*surge+.18*g;
		projection = .00205;
		density *= smoothstep(.02,.55,p.y-max(-7.49,floor_y(p.xz)));
		if(abs(base.z)>60.) projection=.00136;
		if (span.x<50.) { size *= 1.18; density *= smoothstep(.0,.44,p.y-floor_y(p.xz))*(.17+.83*g); }
	} else if (kind==2) {
		float u = fract(seed.x+wind*(.103+.055*seed.z));
		float lift = sin(PI*u);
		p.x += (9.+6.*seed.y)*u+.26*wave;
		p.z += .75*flutter+.78*sin(u*TAU+phase);
		float floor_level = floor_y(p.xz);
		p.y = floor_level+.04+lift*(.28+q*(.52+2.16*g)+.22*air);
		density *= fade_cycle(u)*smoothstep(-7.5,-7.1,floor_level);
		angle = -1.45+.69*flutter+.31*wave;
		emission = .85+.4*g;
		projection = .00135;
	} else if (kind==3) {
		float u = fract(seed.x+.72*t*(.081+seed.y*.05));
		// Negative alpha marks one falling petal in each raft. Its touchdown
		// point is exactly the origin and phase .24 used by the ripple shader.
		float life = seed.w<0. ? u-.24 : u;
		float fall = max(-life,0.)/.24;
		p.x += .94*life-.58*fall+.08*wave*fall;
		p.z += .27*flutter*life+.23*wave*fall;
		p.y += fall*(1.75+.26*wave)+.004*flutter;
		if(cinema_water)p.y-=max(.0,base.y+7.49)*smoothstep(.0,.05,life);
		density = fade_cycle(u)*smoothstep(.0,.06,-7.49-floor_y(p.xz));
		angle = phase+.37*wave;
		tilt = 2.04*air*smoothstep(0.,.3,fall);
		emission = .82;
		size *= 1.34;
		projection = .00134;
	} else if (kind==5) {
		float u=fract(seed.x+fall_clock*(.011+.014*seed.z));
		float envelope=smoothstep(.0,.22,base.y);
		p.x=mod(base.x+wind*(1.25+seed.z)+1.43*wave+204.,408.)-204.;
		p.z+=3.7*sin(p.x*.046+phase+wind*.1)+.36*flutter;
		float level=max(-7.49,floor_y(p.xz));
		float height=3.+pow(base.y,2.)*36.+3.*g;
		p.y=level+.15+height*(1.-u)+.33*air+envelope*1.6*sin(phase+wind*.23);
		density=fade_cycle(u)*(.42+.58*density)*smoothstep(.0,.7,p.y-level);
		projection=.00145;
		emission=.91+.28*wave;
	} else if(kind==7) {
		float small=1.-step(10.,base.y);
		float u=fract(seed.x+fall_clock*(.78+.48*seed.z)/(base.y+1.));
		p.x+=u*(5.9-3.3*small)+.63*wave+.29*sin(wind*.67+phase+base.z*.32);
		p.z+=.45*flutter+.17*air+.74*sin(wind*.33+phase);
		p.y=mix(base.y,-.62,u)+.16*air+.09*wave+.56*hold;
		float height=p.y-floor_y(p.xz);
		density=(.48+.52*density)*fade_cycle(u)*smoothstep(.01,.27,height);
		size*=mix(1.02,.68,small);
		projection=.00035;
		emission=.89+.25*air;
	} else if(kind==6) {
		float u=clamp((t-seed.x)/(.97+seed.z*.62),0.,1.);
		float rise=sin((1.-pow(1.-u,2.))*PI);
		p.xz+=vec2(cos(seed.w),sin(seed.w))*(1.-pow(1.-u,5.))*(1.29+1.81*seed.y);
		p.x+=u*(.64+g)+.14*wave*rise;
		p.y=floor_y(p.xz)+.04+rise*(.35+.61*seed.z+.14*air);
		density=fade_cycle(u);
		projection=0.;
	} else {
		// Lagrangian detail volume. Fixed world phase while the observer moves.
		vec3 pos = base*24.+vec3(wind*(.97+.65*seed.z)+.48*wave,-fall_clock*(.41+seed.z*.22)+.15*air+.66*hold,.36*flutter+.35*wind);
		vec3 d = mod(pos-CAMERA_POSITION_WORLD+12.,24.)-12.;
		p = CAMERA_POSITION_WORLD+d;
		float r = length(d);
		density *= smoothstep(1.12,2.26,r)*(1.-smoothstep(8.2,11.98,r));
		projection = 0.;
		size *= .81;
	}
	if(kind==4) density*=smoothstep(-7.5,-7.28,p.y);
	float dist = length(CAMERA_POSITION_WORLD-p);
	// Thin the middle distance without suppressing distant silhouettes.
	if(kind==1 || kind==2 || kind==5) {
		float far_field=smoothstep(13.,62.,dist);
		float keep=mix(.54,.99,far_field);
		density*=1.-smoothstep(keep-.055,keep+.055,fract(seed.x*27.31+seed.w*8.57));
	}
	if(kind!=3 && kind!=6){
		float keep=1.-star_cast.z*mix(.17,.81,smoothstep(7.,48.,dist));
		density*=1.-smoothstep(keep-.05,keep,fract(seed.x*83.9+seed.z))*star_cast.z;
	}
	// Small angular size floor stops distant petals flickering into pixels.
	size += projection*min(155.,dist)*(.67+.76*q);
	size *= density*smoothstep(.39,1.35,dist);
	vec3 v = VERTEX;
	v.y *= 1.+.14*flutter;
	if (kind==1) v.y *= 1.24+.23*g;
	v.z += .042*air*abs(v.y);
#ifdef SILK
	v.x*=.85+.28*seed.z;
	v.z+=v.x*(.34*(seed.z-.5)+.13*flutter)+.041*wave*v.y;
	v.y+=v.x*(.17*seed.x-.08);
#endif
	v.xz = roll(v.xz,tilt);
	v.xy = roll(v.xy,angle);
	float settle = kind==3 ? 1.-smoothstep(.0,.49,p.y-base.y) : 0.;
	v.yz = roll(v.yz,mix(.4*flutter+.26*alignment+.12,PI*.5,settle));
	v.y *= 1.-.76*settle;
#ifdef SILK
	wet=settle;
	pigment=seed.z;
	// The sun, sky and back light all use the same rotating surface normal.
	vec3 leaf=normalize(vec3(-1.82*VERTEX.x-.34*(seed.z-.5),-.28*VERTEX.y,1.));
	leaf.xz=roll(leaf.xz,tilt);
	leaf.xy=roll(leaf.xy,angle);
	leaf.yz=roll(leaf.yz,mix(.4*flutter+.26*alignment+.12,PI*.5,settle));
	leaf.xz*=1.-.73*settle;
	NORMAL=normalize(leaf);
#endif
	VERTEX = p-base+v*size;
#ifdef CONTACT
	contact=settle*settle;
	VERTEX.xz=(p-base).xz+v.xz*size*.606;
	VERTEX.y=-7.498-base.y;
#endif
	vec3 view_dir = normalize(CAMERA_POSITION_WORLD-p+vec3(.00001));
	float transmitted = max(0.,dot(-view_dir,sun));
	float glint = pow(transmitted,5.)*.45;
	float flash = .5+.5*cos(tilt+sun.x+phase);
	vec3 rose = mix(vec3(1.,.056,.243),vec3(1.,.405,.572),seed.z);
	vec3 day = rose*(.89+flash*.75+glint)+vec3(.34,.124,.091)*(flash+glint);
	vec3 moon = mix(vec3(.58,.095,.52),vec3(.83,.372,.773),seed.z)*(.67+flash*.88);
	tint = mix(day,moon,night)*emission;
	tint+=star_cast.y*mix(vec3(.23,.75,1.29),vec3(1.21,.47,.61),smoothstep(.54,.98,seed.z))*(.27+.82*flash);
}
