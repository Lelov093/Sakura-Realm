shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform sampler2D grain:filter_linear_mipmap, repeat_enable;
varying vec3 pos;
void vertex(){pos=VERTEX;}
uniform float dusk;
uniform float sunset;
void fragment(){
	vec2 uv=pos.xz*.005;
	if(pos.y < -7.50)discard;
	float mist=texture(grain,uv).g-.5;
	float d=length(pos.xz);
	float base=1.-smoothstep(-4.,7.,pos.y+mist*3.5);
	float fade=smoothstep(245.,361.,d);
	ALBEDO=mix(vec3(.044,.125,.406),vec3(.094,.272,.701),.34*fade+.64*base+.15*mist);
    ALBEDO=mix(ALBEDO,mix(vec3(.114,.082,.209),vec3(.242,.157,.312),base),sunset);
    ALBEDO*=mix(vec3(1.),vec3(.081,.115,.287),dusk);
}
