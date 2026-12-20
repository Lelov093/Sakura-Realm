shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 weather;
uniform vec3 sun;
uniform float fall_clock;
uniform vec3 star_cast;
uniform bool film_lens=false;
varying vec4 petal;
varying float coc;

void vertex() {
	vec4 seed = INSTANCE_CUSTOM;
	vec3 base = MODEL_MATRIX[3].xyz;
	float t = weather.x;
	float w = weather.y;
	float a = seed.y*TAU+.6*t*(1.06+seed.z*.73);
	vec3 path = base*4.+vec3(w*(.43+.37*seed.x)+.15*sin(a),-.30*fall_clock+.13*sin(1.48*a),w*.09+.21*cos(a));
	vec3 d = mod(path-CAMERA_POSITION_WORLD+2.,4.)-2.;
	float r = length(d);
	vec3 p = CAMERA_POSITION_WORLD+d;
	float turn = 1.26*sin(a)+.49*cos(1.7*a)-.99;
	float c = cos(turn), s = sin(turn);
	float tilt = abs(cos(a*.86));
	float size = .028+seed.w*.019;
	vec2 v = VERTEX.xy*vec2(.52+.48*tilt,1.);
	vec2 xy = vec2(v.x*c-v.y*s,v.x*s+v.y*c);
	vec4 cam = VIEW_MATRIX*vec4(p,1.);
	// Compress the angular size of very close, out-of-focus petals.
	if(film_lens){
		float angular=size*abs(PROJECTION_MATRIX[1][1])/max(.12,-cam.z);
		size*=inversesqrt(1.+pow(angular/.068,2.));
	}
	cam.xy += xy*size;
	POSITION = PROJECTION_MATRIX*cam;
	coc = 1.-smoothstep(.34,1.96,r);
	float rim = max(abs(d.x),max(abs(d.y),abs(d.z)));
	float alpha = smoothstep(.27,.70,-cam.z)*(1.-smoothstep(1.49,1.97,r));
	if(film_lens){
		alpha*=mix(.48,1.,smoothstep(.44,1.23,-cam.z));
		coc*=.82;
	}
	alpha *= (.44+.29*weather.w)*(1.-smoothstep(1.75,1.999,rim));
	float warm = max(0.,dot(sun,normalize(d+vec3(.0001))));
	vec3 day = vec3(1.41,.231,.57)+vec3(.91,.44,.24)*(warm+.43*tilt);
	vec3 night = vec3(.855,.21,.65)+vec3(.31,.21,.42)*tilt;
	float glint=star_cast.y*smoothstep(.41,.98,tilt);
	petal = vec4(mix(day,night,weather.z)+mix(vec3(.19,.63,1.04),vec3(1.16,.45,.52),tilt)*glint,alpha*(1.-.29*star_cast.z));
}

void fragment(){
	// Soft circle of confusion increases as a petal comes past the focal plane.
	vec2 uv = (UV-.5)*2.;
	uv.x += .08*sin(uv.y*3.45)+.034;
	float notch = .115*max(.0,1.-abs(uv.x)*7.)*smoothstep(.22,.48,uv.y);
	float width = .414+.183*uv.y;
	float edge = length(vec2(uv.x/max(.05,width),uv.y/.67))+notch;
	float alpha = 1.-smoothstep(.76-.39*coc,1.03+.31*coc,edge);
	float fold = abs(uv.x+.08*sin(uv.y*3.45));
	float sheen = smoothstep(-.55,.63,uv.y)*.63+.37*min(1.,fold*4.87);
	ALBEDO = petal.rgb*mix(vec3(.67,.21,.41),vec3(1.12,1.34,1.22),sheen);
	ALPHA = alpha*petal.a;
}
