// Shared travelling wind_front. No reference to the camera or to the render frame.
#include "../stars/front.gdshaderinc"
uniform vec4 wind_front=vec4(5.95,1.,.89,.27);
uniform float impulse=-40.;
float wind_delay(vec2 xz){
    vec2 q=xz-vec2(12.8,31.);
    float slope=.084*q.x-(.023)*q.y+.194*sin(.178*q.y+.11*q.x);
    return 2.14*slope*inversesqrt(1.+slope*slope);
}
float wind_arrival(vec2 xz){return wind_front.x+wind_delay(xz);}
float passing_wind(vec2 xz,float time){
    float d=wind_delay(xz);
    float a=(time-wind_front.x-d)*wind_front.y;
    float ambient_push=wind_front.z*smoothstep(-2.65,.0,a)*(1.-smoothstep(.0,3.66,a));
    float b=time-impulse-.64*d;
    float extra=smoothstep(-2.24,.0,b)*(1.-smoothstep(.0,3.94,b));
    float normal_wind=(ambient_push+(1.-ambient_push)*extra)*(.946+.054*sin(.35*xz.x-.17*xz.y+time*1.83));
    if(festival_weight<.001)return normal_wind;
    float w=festival_wind(xz,time-festival_start);
    return mix(normal_wind,w+(1.-w)*extra,festival_weight);
}
// The wind integral supplies forward travel; the wake is a bounded displacement.
float carried(vec2 xz,float time){
    return passing_wind(xz,time-.91);
}
// Continuous distribution of glide, spin, long hangs, and small eddies.
// Stable across takes, including subframes. No new particle emitters.
vec4 flight_traits(vec4 s){
    float x=fract(dot(s,vec4(15.71,7.16,3.58,9.38)));
    return vec4(smoothstep(.42,.48,x)*(1.-smoothstep(.67,.73,x)),
        smoothstep(.67,.73,x)*(1.-smoothstep(.83,.87,x)),
        smoothstep(.83,.87,x)*(1.-smoothstep(.94,.96,x)),smoothstep(.94,.96,x));
}
