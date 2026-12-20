shader_type spatial;
render_mode cull_disabled;
#define SILK
#include "drift.gdshaderinc"

void fragment(){
	float t=clamp(UV.y,0.,1.);
	float s=(UV.x-.5)/(.19+.18*t);
	float edge=smoothstep(.64,1.,max(abs(s),t));
	float mid=1.-smoothstep(.008,.045,abs(s));
	float vein=pow(.5+.5*cos(28.*s+sin(7.*t+pigment*5.)+s*4.*t),14.);
	float hair=pow(.5+.5*cos(84.*s+1.27*sin(9.*t+s)),12.);
	vec3 lip=mix(vec3(1.,.69,.76),vec3(1.,.91,.93),pigment);
	vec3 base=mix(vec3(.64,.054,.156)+pigment*pigment*vec3(.16,.28,.27),lip,smoothstep(.03,.94,t));
	base.gb*=(1.-(.24*mid+.17*vein+.07*hair)*sin(t*PI));
	base=mix(base,vec3(1.,.86,.87),.28*edge);
	vec3 silk=base*mix(vec3(1.),vec3(.97,.76,.83),wet);
	float light=abs(dot(NORMAL,normalize(mat3(VIEW_MATRIX)*sun)));
	float rim=pow(1.-min(1.,abs(dot(NORMAL,VIEW))),2.);
	vec3 transmitted=mix(vec3(1.05,.76,.86),vec3(.64,.46,1.),weather.z);
	EMISSION=silk*transmitted*(.4+.34*light+.18*rim)+.23*tint*base;
	ALBEDO=silk*.51;
	BACKLIGHT=silk*.29;
	ROUGHNESS=mix(.72,.33,wet);
	SPECULAR=mix(.19,.49,wet);
}
