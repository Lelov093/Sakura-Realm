shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform vec3 sky_fill;
uniform float breath;
varying vec3 face;
void vertex(){
    VERTEX.z+=.048*breath*VERTEX.x*VERTEX.y;
    face=normalize(MODEL_NORMAL_MATRIX*vec3(-1.72*VERTEX.x,-.38*VERTEX.y,1.));
}
void fragment(){
    float s=(UV.x-.5)/(.19+.18*UV.y);
    float r=clamp(UV.y,.0,1.);
    float edge=smoothstep(.61,1.,max(abs(s),r));
    float vein=pow(.5+.5*cos(31.*s+sin(7.*r)+s*4.*r),14.);
    vec3 silk=mix(vec3(.49,.043,.146),vec3(1.,.62,.74),smoothstep(.04,.91,r));
    silk.gb*=1.-.14*vein*sin(r*PI);
    float lit=abs(dot(normalize(face),normalize(vec3(-.61,.72,-.29))));
    vec3 through=vec3(.52,.39,.84)+sky_fill.z*vec3(.46,.45,.68)*(.34+.66*lit);
    EMISSION=silk*through*(.56+.37*lit+.18*edge);
    ALBEDO=silk*.43;
    BACKLIGHT=silk*.27;
    ROUGHNESS=.76;
}
