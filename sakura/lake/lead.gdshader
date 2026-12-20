shader_type spatial;
render_mode cull_disabled;
uniform vec3 sun;
uniform float soak;
uniform float night;
void vertex(){
    NORMAL=normalize(vec3(-1.82*VERTEX.x,-.254*VERTEX.y,1.));
}
void fragment(){
    float t=clamp(UV.y,0.,1.);
    float s=(UV.x-.5)/(.20+.152*t);
    float u=s*(.78+.22*t)+.042*sin(6.*t+4.*s);
    float ridge=cos(24.*u+.58*sin(6.4*s+3.*t));
    float rib=pow(.5+.5*ridge,10.);
    float thread=pow(.5+.5*cos(70.*u+1.45*sin(8.*t+3.*s)+.79*ridge),7.);
    float spine=1.-smoothstep(.003,.038,abs(s));
    float edge=smoothstep(.72,1.,max(t,abs(s)));
    float side=dot(normalize(mat3(VIEW_MATRIX)*sun),NORMAL);
    float glow=pow(1.-abs(dot(VIEW,NORMAL)),2.);
    vec3 base=mix(vec3(.79,.038,.162),vec3(1.43,.64,.744),smoothstep(.05,.94,t+.02*ridge));
    base.gb*=1.-(.21*rib+.12*thread+.18*spine)*sin(PI*t);
    base*=vec3(1.,.88,.97)*(.913+.049*ridge+.08*cos(5.*s+t));
    vec3 silk=base*mix(vec3(1.),vec3(.93,.73,.89),soak);
    EMISSION=silk*(.56+.24*abs(side)+.146*glow);
    EMISSION+=vec3(1.,.544,.26)*(.28*edge+.16*t+.09*glow)*(.62-.41*s);
    EMISSION*=mix(vec3(1.),vec3(.27,.24,.49),night);
    ALBEDO=silk*.44;
    BACKLIGHT=base*.25;
    ROUGHNESS=mix(.71,.342,soak);
    SPECULAR=mix(.18,.39,soak);
}
