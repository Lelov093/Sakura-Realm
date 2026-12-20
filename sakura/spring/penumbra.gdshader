shader_type canvas_item;
render_mode unshaded,blend_disabled;
uniform sampler2D shadow_source : filter_linear,repeat_disable;
void fragment(){
    // Average premultiplied depth and coverage together, including holes.
    vec2 s=vec2(1.28)/vec2(textureSize(shadow_source,0));
    vec3 m=texture(shadow_source,UV).rgb*4.;
    m+=(texture(shadow_source,UV+vec2(s.x,0.)).rgb+texture(shadow_source,UV-vec2(s.x,0.)).rgb+
        texture(shadow_source,UV+vec2(0.,s.y)).rgb+texture(shadow_source,UV-vec2(0.,s.y)).rgb)*2.;
    m+=texture(shadow_source,UV+s).rgb+texture(shadow_source,UV-s).rgb+
       texture(shadow_source,UV+vec2(s.x,-s.y)).rgb+texture(shadow_source,UV-vec2(s.x,-s.y)).rgb;
    COLOR=vec4(m/16.,1.);
}
