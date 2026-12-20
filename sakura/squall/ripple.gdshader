shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform bool cinema = false;

uniform sampler2D mirror_map:filter_linear,repeat_disable;
uniform sampler2D heights:filter_linear,repeat_disable;
uniform vec4 weather;
uniform vec3 sun;
varying float progress;
varying float strength;
void vertex() {
	vec4 seed = INSTANCE_CUSTOM;
	float t = weather.x;

	float phase = fract(seed.x+.72*t*(.081+seed.y*.05));
	vec3 shift = vec3(0.,-7.4989-MODEL_MATRIX[3].y,0.);
	float visibility=1.-smoothstep(21.,49.,distance(CAMERA_POSITION_WORLD,MODEL_MATRIX[3].xyz));
	visibility*=smoothstep(.0,.06,-7.49-textureLod(heights,(MODEL_MATRIX[3].xz+209.)/418.,0.).r);
	float age=max(phase-.24,0.)/(.72*(.081+.05*seed.y));
	progress=.70*age/(1.+.32*age);
	strength = seed.w<0. ? visibility*(.128+.18*seed.z) : 0.;
	VERTEX = vec3(VERTEX.x,0.,VERTEX.y)*(.48+.26*seed.y)*step(.0001,strength)*step(.001,progress)*step(progress,1.)+shift;
}
void fragment() {
	float r = length(UV-.5)*2.;
	float p = progress;
	float width = min(.11,.008+.79*fwidth(r));
	float offset = min(abs(r-p*.86),abs(r-p*.61));
	float edge = 1.-smoothstep(width*.12,width,offset);
	ALBEDO = mix(vec3(1.55,1.04,1.08),vec3(.55,.63,1.28),weather.z);
	float glints = .72+.28*sin(UV.x*31.+UV.y*6.+p*8.);
	float fade=smoothstep(.01,.15,p)*(1.-smoothstep(.18,1.,p));
	ALPHA = edge*strength*glints*fade;
	if(cinema){
		vec2 q=UV-.5;
		float wobble=.006*sin(48.*q.x+6.*p)*cos(37.*q.y+2.*p);
		float u=r+wobble;
		float wave=min(abs(u-.86*p),abs(u-.61*p));
		float rim=exp(-wave/max(.009,.67*fwidth(r)));
		float trough=exp(-abs(wave-.016)*62.);
		float caustic=pow(.5+.5*cos(11.*q.x-6.*q.y+1.45*p),3.);
		ALBEDO=mix(vec3(.059,.018,.103),vec3(2.04,1.37,1.12),rim/(rim+.22*trough+.001));
		ALBEDO*=mix(vec3(1.),vec3(.19,.34,.62),weather.z);
		vec2 projected=(mat3(VIEW_MATRIX)*vec3(q.x,0.,-q.y)).xy;
		float sign_wave=u-.86*p;
		vec2 shift_uv=projected*clamp(sign_wave*61.,-1.,1.)*vec2(-.032,.071);
		vec3 reflected=texture(mirror_map,vec2(SCREEN_UV.x,1.-SCREEN_UV.y)+shift_uv).rgb;
		ALBEDO=mix(ALBEDO,reflected,.46);
		ALPHA=fade*strength*((.57+caustic)*rim+.59*trough)*glints;
	}
}
