uniform float clock;
uniform float night;
uniform float gust;
uniform vec3 sun = vec3(.79,.49,-.31);

// The same spatial field drives both the wood and its flowers.
vec3 swing(vec3 p) {
	float sway = smoothstep(8.,44.,p.y + length(p.xz)*.24);
	float wave = sin(clock*1.33 + dot(p,vec3(.148,.08,.13)));
	float ripple = sin(clock*2.21 + dot(p,vec3(.19,-.14,.27)));
	return vec3(wave+.6*ripple-1.12, .27*ripple, .43*wave)*sway*(.125+.29*gust);
}
