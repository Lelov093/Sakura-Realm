shader_type spatial;
render_mode cull_disabled,specular_disabled;

#include "wind.gdshaderinc"



#include "bough.gdshaderinc"



varying vec3 site;
varying vec4 rand;
void vertex(){
	site=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	rand=INSTANCE_CUSTOM;
	vec3 v=swing(site)+vec3(petal_motion(site,rand.y),0.);
	VERTEX+=inverse(mat3(MODEL_MATRIX))*v;
}
#include "../stars/wash.gdshaderinc"
uniform float dusk;
uniform float afternoon;
void fragment(){
	float east=smoothstep(-31.,31.,site.x-5.-.49*(site.y-26.));
	float t=clamp(.93*rand.x+.23*(rand.y-.5)+.24*(rand.z-.5)+.12,0.,1.);
	east=mix(east,1.-east,afternoon);
	vec3 rose=mix(vec3(1.27,.122,.286),vec3(.596,.137,.708),east);
	vec3 pearl=mix(vec3(2.68,1.86,1.42),vec3(2.18,1.24,2.22),east);
	float fold=UV.x*.69+.52*abs(UV.y)+.17*rand.w;
	float catchlight=smoothstep(.59,.97,fold);
	vec3 base=mix(rose,pearl,smoothstep(.36,1.46,t*.77+fold*.79));
	base*=mix(vec3(.52,.19,.31),vec3(1.),smoothstep(.025,.42,UV.x));
	float glint=pow(max(0.,dot(normalize(mat3(VIEW_MATRIX)*sun),-VIEW)),2.);
	EMISSION=base*(.11+t*t*mix(.876,.721,afternoon))*(.8+.42*fold);
	EMISSION+=vec3(1.81,1.14,.382)*catchlight*glint*t;
	EMISSION+=vec3(.87,.35,.075)*(1.-smoothstep(.0,.11,UV.x))*t;
	ALBEDO=base*.17;
	BACKLIGHT=base*.36;
	ROUGHNESS=.86;
    EMISSION*=mix(vec3(1.),vec3(.114,.161,.36),dusk);
    if(festival_weight>.001){
        vec3 ambient_e=EMISSION,ambient_a=ALBEDO;
    float tip=smoothstep(.44,.99,fold);
    float vein=smoothstep(.02,.27,abs(UV.y));
    float outer=smoothstep(.23,.95,t);
    vec3 night_base=mix(vec3(.48,.102,.437),vec3(1.84,.99,1.92),smoothstep(.36,1.46,t*.77+fold*.79));
    vec3 lighting=star_wash(site,rand.x,outer,tip);
    float paper=.73+.21*vein+.19*tip;
    float elevation=smoothstep(14.,43.,site.y);
    EMISSION=(night_base*(.044+.36*t*t)+.49*lighting)*paper*(.47+.53*smoothstep(.025,.47,UV.x))*(.51+.52*elevation);
    ALBEDO=night_base*.143;
    BACKLIGHT=night_base*.31;
    ROUGHNESS=.86;

        EMISSION=mix(ambient_e,EMISSION,festival_weight);
        ALBEDO=mix(ambient_a,ALBEDO,festival_weight);
        BACKLIGHT=mix(vec3(.0),BACKLIGHT,festival_weight);
    }
}
