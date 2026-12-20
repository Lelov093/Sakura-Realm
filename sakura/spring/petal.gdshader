shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;


#include "wind.gdshaderinc"


#include "flight.gdshaderinc"

void fragment() {
	float rib = smoothstep(.00,.21,abs(UV.x-.5));
	float gradient = .7+.46*UV.y;
	vec3 pink = mix(vec3(.92,.49,.62),vec3(1.05,1.16,1.08),rib);
	vec3 p=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz;
	float k=shaft_light(p);
	float t=smoothstep(.21,.96,UV.y);
	float thin=.28+.44*t+.28*rib;
	float through=k*thin;
	vec3 tissue=tint*gradient*pink;
	ALBEDO=tissue*(.86+.17*k)+vec3(1.32,.742,.273)*through;
	ALPHA=.926-.191*through;
}
