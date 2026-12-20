// kind: 0 descending, 1 long wind lane, 2 ground-lifted, 3 floating, 4 near field, 5 broad drift, 6 footfall, 7 rain from a low bough.
instance uniform int kind = 0;
instance uniform vec4 span = vec4(1.,0.,0.,0.);
instance uniform vec2 curl = vec2(0.);
uniform vec4 weather; // time in seconds, integrated wind, night, gust
uniform vec3 sun;
uniform float fall_clock;
uniform vec3 star_cast;
uniform vec3 sky_fill;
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
    float fall_clock_local=fall_clock;
	float g = weather.w;
	float night = weather.z;
	vec3 base = MODEL_MATRIX[3].xyz;
	vec3 p = base;
	vec4 seed = INSTANCE_CUSTOM;
	float phase = TAU*seed.y;

	float floatiness=1.-smoothstep(.17,.91,seed.z);

	vec4 trait=flight_traits(seed);
	float turn_rate=mix(.632,.827,seed.x)+.17*trait.y-.106*trait.z;
	if(kind!=3 && kind!=6){
		fall_clock_local*=.816+.087*trait.y-.158*trait.z;
		wind*=kind==4?1.:(.892+.078*trait.x);
	}
	float spin=.60*t*(1.6+seed.z*2.1)*((kind==3 || kind==6)?1.:turn_rate)+phase;
	spin+=((kind==3 || kind==6)?0.:.22*sin(.97*t+phase)-.22*sin(phase));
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
		float u = fract(seed.x+fall_clock_local*(.022+.013*seed.z));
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
		float speed=(2.97+2.15*seed.z)*mix(.74,.94,seed.x);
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
		vec2 anchor=p.xz;
        float pulse=passing_wind(anchor,t);
        float sail=carried(anchor,t);
        float pattern=.5+.5*sin(w*.72+lane*2.83+.58*cos(w*1.17+curl.y));
        float reserve=fract(seed.w*19.37+seed.y*7.73);
        float keep=.635+.19*(pattern-.5)+pulse*.122;
        density*=smoothstep(reserve-.08,reserve+.08,keep);
        p.x+=.32*wave+.092*flutter+.269*sin(.79*t+phase)+sail*.86;
        p.y+=pulse*(.21+.42*q)+.226*hold;
        p.z+=.24*sin(1.02*t+phase)+sail*.19;

		// Alternating bright lines where the moving sheet folds.
		alignment = clamp((span.y+span.w*PI*cos(u*PI))/span.x+.15*cos(w)+.07*cos(.71*w+.19*wind+lane*2.52),-.88,.88);
		angle = -1.57+alignment+wave*.27+flutter*.24;
		tilt = spin*.44;
		density *= fade_cycle(u)*(.58+.42*smoothstep(-.53,.77,sin(.33*w+lane*1.3+.17*wind)));
		emission = .83+.36*surge*surge+.18*g;
		projection = .00205;
		float lake_pass=smoothstep(54.,117.,-CAMERA_POSITION_WORLD.z);
		float arc=p.x-4.1*wind+.19*p.z+2.4*sin(.13*p.z+.3*curl.y);
		float shoulder=smoothstep(.14,.95,.5+.5*sin(.162*arc+.63*sin(.087*arc+curl.y)));
		float sweep=arch*shoulder*(.62+.38*sin(lane*2.04+.225*arc))*lake_pass;
		p.y+=sweep*(.71+.46*seed.y);
		p.z+=.48*sweep*lane;
		angle+=.14*sweep*cos(.162*arc);
		density*=mix(1.,.77+.325*shoulder,lake_pass);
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
		// Phase .24 is also the origin used by ripple.gdshader.
		p.y=-7.4972+fall*(1.62+.136*wave)+.00031*flutter;
		p.x+=.034*life*sin(phase+t*.71);
		p.z+=.021*life*cos(phase+t*.49);
		density = fade_cycle(u)*smoothstep(.0,.06,-7.49-floor_y(p.xz));
		angle = phase+.37*wave;
		tilt = 2.04*air*smoothstep(0.,.3,fall);
		emission = .82;
		float pocket=length((p.xz-vec2(13.031,-163.18))*vec2(.91,1.));
		density*=smoothstep(.25,.43,pocket);
		size *= 1.31;
		projection = .00134;
	} else if (kind==5) {
		float u=fract(seed.x+fall_clock_local*(.011+.014*seed.z));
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
		float u=fract(seed.x+fall_clock_local*(.78+.48*seed.z)/(base.y+1.));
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
		vec2 transport=base.xz*24.+vec2(wind*(.97+.65*seed.z)*(.548+.096*trait.x),.237*wind);
        vec2 anchor=CAMERA_POSITION_WORLD.xz+mod(transport-CAMERA_POSITION_WORLD.xz+12.,24.)-12.;
        float pulse=passing_wind(anchor,t);
        float sail=carried(anchor,t);
        float spread_wing=.5+.5*cos(spin*1.16);
        float dx=wind*(.97+.65*seed.z)*(.548+.096*trait.x)+.265*wave+.081*flutter;
        float dy=-fall_clock*(.275+seed.z*.2)*(1.-.27*trait.z)+.083*air+.49*hold;
        dy+=.08*floatiness*sin(spin*1.16)+pulse*(.099+.159*spread_wing+.119*trait.z);
        dx+=sail*(.39+.14*trait.x);
        vec3 pos=base*24.+vec3(dx,dy,.218*flutter+.237*wind+.06*sail);
        pos.xy+=trait.w*pulse*.164*vec2(cos(spin*1.35),sin(spin*1.35));

		vec3 d = mod(pos-CAMERA_POSITION_WORLD+12.,24.)-12.;
		p = CAMERA_POSITION_WORLD+d;
		float r = length(d);
		density *= smoothstep(1.32,2.46,r)*(1.-smoothstep(7.9,10.7,r));
		projection = 0.;
		size *= .81;
	}
	if(kind==4) density*=smoothstep(-7.5,-7.28,p.y);
	if(kind==0 || kind==7 || kind==5 || kind==2){
        float windlet=passing_wind(p.xz,t);
        float catch_air=.5+.5*cos(tilt*2.);
        float rise=windlet*(.166+.319*catch_air+.108*trait.z);
        if(kind==2)rise*=.46;
        float height_above=p.y-max(-7.49,floor_y(p.xz));
        float free_air=smoothstep(.04,.61,height_above);
        p.y+=(rise+.088*sin(tilt*2.)*floatiness)*free_air;
        p.x+=windlet*(.19+.125*seed.y)+trait.x*free_air*.28*wave;
        p.xy+=trait.w*free_air*windlet*.23*vec2(cos(spin),sin(spin));
        if(kind==5 || kind==2){
            float rank=fract(seed.x*11.72+seed.z*37.17);
            density*=smoothstep(rank-.056,rank+.056,.777+.106*windlet);
        }
    }
    float dist = length(CAMERA_POSITION_WORLD-p);

	// Thin the middle distance without suppressing distant silhouettes.
	if(kind==1 || kind==2 || kind==5) {
		float far_field=smoothstep(13.,62.,dist);
		float keep=mix(.54,.99,far_field);
		density*=1.-smoothstep(keep-.055,keep+.055,fract(seed.x*27.31+seed.w*8.57));
	}
// All instances are stable. A broad soft threshold gives every seed its
// own entry/exit interval without changing any MultiMesh prefix mid-take.
    if(festival_weight>.001 && kind!=3 && kind!=6){
        float seconds=t-festival_start;
        float peak=smoothstep(1.52,4.18,seconds)*(1.-smoothstep(5.86,8.61,seconds));
        float opening=1.-smoothstep(.36,3.64,seconds);
        float rest=smoothstep(10.6,14.38,seconds);
        float far_field=smoothstep(7.,58.,dist);
        float keep=mix(.76-.18*peak-.22*rest,.316+.295*opening-.146*peak-.131*rest,far_field);
        if(kind==1)keep+=.061*passing_wind(p.xz,t);
        if(kind==5)keep*=.75;
        float index=fract(seed.x*83.9+seed.z);
        density*=mix(1.,smoothstep(index-.064,index+.064,keep),festival_weight);
    }

	// Small angular size floor stops distant petals flickering into pixels.
	if(kind!=3)projection*=1.-smoothstep(65.,139.,-CAMERA_POSITION_WORLD.z)*(.18+.22*night);
	size += projection*min(155.,dist)*(.67+.76*q);
	size *= density*smoothstep(.39,1.35,dist);
	if(festival_weight>.001 && kind!=3 && kind!=6){
        float apparent=size/max(.32,dist);
        float k=kind==4 ? 1. : smoothstep(1.07,1.22,star_cast.y)*(1.-smoothstep(2.3,5.4,dist));
        float ratio=apparent/(kind==4 ? .023 : .017);
        size*=mix(1.,inversesqrt(1.+ratio*ratio),k*festival_weight);
    }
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
	v.y *= 1.-1.27*settle;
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
	float caught=.5+.5*cos(tilt*1.91+wave*.44);
    float outer_f=smoothstep(5.,60.,dist);
    tint*=1.-.19*outer_f*festival_weight;
    tint+=sky_fill.z*vec3(.19,.113,.30)*(.21+.79*caught)*(1.-.45*outer_f)*festival_weight;
    tint+=star_cast.y*mix(1.,.56+.36*caught,festival_weight)*mix(vec3(.23,.75,1.29),vec3(1.21,.47,.61),smoothstep(.54,.98,seed.z))*(.27+.82*flash);
}


#include "aperture.gdshaderinc"
