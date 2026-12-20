// Elapsed local time on the same orbit as the nucleus. lead.x continues
// at its original velocity after the luminous head exits the shot.
uniform float lead_speed=.386;
float passage_age(float x){
	return max(0.,(min(x,.91)-lead.x)/lead_speed);
}

// Match the seven filaments, including their deceleration after the head fades.
float plume_origin(vec3 flight){
	return mix(max(flight.x,-1.09),flight.x,flight.y);
}
float plume_life(float age,float scale,float energy){
	return energy*(1.-smoothstep(.56+.41*scale,.77+1.16*scale,age));
}
// Start in the eddies of the old plume. The distant stars themselves never move.
float plume_bend(float x,float t){
	vec2 q=vec2(x*.39-t*.009,0.);
	vec3 wind=textureLod(noise_tex,q,0.).rgb-.5;
	vec3 billow=textureLod(noise_tex,q*vec2(2.4,4.7)+.055*wind.rg+.007*t,0.).rgb-.5;
	return 1.04*wind.r+.47*billow.g+.43*sin(x*9.2+t*.56);
}

// The same irregular gas front carries the hot wake and the cooling cloud.
// The warm material rises further than it falls, without shifting the axis.
float expansion(float age){
	return .62*(1.-exp(-1.06*age))+.38*smoothstep(.19,2.84,age);
}
vec3 wake_flow(vec2 p,float t,float spread){
	float lift=p.y*(.62+.38*spread);
	return textureLod(noise_tex,vec2(p.x*.39+.17+.0016*t,lift*.73+.61),0.).rgb-.5;
}

vec3 milky_way(vec2 p,float t,vec4 arc){
	float y=p.y-path_y(p.x,arc);
	if(t<=5.55 || abs(y)>.29) return vec3(0.);
	float x=p.x;
	float travel=passage_age(x);
	float u=max(0.,x-plume_origin(lead));
	float energy=plume_life(u,1.,lead.z);
	// Older dust at the far end opens first. The last deposits cool while
	// the plume is braking, so the reveal can follow it all the way to the ridge.
	float age=max(0.,min(t-5.55,travel-2.68+1.86*smoothstep(5.96,8.36,t)));
	if(gradual_bloom){
		// The two clocks track time since exit and time since local passage.
		// Perturb the timing along the orbit, never the positions of the stars.
		float delay=.105*sin(9.*x+.7)+.063*sin(17.*x+2.1);
		age=.71*(mix(t,travel,.35)-5.18+delay);
	}
	if(age<=0.) return vec3(0.);
	float spread=expansion(age);
	float cooling=1.-smoothstep(.08,.86,energy);
	float opening=smoothstep(.0,.76,age)*cooling;
	if(gradual_bloom){
		spread*=mix(.42,1.,smoothstep(.12,2.49,age));
		cooling=1.-smoothstep(.04,.92,energy);
		opening=smoothstep(0.,1.48,age)*(.16+.84*cooling);
	}
	float radius=1.73*(.00042+.043*u/(1.+.74*u));
	y-=radius*plume_bend(x,t)*(1.-smoothstep(.02,1.97,age));
	float drift=1.-exp(-1.64*age);
	vec3 flow=wake_flow(vec2(x,y),t,spread);
	// Advect only the wisps at the gas front. The stellar chart below
	// stays in world coordinates so the stars are revealed in place.
	float side=smoothstep(-.032,.032,y);
	float outward=(side*2.-1.)*smoothstep(.0,.063,abs(y));
	float puff=.86+.39*flow.b+.19*sin(15.*x+.7);
	vec2 q=vec2(x,y+.024*(1.-drift)*outward*puff);
	vec3 gas=textureLod(noise_tex,q*vec2(1.12,2.08)+.089*flow.rg+vec2(.33,.002*t),0.).rgb-.5;
	vec2 swirl=q*vec2(2.64,5.35)+.097*flow.bg+.032*gas.rg;
	vec3 curl=textureLod(noise_tex,swirl,0.).rgb-.5;
	vec3 fine=textureLod(noise_tex,swirl*3.72+.13*curl.gb,0.).rgb-.5;
	float ridge=y-spread*(.013*sin(9.*x+.7)+.038*flow.g+.017*gas.r+.009*curl.r);
	float basin=exp(-pow(abs(x+.41)*4.3,2.));
	float reach=(.043+.014*basin+.022*flow.r+.013*gas.g)*mix(.76,1.59,side);
	float width=.012+reach*spread*(1.+(.15*gas.b+.13*curl.g)*drift);
	float r=ridge/max(.003,width);
	float belt=exp(-r*r*.82);
	// Keep the low curtain and the negative space above the sakura visible.
	belt*=smoothstep(-.124,-.037,y-.025*flow.g);
	float depth=.99*flow.r+.81*gas.g+.72*curl.r+.43*curl.b+.39*fine.g+.24*fine.b;
	float clouds=pow(clamp(.61+depth,.0,1.6),2.15);
	// Broken lanes of absorbing dust with smaller, turbulent edges.
	float vein=r-.29*sin(8.*x+1.)+.51*gas.b+.34*curl.g+.17*fine.r;
	float obscured=exp(-abs(vein)*3.15)*(.52+.48*smoothstep(-.52,.03,flow.b+.57*gas.r));
	float knots=exp(-abs(vein+.73+gas.r*1.3)*5.)*smoothstep(-.17,.23,curl.r+.6*gas.g);
	// A continuous bright core precedes the appearance of dust lanes.
	float structure=smoothstep(.51,1.92,age);
	if(gradual_bloom)structure=smoothstep(.72,2.49,age);
	float transmittance=exp(-(4.85*obscured+2.5*knots)*structure);
	// Keep the central reach luminous as the hot filaments disperse.
	float cluster=exp(-pow(abs(x+.114+.097*gas.g)*6.7,2.)-1.36*abs(r+.48+.56*curl.b));
	float mass=belt*(.25+.92*clouds)*transmittance*(.94+.21*basin)+cluster*.48*transmittance;
	float mint=1.-smoothstep(-.49,-.12,x+.19*flow.b+.15*gas.r-.12*r);
	float lilac=smoothstep(-.33,.51,x+.35*flow.r+.21*gas.b-.18*r);
	vec3 hue=mix(vec3(.04,.24,1.67),vec3(.002,1.67,1.93),mint);
	hue=mix(hue,vec3(.71,.158,1.91),lilac);
	float pearl=exp(-pow(abs(x+.397+gas.b*.12)*10.,2.)-1.8*abs(r-.31));
	float pink=smoothstep(.08,.46,flow.g+gas.g+.42*curl.g)*(.37*basin+.52*lilac);
	hue=mix(hue,vec3(1.72,.24,.73),pink);
	hue=mix(hue,vec3(1.83,.62,1.08),cluster*.76);
	hue=mix(hue,vec3(1.49,.82,1.26),pearl*.67);
	vec3 fresh=mix(vec3(.075,.48,1.41),vec3(.45,.105,1.13),smoothstep(-.67,.57,-r+.65*gas.g));
	float tint=smoothstep(.32,2.03,age);
	if(gradual_bloom){
		fresh=mix(fresh,vec3(.41,.44,1.11),.38);
		tint=smoothstep(.54,2.52,age);
	}
	hue=mix(fresh,hue,tint*cooling);
	vec3 glow=hue*mass*.56+vec3(.062,.095,.29)*belt*(.38+.74*depth)*transmittance;
	glow+=vec3(.54,.66,1.)*mass*mass*.018;
	// Different populations of clustered stars; modulate brightness, never position.
	float clusters=belt*(.31+1.38*clouds+.73*cluster)*(.19+.81*transmittance);
	float pin=stars(p*283.,54.)+1.4*stars(p*469.,117.)+1.37*stars(p*712.,19.);
	float giants=stars(p*116.,172.)+stars(p*189.,42.);
	vec3 starlight=mix(vec3(.76,.91,1.41),vec3(1.87,.82,.53),smoothstep(.12,.41,gas.g+.47*fine.r+pearl));
	vec3 points=starlight*(pin*1.48*clusters+giants*(.34*belt+2.18*clusters));
	// Pools of starlight along the far arm, clear of the crown and mint tail.
	float pools=smoothstep(.08,.51,depth+.27*fine.r)*belt*transmittance*lilac;
	vec3 pearl_light=mix(vec3(.29,.45,1.62),vec3(2.35,.22,.96),smoothstep(-.008,.44,x+gas.b*.32));
	glow+=pearl_light*pools*(.22+.34*glow.b+1.96*giants);
	// Loose grains spread ahead of the rippling edges and cool to rose gold.
	float scatter=1.-exp(-2.6*age);
	// Translate two particle fields independently. Stretching their UVs
	// through the axis would turn the points into vertical streaks.
	float upper=ice_dust(p+vec2(.008,-.054)*scatter,163.,t);
	float lower=ice_dust(p+vec2(.013,.039)*scatter,211.,t);
	float grains=mix(lower,upper,smoothstep(-.008,.008,y));
	float spray=exp(-abs(y)/(.003+.058*scatter))*(1.-smoothstep(.57,2.3,age));
	points+=mix(fresh,vec3(1.69,.52,.67),drift)*grains*spray*1.74;
	// Keep a deep indigo interval between the lower arm and the blossom rim.
	float crown=exp(-pow(abs(x-.064)*3.7,2.));
	float space=1.-.85*crown*(1.-smoothstep(-.102,-.025,y));
	float shoulder=dot(glow,vec3(.213,.715,.072));
	glow=glow*.43/(1.+.87*max(0.,shoulder-.085));
	// Resolve pinpricks before the last dark lanes open. Let the faint sheen
	// recede to the approved resting exposure without altering the crown mask.
	float resolve=gradual_bloom ? smoothstep(.04,1.44,age) : smoothstep(.08,.99,age);
	glow+=points*.63*resolve;
	if(gradual_bloom)glow*=1.+.044*smoothstep(9.5,11.12,t)*(1.-smoothstep(11.12,14.31,t));
	return glow*space*opening*(1.-smoothstep(.193,.288,abs(y)));
}
