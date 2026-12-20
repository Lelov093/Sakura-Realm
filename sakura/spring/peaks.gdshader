shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform vec3 sun;
varying vec3 pos;
varying vec3 radial;
void vertex(){VERTEX.y*=mix(.47,.882,smoothstep(0.,3.,UV.x));pos=VERTEX; radial=NORMAL;}
uniform float festival_weight;
uniform vec3 star_cast;
uniform float dusk;
uniform float evening;
uniform float blue_hour;
void fragment(){
	float k=UV.x/3.;
	vec3 p=pos*.00153;
	vec2 st=vec2(atan(p.z,p.x)*.93,p.y*.9);
	vec3 a=textureLod(grain,st*vec2(4.,1.2)+p.xz*.03,0.).rgb-.5;
	vec3 b=textureLod(grain,st*vec2(16.,9.)+a.rg*.01,0.).rgb-.5;
	float light=smoothstep(-.46,.85,dot(normalize(radial),sun)+.49*a.g+.31*b.g);
	float air=1.-smoothstep(-4.,25.+k*97.,pos.y+a.r*15.+b.r*6.);
	vec3 stone=mix(vec3(.031,.093,.28),vec3(.065,.193,.565),light);
	stone*=1.+.32*a.r+.21*b.r;
	vec3 ridge=mix(stone,vec3(.088,.291,.821),.69*k+.075*a.b);
	vec3 mist=mix(vec3(.073,.237,.635),vec3(.267,.62,1.21),k);
	float veil=exp(-abs(pos.y-11.-UV.x*8.+a.r*9.)*.083);
	ALBEDO=mix(ridge,mist,clamp(.812*air+.48*veil,.0,.94));
    float lane=pow(max(.0,dot(normalize(pos),normalize(vec3(-.51,.223,.94)))),8.);
    vec3 rock=mix(vec3(.085,.068,.211),vec3(.348,.241,.463),light*.32+k*.68);
    rock*=1.+.29*a.r+.17*b.r;
    rock+=vec3(.3,.156,.099)*lane;
    vec3 haze=mix(vec3(.321,.194,.37),vec3(.774,.45,.55),k);
    ALBEDO=mix(ALBEDO,mix(rock,haze,clamp(.64*air+.38*veil,.0,.91)),evening*smoothstep(-.3,.52,normalize(pos).z));
    ALBEDO*=mix(vec3(1.),vec3(.081,.115,.287),blue_hour);
    if(festival_weight>.001){
        vec3 previous=ALBEDO;
        float day=0.;
        float warm=0.;
        bool cinema=true;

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
	vec3 night_rock=mix(dark,sunlit,slope*.78)*(1.+.32*texture1.r+.21*texture2.r);
	night_rock=mix(night_rock,snow_high,snow*(.29+.66*slope));
	night_rock=mix(night_rock,far_color,.13+.43*k+.075*texture1.b);
	float face=pow(max(0.,dot(sun,normalize(pos-CAMERA_POSITION_WORLD))),6.);
	if(cinema){
		float gold=pow(max(0.,dot(normalize(pos-CAMERA_POSITION_WORLD),normalize(vec3(-.47,.182,.93)))),15.)*warm;
		float night_ridge=smoothstep(.24,.72,slope+texture2.r*.6)*smoothstep(.01,.8,k);
		night_rock*=vec3(.78,.84,1.02)*(.92+.13*night_ridge);
		night_rock+=night_ridge*vec3(.39,.14,.058)*warm;
		night_rock+=gold*vec3(.65,.239,.086)*(.12+.66*k);
		foglight+=gold*vec3(.73,.35,.164);
		valley*=1.21;
	}
	// Raking light picks up the near-facing facets, then falls off into haze.
	float dx=normalize(pos-CAMERA_POSITION_WORLD).x-.09-.84*star_cast.x;
	float sweep=star_cast.y*exp(-6.5*dx*dx);
	night_rock+=vec3(.015,.074,.125)*sweep*(.09+.71*slope+.19*texture2.r)*smoothstep(.0,132.,pos.y);
	foglight+=vec3(.012,.057,.085)*sweep;
	ALBEDO=mix(night_rock,foglight,clamp(fog*.53+valley*.83+face*warm*.28,0.,.96));

        ALBEDO=mix(previous,ALBEDO,festival_weight);
    }
}
