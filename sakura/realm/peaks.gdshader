shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform bool cinema = false;
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform float day;
uniform float warm;
uniform vec3 sun;
uniform vec3 star_cast;
varying vec3 pos;
varying vec3 radial;
void vertex(){pos=VERTEX;radial=NORMAL;}
void fragment(){
	float k=UV.x/3.;
	vec3 p=pos*.00153;
	vec2 st=vec2(atan(p.z,p.x)*.93,p.y*.9);
	vec3 texture1=textureLod(grain,st*vec2(4.,1.2)+p.xz*.03,0.).rgb-.5;
	vec3 texture2=textureLod(grain,st*vec2(16.,9.)+texture1.rg*.01,0.).rgb-.5;
	float side=dot(normalize(radial),sun);
	float slope=smoothstep(-.34,.67,side+.28*texture1.g+texture2.g*.25);
	float snow=smoothstep(142.,192.,pos.y+UV.y*55.+texture1.g*49.+texture2.b*43.);
	float fog=1.-smoothstep(-10.,36.+k*46.,pos.y+texture1.r*15.);
	float valley=.34*exp(-abs(pos.y-9.-UV.x*7.+texture1.r*10.)*.133);
	vec3 far_color=mix(vec3(.047,.081,.224),vec3(.268,.459,.836),day);
	vec3 dark=mix(vec3(.008,.023,.063),vec3(.036,.081,.184),day);
	vec3 sunlit=mix(vec3(.043,.063,.155),vec3(.198,.306,.537),day);
	vec3 snow_high=mix(vec3(.148,.172,.31),vec3(1.28,1.04,1.07),day);
	vec3 foglight=mix(vec3(.079,.143,.34),vec3(.74,.818,1.),day);
	dark=mix(dark,vec3(.096,.064,.182),warm);
	sunlit=mix(sunlit,vec3(.397,.19,.296),warm);
	far_color=mix(far_color,vec3(.68,.358,.53),warm);
	foglight=mix(foglight,vec3(1.21,.554,.596),warm);
	vec3 rock=mix(dark,sunlit,slope*.78)*(1.+.32*texture1.r+.21*texture2.r);
	rock=mix(rock,snow_high,snow*(.29+.66*slope));
	rock=mix(rock,far_color,.13+.43*k+.075*texture1.b);
	float face=pow(max(0.,dot(sun,normalize(pos-CAMERA_POSITION_WORLD))),6.);
	if(cinema){
		float gold=pow(max(0.,dot(normalize(pos-CAMERA_POSITION_WORLD),normalize(vec3(-.47,.182,.93)))),15.)*warm;
		float ridge=smoothstep(.24,.72,slope+texture2.r*.6)*smoothstep(.01,.8,k);
		rock*=vec3(.78,.84,1.02)*(.92+.13*ridge);
		rock+=ridge*vec3(.39,.14,.058)*warm;
		rock+=gold*vec3(.65,.239,.086)*(.12+.66*k);
		foglight+=gold*vec3(.73,.35,.164);
		valley*=1.21;
	}
	// Raking light picks up the near-facing facets, then falls off into haze.
	float dx=normalize(pos-CAMERA_POSITION_WORLD).x-.09-.84*star_cast.x;
	float sweep=star_cast.y*exp(-6.5*dx*dx);
	rock+=vec3(.015,.074,.125)*sweep*(.09+.71*slope+.19*texture2.r)*smoothstep(.0,132.,pos.y);
	foglight+=vec3(.012,.057,.085)*sweep;
	ALBEDO=mix(rock,foglight,clamp(fog*.53+valley*.83+face*warm*.28,0.,.96));
}
