shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 sun;
uniform float wind_path;

#include "aperture.gdshaderinc"


varying float amount;
varying vec3 hue;
varying float softness;

#include "wind.gdshaderinc"



void vertex(){
    vec4 seed=INSTANCE_CUSTOM;
    vec3 p=MODEL_MATRIX[3].xyz;
    float t=breeze*(.39+.29*seed.y)+6.283185*seed.x;
    // Integrated wind, gentle settling and slow local eddies.
vec2 anchor=p.xz;
    float pulse=passing_wind(anchor,breeze);
    float lift=sin(t*1.13+.27*p.x);
    // Replenish each small pocket out of view at zero opacity.
    float phase=fract(seed.x+(wind_path*.082+breeze*.037)*(.76+.49*seed.w));
    float envelope=smoothstep(.0,.17,phase)*(1.-smoothstep(.79,1.,phase));
    float arc=phase-.5;
    p+=vec3(arc*(1.64+1.11*seed.z)+.124*sin(t+.51*p.y),
            .103*sin(t*1.39)+.046*cos(2.17*t)-arc*(.18+.31*seed.w),
            .14*cos(.84*t)+.29*arc);
    p.x+=carried(anchor,breeze)*(.18+.165*seed.y);
    p.y+=pulse*(.082+.055*lift);
    p.z+=pulse*.052*lift;

    vec4 v=VIEW_MATRIX*vec4(p,1.);
    float d=max(.001,-v.z);
    float sunlit=shaft_light(p);
    float beam=smoothstep(.061,.68,openings(p));
    float exposure=smoothstep(.056,.409,sunlit)*(.014+.986*beam);
    amount=envelope*exposure*(.72+2.27*seed.w*seed.w)*(.79+.21*sin(2.3*t+.32*p.z));
    amount*=smoothstep(1.7,4.7,d)*(1.-smoothstep(94.,134.,d));
    hue=mix(vec3(1.,.357,.049),vec3(1.,.706,.184),seed.y);
    float size=(.012+.026*seed.z*seed.z)*smoothstep(.0,5.,d)+d*(.00133+.00217*seed.w);
    softness=1.-smoothstep(2.6,8.4,d);
    v.xy+=VERTEX.xy*size*(1.+.48*softness);
    POSITION=PROJECTION_MATRIX*v;
}
void fragment(){
    vec2 xy=UV*2.-1.;
    float r2=dot(xy,xy);
    float point=exp2(-r2*(22.-12.*softness));
    float haze=exp2(-5.4*r2);
    ALBEDO=hue*(2.07*point+.155*haze)*amount;
    ALPHA=1.-smoothstep(.58,1.,r2);
}
