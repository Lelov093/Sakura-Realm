shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, depth_test_disabled, fog_disabled, shadows_disabled;
uniform sampler2D scene_depth : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D surfaces : hint_normal_roughness_texture, filter_nearest, repeat_disable;
uniform vec3 sun;
uniform float offset_phase;
uniform float weight;

#include "aperture.gdshaderinc"


void vertex(){ POSITION=vec4(VERTEX.xy,1.,1.); }
void fragment(){
    vec3 ndc=vec3(SCREEN_UV*2.-1.,texture(scene_depth,SCREEN_UV).r);
    vec4 view=INV_PROJECTION_MATRIX*vec4(ndc,1.);
    vec3 ray=normalize(mat3(INV_VIEW_MATRIX)*view.xyz);
    float depth=length(view.xyz)/max(.00001,view.w);
    vec3 eye=CAMERA_POSITION_WORLD;
    vec3 box=vec3(68.,42.,43.);
    vec3 mid=vec3(1.,18.,9.);
    vec3 o=(eye-mid)/box;
    vec3 d=ray/box;
    float A=dot(d,d), B=dot(d,o), C=dot(o,o)-1.;
    float h=sqrt(max(.0,B*B-A*C));
    float start=max(.0,(-B-h)/A);
    float end=min(depth,(-B+h)/A);
    float path=max(0.,end-start);

    float jitter=.49+.23*(fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))))-.5);
    float dt=path/10.;
    float fine=.0, soft=.0;
    if(path>.001) for(int i=0;i<10;i++){
        float t=start+(float(i)+jitter)*dt;
        vec3 p=eye+ray*t;
        vec3 q=(p-mid)/box;
        float density=(1.-smoothstep(.46,1.,dot(q,q)))*smoothstep(-4.,2.,p.y);
        float aperture=openings(p);
        vec3 light=project_sun(p);
        float pass=visibility(light,2.19);
        float air=density*dt*smoothstep(.11,3.5,t);
        fine+=air*aperture*pass;
        soft+=air*pass*(.46+.54*aperture);
    }
    float phase=pow(max(.0,dot(ray,sun)),3.);
    float forward=.674+.716*phase;
    vec3 amber=vec3(1.,.492,.221);
    vec3 radiance=amber*fine*.045*forward+vec3(1.,.478,.42)*soft*.00046*forward;
    if(path>.001 && depth<185.){
        vec3 surface=eye+ray*depth;
        float catch_light=visibility(project_sun(surface+sun*.28),1.58);
        float low=1.-smoothstep(5.,20.,surface.y);
        vec3 coord=project_sun(surface);
        vec2 gleam=leaf_lace(coord);
        float aperture=openings(surface);
        float in_grove=(1.-smoothstep(19.,37.,length(surface.xz-vec2(6.,7.))))*low;
        float host=smoothstep(2.4,7.8,depth)*smoothstep(.0,1.8,path);
        float flicker=mix(1.,.4+.81*gleam.x,in_grove);
        radiance+=amber*aperture*catch_light*(.031+.059*low)*host*flicker;
        // Soft contact pools on the slope, root flare and sunward timber.
        vec3 N=mat3(INV_VIEW_MATRIX)*(textureLod(surfaces,SCREEN_UV,0.).xyz*2.-1.);
        float reach=.21+.79*smoothstep(-.41,.91,dot(N,sun));
        float house=1.-smoothstep(4.8,6.1,length(surface.xz-vec2(14.28,4.18)));
        float penumbra=(.021*gleam.x+.61*gleam.y)*sqrt(catch_light)*(1.-.86*house);
        radiance+=vec3(1.,.528,.257)*in_grove*reach*host*penumbra*(.94+.88*aperture);
    }
    // A sunlit edge on the upper cloud bank; fade out before open blue.
    if(depth>135.){
        float phi=dot(normalize(cross(ray,sun)),vec3(.0,1.,.0));
        float rays=.62*spread(phi-.517,.026)+.49*spread(phi-.552,.01)
            +.74*spread(phi-.626,.019)+.31*spread(phi-.658,.006)+.59*spread(phi-.742,.025);
        float sky=smoothstep(.191,.48,ray.y)*smoothstep(.25,.88,dot(ray,sun));
        radiance+=vec3(1.,.654,.326)*sky*smoothstep(135.,152.,depth)*(.013+.446*rays);
    }
    ALBEDO=weight*radiance/(1.+2.16*radiance.r);
    ALPHA=1.;
}
