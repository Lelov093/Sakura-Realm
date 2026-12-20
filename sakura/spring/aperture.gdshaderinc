#include "projection.gdshaderinc"
// Long breaks in the cloud bank. Coordinates are constant down each
// sunlight ray. The canopy, rather than a screen mask, splits the light.
float spread(float x,float width){
    float u=x/width;
    return exp2(-u*u);
}
uniform sampler2D gaps : filter_linear, repeat_disable;
float openings(vec3 p){
    vec2 foot=p.xz-sun.xz*(p.y/max(.08,sun.y));
    vec2 uv=(foot+vec2(40.,16.))/vec2(80.,96.);
    float value=textureLod(gaps,uv,0.).r;
    return 4.*value*value;
}

uniform float breeze;
// Penumbra detail in the plane perpendicular to the directional light.
// Scale in metres so neighbouring trunk, roof and flowers share the pattern.
float light_seed(vec2 k){
    vec3 p=fract(k.xyx*vec3(.1031,.11369,.13787));
    p+=dot(p,p.yzx+19.19);
    return fract((p.x+p.y)*p.z);
}
float soft_patch(vec2 uv){
    vec2 f=fract(uv);
    f=f*f*(3.-2.*f);
    vec2 k=floor(uv);
    return mix(mix(light_seed(k),light_seed(k+vec2(1.,0.)),f.x),
        mix(light_seed(k+vec2(0.,1.)),light_seed(k+1.),f.x),f.y);
}
vec2 leaf_lace(vec3 sun_coord){
    vec2 q=(sun_coord.xy-.5)*atlas_span;
    q+=.061*vec2(sin(breeze*1.47+q.y*.58),cos(breeze+q.x*.35));
    vec2 warp=vec2(soft_patch(q*.91),soft_patch(q*.76+3.1))-.5;
    vec2 st=q+.32*warp;
    float clump=soft_patch(st*.76+.712);
    float bough=soft_patch(st*3.57+.58);
    float fringe=soft_patch(st*8.4+.23*warp);
    float leaf=.39*clump+.43*bough+.18*fringe;
    return vec2(smoothstep(.394,.665,leaf),smoothstep(.608,.785,leaf));
}
float shaft_light(vec3 point){
    vec3 map=project_sun(point);
    float clear=visibility(map,1.92);
    float pool=leaf_lace(map).x;
    float glow=clamp(openings(point),0.,1.6);
    float facing=smoothstep(.12,.96,clear);
    return solar*clamp((.074+.84*pool)*(.28+.64*glow+.19*facing)*sqrt(clear),0.,1.);
}
