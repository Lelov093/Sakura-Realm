shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float evening;
varying vec3 p;
uniform float breeze;

#include "wind.gdshaderinc"



#include "pendulum.gdshaderinc"



void vertex(){ p=VERTEX; VERTEX=hanging(p,UV.x,breeze); }
void fragment(){
	float y=p.y;
	float fiber=.96+.042*sin(y*284.+sin(11.*p.x)*.39)+.018*cos(421.*y+.7*sin(96.*p.x));
	if(COLOR.g>.5) {
		vec2 q=vec2(p.x-13.34,y-1.8);
		float r=length(q*vec2(1.006,1.));
		ALBEDO=mix(vec3(1.45,.819,.433), vec3(1.02,.315,.123), smoothstep(.03,.73,r))*fiber;
	} else {
		float r=abs(y-2.32)*4.25;
		ALBEDO=mix(vec3(1.53,.724,.334),vec3(.958,.198,.058),smoothstep(.017,.96,r))*fiber;
	}
	ALBEDO*=1.+evening*.75;
}
