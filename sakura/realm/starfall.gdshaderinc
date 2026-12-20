// Celestial chart anchored to fixed world directions, shared by the main
// view and planar reflection. The camera can turn freely under the sky.
uniform vec3 pole = vec3(0.,.29,-.957);
uniform float festival = -1.;
uniform vec4 arc0;
uniform vec4 arc1;
uniform vec4 arc2;
uniform vec3 lead;
uniform vec3 ice;
uniform vec3 rose;
uniform vec3 echo_lead;
uniform bool show_galaxy=false;
uniform bool gradual_bloom=false;
uniform float festival_end=15.;
float festival_visibility(float t){
	return 1.-smoothstep(festival_end>16. ? 16. : festival_end-1.,festival_end,t);
}
float path_y(float x,vec4 arc){
	float u=min(x-arc.w,0.);
	return arc.x+arc.y*x+arc.z*u*u;
}


float ice_dust(vec2 p,float grid,float t){
	vec2 tile=p*grid;
	vec2 key=floor(tile);
	float k=hash(key+13.);
	vec2 d=fract(tile)-vec2(.2+.6*k,.2+.6*hash(key+74.));
	float flare=.52+.48*cos(601.*k+t*(1.2+2.7*k));
	return exp(-dot(d,d)*(86.-41.*k))*smoothstep(.69,.98,k)*(.12+flare);
}

#include "galaxy.gdshaderinc"

// Stable palette for each flight; the two colors cool along its own wake.
vec3 meteor_plume(vec2 p,vec2 start,vec2 travel,float elapsed,float duration,float size,int style){
	float u=elapsed/duration;
	if(u<0. || u>=1.29) return vec3(0.);
	vec2 d=p-start-travel*min(1.,u);
	vec2 dir=normalize(travel);
	float along=-dot(d,dir);
	float side=dot(d,vec2(dir.y,-dir.x));
	float middle=smoothstep(.73,1.14,size);
	float len=.177*size*(1.+.29*middle);
	if(along<-.018 || along>len || abs(side)>.028) return vec3(0.);
	float k=smoothstep(.0,.17,u)*(1.-smoothstep(.66,1.,u));
	// As the little rose reaches the crown, release its motes in place.
	if(style==3) k*=1.-smoothstep(.736,.832,u);
	float trail=max(.0,along)/len;
	float key=hash(start+vec2(4.3,size));
	// The five larger meteors framing the tree have art-directed colors.
	if(size>1.04){
		if(start.x<-.29) key=.22;
		else if(start.x<-.2) key=.73;
		else if(start.x<.0) key=.43;
		else if(start.x<.9) key=.91;
		else key=.63;
	}
	vec3 a=vec3(.21,.71,1.83);
	vec3 b=vec3(.88,.34,1.63);
	if(key>.18 && key<.36){a=vec3(.03,1.32,1.69); b=vec3(.44,.19,1.63);}
	if(key>=.36 && key<.55){a=vec3(2.13,.93,.17); b=vec3(1.56,.23,.57);}
	if(key>=.55 && key<.7){a=vec3(2.14,.24,.53); b=vec3(.76,.08,1.02);}
	if(key>=.7 && key<.85){a=vec3(1.82,.31,1.21); b=vec3(.27,.29,1.71);}
	if(key>=.85){a=vec3(.86,.63,1.92); b=vec3(.24,.22,1.82);}
	// Individual small comae at the upper left, left of the crown and
	// beyond the rightmost bough. The rose has the thickest gas mantle.
	if(style==1){a=vec3(.009,1.12,1.98); b=vec3(.32,.074,1.81);}
	if(style==2){a=vec3(1.26,.29,1.82); b=vec3(.27,.12,1.91);}
	if(style==3){a=vec3(2.22,.20,.59); b=vec3(.74,.07,1.37);}
	vec3 grain=textureLod(noise_tex,vec2(along*3.3-elapsed*.16,side*18.)+key,0.).rgb-.5;
	float width=size*(.00074+middle*.0061*trail/(.43+trail));
	if(style>0) width*=style==3 ? 1.29 : 1.04;
	float away=abs(side+width*middle*(.68*grain.g+.26*sin(11.*trail+key*35.)));
	float body=exp(-away/(.00063*size)-2.86*trail)*smoothstep(-.001,.002,along);
	float halo=exp(-away/(width*1.82)-3.4*trail)*smoothstep(-.005,.006,along);
	float tip=exp(-length(vec2(min(along,.0)*940.+max(along,.0)*152.,away*800.))/size);
	float vapor=exp(-away/width-1.86*trail)*middle*smoothstep(.0,.019,trail)*max(.0,.86+1.4*grain.g+grain.b);
	vec3 tint=mix(a,b,smoothstep(.025,.73,trail+.21*grain.r));
	vec3 light=tint*(1.78*body+.19*halo+.83*vapor)+mix(a,vec3(1.46),.41)*2.53*tip;
	if(style>0){
		float lip=side/width+.53*grain.r+.31*sin(12.*trail+elapsed*1.9);
		float curl=exp(-abs(lip-.74*grain.g)*1.2);
		float shell=exp(-abs(abs(lip)-.92)*2.6);
		vec3 fringe=mix(a,b,smoothstep(.08,.79,trail+.22*lip+.31*grain.b));
		float taper=exp(-trail*2.35)*smoothstep(-.002,.009,along);
		light*=.76;
		light+=fringe*(.54*curl+.43*shell)*taper*(.74+.67*grain.b);
		light+=mix(a,vec3(1.52),.57)*exp(-length(vec2(min(along,0.)*605.+max(along,0.)*88.,side*487.)));
	}
	float dust=ice_dust(p+key,191.,elapsed)*exp(-away/(.0017+width*1.66))*middle;
	float fading=smoothstep(.34,.93,u)*(1.-smoothstep(.85,1.29,u));
	vec3 motes=mix(tint+.37,vec3(1.84,.44,.82),smoothstep(.54,1.18,u))*dust*(.58*k+1.7*fading);
	return size*(1.-smoothstep(.65,1.,trail))*(k*light+motes);
}

vec3 meteor(vec2 p,vec2 start,vec2 travel,float elapsed,float duration,float size){
	return meteor_plume(p,start,travel,elapsed,duration,size,0);
}

// Project the moving lights onto the thin cloud sheet below their paths.
float scattering(vec2 p,vec3 flight,vec4 arc){
	vec2 d=p-vec2(flight.x,path_y(flight.x,arc));
	d.y-=d.x*(arc.y+2.*arc.z*min(.0,flight.x-arc.w));
	d.x*=d.x<.0 ? 1.5 : .64;
	return exp(-dot(d,d)*26.)*flight.y;
}

// Curtain folds are sampled along tilted field lines. Long vertical shafts
// share their foot with the undulating green band and cool to violet above it.
vec3 aurora(vec2 p,float t,float illumination){
	float side=smoothstep(.025,.53,abs(p.x-.075));
	vec3 glow=vec3(0.);
	for(int i=0;i<3;i++){
		float layer=float(i);
		float ray=p.x*(1.-.106*p.y)+.072*p.y+.018*t+layer*.19;
		float curl=ray+.033*sin(ray*16.+t*.39+layer)+.016*sin(ray*24.-t*.29);
		vec3 fold=textureLod(noise_tex,vec2(curl*.69,.25+.012*t+layer*.29),0.).rgb;
		vec3 silk=textureLod(noise_tex,vec2(curl*2.36+.034*fold.r,.63+layer*.12),0.).rgb;
		float foot=.009+.044*layer+.066*sin(6.2*curl-.51*t+layer)
			+.03*sin(curl*13.1+.34*t)+.038*(fold.r-.5)+.068*p.x+.028*sin(8.*p.x-.28*t);
		float y=p.y-foot;
		float vertical=max(.0,y);
		float rays=pow(.22+.52*fold.g+.31*silk.g+.14*silk.b,3.);
		float shaft=smoothstep(-.035,.013,y)*exp(-vertical*(8.7+7.*fold.b-2.*layer));
		float hem=exp(-abs(y)*54.);
		float intensity=(.21+1.29*rays)*(.67+.54*fold.r)*(.68+.29*sin(curl*11.+layer+.58*t));
		vec3 lower=mix(vec3(.009,.91,.64),vec3(.02,.38,.98),layer*.45);
		vec3 upper=mix(vec3(.17,.109,.74),vec3(.92,.071,.83),smoothstep(.29,.78,fold.r));
		vec3 hue=mix(lower,upper,smoothstep(.008,.125,y+.009*layer));
		hue=mix(hue,vec3(.135,.39,1.08),.29*illumination*smoothstep(-.035,.074,y));
		glow+=hue*intensity*(shaft+.25*hem)*(.64-.136*layer);
	}
	float window=smoothstep(-.19,-.065,p.y)*(1.-smoothstep(.34,.68,p.y));
	return glow*window*(.17+.83*side)*(.74+.29*illumination+.09*sin(.92*t))*festival_visibility(t);
}

// Thin cirrus moves independently from the gas. Only its folds catch light.
vec2 cirrus(vec2 p,float t){
	vec2 uv=vec2(p.x+.004*t,p.y-.094*p.x+.017*sin(7.*p.x+4.*p.y+.07*t));
	vec3 layer=textureLod(noise_tex,uv*vec2(.27,1.34)+.28,0.).rgb-.5;
	vec3 detail=textureLod(noise_tex,uv*vec2(.68,4.71)+layer.rg*.124,0.).rgb-.5;
	float body=layer.g+.37*layer.r+.34*detail.r+.16*detail.b;
	float filaments=smoothstep(.026,.30,body);
	float silver=filaments*(1.-smoothstep(.15,.33,body))*(.65+detail.g);
	return vec2(filaments,silver);
}

// Fine showers occupy jittered patches on the world sky chart. Each patch has
// a quiet interval so the distant layer never becomes a wall of slashes.
vec3 shower(vec2 p,float t){
	vec2 cell=vec2(.297,.188);
	vec2 id=floor(p/cell);
	float key=hash(id+31.);
	float period=2.38+key*1.26;
	float cycle=t/period+hash(id-7.);
	vec2 seed=id+floor(cycle)*7.4;
	float depth=hash(seed+1.3);
	vec2 start=(id+vec2(.51+.21*hash(seed),.46+.25*hash(seed-2.)))*cell;
	vec2 movement=-vec2(.08+.058*depth,.036+.04*hash(seed+8.));
	float elapsed=fract(cycle)*period;
	float curtain=smoothstep(.05,1.1,t)*(1.-smoothstep(6.96,8.5,t));
	float size=.46+.29*depth;
	float border=min(min(fract(p.x/cell.x),1.-fract(p.x/cell.x)),min(fract(p.y/cell.y),1.-fract(p.y/cell.y)));
	return meteor(p,start,movement,elapsed,1.17+.86*key,size)*curtain*1.16*smoothstep(.0,.078,border);
}

// Use arc-relative coordinates for the entire plume. The head advances along
// the same path as the deposited dust. Only the gas drifts across the path.
vec3 plasma(vec2 p,float t,vec3 flight,vec4 arc,float scale,vec3 blue,vec3 orchid,float seed){
	// A lingering wake decelerates once its nucleus has extinguished.
	float u=(p.x-plume_origin(flight))/scale;
	float mass=mix(1.26,1.73,smoothstep(.65,1.,scale));
	float v=(p.y-path_y(p.x,arc))/(scale*mass);
	if(flight.z<=0. || u<-.075 || u>1.94 || abs(v)>.155) return vec3(0.);
	float age=max(0.,u);
	float life=plume_life(age,scale,flight.z);
	float reach=smoothstep(-.0007,.017,u);
	// Keep the seven silk strands, expansion and lifetime from Film4K-v3
	// on the two cool comets. The rose retains Symphony's softer mantle.
	bool blush=seed>.6;
	bool mint=seed>.21 && !blush;
	bool diffuse=gradual_bloom && !mint && !blush;
	float mist=diffuse ? smoothstep(6.22,9.48,t) : 0.;
	float width=blush ? .00052+.038*age/(1.+.74*age) : .00042+.043*age/(1.+.74*age);
	vec2 q=vec2(p.x*.39-t*.009,v*2.6)+seed;
	vec3 wind=textureLod(noise_tex,q,0.).rgb-.5;
	vec3 billow=textureLod(noise_tex,q*vec2(2.4,4.7)+.055*wind.rg+.007*t,0.).rgb-.5;
	vec3 silk=textureLod(noise_tex,q*vec2(4.3,16.1)+.13*wind.rg+.046*billow.rg,0.).rgb-.5;
	float bend=1.04*wind.r+.47*billow.g+.43*sin(p.x*9.2+t*.56+seed);
	float lateral=v-width*(blush ? bend+.48*silk.r+.29*billow.b : bend);
	float density=max(.04,.48+wind.g+.89*billow.r+.54*silk.g);
	float swell=smoothstep(2.96,5.18,t)*(1.-smoothstep(5.73,7.66,t));
	float lane_pos=lateral/(width+.003);
	vec3 accent=vec3(1.92,.034,.99);
	vec3 edge_tint=vec3(.98,.035,1.46);
	vec3 hue;
	vec3 trail;
	if(blush){
		float phase=smoothstep(-.38,.55,lane_pos*.63+1.23*wind.r+1.13*billow.g+.76*silk.b+.33*sin(age*12.+t*.73+seed));
		float change=smoothstep(.26,1.21,age+.31*wind.g+.14*billow.g+.12*phase);
		hue=mix(blue,orchid,change);
		hue=mix(hue,accent,(.13+.87*phase)*(1.-smoothstep(.41,.96,age))*.98);
		hue=mix(hue,edge_tint,smoothstep(.15,.75,-lane_pos+.63*wind.b+.94*silk.r)*(.32+.37*change));
		float plume_density=exp(-abs(lateral)/(.001+width*1.12));
		trail=hue*plume_density*density*(.94+1.31*silk.b+.07*swell);
		trail+=hue*.061*exp(-abs(v)/(.004+1.43*width)-1.6*age);
		for(int j=0;j<5;j++){
			float i=float(j);
			float swirl=sin(p.x*(5.1+i*1.45)+i*2.13+t*.51+seed);
			float lane=width*((i-2.)*.41+.59*swirl+.89*bend+.28*silk.b+.44*billow.g);
			float wire=exp(-abs(v-lane)/(.00049+width*(.05+.027*swirl)));
			trail+=mix(hue,blue,.09)*wire*(.24+.22*swirl+.31*wind.r)*exp(-1.12*age);
		}
	} else {
		// Wind carries small glints of opal through an otherwise blue wake.
		// Modulate colour only; keep the original silhouette and velocity.
		float fold=lane_pos+.63*wind.g+.42*billow.g+.27*silk.r+.22*sin(10.*age+t*.58);
		float shift=smoothstep(.34,1.29,age+.24*wind.g);
		hue=mix(blue,orchid,shift);
		if(mint){
			hue=mix(hue,vec3(.004,1.27,.64),.73*smoothstep(-.42,.63,fold)*(1.-smoothstep(.26,.87,age)));
			hue=mix(hue,vec3(.15,.23,1.12),.53*shift*smoothstep(.16,.92,-fold));
		} else {
			float jade=exp(-abs(fold-.54)*2.)*(1.-smoothstep(.17,.86,age));
			float lilac=smoothstep(-.03,.87,-fold)*(.57+.25*shift);
			hue=mix(hue,vec3(.002,1.28,1.01),jade*.87);
			hue=mix(hue,vec3(.62,.129,1.68),lilac);
			hue=mix(hue,vec3(1.24,.19,.79),shift*.56*smoothstep(.09,.44,billow.r+.48*silk.g));
		}
		float fog=exp(-abs(lateral)/(width*(1.+.48*mist)));
		hue=mix(hue,vec3(.42,.39,1.05),.42*mist);
		trail=hue*fog*density*(.71+.86*silk.b+.13*swell);
		trail+=hue*.046*exp(-abs(v)/(.004+1.43*width)-1.6*age);
		// Narrow strands vary in phase, opacity and thickness inside one continuous wake.
		for(int j=0;j<7;j++){
			float i=float(j);
			float swirl=sin(p.x*(5.1+i*1.45)+i*2.13+t*.51+seed);
			float lane=width*((i-3.)*.34+.61*swirl+.89*bend+.047*silk.b);
			// Each strand loses its hard spine at its own pace, then diffuses.
			float soften=diffuse ? smoothstep(6.14+.17*abs(i-3.),8.54+.38*sin(2.3*i),t) : 0.;
			float thickness=(.00034+width*(.019+.011*swirl))*(1.+3.1*soften);
			float wire=exp(-abs(v-lane)/thickness)*(1.-.83*soften);
			trail+=mix(hue,blue,.16)*wire*(.38+.31*swirl+.12*wind.r)*exp(-1.12*age);
		}
	}
	vec2 dust=vec2(p.x+.003*t,v)+wind.gb*vec2(.009,.003);
	float grains=ice_dust(dust,119.,t)+.53*ice_dust(dust,251.,t);
	trail+=(hue+.38)*grains*exp(-abs(lateral)/(.001+width*1.1))*density*(blush ? 1.92 : 2.43);
	// Spent gas stays close to its sky coordinates as the bright head moves on.
	float ember=exp(-abs(lateral)/(.002+width*1.46))*smoothstep(.21,.84,age);
	vec3 residue=blush ? mix(orchid+.14,vec3(1.33,.29,.57),.58*smoothstep(5.98,8.12,t)) : orchid+.14;
	trail+=residue*ember*(.33+2.35*grains)*max(.0,.41+billow.g+silk.r);
	float boundary=1.-smoothstep(.026,.059,abs(v));
	vec3 wake=trail*life*reach*boundary*smoothstep(.0,.54,life+.11*billow.r);
	if(diffuse){
		// Reuse the plume's own wind, grain locations and silk density as it thins.
		float wisp=exp(-abs(lateral)/(.003+width*(1.+.52*mist)));
		float weight=life*(1.-life)*smoothstep(6.25,7.9,t);
		wake+=mix(hue,vec3(.59,.53,1.17),.56)*weight*wisp*boundary*reach
			*(.21*max(.0,density+.47*silk.g)+1.26*grains);
	}
	// Advect gas down the wake faster than the dust. Limit distortion to the
	// shear layer so the hottest point always sits exactly on the orbit.
	float ahead=max(-u,0.);
	vec3 head=vec3(0.);
	if(u<.63 && abs(v)<.069){
		vec2 flow_uv=vec2(u*1.37-t*.267,v*18.)+seed;
		vec3 flow=textureLod(noise_tex,flow_uv+wind.rb*.043,0.).rgb-.5;
		vec3 dust_color;
		if(blush){
			float spine_v=v+.12*width*bend;
			float radius=.00277+.0081*(1.-exp(-age*12.))+.015*age;
			float shear=spine_v+radius*(.38*flow.r+.14*billow.b);
			float front=length(vec2(ahead*.59,shear))/radius;
			float mantle=exp(-front*front*1.19-age*11.2);
			float offset=clamp(shear/radius,-2.,2.);
			float opal=smoothstep(-.43,.52,offset+.87*flow.g+.43*silk.r+.29*sin(27.*age+t*1.8));
			vec3 shell=mix(edge_tint,accent,opal);
			shell=mix(shell,blue,.08+.43*smoothstep(.0,.85,abs(offset)+flow.b));
			float eddies=exp(-front*1.14-age*4.6)*max(.0,.63+flow.r+.71*flow.g+.23*silk.g);
			float bow=exp(-abs(front-.82)*3.1-age*15.)*max(.0,.54+flow.g+.38*billow.r);
			float haze=exp(-length(vec2(2.3*ahead+.22*age,v))*121.);
			head=shell*(1.09*mantle+.82*bow+.061*haze)+mix(shell,blue,.34)*eddies;
			float waist=.00073+.00093*(1.-exp(-age*57.));
			float along=(u-.006)*(u<.006 ? 158. : 16.);
			float glint=exp(-length(vec2(along,spine_v/waist))*1.31);
			vec3 core=mix(vec3(1.52,1.67,1.79),shell,.27+.69*smoothstep(.0,.08,age));
			head+=core*glint*(1.92+.094*sin(8.*t+seed)+.056*sin(17.*t+12.*seed));
			dust_color=shell+.49;
		} else {
			float spine_v=v+.10*width*bend;
			float waist=.00019+.00092*(1.-exp(-age*104.));
			float spine=exp(-abs(spine_v)/waist-ahead*3300.-age*15.);
			float radius=.00029+(.0072+.021*age)*(1.-exp(-age*17.));
			float shear=abs(spine_v+radius*(.37*flow.r+.16*billow.b));
			float shell=exp(-abs(shear-radius*(.81+.44*flow.g))/(.00048+.24*radius));
			float mantle=exp(-shear/(.00035+.53*radius)-ahead*1730.-age*9.7);
			float haze=exp(-length(vec2(3.6*ahead+.22*age,v))*116.);
			float pulse_strength=1.+.041*sin(8.*t+seed)+.03*sin(17.*t+12.*seed);
			float bow=exp(-abs(u+.00052-146.*v*v)*1270.-abs(v)*523.);
			float side=smoothstep(-.84,.87,spine_v/radius+.56*flow.g+.41*silk.b);
			vec3 gas_color=mint ? mix(vec3(.018,.89,1.58),vec3(.025,1.43,.65),side)
				: mix(vec3(.38,.23,2.12),vec3(.002,.88,2.17),side);
			head=blue*(.13*haze+1.53*mantle);
			head+=gas_color*shell*exp(-age*6.)*reach*(.73+flow.b+.7*flow.r);
			float eddies=exp(-shear/(.00042+radius*1.31)-age*4.6)*reach;
			vec3 corona=mint ? vec3(.012,1.21,.79) : vec3(.008,.7,2.06);
			head+=corona*eddies*max(.0,.43+flow.r+.81*flow.g+.23*silk.g);
			head+=mix(vec3(1.33,1.82,2.1),gas_color,smoothstep(.004,.102,age))*(spine*4.1+.66*bow)*pulse_strength;
			dust_color=gas_color+.74;
		}
		// Expanding coordinates carry the grains away from the core before cooling.
		float width_dust=.002+.109*age;
		vec2 drift=vec2(age*(.61+.57*age)-.159*t,v*mass/(.67+age*.8))+seed;
		float grit=ice_dust(drift,152.,t)+.45*ice_dust(drift+vec2(.24,.71),227.,t);
		float spray=exp(-abs(v)/width_dust-age*4.6)*smoothstep(.007,.058,u);
		head+=mix(dust_color,orchid+.12,smoothstep(.07,.44,age))*grit*spray*3.7;
		head*=flight.y*(1.+.14*swell)*(1.-smoothstep(.45,.63,u))*boundary;
	}
	// A luminance shoulder before glow keeps the bright spine and its blue edge distinct.
	vec3 radiance=(wake+head)*mix(.76,1.,smoothstep(.59,1.,scale));
	if(blush) radiance.gb*=mix(vec2(1.),vec2(.73,1.),smoothstep(.0,.097,age));
	float luma=dot(radiance,vec3(.213,.715,.072));
	return radiance/(1.+.227*max(.0,luma-.52));
}

vec3 starfall(vec3 v,float t){
	vec3 right=normalize(cross(pole,vec3(0.,1.,0.)));
	vec3 up=cross(right,pole);
	float front=dot(v,pole);
	if(front<.38 || v.y<.03) return vec3(0.);
	vec2 p=vec2(dot(v,right),dot(v,up))/front;
	float peak=smoothstep(2.53,4.72,t)*(1.-smoothstep(5.78,7.96,t));
	float scatter=scattering(p,lead,arc0);
	float mint_light=scattering(p,ice,arc1);
	float blush=scattering(p,rose,arc2);
	float echo=scattering(p,echo_lead,arc0);
	float settle=smoothstep(2.1,7.55,t);
	vec3 sky=aurora(p+vec2(.0,.046*settle),t,echo+.47*blush);
	if(show_galaxy){
		vec3 galaxy=milky_way(p,t,arc0);
		float along=p.x-ice.x;
		float under=1.-smoothstep(.036,.097,abs(p.y-path_y(p.x,arc1)));
		float window=smoothstep(-.094,.008,along)*(1.-smoothstep(.46,1.15,along));
		galaxy*=1.-.86*under*window*ice.z;
		sky+=galaxy*festival_visibility(t);
	}
	vec2 vapor=cirrus(p,t);
	vec3 light=vec3(.007,.079,.215)*scatter+vec3(.003,.084,.074)*mint_light+vec3(.216,.041,.067)*blush;
	sky+=light*(.16+.14*vapor.x+.46*vapor.y);
	float gap=min(abs(p.y-path_y(p.x,arc0)),min(abs(p.y-path_y(p.x,arc2)),abs(p.y-path_y(p.x,arc1))));
	vec3 rain=shower(p,t)*(.61+.73*peak);
	rain+=shower(p*1.31+vec2(.35,.091),t*1.21-1.93)*peak*.88;
	sky+=rain*mix(1.,smoothstep(.036,.079,gap),peak*.97);
	vec3 comets=plasma(p,t,lead,arc0,1.,vec3(.006,.44,2.39),vec3(.45,.105,1.13),.0);
	comets+=plasma(p,t,ice,arc1,.72,vec3(.012,1.08,1.35),vec3(.023,.38,.91),.34);
	comets+=plasma(p,t,rose,arc2,.705,vec3(2.19,.208,.44),vec3(.84,.052,1.14),.75);
	sky+=comets*(1.-.23*vapor.x*(1.-smoothstep(.15,1.25,max(comets.r,comets.b))));
	// Intermediate streaks frame the crown, with peak activity around the crossing.
	sky+=meteor(p,vec2(-.06,.468),vec2(-.57,-.29),t-.46,2.04,.97);
	sky+=meteor(p,vec2(.85,.28),vec2(-.48,-.32),t-1.19,2.27,.86);
	sky+=meteor_plume(p,vec2(-.305,.473),vec2(-.471,-.247),t-3.54,2.73,1.22,1);
	sky+=meteor_plume(p,vec2(-.27,.058),vec2(-.385,-.197),t-4.21,2.48,1.15,2);
	sky+=meteor_plume(p,vec2(.942,.103),vec2(-.401,-.192),t-3.45,2.48,1.14,3);
	sky+=meteor(p,vec2(-.014,.522),vec2(-.83,-.306),t-4.98,2.29,1.03);
	sky+=meteor(p,vec2(.845,.302),vec2(-.39,-.168),t-5.38,2.58,1.17);
	sky+=meteor(p,vec2(-.464,.089),vec2(-.304,-.19),t-6.06,1.94,.72);
	// Brief outer glints fill the dark gaps above the rim of the curtain.
	sky+=meteor(p,vec2(-.278,.427),vec2(-.264,-.146),t-4.49,1.67,.78);
	sky+=meteor(p,vec2(-.593,.282),vec2(-.207,-.123),t-4.33,1.89,.73);
	sky+=meteor(p,vec2(.569,.361),vec2(-.33,-.187),t-4.17,1.82,.81);
	sky+=meteor(p,vec2(.899,.393),vec2(-.296,-.146),t-4.32,2.21,.76);
	sky+=meteor(p,vec2(-.239,.139),vec2(-.325,-.148),t-4.97,1.91,.69);
	// A final distant pair over the quiet sky.
	sky+=meteor(p,vec2(-.31,.433),vec2(-.43,-.17),t-8.62,1.89,.67);
	sky+=meteor(p,vec2(.72,.23),vec2(-.31,-.16),t-11.17,1.58,.59);
	return sky*smoothstep(.38,.7,front)*smoothstep(.03,.16,v.y);
}
