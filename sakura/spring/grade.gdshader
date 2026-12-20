shader_type canvas_item;
render_mode unshaded, blend_disabled;
uniform sampler2D src : hint_screen_texture, filter_nearest, repeat_disable;
uniform float weight;
uniform float starlight;
uniform vec3 star_lens;
void fragment(){
    vec3 source=texture(src,SCREEN_UV).rgb;
    vec3 c=pow(max(source,vec3(0.)),vec3(2.2));
    if(starlight>.001){
	float y=dot(c,vec3(.2126,.7152,.0722));
	// Preserve the colour of white petals, with cooler blue shadows and a warm toe of light.
	vec3 tint=mix(vec3(.90,.99,1.08),vec3(1.058,1.025,.976),smoothstep(.06,.69,y));
	c*=mix(tint,vec3(.974,1.,1.025),.61);
	c*=1.+.09*smoothstep(.13,.55,y)-.073*(1.-smoothstep(.04,.32,y));
	vec2 edge=(SCREEN_UV-.5)*vec2(1.48,1.19);
	c*=1.-.205*smoothstep(.08,.92,dot(edge,edge));
	c+=vec3(.002,.0026,.005)*(.24);
	// Optical streak is lens-relative, never baked into the world or the reflection.
	if(star_lens.z>0.){
		vec2 d=SCREEN_UV-star_lens.xy;
		float slit=exp(-abs(d.y)*920.-abs(d.x)*16.)*(1.-smoothstep(.086,.19,abs(d.x)));
		vec3 dispersion=vec3(smoothstep(.016,.117,d.x)*.078,.106,.214);
		c+=star_lens.z*slit*dispersion*(1.-smoothstep(.12,.77,y));
	}
	c-=.76*max(c-.84,vec3(0.))*smoothstep(vec3(.84),vec3(1.36),c);
	COLOR=vec4(mix(source,pow(max(c,vec3(0.)),vec3(1./2.2)),starlight),1.);
    }else{
    float l=dot(c,vec3(.213,.715,.072));
	vec3 tint=mix(vec3(.92,.974,1.045),vec3(1.063,1.033,1.003),smoothstep(.03,.57,l));
	c*=tint*(.92+.18*smoothstep(.044,.52,l));
	c=mix(vec3(dot(c,vec3(.213,.715,.072))),c,1.14-.085*smoothstep(.5,.9,l));
	vec2 p=(SCREEN_UV-.5)*vec2(1.6,1.2);
	c*=1.-.098*smoothstep(.29,1.,dot(p,p));
	vec3 shoulder=max(c-.79,vec3(0.));
	c=min(c,vec3(.79))+.21*(1.-exp(-shoulder/.21));
	COLOR=vec4(mix(source,pow(max(c+vec3(.001,.0018,.004),vec3(.0)),vec3(1./2.2)),weight),1.);
    }
}
