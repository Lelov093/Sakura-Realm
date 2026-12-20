shader_type spatial;
render_mode cull_disabled,specular_disabled;

#include "wind.gdshaderinc"



#include "bough.gdshaderinc"



uniform sampler2D buds : source_color,filter_linear_mipmap,repeat_disable;
varying vec3 site;
varying float exposure;
varying float variety;
void vertex(){
	vec3 p=VERTEX;
	site=p;
	exposure=UV2.x;
	variety=UV2.y;
	VERTEX+=swing(p);
	VERTEX.xy+=petal_motion(p,variety);
}
#include "../stars/wash.gdshaderinc"
uniform float dusk;
uniform float afternoon;
uniform vec3 lake_view;
void fragment(){
	vec4 tex=texture(buds,UV,-.32);
	if(tex.a<.46+.55*(1.-smoothstep(.043,.29,abs(dot(NORMAL,VIEW)))))discard;
	// Shade whole flower sprays in their own space so the colour does not flip with the cards.
	vec3 d=(site-vec3(7.,26.,0.))*vec3(.0175,.033,.025);
	vec3 q=site*vec3(.41,.68,.4);
	float fold=sin(q.x+q.z)*cos(q.y+.71*q.x)+.53*sin(q.z*2.67-q.y);
	float open=mix(.84*exposure,.71*exposure+.062,afternoon)+.143*min(1.,length(d))+.114*d.y+mix(.117,.195,afternoon)*dot(d,sun)+.08*fold+.224*(variety-.5)-.018;
	float left=mix(1.-smoothstep(-.74,.53,d.x-.23*d.y+.099*fold),smoothstep(-.65,.63,d.x+.26*d.y+.11*fold-.094*d.z+.12),afternoon);
	float tip=smoothstep(.22,.9,tex.g);
	float lit=smoothstep(.17,.81,open);
	float crest=smoothstep(.788,1.33,open+.084*tip);
	vec3 deep=mix(vec3(.103,.055,.351),vec3(.333,.046,.122),left);
	vec3 blush=mix(vec3(.712,.217,.918),vec3(1.55,.158,.353),left);
	vec3 pearl=mix(vec3(2.26,1.12,2.1),mix(vec3(2.49,1.22,1.034),vec3(2.14,.982,.795),afternoon),left);
	vec3 hue=mix(mix(deep,blush,lit),pearl,crest);
	float thin=smoothstep(.53,.99,tex.a);
	float vein=smoothstep(.18,.86,tex.g);
	vec3 tissue=mix(tex.rgb,tex.rrr,.30+.13*vein);
	float window=.5+.5*sin(site.x*.78+site.z*.62+site.y*.71)*cos(site.y*.9+site.z*.46);
	float diffuse=smoothstep(.18,.92,window+.14*fold);
	hue*=.76+.213*diffuse+.146*vein;
	float through=pow(max(.0,dot(-VIEW,normalize(mat3(VIEW_MATRIX)*sun))),2.);
	float silk=left*smoothstep(.51,1.055,open+.09*fold)*(.03+.97*tip);
	EMISSION=tissue*hue*mix(.98+.11*fold,.85+.125*fold,afternoon);
	EMISSION+=vec3(.86,.418,.138)*tex.r*silk*(.38+.92*through);
	float scatter=left*smoothstep(.27,.82,open+.1*fold)*through;
	EMISSION+=vec3(.73,.142,.026)*scatter*tex.r;
	float rim=(1.-thin)*(.17+.83*lit);
	EMISSION+=vec3(1.24,.613,.211)*left*lit*diffuse*(.45*rim+.5*tip*tip)*tex.r;
	EMISSION+=vec3(.45,.15,.51)*(1.-left)*lit*rim*.5;
	ALBEDO=tissue*vec3(.28,.131,.21)*(.14+.86*lit);
	BACKLIGHT=tissue*vec3(.44,.178,.115)*(.17+.83*lit);
	EMISSION/=1.+afternoon*.205*max(0.,EMISSION.r-1.42);
	ROUGHNESS=1.;
    EMISSION*=mix(vec3(1.),vec3(.126,.127,.32),dusk);
    float lake_rim=smoothstep(-.63,.83,-d.x+.21*d.y+.102*fold);
    vec3 lake_shadow=mix(vec3(.56,.485,.98),vec3(.99,.82,.86),lake_rim);
    EMISSION*=mix(vec3(1.),lake_shadow,lake_view.x*(.5+.5*lake_view.y));
    EMISSION+=tissue*vec3(.227,.155,.318)*lake_view.z*lake_view.x*(.18+.82*lit)*(.72+.52*diffuse);
    EMISSION+=tissue*vec3(.42,.52,1.04)*sky_fill.y*lit;
    if(festival_weight>.001){
        vec3 ambient_e=EMISSION,ambient_a=ALBEDO;
        vec3 ambient_b=BACKLIGHT;
// Keep the grain, variation and open/closed shape from spring II.
    float face=clamp(.48+.56*dot(normalize(d+vec3(.001)),sun)+.14*fold,0.,1.);
    float outer=smoothstep(.28,1.02,open+.082*tip);
    float high=smoothstep(.73,1.24,open+.076*tip);
    float elevation=smoothstep(15.,45.,site.y+.13*site.x+1.6*fold);
    float skylight=.52+.54*elevation;
    vec3 night_hue=mix(vec3(.057,.017,.152),vec3(.542,.091,.383),lit*lit);
    night_hue=mix(night_hue,vec3(1.68,.63,1.59),high);
    vec3 night_tissue=mix(tex.rgb,tex.rrr,.31+.15*tip);
    float veil=1.-smoothstep(.53,.99,tex.a);
    float patch=sin(site.x*.78+site.z*.62+site.y*.71)*cos(site.y*.9+site.z*.46);
    float film=.80+.21*face+.091*fold+.067*patch+.098*tip;
    vec3 base=night_hue*film*skylight+vec3(.063,.044,.184)*outer*face;
    vec3 reflected=star_wash(site,exposure,outer,tip);
    float lip=(.34*veil+.66*tip)*outer;
    vec3 light=night_tissue*(base+reflected*(.74+.39*lip)*(.61+.39*skylight));
    light+=night_tissue*vec3(.122,.054,.107)*(lit-.62*high)*(.61*star_cast.y+sky_fill.z);
    light+=vec3(.106,.054,.192)*lip*tex.r*(.33+.61*face);
    // Soft roll-off on the exposed sprays, retaining texture through transit.
    EMISSION=light/(1.+.148*max(0.,max(light.r,light.g)-1.26));
    ALBEDO=night_tissue*vec3(.22,.11,.21)*(.16+.84*lit);
    BACKLIGHT=night_tissue*vec3(.20,.114,.23)*(.20+.78*outer);
    ROUGHNESS=1.;

        EMISSION=mix(ambient_e,EMISSION,festival_weight);
        ALBEDO=mix(ambient_a,ALBEDO,festival_weight);
        BACKLIGHT=mix(ambient_b,BACKLIGHT,festival_weight);
    }
}
