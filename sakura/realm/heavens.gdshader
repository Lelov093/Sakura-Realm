shader_type sky;
render_mode use_half_res_pass;
uniform bool cinema = false;
uniform float festival_weight;
uniform sampler3D volume : repeat_enable,filter_linear;
uniform sampler2D noise_tex : repeat_enable,filter_linear_mipmap;
uniform float day;
uniform float warm;
uniform float night;
uniform vec3 sun;
uniform vec3 moon;
uniform float pulse;
uniform float meteor_time;
float hash(vec2 v){
	vec3 w=fract(vec3(v.xyx)*vec3(.1031,.11369,.13787));
	w+=dot(w,w.yzx+19.19);
	return fract((w.x+w.y)*w.z);
}
float stars(vec2 p,float seed){
	vec2 id=floor(p);
	float k=hash(id+seed);
	vec2 n=fract(p)-.18-.64*vec2(hash(id+9.+seed),hash(id-1.+seed));
	float d=dot(n,n);
	return smoothstep(.72,1.,k)*exp(-d*mix(135.,74.,k))*(.74+.26*sin(2.1*pulse+633.*k));
}
#include "res://sakura/realm/starfall.gdshaderinc"
vec3 cosmos(vec3 v){
	vec2 p=vec2(atan(v.x,-v.z),asin(clamp(v.y,-1.,1.)));
	vec2 q=mat2(vec2(.95,.31),vec2(-.31,.95))*(p-vec2(.18,.74));
	vec3 g=textureLod(noise_tex,q*vec2(.33,.64)+vec2(.71,.28),.0).rgb-.5;
	vec3 a=textureLod(noise_tex,q*vec2(1.47,2.36)+vec2(.24,.85),.0).rgb-.5;
	float h=q.y+.035*g.g+.052*sin(4.*q.x)+.019*a.b;
	float belt=exp(-abs(h)*12.);
	float dust=clamp(.46+g.r*.94+g.g*.58+a.r*.48+a.b*.48,.0,1.);
	float s=stars(p*104.,15.)*1.18+stars(p*220.,42.)*.38+stars(p*348.,82.)*(.52+1.25*belt);
	vec3 c=mix(vec3(.094,.159,.49),vec3(.485,.136,.57),smoothstep(-.35,.32,g.g+a.g*.42));
	c*=belt*dust*dust*1.95+smoothstep(.12,.4,g.r)*.069;
	c+=s*vec3(.73,.86,1.)*(.65+dust*.88);
	// A distant meteor with a cooling double wake.
	float travel=fract(meteor_time*.044+.271);
	float x=1.27-travel*3.7;
	float y=.54+.41*x-.16*x*x;
	float len=p.x-x;
	float offset=p.y-(.54+.41*p.x-.16*p.x*p.x);
	float f=smoothstep(.0,.16,travel)*(1.-smoothstep(.56,.81,travel));
	float a1=exp(-abs(offset)*700./(1.+max(.0,len)*1.95));
	float a2=exp(-abs(offset+max(.0,len)*.043)*625.);
	vec3 comet=mix(vec3(.15,.72,2.65),vec3(.61,.25,1.),clamp(len*2.2,.0,1.));
	c+=f*(festival>=0. ? 0. : 1.)*comet*((a1+.48*a2+.17*exp(-abs(offset)*88.))*exp(-max(.0,len)*5.9)*smoothstep(-.005,.001,len)
	+5.*exp(-length(p-vec2(x,y))*341.));
	return c;
}
float cloud_volume(vec3 p) {
	float body=textureLod(volume,p,0.).r;
	float bumps=textureLod(volume,p*2.7+vec3(.51,.0,.74),0.).r;
	float vapor=textureLod(volume,p*7.9+vec3(.01,.3,.69),0.).r;
	return body+.31*bumps+.115*vapor-.047;
}
vec4 cumulus(vec3 v,float ds){
	float y=v.y;
	vec3 acc=vec3(0.);
	float opacity=.0;
	if(y>.022 && y<.88){
		float light=pow(ds,4.);
		vec3 rim=mix(vec3(.067,.086,.202),vec3(1.55,1.54,1.97),day);
		vec3 shade=mix(vec3(.006,.012,.047),vec3(.19,.369,.808),day);
		rim=mix(rim,vec3(.68,.231,.262)+light*vec3(1.91,1.11,.43),warm);
		shade=mix(shade,vec3(.108,.081,.191)+light*vec3(.386,.187,.145),warm);
		if(cinema || festival_weight>.001){
			shade=mix(shade,vec3(.135,.298,.585),.59*day);
			rim+=vec3(.46,.21,.042)*warm;
		}
		float height=y+.15;
		vec3 origin=vec3(.14+pulse*.00082,.31,.75);
		vec3 dir=normalize(sun+vec3(.036,.37,.0));
		float threshold=.827+.053*night+smoothstep(.15,.8,y)*.126;
		for(int i=0; i<23; i++){
			float t=float(i)/22.;
			vec3 p=origin+v*((.21+.19*t)/height);
			p.y+=.028*t;
			float cloud=cloud_volume(p)-threshold-.163*pow(abs(t*2.-1.),2.);
			if(cloud>.0){
				float at_sun=cloud_volume(p+dir*.044)-threshold;
				float edge=clamp(.31+(cloud-at_sun)*3.8+.28*t,.0,1.);
				float backlit=smoothstep(.0,.32,cloud)*.55;
				float silver=1.-smoothstep(-.032,.084,at_sun);
				vec3 tint=mix(shade,rim,clamp(edge*.76+.26*silver-backlit,.0,1.));
				tint+=rim*light*.4*silver;
				float a=(1.-opacity)*min(1.,cloud*8.);
				acc+=tint*a;
				opacity+=a;
				if(opacity>.993) break;
			}
		}
	}
	return vec4(acc,opacity)*smoothstep(.022,.133,y)*(1.-smoothstep(.58,.88,y));
}
float body(vec3 p){
	float n=textureLod(volume,p,0.).r;
	n+=.31*textureLod(volume,p*2.7+vec3(.51,.0,.74),0.).r;
	n+=.115*textureLod(volume,p*7.9+vec3(.01,.3,.69),0.).r;
	return n+.052*textureLod(volume,p*17.2,0.).r-.073;
}
vec4 cloud_bank(vec3 v,float ds){
	float h=v.y;
	vec4 acc=vec4(0.);
	if(h>.045 && h<.84){
		vec3 origin=vec3(.142+pulse*.00082,.31,.75);
		float threshold=.874+.126*smoothstep(.15,.8,h);
		float amber=pow(ds,5.);
		vec3 dir=normalize(sun+vec3(.0,.3,.0));
		for(int i=0;i<24;i++){
			float t=float(i)/23.;
			vec3 p=origin+v*((.21+.19*t)/(h+.15));
			p.y+=.028*t;
			float cap=.163*pow(abs(t*2.-1.),2.);
			float tuft=textureLod(volume,p*24.6,0.).r-.5;
			float den=body(p)+tuft*.077-threshold-cap;
			if(den>0.){
				float near_d=body(p+dir*.009)-threshold-cap;
				float far_d=body(p+dir*.037)-threshold;
				float wrap=smoothstep(-.09,.1,den-far_d*.65-near_d*.5);
				float scattering=1.-smoothstep(-.066,.135,near_d+.32*far_d);
				float fac=clamp(-.255+.42*wrap+.135*scattering+.24*t+.47*smoothstep(-.013,.075,den-near_d)+tuft*.34,.0,1.);
				vec3 low=vec3(.073,.163,.436)+vec3(.17,.045,.082)*amber;
				vec3 mid=mix(vec3(.362,.47,1.04),vec3(1.53,.74,.9),amber*.84);
				vec3 high=vec3(1.65,1.48,1.55)+amber*vec3(.76,.24,.07);
				vec3 col=mix(mix(low,mid,smoothstep(.08,.7,fac)),high,smoothstep(.58,.99,fac));
				col+=vec3(.167,.052,.124)*scattering*(.46+amber);
				float a=(1.-acc.a)*(1.-exp(-den*9.75));
				acc+=vec4(col,1.)*a;
				if(acc.a>.995)break;
			}
		}
	}
	return acc*smoothstep(.045,.19,h)*(1.-smoothstep(.57,.84,h));
}
// Rounded cumulus turrets at different depths, lit by a second sample
// along the incident sunlight. Work in sky directions so the clouds
// retain their parallax-free shape when the camera moves.
float bank(vec3 p){
	float l=length((p-vec3(-.453,.594,-1.))*vec3(.63,1.21,.78))-.078;
	l=min(l,length((p-vec3(-.397,.643,-1.03))*vec3(.78,.91,1.))-.074);
	l=min(l,length((p-vec3(-.564,.573,-.96))*vec3(.84,1.,.9))-.052);
	l=min(l,length((p-vec3(-.299,.584,-1.04))*vec3(.56,1.,.86))-.045);
	l=min(l,length((p-vec3(-.679,.437,-1.01))*vec3(.61,1.06,.79))-.068);
	l=min(l,length((p-vec3(-.591,.421,-1.03))*vec3(.8,1.19,.92))-.054);
	float r=length((p-vec3(.548,.481,-1.))*vec3(.74,1.21,.84))-.066;
	r=min(r,length((p-vec3(.452,.425,-.98))*vec3(.61,1.,1.))-.042);
	r=min(r,length((p-vec3(.675,.54,-1.03))*vec3(.78,1.06,1.))-.056);
	r=min(r,length((p-vec3(.656,.317,-1.))*vec3(.71,1.18,.76))-.068);
	r=min(r,length((p-vec3(.571,.28,-.998))*vec3(.8,1.31,1.))-.056);
	r=min(r,length((p-vec3(.524,.423,-1.03))*vec3(.51,1.5,.947))-.047);
	l=min(l,length((p-vec3(-.48,.546,-1.02))*vec3(.49,1.39,.96))-.043);
	return -min(l,r);
}
float puff(vec3 p){
	vec3 st=p*1.66+vec3(.31,.745,.173);
	return bank(p)+.098*(body(st)-.67)+.03*(body(st*4.9)-.676)-.009;
}
vec4 billows(vec3 ray){
	vec4 layer=vec4(0.);
	if(ray.z<-.5 && ray.y>.126 && abs(ray.x)>.074){
		// Sample a common wind vector across both banks.
		vec3 v=ray/(-ray.z);
		vec3 drift=vec3(pulse*.00083,0.,0.);
		vec3 lit=normalize(vec3(sun.xy,-sun.z*.42));
		for(int i=0;i<24;i++){
			vec3 p=v*(.843+.014413*float(i))+drift;
			if(bank(p)<-.071)continue;
			float den=puff(p);
			if(den<=.0)continue;
			float a=1.-exp(-den*58.5);
			float atsun=puff(p+lit*.016);
			float bounce=puff(p+lit*.047);
			float vertical=p.y-(p.x>0. ? (mix(.339,.493,smoothstep(.38,.434,p.y))) : (mix(.449,.587,smoothstep(.47,.54,p.y))));
			float grad=smoothstep(-.067,.084,vertical-.18*(p.x-.55)*step(0.,p.x));
			float exposure=.35*grad+.65*smoothstep(-.022,.064,(den-atsun)*.94-.49*bounce);
			float edge=1.-smoothstep(-.032,.006,atsun);
			vec3 shade=mix(vec3(.179,.267,.673),vec3(.592,.543,1.083),smoothstep(.12,.7,exposure));
			vec3 top=mix(vec3(1.38,1.22,1.32),vec3(1.96,1.36,1.06),smoothstep(-.35,.7,p.x*clamp(2.*sun.x,-1.,1.)));
			vec3 col=mix(shade,top,smoothstep(.56,.89,exposure));
			col+=vec3(.243,.065,.054)*edge+.06*vec3(.91,.08,.61)*sin(68.*p.y+p.x*52.);
			layer+=vec4(col,1.)*a*(1.-layer.a);
			if(layer.a>.99)break;
		}
	}
	return layer;
}

uniform float spring;
uniform float evening;
void sky(){
	vec3 v=EYEDIR;
	float h=clamp(v.y,0.,1.);
	float ds=max(.0,dot(sun,v));
	float dm=max(.0,dot(moon,v));
	float east=pow(ds,3.);
	if(AT_HALF_RES_PASS){
		vec4 cloud=vec4(0.);
        if(spring<.999)cloud=cumulus(v,ds);
        if(spring>.001){
            vec4 thin=cloud_bank(v,ds)*.407;
            vec4 puff_layer=billows(v);
            cloud=mix(cloud,thin*(1.-puff_layer.a)+puff_layer,spring);
        }
		COLOR=cloud.rgb;
		ALPHA=cloud.a;
	} else {
	vec3 up=mix(vec3(.003,.004,.023),vec3(.012,.062,.344),day);
	vec3 down=mix(vec3(.087,.132,.316),vec3(.534,.839,1.44),day);
	up=mix(up,vec3(.053,.054,.178),warm*(1.-smoothstep(.27,.67,h)));
	down=mix(down,vec3(1.51,.436,.353),warm);
	vec3 c=mix(down,up,pow(smoothstep(.02,.805,h),.32));
	c+=vec3(.147,.023,.068)*warm*exp(-abs(h-.24)*5.);
	c+=day*pow(ds,7.)*vec3(.31,.28,.20);
	c+=warm*vec3(.716,.265,.115)*east*exp(-h*2.4);
	if(cinema || festival_weight>.001){
		// High wind-stretched cirrus above the cumulus layer.
		vec2 q=v.xz/(.15+h);
		vec3 warp=textureLod(noise_tex,q*.068+vec2(.41,.23),0.).rgb-.5;
		float high=textureLod(noise_tex,q*vec2(.051,.249)+.048*warp.rg+vec2(pulse*.00041,.38),0.).g;
		float streak=smoothstep(.51,.88,high+warp.b*.48)*smoothstep(.06,.32,h);
		float band=exp(-pow(abs(h-.152)*6.1,2.));
		float amber=pow(max(0.,dot(v,normalize(vec3(-.47,.182,.93)))),13.)*warm;
		c*=mix(vec3(1.),vec3(.57,.945,1.19),day*(1.-warm)*smoothstep(.08,.62,h));
		c*=mix(vec3(1.),mix(vec3(.86,.92,1.02),vec3(.81,.81,1.12),warm),max(float(cinema),festival_weight));
		c=mix(c,vec3(.87,1.07,1.38),.24*streak*day);
		c+=warm*band*vec3(.44,.136,.04)+amber*vec3(.89,.43,.116)*(.26+band+.64*streak);
		c+=night*vec3(.021,.027,.079)*streak*max(float(cinema),festival_weight);
	}
	vec3 sky_glow=vec3(0.);
	float quiet=festival<0. ? 0. : night*festival_visibility(festival);
	if(night>.001 && h>.04){
		c*=mix(vec3(1.),vec3(.41,.61,.68),quiet);
		c+=night*smoothstep(.046,.26,h)*cosmos(v)*(1.-.786*quiet);
		if(quiet>0.) sky_glow=night*starfall(v,festival);
	}
	c+=vec3(.31,.49,1.)*night*(1.-festival_weight)*(pow(dm,19.)*.19+pow(dm,473.)*.53+smoothstep(.99974,.99982,dm)*4.);
	float coverage=HALF_RES_COLOR.a;
	// The bright nuclei shine through thin clouds as the wakes pass behind them.
	float transmission=1.-coverage*mix(1.,.32,smoothstep(.012,.67,max(sky_glow.b,sky_glow.r)));
	c=c*(1.-coverage)+HALF_RES_COLOR.rgb*mix(vec3(1.),vec3(.34,.48,.64),quiet)+sky_glow*transmission;
	c+=min(sky_glow,vec3(.27))*coverage*(1.-coverage)*.94;
	vec3 disc=mix(vec3(1.,.88,.67),vec3(1.,.34,.1),warm);
	c+=disc*smoothstep(-.06,.061,sun.y)*(1.-coverage*.67)*(pow(ds,63.)*.32+pow(ds,520.)*1.35+pow(ds,5200.)*2.46+smoothstep(.99978,.99984,ds)*9.);
	vec3 ordinary=c;
    if(spring>.001){
c=mix(vec3(.134,.44,1.09),vec3(.027,.174,.81),smoothstep(.0,.39,h));
		c=mix(c,vec3(.011,.037,.303),smoothstep(.23,.68,h));
		vec3 streak=v*vec3(.54,1.27,1.)+vec3(.3,pulse*.00035,.6);
		float wisp=body(streak+.03*body(streak*.6));
		c=mix(c,vec3(.71,.56,1.23),.35*smoothstep(.696,.98,wisp)*smoothstep(.05,.24,h));
		c=c*(1.-HALF_RES_COLOR.a)+HALF_RES_COLOR.rgb;
		c+=vec3(.115,.065,.038)*pow(ds,17.)+vec3(2.7,1.6,.87)*pow(ds,78.);
		// Forward scattering in the gaps between illuminated banks, in angular sky space.
		vec3 axis=normalize(cross(sun,vec3(0.,1.,0.)));
		float az=atan(dot(v,cross(sun,axis)),dot(v,axis));
		float beams=body(vec3(.11,az*.96,.47+pulse*.001));
		c+=vec3(.92,.492,.16)*smoothstep(.47,.98,beams)*pow(ds,19.)*.426;

    }
    c=mix(ordinary,c,spring);
	if(evening>.001){
		vec3 base_sky=c;
// Twilight in the sightline beyond the eastern foothills. Use the same
    // sky evaluation on the main and mirror cameras.
    float high_air=smoothstep(.154,.505,h);
    float key=pow(max(.0,dot(v,normalize(vec3(-.51,.223,.94)))),17.);
    float cloud=clamp(coverage,0.,1.);
    vec3 violet=mix(vec3(.334,.122,.458),vec3(.019,.096,.458),high_air);
    float left_bank=smoothstep(-.63,.5,v.x);
    c=mix(c,violet,high_air*(.63+.257*left_bank)*(1.-.82*cloud));
    c*=mix(vec3(1.,.96,1.),vec3(.65,.68,1.08),high_air*left_bank*cloud);
    float glow=exp(-abs(h-.241)*9.)*(.24+.76*key);
    c+=vec3(.74,.217,.062)*glow*(.22+.78*cloud);
    c+=vec3(.47,.088,.012)*key*(.23+.54*cloud*(1.-cloud));
    c+=vec3(.75,.273,.075)*pow(key,6.)*(1.-.83*cloud);
    c*=1.-vec3(.015,.22,.27)*key;

		c=mix(base_sky,c,evening*smoothstep(-.28,.56,v.z));
	}
	COLOR=c;
	}
}
