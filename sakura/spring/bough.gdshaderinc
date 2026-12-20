// Applied in tree space to visible wood, blossom cards, petal relief and
// the sun-space occluder. Acceleration falls off towards the grounded trunk.
uniform float clock;
uniform float night;
uniform float gust;
uniform vec3 sun=vec3(.79,.49,-.31);
vec3 swing(vec3 p){
    float extremity=length(p.xz-vec2(6.,0.));
    float weight=smoothstep(8.,44.,p.y+extremity*.24);
    float tip=smoothstep(7.,33.,extremity+.28*p.y);
    float wave=sin(clock*1.33+dot(p,vec3(.148,.08,.13)));
    float ripple=sin(clock*2.21+dot(p,vec3(.19,-.14,.27)));
    float age=clock-.21-.17*(1.-tip);
    float pulse=passing_wind(p.xz,age);
    float wake=passing_wind(p.xz,age-.72)*sin(2.37*(age-.17*p.x+.06*p.z)+.078*p.z);
    // Replace the old whole-canopy gust gain with a spatially delayed push.
    vec3 base=vec3(wave+.6*ripple-1.12,.27*ripple,.43*wave);
    vec3 push=vec3(.285,-.038,.051+.04*wind_front.w)*pulse+vec3(.048,.024,-.013)*wake;
    return weight*(base*(.142+.037*tip+.028*gust)+tip*push);
}
vec2 petal_motion(vec3 p,float seed){
    float pulse=passing_wind(p.xz,clock-.127);
    float flutter=sin(3.47*clock+p.x*.73+p.z*1.04+7.7*seed);
    float side=sin(2.13*clock+p.z*.38+p.x*.28+seed);
    return vec2(.072,.044)*flutter*(.72+.255*pulse)+vec2(.047,.021*side)*pulse;
}
