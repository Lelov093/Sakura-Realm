// A small depression on the lake under each floating petal in the northern cove.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#define CONTACT
#include "../spring/wind.gdshaderinc"
#include "../spring/flight.gdshaderinc"

void fragment() {
	vec2 q=(UV-.5)*vec2(2.98,2.);
	q.x*=1.-.28*q.y;
	float r=length(q);
	float shadow=1.-smoothstep(.46,1.,r);
	float ring=exp(-abs(r-.93)*22.);
	float glint=ring*smoothstep(-.35,.81,dot(q,vec2(.68,.74)));
	vec3 c=mix(vec3(.081,.023,.093),vec3(1.72,1.12,1.09),glint);
	ALBEDO=mix(c,c*vec3(.45,.56,.9),weather.z);
	ALPHA=contact*(.38*shadow+.08*ring+.165*glint);
}
