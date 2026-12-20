shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

#include "drift.gdshaderinc"

void fragment() {
	float rib = smoothstep(.00,.21,abs(UV.x-.5));
	float gradient = .7+.46*UV.y;
	vec3 pink = mix(vec3(.92,.49,.62),vec3(1.05,1.16,1.08),rib);
	ALBEDO = tint*gradient*pink;
}
