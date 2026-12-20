shader_type spatial;
render_mode cull_disabled;
#define SILK

#include "wind.gdshaderinc"


#include "flight.gdshaderinc"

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
	EMISSION+=silk*vec3(.26,.21,.38)*sky_fill.z*festival_weight*(.31+.43*light+.26*rim);
    ALBEDO=silk*.51;
	BACKLIGHT=silk*.29;
	vec3 p=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz;
	float lit=shaft_light(p)*(1.-wet);
	float film=clamp(.24+.36*t+.34*edge+.23*rim-.11*vein-.17*mid,0.,1.);
	float ray=lit*(.42+.58*light)*film;
	EMISSION*=.874+.117*lit;
	EMISSION+=vec3(1.5,.747,.28)*ray;
	BACKLIGHT+=vec3(.35,.171,.113)*ray;
	ALPHA=1.-(.057+.132*film+.187*ray)*(1.-wet);
	ROUGHNESS=mix(.72,.33,wet);
	SPECULAR=mix(.19,.49,wet);
}
