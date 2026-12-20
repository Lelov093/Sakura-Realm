shader_type spatial;
render_mode diffuse_burley,specular_disabled;
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform float night;
uniform float festival_weight;
uniform float warm;
varying vec3 p;
void vertex(){p=VERTEX;}
uniform float dusk;
uniform vec3 sun;
#include "projection.gdshaderinc"
void fragment(){
	if(p.y < -7.505)discard;
	vec2 q=p.xz;
	vec3 a=texture(grain,q*.025).rgb-.5;
	vec3 b=texture(grain,q*.126+a.rg*.026).rgb-.5;
	vec3 c=texture(grain,q*.64+b.gb*.021).rgb-.5;
	float approach=smoothstep(5.23,6.4,q.y)*(1.-smoothstep(11.4,14.6,q.y));
	float edge=mix(UV.x,abs(q.x-15.36-.15*sin((q.y-7.4)*.546)),approach);
	float path=1.-smoothstep(.95,1.62,edge+b.r*.52+c.g*.19);
	float shade=clamp(.62+a.g*.36+b.b*.43+c.r*.3+.23*sin(q.y*.25-q.x*.044),.16,1.);
	float soil=1.-smoothstep(.05,.7,UV.y+a.g*.38);
	float far=smoothstep(8.,40.,distance(p,CAMERA_POSITION_WORLD));
	float patch=smoothstep(.02,.23,a.r+b.r*.23+sin(q.x*.29-q.y*.121)*.086);
	vec3 shade_bed=mix(vec3(.018,.016,.066),vec3(.036,.064,.248),shade);
	vec3 blue=mix(vec3(.085,.18,.41),vec3(.15,.34,1.22),night);
	vec3 flower=mix(blue,vec3(.267,.086,.467),patch*.42);
	vec3 stone=mix(vec3(.29,.226,.18),vec3(.62,.355,.251),b.r+.53);
	vec3 base=mix(shade_bed,flower,clamp(.3+far*.54+b.b*.42+c.g*.5,0.,1.));
	float scatter=smoothstep(.045,.24,c.r+b.b*.42+a.r*.25);
	vec3 trail=mix(stone,vec3(.87,.315,.483),.23+.59*scatter);
	if(UV.x<9. && far<1.){
		vec3 sand=texture(grain,q*2.45).rgb-.5;
		vec3 fleck=texture(grain,q*7.82+b.gr*.065).rgb-.5;
		float shoulder=smoothstep(.64,1.61,edge+.31*b.r+.16*c.g+.16*sand.b);
		float dapple=smoothstep(-.22,.17,a.g*.62+b.r*.49+c.g*.28+.1*sin(q.y*1.6+q.x));
		float grit=clamp(.78+sand.r*.63+fleck.g*.55+.28*c.r,.38,1.34);
		vec3 dust=mix(vec3(.31,.184,.163),vec3(.64,.418,.342),.5+.48*b.g+.38*c.b);
		dust=mix(dust,vec3(.85,.47,.56),.25*scatter+.23*shoulder);
		dust*=grit*mix(vec3(.62,.62,.78),vec3(1.07,1.,.96),dapple);
		dust+=vec3(.17,.13,.12)*smoothstep(.15,.31,fleck.r+.5*sand.g);
		trail=mix(dust*(1.-.52*shoulder),trail,far);
		base=mix(base,vec3(.048,.055,.132),.93*shoulder*(1.-far)*(1.-smoothstep(5.,9.,UV.x)));
	}
	base=mix(base,vec3(.033,.055,.227)*(.61+.57*shade),.61*festival_weight);
	trail*=mix(vec3(1.),vec3(.67,.64,.93)*(.82+.23*shade),festival_weight);
	base=mix(base,trail,path*mix(1.,.76+.24*shade,festival_weight));
	base=mix(base,stone*.61,soil);
	ALBEDO=base*(.96+b.g*.41+c.r*.5);
	EMISSION=base*(.076+night*.14+warm*.04);
	float sunpatch=smoothstep(-.19,.16,a.r*.56+b.r+.22*c.r+sin(q.y*.97+q.x*.34)*.13);
	float shaft=sin(q.y*.82+q.x*.33+sin(q.x*.51))+.46*sin(q.x*1.27+q.y*1.07);
	sunpatch=smoothstep(.05,.92,sunpatch+.22*shaft)*(.58+.42*visibility(project_sun(p),2.));
	ALBEDO*=mix(vec3(.37,.38,.80),vec3(1.47,1.37,1.18),sunpatch);
	EMISSION+=path*vec3(.419,.178,.082)*sunpatch;
	ROUGHNESS=.97;
    float wet_edge=1.-smoothstep(-7.5,-5.88,p.y);
    ALBEDO=mix(ALBEDO,vec3(.096,.065,.108)*(.93+.4*b.r),.8*wet_edge);
    ALBEDO*=mix(vec3(1.),vec3(.081,.115,.287),dusk);
}
