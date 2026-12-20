shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Static analytic breaks in the cloud bank, parameterized in metres.
// Store the square root for extra precision at faint edges.
float spread(float x,float width){
    float u=x/width;
    return exp2(-u*u);
}
float pattern(vec2 foot){
    float a=foot.x-.093*foot.y;
    float b=foot.y;
    // Thin sky gaps in front of the upper boughs. Beneath them only
    // small, irregular openings continue to the grass line.
    float high=(.61*spread(a+2.6,1.78)+.43*spread(a-1.8,.46)+.24*spread(a-3.27,.71))*spread(b-57.,5.2);
    float mid=(.64*spread(a-8.5,2.87)+.37*spread(a-14.6,.83)+.28*spread(a-17.1,.36))*spread(b-49.,4.8);
    float west=(.071*spread(a+21.,3.1)+.043*spread(a+14.6,.81))*spread(b-24.,6.2);
    float gap=(.686*spread(a+5.2,1.26)+.371*spread(a+1.1,.47))*spread(b-19.,7.);
    float spring=(.82*spread(a-7.4,1.11)+.28*spread(a-9.,.41)+.48*spread(a-12.5,.79))*spread(b-13.,4.53);
    float east=(.48*spread(a-20.1,1.48)+.192*spread(a-26.6,2.35))*spread(b-22.,6.2);
    // Smaller slits passing between branches. Each has a soft envelope
    // transverse to the sun and a separate extinction length.
    float shaft=foot.x-.058*(b-50.);
    float crown=(1.14*spread(shaft-7.2,.89)+.66*spread(shaft-9.36,.284)
        +.41*spread(shaft-4.67,.36))*spread(b-50.,5.3);
    float shaft2=foot.x+.05*(b-36.);
    float fork=(1.52*spread(shaft2-12.3,.694)+.52*spread(shaft2-13.81,.241)
        +.44*spread(shaft2-16.14,.92))*spread(b-36.,4.53);
    float side=foot.x+.027*(b-16.1);
    float glade=(1.65*spread(side-10.08,.316)+.727*spread(side-10.77,.123)
        +.31*spread(side-8.8,.74))*spread(b-16.1,2.97);
    float drift=foot.x-.375*(b-25.);
    float low=(1.69*spread(drift-9.27,.62)+.77*spread(drift-10.61,.22)
        +.39*spread(drift-7.17,.38))*spread(b-25.,3.45);
    float left=foot.x-.155*(b-29.);
    float split=(1.06*spread(left+4.9,.895)+.92*spread(left+2.24,.33)
        +.31*spread(left+7.35,.41))*spread(b-29.,7.62);
    float lower=foot.x+.141*(b-16.);
    float gold=(1.873*spread(lower-11.93,.167)+.76*spread(lower-12.33,.078)
        +.51*spread(lower-11.42,.412))*spread(b-16.,2.4);
    float lintel=foot.x-.065*(b-12.);
    float shine=(1.34*spread(lintel-9.93,.392)+.48*spread(lintel-9.1,.122))*spread(b-12.,3.78);
    float field=foot.x-.417*(b-25.);
    float sunbeam=(1.74*spread(field-9.62,.38)+.716*spread(field-10.6,.133))*spread(b-25.,3.73);
    return .54*west+.41*gap+.41*spring+.86*east+.29*high+.23*mid+.715*crown+
        .83*fork+.52*glade+.51*low+split+gold+.75*shine+sunbeam;
}


void fragment(){
    float value=pattern(UV*vec2(80.,96.)-vec2(40.,16.));
    COLOR=vec4(vec3(sqrt(max(value,0.))*.5),1.);
}
