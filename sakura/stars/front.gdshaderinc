uniform float festival_start=-100.;
uniform float festival_weight=0.;
// Global seconds, world metres. One front reaches the foreground first,
// then climbs toward the shrine and outer crown. A faint later breeze.
float festival_arrival(vec2 xz){
    float bend=.22*sin(.071*xz.y+.096*xz.x);
    return 3.63+1.47*tanh(.028*xz.x-.015*(xz.y-37.)+bend);
}
float festival_wind(vec2 xz,float time){
    float u=time-festival_arrival(xz);
    float incoming=smoothstep(-2.46,.07,u)*(1.-smoothstep(.07,3.64,u));
    float late=u-7.14-.35*sin(xz.y*.12);
    float wake=smoothstep(-1.92,0.,late)*(1.-smoothstep(.0,2.65,late));
    return (.92*incoming+.284*wake)*(.94+.06*cos(2.31*u+.24*xz.x-.085*xz.y));
}
