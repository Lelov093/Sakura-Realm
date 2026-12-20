shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
varying vec3 world;
varying vec3 outward;

void vertex(){
	world=VERTEX;
	outward=NORMAL;
}

void fragment(){
	vec3 c=COLOR.rgb;
	vec3 face=abs(outward);
	vec2 q=vec2(face.x>face.z?world.z:world.x,world.y);
	if(face.y>.72) q=world.xz;
	bool wood=c.r>c.b*1.2;
	bool brass=c.r>.46 && c.g>.156 && c.b<.16;
	vec2 v=wood?q*vec2(.185,2.12):q*1.28;
	vec3 dust=texture(grain,q*.29).rgb-.5;
	vec3 patina=texture(grain,v+vec2(.12,.049)*dust.rg).rgb-.5;
	float pore=texture(grain,q*5.5).b-.5;
	float band=sin(153.*q.y+patina.g*17.+2.*dust.b)*(1.-smoothstep(3.,9.,length(VERTEX)));
	float fleck=.32*patina.g+.4*dust.b+.41*pore;
	ALBEDO=c*(1.+fleck+(wood?.053*band:.0));
	ROUGHNESS=clamp((brass?.38:(wood?.59:.9))+.27*patina.r,.23,.97);
	METALLIC=brass?.52:0.;
	EMISSION=c*(brass?.185:.045);
}
