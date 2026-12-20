shader_type spatial;
uniform float warm;
uniform bool cinema=false;
varying float cloud_light;
render_mode cull_disabled, specular_disabled, diffuse_lambert_wrap;

// Packed petal disk: white throat, tonal relief, pollen, silhouette.
uniform sampler2D flower : filter_linear_mipmap_anisotropic, repeat_disable;
uniform float night;
uniform float clock;
uniform float gust;
uniform vec3 sun;

uniform vec3 star_cast;
uniform vec3 sky_fill;
varying float sheen;
varying vec3 pigment;
varying vec3 upward;
varying float species;
varying float brightness;
varying float verge;

void vertex() {
    vec2 site = MODEL_MATRIX[3].xz;
    vec2 wave = vec2(.84,.31);
    float wind = sin(dot(site,wave) - clock*2.65);
    float flutter = sin(clock*3.46-site.x*1.97+site.y*1.49);
    float sway = (wind*.53+flutter*.23+.21+gust*.75)*(.37+gust*.63);
    vec3 p = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    float stripe=site.x+site.y*.43-32.*star_cast.x+3.*sin(site.y*.127)+1.8*sin(site.x*.31+site.y*.39);
    float ripple=sin(site.y*.77+site.x*.21-clock*.88)+.52*sin(site.x*1.67-site.y*.71);
    float glimmer=1.-smoothstep(.4,14.,abs(stripe));
    float reflected=1.-smoothstep(.0,26.,abs(stripe-8.+3.*ripple));
    float glint=smoothstep(.61,1.28,ripple)*smoothstep(.2,.94,wind);
    sheen=sky_fill.z*.23*glint+star_cast.y*(glimmer+.37*reflected)*(.35+.26*wind+.42*smoothstep(-.63,.84,ripple)+.68*glint);
    float d = distance(p,CAMERA_POSITION_WORLD);
    float bend = UV2.y*UV2.y;
    vec3 offset = vec3(.13*sway,-.022*sway*sway,.043*flutter+.035*sway)*bend;
    VERTEX += transpose(mat3(MODEL_MATRIX))*offset;
    upward = normalize(mat3(MODEL_MATRIX)*NORMAL);
    if(cinema){
        float shade=sin(site.x*.132-site.y*.175)+.55*cos(.42*site.x+.077*site.y)+.26*sin(.71*site.y);
        cloud_light=.63+.51*smoothstep(-.83,1.36,shade);
        cloud_light*=mix(.72,1.,smoothstep(1.,14.,d));
    }
    species = UV2.x; // 0: foliage; 1: nemophila; 2: fallen cherry petal
    brightness = INSTANCE_CUSTOM.b;
    verge = INSTANCE_CUSTOM.a;
    if (species > .5 && species < 1.5) {
        vec3 blue = mix(vec3(.049,.137,.483),vec3(.198,.374,.827),COLOR.r);
        vec3 rose = mix(vec3(.26,.054,.44),vec3(.68,.115,.25),COLOR.g);
        vec3 base = mix(blue,rose,smoothstep(.21,.89,INSTANCE_CUSTOM.r+COLOR.g*.14)*(1.-night*.77));
        base = mix(base,rose,.78*warm);
        base = mix(base,vec3(.49,.49,.93),.27*verge);
        // Scattered white cultivars catch the light above the main bloom.
        pigment = mix(base,vec3(.81,.74,.88),pow(INSTANCE_CUSTOM.g*COLOR.b,2.3));
        pigment *= brightness*(1.+wind*.058);
    } else {
        pigment = COLOR.rgb*brightness;
        if(species<.5){
            vec3 under=mix(vec3(.052,.053,.12),vec3(.117,.16,.31),smoothstep(.0,.4,VERTEX.y));
            pigment=mix(pigment,under*brightness,verge);
        }
    }
    // The outermost strips become a field of painted flecks on the soil.
    pigment *= mix(1.,.78,smoothstep(40.,100.,d));
}

void fragment() {
    vec3 albedo = pigment;
    vec3 n = normalize(upward);
    float facing = max(0.,dot(n,sun));
    if (species > .5 && species < 1.5) {
        vec4 petal = texture(flower,UV,-.42);
        if (petal.a < .42) discard;
        vec3 core = vec3(.86,.74,.59);
        albedo = mix(pigment,core,petal.r)*(.19+petal.g*.83);
        albedo = mix(albedo,vec3(.69,.219,.013),petal.b);
        float rim = smoothstep(.32,.51,length(UV-.5));
        float fill = (.18+.07*facing)*(.86+.14*brightness);
        EMISSION = mix(albedo*fill,
            (albedo*vec3(.34,.82,1.13)+vec3(.0,.028,.043))*(.25+.57*rim+.22*petal.r),night);
        EMISSION *= mix(vec3(1.),vec3(.38,.61,1.06),star_cast.z);
        EMISSION += vec3(.24,1.27,1.96)*sheen*albedo.b*(.32+rim+.16*brightness);
        BACKLIGHT = albedo*.18;
    } else if (species > 2.5) {
        EMISSION=pigment*vec3(.48,.37,.18)*(.94-.64*night);
    } else if (species > 1.5) {
        float cut = .214*exp(-UV.x*UV.x*61.)*smoothstep(.52,.89,UV.y);
        vec2 lip = vec2(UV.x/(.82+.23*UV.y),UV.y+cut);
        if(dot(lip,lip)>1.) discard;
        albedo *= vec3(1.,.83,.92)+vec3(.15,.28,.2)*abs(UV.x)+.135*UV.y;
        // Translucent rim and a central crease on the fallen petals.
        if(verge>.0){
            float tip=smoothstep(-.95,.78,UV.y);
            float fold=UV.x+.08*sin(2.9*UV.y);
            float ridge=exp(-abs(fold)*18.);
            float vein=pow(.5+.5*cos(28.*fold/(1.5+.49*UV.y)),6.);
            float curl=clamp(.44*tip+.19*abs(fold)+.31*pigment.g,.0,1.);
            vec3 silk=mix(vec3(.58,.094,.24),vec3(1.,.69,.75),curl)*brightness;
            silk*=.87+.14*fold+.21*smoothstep(.64,1.,length(lip))+.065*vein-.18*ridge;
            albedo=mix(albedo,silk,verge);
        }
        EMISSION = albedo*mix(vec3(.22),vec3(.235,.15,.51),night);
        BACKLIGHT = albedo*.11;
    } else {
        albedo*=mix(vec3(.5,.54,.54),vec3(.21,.22,.57),night);
        EMISSION = albedo*vec3(.09,.115,.18);
        BACKLIGHT = albedo*.31;
    }
    if(cinema){
        vec3 light_pool=mix(vec3(.68,.78,.98),vec3(1.12,1.058,.98),smoothstep(.45,1.2,cloud_light));
        albedo*=light_pool*cloud_light;
        EMISSION*=mix(.63+.37*cloud_light,cloud_light,.35);
        if(species<.5){
            EMISSION+=mix(mix(vec3(.012,.041,.032),vec3(.036,.046,.102),verge),vec3(.022,.066,.178),night)*(.65+.25*brightness);
        }
        if(species>.5 && species<1.5){
            vec2 disk=UV-.5;
            float edge=smoothstep(.332,.5,length(disk));
            float angle=atan(disk.y,disk.x+.00001);
            float rays=pow(.5+.5*cos(35.*angle+3.5*length(disk)+sin(angle*10.)),7.);
            float detail=1.-smoothstep(.012,.062,length(fwidth(UV)));
            albedo*=1.-.189*rays*detail*smoothstep(.04,.32,length(disk));
            float transmission=pow(max(.0,dot(-VIEW,normalize(mat3(VIEW_MATRIX)*sun))),3.);
            EMISSION+=pigment*edge*cloud_light*(.11+.37*transmission);
            EMISSION+=night*(.1+.22*sheen)*vec3(.017,.166,.46)*(1.-edge);
        }
    }
    NORMAL = normalize(mat3(VIEW_MATRIX)*n);
    ALBEDO = albedo*mix(vec3(1.),vec3(.43,.58,.92),star_cast.z);
    ROUGHNESS = .93;
}
