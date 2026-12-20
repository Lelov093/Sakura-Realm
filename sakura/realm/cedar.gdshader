shader_type spatial;
render_mode cull_disabled,specular_disabled;
uniform bool cinema = false;
uniform float shore;
uniform sampler2D atlas:source_color,filter_linear_mipmap;
uniform vec3 mist;
varying float seed;
varying float value;
varying vec2 local;
void vertex(){
	local=UV;
	seed=INSTANCE_CUSTOM.y;
	if(cinema)VERTEX.y*=mix(1.,.87+.13*seed,shore);
	value=(.3+INSTANCE_CUSTOM.y*.8)*(.64+VERTEX.y*.35);
	UV=(UV+vec2(INSTANCE_CUSTOM.x,step(.33,INSTANCE_CUSTOM.z)))*.5;
}
void fragment(){
	vec4 c=texture(atlas,UV);
	if(cinema && shore>.5){
		float h=local.y;
		float x=abs(local.x-.5);
		float needle=sin(h*87.+seed*24.)*.025+sin(h*143.+seed*39.)*.019;
		float taper=(.023+.39*pow(h,.86)+needle)*(.84+.28*seed);
		if(x>taper*(.74+.39*c.a) && x>.014)discard;
	}else if(c.a<.42 && abs(local.x-.5)>.23*smoothstep(.16,.85,local.y))discard;
	ALBEDO=(vec3(.038,.083,.165)+c.rgb*.12)*value;
	EMISSION=vec3(.021,.032,.062);
	if(cinema){
		ALBEDO*=1.-.82*shore;
		EMISSION=mix(EMISSION,mist*(.68+.23*seed+.22*local.y+.092*c.a),shore);
	}
	ROUGHNESS=1.;
}
