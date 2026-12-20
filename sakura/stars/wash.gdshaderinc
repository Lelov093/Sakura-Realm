// Use the same angular sweep and companion clock as V4. Quantities live
// in tree space, so two differently oriented petals share a branch's light.
uniform vec3 star_cast;
uniform vec3 sky_fill;
vec3 star_wash(vec3 at,float facing,float outer,float tip){
    vec3 d=(at-vec3(7.,26.,0.))*vec3(.0175,.033,.025);
    vec3 beam=normalize(vec3(star_cast.x*2.3,.62,-.3));
    float wash=star_cast.y*smoothstep(.05,1.,dot(d,beam))*(.46+.73*facing);
    float west=smoothstep(-.12,.78,-star_cast.x);
    float east=smoothstep(2.,42.,at.x);
    float high=smoothstep(28.,46.,at.y);
    float rose=star_cast.y*smoothstep(.08,.46,-star_cast.x)*smoothstep(4.,47.,at.x);
    float line=abs(at.x-7.-58.*star_cast.x+.32*(at.y-26.));
    float front=1.-smoothstep(2.,19.,line);
    vec3 col=wash*vec3(.078,1.04,1.83)*(.10+.88*outer)*(.34+.66*west);
    col+=vec3(.13,.53,1.03)*star_cast.y*front*outer*outer*tip;
    col+=(rose*.42+sky_fill.y*east*.72)*vec3(1.11,.117,.305)*outer;
    col+=vec3(.11,.72,.71)*sky_fill.x*high*outer*.43;
    col+=mix(vec3(.18,.63,1.39),vec3(.90,.20,.38),east)*sky_fill.z*outer*(.42+.65*high);
    col+=star_cast.z*vec3(.013,.126,.124)*outer*smoothstep(.23,.89,abs(at.x)*.018);
    return col;
}
