uniform sampler2D canopy : filter_linear, repeat_disable;
uniform vec3 right_axis;
uniform vec3 up_axis;

uniform vec3 origin;
uniform float atlas_span;
vec3 project_sun(vec3 sample_point){
    vec3 d=(sample_point-origin)/atlas_span;
    return vec3(dot(d,right_axis),-dot(d,up_axis),dot(d,sun))+.5;
}
uniform float solar;
float visibility(vec3 light,float level){
    if(solar<.001 || any(greaterThan(abs(light.xy-.5),vec2(.5))))return 1.;
    vec3 mask=textureLod(canopy,light.xy,0.).rgb;
    float separation=(mask.r/max(.001,mask.g)-light.z)*atlas_span;
    float occlusion=smoothstep(-.12,.62+level*.18,separation);
    return 1.-solar*occlusion*min(1.,.76*mask.g+.295*mask.b);
}
