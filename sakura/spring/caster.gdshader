shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
#include "wind.gdshaderinc"
#include "bough.gdshaderinc"
uniform bool blossom=false;
uniform sampler2D buds : source_color,filter_linear_mipmap,repeat_disable;
uniform vec3 origin;
uniform float span;
varying float altitude;
void vertex(){
    vec3 rest=VERTEX;
    VERTEX+=swing(rest);
    if(blossom) VERTEX.xy+=petal_motion(rest,UV2.y);
    altitude=.5+dot((MODEL_MATRIX*vec4(VERTEX,1.)).xyz-origin,sun)/span;
}
void fragment(){
    if(blossom && texture(buds,UV).a<.51)discard;
    // Linear HDR, no readback or colour encoding between viewports.
    ALBEDO=vec3(clamp(altitude,0.,1.),1.,blossom?0.:1.);
}
