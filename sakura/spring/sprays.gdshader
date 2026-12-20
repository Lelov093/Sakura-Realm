
shader_type spatial;
render_mode cull_disabled,specular_disabled;

#include "wind.gdshaderinc"



#include "bough.gdshaderinc"



uniform bool cinema=false;
varying vec3 orientation;
void vertex() {
	orientation=NORMAL;
	float distal=1.-smoothstep(3.,11.9,VERTEX.y);
	float delay=clock-.105-.06*distal;
	float breath=passing_wind(VERTEX.xz,delay);
	float tremor=sin(delay*1.84+VERTEX.z*.38+.33*VERTEX.x);
	float wake=sin(delay*2.93+VERTEX.z*.87)*passing_wind(VERTEX.xz,delay-.68);
	vec3 tip=vec3(.013,-.006,.009)*tremor+vec3(.034,-.006,.007)*(breath+.22*wake);
	VERTEX+=mix(swing(VERTEX),tip,distal);
}
uniform float dusk;
void fragment() {
	float sunlit=.3+.7*abs(dot(normalize(orientation),sun));
	vec3 base=COLOR.rgb;
	if(UV.x < -4.){
		float a=-UV.x-5.;
		float y=UV.y;
		vec2 cell=vec2(8.*a,y*53.+.17*sin(a*TAU));
		float hash=fract(sin(dot(floor(cell),vec2(137.31,23.62)))*2714.74);
		vec2 local=fract(cell)-.5;
		local.y+=.32*(hash-.5)+local.x*.18;
		float pore=(1.-smoothstep(.42,.95,length(local*vec2(2.5,12.))))*smoothstep(.38,.81,hash);
		float ring=pow(.5+.5*sin(379.*y+3.*sin(26.*y)+1.7*sin(a*TAU)+.37*sin(143.*y)),9.);
		float line=sin(a*TAU*16.+sin(42.*y))*.13+.081*sin(a*TAU*37.+y*61.);
		vec3 wood=mix(vec3(.081,.021,.025),vec3(.32,.103,.049),clamp(.44+.29*sin(17.*y+sin(4.*y)+a*TAU)+line,0.,1.));
		wood+=vec3(.42,.29,.135)*(.60*pore+.083*ring);
		float rim=pow(1.-abs(dot(VIEW,NORMAL)),3.);
		EMISSION=wood*(.26+.33*sunlit+rim*.58)*(1.-night*.64);
		ALBEDO=wood;
		if(cinema){
			float fine=sin(a*TAU*12.+2.4*sin(97.*y+sin(a*TAU*3.)))+.42*sin(102.*a+423.*y);
			float lip=pow(.5+.5*cos(a*TAU*21.+1.5*sin(83.*y)),8.);
			ALBEDO*=.83+.11*fine+.18*lip;
			EMISSION*=.68+.099*fine;
			EMISSION+=vec3(.096,.049,.027)*(lip*.52+.52*pore+rim*.61)*sunlit;
		}
	} else if(UV.x>6.){
		float t=UV.y;
		float s=UV.x-8.;
		float seam=smoothstep(.69,.97,abs(s));
		vec3 mantle=mix(vec3(.54,.026,.116),vec3(1.27,.52,.724),smoothstep(.11,.91,t));
		mantle*=1.-.32*seam-.09*pow(.5+.5*cos(24.*s+t*5.),6.);
		mantle=mix(vec3(.18,.11,.029),mantle,smoothstep(.06,.34,t+.086*abs(s)));
		ALBEDO=mantle*.43;
		EMISSION=mantle*(.26+.43*sunlit);
		BACKLIGHT=mantle*.29;
	} else if(UV.x>2.){
		float x=abs(UV.x-4.);
		float t=UV.y;
		float mid=1.-smoothstep(.01,.063,x);
		float ribs=pow(.5+.5*cos(54.*t-6.*x-1.8*x*x),14.);
		vec3 green=mix(vec3(.086,.093,.016),vec3(.41,.426,.068),.17+.46*t+.32*x);
		green+=vec3(.37,.28,.049)*(mid+.27*ribs);
		if(cinema){
			float side=sin(t*141.+sin(89.*x+t*22.)*.4-32.*x);
			green*=mix(vec3(.37,.717,.79),vec3(.85,1.,.84),x)*(.92+.051*side);
			BACKLIGHT=green*.36;
		}
		ALBEDO=green*.59;
		EMISSION=green*(.32+.387*sunlit)*(1.-.68*night);
	} else if(UV.x > -1.5){
		float t=UV.y;
		float s=UV.x;
		float veins=pow(.5+.5*cos(33.*s*(.68+.32*t)+sin(5.*t+s*3.)*.61),15.);
		float mid=1.-smoothstep(.0,.034,abs(s));
		float blush=smoothstep(.04,.87,t);
		base=mix(vec3(.73,.037,.16),vec3(1.63,.83,.99),blush);
		float fine=pow(.5+.5*cos(94.*s+2.*sin(t*10.+s*4.)),10.);
		base.gb*=1.-(.17*veins+.23*mid+.076*fine)*sin(3.14*t);
		base+=vec3(.36,.34,.28)*smoothstep(.85,1.,t)*(.34+.66*sunlit);
		float glow=pow(1.-min(1.,abs(dot(NORMAL,VIEW))),2.);
		base+=vec3(.29,.133,.175)*glow;
		base*=COLOR.r*(.52+.63*sunlit);
		EMISSION=base*mix(vec3(.74,.64,.69),vec3(.92,.51,.92),night);
		ALBEDO=base*.35;
		if(cinema){
			float ribs=cos(48.*s+4.*t*s+sin(7.*t+s*6.)+sin(t*7.));
			float stria=sin(159.*s+2.*sin(9.*t+3.*s)+1.95*ribs);
			float lip=smoothstep(.72,1.,max(t,abs(s)));
			float fold=.5+.5*sin(s*3.8+orientation.z*3.+.56*t);
			float heart=1.-smoothstep(.07,.54,t+.048*ribs);
			vec3 tissue=mix(vec3(1.,.52,.67),vec3(1.,1.02,1.03),1.-heart);
			tissue*=.762+.235*fold+.046*ribs+.024*stria;
			EMISSION*=tissue*.83;
			ALBEDO*=tissue*1.16;
			EMISSION+=vec3(.263,.139,.102)*lip*(.6+.4*sunlit);
			BACKLIGHT=base*vec3(.38,.26,.28);
		}
	} else {
		ALBEDO=base;
		EMISSION=base*(.19+smoothstep(.32,.91,base.r)*.82)*sunlit;
	}
	ROUGHNESS=.93;
    EMISSION*=mix(vec3(1.),vec3(.17,.21,.45),dusk);
}
