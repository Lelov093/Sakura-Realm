shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform bool shrubs=false;
varying vec3 at;
varying vec3 local;
void vertex(){
	at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	local=VERTEX;
	if(shrubs) VERTEX+=NORMAL*(.096*sin(at.z*11.+at.x*19.)+.04*sin(at.y*21.));
}
void fragment(){
	vec2 st=(at.xz+at.y*vec2(-.521,.77));
	vec3 f=texture(grain,st*.35).rgb;
	vec3 h=texture(grain,st*1.26).rgb;
	vec3 speck=texture(grain,st*.101).rgb;
	float hue=smoothstep(.28,.76,.42*f.g+.4*h.r+.18*f.r);
	float mist=.6*f.r+.25*h.g+.15*speck.r;
	float moss=smoothstep(.41,.58,mist*.75+speck.b*.21+local.y*.23);
	vec3 base=COLOR.rgb*vec3(.71,.77,.91)*(.5+f.r*.36+hue*.22);
	vec3 top=mix(vec3(.066,.132,.029),vec3(.36,.427,.093),hue);
	if(shrubs){
		base=COLOR.rgb*(.42+.7*hue+floor(f.r*5.)*.09)*mix(.31,1.,smoothstep(-.51,.82,local.y));
	}else{
		base=mix(base,top,moss*smoothstep(.09,.52,at.y));
	}
	ALBEDO=base*(.72+.42*smoothstep(-.15,.65,local.y));
	ROUGHNESS=.98;
}
