shader_type spatial;
render_mode cull_disabled,diffuse_burley,specular_schlick_ggx;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
uniform float evening;
varying vec3 p;
varying vec3 facing;
varying float level;
void vertex(){
	p=VERTEX;
	facing=NORMAL;
	level=(MODEL_MATRIX*vec4(VERTEX,1.)).y+7.5;
}

void fragment(){
	if(level<0.) discard;
	vec3 base=COLOR.rgb;
	vec3 n=abs(normalize(facing));
	float k=UV2.x;
	float rim=pow(1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.),3.);
	// Broad warm sky reflections break up the regularity of the glazed rolls.
	vec3 w=(INV_VIEW_MATRIX*vec4(VERTEX,1.)).xyz;
	vec3 N=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	vec3 eye=normalize(CAMERA_POSITION_WORLD-w);
	float sunset=max(0.,dot(N,normalize(vec3(-.53,.321,.88))));
	float gleam=pow(max(0.,dot(N,normalize(eye+vec3(-.53,.72,.55)))),18.);
	vec2 patch_uv=p.xz+vec2(p.y*.54,p.y*.93);
	vec3 bank=texture(grain,patch_uv*.171).rgb-.5;
	float paint=texture(grain,patch_uv*.613+bank.rg*.055).r-.5;
	float light=smoothstep(-.11,.29,bank.g+.44*paint+.082*sin(3.12*p.x+1.43*p.z));
	float glow=exp(-1.52*distance(vec3(abs(p.x),p.yz),vec3(1.702,1.948,-1.492)))*evening;
	float body=1.-smoothstep(.0,.26,abs(p.y));
	float post=length(abs(p.xz)-vec2(2.27,1.484));
	float foot=1.-smoothstep(.077,.48,post);
	float shade=1.-.45*body*foot;
	shade*=1.-.38*body*exp(-3.7*max(0.,abs(p.z-.22)-.17))*(1.-smoothstep(1.32,1.8,abs(p.x)));
	vec3 amber=vec3(1.,.49,.184);
	vec3 fill=vec3(0.);
	ROUGHNESS=.62;
	if(k<.5){
		vec2 q=UV;
		float wave=texture(grain,q*vec2(.22,1.5)).r-.5;
		q.y+=.033*wave+.005*sin(3.8*q.x+q.y*14.);
		vec3 oils=texture(grain,q*vec2(.233,8.41)).rgb-.5;
		float hair=sin(256.*q.y+oils.g*4.+wave*8.)*(1.-smoothstep(.003,.019,fwidth(q.y)));
		float varnish=.934+.28*wave+.428*oils.r+.115*hair+.119*paint;
		float wet=1.-smoothstep(.084,.424,level+.04*wave);
		float soffit=smoothstep(2.17,2.64,p.y);
		base*=vec3(1.01,.918,.785)*varnish*shade*(1.-.56*wet)*(1.-.34*soffit);
		ROUGHNESS=clamp(.49+.18*oils.g-.16*wet,.29,.69);
		fill=(base*vec3(.46,.272,.28)+vec3(.016,.007,.016))*(.76+.27*light);
		fill+=amber*(.44*glow+.042*light*(.36+.64*sunset)+.064*rim+.13*gleam);
		fill*=shade*(1.-.5*wet);
	}else if(k<1.5){
		vec2 ceramic=p.xz*vec2(2.8,.76);
		float kiln=texture(grain,ceramic+.07*bank.gb).g-.5;
		float glaze=(.374+.626*smoothstep(-.195,.336,bank.g+.186*paint))*(.17+.83*n.y);
		base*=vec3(.7,.772,.94)*(.95+.34*kiln);
		ROUGHNESS=.494+.09*paint+.06*kiln;
		fill=vec3(.014,.023,.056)+vec3(.035,.056,.103)*(.25+.75*rim)*n.y;
		fill+=vec3(.15,.14,.16)*glaze*(.317+.43*rim+.72*gleam);
		fill+=amber*glaze*glaze*(.102+.081*sunset)+vec3(.039,.049,.092)*rim;
	}else if(k<2.5){
		METALLIC=.613;
		ROUGHNESS=.38+.122*paint;
		float brass=smoothstep(.05,.23,base.r-base.b);
		base*=.95+.23*paint+.15*bank.r;
		fill=mix(vec3(.021,.012,.023),vec3(.171,.061,.021),brass);
		fill+=base*vec3(.51,.38,.28)*(.58+.9*light);
		fill+=amber*(.39*glow+.164*rim+.22*gleam+.124*light)*(.35+.65*brass);
		if(level<.94){fill*=.46;base*=vec3(.71,.62,.56);ROUGHNESS=.58;}
	}else if(k<3.5){
		float h=abs(p.y+.532)*3.85;
		float fiber=texture(grain,p.xy*vec2(5.,14.)).r-.5;
		float ribs=1.-.17*pow(.5+.5*cos(174.*p.y+.23*fiber),4.)*(1.-smoothstep(.009,.038,fwidth(p.y)));
		base*=.097;
		fill=mix(vec3(3.31,1.373,.398),vec3(1.69,.397,.115),clamp(h*h+.5*rim,0.,1.))*ribs*(1.+.14*fiber)*evening;
	}else if(k<4.5){
		fill=base*(.54+.36*light)+vec3(.106,.016,.038);
	}else if(k<5.5){
		base*=.63+.41*paint;
		fill=vec3(.076,.043,.079);
	}else{
		base*=.674+.36*paint;
		fill=base*(.16+.29*n.y);
		ROUGHNESS=.93;
	}
	ALBEDO=base;
	EMISSION=fill;
}
