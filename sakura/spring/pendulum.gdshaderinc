// UV.x selects an entire assembly, including the paper lining and cage.
// Use a single rest point, preserving the attachment to the eave.
vec3 hanging(vec3 v,float key,float t){
    if(key<.5)return v;
    bool lantern=key<2.5;
    bool edge=key>3.5;
    vec3 pivot=lantern?vec3(key<1.5?-.212:1.912,3.397,2.781):
        (edge?vec3(3.23,3.67,2.8):vec3(.85,3.36,2.85));
    mat3 basis=mat3(vec3(.9944926,0.,-.1048072),vec3(0.,1.,0.),vec3(.1048072,0.,.9944926));
    vec3 pin=vec3(14.28,.08,4.18)+.821*basis*pivot;
    vec3 d=v-pin;
    float phase=key*1.73;
    float lag=edge?.084:(lantern?.24:.398);
    float age=t-lag-.12*pin.x;
    float pulse=passing_wind(pin.xz,t-lag);
    float tail=sin(3.06*age+phase*.27)*passing_wind(pin.xz,t-lag-.83);
    float angle=(edge?.037:(lantern?.021:.008))*(.21*sin(2.37*t+phase)+pulse+.23*tail);
    float sn=sin(angle),cs=cos(angle);
    float skirt=edge?.7:(lantern?1.061:1.98);
    float fringe=smoothstep(skirt,skirt+(edge?.54:.4),-d.y/.821);
    d.xy=mat2(vec2(cs,sn),vec2(-sn,cs))*d.xy;
    d.x+=fringe*(edge?.064:.019)*(.21*sin(3.6*t+phase)+pulse+.28*tail);
    d.z+=fringe*.011*sin(3.3*t+phase)*(.31+.69*pulse);
    return pin+d;
}
